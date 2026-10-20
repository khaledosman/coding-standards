# Testing a Fastify and Prisma API

How to apply [testing-standards](../testing-standards/SKILL.md) here. The principles live there.

| Kind | Covers | Runs against |
|---|---|---|
| Unit | pure logic with many cases | nothing (no database, no network) |
| Integration | routes, socket gateways, webhooks, jobs | real PostgreSQL, fake vendors |

## Setup
- Integration tests use a real PostgreSQL through Testcontainers, locally and in CI. Start it once in Vitest `globalSetup` and run `prisma migrate deploy` once per test run.
- Each test file gets a clean database: truncate all tables (`TRUNCATE ... RESTART IDENTITY CASCADE`) in `beforeAll`. Each test creates its own user with a unique email.
- Build the app with fakes: `buildApp({ config, db, vendors: fakeVendors, clock, emailSender: fakeEmail })`.
- Call routes with `app.inject({ method, url, headers, payload })`. No real port, except for WebSocket tests.
- Helpers in `src/tests/helpers.ts` act like a client: `createUser(app)` signs up through the real auth routes and returns the bearer token, `authed(app, user)` sends requests with it.
- Builders in `src/tests/builders.ts` create data through repositories, so it is real and valid.

## WebSockets
Start `buildApp()` with `app.listen({ port: 0 })` and connect a real WebSocket client with a ticket. Close the app in `afterAll`.

## Counting queries
To prove a list has no N+1, create the Prisma client with `log: [{ emit: "event", level: "query" }]` in tests, count `$on("query")` events around the request, and assert the count stays the same with 2 rows and with 20.

## Time
Pass a fake `clock` to `buildApp` and move it forward. Never wait on real time for expiries or jobs.

## What a change owes
- New route: success, validation error (400), no token (401), another user's resource (404).
- List endpoint: pagination, max `limit`, another user's rows never appear, the query count does not grow with rows.
- Webhook: valid, bad signature, old timestamp, duplicate event. Sign payloads with the test secret the same way the provider does.
