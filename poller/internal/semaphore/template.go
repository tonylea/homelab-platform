package semaphore

import (
	"encoding/json"
	"fmt"
	"path"
)

const plainTaskType = ""

type Template struct {
	ID           int             `json:"id"`
	Name         string          `json:"name"`
	App          string          `json:"app"`
	Playbook     string          `json:"playbook"`
	RepositoryID int             `json:"repository_id"`
	GitBranch    *string         `json:"git_branch"`
	Type         string          `json:"type"`
	TaskParams   json.RawMessage `json:"task_params"`
}

func (t Template) IsPlainTask() bool {
	return t.Type == plainTaskType
}

func (t Template) IsTerraformApp() bool {
	switch t.App {
	case "terraform", "tofu", "terragrunt":
		return true
	}
	return false
}

func (t Template) WatchedFolder() string {
	if t.IsTerraformApp() {
		return t.Playbook
	}
	return path.Dir(t.Playbook)
}

func (t Template) BranchOverride() string {
	if t.GitBranch == nil {
		return ""
	}
	return *t.GitBranch
}

func (t Template) AppliesWithoutConfirmation() (bool, error) {
	if len(t.TaskParams) == 0 {
		return false, nil
	}
	var params struct {
		AutoApprove bool `json:"auto_approve"`
	}
	if err := json.Unmarshal(t.TaskParams, &params); err != nil {
		return false, fmt.Errorf("parse task_params: %w", err)
	}
	return params.AutoApprove, nil
}
