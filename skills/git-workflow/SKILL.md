---
name: git-workflow
description: Branches, Conventional Commits and pull requests for any repo. Use when you create a branch, write a commit message, or open or update a pull request.
---

# Git Workflow

Every change goes on its own branch and reaches the main branch through a pull request.

## Critical rules

**Always**
- One branch per change, made from the latest main branch. Name it in short kebab-case after the change: `task-due-dates`, `fix-invoice-rounding`.
- Commit messages follow Conventional Commits: `type(scope): subject`. See [commits.md](commits.md).
- Keep pull requests small and about one thing. The PR title is a Conventional Commit line, because it becomes the commit on main when the PR is squash merged. See [pull-requests.md](pull-requests.md).
- Run the project's lint, type and test commands before you push.

**Never**
- Commit secrets, `.env` files, build output or generated code that the build recreates.
- Force push a branch someone else works on, or the main branch.
- Mix a refactor or formatting change with a behavior change in one commit.
- Commit or push unless the owner asked for it or it is part of the agreed flow.

## Topic files
- [commits.md](commits.md): Conventional Commit types, scope, subject, body, breaking changes
- [pull-requests.md](pull-requests.md): size, title, description, review and merge
