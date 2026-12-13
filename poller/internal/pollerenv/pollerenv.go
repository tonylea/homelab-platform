package pollerenv

import (
	"errors"
	"strconv"
	"strings"
)

const defaultGitHubAPIURL = "https://api.github.com"

func SplitList(raw string) []string {
	var items []string
	for item := range strings.SplitSeq(raw, ",") {
		if trimmed := strings.TrimSpace(item); trimmed != "" {
			items = append(items, trimmed)
		}
	}
	return items
}

func GitHubAPIURL(getenv func(string) string) string {
	if url := getenv("GITHUB_API_URL"); url != "" {
		return url
	}
	return defaultGitHubAPIURL
}

func DryRun(getenv func(string) string) (bool, error) {
	raw := getenv("DRY_RUN")
	if raw == "" {
		return false, nil
	}
	dryRun, err := strconv.ParseBool(raw)
	if err != nil {
		return dryRun, errors.New("DRY_RUN must be true or false")
	}
	return dryRun, nil
}
