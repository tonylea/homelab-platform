package semaphore

import (
	"context"
	"encoding/json"
	"fmt"
	"net/http"
	"strings"

	"github.com/tonylea/homelab-platform/poller/internal/apiclient"
)

const (
	apiSuffix   = "/api"
	listOrder   = "sort=name&order=asc"
	contentType = "application/json"
)

const (
	StatusWaiting             = "waiting"
	StatusStarting            = "starting"
	StatusWaitingConfirmation = "waiting_confirmation"
	StatusConfirmed           = "confirmed"
	StatusRunning             = "running"
	StatusStopping            = "stopping"
)

type Client struct {
	api apiclient.Client
}

type Project struct {
	ID   int    `json:"id"`
	Name string `json:"name"`
}

type Repository struct {
	ID        int    `json:"id"`
	Name      string `json:"name"`
	GitURL    string `json:"git_url"`
	GitBranch string `json:"git_branch"`
}

type Task struct {
	ID         int    `json:"id"`
	Status     string `json:"status"`
	CommitHash string `json:"commit_hash"`
}

func New(baseURL, token string, httpClient *http.Client) *Client {
	return &Client{api: apiclient.Client{
		BaseURL: strings.TrimRight(baseURL, "/") + apiSuffix,
		Token:   token,
		HTTP:    httpClient,
	}}
}

func RefusesAccess(err error) bool {
	return apiclient.RefusesAccess(err)
}

func (t Task) InProgress() bool {
	switch t.Status {
	case StatusWaiting, StatusStarting, StatusWaitingConfirmation, StatusConfirmed, StatusRunning, StatusStopping:
		return true
	}
	return false
}

func LastSeenCommit(tasksNewestFirst []Task) string {
	for _, task := range tasksNewestFirst {
		if task.CommitHash != "" {
			return task.CommitHash
		}
	}
	return ""
}

func (c *Client) Projects(ctx context.Context) ([]Project, error) {
	var projects []Project
	err := c.api.Do(ctx, apiclient.Request{Method: http.MethodGet, Path: "/projects"}, &projects)
	return projects, err
}

func (c *Client) Repositories(ctx context.Context, projectID int) ([]Repository, error) {
	var repositories []Repository
	request := apiclient.Request{Method: http.MethodGet, Path: projectPath(projectID) + "/repositories", RawQuery: listOrder}
	err := c.api.Do(ctx, request, &repositories)
	return repositories, err
}

func (c *Client) Templates(ctx context.Context, projectID int) ([]Template, error) {
	var templates []Template
	request := apiclient.Request{Method: http.MethodGet, Path: projectPath(projectID) + "/templates", RawQuery: listOrder}
	err := c.api.Do(ctx, request, &templates)
	return templates, err
}

func (c *Client) LatestTasks(ctx context.Context, projectID, templateID int) ([]Task, error) {
	var tasks []Task
	request := apiclient.Request{
		Method: http.MethodGet,
		Path:   fmt.Sprintf("%s/templates/%d/tasks/last", projectPath(projectID), templateID),
	}
	err := c.api.Do(ctx, request, &tasks)
	return tasks, err
}

func (c *Client) CreateTask(ctx context.Context, projectID, templateID int, commitHash, message string) (int, error) {
	body, err := json.Marshal(struct {
		TemplateID int    `json:"template_id"`
		CommitHash string `json:"commit_hash"`
		Message    string `json:"message"`
	}{templateID, commitHash, message})
	if err != nil {
		return 0, fmt.Errorf("encode task: %w", err)
	}
	var created struct {
		ID int `json:"id"`
	}
	request := apiclient.Request{
		Method:      http.MethodPost,
		Path:        projectPath(projectID) + "/tasks",
		ContentType: contentType,
		Body:        body,
	}
	if err := c.api.Do(ctx, request, &created); err != nil {
		return 0, err
	}
	return created.ID, nil
}

func projectPath(projectID int) string {
	return fmt.Sprintf("/project/%d", projectID)
}
