package apiclient

import (
	"bytes"
	"context"
	"encoding/json"
	"errors"
	"fmt"
	"io"
	"net/http"
	"strings"
)

const maxResponseBytes = 16 << 20

type Client struct {
	BaseURL string
	Token   string
	Headers map[string]string
	HTTP    *http.Client
}

type Request struct {
	Method      string
	Path        string
	RawQuery    string
	ContentType string
	Body        []byte
}

type StatusError struct {
	Method string
	Path   string
	Code   int
}

func (e *StatusError) Error() string {
	return fmt.Sprintf("%s %s: status %d", e.Method, e.Path, e.Code)
}

func RefusesAccess(err error) bool {
	var statusErr *StatusError
	if !errors.As(err, &statusErr) {
		return false
	}
	return statusErr.Code == http.StatusUnauthorized || statusErr.Code == http.StatusForbidden
}

func (c *Client) Do(ctx context.Context, request Request, out any) error {
	target := strings.TrimRight(c.BaseURL, "/") + request.Path
	if request.RawQuery != "" {
		target += "?" + request.RawQuery
	}
	httpRequest, err := http.NewRequestWithContext(ctx, request.Method, target, bytes.NewReader(request.Body))
	if err != nil {
		return fmt.Errorf("build %s %s: %w", request.Method, request.Path, err)
	}
	httpRequest.Header.Set("Authorization", "Bearer "+c.Token)
	for name, value := range c.Headers {
		httpRequest.Header.Set(name, value)
	}
	if request.ContentType != "" {
		httpRequest.Header.Set("Content-Type", request.ContentType)
	}

	response, err := c.HTTP.Do(httpRequest)
	if err != nil {
		return fmt.Errorf("%s %s: %w", request.Method, request.Path, err)
	}
	defer closeBody(response.Body)

	if response.StatusCode < 200 || response.StatusCode > 299 {
		return &StatusError{Method: request.Method, Path: request.Path, Code: response.StatusCode}
	}
	if out == nil {
		return nil
	}
	if err := json.NewDecoder(io.LimitReader(response.Body, maxResponseBytes)).Decode(out); err != nil {
		return fmt.Errorf("decode %s %s: %w", request.Method, request.Path, err)
	}
	return nil
}

func closeBody(body io.Closer) {
	_ = body.Close()
}
