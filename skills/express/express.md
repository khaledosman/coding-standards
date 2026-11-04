# Express

## Files
```
src/
  server.ts       loads config, buildApp, connectDb, listen, shutdown signals
  app.ts          buildApp({ config, db, clock, logger, readiness, ...vendors }): middleware, services, routes
  config.ts       parses process.env with a Zod schema. The only place that reads it
  instrument.ts   error tracking setup, loaded with node --import before the app
  http/
    defineRoute.ts       the route helper
    errorHandler.ts      HTTP_STATUS_BY_ERROR_CODE, error and not-found middleware
    buildApiDocument.ts  the OpenAPI document from the routes
  lib/            AppError, clock, readiness, shutdown
  modules/<domain>/      <domain>Controller, <domain>Service, <domain>Repository
```

## The route helper
Express has no schema system, so one helper adds it. A route is a plain object, which also feeds the OpenAPI document.
```ts
export const noInputSchema = z.strictObject({})

export function defineRoute<
  Params extends z.ZodObject,
  Query extends z.ZodObject,
  Body extends z.ZodType,
  Response extends z.ZodType,
>(definition: RouteDefinition<Params, Query, Body, Response>): Route {
  const handler: RequestHandler = async (request, response) => {
    const input: RouteInput<Params, Query, Body> = {
      params: definition.params.parse(request.params),
      query: definition.query.parse(request.query),
      body: definition.body.parse(request.body ?? {}),
    }
    const result = definition.success.schema.safeParse(await definition.handle(input))
    if (result.success) {
      response.status(definition.success.status).json(result.data)
    } else {
      throw new Error(`Response for ${definition.path} does not match its schema`, { cause: result.error })
    }
  }
  return { method: definition.method, path: definition.path, operation: buildOperation(definition), handler }
}
```
- `params`, `query` and `body` are required. Routes without one pass `noInputSchema`. Optional schemas need a cast to type the parsed input, and casts are not allowed.
- `params` and `query` are `z.ZodObject`, because OpenAPI parameters must be objects.
- Query strings are strings. Use `z.coerce.number()` for numbers and `.default()` for defaults.
- A `ZodError` thrown while parsing input becomes a `400` in the error middleware. The response check throws a plain `Error`, so a bug in our output is a `500`.
- Every route has a `summary`. A test fails if one is missing.

## Controllers
```ts
export function taskController(deps: Readonly<{ taskService: TaskService }>): Route[] {
  return [
    defineRoute({
      method: 'post',
      path: '/v1/projects/:projectId/tasks',
      summary: 'Create a task',
      params: projectParamsSchema,
      query: noInputSchema,
      body: createTaskSchema,
      success: { status: 201, schema: taskSchema },
      errorStatuses: [400, 404],
      handle: ({ params, body }) => deps.taskService.createTask({ projectId: params.projectId, ...body }),
    }),
  ]
}
```
- `buildApp` registers every route on a `Router`: `routes.forEach((route) => { apiRouter[route.method](route.path, route.handler) })`.
- The user id comes from the auth middleware (`request.user`), never from the input. Type it with declaration merging on `Express.Request`.

## Error middleware
- `http/errorHandler.ts` holds `HTTP_STATUS_BY_ERROR_CODE`, typed as `Record<ErrorCode, number>`, so a new code fails the build until it has a status.
- The error middleware must have four parameters `(error, request, response, next)`, or Express treats it as a normal middleware.
- `AppError` maps through the table. `ZodError` becomes `400` with code `VALIDATION_FAILED`.
- Body parser errors have a `type` starting with `entity.` (`entity.parse.failed`, `entity.too.large`). Map them to `400 VALIDATION_FAILED`.
- Anything else becomes `500` with code `INTERNAL_ERROR`. Log it with `request.log.error({ err: error }, ...)` and report it to error tracking.
- A not-found middleware before it returns `404 NOT_FOUND` in the same error shape.

## Middleware order
In `buildApp`, in this order:
1. API docs (`/docs`, `/docs/openapi.json`) when the config flag is on. They come before `helmet`, because the Scalar page loads its script from a CDN and helmet's CSP blocks it.
2. `pino-http` with `genReqId` that also sets the `Request-Id` response header.
3. `helmet()`.
4. `cors({ origin: config.WEB_ORIGINS, credentials: false })`. An explicit list, never `*`.
5. `express.json({ limit: '100kb' })`.
6. Health routes (`/health/live`, `/health/ready`), so rate limits never block them.
7. Auth, then the rate limiter (so it can key by user), then the API router.
8. Not-found middleware, then the error middleware.

Also `app.disable('x-powered-by')`, and `app.set('trust proxy', config.TRUST_PROXY)` behind a load balancer.

## OpenAPI and Scalar
- `createDocument` from `zod-openapi` builds OpenAPI 3.1 from the routes. Convert `:param` to `{param}`.
- Tags come from the first path segment after the version. Do not set them by hand.
- Serve the spec at `/docs/openapi.json` and the reference page with `@scalar/express-api-reference` at `/docs`, behind `API_DOCS_ENABLED` (off by default, so production never serves it by accident).
- Field descriptions come from Zod `.meta({ description })`.

## Rate limits
- `express-rate-limit` on the API router. Defaults from config (`RATE_LIMIT_MAX`, `RATE_LIMIT_WINDOW_MS`).
- `standardHeaders: 'draft-8'`, `legacyHeaders: false`.
- A custom `handler` sends `429` with the standard error body (`RATE_LIMITED`). The library sets `Retry-After`.
- `keyGenerator` keys by `request.user.id` when present, else by IP. That only works when the limiter runs after auth.

## Logging
- One pino logger, built in `lib/createLogger.ts`, passed to `pino-http` and to services that log.
- `redact`: `req.headers.authorization`, `req.headers.cookie`, any vendor key header (like `req.headers["x-api-key"]`), plus the project's content fields.
- `request.log.info({ taskId, durationMs }, 'export finished')`: fields first, short lowercase message.
- `pino-pretty` only in development, as a transport.

## Express 5 changes that bite
- `request.query` is a getter. Parse it, never assign to it.
- `request.body` is `undefined` when no body parser ran or there was no body. Parse `request.body ?? {}`.
- Path syntax changed: a wildcard needs a name (`/*splat`), and an optional segment is `{/:param}`. No regex strings in paths.
- `app.listen(port, callback)` passes an error to the callback when listening fails. Turn it into a rejected promise in `server.ts`.
- `response.status()` only takes a valid integer status.

## Running
Node runs `src/server.ts` directly. No build step. Error tracking loads first through `--import`:
- Development: `node --env-file-if-exists=.env --import ./src/instrument.ts --watch src/server.ts`
- Production (`start` script and the Dockerfile `CMD`): `node --import ./src/instrument.ts src/server.ts`

`connectDb` retries with backoff up to `DB_CONNECT_ATTEMPTS` times. No sync calls in request paths (see backend-standards, performance.md).

## Shutdown
`lib/runShutdown.ts` runs the sequence from backend-standards, structure.md once. Express has no shutdown helpers, so:
- Set readiness to `shuttingDown` first, so `/health/ready` returns `503`, then wait `SHUTDOWN_DRAIN_MS`.
- `server.close()` stops new connections. Call `server.closeIdleConnections()` right after, so idle keep-alive sockets do not hold the server open.
- A middleware sets `Connection: close` on responses while shutting down.
- Then `$disconnect()` the database. A hard limit (`SHUTDOWN_TIMEOUT_MS`, an `unref`'d timer) exits with code 1.
- With `node --watch`, the old process may still be draining when the new one starts, so the port can be busy for a moment. Keep `SHUTDOWN_DRAIN_MS` short in development.
