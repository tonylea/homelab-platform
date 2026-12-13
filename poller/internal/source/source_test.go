package source

import (
	"slices"
	"testing"
)

func TestParseRepository(t *testing.T) {
	valid := []string{
		"git@github.com:acme/infra.git",
		"git@github.com:acme/infra",
		"https://github.com/acme/infra.git",
		"https://github.com/acme/infra",
		"https://GitHub.com/acme/infra/",
		"ssh://git@github.com/acme/infra.git",
		"ssh://git@github.com/acme/infra",
		"  https://github.com/acme/infra.git ",
	}
	for _, raw := range valid {
		got, ok := ParseRepository(raw)
		if !ok || got != (Repository{Owner: "acme", Name: "infra"}) {
			t.Errorf("%q: got %v %v", raw, got, ok)
		}
	}
	invalid := []string{
		"",
		"https://gitlab.example.invalid/acme/infra.git",
		"git@gitlab.example.invalid:acme/infra.git",
		"http://github.com/acme/infra",
		"https://github.com/acme",
		"https://github.com/acme/infra/extra",
		"https://github.com.example.invalid/acme/infra",
		"not a url",
	}
	for _, raw := range invalid {
		if got, ok := ParseRepository(raw); ok {
			t.Errorf("%q: accepted as %v", raw, got)
		}
	}
}

func TestFirstBranch(t *testing.T) {
	cases := map[string]string{"main": "main", " main , dev": "main", "": "", " , main": "", "feat/x,main": "feat/x"}
	for raw, want := range cases {
		if got := FirstBranch(raw); got != want {
			t.Errorf("%q: got %q, want %q", raw, got, want)
		}
	}
}

func TestParseFolders(t *testing.T) {
	cases := map[string][]string{
		"":                  {""},
		"   ":               {""},
		"/":                 {""},
		".":                 {""},
		"./":                {""},
		"a":                 {"a"},
		"/a/b/ ":            {"a/b"},
		"a, /b/ ,c/d":       {"a", "b", "c/d"},
		"a,,b,":             {"a", "b"},
		"./a//b":            {"a/b"},
		"a/b/../c":          {"a/c"},
		"stacks/a, .":       {"stacks/a", ""},
		"  stacks/app  ,  ": {"stacks/app"},
	}
	for raw, want := range cases {
		if got := ParseFolders(raw); !slices.Equal(got, want) {
			t.Errorf("%q: got %q, want %q", raw, got, want)
		}
	}
}

func TestAnyUnder(t *testing.T) {
	cases := []struct {
		folders []string
		paths   []string
		want    bool
	}{
		{[]string{"a"}, []string{"a/x"}, true},
		{[]string{"a"}, []string{"a"}, true},
		{[]string{"a"}, []string{"ab/x", "b/a/x"}, false},
		{[]string{""}, []string{"anything"}, true},
		{[]string{"a", "b"}, []string{"b/c"}, true},
		{[]string{"a"}, nil, false},
	}
	for _, tc := range cases {
		if got := AnyUnder(tc.folders, tc.paths); got != tc.want {
			t.Errorf("%v %v: got %v", tc.folders, tc.paths, got)
		}
	}
}

func TestIncludesRoot(t *testing.T) {
	if !IncludesRoot([]string{"a", ""}) || IncludesRoot([]string{"a"}) {
		t.Fatal("IncludesRoot is wrong")
	}
}
