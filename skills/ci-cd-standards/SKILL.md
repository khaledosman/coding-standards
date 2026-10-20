---
name: ci-cd-standards
description: Rules for CI, deploys, containers and releases with any tool. Use when you edit CI workflows, Dockerfiles, compose files, deploy or release setup, or decide how a change reaches users.
---

# CI/CD Standards

Every change is checked the same way before it merges, and only `main` reaches production. The stack skill for the CI tool (listed in AGENTS.md) adds the tool details.

## Critical rules

**Always**
- Run the full checks on every pull request: lint, type check, unit and integration tests, build, dependency audit, and a check that the database schema matches the migrations. See [pipeline.md](pipeline.md).
- Give every workflow and job the minimum permissions it needs. Read-only by default.
- Pin third-party CI steps and base images to an exact version or digest.
- Cancel an older check run when a newer push to the same branch starts. Never cancel a deploy or release that is running. Queue them.
- Keep production secrets in a protected environment that needs a reviewer.
- Run database migrations as their own step before the new version takes traffic.
- Take build numbers from CI. Take the version name from one file in the repo. See [releases.md](releases.md).
- Build small, non-root container images with a health check. See [containers.md](containers.md).

**Never**
- Secrets in workflow files, logs, build output, images or build arguments.
- Secrets available to runs triggered by pull requests from forks.
- Deploying to production from any branch other than `main`.
- Skipping checks on `main`.
- A personal account password in CI. Use API keys or tokens made for CI.
- A live update that needs a native change (see [releases.md](releases.md)).

## Topic files
- [pipeline.md](pipeline.md): checks on every change, deploys, environments, cost
- [containers.md](containers.md): multi-stage images, layer order, cache, non-root, health checks, base image pins, migrations, local stacks
- [releases.md](releases.md): versions, build numbers, tags, mobile store releases vs live updates, signing, staged rollout, release checklist
