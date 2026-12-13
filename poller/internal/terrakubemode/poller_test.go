package terrakubemode

import (
	"fmt"
	"net/http"
	"net/http/httptest"
	"strings"
	"testing"

	"github.com/tonylea/homelab-platform/poller/internal/terrakube"
)

const (
	oldCommit = "1111111111111111111111111111111111111111"
	newCommit = "2222222222222222222222222222222222222222"
	repoMain  = "acme/infra@main"
)

func TestSkipReasons(t *testing.T) {
	cases := map[string]struct {
		change func(*terrakube.Workspace)
		reason string
	}{
		"not github":        {func(w *terrakube.Workspace) { w.Source = "https://gitlab.example.invalid/acme/infra.git" }, "source is not a GitHub repository"},
		"empty source":      {func(w *terrakube.Workspace) { w.Source = "" }, "source is not a GitHub repository"},
		"locked":            {func(w *terrakube.Workspace) { w.Locked = true }, "workspace is locked"},
		"deleted":           {func(w *terrakube.Workspace) { w.Deleted = true }, "workspace is deleted"},
		"no template":       {func(w *terrakube.Workspace) { w.DefaultTemplate = "" }, "workspace has no default template"},
		"no branch":         {func(w *terrakube.Workspace) { w.Branch = " " }, "workspace has no branch"},
		"owner only":        {func(w *terrakube.Workspace) { w.Source = "https://github.com/acme" }, "source is not a GitHub repository"},
		"unsupported proto": {func(w *terrakube.Workspace) { w.Source = "http://github.com/acme/infra" }, "source is not a GitHub repository"},
	}
	for name, tc := range cases {
		t.Run(name, func(t *testing.T) {
			e := newEnv(t)
			e.addWorkspaces("org-1", workspace("ws-1", tc.change))
			got := e.run(nil)
			decision := got.only(t)
			if got.code != 0 || decision["decision"] != "skip" || decision["reason"] != tc.reason {
				t.Fatalf("code=%d decision=%v", got.code, decision)
			}
			if len(e.headCalls) != 0 || len(e.created) != 0 {
				t.Fatalf("skipped workspace reached GitHub or created a job")
			}
		})
	}
}

func TestSourceForms(t *testing.T) {
	sources := []string{
		"git@github.com:acme/infra.git",
		"git@github.com:acme/infra",
		"https://github.com/acme/infra.git",
		"https://github.com/acme/infra",
		"https://github.com/acme/infra/",
		"ssh://git@github.com/acme/infra.git",
		"ssh://git@github.com/acme/infra",
	}
	for _, source := range sources {
		t.Run(source, func(t *testing.T) {
			e := newEnv(t)
			e.setHead(repoMain, newCommit)
			e.addWorkspaces("org-1", workspace("ws-1", func(w *terrakube.Workspace) { w.Source = source }))
			got := e.run(nil)
			decision := got.only(t)
			if decision["decision"] != "plan" || decision["repo"] != "acme/infra" {
				t.Fatalf("decision=%v", decision)
			}
			if strings.Contains(fmt.Sprint(decision), "git@") {
				t.Fatalf("log leaks the source: %v", decision)
			}
		})
	}
}

func TestBranchUsesFirstEntry(t *testing.T) {
	e := newEnv(t)
	e.setHead("acme/infra@main", newCommit)
	e.addWorkspaces("org-1", workspace("ws-1", func(w *terrakube.Workspace) { w.Branch = " main , develop" }))
	got := e.run(nil)
	if decision := got.only(t); decision["branch"] != "main" || decision["decision"] != "plan" {
		t.Fatalf("decision=%v", decision)
	}
}

func TestBranchWithSlash(t *testing.T) {
	e := newEnv(t)
	e.setHead("acme/infra@release/2026/may", newCommit)
	e.addWorkspaces("org-1", workspace("ws-1", func(w *terrakube.Workspace) { w.Branch = "release/2026/may" }))
	got := e.run(nil)
	if decision := got.only(t); decision["decision"] != "plan" || decision["head"] != newCommit {
		t.Fatalf("decision=%v", decision)
	}
}

func TestFolderMatching(t *testing.T) {
	cases := []struct {
		name    string
		folder  string
		changed []changedFile
		compare bool
		plan    bool
	}{
		{"inside", "stacks/app", fileNamed("stacks/app/main.tf"), true, true},
		{"leading and trailing slashes", "/stacks/app/", fileNamed("stacks/app/main.tf"), true, true},
		{"path equals folder", "stacks/app", fileNamed("stacks/app"), true, true},
		{"only outside", "stacks/app", fileNamed("README.md", "stacks/other/main.tf"), true, false},
		{"sibling sharing a prefix", "stacks/app", fileNamed("stacks/application/main.tf"), true, false},
		{"empty folder is the root", "", fileNamed("README.md"), false, true},
		{"slash is the root", "/", fileNamed("README.md"), false, true},
		{"dot is the root", ".", fileNamed("README.md"), false, true},
		{"list with a match in the second", "stacks/a, stacks/b/", fileNamed("stacks/b/x.tf"), true, true},
		{"list with no match", "stacks/a,stacks/b", fileNamed("stacks/c/x.tf"), true, false},
		{"list holding the root", "stacks/a,.", fileNamed("README.md"), false, true},
		{"renamed out of the folder", "stacks/app", []changedFile{{Filename: "moved/main.tf", PreviousFilename: "stacks/app/main.tf"}}, true, true},
		{"renamed into the folder", "stacks/app", []changedFile{{Filename: "stacks/app/main.tf", PreviousFilename: "old/main.tf"}}, true, true},
	}
	for _, tc := range cases {
		t.Run(tc.name, func(t *testing.T) {
			e := newEnv(t)
			e.setHead(repoMain, newCommit)
			e.setLastSeen("ws-1", oldCommit)
			if tc.compare {
				e.setCompare("acme/infra", oldCommit, newCommit, tc.changed...)
			}
			e.addWorkspaces("org-1", workspace("ws-1", func(w *terrakube.Workspace) { w.Folder = tc.folder }))
			got := e.run(nil)
			decision := got.only(t)
			want := "none"
			if tc.plan {
				want = "plan"
			}
			if decision["decision"] != want {
				t.Fatalf("decision=%v", decision)
			}
			if len(e.created) != map[bool]int{true: 1, false: 0}[tc.plan] {
				t.Fatalf("jobs created: %d", len(e.created))
			}
		})
	}
}

func TestFolderListIsLogged(t *testing.T) {
	e := newEnv(t)
	e.setHead(repoMain, newCommit)
	e.addWorkspaces("org-1", workspace("ws-1", func(w *terrakube.Workspace) { w.Folder = "/a/, b" }))
	got := e.run(nil)
	folders, _ := got.only(t)["folders"].([]any)
	if len(folders) != 2 || folders[0] != "a" || folders[1] != "b" {
		t.Fatalf("folders=%v", folders)
	}
}

func TestHeadEqualsLastSeenDoesNothing(t *testing.T) {
	e := newEnv(t)
	e.setHead(repoMain, newCommit)
	e.setLastSeen("ws-1", newCommit)
	e.addWorkspaces("org-1", workspace("ws-1"))
	got := e.run(nil)
	decision := got.only(t)
	if decision["decision"] != "none" || len(e.created) != 0 || len(e.compareCalls) != 0 {
		t.Fatalf("decision=%v created=%d compares=%d", decision, len(e.created), len(e.compareCalls))
	}
}

func TestNoJobsStartsOnePlan(t *testing.T) {
	e := newEnv(t)
	e.setHead(repoMain, newCommit)
	e.addWorkspaces("org-1", workspace("ws-1"))
	got := e.run(nil)
	decision := got.only(t)
	if decision["decision"] != "plan" || decision["reason"] != "no last-seen commit" || decision["job_id"] != "job-1" {
		t.Fatalf("decision=%v", decision)
	}
	if len(e.created) != 1 || len(e.compareCalls) != 0 {
		t.Fatalf("created=%d compares=%d", len(e.created), len(e.compareCalls))
	}
}

func TestEmptyCommitIDStartsOnePlan(t *testing.T) {
	e := newEnv(t)
	e.setHead(repoMain, newCommit)
	e.setLastSeen("ws-1", "")
	e.addWorkspaces("org-1", workspace("ws-1"))
	got := e.run(nil)
	if decision := got.only(t); decision["decision"] != "plan" || len(e.created) != 1 {
		t.Fatalf("decision=%v created=%d", decision, len(e.created))
	}
}

func TestCompareFailureStartsPlan(t *testing.T) {
	for _, status := range []int{http.StatusNotFound, http.StatusInternalServerError} {
		t.Run(fmt.Sprint(status), func(t *testing.T) {
			e := newEnv(t)
			e.setHead(repoMain, newCommit)
			e.setLastSeen("ws-1", oldCommit)
			e.compares["acme/infra@"+oldCommit+"..."+newCommit] = compareReply{status: status}
			e.addWorkspaces("org-1", workspace("ws-1"))
			got := e.run(nil)
			decision := got.only(t)
			if decision["decision"] != "plan" || !strings.HasPrefix(decision["reason"].(string), "compare failed") || len(e.created) != 1 {
				t.Fatalf("decision=%v", decision)
			}
		})
	}
}

func TestTruncatedCompareStartsPlan(t *testing.T) {
	cases := map[int]string{299: "none", 300: "plan"}
	for count, want := range cases {
		t.Run(fmt.Sprint(count), func(t *testing.T) {
			names := make([]string, count)
			for i := range names {
				names[i] = fmt.Sprintf("elsewhere/file-%d.txt", i)
			}
			e := newEnv(t)
			e.setHead(repoMain, newCommit)
			e.setLastSeen("ws-1", oldCommit)
			e.setCompare("acme/infra", oldCommit, newCommit, fileNamed(names...)...)
			e.addWorkspaces("org-1", workspace("ws-1"))
			got := e.run(nil)
			if decision := got.only(t); decision["decision"] != want || len(e.compareCalls) != 1 {
				t.Fatalf("decision=%v compares=%d", decision, len(e.compareCalls))
			}
		})
	}
}

func TestHeadLookedUpOncePerRepoAndBranch(t *testing.T) {
	e := newEnv(t)
	e.setHead(repoMain, newCommit)
	e.addWorkspaces("org-1", workspace("ws-1"), workspace("ws-2", func(w *terrakube.Workspace) { w.Folder = "stacks/other" }))
	got := e.run(nil)
	if len(got.decisions()) != 2 || e.headCalls[repoMain] != 1 {
		t.Fatalf("decisions=%d head calls=%d", len(got.decisions()), e.headCalls[repoMain])
	}
}

func TestWorkspaceListSpansPages(t *testing.T) {
	e := newEnv(t)
	for i := range 250 {
		e.addWorkspaces("org-1", workspace(fmt.Sprintf("ws-%d", i), func(w *terrakube.Workspace) { w.Locked = true }))
	}
	got := e.run(nil)
	if len(got.decisions()) != 250 || got.code != 0 {
		t.Fatalf("decisions=%d code=%d", len(got.decisions()), got.code)
	}
}

func TestWorkspaceListOfExactlyOnePage(t *testing.T) {
	e := newEnv(t)
	for i := range 100 {
		e.addWorkspaces("org-1", workspace(fmt.Sprintf("ws-%d", i), func(w *terrakube.Workspace) { w.Locked = true }))
	}
	if got := e.run(nil); len(got.decisions()) != 100 {
		t.Fatalf("decisions=%d", len(got.decisions()))
	}
}

func TestTwoOrganisations(t *testing.T) {
	e := newEnv(t)
	e.setHead(repoMain, newCommit)
	e.addWorkspaces("org-1", workspace("ws-1"))
	e.addWorkspaces("org-2", workspace("ws-2"))
	e.templates["org-2/template-1"] = e.templates["org-1/template-1"]
	got := e.run(map[string]string{"TERRAKUBE_ORG_IDS": "org-1, org-2"})
	if len(got.decisions()) != 2 || len(e.created) != 2 {
		t.Fatalf("decisions=%d created=%d", len(got.decisions()), len(e.created))
	}
	if e.created[0].org != "org-1" || e.created[1].org != "org-2" {
		t.Fatalf("jobs created in %s and %s", e.created[0].org, e.created[1].org)
	}
}

func TestJobRequest(t *testing.T) {
	e := newEnv(t)
	e.setHead(repoMain, newCommit)
	e.addWorkspaces("org-1", workspace("ws-1"))
	e.run(nil)
	if len(e.created) != 1 {
		t.Fatalf("created=%d", len(e.created))
	}
	want := `{"data":{"type":"job","attributes":{"templateReference":"template-1","commitId":"` + newCommit + `"},"relationships":{"workspace":{"data":{"type":"workspace","id":"ws-1"}}}}}`
	job := e.created[0]
	if job.body != want || job.contentType != "application/vnd.api+json" || job.org != "org-1" {
		t.Fatalf("job=%+v", job)
	}
}

func TestDryRunCreatesNothing(t *testing.T) {
	e := newEnv(t)
	e.setHead(repoMain, newCommit)
	e.addWorkspaces("org-1", workspace("ws-1"))
	got := e.run(map[string]string{"DRY_RUN": "true"})
	decision := got.only(t)
	if decision["decision"] != "plan" || decision["dry_run"] != true || len(e.created) != 0 {
		t.Fatalf("decision=%v created=%d", decision, len(e.created))
	}
	if _, hasJob := decision["job_id"]; hasJob {
		t.Fatalf("dry run logged a job id")
	}
}

func TestLogFieldsOnCreatedJob(t *testing.T) {
	e := newEnv(t)
	e.setHead(repoMain, newCommit)
	e.setLastSeen("ws-1", oldCommit)
	e.setCompare("acme/infra", oldCommit, newCommit, fileNamed("stacks/app/main.tf")...)
	e.addWorkspaces("org-1", workspace("ws-1"))
	decision := e.run(nil).only(t)
	want := map[string]any{
		"org": "org-1", "workspace_id": "ws-1", "workspace": "workspace-ws-1", "repo": "acme/infra",
		"branch": "main", "head": newCommit, "last_seen": oldCommit, "decision": "plan", "job_id": "job-1", "dry_run": false,
	}
	for key, value := range want {
		if decision[key] != value {
			t.Errorf("%s = %v, want %v", key, decision[key], value)
		}
	}
	if _, ok := decision["folders"]; !ok {
		t.Errorf("folders missing")
	}
	if _, ok := decision["reason"]; !ok {
		t.Errorf("reason missing")
	}
}

func TestWorkspaceFailuresDoNotStopOthers(t *testing.T) {
	cases := map[string]func(e *env){
		"head lookup": func(e *env) { e.headStatus["acme/broken@main"] = http.StatusInternalServerError },
		"jobs lookup": func(e *env) { e.jobsStatus["ws-1"] = http.StatusInternalServerError },
		"job create":  func(e *env) { e.createStatus["ws-1"] = http.StatusInternalServerError },
	}
	for name, breakIt := range cases {
		t.Run(name, func(t *testing.T) {
			e := newEnv(t)
			e.setHead("acme/broken@main", newCommit)
			e.setHead(repoMain, newCommit)
			breakIt(e)
			first := workspace("ws-1", func(w *terrakube.Workspace) { w.Source = "https://github.com/acme/broken" })
			if name != "head lookup" {
				first = workspace("ws-1")
			}
			e.addWorkspaces("org-1", first, workspace("ws-2"))
			got := e.run(nil)
			decisions := got.decisions()
			if len(decisions) != 2 || decisions[0]["decision"] != "error" || decisions[1]["decision"] != "plan" {
				t.Fatalf("decisions=%v", decisions)
			}
			if got.code != 0 || len(e.created) != 1 {
				t.Fatalf("code=%d created=%d", got.code, len(e.created))
			}
		})
	}
}

func TestRefusedTokenFailsRunButOtherOrganisationsAreProcessed(t *testing.T) {
	for _, status := range []int{http.StatusUnauthorized, http.StatusForbidden} {
		t.Run(fmt.Sprint(status), func(t *testing.T) {
			e := newEnv(t)
			e.setHead(repoMain, newCommit)
			e.listStatus["org-1"] = status
			e.addWorkspaces("org-2", workspace("ws-2"))
			e.templates["org-2/template-1"] = e.templates["org-1/template-1"]
			got := e.run(map[string]string{"TERRAKUBE_ORG_IDS": "org-1,org-2"})
			if got.code != 1 || len(got.decisions()) != 1 || len(e.created) != 1 {
				t.Fatalf("code=%d decisions=%d created=%d", got.code, len(got.decisions()), len(e.created))
			}
		})
	}
}

func TestUnreachableTerrakubeFailsRun(t *testing.T) {
	e := newEnv(t)
	unreachable := httptest.NewServer(http.NotFoundHandler())
	unreachableURL := unreachable.URL
	unreachable.Close()
	got := e.run(map[string]string{"TERRAKUBE_API_URL": unreachableURL})
	if got.code != 1 {
		t.Fatalf("code=%d", got.code)
	}
}

func TestPushesMetrics(t *testing.T) {
	gateway := newGateway(t, http.StatusOK)

	e := newEnv(t)
	e.setHead(repoMain, newCommit)
	e.addWorkspaces("org-1", workspace("ws-1"), workspace("ws-2", func(w *terrakube.Workspace) { w.Locked = true }))
	got := e.run(map[string]string{"PUSHGATEWAY_URL": gateway.server.URL})
	pushed := gateway.pushed()

	if got.code != 0 || pushed.method != http.MethodPut || pushed.path != "/metrics/job/repo-poller/mode/terrakube" || !strings.HasPrefix(pushed.contentType, "text/plain") {
		t.Fatalf("code=%d %+v", got.code, pushed)
	}
	body := pushed.body
	for _, line := range []string{
		"repo_poller_run_success 1",
		"repo_poller_plans_started 1",
		"repo_poller_workspace_errors 0",
		`repo_poller_workspaces{decision="plan"} 1`,
		`repo_poller_workspaces{decision="skip"} 1`,
		`repo_poller_workspaces{decision="none"} 0`,
		`repo_poller_workspaces{decision="error"} 0`,
		"repo_poller_run_duration_seconds ",
		"repo_poller_last_run_timestamp_seconds ",
	} {
		if !strings.Contains(body, line) {
			t.Errorf("metrics body lacks %q:\n%s", line, body)
		}
	}
}

func TestFailedPushDoesNotChangeExitCode(t *testing.T) {
	gateway := newGateway(t, http.StatusInternalServerError)
	e := newEnv(t)
	e.addWorkspaces("org-1", workspace("ws-1", func(w *terrakube.Workspace) { w.Locked = true }))
	got := e.run(map[string]string{"PUSHGATEWAY_URL": gateway.server.URL})
	if got.code != 0 {
		t.Fatalf("code=%d", got.code)
	}
	logged := false
	for _, entry := range got.logs {
		logged = logged || entry["msg"] == "push metrics failed"
	}
	if !logged {
		t.Fatalf("failed push not logged")
	}
}

func TestFailedRunIsReportedInMetrics(t *testing.T) {
	gateway := newGateway(t, http.StatusOK)
	e := newEnv(t)
	e.listStatus["org-1"] = http.StatusUnauthorized
	got := e.run(map[string]string{"PUSHGATEWAY_URL": gateway.server.URL})
	if body := gateway.pushed().body; got.code != 1 || !strings.Contains(body, "repo_poller_run_success 0") {
		t.Fatalf("code=%d body=%s", got.code, body)
	}
}

func TestMissingConfigNamesTheVariable(t *testing.T) {
	for _, name := range []string{"TERRAKUBE_API_URL", "TERRAKUBE_TOKEN", "TERRAKUBE_ORG_IDS", "GITHUB_TOKEN"} {
		t.Run(name, func(t *testing.T) {
			e := newEnv(t)
			got := e.run(map[string]string{name: ""})
			if got.code == 0 || !strings.Contains(got.stderr, name) {
				t.Fatalf("code=%d stderr=%q", got.code, got.stderr)
			}
			if strings.Contains(got.stderr, terrakubeToken) || strings.Contains(got.stderr, githubToken) {
				t.Fatalf("stderr prints a token")
			}
		})
	}
}

func TestInvalidDryRunIsRejected(t *testing.T) {
	e := newEnv(t)
	got := e.run(map[string]string{"DRY_RUN": "maybe"})
	if got.code == 0 || !strings.Contains(got.stderr, "DRY_RUN") {
		t.Fatalf("code=%d stderr=%q", got.code, got.stderr)
	}
}

func TestGitHubAPIURLDefaults(t *testing.T) {
	config, err := LoadConfig(func(name string) string {
		return map[string]string{
			"TERRAKUBE_API_URL": "http://terrakube.example.invalid",
			"TERRAKUBE_TOKEN":   terrakubeToken,
			"TERRAKUBE_ORG_IDS": "org-1",
			"GITHUB_TOKEN":      githubToken,
		}[name]
	})
	if err != nil || config.GitHubAPIURL != "https://api.github.com" || config.DryRun {
		t.Fatalf("config=%+v err=%v", config, err)
	}
}
