# MSW

MSW replaces HTTP from the frontend to our API. It is the only network mock in frontend tests.

## Setup
- In browser mode, MSW runs as a service worker (`public/mockServiceWorker.js`). Keep it current with `msw init` after each MSW update. Exclude it from lint.
- The worker starts in the browser test setup file, before each test file.
- Tests use a committed `.env.test` with no secrets, so the API base URL is a fixed fake host (for example `http://api.test`).

## Handlers
- Default handlers live in one file per app (for example `src/tests/mocks/handlers.ts`).
- Every handler builds its response with a builder and parses it with the shared Zod schema for that endpoint (see testing-standards, mocking.md).

## Per-test overrides
- Override one handler in one test with `worker.use(...)` to test an error (401, 403, 404, 429, 503) or an edge case.
- Handlers reset after each test (`worker.resetHandlers()` in `afterEach`).

## Unhandled requests
Unhandled requests fail the test (`onUnhandledFrame: "error"` in `worker.start`; older MSW versions call it `onUnhandledRequest`). A request no handler expects is a bug in the code or the test.
