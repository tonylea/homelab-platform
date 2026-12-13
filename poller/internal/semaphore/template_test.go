package semaphore

import (
	"encoding/json"
	"testing"
)

func TestWatchedFolder(t *testing.T) {
	cases := []struct {
		app, playbook, want string
	}{
		{"ansible", "ansible/playbooks/cluster.yml", "ansible/playbooks"},
		{"bash", "run.sh", "."},
		{"terraform", "terraform/network", "terraform/network"},
		{"tofu", "terraform/network", "terraform/network"},
		{"terragrunt", "terraform/network", "terraform/network"},
	}
	for _, c := range cases {
		if got := (Template{App: c.app, Playbook: c.playbook}).WatchedFolder(); got != c.want {
			t.Errorf("%s %s: got %q want %q", c.app, c.playbook, got, c.want)
		}
	}
}

func TestAppliesWithoutConfirmation(t *testing.T) {
	cases := []struct {
		name    string
		params  string
		want    bool
		wantErr bool
	}{
		{"absent", ``, false, false},
		{"null", `null`, false, false},
		{"empty object", `{}`, false, false},
		{"auto approve", `{"auto_approve":true}`, true, false},
		{"auto approve off", `{"auto_approve":false}`, false, false},
		{"allow only", `{"allow_auto_approve":true}`, false, false},
		{"wrong type", `{"auto_approve":"yes"}`, false, true},
		{"not an object", `"x"`, false, true},
	}
	for _, c := range cases {
		got, err := (Template{TaskParams: json.RawMessage(c.params)}).AppliesWithoutConfirmation()
		if got != c.want || (err != nil) != c.wantErr {
			t.Errorf("%s: got %v, %v", c.name, got, err)
		}
	}
}

func TestLastSeenCommitSkipsTasksWithoutOne(t *testing.T) {
	tasks := []Task{{ID: 3}, {ID: 2, CommitHash: "abc"}, {ID: 1, CommitHash: "old"}}
	if got := LastSeenCommit(tasks); got != "abc" {
		t.Fatalf("got %q", got)
	}
	if got := LastSeenCommit(nil); got != "" {
		t.Fatalf("got %q", got)
	}
}
