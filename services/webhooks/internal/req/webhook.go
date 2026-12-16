package req

import (
	"bytes"
	"context"
	"fmt"
	"io"
	"net/http"
	"time"
)

var httpClient = &http.Client{
	Timeout: 2 * time.Second,
}

func RequestWebhook(ctx context.Context, url string, payload []byte) error {
	const retryCount = 3
	var lastErr error

	for attempt := range retryCount {
		if err := sendOnce(ctx, url, payload); err == nil {
			return nil
		} else {
			lastErr = err
		}

		if attempt < retryCount-1 {
			backoff := time.Second << attempt
			select {
			case <-ctx.Done():
				return ctx.Err()
			case <-time.After(backoff):
			}
		}
	}
	return fmt.Errorf("webhook failed after %d attempts: %w", retryCount, lastErr)
}

func sendOnce(ctx context.Context, url string, payload []byte) error {
	req, err := http.NewRequestWithContext(ctx, http.MethodPost, url, bytes.NewReader(payload))
	if err != nil {
		return err
	}
	req.Header.Set("Content-Type", "application/json")

	resp, err := httpClient.Do(req)
	if err != nil {
		return err
	}
	defer resp.Body.Close()

	//allow to reuse tcp connections
	_, _ = io.Copy(io.Discard, resp.Body)

	if resp.StatusCode < 200 || resp.StatusCode >= 300 {
		return fmt.Errorf("unexpected status: %d", resp.StatusCode)
	}
	return nil
}
