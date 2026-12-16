package semaphoremode

import (
	"bytes"
	"encoding/json"
	"io"
	"net/http"
	"net/http/httptest"
	"strconv"
	"strings"
	"sync"
	"testing"
)

const (
	semaphoreToken = "fake-semaphore-token"
	githubToken    = "fake-github-token"
)

type changedFile struct {
	Filename string `json:"filename"`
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

type project struct {
	ID   int    `json:"id"`
	Name string `json:"name"`
}

type repository struct {
	ID        int    `json:"id"`
	Name      string `json:"name"`
	GitURL    string `json:"git_url"`
	GitBranch string `json:"git_branch"`
}

type template struct {
	ID           int            `json:"id"`
	Name         string         `json:"name"`
	App          string         `json:"app"`
	Playbook     string         `json:"playbook"`
	RepositoryID int            `json:"repository_id"`
	GitBranch    *string        `json:"git_branch,omitempty"`
	Type         string         `json:"type"`
	TaskParams   map[string]any `json:"task_params,omitempty"`
}

type task struct {
	ID         int    `json:"id"`
	Status     string `json:"status"`
	CommitHash string `json:"commit_hash,omitempty"`
}

type createdTask struct {
	projectID   int
	contentType string
	body        map[string]any
}

type env struct {
	t   *testing.T
	sem *httptest.Server
	gh  *httptest.Server

	mu           sync.Mutex
	projects     []project
	projectsCode int
	repositories map[int][]repository
	templates    map[int][]template
	tasks        map[string][]task
	tasksCode    map[string]int
	createCode   map[int]int
	tags         map[string][]tagEntry
	tagStatus    map[string]int
	tagCalls     map[string]int
	compares     map[string]compareReply
	compareCalls []string
	created      []createdTask
}

type result struct {
	code   int
	stderr string
	logs   []map[string]any
}

func newEnv(t *testing.T) *env {
	t.Helper()
	e := &env{
		t:            t,
		repositories: map[int][]repository{},
		templates:    map[int][]template{},
		tasks:        map[string][]task{},
		tasksCode:    map[string]int{},
		createCode:   map[int]int{},
		tags:         map[string][]tagEntry{},
		tagStatus:    map[string]int{},
		tagCalls:     map[string]int{},
		compares:     map[string]compareReply{},
	}
	e.sem = httptest.NewServer(e.semaphoreHandler())
	e.gh = httptest.NewServer(e.githubHandler())
	t.Cleanup(e.sem.Close)
	t.Cleanup(e.gh.Close)
	return e
}

func (e *env) semaphoreHandler() http.Handler {
	mux := http.NewServeMux()
	mux.HandleFunc("GET /api/projects", e.listProjects)
	mux.HandleFunc("GET /api/project/{project}/repositories", e.listRepositories)
	mux.HandleFunc("GET /api/project/{project}/templates", e.listTemplates)
	mux.HandleFunc("GET /api/project/{project}/templates/{template}/tasks/last", e.lastTasks)
	mux.HandleFunc("POST /api/project/{project}/tasks", e.createTask)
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
		w.WriteHeader(http.StatusUnauthorized)
		return false
	}
	return true
}

func (e *env) expectListOrder(r *http.Request) {
	if r.URL.RawQuery != "sort=name&order=asc" {
		e.t.Errorf("bad list query %q", r.URL.RawQuery)
	}
}

func projectID(r *http.Request) int {
	id, _ := strconv.Atoi(r.PathValue("project"))
	return id
}

func (e *env) listProjects(w http.ResponseWriter, r *http.Request) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if !e.authorised(w, r, semaphoreToken) {
		return
	}
	if e.projectsCode != 0 {
		w.WriteHeader(e.projectsCode)
		return
	}
	writeJSON(w, orEmpty(e.projects))
}

func (e *env) listRepositories(w http.ResponseWriter, r *http.Request) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if !e.authorised(w, r, semaphoreToken) {
		return
	}
	e.expectListOrder(r)
	writeJSON(w, orEmpty(e.repositories[projectID(r)]))
}

func (e *env) listTemplates(w http.ResponseWriter, r *http.Request) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if !e.authorised(w, r, semaphoreToken) {
		return
	}
	e.expectListOrder(r)
	writeJSON(w, orEmpty(e.templates[projectID(r)]))
}

func taskKey(project, template string) string {
	return project + "/" + template
}

func (e *env) lastTasks(w http.ResponseWriter, r *http.Request) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if !e.authorised(w, r, semaphoreToken) {
		return
	}
	key := taskKey(r.PathValue("project"), r.PathValue("template"))
	if code := e.tasksCode[key]; code != 0 {
		w.WriteHeader(code)
		return
	}
	writeJSON(w, orEmpty(e.tasks[key]))
}

func (e *env) createTask(w http.ResponseWriter, r *http.Request) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if !e.authorised(w, r, semaphoreToken) {
		return
	}
	raw, _ := io.ReadAll(r.Body)
	body := map[string]any{}
	_ = json.Unmarshal(raw, &body)
	templateID, _ := body["template_id"].(float64)
	if code := e.createCode[int(templateID)]; code != 0 {
		w.WriteHeader(code)
		return
	}
	e.created = append(e.created, createdTask{projectID: projectID(r), contentType: r.Header.Get("Content-Type"), body: body})
	w.WriteHeader(http.StatusCreated)
	writeJSON(w, map[string]any{"id": 100 + len(e.created)})
}

func (e *env) listTags(w http.ResponseWriter, r *http.Request) {
	e.mu.Lock()
	defer e.mu.Unlock()
	if !e.authorised(w, r, githubToken) {
		return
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
	writeJSON(w, orEmpty(all[start:end]))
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
	state := reply.state
	if state == "" {
		state = "ahead"
	}
	writeJSON(w, map[string]any{"status": state, "files": reply.files})
}

func orEmpty[T any](items []T) []T {
	if items == nil {
		return []T{}
	}
	return items
}

func writeJSON(w http.ResponseWriter, value any) {
	w.Header().Set("Content-Type", "application/json")
	_ = json.NewEncoder(w).Encode(value)
}

func (e *env) run(extra map[string]string) result {
	e.t.Helper()
	variables := map[string]string{
		"SEMAPHORE_API_URL": e.sem.URL,
		"SEMAPHORE_TOKEN":   semaphoreToken,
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
		if entry["msg"] == "template decision" {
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

func (r result) decisionFor(t *testing.T, templateName string) map[string]any {
	t.Helper()
	for _, entry := range r.decisions() {
		if entry["template"] == templateName {
			return entry
		}
	}
	t.Fatalf("no decision for %s: %v", templateName, r.logs)
	return nil
}

const (
	repoURL  = "https://github.com/acme/infra.git"
	repoName = "acme/infra"
)

func (e *env) addProject(id int, name string) {
	e.projects = append(e.projects, project{ID: id, Name: name})
	e.repositories[id] = []repository{{ID: 1, Name: "infra", GitURL: repoURL, GitBranch: "main"}}
}

func (e *env) addTemplate(projectID int, change ...func(*template)) {
	t := template{
		ID:           len(e.templates[projectID]) + 1,
		Name:         "template-" + strconv.Itoa(len(e.templates[projectID])+1),
		App:          "ansible",
		Playbook:     "ansible/playbooks/cluster.yml",
		RepositoryID: 1,
	}
	for _, mutate := range change {
		mutate(&t)
	}
	e.templates[projectID] = append(e.templates[projectID], t)
}

func (e *env) setTasks(projectID, templateID int, tasks ...task) {
	e.tasks[taskKey(strconv.Itoa(projectID), strconv.Itoa(templateID))] = tasks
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

func (e *env) setCompare(repo, last, head string, files ...string) {
	changed := make([]changedFile, len(files))
	for i, name := range files {
		changed[i] = changedFile{Filename: name}
	}
	e.compares[repo+"@"+last+"..."+head] = compareReply{files: changed}
}

type pushedMetrics struct {
	method string
	path   string
	body   string
}

type gateway struct {
	server *httptest.Server
	mu     sync.Mutex
	last   pushedMetrics
}

func newGateway(t *testing.T) *gateway {
	t.Helper()
	g := &gateway{}
	g.server = httptest.NewServer(http.HandlerFunc(func(_ http.ResponseWriter, r *http.Request) {
		body, _ := io.ReadAll(r.Body)
		g.mu.Lock()
		g.last = pushedMetrics{method: r.Method, path: r.URL.Path, body: string(body)}
		g.mu.Unlock()
	}))
	t.Cleanup(g.server.Close)
	return g
}

func (g *gateway) pushed() pushedMetrics {
	g.mu.Lock()
	defer g.mu.Unlock()
	return g.last
}
