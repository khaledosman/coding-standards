# Compiler and Types

## Compiler settings
Every package's `tsconfig.json` extends one `tsconfig.base.json` at the repo root. Key settings: `strict`, `noUncheckedIndexedAccess`, `exactOptionalPropertyTypes`, `noImplicitOverride`, `verbatimModuleSyntax`, `erasableSyntaxOnly`, `allowImportingTsExtensions`, `noEmit`.

- `tsc` only type-checks. A bundler builds frontend code, and Node runs backend TypeScript directly (see tooling.md).
- `erasableSyntaxOnly` means only syntax Node can strip is allowed: no `enum`, no `namespace`, no constructor parameter properties (`constructor(private x)`). Declare class fields explicitly.

## Zod at boundaries
The general rule is in [code-standards, types-and-data.md](../code-standards/types-and-data.md). In TypeScript the schema tool is Zod.

```ts
// packages/shared/src/tasks/task-schema.ts
export const taskSchema = z.object({
  id: z.uuid(),
  title: z.string().min(1).max(200),
  priority: z.enum(PRIORITIES),
  dueDate: z.iso.date().optional(),
  createdAt: z.iso.datetime(),
})
export type Task = z.infer<typeof taskSchema>
```

- Derive types with `z.infer`. Do not write an interface and a schema for the same thing.
- `safeParse` when bad input is expected (user input, AI output), and handle the error. `parse` only where a failure is a bug.
- Input objects use `z.strictObject` so unknown fields are rejected.
- Describe a field once with `.meta({ description: "..." })` on its schema. It shows up everywhere the schema is used, including generated API docs.

## Absent values
The rules are in [code-standards, types-and-data.md](../code-standards/types-and-data.md). In TypeScript:
- Optional field: `name?: string`. With `exactOptionalPropertyTypes`, an optional field is missing, not `undefined`.
- Convert `null` where it enters: `dueDate: row.dueDate ?? undefined`.
- Check absence with `=== undefined`.

## Unions instead of enums
```ts
export const PRIORITIES = ['low', 'medium', 'high'] as const
export type Priority = (typeof PRIORITIES)[number]
export const prioritySchema = z.enum(PRIORITIES)
```

## Exhaustive checks
End a `switch` on a tagged union with:
```ts
default: {
  const unhandled: never = state
  throw new Error(`Unhandled state: ${JSON.stringify(unhandled)}`)
}
```

## Other rules
- Use `satisfies` to check a literal against a type without widening it.
- Use `readonly` arrays and `Readonly<T>` for data a function must not change.
- Copy with spread, `toSorted`, `toSpliced`, `with`, or `structuredClone`. Never `sort` or `splice` an argument.
- `forEach` only for a side effect with no result. Give it a block body: `ids.forEach((id) => { params.append('id', id) })`.
- Distinct IDs, when needed, are branded types.
