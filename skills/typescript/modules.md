# Modules and Imports

The general rules (named exports, no barrels, no namespace imports, no side effects at import) are in [code-standards, modules-and-files.md](../code-standards/modules-and-files.md).

## Named exports
```ts
export function formatDueDate(dueDate: string): string { ... }
```
- `React.lazy` needs a default, so map the named export instead:
  `lazy(() => import("#/features/projects/ProjectPage.tsx").then((module) => ({ default: module.ProjectPage })))`
- Framework config files that require a default export (`*.config.ts`) are the only exception. The lint config allows it only there (see tooling.md).
- An SDK whose docs require `import * as Sentry` style imports is the only namespace exception, with a comment.

## Import paths
- `#/` points to the package's `src/`. It is a Node subpath import, set in each `package.json` as `"imports": { "#/*": "./src/*" }`. Node, Vite, Vitest and TypeScript all read it natively. No `tsconfig` `paths`, no bundler aliases.
- Use `#/` for every import inside the same package, even from the same folder. One style, no `./` or `../`.
- Always write the file extension: `.ts` or `.tsx`. Node runs TypeScript directly and needs it. The linter enforces it (see tooling.md).
- Import another workspace package by its name and file path: `import { taskSchema } from "@<scope>/shared/tasks/taskSchema.ts"`. This works through the `exports` field in that package's `package.json`, not a barrel.

## Type-only imports
`verbatimModuleSyntax` is on, so a type import must say so: `import type { Task } from "..."`, or `import { type Task, taskSchema } from "..."`.

## Workspace packages
- Every package is named `@<scope>/<name>` and marked `"private": true`.
- The shared package imports only Zod and itself.

## sideEffects and tree-shaking
- The shared package sets `"sideEffects": false`, so the frontend bundler drops any shared file it does not use. Every module there must be free of side effects.
- A frontend app sets `"sideEffects": ["**/*.css"]`. CSS files are the only imports allowed just for their side effects.
- A Node backend sets nothing: Node runs it without a bundler, so the field would have no effect.

## Import order
The formatter sorts imports. Do not fight it.
