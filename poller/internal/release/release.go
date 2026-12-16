package release

import (
	"context"

	"github.com/Masterminds/semver/v3"

	"github.com/tonylea/homelab-platform/poller/internal/github"
	"github.com/tonylea/homelab-platform/poller/internal/source"
)

var atOrAboveMinimum = mustConstraint(">=1.0.0")

func mustConstraint(spec string) *semver.Constraints {
	constraint, err := semver.NewConstraint(spec)
	if err != nil {
		panic("invalid version constraint " + spec + ": " + err.Error())
	}
	return constraint
}

type Release struct {
	Tag    string
	Commit string
}

type Verdict struct {
	Start  bool
	Reason string
}

type lookup struct {
	release Release
	found   bool
	err     error
}

type Tracker struct {
	gh     *github.Client
	newest map[source.Repository]lookup
}

func NewTracker(gh *github.Client) *Tracker {
	return &Tracker{gh: gh, newest: map[source.Repository]lookup{}}
}

func (t *Tracker) Newest(ctx context.Context, repo source.Repository) (Release, bool, error) {
	if cached, found := t.newest[repo]; found {
		return cached.release, cached.found, cached.err
	}
	tags, err := t.gh.Tags(ctx, repo.Owner, repo.Name)
	result := lookup{err: err}
	if err == nil {
		result.release, result.found = newestAtOrAboveMinimum(tags)
	}
	t.newest[repo] = result
	return result.release, result.found, result.err
}

func newestAtOrAboveMinimum(tags []github.Tag) (Release, bool) {
	var best Release
	var bestVersion *semver.Version
	for _, tag := range tags {
		version, err := semver.NewVersion(tag.Name)
		if err != nil || !atOrAboveMinimum.Check(version) {
			continue
		}
		if bestVersion == nil || version.GreaterThan(bestVersion) {
			best, bestVersion = Release{Tag: tag.Name, Commit: tag.Commit}, version
		}
	}
	return best, bestVersion != nil
}

func (t *Tracker) Decide(ctx context.Context, repo source.Repository, folders []string, lastSeen, releaseCommit string) Verdict {
	if lastSeen == releaseCommit {
		return Verdict{Reason: "release equals last-seen commit"}
	}
	if lastSeen == "" {
		return Verdict{Start: true, Reason: "no last-seen commit"}
	}
	changes, err := t.gh.ChangesBetween(ctx, repo.Owner, repo.Name, lastSeen, releaseCommit)
	switch {
	case err != nil:
		return Verdict{Start: true, Reason: "compare failed: " + err.Error()}
	case changes.Behind:
		return Verdict{Reason: "last-seen commit is newer than the release"}
	case source.IncludesRoot(folders):
		return Verdict{Start: true, Reason: "folder is the repository root"}
	case changes.Truncated:
		return Verdict{Start: true, Reason: "compare file list is truncated"}
	case source.AnyUnder(folders, changes.Paths):
		return Verdict{Start: true, Reason: "change under the folder"}
	}
	return Verdict{Reason: "no change under the folder"}
}
