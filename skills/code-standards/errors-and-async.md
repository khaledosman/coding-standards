# Errors and Async

## Error codes
Every error a user or client can see has a code from one list, kept in one shared file that both server and client import.

- The server sends the code. The client turns the code into translated text. Never show a raw server message to the user.
- Add a new code to the list before you use it.
- Codes are SCREAMING_SNAKE_CASE: `VALIDATION_FAILED`, `UNAUTHORIZED`, `NOT_FOUND`, `RATE_LIMITED`.

## Throwing
- Throw or return typed errors (error classes, error values), never strings or plain objects.
- A domain error carries a code and a message, not an HTTP status. Each transport maps the code (see [backend-standards, structure.md](../backend-standards/structure.md)).
- Include context that helps debugging (ids), never secrets or user content.

## Catching
- Catch only what you can handle. Let the rest go to the global handler.
- A caught value has an unknown type. Narrow it before use.
- Never swallow. A `catch` must do one of: recover with a real fallback, convert to a domain error and rethrow, or report it to the user.
- Clean up in `finally` (or `defer`, `with`, `Drop`): close streams, release holds, stop timers.

## Promises and futures
- Every promise, future or task is awaited, returned, or explicitly handled.
- "Fire and forget" is allowed only when the work cannot fail, or handles its own failure. Mark it so the reader sees it is on purpose. It is not error handling.
- Turn on the linter rule that catches floating promises where the language has one.

## Run independent work together
```ts
const [project, members] = await Promise.all([loadProject(projectId), loadMembers(projectId)])
```
- Two awaits that do not depend on each other should not run one after the other.
- Running work over a large or unknown number of items needs a concurrency limit. In the backend, prefer one batched database query over many parallel ones.
- When one failure must not cancel the others, collect every result (settled results), then handle the failures.

## Timeouts and cancellation
- Every network call has a timeout.
- Pass a cancellation signal or context through any long chain (vendor streams, fetches) so the caller can stop it. Combine the caller's signal with the timeout.
- When a user leaves, cancels, or interrupts, cancel the work in flight.

## Retries
- Retry only operations that are safe to repeat (reads, idempotent writes with an idempotency key).
- Use backoff with jitter and a max attempt count. Never retry forever.
- Do not retry 4xx errors, except 408, and 429 only after the `Retry-After` delay. Never retry a 429 right away.
