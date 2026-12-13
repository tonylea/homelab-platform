package terrakubemode

import (
	"errors"
	"fmt"
	"strconv"
	"strings"
)

const defaultGitHubAPIURL = "https://api.github.com"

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
		OrganizationIDs: splitList(getenv("TERRAKUBE_ORG_IDS")),
		GitHubToken:     getenv("GITHUB_TOKEN"),
		GitHubAPIURL:    getenv("GITHUB_API_URL"),
		PushgatewayURL:  getenv("PUSHGATEWAY_URL"),

		AutoApplyWorkspaces: splitList(getenv("AUTO_APPLY_WORKSPACES")),
	}
	if config.GitHubAPIURL == "" {
		config.GitHubAPIURL = defaultGitHubAPIURL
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

	if raw := getenv("DRY_RUN"); raw != "" {
		dryRun, err := strconv.ParseBool(raw)
		if err != nil {
			problems = append(problems, errors.New("DRY_RUN must be true or false"))
		}
		config.DryRun = dryRun
	}
	return config, errors.Join(problems...)
}

func splitList(raw string) []string {
	var items []string
	for item := range strings.SplitSeq(raw, ",") {
		if trimmed := strings.TrimSpace(item); trimmed != "" {
			items = append(items, trimmed)
		}
	}
	return items
}
