package semaphoremode

import (
	"errors"
	"fmt"

	"github.com/tonylea/homelab-platform/poller/internal/pollerenv"
)

type Config struct {
	SemaphoreAPIURL string
	SemaphoreToken  string
	GitHubToken     string
	GitHubAPIURL    string
	PushgatewayURL  string
	DryRun          bool

	AutoApplyTemplates []string
	ManualTemplates    []string
}

func LoadConfig(getenv func(string) string) (Config, error) {
	config := Config{
		SemaphoreAPIURL: getenv("SEMAPHORE_API_URL"),
		SemaphoreToken:  getenv("SEMAPHORE_TOKEN"),
		GitHubToken:     getenv("GITHUB_TOKEN"),
		GitHubAPIURL:    pollerenv.GitHubAPIURL(getenv),
		PushgatewayURL:  getenv("PUSHGATEWAY_URL"),

		AutoApplyTemplates: pollerenv.SplitList(getenv("AUTO_APPLY_TEMPLATES")),
		ManualTemplates:    pollerenv.SplitList(getenv("MANUAL_TEMPLATES")),
	}

	var problems []error
	missing := []struct {
		name    string
		missing bool
	}{
		{"SEMAPHORE_API_URL", config.SemaphoreAPIURL == ""},
		{"SEMAPHORE_TOKEN", config.SemaphoreToken == ""},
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
