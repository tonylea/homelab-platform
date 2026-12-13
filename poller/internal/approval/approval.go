package approval

import (
	"errors"
	"fmt"
	"math"

	"github.com/tonylea/homelab-platform/poller/internal/terrakube"
)

const approvalStepType = "approval"

var nonApplyingStepTypes = map[string]bool{
	"terraformPlan":        true,
	"terraformPlanDestroy": true,
	approvalStepType:       true,
}

var ErrNoApproval = errors.New("template has no approval step")

func RequiredBeforeApply(flow []terrakube.Step) error {
	firstApproval, firstApply := math.MaxInt, math.MaxInt
	hasApproval := false
	for _, step := range flow {
		switch {
		case step.Type == approvalStepType:
			hasApproval = true
			firstApproval = min(firstApproval, step.Number)
		case !nonApplyingStepTypes[step.Type]:
			firstApply = min(firstApply, step.Number)
		}
	}
	if !hasApproval {
		return ErrNoApproval
	}
	if firstApproval >= firstApply {
		return fmt.Errorf("approval step %d does not come before apply-capable step %d", firstApproval, firstApply)
	}
	return nil
}
