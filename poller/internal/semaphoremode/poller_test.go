package semaphoremode

import (
	"net/http"
	"strconv"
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
	e.setRelease(repoName, "v2.0.0", headCommit)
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

func TestTemplateBranchIsLoggedButDoesNotChooseTheCommit(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addTemplate(1, withBranch("release"))
	e.setRelease(repoName, "v2.0.0", headCommit)
	entry := e.run(nil).only(t)
	if entry["branch"] != "release" || entry["release"] != "v2.0.0" || entry["release_commit"] != headCommit {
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
	e.setRelease(repoName, "v2.0.0", headCommit)
	e.setTasks(1, 1, finished(oldCommit)...)
	e.setCompare(repoName, oldCommit, headCommit, "README.md")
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
	e.setRelease(repoName, "v2.0.0", headCommit)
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

func TestReleaseEqualToLastSeenDoesNothing(t *testing.T) {
	e := singleAnsibleEnv(t)
	e.setTasks(1, 1, finished(headCommit)...)
	expectDecision(t, e.run(nil).only(t), "none", "release equals last-seen")
	if len(e.compareCalls) != 0 {
		t.Fatalf("compared %v", e.compareCalls)
	}
}

func TestLastSeenIsTheNewestTaskThatHasACommit(t *testing.T) {
	e := singleAnsibleEnv(t)
	e.setTasks(1, 1, task{ID: 9, Status: "error"}, task{ID: 8, Status: "success", CommitHash: headCommit})
	entry := e.run(nil).only(t)
	expectDecision(t, entry, "none", "release equals last-seen")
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
		message != "repo-poller: release v2.0.0, commit "+headCommit[:7] ||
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
		e.setRelease(repoName, "v2.0.0", headCommit)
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
			e.setRelease(repoName, "v2.0.0", headCommit)
			expectDecision(t, e.run(nil).only(t), "start", "no last-seen")
		})
	}
}

func TestTerraformTemplateWithUnreadableParamsCountsAsAutoApplying(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addTemplate(1, withApp("terragrunt", "terraform/network"), withParams(map[string]any{"auto_approve": "yes"}))
	e.setRelease(repoName, "v2.0.0", headCommit)
	expectDecision(t, e.run(nil).only(t), "skip", "parse task_params")
	if len(e.created) != 0 {
		t.Fatalf("created %v", e.created)
	}
}

func TestAnsibleTemplateRunsWithoutAnApprovalGuard(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addTemplate(1, withParams(map[string]any{"auto_approve": true}))
	e.setRelease(repoName, "v2.0.0", headCommit)
	expectDecision(t, e.run(nil).only(t), "start", "no last-seen")
}

func TestManualTemplateIsNeverStartedAndNeverLooksUpAReleaseOrTasks(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addTemplate(1)
	e.setTasks(1, 1, finished(oldCommit)...)
	got := e.run(map[string]string{"MANUAL_TEMPLATES": "other/x, homelab/template-1"})
	expectDecision(t, got.only(t), "skip", "listed as manual")
	if len(e.created) != 0 || len(e.compareCalls) != 0 || len(e.tagCalls) != 0 {
		t.Fatalf("created %v, compared %v, tag lookups %v", e.created, e.compareCalls, e.tagCalls)
	}
	if got.code != 0 {
		t.Fatalf("code %d", got.code)
	}
}

func TestManualListMatchesTheProjectAndTemplateNameOnly(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addTemplate(1)
	e.addTemplate(1)
	e.setRelease(repoName, "v2.0.0", headCommit)
	got := e.run(map[string]string{"MANUAL_TEMPLATES": "homelab/template-2,other/template-1"})
	expectDecision(t, got.decisionFor(t, "template-1"), "start", "no last-seen")
	expectDecision(t, got.decisionFor(t, "template-2"), "skip", "listed as manual")
	if len(e.created) != 1 {
		t.Fatalf("created %v", e.created)
	}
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
	e.setRelease(repoName, "v2.0.0", headCommit)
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

func TestTagLookupFailureIsPerTemplateError(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addTemplate(1)
	e.tagStatus[repoName] = http.StatusInternalServerError
	got := e.run(nil)
	expectDecision(t, got.only(t), "error", "look up newest release: ")
	if got.code != 0 {
		t.Fatalf("code %d", got.code)
	}
}

func TestTagLookupFailureLeavesOtherRepositoriesAlone(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addProject(2, "other")
	e.repositories[2][0].GitURL = "https://github.com/acme/broken.git"
	e.addTemplate(1)
	e.addTemplate(2)
	e.setRelease(repoName, "v2.0.0", headCommit)
	e.tagStatus["acme/broken"] = http.StatusInternalServerError
	got := e.run(nil)
	expectDecision(t, got.decisionFor(t, "template-1"), "start", "no last-seen")
	if len(got.decisions()) != 2 || len(e.created) != 1 || got.code != 0 {
		t.Fatalf("got %v created %v", got.logs, e.created)
	}
}

func TestTagsAreLookedUpOncePerRepository(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addProject(2, "other")
	e.addTemplate(1)
	e.addTemplate(1, withBranch("develop"))
	e.addTemplate(2)
	e.setRelease(repoName, "v2.0.0", headCommit)
	e.run(nil)
	if e.tagCalls[repoName] != 1 {
		t.Fatalf("calls %v", e.tagCalls)
	}
}

func TestNewestReleaseIsChosenByVersionNotListOrder(t *testing.T) {
	e := singleAnsibleEnv(t)
	e.setTags(repoName, tagAt("v1.10.0", headCommit), tagAt("v1.9.0", oldCommit))
	entry := e.run(nil).only(t)
	if entry["release"] != "v1.10.0" || entry["release_commit"] != headCommit {
		t.Fatalf("got %v", entry)
	}
}

func TestRepositoryWithOnlyZeroVersionsIsSkipped(t *testing.T) {
	e := singleAnsibleEnv(t)
	e.setTags(repoName, tagAt("v0.9.0", oldCommit), tagAt("v0.1.0", headCommit))
	got := e.run(nil)
	expectDecision(t, got.only(t), "skip", "repository has no release at or above 1.0.0")
	if got.code != 0 || len(e.created) != 0 {
		t.Fatalf("code=%d created %v", got.code, e.created)
	}
}

func TestRepositoryWithoutTagsIsSkipped(t *testing.T) {
	e := singleAnsibleEnv(t)
	e.setTags(repoName)
	expectDecision(t, e.run(nil).only(t), "skip", "repository has no release at or above 1.0.0")
}

func TestMalformedTagsAndPrereleasesAreIgnored(t *testing.T) {
	e := singleAnsibleEnv(t)
	e.setTags(repoName, tagAt("latest", oldCommit), tagAt("v3.0.0-rc.1", oldCommit), tagAt("v2.1.0", headCommit))
	entry := e.run(nil).only(t)
	if entry["release"] != "v2.1.0" || entry["release_commit"] != headCommit {
		t.Fatalf("got %v", entry)
	}
}

func fillerTags(count int) []tagEntry {
	tags := make([]tagEntry, count)
	for i := range tags {
		tags[i] = tagAt("v1.0."+strconv.Itoa(i), oldCommit)
	}
	return tags
}

func TestNewestTagOnTheSecondPageIsFound(t *testing.T) {
	e := singleAnsibleEnv(t)
	e.setTags(repoName, append(fillerTags(120), tagAt("v9.0.0", headCommit))...)
	entry := e.run(nil).only(t)
	if entry["release"] != "v9.0.0" || entry["release_commit"] != headCommit || e.tagCalls[repoName] != 2 {
		t.Fatalf("got %v calls %v", entry, e.tagCalls)
	}
}

func TestExactlyOnePageOfTagsAsksForTheNextPageOnce(t *testing.T) {
	e := singleAnsibleEnv(t)
	e.setTags(repoName, append(fillerTags(99), tagAt("v5.0.0", headCommit))...)
	entry := e.run(nil).only(t)
	if entry["release"] != "v5.0.0" || e.tagCalls[repoName] != 2 {
		t.Fatalf("got %v calls %v", entry, e.tagCalls)
	}
}

func TestReleaseBehindLastSeenNeverStartsATask(t *testing.T) {
	for name, playbook := range map[string]string{"folder": "ansible/playbooks/cluster.yml", "root": "run.sh"} {
		t.Run(name, func(t *testing.T) {
			e := newEnv(t)
			e.addProject(1, "homelab")
			e.addTemplate(1, withApp("bash", playbook))
			e.setRelease(repoName, "v1.0.0", oldCommit)
			e.setTasks(1, 1, finished(headCommit)...)
			e.setBehind(repoName, headCommit, oldCommit)
			for run := range 2 {
				got := e.run(nil)
				if got.code != 0 {
					t.Fatalf("run %d: code %d", run, got.code)
				}
				expectDecision(t, got.only(t), "none", "last-seen commit is newer than the release")
			}
			if len(e.created) != 0 {
				t.Fatalf("created %v", e.created)
			}
		})
	}
}

func TestEveryProjectIsPolled(t *testing.T) {
	e := newEnv(t)
	e.addProject(1, "homelab")
	e.addProject(2, "other")
	e.addTemplate(1)
	e.addTemplate(2)
	e.setRelease(repoName, "v2.0.0", headCommit)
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

func TestTaskIsCreatedAtTheReleaseCommit(t *testing.T) {
	e := singleAnsibleEnv(t)
	e.setTags(repoName, tagAt("v1.0.0", oldCommit), tagAt("v1.1.0", headCommit))
	e.run(nil)
	if len(e.created) != 1 || e.created[0].body["commit_hash"] != headCommit {
		t.Fatalf("created %v", e.created)
	}
}
