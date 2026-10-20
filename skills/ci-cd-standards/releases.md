# Releases

## Versions
- One file in the repo holds the user-facing version (semver), for example the app's package manifest. Bump it in the release pull request.
- Platform version names (iOS, Android, store listings) are set from that file by the release tooling, never by hand.
- Build numbers come from the CI run number. They only go up.
- Tag the release commit with the app name and version: `<app>-v<version>`.

## Mobile apps: store release or live update
A native app has two paths to users.

| Change | Path | Time to users |
|---|---|---|
| Web layer only (UI code, styles, translations, assets), native shell unchanged | live update | minutes |
| Anything native: a plugin added or updated, native config, platform project files, permissions, app icon, splash screen, native runtime version | store release | days (review) |

If you are not sure, it is a store release.

## Live update rules
- Each native version has its own update channel. A bundle goes only to the channel whose native version it was built and tested with.
- Live updates fix bugs and improve features. They do not change the app's main purpose (store rules).
- The app checks for updates on start and applies them on the next start, never in the middle of something the user is doing.
- Keep a rollback: the previous bundle stays available in the channel.

## Store releases
- Build and upload to the beta track first (TestFlight, Google Play internal). Promote a tested build to review or production in a separate, manual step that needs the production environment.
- Android production rollouts are staged. Start at 20%.
- iOS builds need macOS runners (cost rule in pipeline.md).

## Signing
- Never commit signing certificates, keystores, profiles or store API keys.
- Store them encrypted (CI secrets, or encrypted storage the release tool reads in read-only mode). Decode files to a temp path in the job and delete them after.
- Use store API keys made for CI, never a personal account password.

## Release checklist
- [ ] manual test on real devices of the flows that tests cannot cover (hardware, permissions, backgrounding, keyboard, back button)
- [ ] dark mode and right-to-left checked
- [ ] translated store text and permission text updated
- [ ] privacy labels and data safety forms still match what the app collects
- [ ] release notes written in simple English

The project skill adds the project's own checklist items.
