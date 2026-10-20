# Data Fetching

All server data flows through one server-state cache library. The cache is the only copy of server data in the app.

## The API client
One module exports the only function the app uses to call the REST API.
- Base URL from build config. Native apps need a full URL. Never hard-code it.
- Sends the auth token the same way on every platform. See security.md.
- Takes a response schema (from the shared package when there is one) and parses the response. A response that does not match is an error, not silent bad data.
- Turns error responses into one error type that carries the error `code` (see code-standards, errors-and-async.md).
- On 401, clears the auth state and sends the user to login, once, in one place.
- Sets a timeout on every request.

## Query functions
- One module per domain in `src/shared/api/`: `projects`, `tasks`, `profile`, `billing`.
- Every query key root is a constant in one file. Never an inline string.
- Components call named query hooks or functions (`useTasks()`), never the cache library with an inline fetch function.
- Set how long data stays fresh on purpose for each query, with a short comment if it is not obvious: seconds for data that changes often (a balance), minutes for data that rarely changes (plans, a catalog).
- Auto retry failed reads up to 2 times only for network errors, 408 and 5xx. Never auto retry other 4xx, including 429 (see code-standards, errors-and-async.md).

## Loading and errors
- Show the skeleton while there is no data yet ("pending"). Show the error state only when there is no data to show: a failed refetch keeps the old data, so keep showing it with a toast.
- When a key changes (a new filter or page), the new key has no data yet. To keep the old screen while it loads, keep the previous data as a placeholder.
- Skeletons follow layout-stability.md.
- Every error, from a query or a mutation, is shown to the user (toast or inline) with text from the error code. Never swallow it.

## Lists and pagination
- Lists use cursor pagination from the API, shown with an infinite scroll.
- Filtered lists keep the old data while new data loads (placeholder from the previous data, see above).
- Never fetch a whole collection to filter, sort or count it in the app. If the API does not offer what the screen needs, change the API.
- A screen that needs data from several resources gets one endpoint shaped for it, not several requests joined in the app.

## Mutations
- Each mutation invalidates exactly the keys its write changes, and no more.
- If the response returns the fresh object, write it into the cache instead of refetching.
- Use optimistic updates only where the result is near certain (toggling a flag). Roll back on error.

## Live data
- Data pushed by the server (over a WebSocket or server-sent events) is written into the cache. Do not poll for it.
- Polling, when needed, uses the cache library's refetch interval. Never a hand-made timer.
- Refetch stale data when the app comes back to the foreground.

## Offline
Use the cache library's online state, driven by the platform's network status. Show an offline banner (in reserved space or as an overlay). Do not queue actions that only make sense live.
