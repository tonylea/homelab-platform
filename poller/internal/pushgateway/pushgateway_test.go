package pushgateway

import (
	"context"
	"io"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"
	"time"
)

func TestRender(t *testing.T) {
	text := RunMetrics{
		Success:         true,
		Duration:        1500 * time.Millisecond,
		Decisions:       map[string]int{"plan": 2, "skip": 3},
		PlansStarted:    2,
		WorkspaceErrors: 1,
		FinishedAt:      time.Unix(1700000000, 0),
	}.Render()
	for _, line := range []string{
		"# TYPE repo_poller_run_success gauge\nrepo_poller_run_success 1\n",
		"repo_poller_run_duration_seconds 1.5\n",
		"repo_poller_plans_started 2\n",
		"repo_poller_workspace_errors 1\n",
		"repo_poller_last_run_timestamp_seconds 1700000000\n",
		"repo_poller_workspaces{decision=\"plan\"} 2\nrepo_poller_workspaces{decision=\"skip\"} 3\n",
	} {
		if !strings.Contains(text, line) {
			t.Errorf("missing %q in:\n%s", line, text)
		}
	}
}

func TestRenderFailure(t *testing.T) {
	if text := (RunMetrics{}).Render(); !strings.Contains(text, "repo_poller_run_success 0\n") {
		t.Fatalf("got:\n%s", text)
	}
}

func TestPush(t *testing.T) {
	var method, path, contentType, body string
	server := httptest.NewServer(http.HandlerFunc(func(_ http.ResponseWriter, r *http.Request) {
		raw, _ := io.ReadAll(r.Body)
		method, path, contentType, body = r.Method, r.URL.Path, r.Header.Get("Content-Type"), string(raw)
	}))
	defer server.Close()

	err := Push(context.Background(), server.Client(), server.URL+"/", "terrakube", "repo_poller_run_success 1\n")
	if err != nil {
		t.Fatal(err)
	}
	if method != http.MethodPut || path != "/metrics/job/repo-poller/mode/terrakube" || contentType != "text/plain; version=0.0.4" || body != "repo_poller_run_success 1\n" {
		t.Fatalf("%s %s %s %q", method, path, contentType, body)
	}
}

func TestPushReportsStatusFailure(t *testing.T) {
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.WriteHeader(http.StatusBadGateway)
	}))
	defer server.Close()
	if err := Push(context.Background(), server.Client(), server.URL, "terrakube", ""); err == nil {
		t.Fatal("want an error")
	}
}

func TestRenderTemplateRunMetrics(t *testing.T) {
	text := TemplateRunMetrics{
		Success:        true,
		Duration:       1500 * time.Millisecond,
		Decisions:      map[string]int{"start": 2, "skip": 3},
		TasksStarted:   2,
		TemplateErrors: 1,
		FinishedAt:     time.Unix(1700000000, 0),
	}.Render()
	for _, line := range []string{
		"# TYPE repo_poller_run_success gauge\nrepo_poller_run_success 1\n",
		"repo_poller_run_duration_seconds 1.5\n",
		"repo_poller_tasks_started 2\n",
		"repo_poller_template_errors 1\n",
		"repo_poller_last_run_timestamp_seconds 1700000000\n",
		"repo_poller_templates{decision=\"skip\"} 3\nrepo_poller_templates{decision=\"start\"} 2\n",
	} {
		if !strings.Contains(text, line) {
			t.Errorf("missing %q in:\n%s", line, text)
		}
	}
}

func TestSharedMetricsHaveTheSameHelpInBothModes(t *testing.T) {
	terrakube := RunMetrics{}.Render()
	semaphore := TemplateRunMetrics{}.Render()
	for _, name := range []string{"repo_poller_run_success", "repo_poller_run_duration_seconds", "repo_poller_last_run_timestamp_seconds"} {
		help := func(text string) string {
			start := strings.Index(text, "# HELP "+name+" ")
			end := start + strings.Index(text[start:], "\n")
			return text[start:end]
		}
		if help(terrakube) != help(semaphore) {
			t.Errorf("%s help differs: %q vs %q", name, help(terrakube), help(semaphore))
		}
	}
}
