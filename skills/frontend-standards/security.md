# Frontend Security

## Auth token
- One method on every platform: a bearer token in the `Authorization` header. No auth cookies.
- The token is stored only through one secure storage wrapper: the OS keychain or keystore on native, `localStorage` on web.
- Only the API client and the auth feature touch the token. Other features never read it.
- Real-time connections (WebSockets) use a short-lived, single-use ticket from the API, never the long-lived token in the URL.

## Content-Security-Policy
On web, a stolen token is the main risk. The web build ships a strict Content-Security-Policy: no inline scripts, no third-party scripts, and `connect-src` limited to the API and error tracking origins.

## No HTML from data
- Never render HTML from data (user text, AI text, API text). No `innerHTML` or its framework equivalent. Show it as plain text.
- Never navigate to a URL from data (see structure.md).

## Secrets
The frontend has no secrets. Anything in the bundle is public. Vendor keys stay on the server.
