---
name: express
description: Express 5 rules on top of backend-standards. Express is the default HTTP framework for new Node backends. Use when you write or review Express apps, routes, middleware, error handling or their tests.
---

# Express

How to apply [backend-standards](../backend-standards/SKILL.md) with Express 5. The rules (layers, API design, database, security) live there. This skill covers only how Express does it.

Express is the default HTTP framework for a new Node backend. A project that already uses Fastify keeps it and follows [fastify-prisma](../fastify-prisma/SKILL.md).

Also apply [typescript](../typescript/SKILL.md), and [testing-standards](../testing-standards/SKILL.md) for tests. For the database, follow [fastify-prisma, prisma.md](../fastify-prisma/prisma.md): its Prisma rules do not depend on the HTTP framework.

## Critical rules

**Always**
- Express 5. It sends a rejected promise from an async handler to the error middleware, so handlers need no `try`/`catch` and no wrapper library.
- `buildApp(deps)` in `app.ts` builds the whole app with no I/O and returns it. `server.ts` loads config, calls it, connects and listens. Tests call `buildApp` too. See [express.md](express.md).
- Every route goes through one `defineRoute` helper that holds its Zod schemas (params, query, body, success response), its `summary` and its error statuses. The handler only sees parsed input. See [express.md](express.md).
- Check the response against its schema before sending. A response that does not match is a `500`, never a `400`.
- A controller is a function `<domain>Controller(deps): Route[]` that gets its services as arguments. `buildApp` builds the services and registers the routes.
- One error middleware, registered last, is the only place that maps `AppError` codes to HTTP statuses. A not-found middleware sits right before it.
- Generate OpenAPI from the same route schemas with `zod-openapi`, and serve it with Scalar.
- Middleware in this order: docs, request logger, `helmet`, `cors`, body parser, health routes, rate limiter, API routes, not found, errors. See [express.md](express.md).
- `request.log` from `pino-http` inside requests. Never `console.log`.
- Route tests go through HTTP with `supertest` against `buildApp`, on a real PostgreSQL. See [testing.md](testing.md).

**Never**
- Read `request.body`, `request.query` or `request.params` without the route schema.
- Build an error response in a handler (`response.status(404).json(...)`). Throw an `AppError`.
- Pass services through `app.locals`, `request.app` or module singletons. The Prisma client is the only singleton.
- `express-validator`, `joi`, `celebrate` or hand-written checks. Zod only.
- `express-async-errors`, or `next(error)` callbacks in async handlers. Express 5 does this.
- `process.env` outside `src/config.ts`.
- `body-parser` as its own package. Use `express.json()` with a size `limit`.

## Topic files
- [express.md](express.md): files, app factory, the `defineRoute` helper, controllers, error middleware, middleware order, OpenAPI and Scalar, CORS, helmet, rate limits, pino and redaction, Express 5 changes, running, shutdown
- [testing.md](testing.md): `createTestApp` with fakes, `supertest`, what carries over from the Fastify testing guide
