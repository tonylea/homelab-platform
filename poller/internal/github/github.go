package github

import (
	"context"
	"fmt"
	"net/http"
	"net/url"

	"github.com/tonylea/homelab-platform/poller/internal/apiclient"
)

const (
	compareFilesLimit = 300
	tagsPageSize      = 100
	statusBehind      = "behind"
)

type Client struct {
	api apiclient.Client
}

type Changes struct {
	Paths     []string
	Truncated bool
	Behind    bool
}

type Tag struct {
	Name   string
	Commit string
}

func New(baseURL, token string, httpClient *http.Client) *Client {
	return &Client{api: apiclient.Client{
		BaseURL: baseURL,
		Token:   token,
		HTTP:    httpClient,
		Headers: map[string]string{
			"Accept":               "application/vnd.github+json",
			"X-GitHub-Api-Version": "2022-11-28",
			"User-Agent":           "repo-poller",
		},
	}}
}

func (c *Client) Tags(ctx context.Context, owner, repo string) ([]Tag, error) {
	var all []Tag
	for page := 1; ; page++ {
		var response []struct {
			Name   string `json:"name"`
			Commit struct {
				SHA string `json:"sha"`
			} `json:"commit"`
		}
		request := apiclient.Request{
			Method:   http.MethodGet,
			Path:     repoPath(owner, repo) + "/tags",
			RawQuery: fmt.Sprintf("per_page=%d&page=%d", tagsPageSize, page),
		}
		if err := c.api.Do(ctx, request, &response); err != nil {
			return nil, err
		}
		for _, row := range response {
			if row.Commit.SHA == "" {
				return nil, fmt.Errorf("tag %s has no commit sha", row.Name)
			}
			all = append(all, Tag{Name: row.Name, Commit: row.Commit.SHA})
		}
		if len(response) < tagsPageSize {
			return all, nil
		}
	}
}

func (c *Client) ChangesBetween(ctx context.Context, owner, repo, base, head string) (Changes, error) {
	path := repoPath(owner, repo) + "/compare/" + url.PathEscape(base) + "..." + url.PathEscape(head)
	var response struct {
		Status string `json:"status"`
		Files  []struct {
			Filename         string `json:"filename"`
			PreviousFilename string `json:"previous_filename"`
		} `json:"files"`
	}
	request := apiclient.Request{Method: http.MethodGet, Path: path, RawQuery: "per_page=1"}
	if err := c.api.Do(ctx, request, &response); err != nil {
		return Changes{}, err
	}
	changes := Changes{
		Truncated: len(response.Files) >= compareFilesLimit,
		Behind:    response.Status == statusBehind,
	}
	for _, file := range response.Files {
		changes.Paths = append(changes.Paths, file.Filename)
		if file.PreviousFilename != "" {
			changes.Paths = append(changes.Paths, file.PreviousFilename)
		}
	}
	return changes, nil
}

func repoPath(owner, repo string) string {
	return "/repos/" + url.PathEscape(owner) + "/" + url.PathEscape(repo)
}
