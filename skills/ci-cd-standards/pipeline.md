# Pipeline

## Checks on every change
Every pull request and every push to `main` runs:
- install with the lockfile frozen (fail if the lockfile is out of date)
- lint and format check
- type check
- unit and integration tests, with a real database started by the pipeline
- a build of every app that ships
- a dependency audit that fails on high severity
- a check that the database schema matches the migrations, so a schema change without a migration fails
- a build of each production container image (not pushed)
- end-to-end tests for the critical flows

A change merges only when all of these pass.

## Speed
- Cache the package manager store and container layers.
- Cancel an outdated check run when a newer push to the same branch starts. Deploys and releases queue instead: cancelling one halfway (after migrations, before the new code) leaves a broken state.
- Run only the jobs for packages a change touches when that saves real time. Never skip checks on `main`.

## Deploys
- Deploys start from a push to `main`, only after the checks pass.
- Order for a service: build the image, push it, run migrations, deploy, then check the readiness endpoint. Stop and alert if readiness fails.
- Static web apps: build, upload, purge the CDN cache.
- Migrations run before the new code takes traffic, and the old code must still work with the new schema (see backend-standards, database.md for the step-by-step migration rules).

## Environments
| Environment | Used by | Secrets |
|---|---|---|
| `staging` | deploys of `main`, when the project has one | staging database, sandbox keys for every vendor |
| `production` | production deploys and store promotion | production keys. Needs a required reviewer |

- Each environment holds its own secrets. Never share keys between staging and production.
- Non-production code never points at live payment or vendor accounts.

## Least privilege
- Default permission is read-only. Grant write access per job, only where the job needs it.
- Third-party steps are pinned to an exact version, so a changed upstream cannot run new code in CI.
- Runs from forks get no secrets.

## Cost
- Expensive runners (macOS for iOS builds) run only in release workflows, never on every pull request.
- Cancel outdated check runs (see above).
