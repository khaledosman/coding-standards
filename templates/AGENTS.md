# AGENTS.md

Guidance for AI coding agents and humans working in this repo. `CLAUDE.md` is a one-line `@AGENTS.md` import. Edit this file, never `CLAUDE.md`.

## Project
<One or two lines: what the product is. Where specs and business docs live.>

## Repo layout
| Path | What | Stack |
|---|---|---|
| `<path>` | <what> | <tools> |

## Standards are required
Every change follows the owner's coding standards. They are not suggestions.
- `always.md` (writing style, comments, working rules, review output) and the global skills come from [khaledosman/coding-standards](https://github.com/khaledosman/coding-standards). On the owner's machine they load by themselves.
- If they are not loaded, clone that repo first:
  - Claude Code (a cloud session or another machine): run `install.sh` in the clone. It links the skills and tells you how to import `always.md`.
  - Any other agent: read `always.md` at the clone root, and read each skill below at `skills/<name>/SKILL.md` in the clone.
- Project facts live in the project skill, [<project>](.agents/skills/<project>/SKILL.md). Where it and a global skill disagree, the project skill wins in this repo.

Before you write, change or review anything, load the skills for the task. Read each `SKILL.md`, then only the topic files your task touches.

| Task | Skills |
|---|---|
| Any code | `code-standards`, the language skill, and the project skill |
| <path or area> | <area skill and tool skills> |
| Writing or changing any test | `testing-standards` and the test tool skill |
| CI workflows, deploys, Docker, releases | `ci-cd-standards` and the CI tool skill |
| Branches, commits, pull requests | `git-workflow` |
| A whole task from issue to PR | `pr-cycle`: in Claude Code run `/pr-cycle <issue>`, other agents follow `skills/pr-cycle/SKILL.md` |
| Reviewing a PR or a diff | `review`, plus the project skill's review gates |

## Commands
| Command | Checks |
|---|---|
| `<lint>` | lint and format |
| `<typecheck>` | types |
| `<test>` | tests |

A change is done only when lint, types and tests pass.

## Project rules
On top of `always.md`, this repo adds:
- <only rules that are true for this repo alone>
- This file loads every session, so keep it short. Product rules go in the project skill.
