package pushgateway

import (
	"bytes"
	"context"
	"fmt"
	"io"
	"net/http"
	"sort"
	"strings"
	"time"
)

const textFormat = "text/plain; version=0.0.4"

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
	writeGauge(&out, "repo_poller_run_success", "Whether the run finished without a Terrakube failure.", boolValue(m.Success))
	writeGauge(&out, "repo_poller_run_duration_seconds", "Duration of the run.", fmt.Sprintf("%g", m.Duration.Seconds()))
	writeGauge(&out, "repo_poller_plans_started", "Plans started by the run.", fmt.Sprint(m.PlansStarted))
	writeGauge(&out, "repo_poller_workspace_errors", "Workspaces that failed during the run.", fmt.Sprint(m.WorkspaceErrors))
	writeGauge(&out, "repo_poller_last_run_timestamp_seconds", "Unix time the run finished.", fmt.Sprint(m.FinishedAt.Unix()))

	out.WriteString("# HELP repo_poller_workspaces Workspaces by decision in the run.\n")
	out.WriteString("# TYPE repo_poller_workspaces gauge\n")
	decisions := make([]string, 0, len(m.Decisions))
	for decision := range m.Decisions {
		decisions = append(decisions, decision)
	}
	sort.Strings(decisions)
	for _, decision := range decisions {
		fmt.Fprintf(&out, "repo_poller_workspaces{decision=%q} %d\n", decision, m.Decisions[decision])
	}
	return out.String()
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
