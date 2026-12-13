package terrakubemode

import (
	"context"
	"fmt"
	"io"
	"log/slog"
	"net/http"
	"time"

	"github.com/tonylea/homelab-platform/poller/internal/pushgateway"
)

const (
	ModeName     = "terrakube"
	runDeadline  = 45 * time.Second
	pushDeadline = 3 * time.Second
)

func Run(getenv func(string) string, stdout, stderr io.Writer) int {
	config, err := LoadConfig(getenv)
	if err != nil {
		_, _ = fmt.Fprintln(stderr, err)
		return 1
	}
	logger := slog.New(slog.NewJSONHandler(stdout, nil))

	started := time.Now()
	ctx, cancel := context.WithTimeout(context.Background(), runDeadline)
	defer cancel()
	report := Poll(ctx, config, logger)

	runMetrics := pushgateway.RunMetrics{
		Success:         !report.TerrakubeFailed,
		Duration:        time.Since(started),
		Decisions:       decisionCounts(report),
		PlansStarted:    report.PlansStarted,
		WorkspaceErrors: report.Decisions[outcomeError],
		FinishedAt:      time.Now(),
	}
	pushMetrics(config, logger, runMetrics)

	if report.TerrakubeFailed {
		return 1
	}
	return 0
}

func decisionCounts(report Report) map[string]int {
	counts := map[string]int{}
	for _, outcome := range []string{outcomeSkip, outcomeNone, outcomePlan, outcomeError} {
		counts[outcome] = report.Decisions[outcome]
	}
	return counts
}

func pushMetrics(config Config, logger *slog.Logger, runMetrics pushgateway.RunMetrics) {
	if config.PushgatewayURL == "" {
		return
	}
	ctx, cancel := context.WithTimeout(context.Background(), pushDeadline)
	defer cancel()
	httpClient := &http.Client{Timeout: pushDeadline}
	err := pushgateway.Push(ctx, httpClient, config.PushgatewayURL, ModeName, runMetrics.Render())
	if err != nil {
		logger.ErrorContext(ctx, "push metrics failed", slog.String("error", err.Error()))
	}
}
