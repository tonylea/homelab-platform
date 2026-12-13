package terrakube

import (
	"encoding/base64"
	"slices"
	"testing"
)

const planAndApplyTCL = "ZmxvdzoKICAtIHR5cGU6ICJ0ZXJyYWZvcm1QbGFuIgogICAgbmFtZTogIlBsYW4iCiAgICBzdGVwOiAxMDAKICAtIHR5cGU6ICJ0ZXJyYWZvcm1BcHBseSIKICAgIG5hbWU6ICJBcHBseSIKICAgIHN0ZXA6IDIwMA=="

func encoded(text string) string {
	return base64.StdEncoding.EncodeToString([]byte(text))
}

func TestParseFlowReadsTheStepsOfARealTemplate(t *testing.T) {
	steps, err := parseFlow(planAndApplyTCL)
	want := []Step{{Type: "terraformPlan", Number: 100}, {Type: "terraformApply", Number: 200}}
	if err != nil || !slices.Equal(steps, want) {
		t.Fatalf("steps=%v err=%v", steps, err)
	}
}

func TestParseFlowRejectsMalformedTemplates(t *testing.T) {
	for name, tcl := range map[string]string{
		"not base64": "***",
		"not yaml":   encoded("flow: [unclosed"),
		"no flow":    encoded("name: x"),
	} {
		t.Run(name, func(t *testing.T) {
			if steps, err := parseFlow(tcl); err == nil {
				t.Fatalf("steps=%v", steps)
			}
		})
	}
}
