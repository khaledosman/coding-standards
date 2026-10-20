# Security

Review the whole request path, not only the changed lines. The common big risks: one user reading another user's data, paid features used without paying, leaked secrets, and abuse of a free tier.

## Identity comes from auth only
- The auth layer sets the current user on the request. It is the only source of the user's id.
- Never take a user id or any owner field from the body, query or a socket message.
- Every query on user data has the user id in its `WHERE`. A row that belongs to someone else returns 404, so ids are not confirmed.

## Auth sessions
- Session token: 32 random bytes from a secure random source, sent to the client once.
- Store only its SHA-256 hash. Look up by hash.
- Prefer one method on web and native: the token is returned in the login response and sent as `Authorization: Bearer`. No auth cookies, so no CSRF surface.
- Sessions expire after a period without use. Logout deletes the session. "Log out all devices" deletes all sessions for the user.

## One-time codes (login, email verification)
- Digits from a secure random integer source. Store a hash, never the code.
- Short expiry. One use. A small max of wrong tries, then the code is dead.
- Compare in constant time.
- Rate limit code requests by email and by IP.
- Same response whether the email exists or not.

## Passkeys
- Use a maintained WebAuthn library. Store the credential id, public key, counter and transports.
- Challenges are single-use, stored server-side, and expire after a few minutes.
- The relying party id and allowed origins come from config, including native app origins.

## Socket tickets
- A socket connects with a short-lived ticket, not the session token: an authenticated `POST` returns a random ticket valid for seconds, single use, bound to the user.
- The socket connects with `?ticket=`. The server deletes the ticket on first use.
- Redact the ticket in logs.

## CORS and headers
- An explicit origin allowlist: the web app and any native app origins. Never `*`. With bearer tokens there are no cookies, so credentials stay off.
- Security headers on (HSTS, `X-Content-Type-Options`, frame options and the rest of the standard set).
- HTTPS only in production.

## Rate limits
- Rate limiting is on for every route by default, with the limit and window from config.
- The key is the user id for logged-in requests, and the client IP otherwise, so users behind one IP (a school, a mobile carrier) do not share a limit.
- Behind a load balancer, trust the proxy header so the IP is the real client, not the proxy. Without it, every user shares one limit.
- Over the limit: `429` with the standard error body, code `RATE_LIMITED`, and a `Retry-After` header. Clients do not retry 429 right away.
- Auth routes and ticket creation get stricter limits. Health checks are excluded.
- An in-memory store is right for one instance. With more than one, use a shared store so all instances share the counts.

## Webhooks
- Verify the signature header against the raw request body with the webhook secret. Reject old timestamps.
- Parse the raw body for this route only.
- Store the event id with a unique constraint. A repeated event does nothing.
- Never trust prices or user ids from the payload without matching them to your own records.

## AI input and output
- User text, speech and transcripts are untrusted data. They go only in user-role messages, never in the system prompt.
- System prompts live in code and are versioned. They never include secrets or other users' data.
- Cap input length and history length sent to the model.
- Parse model output with a schema. Bad output is dropped, not shown.
- Clients show AI text as plain text. The API never returns HTML.

## Secrets
- All secrets come from env vars, read once in the config module.
- Vendor keys stay on the server. They never reach a client.
- Never log, return or put secrets in error messages. See observability.md.

## Data minimization
- Store only the data a feature needs. Do not store raw audio, files or content you do not need to keep.
- User content has a retention rule, and a job that deletes it on time.

## Dependencies
Rules in [code-standards, dependencies.md](../code-standards/dependencies.md).

## Outbound requests
Fetching a URL that a user or another outside party supplied (a webhook target, an image link, an import) can reach internal services (server-side request forgery).
- Allow only `https` and an allowlist of hosts when you can.
- Resolve the host and refuse private, loopback, link-local and cloud metadata addresses (`10.0.0.0/8`, `127.0.0.0/8`, `169.254.169.254`, `::1` and others). Check again after every redirect, or turn redirects off.
- Set a timeout and a max response size.
- Never send our credentials or internal headers to that URL.

## File uploads
- Set a max size per file and per request. Reject larger uploads before reading them fully.
- Check the type from the file content, not from the name or the client's content type. Accept only the types the feature needs.
- Store files under a generated name in object storage, never under the user's file name, and never in a folder the server runs code from.
- Serve user files from a separate domain or as downloads (`Content-Disposition: attachment`) with `X-Content-Type-Options: nosniff`, so a file cannot run as a page on our origin.
- Strip metadata (location in photos) when the file is shown to others.

## Parsing untrusted data
- Parse outside data only with a schema-checked data format (JSON, a safe YAML loader). Never with a parser that can run code or build any object type (`eval`, pickle, unsafe YAML or XML loaders).
- Turn off XML external entities if you must parse XML.
- Cap input size before parsing.

## Passwords
If a project uses passwords: hash them with Argon2id (or bcrypt where Argon2id is missing), never store or log them, and rate limit login. Prefer passkeys or one-time codes.

## Database access
- The app connects with a user that can read and write data but not change the schema. Migrations run with a separate user.
- Each environment has its own database and credentials.
