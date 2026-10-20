# Dependencies

Every dependency is code you ship and must keep safe and up to date.

## Choosing
- Use the newest stable version. Never add a deprecated or unmaintained library.
- Prefer what the language or platform already has (built-in HTTP client, date and number formatting, crypto, test runner) over a new package.
- One library per job. Do not add a second date, HTTP or validation library next to the one the project uses.
- Before you add one, check: active maintainers and recent releases, real usage, open security issues, license, and install scripts.
- Say why in the PR.

## Locking and installing
- Commit the lockfile. CI installs from it without changing it (frozen or locked install).
- Wait a few days before installing a brand-new release (a minimum release age in the package manager), so a hijacked version is found before it reaches you.
- CI runs the dependency audit (see [ci-cd-standards, pipeline.md](../ci-cd-standards/pipeline.md)).

## Updating
- Update often, in small batches, so each update is easy to test and revert.
- Read the changelog for major versions. Fix deprecation warnings when they appear, not later.
- Remove dependencies you no longer use.
