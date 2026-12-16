package stream

import (
	"context"
	"encoding/json"
	"errors"
	"log/slog"
	"webhook/internal/req"

	"github.com/redis/go-redis/v9"
)

type WebhookEvent struct {
	URL           string `json:"-"`
	TransactionID string `json:"transaction_id"`
	Status        string `json:"status,omitempty"`
	StatusURL     string `json:"status_url"`
}

func parseEvent(values map[string]any) (WebhookEvent, error) {
	url, _ := values["url"].(string)
	if url == "" {
		return WebhookEvent{}, errors.New("missing url")
	}

	txID, _ := values["transaction_id"].(string)
	status, _ := values["status"].(string)
	statusURL, _ := values["status_url"].(string)

	return WebhookEvent{
		URL:           url,
		TransactionID: txID,
		Status:        status,
		StatusURL:     statusURL,
	}, nil
}

func handleMessage(ctx context.Context, client *redis.Client, msg redis.XMessage) {
	event, err := parseEvent(msg.Values)
	if err != nil {
		slog.Error("invalid webhook event, moving to dlq", "id", msg.ID, "err", err)
		moveToDLQ(ctx, client, msg, err)
		ack(ctx, client, msg.ID)
		return
	}

	payload, err := json.Marshal(event)
	if err != nil {
		slog.Error("failed to marshal payload", "id", msg.ID, "err", err)
		moveToDLQ(ctx, client, msg, err)
		ack(ctx, client, msg.ID)
		return
	}

	slog.Info("delivering webhook", "id", msg.ID, "url", event.URL, "transaction_id", event.TransactionID)
	if err := req.RequestWebhook(ctx, event.URL, payload); err != nil {
		if ctx.Err() != nil {
			// Shutting down mid-delivery; leave unacked so it can be retried on restart
			return
		}
		slog.Error("webhook delivery failed, moving to dlq", "id", msg.ID, "url", event.URL, "err", err)
		moveToDLQ(ctx, client, msg, err)
	} else {
		slog.Info("webhook delivered", "id", msg.ID, "url", event.URL, "transaction_id", event.TransactionID)
	}

	ack(ctx, client, msg.ID)
}
