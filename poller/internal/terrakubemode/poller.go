package terrakubemode

import (
	"context"
	"log/slog"
	"net/http"
	"slices"
	"time"

	"github.com/tonylea/homelab-platform/poller/internal/approval"
	"github.com/tonylea/homelab-platform/poller/internal/github"
	"github.com/tonylea/homelab-platform/poller/internal/release"
	"github.com/tonylea/homelab-platform/poller/internal/source"
	"github.com/tonylea/homelab-platform/poller/internal/terrakube"
)

const requestTimeout = 10 * time.Second

type Report struct {
	TerrakubeFailed bool
	Decisions       map[string]int
	PlansStarted    int
}

type templateKey struct {
	org        string
	templateID string
}

type poller struct {
	config    Config
	logger    *slog.Logger
	tk        *terrakube.Client
	releases  *release.Tracker
	templates map[templateKey]error
	report    Report
}

func Poll(ctx context.Context, config Config, logger *slog.Logger) Report {
	httpClient := &http.Client{Timeout: requestTimeout}
	p := &poller{
		config:    config,
		logger:    logger,
		tk:        terrakube.New(config.TerrakubeAPIURL, config.TerrakubeToken, httpClient),
		releases:  release.NewTracker(github.New(config.GitHubAPIURL, config.GitHubToken, httpClient)),
		templates: map[templateKey]error{},
		report:    Report{Decisions: map[string]int{}},
	}
	for _, org := range config.OrganizationIDs {
		p.pollOrganization(ctx, org)
	}
	return p.report
}

func (p *poller) pollOrganization(ctx context.Context, org string) {
	workspaces, err := p.tk.Workspaces(ctx, org)
	if err != nil {
		p.report.TerrakubeFailed = true
		p.logger.ErrorContext(ctx, "list workspaces failed",
			slog.String("org", org),
			slog.Bool("token_refused", terrakube.RefusesAccess(err)),
			slog.String("error", err.Error()))
		return
	}
	for _, workspace := range workspaces {
		d := p.decide(ctx, org, workspace)
		d.dryRun = p.config.DryRun
		d.log(ctx, p.logger)
		p.report.Decisions[d.outcome]++
	}
}

func (p *poller) decide(ctx context.Context, org string, workspace terrakube.Workspace) decision {
	d := decision{org: org, workspace: workspace}

	repo, branch, folders, reason := inspect(workspace)
	d.branch, d.folders = branch, folders
	if repo.Name != "" {
		d.repo = repo.String()
	}
	if reason != "" {
		return d.with(outcomeSkip, reason)
	}

	newest, found, err := p.releases.Newest(ctx, repo)
	if err != nil {
		return d.failed("look up newest release", err)
	}
	if !found {
		return d.with(outcomeSkip, "repository has no release at or above 1.0.0")
	}
	d.release, d.releaseCommit = newest.Tag, newest.Commit

	lastSeen, err := p.tk.LastSeenCommit(ctx, org, workspace.ID)
	if err != nil {
		return d.failed("look up last-seen commit", err)
	}
	d.lastSeen = lastSeen

	verdict := p.releases.Decide(ctx, repo, folders, lastSeen, newest.Commit)
	if !verdict.Start {
		return d.with(outcomeNone, verdict.Reason)
	}
	return p.startPlan(ctx, d, verdict.Reason)
}

func inspect(workspace terrakube.Workspace) (source.Repository, string, []string, string) {
	branch := source.FirstBranch(workspace.Branch)
	folders := source.ParseFolders(workspace.Folder)
	repo, isGitHub := source.ParseRepository(workspace.Source)
	switch {
	case workspace.Deleted:
		return repo, branch, folders, "workspace is deleted"
	case workspace.Locked:
		return repo, branch, folders, "workspace is locked"
	case !isGitHub:
		return repo, branch, folders, "source is not a GitHub repository"
	case workspace.DefaultTemplate == "":
		return repo, branch, folders, "workspace has no default template"
	case branch == "":
		return repo, branch, folders, "workspace has no branch"
	}
	return repo, branch, folders, ""
}

func (p *poller) startPlan(ctx context.Context, d decision, reason string) decision {
	if slices.Contains(p.config.AutoApplyWorkspaces, d.workspace.Name) {
		d.autoApply = true
	} else if err := p.approvalBeforeApply(ctx, d.org, d.workspace.DefaultTemplate); err != nil {
		return d.with(outcomeSkip, "template lacks approval before apply: "+err.Error())
	}
	if p.config.DryRun {
		return d.with(outcomePlan, reason)
	}
	jobID, err := p.tk.CreateJob(ctx, d.org, d.workspace.ID, d.workspace.DefaultTemplate, d.releaseCommit)
	if err != nil {
		return d.failed("create job", err)
	}
	p.report.PlansStarted++
	d.jobID = jobID
	return d.with(outcomePlan, reason)
}

func (p *poller) approvalBeforeApply(ctx context.Context, org, templateID string) error {
	key := templateKey{org: org, templateID: templateID}
	if verdict, found := p.templates[key]; found {
		return verdict
	}
	verdict := p.checkTemplate(ctx, org, templateID)
	p.templates[key] = verdict
	return verdict
}

func (p *poller) checkTemplate(ctx context.Context, org, templateID string) error {
	flow, err := p.tk.Template(ctx, org, templateID)
	if err != nil {
		return err
	}
	return approval.RequiredBeforeApply(flow)
}

func (d decision) with(outcome, reason string) decision {
	d.outcome = outcome
	d.reason = reason
	return d
}

func (d decision) failed(step string, err error) decision {
	return d.with(outcomeError, step+": "+err.Error())
}
