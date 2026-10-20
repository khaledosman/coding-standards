# Pull Requests

## Size
- One concern per PR. A reviewer should read it in one sitting.
- Split preparation (a refactor, a new helper, a dependency update) into its own PR before the feature that needs it.

## Title
- A Conventional Commit line (see [commits.md](commits.md)). Squash merge uses it as the commit on main.

## Description
- What changes and why, in a few short lines. Link the issue or spec.
- How you tested it.
- Screenshots or a short recording for UI changes.
- The reason for every new dependency.
- Anything the reviewer must know: migrations, config or env changes, a needed native or store release, follow-up work.

## Before you ask for review
- Lint, type and test commands pass.
- Re-read the full diff yourself. Remove debug code, commented-out code and unrelated changes.
- Update docs and specs that describe the changed behavior.

## Merge
- Squash merge into main, so main has one commit per PR.
- Delete the branch after merge.
