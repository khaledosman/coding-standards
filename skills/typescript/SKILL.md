---
name: typescript
description: TypeScript rules on top of code-standards, and the default toolchain (pnpm, Vite, Vitest, oxlint, oxfmt, Zod). Use whenever you write or review TypeScript or JavaScript, or set up a TypeScript project.
---

# TypeScript

How to apply [code-standards](../code-standards/SKILL.md) in TypeScript. The general rules (naming, absent values, unions, errors, async, modules) live there. This skill holds only what is specific to TypeScript and its tools.

## Critical rules

**Always**
- `strict` with `noUncheckedIndexedAccess` and the other settings in [compiler-and-types.md](compiler-and-types.md). `typecheck` must pass.
- camelCase for variables, functions, object keys and JSON fields. PascalCase for types and components. SCREAMING_SNAKE_CASE for true constants. File names: `PascalCase.tsx` for a component and `PascalCase.ts` for a class. A file whose main export is one function or value takes that export's name: `formatDueDate.ts`, `useTaskList.ts`, `taskController.ts`. Every other file is kebab-case: `task-service.ts`, `query-keys.ts`. A camelCase name on any other file reads like a variable. Folders are kebab-case: `voice-bench/`.
- Zod schemas at every boundary. Derive types with `z.infer`. See [compiler-and-types.md](compiler-and-types.md).
- `unknown` at an untyped boundary, then narrow it.
- A fixed set of values is an `as const` array plus a derived union and `z.enum`.
- Named exports and named imports. `#/` subpath imports with the file extension. See [modules.md](modules.md).
- Copy with `toSorted`, `toSpliced`, spread or `structuredClone`. Never `sort` or `splice` an argument.
- Every promise is awaited, returned, or marked `void` only when it cannot reject. See [async.md](async.md).
- Toolchain: pnpm, Vite, Vitest, oxlint with type-aware rules, oxfmt, and Node running TypeScript directly. Biome is the accepted fallback. See [tooling.md](tooling.md).

**Never**
- `any`, `@ts-ignore`, non-null `!`, or `as` casts to silence an error. `@ts-expect-error` only with a reason on the same line.
- TypeScript `enum` or `namespace`.
- Default exports (except framework config files), barrel `index.ts` files, `export *`, or `import * as`.
- `null` in our types. "Missing" is `undefined` (an optional field), used only where the empty value could be confused with a real one. Convert `null` with `?? undefined` where it enters.
- Floating promises.
- `for...in`. Use `Object.entries`, `Object.keys`, `Object.values`.

## Topic files
Load only the one your task touches.
- [compiler-and-types.md](compiler-and-types.md): tsconfig settings, Zod, absent values in TS, unions, exhaustive checks, `satisfies`, `readonly`
- [modules.md](modules.md): named exports, `React.lazy` mapping, subpath imports, extensions, type-only imports, workspace packages, `sideEffects`
- [async.md](async.md): floating promises, `void`, `Promise.all` and `allSettled`, concurrency limits, `AbortSignal`
- [tooling.md](tooling.md): default toolchain, oxlint and oxfmt rules, the Biome fallback, pnpm, Node running TypeScript directly
