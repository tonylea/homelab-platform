package github

import (
	"context"
	"errors"
	"net/http"
	"net/url"
	"strings"

	"github.com/tonylea/homelab-platform/poller/internal/apiclient"
)

const compareFilesLimit = 300

type Client struct {
	api apiclient.Client
}

type Changes struct {
	Paths     []string
	Truncated bool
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

func (c *Client) BranchHead(ctx context.Context, owner, repo, branch string) (string, error) {
	var response struct {
		Commit struct {
			SHA string `json:"sha"`
		} `json:"commit"`
	}
	path := repoPath(owner, repo) + "/branches/" + escapeBranch(branch)
	if err := c.api.Do(ctx, apiclient.Request{Method: http.MethodGet, Path: path}, &response); err != nil {
		return "", err
	}
	if response.Commit.SHA == "" {
		return "", errors.New("branch head has no commit sha")
	}
	return response.Commit.SHA, nil
}

func (c *Client) ChangesBetween(ctx context.Context, owner, repo, base, head string) (Changes, error) {
	path := repoPath(owner, repo) + "/compare/" + url.PathEscape(base) + "..." + url.PathEscape(head)
	var response struct {
		Files []struct {
			Filename         string `json:"filename"`
			PreviousFilename string `json:"previous_filename"`
		} `json:"files"`
	}
	request := apiclient.Request{Method: http.MethodGet, Path: path, RawQuery: "per_page=1"}
	if err := c.api.Do(ctx, request, &response); err != nil {
		return Changes{}, err
	}
	changes := Changes{Truncated: len(response.Files) >= compareFilesLimit}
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

func escapeBranch(branch string) string {
	segments := strings.Split(branch, "/")
	for i, segment := range segments {
		segments[i] = url.PathEscape(segment)
	}
	return strings.Join(segments, "/")
}
