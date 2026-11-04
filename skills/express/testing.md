# Testing an Express API

How to apply [testing-standards](../testing-standards/SKILL.md) here. The principles live there.

## What carries over
These parts of [fastify-prisma, testing.md](../fastify-prisma/testing.md) do not depend on the framework, so they apply as written:
- Testcontainers PostgreSQL in Vitest `globalSetup`, `prisma migrate deploy` once, the URL through `project.provide`.
- No truncating during the run. Each test makes its own user and data.
- Builders that write through repositories.
- Counting queries to prove there is no N+1.
- A fake `clock` instead of real time.
- What a change owes (success, 400, 401, 404 for another user's resource, paging and limits).

## Test app
- `createTestApp()` in `src/tests/createTestApp.ts` builds the app with `buildApp` and test config (`parseConfig` with fixed values, never `process.env`), the test database and fakes for every vendor. It returns the app, the fakes and a `close()`.
- Vendor fakes follow the vendor interface in `src/vendors/` and live in `src/vendors/fakes/`. They keep state and can be told to fail (`failNextCall()`).

## Calling routes
Use `supertest` against the app. It needs no real port:
```ts
const response = await request(testApp.app).post(`/v1/projects/${project.id}/tasks`).send({ title: 'Ship it' })

expect(response.status).toBe(201)
expect(response.body).toMatchObject({ title: 'Ship it' })
```
- Assert on `response.body.error.code`, never on the message.
- Helpers like `authed(testApp, user)` set the auth header once, the way a client does.
- WebSocket tests are the exception: `listen(0)` and connect a real client.

## Docs test
A test walks the routes `buildApp` returns and fails if one has no `summary`.
