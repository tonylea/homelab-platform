package semaphoremode

import (
	"context"
	"fmt"
	"io"
	"log/slog"
	"time"

	"github.com/tonylea/homelab-platform/poller/internal/pushgateway"
)

const (
	ModeName    = "semaphore"
	runDeadline = 45 * time.Second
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

	runMetrics := pushgateway.TemplateRunMetrics{
		Success:        !report.SemaphoreFailed,
		Duration:       time.Since(started),
		Decisions:      decisionCounts(report),
		TasksStarted:   report.TasksStarted,
		TemplateErrors: report.Decisions[outcomeError],
		FinishedAt:     time.Now(),
	}
	pushgateway.PushWithin(logger, config.PushgatewayURL, ModeName, runMetrics.Render())

	if report.SemaphoreFailed {
		return 1
	}
	return 0
}

func decisionCounts(report Report) map[string]int {
	counts := map[string]int{}
	for _, outcome := range []string{outcomeSkip, outcomeNone, outcomeStart, outcomeError} {
		counts[outcome] = report.Decisions[outcome]
	}
	return counts
}
