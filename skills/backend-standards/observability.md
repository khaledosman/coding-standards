# Observability

## Logging
- Use the framework's structured logger: the request logger inside requests, the app logger elsewhere. Never print to stdout by hand.
- Log structured fields, not built strings: `log.info({ projectId, durationMs }, "export finished")`.
- Messages are short, lowercase, and describe the event.
- Levels: `error` needs action, `warn` is unusual but handled, `info` is a normal important event, `debug` is for local work only. `fatal` is only for a failure that stops the process (startup failed, shutdown timed out).

## Never log
- secrets, API keys, tokens, cookies, tickets, one-time codes, passkey data
- emails, names, IP addresses beyond what rate limiting needs
- user content: messages, documents, transcripts, prompts, AI replies, audio
- full request or response bodies
- raw vendor or payment provider payloads

Log ids, counts, durations, status codes, vendor names and error codes instead.

## Redaction
Configure the logger to redact the auth header, cookies, ticket query params and fields like `email`, `text`, `content`, `code`. Redaction is a safety net. The rule above still applies.

## Request ids
- Generate a request id per request. Return it as a `Request-Id` response header so users can report it.
- Long-lived flows (a socket session, a job run) include their own id on every log line.

## Error tracking
- Send unexpected errors to an error tracker. Prefer a self-hosted or EU-hosted one. The DSN (or endpoint) comes from config. No DSN, no events.
- Start it before the app, so it can hook into the server and HTTP layer.
- Turn off all personal data collection: no user info, cookies, headers, bodies, query strings, database query data, AI inputs or outputs, or local variables. A test proves it with a real request and fails if any of these is turned back on. Never loosen these settings.
- Report `5xx` and unexpected errors, tagged with the request id. Do not report `4xx`.
- Flush pending events on shutdown.
- Tracing is off unless you have a place to store and read traces.

## Metrics
- Log the timings and costs that the product's success depends on (for example latency per stage, cost per request), as structured fields, so they can be charted.

## Alerts
- Daily vendor cost above 2x the 7-day average.
- Any stale reservation released by the sweeper (see metered-usage.md).
- Webhook signature failures.
- Error rate above normal.
