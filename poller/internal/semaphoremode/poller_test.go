package semaphoremode

import (
	"net/http"
	"strings"
	"testing"
)

const (
	oldCommit  = "1111111111111111111111111111111111111111"
	headCommit = "2222222222222222222222222222222222222222"
)

func withApp(app, playbook string) func(*template) {
	return func(t *template) { t.App, t.Playbook = app, playbook }
}

func withBranch(branch string) func(*template) {
	return func(t *template) { t.GitBranch = &branch }
}

func withParams(params map[string]any) func(*template) {
	return func(t *template) { t.TaskParams = params }
}

func finished(commit string) []task {
	return []task{{ID: 9, Status: "success", CommitHash: commit}}
}

func singleAnsibleEnv(t *testing.T) *env {
	t.Helper()
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addTemplate(1)
	e.setHead(repoBranch, headCommit)
	return e
}

func expectDecision(t *testing.T, entry map[string]any, decision, reasonPart string) {
	t.Helper()
	reason, _ := entry["reason"].(string)
	if entry["decision"] != decision || !strings.Contains(reason, reasonPart) {
		t.Fatalf("want %s/%q, got %v", decision, reasonPart, entry)
	}
}

func TestSkipsTemplateWhoseTypeIsNotPlain(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addTemplate(1, func(t *template) { t.Type = "build" })
	got := e.run(nil)
	expectDecision(t, got.only(t), "skip", "not a plain task")
	if got.code != 0 {
		t.Fatalf("code %d", got.code)
	}
}

func TestSkipsTemplateWhoseRepositoryIsNotGitHub(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.repositories[1][0].GitURL = "https://git.example.invalid/acme/infra.git"
	e.addTemplate(1)
	expectDecision(t, e.run(nil).only(t), "skip", "not a GitHub repository")
}

func TestSkipsTemplateWithoutBranch(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.repositories[1][0].GitBranch = ""
	e.addTemplate(1)
	expectDecision(t, e.run(nil).only(t), "skip", "no branch")
}

func TestTemplateBranchOverridesRepositoryBranch(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addTemplate(1, withBranch("release"))
	e.setHead("acme/infra@release", headCommit)
	entry := e.run(nil).only(t)
	if entry["branch"] != "release" || entry["head"] != headCommit {
		t.Fatalf("got %v", entry)
	}
}

func TestAnsibleFolderIsThePlaybookDirectory(t *testing.T) {
	e := singleAnsibleEnv(t)
	entry := e.run(nil).only(t)
	if entry["folder"] != "ansible/playbooks" {
		t.Fatalf("got %v", entry)
	}
}

func TestPlaybookAtRepositoryRootWatchesTheRoot(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addTemplate(1, withApp("bash", "run.sh"))
	e.setHead(repoBranch, headCommit)
	e.setTasks(1, 1, finished(oldCommit)...)
	entry := e.run(nil).only(t)
	expectDecision(t, entry, "start", "repository root")
	if entry["folder"] != "" {
		t.Fatalf("got %v", entry)
	}
}

func TestTerraformFolderIsThePlaybook(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addTemplate(1, withApp("terraform", "/terraform/network/"))
	e.setHead(repoBranch, headCommit)
	e.setTasks(1, 1, finished(headCommit)...)
	entry := e.run(nil).only(t)
	if entry["folder"] != "terraform/network" {
		t.Fatalf("got %v", entry)
	}
}

func TestTaskInProgressDoesNothing(t *testing.T) {
	for _, status := range []string{"waiting", "starting", "waiting_confirmation", "confirmed", "running", "stopping"} {
		t.Run(status, func(t *testing.T) {
			e := singleAnsibleEnv(t)
			e.setTasks(1, 1, task{ID: 9, Status: status}, task{ID: 8, Status: "success", CommitHash: oldCommit})
			got := e.run(nil)
			expectDecision(t, got.only(t), "none", "task in progress")
			if len(e.created) != 0 {
				t.Fatalf("created %v", e.created)
			}
		})
	}
}

func TestHeadEqualToLastSeenDoesNothing(t *testing.T) {
	e := singleAnsibleEnv(t)
	e.setTasks(1, 1, finished(headCommit)...)
	expectDecision(t, e.run(nil).only(t), "none", "head equals last-seen")
	if len(e.compareCalls) != 0 {
		t.Fatalf("compared %v", e.compareCalls)
	}
}

func TestLastSeenIsTheNewestTaskThatHasACommit(t *testing.T) {
	e := singleAnsibleEnv(t)
	e.setTasks(1, 1, task{ID: 9, Status: "error"}, task{ID: 8, Status: "success", CommitHash: headCommit})
	entry := e.run(nil).only(t)
	expectDecision(t, entry, "none", "head equals last-seen")
	if entry["last_seen"] != headCommit {
		t.Fatalf("got %v", entry)
	}
}

func TestNoLastSeenStartsATask(t *testing.T) {
	e := singleAnsibleEnv(t)
	entry := e.run(nil).only(t)
	expectDecision(t, entry, "start", "no last-seen commit")
	if len(e.created) != 1 {
		t.Fatalf("created %v", e.created)
	}
	created := e.created[0]
	message, _ := created.body["message"].(string)
	if created.projectID != 1 || created.contentType != "application/json" ||
		created.body["template_id"] != float64(1) || created.body["commit_hash"] != headCommit ||
		!strings.Contains(message, "repo-poller") || !strings.Contains(message, headCommit[:7]) ||
		len(created.body) != 3 {
		t.Fatalf("got %+v", created)
	}
	if entry["task_id"] != float64(101) {
		t.Fatalf("got %v", entry)
	}
}

func TestChangeUnderTheFolderStartsATaskAtHead(t *testing.T) {
	e := singleAnsibleEnv(t)
	e.setTasks(1, 1, finished(oldCommit)...)
	e.setCompare("acme/infra", oldCommit, headCommit, "README.md", "ansible/playbooks/cluster.yml")
	expectDecision(t, e.run(nil).only(t), "start", "change under the folder")
	if len(e.created) != 1 || e.created[0].body["commit_hash"] != headCommit {
		t.Fatalf("created %v", e.created)
	}
}

func TestChangeOutsideTheFolderDoesNothing(t *testing.T) {
	e := singleAnsibleEnv(t)
	e.setTasks(1, 1, finished(oldCommit)...)
	e.setCompare("acme/infra", oldCommit, headCommit, "README.md", "ansible/playbooks-other/x.yml")
	expectDecision(t, e.run(nil).only(t), "none", "no change under the folder")
	if len(e.created) != 0 {
		t.Fatalf("created %v", e.created)
	}
}

func TestTruncatedCompareStartsATask(t *testing.T) {
	e := singleAnsibleEnv(t)
	e.setTasks(1, 1, finished(oldCommit)...)
	files := make([]string, 300)
	for i := range files {
		files[i] = "docs/file.md"
	}
	e.setCompare("acme/infra", oldCommit, headCommit, files...)
	expectDecision(t, e.run(nil).only(t), "start", "truncated")
}

func TestFailedCompareStartsATask(t *testing.T) {
	e := singleAnsibleEnv(t)
	e.setTasks(1, 1, finished(oldCommit)...)
	e.compares["acme/infra@"+oldCommit+"..."+headCommit] = compareReply{status: http.StatusBadGateway}
	expectDecision(t, e.run(nil).only(t), "start", "compare failed")
}

func TestTerraformTemplateThatAutoApprovesIsSkippedUnlessListed(t *testing.T) {
	setup := func(t *testing.T) *env {
		e := newEnv(t)
		e.addProject(1, "homelab")
		e.addTemplate(1, withApp("terraform", "terraform/network"), withParams(map[string]any{"auto_approve": true}))
		e.setHead(repoBranch, headCommit)
		return e
	}

	t.Run("skipped", func(t *testing.T) {
		e := setup(t)
		expectDecision(t, e.run(nil).only(t), "skip", "without confirmation")
		if len(e.created) != 0 {
			t.Fatalf("created %v", e.created)
		}
	})
	t.Run("listed", func(t *testing.T) {
		e := setup(t)
		entry := e.run(map[string]string{"AUTO_APPLY_TEMPLATES": "other/x, homelab/template-1"}).only(t)
		expectDecision(t, entry, "start", "no last-seen")
		if entry["auto_apply"] != true || len(e.created) != 1 {
			t.Fatalf("got %v %v", entry, e.created)
		}
	})
}

func TestTerraformTemplateWithoutAutoApproveStarts(t *testing.T) {
	for name, params := range map[string]map[string]any{
		"no params":                nil,
		"auto_approve false":       {"auto_approve": false},
		"allow_auto_approve only":  {"allow_auto_approve": true},
		"unrelated params present": {"allow_destroy": true},
	} {
		t.Run(name, func(t *testing.T) {
			e := newEnv(t)
			e.addProject(1, "homelab")
			e.addTemplate(1, withApp("tofu", "terraform/network"), withParams(params))
			e.setHead(repoBranch, headCommit)
			expectDecision(t, e.run(nil).only(t), "start", "no last-seen")
		})
	}
}

func TestTerraformTemplateWithUnreadableParamsCountsAsAutoApplying(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addTemplate(1, withApp("terragrunt", "terraform/network"), withParams(map[string]any{"auto_approve": "yes"}))
	e.setHead(repoBranch, headCommit)
	expectDecision(t, e.run(nil).only(t), "skip", "parse task_params")
	if len(e.created) != 0 {
		t.Fatalf("created %v", e.created)
	}
}

func TestAnsibleTemplateRunsWithoutAnApprovalGuard(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addTemplate(1, withParams(map[string]any{"auto_approve": true}))
	e.setHead(repoBranch, headCommit)
	expectDecision(t, e.run(nil).only(t), "start", "no last-seen")
}

func TestDryRunCreatesNothing(t *testing.T) {
	e := singleAnsibleEnv(t)
	entry := e.run(map[string]string{"DRY_RUN": "true"}).only(t)
	expectDecision(t, entry, "start", "no last-seen")
	if entry["dry_run"] != true || len(e.created) != 0 {
		t.Fatalf("got %v %v", entry, e.created)
	}
	if _, has := entry["task_id"]; has {
		t.Fatalf("got %v", entry)
	}
}

func TestRefusedTokenFailsTheRun(t *testing.T) {
	e := newEnv(t)
	e.projectsCode = http.StatusUnauthorized
	got := e.run(nil)
	if got.code == 0 {
		t.Fatalf("want a non-zero exit: %v", got.logs)
	}
	var failure map[string]any
	for _, entry := range got.logs {
		if entry["msg"] == "list projects failed" {
			failure = entry
		}
	}
	if failure == nil || failure["token_refused"] != true {
		t.Fatalf("got %v", got.logs)
	}
}

func TestUnreachableSemaphoreFailsTheRun(t *testing.T) {
	e := newEnv(t)
	e.sem.Close()
	if got := e.run(nil); got.code == 0 {
		t.Fatalf("want a non-zero exit: %v", got.logs)
	}
}

func TestOneTemplateErroringDoesNotStopTheOthers(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addTemplate(1)
	e.addTemplate(1)
	e.addTemplate(1)
	e.setHead(repoBranch, headCommit)
	e.tasksCode["1/1"] = http.StatusInternalServerError
	e.createCode[2] = http.StatusInternalServerError
	got := e.run(nil)
	expectDecision(t, got.decisionFor(t, "template-1"), "error", "look up latest tasks")
	expectDecision(t, got.decisionFor(t, "template-2"), "error", "create task")
	expectDecision(t, got.decisionFor(t, "template-3"), "start", "no last-seen")
	if got.code != 0 || len(e.created) != 1 {
		t.Fatalf("code=%d created=%v", got.code, e.created)
	}
}

func TestBranchHeadFailureIsPerTemplateError(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addTemplate(1)
	got := e.run(nil)
	expectDecision(t, got.only(t), "error", "look up branch head")
	if got.code != 0 {
		t.Fatalf("code %d", got.code)
	}
}

func TestBranchHeadIsLookedUpOncePerRepositoryAndBranch(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addProject(2, "other")
	e.addTemplate(1)
	e.addTemplate(1)
	e.addTemplate(2)
	e.setHead(repoBranch, headCommit)
	e.run(nil)
	if e.headCalls[repoBranch] != 1 {
		t.Fatalf("calls %v", e.headCalls)
	}
}

func TestEveryProjectIsPolled(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addProject(2, "other")
	e.addTemplate(1)
	e.addTemplate(2)
	e.setHead(repoBranch, headCommit)
	got := e.run(nil)
	if len(got.decisions()) != 2 || len(e.created) != 2 {
		t.Fatalf("got %v created %v", got.logs, e.created)
	}
}

func TestPushesMetricsToTheSemaphoreGroup(t *testing.T) {
	e := singleAnsibleEnv(t)
	g := newGateway(t)
	e.run(map[string]string{"PUSHGATEWAY_URL": g.server.URL})
	pushed := g.pushed()
	if pushed.method != http.MethodPut || pushed.path != "/metrics/job/repo-poller/mode/semaphore" {
		t.Fatalf("got %+v", pushed)
	}
	for _, line := range []string{
		"repo_poller_run_success 1\n",
		"repo_poller_tasks_started 1\n",
		"repo_poller_template_errors 0\n",
		"repo_poller_templates{decision=\"start\"} 1\n",
		"repo_poller_templates{decision=\"error\"} 0\n",
	} {
		if !strings.Contains(pushed.body, line) {
			t.Errorf("missing %q in:\n%s", line, pushed.body)
		}
	}
}

func TestMissingConfigurationIsReportedTogether(t *testing.T) {
	var stderr strings.Builder
	code := Run(func(string) string { return "" }, &strings.Builder{}, &stderr)
	for _, name := range []string{"SEMAPHORE_API_URL", "SEMAPHORE_TOKEN", "GITHUB_TOKEN"} {
		if !strings.Contains(stderr.String(), name) {
			t.Errorf("missing %s in %q", name, stderr.String())
		}
	}
	if code == 0 {
		t.Fatal("want a non-zero exit")
	}
}

func TestInvalidDryRunIsRejected(t *testing.T) {
	_, err := LoadConfig(func(name string) string {
		return map[string]string{
			"SEMAPHORE_API_URL": "https://semaphore.example.invalid", "SEMAPHORE_TOKEN": "t", "GITHUB_TOKEN": "g", "DRY_RUN": "maybe",
		}[name]
	})
	if err == nil || !strings.Contains(err.Error(), "DRY_RUN") {
		t.Fatalf("got %v", err)
	}
}
