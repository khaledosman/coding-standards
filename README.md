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
| `skills/*-standards`, `skills/review`, `skills/git-workflow`, `skills/pr-cycle` | Universal rules. No language, framework or vendor names |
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

Tool skills: `typescript`, `react`, `ionic-capacitor`, `express`, `fastify-prisma`, `vitest-playwright`, `github-actions`. Express is the default HTTP framework for new backends.

## A new project
Copy [templates/AGENTS.md](templates/AGENTS.md) to the repo root, fill in the layout, commands and skill table, and add a one-line `CLAUDE.md` that holds `@AGENTS.md`. Put project facts (domain words, paths, vendors, concrete test fakes, deploy targets) in one project skill in `.agents/skills/<project>/`. Do not copy rules from here into the project.

## Limits
- `install.sh` is for Claude Code. The links live on this machine, so cloud sessions and CI agents do not see them. The project `AGENTS.md` (from the template) tells those agents to clone this repo and run `install.sh`.
- Other agents (Codex, Cursor) do not read `~/.claude/skills`. The template tells them to read `always.md` and `skills/<name>/SKILL.md` from the clone directly.
- `/pr-cycle` is a Claude Code command. Other agents follow `skills/pr-cycle/SKILL.md` as a checklist.
