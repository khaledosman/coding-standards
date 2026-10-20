# Events and Handlers

The naming rules are in [code-standards, naming.md](../code-standards/naming.md). This is how they look in React.

## A real handler
```tsx
function handleSubmit(event: FormEvent<HTMLFormElement>) {
  event.preventDefault()
  const input = createTaskSchema.safeParse(Object.fromEntries(new FormData(event.currentTarget)))
  if (!input.success) return showFieldErrors(input.error)
  createTask({ projectId, ...input.data })
}

<form onSubmit={handleSubmit}>
```

## Not a handler
`const handleArchive = () => archiveTask()` only forwards the call. Pass `onArchive={archiveTask}` instead.
