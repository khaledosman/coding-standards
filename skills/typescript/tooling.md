# Tooling

## Default toolchain
Every TypeScript project uses these unless a framework requires its own tool (say why in the PR):
| Job | Tool | Not |
|---|---|---|
| Packages and workspaces | pnpm | npm, yarn |
| Dev server and frontend builds | Vite | webpack, Create React App, Parcel |
| Tests | Vitest (and Playwright for end to end, see the vitest-playwright skill) | Jest, Mocha |
| Lint | oxlint with type-aware rules on | ESLint |
| Format | oxfmt | Prettier |
| Running backend TypeScript | Node directly (see below) | tsx, ts-node, a build step |
| HTTP server | Express 5 (see the express skill) | Fastify in new projects (a project that already uses it keeps it), Koa, Hapi, NestJS |

## Lint and format
- oxlint lints with type-aware rules on (they use the real TypeScript compiler). oxfmt formats.
- Root scripts: `lint` runs oxlint and the oxfmt check, `lint:fix` fixes what both can. CI runs `lint`.
- These rules stay on as errors, because they enforce the standards:
  | Standard | Rule |
  |---|---|
  | no `any` | `typescript/no-explicit-any` |
  | no non-null `!` | `typescript/no-non-null-assertion` |
  | no floating promises | `typescript/no-floating-promises`, `typescript/no-misused-promises` |
  | named exports only (override for `*.config.ts`) | `import/no-default-export` |
  | no namespace imports | `import/no-namespace` |
  | braces on every `if`, `else` and loop body | `curly` with `"all"` |
  | small functions | `max-lines-per-function` (`max: 50`, `skipBlankLines: true`, off for tests) and `complexity` (`max: 10`) |
  | no `export *` | `oxc/no-barrel-file` with `{ "threshold": 0 }` (the default of 100 lets almost every file through) |
  | file extensions in imports | `import/extensions` |
  | layer import rules per folder | `no-restricted-imports` in per-folder overrides |
- oxlint has no rule for barrel files made of `export { x } from` lines. Catch those in review: an `index.ts` that only re-exports is a finding.
- ESLint plugins that oxlint does not cover natively (like the React Compiler rules in `eslint-plugin-react-hooks`) run through oxlint's JS plugin support. Never add ESLint next to oxlint for them.
- oxlint's `complexity` counts paths through a function (cyclomatic). Biome's `noExcessiveCognitiveComplexity` scores how hard a function is to read (cognitive), so the same number does not flag the same functions. Treat 10 and 15 as starting points and lower them if large functions still pass.
- oxlint has no rule for early exits (an `if` with no `else` that ends in `return`, `throw`, `continue` or `break`) or for immediately invoked functions. Catch those in review.
- Format: 2 spaces, line width 120, single quotes, no semicolons. JSX attributes keep double quotes.

## Biome (accepted fallback)
A project that already uses Biome may keep it. Do not mix Biome with oxlint or oxfmt in one repo.
- `biome check .` in CI, `biome check --write .` to fix.
- The same rules stay on as errors: `noExplicitAny`, `noNonNullAssertion`, `noFloatingPromises`, `noDefaultExport` (with an override for `*.config.ts`), `noNamespaceImport`, `noBarrelFile`, `noReExportAll`, `useImportExtensions`, and `noRestrictedImports` overrides per folder, `useBlockStatements` for braces, `noExcessiveLinesPerFunction` (`maxLines: 50`, `skipBlankLines: true`, off for test files) and `noExcessiveCognitiveComplexity` (`maxAllowedComplexity: 15`).
- Two GritQL plugins catch what Biome has no rule for: [no-early-exit.grit](../../templates/biome/no-early-exit.grit) and [no-iife.grit](../../templates/biome/no-iife.grit). Copy both from `templates/biome/` to `biome-plugins/` and list them in `biome.json` under `"plugins"`.
- Same format settings as above.

## pnpm
- pnpm workspaces for every repo with more than one package. Run commands from the repo root.
- The lockfile is committed. CI installs with `pnpm install --frozen-lockfile`.
- Set `minimumReleaseAge` so brand-new package versions are not installed right away.
- CI runs `pnpm audit --audit-level high` and fails on high severity.
- Root scripts that every repo has: `lint`, `lint:fix`, `typecheck`, `test`.

## Node runs TypeScript directly
- The backend runs `.ts` files with Node's built-in type stripping. No build step, no `tsx`, no `ts-node`.
- Development uses `node --watch`. The exact commands for an Express API are in the express skill (express.md, Running), and for a Fastify API in the fastify-prisma skill (fastify.md, Running).
- That is why `erasableSyntaxOnly` and file extensions in imports are required (see compiler-and-types.md and modules.md).
- The Node version comes from `.nvmrc` at the repo root and `engines` in the root `package.json`.
