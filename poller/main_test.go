package main

import (
	"bytes"
	"io"
	"strings"
	"testing"
)

func TestUnknownOrMissingModeExitsWithUsage(t *testing.T) {
	for _, args := range [][]string{nil, {"Semaphore"}, {"Terrakube"}} {
		var stdout, stderr bytes.Buffer
		code := run(args, func(string) string { return "" }, &stdout, &stderr)
		if code == 0 || !strings.Contains(stderr.String(), "usage: repo-poller <semaphore|terrakube>") {
			t.Errorf("args=%v code=%d stderr=%q", args, code, stderr.String())
		}
	}
}

func TestTerrakubeModeIsDispatched(t *testing.T) {
	var stderr bytes.Buffer
	code := run([]string{"terrakube"}, func(string) string { return "" }, io.Discard, &stderr)
	if code == 0 || !strings.Contains(stderr.String(), "TERRAKUBE_API_URL") {
		t.Fatalf("code=%d stderr=%q", code, stderr.String())
	}
}

func TestSemaphoreModeIsDispatched(t *testing.T) {
	var stderr bytes.Buffer
	code := run([]string{"semaphore"}, func(string) string { return "" }, io.Discard, &stderr)
	if code == 0 || !strings.Contains(stderr.String(), "SEMAPHORE_API_URL") {
		t.Fatalf("code=%d stderr=%q", code, stderr.String())
	}
}
