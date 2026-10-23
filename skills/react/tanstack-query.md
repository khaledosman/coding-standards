# TanStack Query

How the rules in [frontend-standards, data-fetching.md](../frontend-standards/data-fetching.md) look with TanStack Query.

## Query hooks
- One module per domain in `src/shared/api/` exports the hooks: `useTasks()`, `useProject(projectId)`.
- Every query key root is a constant in `src/shared/api/query-keys.ts`. Never an inline string.
- Components call hooks, never `useQuery` with an inline `queryFn`.
- Freshness is `staleTime`, set per query.
- Set the retry rule from data-fetching.md once in the `QueryClient` defaults (a `retry` function that checks the status).

## Loading and errors
```tsx
const { data, isPending, isError, error } = useTasks()
if (isPending) {
  return <TaskListSkeleton />
} else if (isError && !data) {
  return <ErrorState code={error.code} />
} else {
  return <TaskList tasks={data.items} />
}
```
- In v5, `isPending` means "no data yet", so it needs no `&& !data`.
- `isError && !data`: a failed refetch keeps its data. Keep showing it and report the error with a toast.
- A new key starts with no data, so the screen goes back to the skeleton. To keep the old screen on a key change, set `placeholderData: (previous) => previous`.
- Do not use `isLoading` for guards.

## Lists
- Cursor pagination with `useInfiniteQuery` and `getNextPageParam` from `nextCursor`.
- Filtered lists keep the old data while new data loads (`placeholderData`, see above).

## Mutations
- Write a fresh object from the response with `setQueryData`. Invalidate with `invalidateQueries`.
- Roll back optimistic updates in `onError`.
- `void queryClient.invalidateQueries(...)` is fine because it does not reject.

## Live data
- Pushed data goes in with `setQueryData`. Polling uses `refetchInterval`.
- `refetchOnWindowFocus` works on web. In a native shell, call `focusManager.setFocused` from the app state listener, and drive `onlineManager` from the platform's network status.
