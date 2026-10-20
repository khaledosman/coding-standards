# TanStack Query

How the rules in [frontend-standards, data-fetching.md](../frontend-standards/data-fetching.md) look with TanStack Query.

## Query hooks
- One module per domain in `src/shared/api/` exports the hooks: `useTasks()`, `useProject(projectId)`.
- Every query key root is a constant in `src/shared/api/queryKeys.ts`. Never an inline string.
- Components call hooks, never `useQuery` with an inline `queryFn`.
- Freshness is `staleTime`, set per query.
- Set the retry rule from data-fetching.md once in the `QueryClient` defaults (a `retry` function that checks the status).

## Loading and errors
```tsx
const { data, isPending, isError, error } = useTasks()
if (isPending && !data) return <TaskListSkeleton />
if (isError && !data) return <ErrorState code={error.code} />
return <TaskList tasks={data.items} />
```
- Always `&& !data`. `isPending` turns true again when a key changes, and a bare check blanks a screen that already has data.
- Do not use `isLoading` for guards.

## Lists
- Cursor pagination with `useInfiniteQuery` and `getNextPageParam` from `nextCursor`.
- Filtered lists keep the old data while new data loads: `placeholderData: (previous) => previous`.

## Mutations
- Write a fresh object from the response with `setQueryData`. Invalidate with `invalidateQueries`.
- Roll back optimistic updates in `onError`.
- `void queryClient.invalidateQueries(...)` is fine because it does not reject.

## Live data
- Pushed data goes in with `setQueryData`. Polling uses `refetchInterval`.
- `refetchOnWindowFocus` works on web. In a native shell, call `focusManager.setFocused` from the app state listener, and drive `onlineManager` from the platform's network status.
