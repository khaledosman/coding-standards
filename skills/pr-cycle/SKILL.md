---
name: pr-cycle
description: Take one task from issue to a reviewed pull request, in any repo. Plan, branch, implement with tests, verify, review, fix, open the PR and get CI green.
argument-hint: <issue number, link or task description>
disable-model-invocation: true
---

# PR Cycle

Run these steps in order for the task in `$ARGUMENTS`. The owner merges. You stop when the PR is ready for them.

## 1. Understand
- Read the issue or task, the spec it points to, and the project's `AGENTS.md` and project skill.
- Read the code the change touches.
- If the goal or the acceptance criteria are unclear, or the spec and the code disagree, ask now. Do not guess.

## 2. Plan
- Write a short plan: what changes, which files, which tests prove it, and any migration, config or release impact.
- If the change is more than a small fix, show the plan and wait for the owner's go-ahead.
- If the task is too big for one reviewable PR, propose how to split it.

## 3. Branch
Make a branch from the latest main branch (see [git-workflow](../git-workflow/SKILL.md)).

## 4. Implement
- Load the standards for what you touch (see your global instructions), and follow them.
- Write or update tests with the code. A bug fix starts with a test that fails.
- Commit in small logical steps with Conventional Commit messages.

## 5. Verify
- Run every check the project lists (lint, types, tests, and end-to-end tests when a user flow changed). All must pass.
- For UI changes, run the app and check the change on screen.
- Run new or changed tests several times to prove they are stable (see [testing-standards](../testing-standards/SKILL.md)).

## 6. Review
- Review the full diff against the main branch with the [review](../review/SKILL.md) skill.
- When you can start a subagent, give it the review instead of doing it yourself. Fresh eyes catch what the author misses.
- Fix every finding that holds up, then verify and review again. Repeat until no finding is left above Low.

## 7. Open the PR
- Push the branch and open the PR with the title and description from git-workflow.
- Mention anything you could not verify.

## 8. Get CI green
- Watch the CI run. Fix failures with new commits, then verify again.
- Answer review comments the same way: fix, verify, push, reply.
- Stop when CI is green and no comment is open. Report the PR link and a short summary.
