package terrakube

import (
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"net/http"
	"net/url"

	"github.com/tonylea/homelab-platform/poller/internal/apiclient"
)

const (
	apiPrefix         = "/api/v1"
	workspacePageSize = 100
	jsonAPIType       = "application/vnd.api+json"
)

type Client struct {
	api apiclient.Client
}

type Workspace struct {
	ID              string
	Name            string
	Source          string
	Branch          string
	Folder          string
	DefaultTemplate string
	Locked          bool
	Deleted         bool
}

func New(baseURL, token string, httpClient *http.Client) *Client {
	return &Client{api: apiclient.Client{
		BaseURL: baseURL,
		Token:   token,
		HTTP:    httpClient,
	}}
}

func RefusesAccess(err error) bool {
	var statusErr *apiclient.StatusError
	if !errors.As(err, &statusErr) {
		return false
	}
	return statusErr.Code == http.StatusUnauthorized || statusErr.Code == http.StatusForbidden
}

func (c *Client) Workspaces(ctx context.Context, org string) ([]Workspace, error) {
	var all []Workspace
	for page := 1; ; page++ {
		var response struct {
			Data []struct {
				ID         string `json:"id"`
				Attributes struct {
					Name            string `json:"name"`
					Source          string `json:"source"`
					Branch          string `json:"branch"`
					Folder          string `json:"folder"`
					DefaultTemplate string `json:"defaultTemplate"`
					Locked          bool   `json:"locked"`
					Deleted         bool   `json:"deleted"`
				} `json:"attributes"`
			} `json:"data"`
		}
		request := apiclient.Request{
			Method:   http.MethodGet,
			Path:     orgPath(org) + "/workspace",
			RawQuery: fmt.Sprintf("page[number]=%d&page[size]=%d", page, workspacePageSize),
		}
		if err := c.api.Do(ctx, request, &response); err != nil {
			return nil, err
		}
		for _, row := range response.Data {
			all = append(all, Workspace{
				ID:              row.ID,
				Name:            row.Attributes.Name,
				Source:          row.Attributes.Source,
				Branch:          row.Attributes.Branch,
				Folder:          row.Attributes.Folder,
				DefaultTemplate: row.Attributes.DefaultTemplate,
				Locked:          row.Attributes.Locked,
				Deleted:         row.Attributes.Deleted,
			})
		}
		if len(response.Data) < workspacePageSize {
			return all, nil
		}
	}
}

func (c *Client) LastSeenCommit(ctx context.Context, org, workspaceID string) (string, error) {
	var response struct {
		Data []struct {
			Attributes struct {
				CommitID string `json:"commitId"`
			} `json:"attributes"`
		} `json:"data"`
	}
	request := apiclient.Request{
		Method:   http.MethodGet,
		Path:     orgPath(org) + "/workspace/" + url.PathEscape(workspaceID) + "/job",
		RawQuery: "sort=-id&fields[job]=commitId,status",
	}
	if err := c.api.Do(ctx, request, &response); err != nil {
		return "", err
	}
	if len(response.Data) == 0 {
		return "", nil
	}
	return response.Data[0].Attributes.CommitID, nil
}

type jobBody struct {
	Data struct {
		Type       string `json:"type"`
		Attributes struct {
			TemplateReference string `json:"templateReference"`
			CommitID          string `json:"commitId"`
		} `json:"attributes"`
		Relationships struct {
			Workspace struct {
				Data struct {
					Type string `json:"type"`
					ID   string `json:"id"`
				} `json:"data"`
			} `json:"workspace"`
		} `json:"relationships"`
	} `json:"data"`
}

func (c *Client) CreateJob(ctx context.Context, org, workspaceID, templateID, commitID string) (string, error) {
	var body jobBody
	body.Data.Type = "job"
	body.Data.Attributes.TemplateReference = templateID
	body.Data.Attributes.CommitID = commitID
	body.Data.Relationships.Workspace.Data.Type = "workspace"
	body.Data.Relationships.Workspace.Data.ID = workspaceID
	encoded, err := json.Marshal(body)
	if err != nil {
		return "", fmt.Errorf("encode job: %w", err)
	}

	var response struct {
		Data struct {
			ID string `json:"id"`
		} `json:"data"`
	}
	request := apiclient.Request{
		Method:      http.MethodPost,
		Path:        orgPath(org) + "/job",
		ContentType: jsonAPIType,
		Body:        encoded,
	}
	if err := c.api.Do(ctx, request, &response); err != nil {
		return "", err
	}
	return response.Data.ID, nil
}

func orgPath(org string) string {
	return apiPrefix + "/organization/" + url.PathEscape(org)
}
