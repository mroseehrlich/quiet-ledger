# QuietLedger

A Rails API for structured audit logging, backed by PostgreSQL.

This project started from a practical concern: audit logs tend to grow without much restraint, and over time they become difficult to query, reason about, or justify storing. Instead of treating logging as “capture everything,” this is an attempt to design a smaller system with clearer boundaries.

---

## What it does

The service records audit events with a consistent schema:

* actor (`actor_type`, `actor_id`, optional role)
* target (`target_type`, `target_id`)
* event type (`event_type`)
* event timestamp (`occurred_at`)
* structured metadata (`jsonb`)
* sensitivity flag (`contains_sensitive_context`)

It supports:

* filtering by actor, target, event type, time range, and sensitivity
* redaction of metadata (partial or full)
* time-based queries using an explicit event timestamp rather than relying on record creation time

The API is intentionally simple, but the data model is designed to stay queryable as volume grows.

---

## Design decisions

### Constrained event types

Event types are defined as a fixed set and validated at the model level. This avoids drift and keeps queries predictable (e.g. no inconsistent or misspelled event names in production data).

### JSONB metadata with minimal expectations

Metadata is stored in a `jsonb` column to allow flexibility, but the system assumes that metadata remains small and structured. The intent is to capture context (e.g. which fields changed), not full object snapshots.

A GIN index is used to support querying within metadata if needed.

### Query-driven indexing

Indexes are added based on expected access patterns:

* `(actor_type, actor_id)` and `(target_type, target_id)` for traceability
* `event_type` for categorization
* `occurred_at` for time-range queries and sorting
* `request_id` for request-level tracing
* `contains_sensitive_context` and `legal_hold` for filtering and cleanup

The goal is to support common audit queries without over-indexing.

### Explicit event time

`occurred_at` is required and distinct from `created_at`. This allows the system to represent when an event actually occurred, even if it’s recorded asynchronously or replayed.

### Redaction as a first-class operation

Metadata can be redacted after creation, either selectively or entirely. Redaction updates the stored payload and sets a `redacted_at` timestamp.

This trades some historical completeness for reduced long-term exposure of sensitive data.

---

## API

```id="40rs7s"
GET    /api/v1/audit_events
GET    /api/v1/audit_events/:id
POST   /api/v1/audit_events
POST   /api/v1/audit_events/:id/redact
```

Filtering is handled through query parameters (e.g. `event_type`, `actor_id`, `target_type`, `from`, `to`, `contains_sensitive_context`).

---

## Example

```json id="p4gm0r"
{
  "event_type": "record_updated",
  "actor_type": "User",
  "actor_id": 1,
  "target_type": "Account",
  "target_id": 42,
  "occurred_at": "2026-04-06T18:30:00Z",
  "metadata": {
    "changed_fields": ["status"],
    "source": "admin_panel"
  },
  "contains_sensitive_context": false
}
```

---

## Running locally

```bash id="3lqz9k"
bundle install
bin/rails db:create db:migrate
bin/rails server
```

---

## What this does not try to solve

* full historical reconstruction of records
* strict per-event metadata schemas
* immutability guarantees or tamper-proof logging
* full compliance tooling

Those are valid directions, but they introduce additional complexity and tradeoffs that didn’t feel necessary for this system.

---

## Notes

The implementation is straightforward Rails (models, scopes, service objects), but the focus is on how the data is shaped and queried.

Most of the work is deciding what to record, what to exclude, and how to keep the system useful without letting it accumulate unnecessary detail.

---

## Key files

* `app/models/audit_event.rb`
  Core data model, including validation rules, query scopes, and normalization of event types.

* `app/controllers/api/v1/audit_events_controller.rb`
  API endpoints for creating, querying, and redacting audit events, with basic filtering and error handling.

* `app/services/audit_event_redactor.rb`
  Encapsulates redaction logic, supporting both selective field removal and full metadata clearing.

* `db/migrate/*create_audit_events.rb`
  Table definition, including JSONB metadata and indexes based on expected query patterns.

---

## Example queries

Recent activity:

```id="h3s6nj"
GET /api/v1/audit_events?limit=50
```

Events for a specific actor:

```id="h9x9o9"
GET /api/v1/audit_events?actor_type=User&actor_id=1
```

Time range filtering:

```id="vhl5rj"
GET /api/v1/audit_events?from=2026-04-01&to=2026-04-06
```

Sensitive events only:

```id="3jxg1y"
GET /api/v1/audit_events?contains_sensitive_context=true
```

Selective redaction:

```id="ywbz2j"
POST /api/v1/audit_events/1/redact
{
  "fields": ["note"]
}
```
