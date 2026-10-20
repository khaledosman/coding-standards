# Types and Data

## Schemas at every boundary
Any data that enters from outside the process is parsed with a schema: HTTP bodies, params and queries, socket messages, webhook payloads, AI model output, environment variables, local storage, files.

- The schema is the single source of truth for that shape. Derive the type from it. Never hand-write a second type for the same shape.
- When two apps share a shape (client and server), the schema lives once in a shared package and both import it.
- Parse in the "safe" way (returns a result) when bad input is expected (user input, AI output) and handle the error. Parse in the throwing way only where a failure is a bug.
- Strings have a max length. Lists have a max size. Numbers have a min and max. No unbounded input.
- Reject unknown fields on input objects.

## Absent values
An absent value is the empty value of its type first. Do not widen a type with a "missing" case that every reader then has to check.

- Reach for `""`, `[]`, `{}` or `false` first. Every reader already handles them.
- Use the language's one way to say "missing" (an optional field, `Option`, `None`, a pointer in Go) only where the empty value could be confused with a real one.
- One spelling of "missing" per value. Never two (like "null or undefined").
- Values that arrive as `null` (nullable columns, some JSON) are converted where they enter. Do not let them spread.
- API responses omit absent fields. They do not send `null`.

The stack skill says how its language spells "missing".

## Booleans with a third state
"Yes, no, or not set" is three answers, and the third always means something. Name it instead: `type ReminderSetting = "on" | "off" | "default"`.

## Zero is a value
Check for absence explicitly (`=== undefined`, `is None`), not with a falsy check, when `0` or `""` is a real answer. An amount of `0` or a count of `0` is real data. `if (!amount)` on a number is a bug waiting to happen. Use a falsy check only when `0`, `""` and absence mean the same thing.

## Tagged unions for state
Model anything with states as a union with a `type` or `status` field, not a bag of optional fields and booleans that can disagree.

```ts
type SyncState =
  | { status: "idle" }
  | { status: "syncing"; startedAt: number }
  | { status: "synced"; syncedAt: number }
  | { status: "error"; code: ErrorCode }
```

Handle every case, and make the compiler fail when a new case is added and not handled (an exhaustive `switch`, `match`, or a lint rule). In Rust this is an `enum` with data. In Python, a union of dataclasses with `match`.

## Unions instead of enums
A fixed set of allowed values is one constant list. The type and the schema both come from it, so there is one place to add a value.

```ts
export const PRIORITIES = ["low", "medium", "high"] as const
export type Priority = (typeof PRIORITIES)[number]
```

Use the language's native enum only where it has no runtime cost or strange behavior (Rust `enum`, Python `StrEnum`). The stack skill says which to use.

## Other rules
- Let inference type locals. Annotate function parameters, return types of exported functions, and exported values.
- Mark data a function must not change as read-only where the language allows it.
- Use distinct types for IDs only if mixing them up becomes a real bug. Do not add them by default.
- Use the "unknown" type for values you cannot type yet (a thrown value, an opaque payload) and narrow it with a schema or a type check. Never the "any" type.
