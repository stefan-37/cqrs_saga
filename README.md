# CqrsSaga

A banking and money-transfer API built with **Phoenix** and **Commanded**, demonstrating **CQRS**, **Event Sourcing**, **Saga orchestration with compensation**, **multiple read projections**, **event upcasting**, and **Redis-backed idempotency**.

## Tech Stack

- **Elixir / Phoenix 1.8** — HTTP API
- **Commanded 1.4** — CQRS, Event Sourcing, Process Managers, Ecto Projections
- **PostgreSQL 17** — EventStore (write side) + Ecto read models (read side)
- **Redis 7 (`Redix`)** — Idempotency keys for transfer requests
- **Req** — Async thin webhook notifications

## Architecture & Transfer Saga Flow

Commands are validated by dedicated handlers against event-sourced aggregates (`Account` and `Transfer`) and persisted as immutable events in PostgreSQL EventStore. The `TransferMoney` Process Manager orchestrates cross-aggregate transfers and triggers compensating actions on failure, while three independent projectors maintain read models.

```mermaid
flowchart TD
    API["POST /api/accounts/:id/transfer"] --> Redis["Redis Idempotency (SET NX EX)"]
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
    ES --> P2["TransferOverview + Webhook"]
    ES --> P3["TransactionLedger"]
```

## Key Patterns

- **CQRS & Event Sourcing**: Separate write side (`Account` & `Transfer` aggregates + Command Handlers + Router) and read side (Ecto projections).
- **Saga with Compensation**: `TransferMoney` process manager withdraws from the sender, deposits to the receiver, and automatically refunds the sender + marks the transfer failed if the deposit fails (or fails directly if the withdrawal fails).
- **Multiple Independent Projections**: `AccountOverview`, `TransferOverview`, and `TransactionLedger` are all built asynchronously from the same event log.
- **Event Upcasting**: `MoneyDeposited` upcasts historical events (`balance` -> `amount`) seamlessly during replay.
- **Projection Replay**: `mix projections.reset` clears read tables, `projection_versions`, and EventStore subscriptions so projections rebuild from event `#1` without re-firing old webhooks.
- **API Idempotency**: Transfer requests reserve an `idempotency_key` in Redis (`SET NX EX`) and release it automatically if command dispatch fails.
- **Thin Async Webhooks**: `TransferOverview` fires non-blocking `Req` POST notifications (`transaction_id`, `status_url`) via `Task.Supervisor` on completion/failure, guarded against replay.

## Getting Started

### Prerequisites

- Elixir `~> 1.17`
- Docker & Docker Compose (for PostgreSQL 17 and Redis 7)

### Setup & Run

```bash
# 1. Start PostgreSQL and Redis
docker compose up -d

# 2. Install deps and set up the Ecto database
mix setup

# 3. Create and initialize the EventStore database
mix event_store.create
mix event_store.init

# 4. Start the Phoenix server
mix phx.server
```

### Tests & Useful Tasks

```bash
# Run compiler checks, formatting, and full test suite
mix precommit

# Reset all read projections (stop phx.server first, then restart to replay)
mix projections.reset
```
