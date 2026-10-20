# API Design

## Documentation
- Generate the OpenAPI spec from the route schemas. No hand-written spec, so it cannot drift from the code.
- Serve an API reference page and the spec in every environment except production, behind a config flag.
- Every route declares schemas for its params, query, body and every status it returns, including errors. Those schemas are the docs for the data, so nothing about the data is written twice.
- Every route has a short `summary` (its title in the docs). A test fails if one is missing.
- Add a `description` only when the behavior is not obvious from the summary and schemas (for example, why liveness never checks the database).
- Group routes by the first path segment, not by hand-set tags: `/v1/invoices` is grouped under "Invoices".
- Describe a field on its schema, in the shared package when clients use it. It then shows up everywhere the schema is used.

## Paths
A path names a resource. The HTTP method is the verb.
- Version prefix: `/v1`.
- Collections are plural nouns, lowercase, kebab-case for multiple words: `/v1/projects`, `/v1/projects/:projectId/tasks`.
- A resource there is only one of (for the current user) is singular: `/v1/me`, `/v1/me/settings`, `/v1/billing-account`.
- No verbs in paths: `POST /v1/projects`, never `/v1/createProject` or `/v1/projects/create`.
- Nest at most one level, for things that only exist inside their parent: `/v1/projects/:projectId/tasks`. Deeper than that, use a top-level collection with a filter: `/v1/comments?taskId=...`.
- Path params are named after the field: `:projectId`, not `:id`.
- The current user is `/v1/me`, never `/v1/users/:userId` for their own data.
- An action that is not plain CRUD becomes a noun you create: `POST /v1/exports`, `POST /v1/tasks/:taskId/assignments`.
- A change of state is an update, not an action path: archive a task with `PATCH /v1/tasks/:taskId` and `{ "status": "archived" }`, not `POST /v1/tasks/:taskId/archive`.

## Query parameters
- camelCase, like JSON fields: `?projectId=...&isArchived=true`.
- Filters use the field name they filter on.
- Sorting: `?sort=createdAt` (ascending) or `?sort=-createdAt` (descending). Only the sorts the endpoint documents are accepted.
- Pagination: `cursor` and `limit` (see below).

## Methods
| Method | Use | Body | Success |
|---|---|---|---|
| GET | read, never changes data | none | `200` with the resource or list |
| POST | create, or an action that creates something | yes | `201` with the created resource |
| PUT | replace the whole resource at a known path, or create at a client-chosen id | the full resource, every field | `200` with the resource (`201` if it was created) |
| PATCH | partial update | only the fields that change | `200` with the updated resource |
| DELETE | delete | none | `204` with no body |

- PUT replaces. Fields left out of the body are reset, not kept. Use it for a whole document or settings object (`PUT /v1/me/settings`). Never use PUT for a partial update. That is PATCH.
- GET, PUT and DELETE are idempotent (safe to repeat). A PATCH is safe to repeat only when it sets absolute values (`{ "status": "done" }`), never when it adds or increments. POST is not: POSTs that create money-related records (payments, balance grants) use an idempotency key.
- The controller calls the service method for the action. Services name the business action (`archiveProject`). A plain CRUD service may use `list`, `create`, `update`, `delete`: `GET /v1/projects` calls `listProjects`, `POST /v1/projects` calls `createProject` (see code-standards, naming.md).

## Schemas
- Every route declares schemas for params, query, body and every response.
- Schemas a client also uses come from the shared package. Backend-only schemas live in `<domain>Schemas`.
- Input bounds and unknown fields follow code-standards, types-and-data.md.

## Response shape
- A single resource: the object itself.
- A list: `{ items: [...], nextCursor?: string }`.
- Fields are camelCase. IDs are strings. Times, money and absent fields follow code-standards, types-and-data.md and functions-and-data.md.
- Return only what the screen needs. Never return internal fields (hashes, secrets, vendor ids the client does not use).
- A screen that needs data from several tables gets one endpoint that returns it, joined by the database. The client does not join several requests.

## Pagination
- Cursor-based: `?cursor=<opaque>&limit=<n>`.
- Default `limit` 20, max 100. A higher `limit` is a validation error, not silently clamped.
- The cursor encodes the sort key and id, so new rows do not cause duplicates or gaps.
- Every list endpoint has a default sort that uses an index.
- Filters and search the client offers are query params handled in SQL.

## Errors
All errors use one shape:
```json
{ "error": { "code": "TASK_LIMIT_REACHED", "message": "This project already has the maximum number of tasks." } }
```
- `code` comes from the one list of error codes in the shared package (see code-standards, errors-and-async.md). The client shows translated text by code.
- `message` is for developers. It never contains internal details, stack traces, SQL or vendor responses.
- Services throw `AppError` (`code`, `message`), with no status (see structure.md, "Errors stay in their layer"). This is the HTTP case of that rule: the error handler maps each code to its HTTP status in one table (`HTTP_STATUS_BY_ERROR_CODE`) and builds the response. Controllers do not `try/catch` to build error responses.
- A new error code needs its HTTP status in that table. The type checker (or a test, in languages without one) fails until it has one.
- Unknown errors become `500` with code `INTERNAL_ERROR`, and the real error is logged.

| Status | When |
|---|---|
| 400 | validation failed |
| 401 | no valid auth session |
| 402 | not enough balance |
| 403 | logged in, but not allowed |
| 404 | not found, or belongs to someone else |
| 409 | conflict (duplicate, wrong state) |
| 422 | valid shape, but breaks a business rule |
| 429 | rate limited (send `Retry-After`) |
| 500 | unexpected error |
| 503 | a vendor is down |
