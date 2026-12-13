package terrakube

import (
	"context"
	"encoding/base64"
	"errors"
	"fmt"
	"net/http"
	"net/url"

	"go.yaml.in/yaml/v3"

	"github.com/tonylea/homelab-platform/poller/internal/apiclient"
)

type Step struct {
	Type   string
	Number int
}

func (c *Client) Template(ctx context.Context, org, templateID string) ([]Step, error) {
	var response struct {
		Data struct {
			Attributes struct {
				TCL string `json:"tcl"`
			} `json:"attributes"`
		} `json:"data"`
	}
	request := apiclient.Request{
		Method:   http.MethodGet,
		Path:     orgPath(org) + "/template/" + url.PathEscape(templateID),
		RawQuery: "fields[template]=name,tcl",
	}
	if err := c.api.Do(ctx, request, &response); err != nil {
		return nil, err
	}
	return parseFlow(response.Data.Attributes.TCL)
}

func parseFlow(encoded string) ([]Step, error) {
	decoded, err := base64.StdEncoding.DecodeString(encoded)
	if err != nil {
		return nil, fmt.Errorf("decode template base64: %w", err)
	}
	var document struct {
		Flow []struct {
			Type string `yaml:"type"`
			Step *int   `yaml:"step"`
		} `yaml:"flow"`
	}
	if err := yaml.Unmarshal(decoded, &document); err != nil {
		return nil, fmt.Errorf("parse template yaml: %w", err)
	}
	if len(document.Flow) == 0 {
		return nil, errors.New("template has no flow")
	}
	steps := make([]Step, len(document.Flow))
	for i, row := range document.Flow {
		if row.Type == "" {
			return nil, fmt.Errorf("flow entry %d has no type", i)
		}
		if row.Step == nil {
			return nil, fmt.Errorf("flow entry %d has no step number", i)
		}
		steps[i] = Step{Type: row.Type, Number: *row.Step}
	}
	return steps, nil
}
