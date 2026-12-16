package release

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"net/http/httptest"
	"strconv"
	"strings"
	"sync"
	"testing"

	"github.com/tonylea/homelab-platform/poller/internal/github"
	"github.com/tonylea/homelab-platform/poller/internal/source"
)

const (
	oldCommit = "1111111111111111111111111111111111111111"
	newCommit = "2222222222222222222222222222222222222222"
)

var infra = source.Repository{Owner: "acme", Name: "infra"}

type tag struct {
	Name   string            `json:"name"`
	Commit map[string]string `json:"commit"`
}

func tagAt(name, sha string) tag {
	return tag{Name: name, Commit: map[string]string{"sha": sha}}
}

type compareReply struct {
	status int
	state  string
	files  []string
}

type fakeGitHub struct {
	t *testing.T

	mu           sync.Mutex
	tags         map[string][]tag
	tagStatus    map[string]int
	tagCalls     map[string]int
	compares     map[string]compareReply
	compareCalls []string
}

func newFakeGitHub(t *testing.T) (*fakeGitHub, *github.Client) {
	t.Helper()
	f := &fakeGitHub{
		t:         t,
		tags:      map[string][]tag{},
		tagStatus: map[string]int{},
		tagCalls:  map[string]int{},
		compares:  map[string]compareReply{},
	}
	mux := http.NewServeMux()
	mux.HandleFunc("GET /repos/{owner}/{repo}/tags", f.listTags)
	mux.HandleFunc("GET /repos/{owner}/{repo}/compare/{spec}", f.compare)
	mux.HandleFunc("/", func(_ http.ResponseWriter, r *http.Request) {
		t.Errorf("unexpected request %s %s", r.Method, r.URL.Path)
	})
	server := httptest.NewServer(mux)
	t.Cleanup(server.Close)
	return f, github.New(server.URL, "fake-token", server.Client())
}

func (f *fakeGitHub) listTags(w http.ResponseWriter, r *http.Request) {
	f.mu.Lock()
	defer f.mu.Unlock()
	key := r.PathValue("owner") + "/" + r.PathValue("repo")
	f.tagCalls[key]++
	if status := f.tagStatus[key]; status != 0 {
		w.WriteHeader(status)
		return
	}
	page, _ := strconv.Atoi(r.URL.Query().Get("page"))
	size, _ := strconv.Atoi(r.URL.Query().Get("per_page"))
	if page < 1 || size != 100 {
		f.t.Errorf("bad tag paging page=%d per_page=%d", page, size)
	}
	all := f.tags[key]
	start := min((page-1)*size, len(all))
	end := min(start+size, len(all))
	rows := all[start:end]
	if rows == nil {
		rows = []tag{}
	}
	_ = json.NewEncoder(w).Encode(rows)
}

func (f *fakeGitHub) compare(w http.ResponseWriter, r *http.Request) {
	f.mu.Lock()
	defer f.mu.Unlock()
	key := r.PathValue("spec")
	f.compareCalls = append(f.compareCalls, key)
	reply, found := f.compares[key]
	if !found {
		f.t.Errorf("unexpected compare %s", key)
		w.WriteHeader(http.StatusNotFound)
		return
	}
	if reply.status != 0 {
		w.WriteHeader(reply.status)
		return
	}
	files := make([]map[string]string, len(reply.files))
	for i, name := range reply.files {
		files[i] = map[string]string{"filename": name}
	}
	state := reply.state
	if state == "" {
		state = "ahead"
	}
	_ = json.NewEncoder(w).Encode(map[string]any{"status": state, "files": files})
}

func (f *fakeGitHub) setCompare(last, release string, reply compareReply) {
	f.compares[last+"..."+release] = reply
}

func TestNewestReleaseCases(t *testing.T) {
	filler := make([]tag, 120)
	for i := range filler {
		filler[i] = tagAt(fmt.Sprintf("v1.0.%d", i), oldCommit)
	}
	exactlyOnePage := make([]tag, 100)
	for i := range exactlyOnePage {
		exactlyOnePage[i] = tagAt(fmt.Sprintf("v1.0.%d", i), oldCommit)
	}
	cases := map[string]struct {
		tags      []tag
		want      Release
		found     bool
		tagCalls  int
		tagStatus int
		wantErr   bool
	}{
		"newest by version, not list order": {
			tags: []tag{tagAt("v1.10.0", newCommit), tagAt("v1.9.0", oldCommit)}, want: Release{"v1.10.0", newCommit}, found: true, tagCalls: 1,
		},
		"list order reversed": {
			tags: []tag{tagAt("v1.9.0", oldCommit), tagAt("v1.10.0", newCommit)}, want: Release{"v1.10.0", newCommit}, found: true, tagCalls: 1,
		},
		"exactly 1.0.0 qualifies": {
			tags: []tag{tagAt("v1.0.0", newCommit)}, want: Release{"v1.0.0", newCommit}, found: true, tagCalls: 1,
		},
		"tag without a v prefix": {
			tags: []tag{tagAt("2.0.0", newCommit)}, want: Release{"2.0.0", newCommit}, found: true, tagCalls: 1,
		},
		"zero versions only": {
			tags: []tag{tagAt("v0.9.0", oldCommit), tagAt("v0.99.9", oldCommit)}, tagCalls: 1,
		},
		"no tags": {tagCalls: 1},
		"malformed tags ignored": {
			tags: []tag{tagAt("latest", oldCommit), tagAt("release-candidate", oldCommit), tagAt("v1.2.0", newCommit)}, want: Release{"v1.2.0", newCommit}, found: true, tagCalls: 1,
		},
		"prereleases ignored": {
			tags: []tag{tagAt("v3.0.0-rc.1", oldCommit), tagAt("v2.0.0", newCommit)}, want: Release{"v2.0.0", newCommit}, found: true, tagCalls: 1,
		},
		"only prereleases": {
			tags: []tag{tagAt("v3.0.0-rc.1", oldCommit)}, tagCalls: 1,
		},
		"newest on the second page": {
			tags: append(filler, tagAt("v9.0.0", newCommit)), want: Release{"v9.0.0", newCommit}, found: true, tagCalls: 2,
		},
		"exactly one full page": {
			tags: exactlyOnePage, want: Release{"v1.0.99", oldCommit}, found: true, tagCalls: 2,
		},
		"tag without a commit": {
			tags: []tag{tagAt("v1.1.0", ""), tagAt("v1.0.0", oldCommit)}, wantErr: true, tagCalls: 1,
		},
		"failure": {
			tagStatus: http.StatusInternalServerError, wantErr: true, tagCalls: 1,
		},
	}
	for name, tc := range cases {
		t.Run(name, func(t *testing.T) {
			fake, client := newFakeGitHub(t)
			fake.tags["acme/infra"] = tc.tags
			fake.tagStatus["acme/infra"] = tc.tagStatus
			got, found, err := NewTracker(client).Newest(context.Background(), infra)
			if (err != nil) != tc.wantErr || found != tc.found || got != tc.want {
				t.Fatalf("got %+v found=%v err=%v", got, found, err)
			}
			if fake.tagCalls["acme/infra"] != tc.tagCalls {
				t.Fatalf("tag calls=%d, want %d", fake.tagCalls["acme/infra"], tc.tagCalls)
			}
		})
	}
}

func TestNewestIsLookedUpOncePerRepository(t *testing.T) {
	fake, client := newFakeGitHub(t)
	fake.tags["acme/infra"] = []tag{tagAt("v1.0.0", newCommit)}
	fake.tagStatus["acme/broken"] = http.StatusBadGateway
	tracker := NewTracker(client)
	broken := source.Repository{Owner: "acme", Name: "broken"}
	for range 3 {
		if _, found, err := tracker.Newest(context.Background(), infra); !found || err != nil {
			t.Fatalf("found=%v err=%v", found, err)
		}
		if _, _, err := tracker.Newest(context.Background(), broken); err == nil {
			t.Fatalf("want the cached failure")
		}
	}
	if fake.tagCalls["acme/infra"] != 1 || fake.tagCalls["acme/broken"] != 1 {
		t.Fatalf("tag calls %v", fake.tagCalls)
	}
}

func TestDecide(t *testing.T) {
	truncated := make([]string, 300)
	for i := range truncated {
		truncated[i] = "elsewhere/file.txt"
	}
	cases := map[string]struct {
		folders  []string
		lastSeen string
		reply    *compareReply
		start    bool
		reason   string
		compares int
	}{
		"release equals last-seen": {
			folders: []string{"stacks/app"}, lastSeen: newCommit, start: false, reason: "release equals last-seen commit",
		},
		"release equals last-seen at the root": {
			folders: []string{""}, lastSeen: newCommit, start: false, reason: "release equals last-seen commit",
		},
		"no last-seen": {
			folders: []string{"stacks/app"}, start: true, reason: "no last-seen commit",
		},
		"compare fails": {
			folders: []string{"stacks/app"}, lastSeen: oldCommit, reply: &compareReply{status: http.StatusInternalServerError},
			start: true, reason: "compare failed: ", compares: 1,
		},
		"compare fails at the root": {
			folders: []string{""}, lastSeen: oldCommit, reply: &compareReply{status: http.StatusNotFound},
			start: true, reason: "compare failed: ", compares: 1,
		},
		"release behind last-seen": {
			folders: []string{"stacks/app"}, lastSeen: oldCommit, reply: &compareReply{state: "behind"},
			reason: "last-seen commit is newer than the release", compares: 1,
		},
		"release behind last-seen at the root": {
			folders: []string{""}, lastSeen: oldCommit, reply: &compareReply{state: "behind"},
			reason: "last-seen commit is newer than the release", compares: 1,
		},
		"root folder": {
			folders: []string{"stacks/a", ""}, lastSeen: oldCommit, reply: &compareReply{files: []string{"README.md"}},
			start: true, reason: "folder is the repository root", compares: 1,
		},
		"truncated": {
			folders: []string{"stacks/app"}, lastSeen: oldCommit, reply: &compareReply{files: truncated},
			start: true, reason: "compare file list is truncated", compares: 1,
		},
		"change under the folder": {
			folders: []string{"stacks/app"}, lastSeen: oldCommit, reply: &compareReply{files: []string{"stacks/app/main.tf"}},
			start: true, reason: "change under the folder", compares: 1,
		},
		"change elsewhere": {
			folders: []string{"stacks/app"}, lastSeen: oldCommit, reply: &compareReply{files: []string{"README.md"}},
			reason: "no change under the folder", compares: 1,
		},
		"diverged": {
			folders: []string{"stacks/app"}, lastSeen: oldCommit, reply: &compareReply{state: "diverged", files: []string{"stacks/app/main.tf"}},
			start: true, reason: "change under the folder", compares: 1,
		},
	}
	for name, tc := range cases {
		t.Run(name, func(t *testing.T) {
			fake, client := newFakeGitHub(t)
			if tc.reply != nil {
				fake.setCompare(tc.lastSeen, newCommit, *tc.reply)
			}
			verdict := NewTracker(client).Decide(context.Background(), infra, tc.folders, tc.lastSeen, newCommit)
			if verdict.Start != tc.start || !strings.HasPrefix(verdict.Reason, tc.reason) {
				t.Fatalf("verdict=%+v", verdict)
			}
			if len(fake.compareCalls) != tc.compares {
				t.Fatalf("compares=%v", fake.compareCalls)
			}
		})
	}
}
