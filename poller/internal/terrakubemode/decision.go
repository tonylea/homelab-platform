package terrakubemode

import (
	"context"
	"log/slog"

	"github.com/tonylea/homelab-platform/poller/internal/terrakube"
)

const (
	outcomeSkip  = "skip"
	outcomeNone  = "none"
	outcomePlan  = "plan"
	outcomeError = "error"
)

type decision struct {
	org           string
	workspace     terrakube.Workspace
	repo          string
	branch        string
	folders       []string
	release       string
	releaseCommit string
	lastSeen      string
	outcome       string
	reason        string
	jobID         string
	dryRun        bool
	autoApply     bool
}

func (d decision) log(ctx context.Context, logger *slog.Logger) {
	attributes := []any{
		slog.String("org", d.org),
		slog.String("workspace_id", d.workspace.ID),
		slog.String("workspace", d.workspace.Name),
		slog.String("repo", d.repo),
		slog.String("branch", d.branch),
		slog.Any("folders", d.folders),
		slog.String("release", d.release),
		slog.String("release_commit", d.releaseCommit),
		slog.String("last_seen", d.lastSeen),
		slog.String("decision", d.outcome),
		slog.String("reason", d.reason),
		slog.Bool("dry_run", d.dryRun),
		slog.Bool("auto_apply", d.autoApply),
	}
	if d.jobID != "" {
		attributes = append(attributes, slog.String("job_id", d.jobID))
	}
	level := slog.LevelInfo
	if d.outcome == outcomeError {
		level = slog.LevelError
	}
	logger.Log(ctx, level, "workspace decision", attributes...)
}
