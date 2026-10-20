# coding-standards

My coding style and standards as agent skills. They load in every project on this machine, for writing and for reviewing code.

## Install
```sh
./install.sh
```
It links each folder in `skills/` into `~/.claude/skills/`. Then add this line to `~/.claude/CLAUDE.md`, so `always.md` loads in every session:
```
@~/github/coding-standards/always.md
```
Edits in this repo take effect right away, because the skills are links. Run `install.sh` again after you add a new skill.

## Layout
| Path | What |
|---|---|
| `always.md` | Rules for every task: which skills to load, working rules, writing style, comments, review output |
| `skills/*-standards`, `skills/review` | Universal rules. No language, framework or vendor names |
| `skills/<tool>` | Rules for one tool. They add to the universal rules, never contradict them |

Universal skills:
- `code-standards`: naming, functions, data modeling, errors and async, modules and files
- `testing-standards`: behavior over implementation, minimal mocks, no flaky tests
- `frontend-standards`: structure, components, theming, data fetching, layout stability, animation, performance, accessibility, i18n
- `backend-standards`: layers, API design, database, security, performance, observability, metered usage
- `ci-cd-standards`: pipelines, containers, releases
- `review`: how to review a change and write findings
- `git-workflow`: branches, Conventional Commits, pull requests
- `pr-cycle`: run with `/pr-cycle <issue>`. Plan, implement, verify, review, open the PR, get CI green

Tool skills: `typescript`, `react`, `ionic-capacitor`, `fastify-prisma`, `vitest-playwright`, `github-actions`.

## A new project
Add an `AGENTS.md` (with a one-line `CLAUDE.md` that holds `@AGENTS.md`) that lists the repo layout, the commands, and which tool skills apply. Put project facts (domain words, paths, vendors, concrete test fakes, deploy targets) in one project skill in `.agents/skills/<project>/`. Do not copy rules from here into the project.

## Limits
- The links live on this machine. Cloud sessions and CI agents do not see them. For those, add this repo to the project as a git submodule and point the project's `AGENTS.md` at it.
- Other agents (Codex, Cursor) read their own folders. Link `skills/` there too if you use them.
