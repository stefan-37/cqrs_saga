# CqrsSaga

A banking and money-transfer system built with **Elixir/Phoenix**, **Commanded**, and **Go**, demonstrating **CQRS**, **Event Sourcing**, **Saga orchestration with compensation**, **multiple read projections**, **event upcasting**, **GraphQL with Dataloader**, **Google OAuth**, **Redis-backed idempotency**, and **reliable async webhooks over Redis Streams**.

## Tech Stack

- **Elixir / Phoenix 1.8 (`services/api`)** — REST & GraphQL (`Absinthe` + `Dataloader`) API, Google OAuth (`Ueberauth`)
- **Commanded 1.4** — CQRS, Event Sourcing, Process Managers, Ecto Projections
- **Go (`services/webhooks`)** — Redis Streams webhook delivery worker with retries and DLQ
- **PostgreSQL 17** — EventStore (write side) + Ecto read models (read side)
- **Redis 7 (`Redix` / `go-redis`)** — Transfer idempotency keys, webhook streams (`webhooks:events`, `webhooks:dlq`), and Redis Insight

## Architecture & Transfer Saga Flow

Commands are validated by dedicated handlers against event-sourced aggregates (`Account` and `Transfer`) and persisted as immutable events in PostgreSQL EventStore. The `TransferMoney` Process Manager orchestrates cross-aggregate transfers and triggers compensating actions on failure, while three independent projectors maintain read models and enqueue webhook events for the Go delivery worker.

```mermaid
flowchart TD
    API["Transfer Request"] --> Redis["Redis Idempotency (SET NX EX)"]
    Redis -->|"reserved"| Cmd["TransferMoney -> Transfer Aggregate"]
    Cmd --> PM["TransferMoney Process Manager"]

    PM --> W["WithdrawMoney (Sender)"]
    W -->|"ok"| D["DepositMoney (Receiver)"]
    W -->|"error"| F1["FailTransfer"]

    D -->|"ok"| Done["MoneyDeposited (Completed)"]
    D -->|"error"| R["RefundMoney (Sender)"]
    R --> F2["FailTransfer"]

    Done & F1 & F2 --> ES[("PostgreSQL EventStore")]

    ES --> P1["AccountOverview"]
    ES --> P2["TransferOverview"]
    ES --> P3["TransactionLedger"]

    P2 -->|"XADD"| Stream["Redis Stream (webhooks:events)"]
    Stream -->|"XREADGROUP"| Go["Go Webhook Worker (Retries + DLQ)"]
```

## Key Patterns

- **CQRS & Event Sourcing**: Separate write side (`Account` & `Transfer` aggregates + Command Handlers + Router) and read side (Ecto projections).
- **Saga with Compensation**: `TransferMoney` process manager withdraws from the sender, deposits to the receiver, and automatically refunds the sender + marks the transfer failed if the deposit fails (or fails directly if the withdrawal fails).
- **Multiple Independent Projections**: `AccountOverview`, `TransferOverview`, and `TransactionLedger` are all built asynchronously from the same event log.
- **Event Upcasting**: `MoneyDeposited` upcasts historical events (`balance` -> `amount`) seamlessly during replay.
- **Projection Replay**: `mix projections.reset` clears read tables, `projection_versions`, and EventStore subscriptions so projections rebuild from event `#1` without re-firing old webhooks.
- **API Idempotency**: Transfer requests reserve an `idempotency_key` in Redis (`SET NX EX`) and release it automatically if command dispatch fails.
- **Reliable Async Webhooks**: `TransferOverview` enqueues completion/failure events into a Redis Stream (guarded against replay), consumed by a standalone Go worker (`FROM scratch` container) with exponential backoff retries and a Dead-Letter Stream (`webhooks:dlq`).
- **GraphQL + Dataloader**: Absinthe schema with `Dataloader.Ecto` for batched account/transfer loading and authenticated mutations.
- **Authentication**: Google OAuth (`Ueberauth`) plus a `RequireAuth` plug supporting both session cookies and `Phoenix.Token` Bearer auth (toggleable in dev).

## Getting Started

### Prerequisites

- Docker & Docker Compose
- Elixir `~> 1.17` & Go (optional, for running/testing locally outside Docker)

### Setup & Run

Optionally create a `.env` file at the repo root with `GOOGLE_CLIENT_ID` and `GOOGLE_CLIENT_SECRET` for Google OAuth, then start the full stack:

```bash
docker compose up -d --build
```

Services:
- **Phoenix API & GraphiQL**: `http://localhost:4000`
- **Go Webhook Worker**: `http://localhost:8080/healthz`
- **Redis Insight**: `http://localhost:5540` (connect to host `redis`, port `6379`)

### Tests & Useful Tasks

```bash
# Run compiler checks, formatting, and full Elixir test suite
cd services/api && mix precommit

# Reset all read projections (stop api first, then restart to replay)
cd services/api && mix projections.reset
```
