# Async

The general rules (never swallow, parallel independent work, timeouts, retries) are in [code-standards, errors-and-async.md](../code-standards/errors-and-async.md).

## Promises
- Every promise is awaited, returned, or explicitly handled. The linter's floating promise rule is on (see tooling.md).
- `void promise` means "not awaited on purpose". Use it only when the promise cannot reject, or already handles its own rejection. It is not error handling.
- The caught value is `unknown`. Narrow it before use: `if (error instanceof AppError)`.
- Errors are `Error` subclasses.

## Parallel work
- `Promise.all` for independent work. Over a large or unknown number of items, add a small concurrency helper (for example `p-limit`).
- `Promise.allSettled` when one failure must not cancel the others.

## Timeouts and cancellation
- Every network call gets a signal: `fetch(url, { signal: AbortSignal.timeout(ms) })`.
- The cancellation signal passed through long chains is an `AbortSignal`.
- Combine the caller's signal with a timeout: `AbortSignal.any([callerSignal, AbortSignal.timeout(ms)])`.
- Stop streaming work with an `AbortController` you own.
