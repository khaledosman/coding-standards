---
name: backend-standards
description: Rules for backend services in any language: layers, API design, database, security, performance, logging, paid API metering. Use when you write or review server code, queries, migrations or jobs.
---

# Backend Standards

A backend is a thin edge over business logic over data access. The database does the data work. Every input is checked, every user sees only their own data, and nothing grows without a limit.

These rules hold in any language or framework. Stack skills add the tool-specific parts. Also apply [code-standards](../code-standards/SKILL.md), and [testing-standards](../testing-standards/SKILL.md) for tests.

## Critical rules

**Always**
- Keep the layers: controllers > services > repositories. Controllers are thin: validate, authenticate, call one service method, map the result. All business logic is in services, which never know about HTTP. Database access only in repositories. See [structure.md](structure.md).
- Services and repositories throw domain errors with a code and a message. Only the entrypoint (HTTP error handler, GraphQL resolver, socket gateway, CLI, job runner) maps the code for its transport. See [structure.md](structure.md).
- Validate every request body, param, query and socket message with a schema. Declare response schemas too. See [api-design.md](api-design.md).
- Let the database filter, sort, paginate, count, aggregate and join. Select only the columns you need. See [database.md](database.md).
- Batch database work: one query for many ids, bulk inserts, bulk updates, nested selects or joins.
- Every list endpoint is paginated with a hard max page size.
- Every query on user data includes the authenticated user id in its `where`. Another user's row returns 404. See [security.md](security.md).
- Every call to a paid API reserves from the user's balance first, then settles or releases on every exit path. See [metered-usage.md](metered-usage.md).
- Every schema change ships with a migration in the same change.
- Read config in one place at startup, validate it, and fail closed. Never read environment variables anywhere else.

**Never**
- A database call inside a loop or inside a map over rows (N+1).
- Load rows to filter, sort, count or sum them in application code.
- A vendor, payment or any network call inside a database transaction.
- Read-then-write for balances or anything money-like. Use one conditional update.
- Take the user id (or any ownership field) from the request body, query or a socket message.
- Log secrets, tokens, emails, user content, prompts or audio. See [observability.md](observability.md).
- HTTP status codes or other transport details in services, repositories or domain models.
- SQL built from strings. Always parameterized.
- Block the event loop or request thread with slow sync work. See [performance.md](performance.md).

## Topic files
Load only the ones your task touches.
- [structure.md](structure.md): layers, errors stay in their layer, thin controllers, services outside the transport, dependency injection, transactions, config, startup, health and shutdown
- [api-design.md](api-design.md): paths, methods (PUT vs PATCH), query params, schemas, response shape, pagination, errors and status codes, generated docs
- [database.md](database.md): schema rules, N+1, letting the database do the work, indexes, atomic updates, transactions, migrations, connections
- [security.md](security.md): identity and ownership, auth sessions, one-time codes, passkeys, socket tickets, CORS and headers, rate limits, webhooks, AI input and output, secrets, data minimization, dependencies, outbound requests (SSRF), file uploads, parsing untrusted data, passwords, database access
- [performance.md](performance.md): event loop, concurrency, bounded memory, caching, HTTP, streaming, measuring
- [observability.md](observability.md): logging, the never-log list, redaction, request ids, error tracking without personal data, alerts
- [metered-usage.md](metered-usage.md): reserve, call, settle or release for paid APIs, ledger, prices, fail closed, background jobs, tests owed
