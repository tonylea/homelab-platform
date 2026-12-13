package source

import (
	"net/url"
	"path"
	"strings"
)

const githubHost = "github.com"

type Repository struct {
	Owner string
	Name  string
}

func (r Repository) String() string {
	return r.Owner + "/" + r.Name
}

func ParseRepository(raw string) (Repository, bool) {
	location, ok := repositoryLocation(strings.TrimSpace(raw))
	if !ok {
		return Repository{}, false
	}
	location = strings.TrimSuffix(strings.Trim(location, "/"), ".git")
	owner, name, found := strings.Cut(location, "/")
	if !found || owner == "" || name == "" || strings.Contains(name, "/") {
		return Repository{}, false
	}
	return Repository{Owner: owner, Name: name}, true
}

func repositoryLocation(raw string) (string, bool) {
	if scpPath, found := strings.CutPrefix(raw, "git@"+githubHost+":"); found {
		return scpPath, true
	}
	parsed, err := url.Parse(raw)
	if err != nil || !strings.EqualFold(parsed.Hostname(), githubHost) {
		return "", false
	}
	if parsed.Scheme != "https" && parsed.Scheme != "ssh" {
		return "", false
	}
	return parsed.Path, true
}

func FirstBranch(raw string) string {
	first, _, _ := strings.Cut(raw, ",")
	return strings.TrimSpace(first)
}

func ParseFolders(raw string) []string {
	var folders []string
	for entry := range strings.SplitSeq(raw, ",") {
		if strings.TrimSpace(entry) == "" {
			continue
		}
		folders = append(folders, normaliseFolder(entry))
	}
	if len(folders) == 0 {
		return []string{""}
	}
	return folders
}

func normaliseFolder(entry string) string {
	trimmed := strings.Trim(strings.TrimSpace(entry), "/")
	if trimmed == "" {
		return ""
	}
	cleaned := path.Clean(trimmed)
	if cleaned == "." {
		return ""
	}
	return cleaned
}

func IncludesRoot(folders []string) bool {
	for _, folder := range folders {
		if folder == "" {
			return true
		}
	}
	return false
}

func AnyUnder(folders, changedPaths []string) bool {
	for _, folder := range folders {
		for _, changed := range changedPaths {
			if folder == "" || changed == folder || strings.HasPrefix(changed, folder+"/") {
				return true
			}
		}
	}
	return false
}
