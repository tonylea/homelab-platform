package terrakube_test

import (
	"context"
	"encoding/json"
	"net/http"
	"net/http/httptest"
	"slices"
	"testing"

	"github.com/tonylea/homelab-platform/poller/internal/approval"
	"github.com/tonylea/homelab-platform/poller/internal/terrakube"
)

const (
	// cspell:disable-next-line
	planApproveAndApplyTCL = "ZmxvdzoKLSB0eXBlOiAidGVycmFmb3JtUGxhbiIKICBuYW1lOiAiUGxhbiIKICBzdGVwOiAxMDAKLSB0eXBlOiAiYXBwcm92YWwiCiAgbmFtZTogIkFwcHJvdmUgQXBwbHkiCiAgc3RlcDogMTUwCiAgdGVhbTogIlRFUlJBS1VCRV9BRE1JTiIKLSB0eXBlOiAidGVycmFmb3JtQXBwbHkiCiAgbmFtZTogIkFwcGx5IgogIHN0ZXA6IDIwMAo="
	planAndApplyTCL        = "ZmxvdzoKICAtIHR5cGU6ICJ0ZXJyYWZvcm1QbGFuIgogICAgbmFtZTogIlBsYW4iCiAgICBzdGVwOiAxMDAKICAtIHR5cGU6ICJ0ZXJyYWZvcm1BcHBseSIKICAgIG5hbWU6ICJBcHBseSIKICAgIHN0ZXA6IDIwMA=="
)

func templateFrom(t *testing.T, tcl string) ([]terrakube.Step, error) {
	t.Helper()
	server := httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, _ *http.Request) {
		w.Header().Set("Content-Type", "application/vnd.api+json")
		_ = json.NewEncoder(w).Encode(map[string]any{"data": map[string]any{"attributes": map[string]any{"tcl": tcl}}})
	}))
	t.Cleanup(server.Close)
	return terrakube.New(server.URL, "fake-token", server.Client()).Template(context.Background(), "org-1", "template-1")
}

func TestRealPlanApproveAndApplyTemplatePassesTheGuard(t *testing.T) {
	steps, err := templateFrom(t, planApproveAndApplyTCL)
	want := []terrakube.Step{{Type: "terraformPlan", Number: 100}, {Type: "approval", Number: 150}, {Type: "terraformApply", Number: 200}}
	if err != nil || !slices.Equal(steps, want) {
		t.Fatalf("steps=%v err=%v", steps, err)
	}
	if err := approval.RequiredBeforeApply(steps); err != nil {
		t.Fatalf("guard rejected the template: %v", err)
	}
}

func TestRealPlanAndApplyTemplateFailsTheGuard(t *testing.T) {
	steps, err := templateFrom(t, planAndApplyTCL)
	if err != nil {
		t.Fatalf("err=%v", err)
	}
	if err := approval.RequiredBeforeApply(steps); err == nil {
		t.Fatalf("guard accepted a template with no approval")
	}
}
