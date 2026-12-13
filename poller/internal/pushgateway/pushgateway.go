package pushgateway

import (
	"bytes"
	"context"
	"fmt"
	"io"
	"log/slog"
	"net/http"
	"sort"
	"strings"
	"time"
)

const (
	textFormat   = "text/plain; version=0.0.4"
	pushDeadline = 3 * time.Second
)

type RunMetrics struct {
	Success         bool
	Duration        time.Duration
	Decisions       map[string]int
	PlansStarted    int
	WorkspaceErrors int
	FinishedAt      time.Time
}

func (m RunMetrics) Render() string {
	var out strings.Builder
	writeRunOutcome(&out, m.Success, m.Duration)
	writeGauge(&out, "repo_poller_plans_started", "Plans started by the run.", fmt.Sprint(m.PlansStarted))
	writeGauge(&out, "repo_poller_workspace_errors", "Workspaces that failed during the run.", fmt.Sprint(m.WorkspaceErrors))
	writeFinishedAt(&out, m.FinishedAt)
	writeDecisions(&out, "repo_poller_workspaces", "Workspaces by decision in the run.", m.Decisions)
	return out.String()
}

type TemplateRunMetrics struct {
	Success        bool
	Duration       time.Duration
	Decisions      map[string]int
	TasksStarted   int
	TemplateErrors int
	FinishedAt     time.Time
}

func (m TemplateRunMetrics) Render() string {
	var out strings.Builder
	writeRunOutcome(&out, m.Success, m.Duration)
	writeGauge(&out, "repo_poller_tasks_started", "Tasks started by the run.", fmt.Sprint(m.TasksStarted))
	writeGauge(&out, "repo_poller_template_errors", "Templates that failed during the run.", fmt.Sprint(m.TemplateErrors))
	writeFinishedAt(&out, m.FinishedAt)
	writeDecisions(&out, "repo_poller_templates", "Templates by decision in the run.", m.Decisions)
	return out.String()
}

func writeRunOutcome(out *strings.Builder, success bool, duration time.Duration) {
	writeGauge(out, "repo_poller_run_success", "Whether the run finished without a failure of the API it polls.", boolValue(success))
	writeGauge(out, "repo_poller_run_duration_seconds", "Duration of the run.", fmt.Sprintf("%g", duration.Seconds()))
}

func writeFinishedAt(out *strings.Builder, finishedAt time.Time) {
	writeGauge(out, "repo_poller_last_run_timestamp_seconds", "Unix time the run finished.", fmt.Sprint(finishedAt.Unix()))
}

func writeDecisions(out *strings.Builder, name, help string, counts map[string]int) {
	fmt.Fprintf(out, "# HELP %s %s\n# TYPE %s gauge\n", name, help, name)
	decisions := make([]string, 0, len(counts))
	for decision := range counts {
		decisions = append(decisions, decision)
	}
	sort.Strings(decisions)
	for _, decision := range decisions {
		fmt.Fprintf(out, "%s{decision=%q} %d\n", name, decision, counts[decision])
	}
}

func Push(ctx context.Context, httpClient *http.Client, baseURL, mode, body string) error {
	target := strings.TrimRight(baseURL, "/") + "/metrics/job/repo-poller/mode/" + mode
	request, err := http.NewRequestWithContext(ctx, http.MethodPut, target, bytes.NewBufferString(body))
	if err != nil {
		return fmt.Errorf("build push: %w", err)
	}
	request.Header.Set("Content-Type", textFormat)
	response, err := httpClient.Do(request)
	if err != nil {
		return fmt.Errorf("push metrics: %w", err)
	}
	defer closeBody(response.Body)
	if response.StatusCode < 200 || response.StatusCode > 299 {
		return fmt.Errorf("push metrics: status %d", response.StatusCode)
	}
	return nil
}

func PushWithin(logger *slog.Logger, baseURL, mode, body string) {
	if baseURL == "" {
		return
	}
	ctx, cancel := context.WithTimeout(context.Background(), pushDeadline)
	defer cancel()
	err := Push(ctx, &http.Client{Timeout: pushDeadline}, baseURL, mode, body)
	if err != nil {
		logger.ErrorContext(ctx, "push metrics failed", slog.String("error", err.Error()))
	}
}

func writeGauge(out *strings.Builder, name, help, value string) {
	fmt.Fprintf(out, "# HELP %s %s\n# TYPE %s gauge\n%s %s\n", name, help, name, name, value)
}

func boolValue(value bool) string {
	if value {
		return "1"
	}
	return "0"
}

func closeBody(body io.Closer) {
	_ = body.Close()
}
