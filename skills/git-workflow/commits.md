# Commits

Format ([Conventional Commits](https://www.conventionalcommits.org)):
```
type(scope): subject

Body: why the change was needed, and anything the diff cannot show.

BREAKING CHANGE: what breaks and how to migrate.
```

## Type
| Type | For |
|---|---|
| `feat` | a new feature for users or clients |
| `fix` | a bug fix |
| `perf` | a change that makes something faster, with no behavior change |
| `refactor` | a code change with no behavior change |
| `test` | adding or fixing tests only |
| `docs` | documentation only |
| `build` | build setup, dependencies, container images |
| `ci` | CI and deploy workflows |
| `chore` | anything else that does not touch app code (tooling config) |

## Scope
- Optional. The area the change touches, in kebab-case: `feat(api): ...`, `fix(billing): ...`. Use the same scopes across the repo.

## Subject
- Imperative mood, lowercase, no period at the end: `add due dates to tasks`, not `Added due dates.`
- At most 72 characters for the whole first line.
- Say what changes for the reader, not which files changed.

## Body
- Optional for small changes. Wrap at 72 characters.
- Explain why, and the trade-off if there was one. The diff already shows what.

## Breaking changes
- Add `!` after the type or scope (`feat(api)!: remove v1 task routes`) and a `BREAKING CHANGE:` footer that says how to migrate.

## Size
- One logical change per commit. Each commit should build and pass tests.
- Follow the writing style in your global instructions.
