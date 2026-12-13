package main

import (
	"fmt"
	"io"
	"os"
	"sort"
	"strings"

	"github.com/tonylea/homelab-platform/poller/internal/semaphoremode"
	"github.com/tonylea/homelab-platform/poller/internal/terrakubemode"
)

type mode func(getenv func(string) string, stdout, stderr io.Writer) int

var modes = map[string]mode{
	semaphoremode.ModeName: semaphoremode.Run,
	terrakubemode.ModeName: terrakubemode.Run,
}

func main() {
	os.Exit(run(os.Args[1:], os.Getenv, os.Stdout, os.Stderr))
}

func run(args []string, getenv func(string) string, stdout, stderr io.Writer) int {
	if len(args) == 0 || modes[args[0]] == nil {
		_, _ = fmt.Fprintf(stderr, "usage: repo-poller <%s>\n", strings.Join(modeNames(), "|"))
		return 2
	}
	return modes[args[0]](getenv, stdout, stderr)
}

func modeNames() []string {
	names := make([]string, 0, len(modes))
	for name := range modes {
		names = append(names, name)
	}
	sort.Strings(names)
	return names
}
