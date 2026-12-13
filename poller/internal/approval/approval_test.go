package approval

import (
	"errors"
	"testing"

	"github.com/tonylea/homelab-platform/poller/internal/terrakube"
)

func TestRequiredBeforeApply(t *testing.T) {
	cases := map[string]struct {
		flow    []terrakube.Step
		allowed bool
	}{
		"approval between plan and apply": {[]terrakube.Step{{Type: "terraformPlan", Number: 100}, {Type: "approval", Number: 150}, {Type: "terraformApply", Number: 200}}, true},
		"listed out of order":             {[]terrakube.Step{{Type: "terraformApply", Number: 200}, {Type: "approval", Number: 150}}, true},
		"approval and plan only":          {[]terrakube.Step{{Type: "terraformPlan", Number: 100}, {Type: "approval", Number: 200}}, true},
		"plan destroy is not applying":    {[]terrakube.Step{{Type: "terraformPlanDestroy", Number: 300}, {Type: "approval", Number: 100}}, true},
		"two applies, approval first":     {[]terrakube.Step{{Type: "approval", Number: 10}, {Type: "terraformApply", Number: 20}, {Type: "terraformDestroy", Number: 30}}, true},
		"no approval":                     {[]terrakube.Step{{Type: "terraformPlan", Number: 100}, {Type: "terraformApply", Number: 200}}, false},
		"plan only":                       {[]terrakube.Step{{Type: "terraformPlan", Number: 100}}, false},
		"approval after apply":            {[]terrakube.Step{{Type: "approval", Number: 300}, {Type: "terraformApply", Number: 200}}, false},
		"approval same step as apply":     {[]terrakube.Step{{Type: "approval", Number: 200}, {Type: "terraformApply", Number: 200}}, false},
		"approval between two applies":    {[]terrakube.Step{{Type: "terraformApply", Number: 100}, {Type: "approval", Number: 150}, {Type: "terraformApply", Number: 200}}, false},
		"destroy before approval":         {[]terrakube.Step{{Type: "terraformDestroy", Number: 100}, {Type: "approval", Number: 150}}, false},
		"custom scripts before approval":  {[]terrakube.Step{{Type: "customScripts", Number: 100}, {Type: "approval", Number: 150}}, false},
		"unknown type before approval":    {[]terrakube.Step{{Type: "somethingNew", Number: 100}, {Type: "approval", Number: 150}}, false},
		"empty flow":                      {nil, false},
	}
	for name, tc := range cases {
		t.Run(name, func(t *testing.T) {
			err := RequiredBeforeApply(tc.flow)
			if (err == nil) != tc.allowed {
				t.Fatalf("err=%v, allowed want %v", err, tc.allowed)
			}
		})
	}
}

func TestMissingApprovalIsNamed(t *testing.T) {
	err := RequiredBeforeApply([]terrakube.Step{{Type: "terraformApply", Number: 1}})
	if !errors.Is(err, ErrNoApproval) {
		t.Fatalf("err=%v", err)
	}
}
