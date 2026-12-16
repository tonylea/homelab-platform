package terrakubemode

import (
	"bytes"
	"encoding/base64"
	"encoding/json"
	"fmt"
	"io"
	"net/http"
	"net/http/httptest"
	"strconv"
	"strings"
	"sync"
	"testing"

	"github.com/tonylea/homelab-platform/poller/internal/terrakube"
)

const (
	terrakubeToken = "fake-terrakube-token"
	githubToken    = "fake-github-token"
)

type changedFile struct {
	Filename         string `json:"filename"`
	PreviousFilename string `json:"previous_filename,omitempty"`
}

type compareReply struct {
	status int
	state  string
	files  []changedFile
}

type tagEntry struct {
	Name   string         `json:"name"`
	Commit map[string]any `json:"commit"`
}

func tagAt(name, sha string) tagEntry {
	return tagEntry{Name: name, Commit: map[string]any{"sha": sha}}
}

type templateReply struct {
	status int
	tcl    string
}

const approvedTemplateYAML = `flow:
- type: "terraformPlan"
  name: "Plan"
  step: 100
- type: "approval"
  name: "Approve Apply"
  step: 150
  team: "TERRAKUBE_ADMIN"
- type: "terraformApply"
  name: "Apply"
  step: 200
`

const unapprovedTemplateYAML = `flow:
  - type: "terraformPlan"
    name: "Plan"
    step: 100
  - type: "terraformApply"
    name: "Apply"
    step: 200
`

type createdJob struct {
	org         string
	contentType string
	body        string
}

type env struct {
	t  *testing.T
	tk *httptest.Server
	gh *httptest.Server

	mu            sync.Mutex
	organizations map[string][]terrakube.Workspace
	listStatus    map[string]int
	jobCommits    map[string]*string
	jobsStatus    map[string]int
	createStatus  map[string]int
	tags          map[string][]tagEntry
	tagStatus     map[string]int
	compares      map[string]compareReply
	tagCalls      map[string]int
	templates     map[string]templateReply
	templateCalls map[string]int
	compareCalls  []string
	created       []createdJob
}

type result struct {
	code   int
	stderr string
	logs   []map[string]any
}

func newEnv(t *testing.T) *env {
	t.Helper()
	e := &env{
		t:             t,
		organizations: map[string][]terrakube.Workspace{},
		listStatus:    map[string]int{},
		jobCommits:    map[string]*string{},
		jobsStatus:    map[string]int{},
		createStatus:  map[string]int{},
		tags:          map[string][]tagEntry{},
		tagStatus:     map[string]int{},
		compares:      map[string]compareReply{},
		tagCalls:      map[string]int{},
		templates:     map[string]templateReply{},
		templateCalls: map[string]int{},
	}
	e.setTemplateYAML("template-1", approvedTemplateYAML)
	e.tk = httptest.NewServer(e.terrakubeHandler())
	e.gh = httptest.NewServer(e.githubHandler())
	t.Cleanup(e.tk.Close)
	t.Cleanup(e.gh.Close)
	return e
}

func (e *env) terrakubeHandler() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /api/v1/organization/{org}/workspace", e.listWorkspaces)
	mux.HandleFunc("GET /api/v1/organization/{org}/workspace/{workspace}/job", e.listJobs)
	mux.HandleFunc("POST /api/v1/organization/{org}/job", e.createJob)
	mux.HandleFunc("GET /api/v1/organization/{org}/template/{template}", e.getTemplate)
	mux.HandleFunc("/", e.unexpected)
	return mux
}

func (e *env) githubHandler() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /repos/{owner}/{repo}/tags", e.listTags)
	mux.HandleFunc("GET /repos/{owner}/{repo}/branches/{branch...}", e.refuseBranchLookup)
	mux.HandleFunc("GET /repos/{owner}/{repo}/compare/{spec}", e.compare)
	mux.HandleFunc("/", e.unexpected)
	return mux
}

func (e *env) unexpected(_ http.ResponseWriter, r *http.Request) {
	e.t.Errorf("unexpected request %s %s", r.Method, r.URL.Path)
}

func (e *env) authorised(w http.ResponseWriter, r *http.Request, token string) bool {
	if r.Header.Get("Authorization") != "Bearer "+token {
		e.t.Errorf("%s %s sent the wrong credentials", r.Method, r.URL.Path)
		w.WriteHeader(http.StatusUnauthorized)
		return false
	}
	return true
}

func (e *env) listWorkspaces(w http.ResponseWriter, r *http.Request) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if !e.authorised(w, r, terrakubeToken) {
		return
	}
	org := r.PathValue("org")
	if status := e.listStatus[org]; status != 0 {
		w.WriteHeader(status)
		return
	}
	page, _ := strconv.Atoi(r.URL.Query().Get("page[number]"))
	size, _ := strconv.Atoi(r.URL.Query().Get("page[size]"))
	if page < 1 || size != 100 {
		e.t.Errorf("bad paging page=%d size=%d", page, size)
	}
	all := e.organizations[org]
	start := min((page-1)*size, len(all))
	end := min(start+size, len(all))
	rows := []map[string]any{}
	for _, workspace := range all[start:end] {
		rows = append(rows, map[string]any{
			"type": "workspace",
			"id":   workspace.ID,
			"attributes": map[string]any{
				"name":            workspace.Name,
				"source":          workspace.Source,
				"branch":          workspace.Branch,
				"folder":          workspace.Folder,
				"defaultTemplate": workspace.DefaultTemplate,
				"locked":          workspace.Locked,
				"deleted":         workspace.Deleted,
			},
		})
	}
	writeJSON(w, map[string]any{"data": rows})
}

func (e *env) listJobs(w http.ResponseWriter, r *http.Request) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if !e.authorised(w, r, terrakubeToken) {
		return
	}
	query := r.URL.Query()
	if query.Get("sort") != "-id" || query.Get("fields[job]") != "commitId,status" || query.Has("page[size]") || query.Has("page[number]") {
		e.t.Errorf("bad job query %q", r.URL.RawQuery)
	}
	workspace := r.PathValue("workspace")
	if status := e.jobsStatus[workspace]; status != 0 {
		w.WriteHeader(status)
		return
	}
	rows := []map[string]any{}
	if commit := e.jobCommits[workspace]; commit != nil {
		rows = append(rows, map[string]any{"type": "job", "id": "1", "attributes": map[string]any{"commitId": *commit, "status": "completed"}})
	}
	writeJSON(w, map[string]any{"data": rows})
}

func (e *env) getTemplate(w http.ResponseWriter, r *http.Request) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if !e.authorised(w, r, terrakubeToken) {
		return
	}
	if r.URL.Query().Get("fields[template]") != "name,tcl" {
		e.t.Errorf("bad template query %q", r.URL.RawQuery)
	}
	key := r.PathValue("org") + "/" + r.PathValue("template")
	e.templateCalls[key]++
	reply, found := e.templates[key]
	if !found {
		e.t.Errorf("unexpected template lookup %s", key)
		w.WriteHeader(http.StatusNotFound)
		return
	}
	if reply.status != 0 {
		w.WriteHeader(reply.status)
		return
	}
	w.Header().Set("Content-Type", "application/vnd.api+json")
	_ = json.NewEncoder(w).Encode(map[string]any{"data": map[string]any{
		"type": "template", "id": r.PathValue("template"),
		"attributes": map[string]any{"name": "fake template", "tcl": reply.tcl},
	}})
}

func (e *env) setTemplateYAML(id, yaml string) {
	e.setTemplateTCL(id, base64.StdEncoding.EncodeToString([]byte(yaml)))
}

func (e *env) setTemplateTCL(id, tcl string) {
	e.templates["org-1/"+id] = templateReply{tcl: tcl}
}

func (e *env) setTemplateStatus(id string, status int) {
	e.templates["org-1/"+id] = templateReply{status: status}
}

func (e *env) createJob(w http.ResponseWriter, r *http.Request) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if !e.authorised(w, r, terrakubeToken) {
		return
	}
	body, _ := io.ReadAll(r.Body)
	var parsed struct {
		Data struct {
			Relationships struct {
				Workspace struct {
					Data struct {
						ID string `json:"id"`
					} `json:"data"`
				} `json:"workspace"`
			} `json:"relationships"`
		} `json:"data"`
	}
	_ = json.Unmarshal(body, &parsed)
	if status := e.createStatus[parsed.Data.Relationships.Workspace.Data.ID]; status != 0 {
		w.WriteHeader(status)
		return
	}
	e.created = append(e.created, createdJob{org: r.PathValue("org"), contentType: r.Header.Get("Content-Type"), body: string(body)})
	w.WriteHeader(http.StatusCreated)
	writeJSON(w, map[string]any{"data": map[string]any{"type": "job", "id": fmt.Sprintf("job-%d", len(e.created))}})
}

func (e *env) listTags(w http.ResponseWriter, r *http.Request) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if !e.authorised(w, r, githubToken) {
		return
	}
	if r.Header.Get("Accept") != "application/vnd.github+json" || r.Header.Get("X-GitHub-Api-Version") != "2022-11-28" || r.Header.Get("User-Agent") != "repo-poller" {
		e.t.Errorf("missing GitHub headers on %s", r.URL.Path)
	}
	key := r.PathValue("owner") + "/" + r.PathValue("repo")
	e.tagCalls[key]++
	if status := e.tagStatus[key]; status != 0 {
		w.WriteHeader(status)
		return
	}
	page, _ := strconv.Atoi(r.URL.Query().Get("page"))
	size, _ := strconv.Atoi(r.URL.Query().Get("per_page"))
	if page < 1 || size != 100 {
		e.t.Errorf("bad tag paging page=%d per_page=%d", page, size)
	}
	all, found := e.tags[key]
	if !found {
		e.t.Errorf("unexpected tag lookup %s", key)
		w.WriteHeader(http.StatusNotFound)
		return
	}
	start := min((page-1)*size, len(all))
	end := min(start+size, len(all))
	rows := all[start:end]
	if rows == nil {
		rows = []tagEntry{}
	}
	writeJSON(w, rows)
}

func (e *env) refuseBranchLookup(_ http.ResponseWriter, r *http.Request) {
	e.t.Errorf("poller looked up a branch: %s", r.URL.Path)
}

func (e *env) compare(w http.ResponseWriter, r *http.Request) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if !e.authorised(w, r, githubToken) {
		return
	}
	key := r.PathValue("owner") + "/" + r.PathValue("repo") + "@" + r.PathValue("spec")
	e.compareCalls = append(e.compareCalls, key)
	reply, found := e.compares[key]
	if !found {
		e.t.Errorf("unexpected compare %s", key)
		w.WriteHeader(http.StatusNotFound)
		return
	}
	if reply.status != 0 {
		w.WriteHeader(reply.status)
		return
	}
	if r.URL.RawQuery != "per_page=1" {
		e.t.Errorf("bad compare query %q", r.URL.RawQuery)
	}
	state := reply.state
	if state == "" {
		state = "ahead"
	}
	writeJSON(w, map[string]any{"status": state, "files": reply.files})
}

func writeJSON(w http.ResponseWriter, value any) {
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(value)
}

func (e *env) run(extra map[string]string) result {
	e.t.Helper()
	variables := map[string]string{
		"TERRAKUBE_API_URL": e.tk.URL,
		"TERRAKUBE_TOKEN":   terrakubeToken,
		"TERRAKUBE_ORG_IDS": "org-1",
		"GITHUB_TOKEN":      githubToken,
		"GITHUB_API_URL":    e.gh.URL,
	}
	for name, value := range extra {
		variables[name] = value
	}
	var stdout, stderr bytes.Buffer
	code := Run(func(name string) string { return variables[name] }, &stdout, &stderr)

	var logs []map[string]any
	for line := range strings.SplitSeq(strings.TrimSpace(stdout.String()), "\n") {
		if line == "" {
			continue
		}
		entry := map[string]any{}
		if err := json.Unmarshal([]byte(line), &entry); err != nil {
			e.t.Fatalf("log line is not JSON: %q", line)
		}
		logs = append(logs, entry)
	}
	return result{code: code, stderr: stderr.String(), logs: logs}
}

func (r result) decisions() []map[string]any {
	var found []map[string]any
	for _, entry := range r.logs {
		if entry["msg"] == "workspace decision" {
			found = append(found, entry)
		}
	}
	return found
}

func (r result) only(t *testing.T) map[string]any {
	t.Helper()
	decisions := r.decisions()
	if len(decisions) != 1 {
		t.Fatalf("want 1 decision, got %d: %v", len(decisions), r.logs)
	}
	return decisions[0]
}

func workspace(id string, change ...func(*terrakube.Workspace)) terrakube.Workspace {
	w := terrakube.Workspace{
		ID:              id,
		Name:            "workspace-" + id,
		Source:          "https://github.com/acme/infra.git",
		Branch:          "main",
		Folder:          "stacks/app",
		DefaultTemplate: "template-1",
	}
	for _, mutate := range change {
		mutate(&w)
	}
	return w
}

func (e *env) addWorkspaces(org string, workspaces ...terrakube.Workspace) {
	e.organizations[org] = append(e.organizations[org], workspaces...)
}

func (e *env) setTags(repo string, tags ...tagEntry) {
	e.tags[repo] = tags
}

func (e *env) setRelease(repo, tag, sha string) {
	e.setTags(repo, tagAt(tag, sha))
}

func (e *env) setBehind(repo, last, release string) {
	e.compares[repo+"@"+last+"..."+release] = compareReply{state: "behind"}
}

func (e *env) setLastSeen(workspaceID, commit string) {
	e.jobCommits[workspaceID] = &commit
}

func (e *env) setCompare(repo, last, head string, files ...changedFile) {
	e.compares[repo+"@"+last+"..."+head] = compareReply{files: files}
}

func fileNamed(names ...string) []changedFile {
	files := make([]changedFile, len(names))
	for i, name := range names {
		files[i] = changedFile{Filename: name}
	}
	return files
}

type pushedMetrics struct {
	method      string
	path        string
	contentType string
	body        string
}

type gateway struct {
	server *httptest.Server
	mu     sync.Mutex
	last   pushedMetrics
}

func newGateway(t *testing.T, status int) *gateway {
	t.Helper()
	g := &gateway{}
	g.server = httptest.NewServer(http.HandlerFunc(func(w http.ResponseWriter, r *http.Request) {
		body, _ := io.ReadAll(r.Body)
		g.mu.Lock()
		g.last = pushedMetrics{method: r.Method, path: r.URL.Path, contentType: r.Header.Get("Content-Type"), body: string(body)}
		g.mu.Unlock()
		w.WriteHeader(status)
	}))
	t.Cleanup(g.server.Close)
	return g
}

func (g *gateway) pushed() pushedMetrics {
	g.mu.Lock()
	defer g.mu.Unlock()
	return g.last
}
