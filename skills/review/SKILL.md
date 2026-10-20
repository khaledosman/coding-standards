---
name: review
description: How to review a PR, branch, commit or diff in any language: which standards to load, gates, severity, how to write findings. Use when asked to review code.
---

# Review

A review finds what would break, leak, slow down or confuse. It checks the change against the standards and the project's own rules.

## Procedure
1. Read the project's `AGENTS.md` or `CLAUDE.md`, and its project skill if it has one. They name the project gates.
2. Read every changed file in full, not only the diff lines. Follow the request path past the diff when security or data is involved.
3. Load the standards that match the change:
   | Change | Load |
   |---|---|
   | any code | [code-standards](../code-standards/SKILL.md) and the skill for each tool the code uses |
   | tests | [testing-standards](../testing-standards/SKILL.md) |
   | UI code | [frontend-standards](../frontend-standards/SKILL.md) and the topic files for what changed |
   | server code, database, migrations | [backend-standards](../backend-standards/SKILL.md) and the topic files for what changed |
   | CI, deploys, containers, releases | [ci-cd-standards](../ci-cd-standards/SKILL.md) |
   | a feature with a spec | the spec |
4. Check the gates below, then the project gates.
5. Check each finding against the code before you report it: trace the path or reproduce it. Drop anything you cannot confirm or that is not actionable.
6. Write findings.
7. Never post a review to a code host without the owner's go-ahead for that PR.

## Gates
Check these on every review.
- **Checks pass**: lint, types, tests.
- **Tests**: changed behavior has tests next to it, including an error path. A bug fix has a test that fails without it. Tests check behavior, mock only outside boundaries, and have no sleeps, extra timeouts, retries or skips.
- **Spec**: the change matches the spec's acceptance criteria. If behavior changed, the spec was updated.
- **Shared contract**: a change to a schema or protocol shared by client and server is handled on both sides.
- **Database**: a schema change has a migration. New foreign keys have an index and an on-delete rule. No N+1. No filtering, sorting or counting in application code that the database could do.
- **Ownership**: every query on user data filters by the authenticated user.
- **Paid calls**: any new call to a paid API is metered and limited by the user's balance on every exit path.
- **Logging**: nothing sensitive is logged (list in backend-standards, observability.md).
- **User-facing text**: new text goes through translations. New error codes are in the code list and have a translation.
- **Dependencies**: a new dependency has a reason in the PR and a lockfile change.
- **Commits and PR**: commit messages and the PR title follow Conventional Commits (see [git-workflow](../git-workflow/SKILL.md)).
- **Writing style**: docs, comments, commit messages and PR text follow the writing style in your global instructions.

## How to write findings
- Follow the review output rules in your global instructions.
- One finding per issue, anchored to `file:line`.
- State the problem and the concrete fix. Add the failure case when it is not obvious.
- Order by severity, then by file.

## Severity
| Level | Examples |
|---|---|
| Critical | auth bypass, one user reading another user's data, leaked secret, paid API use that skips the balance check |
| High | a reservation or lock left open on an error path, N+1 or unbounded query on a hot path, a resource (socket, mic, file handle) never released |
| Medium | missing index, missing test for an error path, hard-coded user-facing text, a layer rule broken |
| Low | naming, small consistency issues |
