# Fastify

## Files
```
src/
  server.ts       loads config, buildApp, connectDb, listen, shutdown signals
  app.ts          buildApp({ config, db, readiness, ... }): registers plugins and modules
  config.ts       parses process.env with a Zod schema. The only place that reads it
  instrument.ts   error tracking setup, loaded with node --import before the app
  plugins/        db, auth, errorHandler, rateLimit, websocket
  lib/shutdown.ts the shutdown sequence
```

## Controllers are plugins
A controller is a Fastify plugin in `<domain>Controller.ts` that gets its service as an option:
```ts
export const taskController: FastifyPluginAsyncZod<{ taskService: TaskService }> = async (app, { taskService }) => {
  app.post("/v1/projects/:projectId/tasks", {
    schema: { summary: "Create a task", params: projectParamsSchema, body: createTaskSchema, response: { 201: taskSchema } },
  }, async (request, reply) => {
    const task = await taskService.createTask({ userId: request.user.id, projectId: request.params.projectId, ...request.body })
    return reply.code(201).send(toTaskResponse(task))
  })
}
```
- `buildApp` builds the services and registers each controller with them: `app.register(taskController, { taskService })`. Typed, no `decorate`.
- Set the validator and serializer compilers from `fastify-type-provider-zod` once in `buildApp`.
- Bodies use `z.strictObject` (see typescript, compiler-and-types.md).

## Error handler
- `plugins/error-handler.ts` sets `setErrorHandler`. It maps each `AppError` code to its HTTP status in one table, `HTTP_STATUS_BY_ERROR_CODE`, typed as `Record<ErrorCode, number>`, so a new code fails the build until it has a status.
- Zod validation errors become `400` with code `VALIDATION_FAILED`.
- Anything else becomes `500` with code `INTERNAL_ERROR`. Log the real error and report it to error tracking.
- Also set `setNotFoundHandler` so unknown routes use the same error shape.

## OpenAPI docs
- `@fastify/swagger` with `jsonSchemaTransform` from `fastify-type-provider-zod` generates OpenAPI 3.1 from the route schemas.
- Serve the reference page with Scalar at `/docs` and the spec at `/docs/openapi.json`. On by default except in production (a config flag such as `API_DOCS_ENABLED`).
- Do not set `tags`. Derive them from the first path segment in a transform.
- Field descriptions come from Zod `.meta({ description: "..." })`.
- A test (`api-docs.test.ts`) fails if a route has no `summary`.

## CORS, helmet, rate limits
- `@fastify/cors` with an explicit origin list from config. `credentials` off.
- `@fastify/helmet` on.
- `@fastify/compress` for JSON responses. Do not compress audio or other binary frames.
- `@fastify/rate-limit` registered globally in `app.ts`. Defaults from config (`RATE_LIMIT_MAX`, `RATE_LIMIT_WINDOW_MS`). Use `keyGenerator` to key by `request.user.id` when present, else `request.ip`. Register it with `hook: "preHandler"` so it runs after auth sets `request.user`. With the default `onRequest` hook every user is keyed by IP.
- Per-route limits: `config: { rateLimit: { max, timeWindow } }`. Health routes: `config: { rateLimit: false }`.
- Set `trustProxy` from config (`TRUST_PROXY`) when running behind a load balancer.
- 429 replies use the standard error body and send `Retry-After`.

## Logging
- Fastify's pino logger. `request.log` inside requests, `app.log` elsewhere.
- `log.info({ taskId, durationMs }, "export finished")`: fields first, short lowercase message.
- Configure `redact` in `buildApp`: `req.headers.authorization`, `req.headers.cookie`, `req.query.ticket`, and `*.email`, `*.text`, `*.content`, `*.code`. The project skill adds its own content fields.
- Return the request id as a `Request-Id` header (`requestIdHeader` and an `onSend` hook, or `genReqId`).

## WebSockets
- `@fastify/websocket`. Register socket routes like other routes, with the ticket checked in a `preValidation` hook.
- Parse every text frame with the shared Zod schema. On a bad message, close with code 1008 (policy violation).
- Set `maxPayload` so large frames close the socket.
- Use ping/pong to find dead sockets.
- Keep per-socket state in a `Map` and delete the entry in the `close` handler.

## Running
- Node runs `src/server.ts` directly. No build step. Error tracking loads first through `--import`, in every command:
  - Development: `node --import ./src/instrument.ts --watch src/server.ts`
  - Production (`start` script and the Dockerfile `CMD`): `node --import ./src/instrument.ts src/server.ts`
- `connectDb` retries with backoff up to `DB_CONNECT_ATTEMPTS` times.
- No sync calls in request paths: `readFileSync`, `pbkdf2Sync`, `zlib.*Sync`. Use the async versions. `crypto.randomBytes` for a token and a SHA-256 of a short string are fine.

## Shutdown hooks
- `lib/shutdown.ts` runs the sequence from backend-standards, structure.md once: readiness to `shuttingDown`, drain wait (`SHUTDOWN_DRAIN_MS`), `app.close()`, `$disconnect()`, hard limit `SHUTDOWN_TIMEOUT_MS`.
- Set `forceCloseConnections: "idle"` and `return503OnClosing: true`.
- Long-lived resources (sockets, jobs, vendor streams) add their cleanup with `app.addHook("preClose", ...)` or `onClose`.
