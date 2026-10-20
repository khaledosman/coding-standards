# Performance

Database rules (N+1, indexes, letting the database do the work) are in database.md. This file covers the server process.

## Do not block the event loop or request thread
One blocked request delays every other open request and socket.
- No slow sync file, crypto or compression calls in request paths. Use the async versions. Fast small calls (random bytes for a token, a SHA-256 of a short string) are fine.
- No large JSON parse or serialize in hot paths. Keep payloads small.
- Heavy CPU work goes to a worker thread, a separate process or a job.

## Concurrency
- Run independent I/O together (see code-standards, errors-and-async.md).
- Limit fan-out with a concurrency limit. Never start an unbounded number of vendor calls or queries.
- Respect the database pool size. Parallel queries beyond the pool just wait in line.

## Bounded everything
- Every in-memory map (open sockets, per-user state) removes entries when the connection ends.
- Every queue and buffer has a max size.
- Every retry has a max count.
- Every cache has a max size and a time to live.

## Caching
- Cache small, rarely changing data in memory with a short TTL: prices, plan lists, static catalogs.
- Never cache per-user data in process memory across requests.
- Invalidate on write when the same process writes.

## HTTP
- Declare response schemas. Many frameworks use them to serialize faster, and they stop internal fields from leaking.
- Compress JSON responses. Do not compress audio, images or other already compressed data.
- Reuse HTTP connections to vendors (keep-alive).

## Streaming
- Stream vendor responses to the client as they arrive. Never collect a whole large reply (audio, files) in memory before sending.
- Respect backpressure on sockets and streams. If the client cannot keep up, stop or close, do not buffer without limit.

## Measure
- Log request duration and the timing of each stage of slow flows.
- Before optimizing, measure. Name the number in the PR.
