package semaphoremode

import (
	"context"
	"log/slog"

	"github.com/tonylea/homelab-platform/poller/internal/semaphore"
)

const (
	outcomeSkip  = "skip"
	outcomeNone  = "none"
	outcomeStart = "start"
	outcomeError = "error"
)

type decision struct {
	project       semaphore.Project
	template      semaphore.Template
	repo          string
	branch        string
	folder        string
	release       string
	releaseCommit string
	lastSeen      string
	outcome       string
	reason        string
	taskID        int
	dryRun        bool
	autoApply     bool
}

func (d decision) with(outcome, reason string) decision {
	d.outcome = outcome
	d.reason = reason
	return d
}

func (d decision) failed(step string, err error) decision {
	return d.with(outcomeError, step+": "+err.Error())
}

func (d decision) log(ctx context.Context, logger *slog.Logger) {
	attributes := []any{
		slog.String("project", d.project.Name),
		slog.Int("project_id", d.project.ID),
		slog.String("template", d.template.Name),
		slog.Int("template_id", d.template.ID),
		slog.String("app", d.template.App),
		slog.String("repo", d.repo),
		slog.String("branch", d.branch),
		slog.String("folder", d.folder),
		slog.String("release", d.release),
		slog.String("release_commit", d.releaseCommit),
		slog.String("last_seen", d.lastSeen),
		slog.String("decision", d.outcome),
		slog.String("reason", d.reason),
		slog.Bool("dry_run", d.dryRun),
		slog.Bool("auto_apply", d.autoApply),
	}
	if d.taskID != 0 {
		attributes = append(attributes, slog.Int("task_id", d.taskID))
	}
	level := slog.LevelInfo
	if d.outcome == outcomeError {
		level = slog.LevelError
	}
	logger.Log(ctx, level, "template decision", attributes...)
}
