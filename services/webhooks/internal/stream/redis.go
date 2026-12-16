package stream

import (
	"context"
	"errors"
	"log/slog"
	"maps"
	"os"
	"strings"
	"time"

	"github.com/redis/go-redis/v9"
)

const (
	streamName    = "webhooks:events"
	dlqStreamName = "webhooks:dlq"
	groupName     = "webhooks-workers"
)

func NewRedisClient(ctx context.Context) (*redis.Client, error) {
	addr := os.Getenv("REDIS_ADDR")
	if addr == "" {
		addr = "localhost:6379"
	}

	client := redis.NewClient(&redis.Options{
		Addr: addr,
	})
	if err := client.Ping(ctx).Err(); err != nil {
		_ = client.Close()
		return nil, err
	}
	return client, nil
}

func NewStream(ctx context.Context, client *redis.Client) error {
	if err := client.XGroupCreateMkStream(
		ctx,
		streamName,
		groupName,
		"0",
	).Err(); err != nil && !strings.Contains(err.Error(), "BUSYGROUP") {
		return err
	}
	return nil
}

func ReadStream(ctx context.Context, client *redis.Client) error {
	for {
		if ctx.Err() != nil {
			return nil
		}

		streams, err := client.XReadGroup(ctx, &redis.XReadGroupArgs{
			Group:    groupName,
			Consumer: "worker-1",
			Streams:  []string{streamName, ">"},
			Count:    10,
			Block:    2 * time.Second,
		}).Result()

		if errors.Is(err, redis.Nil) {
			continue
		}
		if err != nil {
			if ctx.Err() != nil {
				return nil
			}
			slog.Error("failed to read", "err", err)
			select {
			case <-ctx.Done():
				return nil
			case <-time.After(time.Second):
			}
			continue
		}

		for _, s := range streams {
			for _, msg := range s.Messages {
				handleMessage(ctx, client, msg)
			}
		}
	}
}

func moveToDLQ(ctx context.Context, client *redis.Client, msg redis.XMessage, deliveryErr error) {
	values := make(map[string]any, len(msg.Values)+2)
	maps.Copy(values, msg.Values)
	values["original_id"] = msg.ID
	values["error"] = deliveryErr.Error()

	if err := client.XAdd(ctx, &redis.XAddArgs{
		Stream: dlqStreamName,
		Values: values,
	}).Err(); err != nil {
		slog.Error("failed to push to dlq", "id", msg.ID, "err", err)
	}
}

func ack(ctx context.Context, client *redis.Client, id string) {
	if err := client.XAck(ctx, streamName, groupName, id).Err(); err != nil {
		slog.Error("failed to ack", "id", id, "err", err)
	}
}
