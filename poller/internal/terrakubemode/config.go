package terrakubemode

import (
	"errors"
	"fmt"

	"github.com/tonylea/homelab-platform/poller/internal/pollerenv"
)

type Config struct {
	TerrakubeAPIURL string
	TerrakubeToken  string
	OrganizationIDs []string
	GitHubToken     string
	GitHubAPIURL    string
	PushgatewayURL  string
	DryRun          bool

	AutoApplyWorkspaces []string
}

func LoadConfig(getenv func(string) string) (Config, error) {
	config := Config{
		TerrakubeAPIURL: getenv("TERRAKUBE_API_URL"),
		TerrakubeToken:  getenv("TERRAKUBE_TOKEN"),
		OrganizationIDs: pollerenv.SplitList(getenv("TERRAKUBE_ORG_IDS")),
		GitHubToken:     getenv("GITHUB_TOKEN"),
		GitHubAPIURL:    pollerenv.GitHubAPIURL(getenv),
		PushgatewayURL:  getenv("PUSHGATEWAY_URL"),

		AutoApplyWorkspaces: pollerenv.SplitList(getenv("AUTO_APPLY_WORKSPACES")),
	}

	var problems []error
	missing := []struct {
		name    string
		missing bool
	}{
		{"TERRAKUBE_API_URL", config.TerrakubeAPIURL == ""},
		{"TERRAKUBE_TOKEN", config.TerrakubeToken == ""},
		{"TERRAKUBE_ORG_IDS", len(config.OrganizationIDs) == 0},
		{"GITHUB_TOKEN", config.GitHubToken == ""},
	}
	for _, variable := range missing {
		if variable.missing {
			problems = append(problems, fmt.Errorf("%s is required", variable.name))
		}
	}

	dryRun, err := pollerenv.DryRun(getenv)
	if err != nil {
		problems = append(problems, err)
	}
	config.DryRun = dryRun
	return config, errors.Join(problems...)
}
