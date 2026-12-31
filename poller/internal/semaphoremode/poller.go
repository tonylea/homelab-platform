package semaphoremode

import (
	"context"
	"errors"
	"fmt"
	"log/slog"
	"net/http"
	"slices"
	"time"

	"github.com/tonylea/homelab-platform/poller/internal/github"
	"github.com/tonylea/homelab-platform/poller/internal/release"
	"github.com/tonylea/homelab-platform/poller/internal/semaphore"
	"github.com/tonylea/homelab-platform/poller/internal/source"
)

const (
	requestTimeout = 10 * time.Second
	shortCommitLen = 7
)

type Report struct {
	SemaphoreFailed bool
	Decisions       map[string]int
	TasksStarted    int
}

type poller struct {
	config   Config
	logger   *slog.Logger
	sem      *semaphore.Client
	releases *release.Tracker
	report   Report
}

func Poll(ctx context.Context, config Config, logger *slog.Logger) Report {
	httpClient := &http.Client{Timeout: requestTimeout}
	p := &poller{
		config:   config,
		logger:   logger,
		sem:      semaphore.New(config.SemaphoreAPIURL, config.SemaphoreToken, httpClient),
		releases: release.NewTracker(github.New(config.GitHubAPIURL, config.GitHubToken, httpClient)),
		report:   Report{Decisions: map[string]int{}},
	}
	projects, err := p.sem.Projects(ctx)
	if err != nil {
		p.listingFailed(ctx, "list projects failed", err)
		return p.report
	}
	for _, project := range projects {
		p.pollProject(ctx, project)
	}
	return p.report
}

func (p *poller) listingFailed(ctx context.Context, message string, err error, attributes ...any) {
	p.report.SemaphoreFailed = true
	attributes = append(attributes,
		slog.Bool("token_refused", semaphore.RefusesAccess(err)),
		slog.String("error", err.Error()))
	p.logger.ErrorContext(ctx, message, attributes...)
}

func (p *poller) pollProject(ctx context.Context, project semaphore.Project) {
	projectAttributes := []any{slog.String("project", project.Name), slog.Int("project_id", project.ID)}
	repositories, err := p.sem.Repositories(ctx, project.ID)
	if err != nil {
		p.listingFailed(ctx, "list repositories failed", err, projectAttributes...)
		return
	}
	templates, err := p.sem.Templates(ctx, project.ID)
	if err != nil {
		p.listingFailed(ctx, "list templates failed", err, projectAttributes...)
		return
	}
	repositoriesByID := map[int]semaphore.Repository{}
	for _, repository := range repositories {
		repositoriesByID[repository.ID] = repository
	}
	for _, template := range templates {
		d := p.decide(ctx, project, template, repositoriesByID[template.RepositoryID])
		d.dryRun = p.config.DryRun
		d.log(ctx, p.logger)
		p.report.Decisions[d.outcome]++
	}
}

func (p *poller) decide(ctx context.Context, project semaphore.Project, template semaphore.Template, repository semaphore.Repository) decision {
	d := decision{project: project, template: template}

	repo, branch, folder, reason := inspect(template, repository)
	d.branch, d.folder = branch, folder
	if repo.Name != "" {
		d.repo = repo.String()
	}
	if reason != "" {
		return d.with(outcomeSkip, reason)
	}

	if p.isManualListed(d) {
		return d.with(outcomeSkip, "template is listed as manual: only a person starts it")
	}

	newest, found, err := p.releases.Newest(ctx, repo)
	if err != nil {
		return d.failed("look up newest release", err)
	}
	if !found {
		return d.with(outcomeSkip, "repository has no release at or above 1.0.0")
	}
	d.release, d.releaseCommit = newest.Tag, newest.Commit

	tasks, err := p.sem.LatestTasks(ctx, project.ID, template.ID)
	if err != nil {
		return d.failed("look up latest tasks", err)
	}
	if len(tasks) > 0 && tasks[0].InProgress() {
		return d.with(outcomeNone, "task in progress")
	}
	d.lastSeen = semaphore.LastSeenCommit(tasks)

	verdict := p.releases.Decide(ctx, repo, []string{folder}, d.lastSeen, newest.Commit)
	if !verdict.Start {
		return d.with(outcomeNone, verdict.Reason)
	}
	return p.startTask(ctx, d, verdict.Reason)
}

func inspect(template semaphore.Template, repository semaphore.Repository) (source.Repository, string, string, string) {
	branch := template.BranchOverride()
	if branch == "" {
		branch = repository.GitBranch
	}
	branch = source.FirstBranch(branch)
	folder := source.ParseFolders(template.WatchedFolder())[0]
	repo, isGitHub := source.ParseRepository(repository.GitURL)
	switch {
	case !template.IsPlainTask():
		return repo, branch, folder, "template type is not a plain task"
	case !isGitHub:
		return repo, branch, folder, "repository is not a GitHub repository"
	case branch == "":
		return repo, branch, folder, "template has no branch"
	}
	return repo, branch, folder, ""
}

func (p *poller) startTask(ctx context.Context, d decision, reason string) decision {
	if p.isAutoApplyListed(d) {
		d.autoApply = true
	} else if err := confirmationBeforeApply(d.template); err != nil {
		return d.with(outcomeSkip, "template may apply without confirmation: "+err.Error())
	}
	if p.config.DryRun {
		return d.with(outcomeStart, reason)
	}
	message := fmt.Sprintf("repo-poller: release %s, commit %s", d.release, shortCommit(d.releaseCommit))
	taskID, err := p.sem.CreateTask(ctx, d.project.ID, d.template.ID, d.releaseCommit, message)
	if err != nil {
		return d.failed("create task", err)
	}
	p.report.TasksStarted++
	d.taskID = taskID
	return d.with(outcomeStart, reason)
}

func (p *poller) isAutoApplyListed(d decision) bool {
	return slices.Contains(p.config.AutoApplyTemplates, d.project.Name+"/"+d.template.Name)
}

func (p *poller) isManualListed(d decision) bool {
	return slices.Contains(p.config.ManualTemplates, d.project.Name+"/"+d.template.Name)
}

func confirmationBeforeApply(template semaphore.Template) error {
	if !template.IsTerraformApp() {
		return nil
	}
	applies, err := template.AppliesWithoutConfirmation()
	if err != nil {
		return err
	}
	if applies {
		return errors.New("auto_approve is set")
	}
	return nil
}

func shortCommit(sha string) string {
	return sha[:min(len(sha), shortCommitLen)]
}
