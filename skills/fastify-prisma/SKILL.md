---
name: fastify-prisma
description: Fastify, Prisma and PostgreSQL rules on top of backend-standards. Use when you write or review Fastify routes, plugins, Prisma schema, queries, migrations or their tests.
---

# Fastify and Prisma

How to apply [backend-standards](../backend-standards/SKILL.md) with Fastify, Prisma and PostgreSQL. The rules (layers, API design, database, security) live there. This skill covers only how these tools do it.

New backends use Express (see [express](../express/SKILL.md)). This skill is for projects that already use Fastify. Its [prisma.md](prisma.md) applies to Express projects too.

Also apply [typescript](../typescript/SKILL.md), and [testing-standards](../testing-standards/SKILL.md) for tests.

## Critical rules

**Always**
- `buildApp(deps)` in `app.ts` builds the whole app with no I/O. `server.ts` loads config, calls it, connects and listens. Tests call `buildApp` too. See [fastify.md](fastify.md).
- Every route declares Zod schemas for `params`, `querystring`, `body` and `response` through `fastify-type-provider-zod`.
- Pass services to controllers as plugin options. No `decorate` for services, no global singletons except the Prisma client.
- The error handler plugin is the one place that maps `AppError` codes to HTTP statuses. See [fastify.md](fastify.md).
- Use `request.log` inside requests. Never `console.log`.
- Prisma only in repositories. Always `select` the fields you need. See [prisma.md](prisma.md).
- Repositories take the client as their first argument, typed as `Db`, so they work inside and outside a transaction.
- Every `schema.prisma` change ships with its migration folder.
- Route tests go through HTTP with `app.inject()` against a real PostgreSQL. See [testing.md](testing.md).

**Never**
- `$queryRawUnsafe` or `$executeRawUnsafe`.
- Prisma `Float` or `Decimal` for money.
- `process.env` outside `src/config.ts`.

## Topic files
- [fastify.md](fastify.md): app factory, plugins, controllers, type provider, error handler, OpenAPI and Scalar, CORS, helmet, rate limits, pino and redaction, WebSockets, running, shutdown hooks
- [prisma.md](prisma.md): schema mapping, ids and timestamps, query patterns, raw SQL, transactions and the `Db` type, migrations, the generated client
- [testing.md](testing.md): `createTestApp` with fakes, `app.inject`, Testcontainers, isolated test data, counting queries
