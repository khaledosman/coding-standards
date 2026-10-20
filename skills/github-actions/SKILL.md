---
name: github-actions
description: GitHub Actions rules on top of ci-cd-standards. Use when you write or review files in .github/workflows.
---

# GitHub Actions

How to apply [ci-cd-standards](../ci-cd-standards/SKILL.md) with GitHub Actions. The rules on what to check, deploy and release live there.

## Critical rules

**Always**
- Pin every third-party action to a full commit SHA, with the version in a comment: `uses: actions/checkout@<sha> # v6.0.0`.
- Set `permissions:` at the top of every workflow. Default `contents: read`. Grant more per job.
- Set a `concurrency` group per workflow and branch. Check workflows use `cancel-in-progress: true`. Deploy and release workflows use `cancel-in-progress: false`, so runs queue and a deploy is never stopped halfway.
- Production secrets live in a GitHub Environment named `production` with required reviewers.
- Build numbers come from `github.run_number`.

**Never**
- `pull_request_target` or any trigger that gives secrets to code from a fork.
- `@main`, `@master` or a moving tag for a third-party action.
- A `workflow_run` deploy without `branches: [main]` and a check that the run was a successful push (see [workflows.md](workflows.md)).

## Topic files
- [workflows.md](workflows.md): shared setup steps, triggers, safe `workflow_run` deploys, environments, path filters, runner cost
