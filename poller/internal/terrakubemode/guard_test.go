package terrakubemode

import (
	"fmt"
	"net/http"
	"strings"
	"testing"

	"github.com/tonylea/homelab-platform/poller/internal/terrakube"
)

const orgOneTemplate = "org-1/template-1"

func flowYAML(steps ...string) string {
	return "flow:\n" + strings.Join(steps, "")
}

func stepYAML(stepType string, number int) string {
	return fmt.Sprintf("- type: %q\n  step: %d\n", stepType, number)
}

func TestApprovedTemplateStartsPlan(t *testing.T) {
	e := newEnv(t)
	e.setRelease(repoName, "v2.0.0", newCommit)
	e.addWorkspaces("org-1", workspace("ws-1"))
	got := e.run(nil)
	decision := got.only(t)
	if decision["decision"] != "plan" || len(e.created) != 1 || e.templateCalls[orgOneTemplate] != 1 {
		t.Fatalf("decision=%v created=%d template reads=%d", decision, len(e.created), e.templateCalls[orgOneTemplate])
	}
	if decision["auto_apply"] != false {
		t.Fatalf("auto_apply=%v", decision["auto_apply"])
	}
}

func TestTemplateWithoutApprovalIsSkipped(t *testing.T) {
	cases := map[string]func(e *env){
		"plan and apply":   func(e *env) { e.setTemplateYAML("template-1", unapprovedTemplateYAML) },
		"not found":        func(e *env) { e.setTemplateStatus("template-1", http.StatusNotFound) },
		"server error":     func(e *env) { e.setTemplateStatus("template-1", http.StatusInternalServerError) },
		"invalid base64":   func(e *env) { e.setTemplateTCL("template-1", "not base64!") },
		"invalid yaml":     func(e *env) { e.setTemplateYAML("template-1", "flow: [unclosed") },
		"empty flow":       func(e *env) { e.setTemplateYAML("template-1", "flow: []\n") },
		"missing flow":     func(e *env) { e.setTemplateYAML("template-1", "name: nothing\n") },
		"missing step":     func(e *env) { e.setTemplateYAML("template-1", "flow:\n- type: approval\n") },
		"non-integer step": func(e *env) { e.setTemplateYAML("template-1", "flow:\n- type: approval\n  step: soon\n") },
		"empty type":       func(e *env) { e.setTemplateYAML("template-1", "flow:\n- type: \"\"\n  step: 1\n") },
		"plan only":        func(e *env) { e.setTemplateYAML("template-1", flowYAML(stepYAML("terraformPlan", 100))) },
		"approval after": func(e *env) {
			e.setTemplateYAML("template-1", flowYAML(stepYAML("approval", 300), stepYAML("terraformPlan", 100), stepYAML("terraformApply", 200)))
		},
		"approval same step": func(e *env) {
			e.setTemplateYAML("template-1", flowYAML(stepYAML("approval", 200), stepYAML("terraformApply", 200)))
		},
		"destroy first": func(e *env) {
			e.setTemplateYAML("template-1", flowYAML(stepYAML("terraformDestroy", 100), stepYAML("approval", 150)))
		},
		"scripts first": func(e *env) {
			e.setTemplateYAML("template-1", flowYAML(stepYAML("customScripts", 100), stepYAML("approval", 150), stepYAML("terraformPlan", 200)))
		},
		"unknown type first": func(e *env) {
			e.setTemplateYAML("template-1", flowYAML(stepYAML("somethingNew", 100), stepYAML("approval", 150)))
		},
	}
	for name, configure := range cases {
		t.Run(name, func(t *testing.T) {
			e := newEnv(t)
			e.setRelease(repoName, "v2.0.0", newCommit)
			configure(e)
			e.addWorkspaces("org-1", workspace("ws-1"))
			got := e.run(nil)
			decision := got.only(t)
			reason, _ := decision["reason"].(string)
			if got.code != 0 || decision["decision"] != "skip" || !strings.Contains(reason, "approval") || len(e.created) != 0 {
				t.Fatalf("code=%d decision=%v created=%d", got.code, decision, len(e.created))
			}
		})
	}
}

func TestApprovalStepNumberDecidesNotListOrder(t *testing.T) {
	e := newEnv(t)
	e.setRelease(repoName, "v2.0.0", newCommit)
	e.setTemplateYAML("template-1", flowYAML(stepYAML("terraformApply", 200), stepYAML("approval", 150), stepYAML("terraformPlan", 100)))
	e.addWorkspaces("org-1", workspace("ws-1"))
	if decision := e.run(nil).only(t); decision["decision"] != "plan" || len(e.created) != 1 {
		t.Fatalf("decision=%v created=%d", decision, len(e.created))
	}
}

func TestPlanDestroyBeforeApprovalStillPlans(t *testing.T) {
	e := newEnv(t)
	e.setRelease(repoName, "v2.0.0", newCommit)
	e.setTemplateYAML("template-1", flowYAML(stepYAML("terraformPlanDestroy", 50), stepYAML("approval", 100), stepYAML("terraformDestroy", 200)))
	e.addWorkspaces("org-1", workspace("ws-1"))
	if decision := e.run(nil).only(t); decision["decision"] != "plan" {
		t.Fatalf("decision=%v", decision)
	}
}

func TestSkippedTemplateErrorIsInTheReason(t *testing.T) {
	e := newEnv(t)
	e.setRelease(repoName, "v2.0.0", newCommit)
	e.setTemplateStatus("template-1", http.StatusInternalServerError)
	e.addWorkspaces("org-1", workspace("ws-1"))
	reason, _ := e.run(nil).only(t)["reason"].(string)
	if !strings.Contains(reason, "status 500") {
		t.Fatalf("reason=%q", reason)
	}
}

func TestAutoApplyWorkspaceBypassesTheGuard(t *testing.T) {
	e := newEnv(t)
	e.setRelease(repoName, "v2.0.0", newCommit)
	e.setTemplateYAML("template-1", unapprovedTemplateYAML)
	e.addWorkspaces("org-1", workspace("ws-1"), workspace("ws-2"))
	got := e.run(map[string]string{"AUTO_APPLY_WORKSPACES": " other , workspace-ws-1 ,,"})
	decisions := got.decisions()
	if len(decisions) != 2 {
		t.Fatalf("decisions=%v", decisions)
	}
	if decisions[0]["decision"] != "plan" || decisions[0]["auto_apply"] != true {
		t.Fatalf("listed workspace: %v", decisions[0])
	}
	if decisions[1]["decision"] != "skip" || decisions[1]["auto_apply"] != false {
		t.Fatalf("unlisted workspace: %v", decisions[1])
	}
	if len(e.created) != 1 || e.templateCalls[orgOneTemplate] != 1 {
		t.Fatalf("created=%d template reads=%d", len(e.created), e.templateCalls[orgOneTemplate])
	}
}

func TestAutoApplyWorkspaceDoesNotReadTheTemplate(t *testing.T) {
	e := newEnv(t)
	e.setRelease(repoName, "v2.0.0", newCommit)
	e.setTemplateYAML("template-1", unapprovedTemplateYAML)
	e.addWorkspaces("org-1", workspace("ws-1"))
	decision := e.run(map[string]string{"AUTO_APPLY_WORKSPACES": "workspace-ws-1"}).only(t)
	if decision["decision"] != "plan" || len(e.created) != 1 || e.templateCalls[orgOneTemplate] != 0 {
		t.Fatalf("decision=%v created=%d template reads=%d", decision, len(e.created), e.templateCalls[orgOneTemplate])
	}
}

func TestDryRunStillAppliesTheGuard(t *testing.T) {
	e := newEnv(t)
	e.setRelease(repoName, "v2.0.0", newCommit)
	e.setTemplateYAML("template-1", unapprovedTemplateYAML)
	e.addWorkspaces("org-1", workspace("ws-1"))
	decision := e.run(map[string]string{"DRY_RUN": "true"}).only(t)
	if decision["decision"] != "skip" || len(e.created) != 0 || e.templateCalls[orgOneTemplate] != 1 {
		t.Fatalf("decision=%v created=%d template reads=%d", decision, len(e.created), e.templateCalls[orgOneTemplate])
	}
}

func TestWorkspacesSharingATemplateReadItOnce(t *testing.T) {
	for name, template := range map[string]string{"approved": approvedTemplateYAML, "unapproved": unapprovedTemplateYAML} {
		t.Run(name, func(t *testing.T) {
			e := newEnv(t)
			e.setRelease(repoName, "v2.0.0", newCommit)
			e.setTemplateYAML("template-1", template)
			e.addWorkspaces("org-1", workspace("ws-1"), workspace("ws-2", func(w *terrakube.Workspace) { w.Folder = "stacks/other" }))
			got := e.run(nil)
			if len(got.decisions()) != 2 || e.templateCalls[orgOneTemplate] != 1 {
				t.Fatalf("decisions=%d template reads=%d", len(got.decisions()), e.templateCalls[orgOneTemplate])
			}
		})
	}
}

func TestFailedTemplateReadIsCached(t *testing.T) {
	e := newEnv(t)
	e.setRelease(repoName, "v2.0.0", newCommit)
	e.setTemplateStatus("template-1", http.StatusInternalServerError)
	e.addWorkspaces("org-1", workspace("ws-1"), workspace("ws-2"))
	got := e.run(nil)
	if len(got.decisions()) != 2 || e.templateCalls[orgOneTemplate] != 1 {
		t.Fatalf("decisions=%d template reads=%d", len(got.decisions()), e.templateCalls[orgOneTemplate])
	}
}

func TestSameTemplateIDInTwoOrganisationsIsReadForEach(t *testing.T) {
	e := newEnv(t)
	e.setRelease(repoName, "v2.0.0", newCommit)
	e.addWorkspaces("org-1", workspace("ws-1"))
	e.addWorkspaces("org-2", workspace("ws-2"))
	e.templates["org-2/template-1"] = templateReply{tcl: e.templates[orgOneTemplate].tcl}
	e.run(map[string]string{"TERRAKUBE_ORG_IDS": "org-1,org-2"})
	if e.templateCalls[orgOneTemplate] != 1 || e.templateCalls["org-2/template-1"] != 1 {
		t.Fatalf("template reads=%v", e.templateCalls)
	}
}

func TestUnchangedWorkspaceNeverReadsItsTemplate(t *testing.T) {
	e := newEnv(t)
	e.setRelease(repoName, "v2.0.0", newCommit)
	e.setLastSeen("ws-1", newCommit)
	e.addWorkspaces("org-1", workspace("ws-1"))
	got := e.run(nil)
	if decision := got.only(t); decision["decision"] != "none" || len(e.templateCalls) != 0 {
		t.Fatalf("decision=%v template reads=%v", decision, e.templateCalls)
	}
}

func TestAutoApplyWorkspacesParsing(t *testing.T) {
	cases := map[string][]string{
		"":                      nil,
		" , ,":                  nil,
		"one":                   {"one"},
		" one , two,, three ,":  {"one", "two", "three"},
		"name with spaces, two": {"name with spaces", "two"},
	}
	for raw, want := range cases {
		t.Run(raw, func(t *testing.T) {
			config, err := LoadConfig(func(name string) string {
				return map[string]string{
					"TERRAKUBE_API_URL":     "http://terrakube.example.invalid",
					"TERRAKUBE_TOKEN":       terrakubeToken,
					"TERRAKUBE_ORG_IDS":     "org-1",
					"GITHUB_TOKEN":          githubToken,
					"AUTO_APPLY_WORKSPACES": raw,
				}[name]
			})
			if err != nil || strings.Join(config.AutoApplyWorkspaces, "|") != strings.Join(want, "|") {
				t.Fatalf("workspaces=%q err=%v", config.AutoApplyWorkspaces, err)
			}
		})
	}
}
