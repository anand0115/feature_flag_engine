# Feature Flag Engine

A lightweight, production-ready feature flag management system built with Rails 8. Supports hierarchical overrides (user/group), global toggles, and intelligent caching.

## Quick Start

### Prerequisites
- Ruby 3.3.1+
- PostgreSQL 12+
- Bundler

### Setup

```bash
# Clone and install dependencies
git clone <repo>
cd feature_flag_engine
bundle install

# Create and seed database
rails db:create db:migrate db:seed

# Start the server
./bin/dev
```

Server runs on `http://localhost:3000`

## Running Tests

```bash
bundle exec rspec                 # Run all specs
bundle exec rspec spec/models     # Run model specs only
bundle exec rspec --fail-fast     # Stop on first failure
```

**Test Coverage:** 19 examples covering models, services, and API endpoints.

## API Usage

### Create a Feature Flag

```bash
curl -X POST http://localhost:3000/api/v1/feature_flags \
  -H "Content-Type: application/json" \
  -d '{
    "feature_flag": {
      "name": "dark_mode",
      "global_enabled": false
    }
  }'
```

Response:
```json
{
  "id": 1,
  "name": "dark_mode",
  "global_enabled": false,
  "created_at": "2026-02-22T10:00:00Z"
}
```

### Evaluate Feature Flag

```bash
# Without overrides (uses global setting)
curl -X POST http://localhost:3000/api/v1/feature_flags/dark_mode/evaluate

# With group override
curl -X POST http://localhost:3000/api/v1/feature_flags/dark_mode/evaluate \
  -d '{"group_id": 42}'

# With user override (takes precedence)
curl -X POST http://localhost:3000/api/v1/feature_flags/dark_mode/evaluate \
  -d '{"user_id": 7, "group_id": 42}'
```

Response:
```json
{ "enabled": false }
```

### Set Overrides

```bash
# Create/update group override
curl -X POST http://localhost:3000/api/v1/feature_flags/dark_mode/override \
  -H "Content-Type: application/json" \
  -d '{
    "level": "group",
    "level_id": 42,
    "enabled": true
  }'

# Remove override
curl -X DELETE http://localhost:3000/api/v1/feature_flags/dark_mode/remove_override \
  -d '{"level": "group", "level_id": 42}'
```

### List All Flags

```bash
curl http://localhost:3000/api/v1/feature_flags
```

## Architecture

### Models
- **FeatureFlag**: Global feature definition with caching
- **FeatureOverride**: User/group-level toggles (uniqueness scoped by level+level_id)

### Services
- **Evaluator**: Hierarchical flag resolution (user → group → global)
- **OverrideManager**: CRUD operations for overrides with safety checks

### Key Features
- ✅ **Hierarchical Overrides**: User > Group > Global precedence
- ✅ **Smart Caching**: Redis cache with automatic invalidation on changes
- ✅ **Type Safety**: Enum-based level types (user/group)
- ✅ **Validation**: Uniqueness constraints prevent duplicate overrides
- ✅ **RESTful API**: Clean separation of concerns

## Design Decisions

### Tradeoffs & Why

| Decision | Tradeoff | Rationale |
|----------|----------|-----------|
| **Enum for level types** | Less flexible for new types | Type safety & database constraints; adding types requires migration but prevents invalid data |
| **In-app evaluation** | Higher server load than external service | Reduces latency; suitable for internal feature flags vs. distributed systems |
| **Cache invalidation on write** | Not evented | Simple & reliable; hooks ensure cache consistency without message queues |
| **Flat override table** | No audit trail by default | Simplicity over history; `after_action` hooks easily added for auditing |
| **No soft deletes** | Hard deletes only | Cleaner data model; soft deletes add complexity for this use case |

## Assumptions

1. **Single Rails instance or shared cache**: Uses Rails.cache (assumes Redis/Memcached for multi-instance)
2. **Integer-based IDs**: user_id/group_id expected to be integers (not UUIDs or email addresses)
3. **No auth enforcement**: API has no authentication/authorization (add via Pundit/CanCanCan)
4. **Small override table**: <100k records; consider sharding if larger
5. **Real-time evaluation**: No batch evaluation or pre-computed flags
6. **PostgreSQL**: Specific to Postgres; other DBs need migration adjustments

## Known Limitations & Rough Edges

- ⚠️ **No authentication** on endpoints—add auth middleware before production
- ⚠️ **No rate limiting** on evaluate endpoint—add middleware for high-traffic scenarios
- ⚠️ **Single-instance caching**—multi-instance setups need Redis (not SQLite cache)
- ⚠️ **No audit trail**—who changed what flag when? Add versioning if needed
- ⚠️ **No analytics**—flag usage metrics not tracked
- ⚠️ **Deprecated HTTP status**: Code uses `:unprocessable_entity` (Rails legacy); should update to `:unprocessable_content`

## Next Steps (If I Had More Time)

1. **Add authentication**: Protect endpoints with JWT or API key middleware
2. **Rate limiting**: Throttle `/evaluate` endpoint to prevent abuse
3. **Fix HTTP status**: Replace `:unprocessable_entity` with `:unprocessable_content`
4. **Comprehensive error handling**: Wrap API responses in standard error format
5. **Audit logging**: Track all flag changes with timestamps & user info
6. **Batch evaluation**: Support `POST /evaluate_many` with multiple flags
7. **Percentage-based rollout**: Add percentage-based logic (e.g., "enable for 10% of users")
8. **User segments**: Named segments (e.g., "beta_testers") instead of just IDs
9. **Admin UI**: Web dashboard for managing flags without curl commands
10. **Environment-specific overrides**: Separate flag configs per environment (staging/prod)
11. **Distributed cache (Redis)**: Replace Solid Cache with Redis for multi-instance setups
    - Add Redis connection pooling
    - Implement cache warming strategies
    - Add cache statistics/monitoring
12. **Background jobs (Sidekiq)**: Async flag evaluation & audit log persistence
    - Replace `solid_queue` with Sidekiq for better concurrency
    - Queue flag change events for async processing
    - Batch evaluate multiple users in background jobs
    - Generate flag impact reports asynchronously
13. **Context-based evaluation**: Support custom context (device type, location, subscription tier)
14. **Flag dependencies**: Flag A only enabled if Flag B is enabled
15. **Scheduled toggles**: Enable/disable flags at specific times
16. **Feature variants**: Return different values (not just true/false)
17. **Webhooks**: Notify external systems when flags change
18. **Analytics**: Track flag state changes, evaluation counts, impact metrics
19. **Observability**: Structured logging, distributed tracing, latency metrics, cache stats
20. **Integration tests**: Test with real cache backends (Redis)
21. **Performance monitoring**: Add Prometheus metrics for latency/cache hits

## Deployment

```bash
# Docker build
docker build -t feature-flag-engine:latest .

# Via Kamal
bundle exec kamal deploy
```

Uses `solid_cache`, `solid_queue`, and `solid_cable` for production simplicity (no external services needed).

## Stack

- **Rails 8.1.2** — Core framework
- **PostgreSQL** — Primary database
- **RSpec** — Testing framework
- **Puma** — Web server
- **Solid Cache** — In-process caching
- **Kamal** — Docker deployment

## AI-Based Tools Disclosure

This project utilized AI assistance for the following:

- **GitHub Copilot** — Logic guidance for the Evaluator service (hierarchical override resolution), RSpec test suite structure and assertions, and README documentation writing
- **Nature of assistance**: 
  - Logic design for flag evaluation precedence (user → group → global)
  - Debugging test failures and fixing the evaluator query logic
  - Writing comprehensive RSpec examples with proper setup/teardown
  - Structuring and drafting README sections (assumptions, tradeoffs, next steps, deployment)

---

**Last Updated:** February 22, 2026
