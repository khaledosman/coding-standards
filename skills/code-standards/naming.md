# Naming

A name should tell the reader what a thing is and what it does without opening it. Code should read like plain English at the place it is used.

Examples use TypeScript syntax. The rules apply in every language. Casing follows the language's convention (Python and Rust use `snake_case` for functions and variables, Go uses `MixedCaps`). The words and their order do not change.

## Reads like English
Read the line out loud. If it does not sound like a sentence a person would say, rename.

```ts
// Good: reads as a sentence
if (user.hasActiveSubscription && !project.isArchived) {
  await archiveTask(task)
}
const canAssignTask = hasEditAccess(user, project) && !task.isDone

// Bad: the reader has to decode it
if (u.sub && !p.arch) {
  await arch(t, true)
}
```

- Give a complex condition a name: `const isFreePlanFull = plan === 'free' && projectCount >= MAX_FREE_PROJECTS`, then `if (isFreePlanFull)`.
- Name things positively. `isEnabled`, never `isNotEnabled`, or `isDisabled` next to an `isEnabled` elsewhere. Never write a double negative like `!isNotFound`.
- No bare `true` or `false` arguments. `sendLoginCode(email, true)` says nothing at the call site. Pass an options object (`sendLoginCode(email, { isResend: true })`) or write two functions.

## Files
- A file is named after the main thing it holds: `TaskCard.tsx` holds `TaskCard`, `formatDueDate.ts` holds `formatDueDate`.
- Use the language's casing for file names. The stack skill sets it where the language has no rule.
- A test file has the same name plus the language's test marker: `task-service.test.ts`, `test_task_service.py`, `task_service_test.go`.
- No dots inside the base name for roles (`task.service.ts` is wrong, `task-service.ts` is right). The role is part of the name.

## The naming map
One concept keeps one name from the database to the screen. Only the casing changes.

| Layer | Style | Example |
|---|---|---|
| Database table | snake_case, plural | `task_comments` |
| Database column | snake_case | `project_id`, `created_at` |
| Code | the language's casing | `projectId` (TS), `projectID` (Go), `project_id` (Python, Rust) |
| JSON field | camelCase | `projectId`, `createdAt` |
| URL path | lowercase, plural nouns, kebab-case for multi-word | `/v1/projects/:projectId/tasks` |
| Query parameter | camelCase, like JSON | `?isDone=true` |
| Error code | SCREAMING_SNAKE_CASE | `PROJECT_NOT_FOUND` |
| Translation key | camelCase, grouped by feature | `tasks.archiveButton` |

The stack skill adds rows for its tools (ORM models, environment variables). The project skill adds its own vocabulary.

## Variables
- Say what the value is, not its type. `data`, `info`, `item`, `obj`, `res`, `result`, `temp` say nothing. Use `tasks`, `invoice`, `webhookEvent`.
- Booleans are yes/no questions, starting with `is`, `has`, `can`, `should`, `was` or `will`: `isPending`, `hasActiveSubscription`, `canAssignTask`, `shouldShowPaywall`, `wasArchived`. This includes props, fields on objects, database columns (`is_archived`) and JSON fields. A bare noun or adjective (`active`, `enabled`, `loading`) reads like the thing itself, not a question about it.
- Collections are plural (`tasks`), single items singular (`task`). Maps say both sides: `tasksByProjectId`.
- Units go in the name when a number has one: `durationMs`, `amountCents`, `timeoutSeconds`.
- A lambda names its domain object: `(task) => task.title`, not `(t) => t.title`. Only two exceptions: `(a, b)` in a sort comparator, and the previous value in a state updater.

## Functions
- Start with a verb: `getProject`, `createInvoice`, `formatDueDate`, `isOverdue`.
- `get` for a cheap read, `fetch` or `load` for I/O, `create`/`update`/`delete` for writes, `parse` for unknown to typed, `format` for typed to display string, `to` for type conversion (`toTaskResponse`).
- A function that returns a boolean reads as a question: `hasEditAccess(user, project)`.
- Name a function for what it does, not when it runs: `archiveTask`, not `onTimeout` or `afterIdle`.

### Verbs by layer
| Where | Verbs | Examples |
|---|---|---|
| Repository (database) | `find` (one, may be absent), `list` (many), `count`, `insert`, `update`, `delete`, `has` (exists), or a precise verb for other queries (`pingDatabase`) | `findTaskById`, `listComments`, `countOpenTasks`, `hasActiveSubscription` |
| Service (business) | the business action, as a user or product person would say it. A plain CRUD service may use `list`, `create`, `update`, `delete` | `assignTask`, `archiveProject`, `payInvoice`, `listProjects` |
| Vendor adapter | the outside action | `sendEmail`, `chargeCard`, `transcribe` |
| Pure helper | `format`, `parse`, `to`, `estimate`, `calculate`, `is`/`has` | `formatDueDate`, `parseInvoice`, `calculateTotalCents` |
| UI data hook (read) | `use` plus the data, a noun | `useTasks`, `useProject` |
| UI data hook (write) | `use` plus the action, a verb | `useArchiveTask`, `useInviteMember` |

### Events and handlers (UI)
- A callback prop is named for the event, starting with `on`: `onArchive`, `onRetry`, `onSelectProject`.
- When the handler only calls one action, pass the action itself, named for what it does: `<TaskCard onArchive={archiveTask} />`.
- `handleX` is fine for a function whose job is to react to an event: it reads the event or the form, then calls one or more actions. `<form onSubmit={handleSubmit}>`. The `X` names the event it handles (`handleSubmit`, `handleKeyDown`).
- Do not wrap a single call in a `handleX` that only passes it on.
- Platform event props keep their own names (`onClick`, `onChange`).

### Types and components
- Types, interfaces, classes and components are nouns in PascalCase: `Project`, `TaskCard`, `SyncState`.
- A schema is named after its type plus `Schema`, in the language's casing: `taskSchema` for `Task`.

## Constants
- SCREAMING_SNAKE_CASE for values fixed at compile time: `MAX_FREE_PROJECTS`, `LOGIN_CODE_TTL_MS`.
- Normal casing for derived config objects: `const defaultRetryOptions = { ... }`.
- A literal list that defines a set of allowed values is one constant, and the type comes from it (see types-and-data.md).

## Acronyms and IDs
Treat acronyms as words: `apiUrl`, `httpClient`, `parseJson`, `userId`. Not `APIURL`, `userID`. In PascalCase: `ApiError`, `HttpClient`. Follow the language's rule where it has a fixed one (Go uses `userID`, `HTTPClient`).

## Vocabulary
- Each project keeps one table of its domain words: the word, what it means, and the words not to use for it.
- Use those words, and only those, for those ideas. Same word in code, UI, docs and specs.
- A new concept gets its word in the table before it gets code.
- The table lives in the project skill.
