# Workflows

All files live in `.github/workflows/`.

## Shared setup
Every Node job starts the same way:
1. `actions/checkout`
2. `pnpm/action-setup`
3. `actions/setup-node` with `node-version-file: .nvmrc` and `cache: pnpm`
4. `pnpm install --frozen-lockfile`

- The Node version comes from `.nvmrc` at the repo root. Never type it in a workflow.
- Container builds use `docker/build-push-action` with the GitHub Actions layer cache (`cache-from: type=gha`, `cache-to: type=gha,mode=max`).

## Triggers
| Workflow | Trigger |
|---|---|
| checks (`ci.yml`) | `pull_request`, and `push` to `main` |
| deploys | `push` to `main`, after `ci.yml` passes (`workflow_run`, or a job that `needs` the checks) |
| store builds | a release tag, or `workflow_dispatch` |
| store promotion | `workflow_dispatch` only, in the `production` environment |

## Environments
- A job that uses production secrets sets `environment: production`. The environment has the owner as a required reviewer and allows only `main`.
- Staging secrets live in a `staging` environment.

## Path filters
`paths` or a path filter step, within the rules in ci-cd-standards, pipeline.md.

## Cost
- macOS minutes cost about 10x Linux minutes on private repos, which is why iOS builds run only in release workflows.
- Android builds run on Linux runners.
