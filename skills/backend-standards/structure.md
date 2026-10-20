# Structure

## Folders
Group code by domain, then by layer inside the domain (see [code-standards, modules-and-files.md](../code-standards/modules-and-files.md)):
```
src/
  server            starts the server (listen, shutdown signals)
  app               buildApp(): wires config, plugins and modules. Tests use it too.
  config            reads and validates env vars. The only place that reads them
  plugins/          cross-cutting parts: db, auth, error handler, rate limit, sockets
  modules/<domain>/
    <domain>Controller   HTTP endpoints for the domain (thin)
    <domain>Service      business logic
    <domain>Repository   database queries
    <domain>Schemas      request and response schemas used only by the backend
  vendors/
    types           one interface per outside capability
    <vendor>/       one adapter folder per vendor
    fakes/          fake adapters for tests and local dev
  jobs/             the scheduler only. Each job lives in its domain folder (<domain>/<name>Job)
  lib/              small helpers with no domain (time, ids, hashing)
```
Schemas that a client also uses live in the shared package, not in the backend.

## Layers
| Layer | Does | May use | Must not |
|---|---|---|---|
| Controller | The HTTP edge. See "Thin controllers" below | services, schemas | database, business rules, transactions, `try`/`catch` for error responses |
| Service | All business logic. Decides what happens, opens transactions | repositories, vendors, other services, pure helpers, the db handle only to open a transaction and pass it to repositories | queries with the db handle, web framework, `request`/`reply`, HTTP status codes |
| Repository | One query or a few related queries | database client | business rules, vendor calls, other repositories |
| Vendor adapter | Talks to one outside service | HTTP client, vendor SDK | database |

## Errors stay in their layer
Each layer knows only its own job. Services, repositories and domain models do not know which transport called them, so they know nothing about HTTP status codes or any other transport detail.
- Services and domain code throw (or return) a domain error with a code and a message (`AppError("TASK_NOT_FOUND", "Task not found")`). Never a status code, never a transport error type.
- Repositories report data facts only: a missing row is an absent value, a unique violation becomes a domain conflict error. Never an HTTP concept.
- Vendor adapters turn vendor errors into domain errors. Vendor error bodies never reach a client.
- Errors bubble up to the entrypoint. Only the entrypoint maps the code for its transport, in one place per transport:
  | Entrypoint | Maps the code to |
  |---|---|
  | HTTP controller | a status code and the error body, in one central error handler (see api-design.md) |
  | GraphQL resolver | an error with the code in its extensions |
  | WebSocket gateway | an error message or a close code |
  | CLI or script | an exit code and a message on stderr |
  | Background job | retry or fail, based on the code |
  | SDK or client library | a typed error the caller can check |
- The same service then works behind any entrypoint without change.

## Thin controllers
For each endpoint a controller only:
1. **Validates** the input, by declaring schemas for params, query and body. The framework rejects bad input before the handler runs.
2. **Authenticates**, by using the user that the auth layer set on the request. Never reads a user id from the input.
3. **Maps** the request to the service's input: a plain typed object with the user id.
4. **Calls one service method** with the matching verb (see api-design.md).
5. **Maps** the result to the response shape (`to<Name>Response`) and sets the success status (`201`, `204`).

Error responses are not built in each handler. Services throw domain errors, and one central error handler turns codes into HTTP responses (see "Errors stay in their layer"). A controller handler is about 10 lines. An `if` about business rules in a controller means the logic belongs in the service.

## Services work outside HTTP
Business logic lives in services so it can be called from anywhere: controllers, socket gateways, background jobs, scripts and tests all call the same service methods.
- A service takes plain typed input (`{ userId, projectId }`), never a framework request.
- It returns domain objects, never HTTP responses.
- It throws domain errors with a code and a message, never an HTTP status (see "Errors stay in their layer").
- Which tests to write is in testing-standards, like-a-user.md (route tests through HTTP by default, service unit tests only for logic with many cases).
- Repositories return plain typed objects with `null` already converted (see code-standards, types-and-data.md). Never return full database rows to a service that does not need every column.
- Cross-domain work goes through the other domain's service, not its repository.

## Dependency injection
- Build each service with a factory that takes its dependencies: `createInvoiceService({ db, clock })`.
- `buildApp({ config, db, ... })` builds the services and passes each one to its controller. Typed, no global registries.
- Tests build services with fakes. No module-level singletons except the database client.
- Inject `clock` (current time) wherever time matters, so tests can control it.

## Transactions
- Only services start transactions.
- Repository functions take the database client or transaction as their first argument: `insertInvoice(tx, input)`.
- One business step is one transaction. Rules for what goes inside are in database.md.

## Config
- The config module parses environment variables with a schema at startup and exits with a clear message if anything is missing or wrong.
- Every setting that affects security or money has a safe default (fail closed).
- `.env.example` lists every variable with a fake value. Never commit `.env`.

## Startup
1. Load and validate config. Invalid config stops the process with a clear message.
2. Build the app. No I/O happens here.
3. Connect to the database and other required services with bounded retries and backoff. Never retry forever.
4. Start listening, then start background workers and timers.
5. Mark the server ready only when all of the above worked.

Any failure: log at `fatal`, stop what already started (in reverse order), exit with code 1. A half-started process never takes traffic.

## Health
- `GET /health/live`: the process is running. Never checks dependencies, so a database outage does not get the server restarted.
- `GET /health/ready`: the server should get traffic. 503 while starting, while shutting down, or when the database does not answer.

## Shutdown
Triggered by `SIGTERM`, `SIGINT`, an uncaught exception or an unhandled rejection. It runs once, and stops things in the reverse order of startup:
1. Mark the server as shutting down (`/health/ready` turns 503).
2. Wait a short drain time so the load balancer stops sending traffic.
3. Stop taking new work: close the server (new requests get 503), stop background workers from picking up jobs, stop timers.
4. Let in-flight work finish: requests, running jobs (or hand them back to the queue), open sockets. Responses sent during shutdown carry `Connection: close`, so keep-alive connections do not hold the server open. Sockets end their sessions, settle any open reservations, and close with a "going away" code.
5. Flush logs and error tracking.
6. Disconnect the database and other clients.

- The whole sequence has a hard time limit, shorter than the platform's stop grace period. Past it, the process exits with code 1.
- Exit code 0 for a signal, 1 for an error or a timeout. A second signal exits right away with code 1.
- Every long-lived resource registers its own cleanup with the shutdown sequence when it starts.
- In a container, the process must receive the signal itself (see ci-cd-standards, containers.md).
