package terrakubemode

import (
	"context"
	"log/slog"
	"net/http"
	"slices"
	"time"

	"github.com/tonylea/homelab-platform/poller/internal/approval"
	"github.com/tonylea/homelab-platform/poller/internal/github"
	"github.com/tonylea/homelab-platform/poller/internal/source"
	"github.com/tonylea/homelab-platform/poller/internal/terrakube"
)

const requestTimeout = 10 * time.Second

type Report struct {
	TerrakubeFailed bool
	Decisions       map[string]int
	PlansStarted    int
}

type branchKey struct {
	repo   source.Repository
	branch string
}

type branchHead struct {
	sha string
	err error
}

type templateKey struct {
	org        string
	templateID string
}

type poller struct {
	config    Config
	logger    *slog.Logger
	tk        *terrakube.Client
	gh        *github.Client
	heads     map[branchKey]branchHead
	templates map[templateKey]error
	report    Report
}

func Poll(ctx context.Context, config Config, logger *slog.Logger) Report {
	httpClient := &http.Client{Timeout: requestTimeout}
	p := &poller{
		config:    config,
		logger:    logger,
		tk:        terrakube.New(config.TerrakubeAPIURL, config.TerrakubeToken, httpClient),
		gh:        github.New(config.GitHubAPIURL, config.GitHubToken, httpClient),
		heads:     map[branchKey]branchHead{},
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

	head := p.branchHead(ctx, repo, branch)
	if head.err != nil {
		return d.failed("look up branch head", head.err)
	}
	d.head = head.sha

	lastSeen, err := p.tk.LastSeenCommit(ctx, org, workspace.ID)
	if err != nil {
		return d.failed("look up last-seen commit", err)
	}
	d.lastSeen = lastSeen

	if d.head == d.lastSeen {
		return d.with(outcomeNone, "head equals last-seen commit")
	}
	planReason := p.planReason(ctx, repo, folders, lastSeen, head.sha)
	if planReason == "" {
		return d.with(outcomeNone, "no change under the folder")
	}
	return p.startPlan(ctx, d, planReason)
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

func (p *poller) branchHead(ctx context.Context, repo source.Repository, branch string) branchHead {
	key := branchKey{repo: repo, branch: branch}
	if cached, found := p.heads[key]; found {
		return cached
	}
	sha, err := p.gh.BranchHead(ctx, repo.Owner, repo.Name, branch)
	p.heads[key] = branchHead{sha: sha, err: err}
	return p.heads[key]
}

func (p *poller) planReason(ctx context.Context, repo source.Repository, folders []string, lastSeen, head string) string {
	if lastSeen == "" {
		return "no last-seen commit"
	}
	if source.IncludesRoot(folders) {
		return "folder is the repository root"
	}
	changes, err := p.gh.ChangesBetween(ctx, repo.Owner, repo.Name, lastSeen, head)
	switch {
	case err != nil:
		return "compare failed: " + err.Error()
	case changes.Truncated:
		return "compare file list is truncated"
	case source.AnyUnder(folders, changes.Paths):
		return "change under the folder"
	}
	return ""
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
	jobID, err := p.tk.CreateJob(ctx, d.org, d.workspace.ID, d.workspace.DefaultTemplate, d.head)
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
