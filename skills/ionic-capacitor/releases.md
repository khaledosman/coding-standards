# Releases

How a Capacitor app reaches users. The general rules (versions, signing, staged rollout, checklist) are in [ci-cd-standards, releases.md](../ci-cd-standards/releases.md). This file covers the Capacitor and fastlane details.

## Live update or store release
| Change | Path |
|---|---|
| Web layer only: React code, styles, translations, web assets, and the native shell did not change | live update through the live update service |
| A Capacitor plugin added or updated, `capacitor.config.ts`, any file in `ios/` or `android/`, permissions (`Info.plist`, `AndroidManifest.xml`), app icon, splash screen, Capacitor version | store release through fastlane |

If you are not sure, it is a store release. Mark any pull request that changes the native side as needing a store release.

## Live updates
The channel, timing and rollback rules are in ci-cd-standards, releases.md. Build the web assets and run `pnpm exec cap sync` before creating a bundle, the same way a store build does. Native project rules are in native.md.

## fastlane layout
```
apps/<app>/fastlane/
  Fastfile      lanes for ios and android
  Appfile       app ids
  Matchfile     iOS signing storage
```

## Lanes
| Lane | Does |
|---|---|
| `ios beta` | set the build number from CI, `match` (readonly), build with `gym`, upload to TestFlight |
| `ios release` | promote the chosen TestFlight build to App Store review with release notes |
| `android beta` | set the version code from CI, build a signed AAB with Gradle, upload to the internal track with `supply` |
| `android release` | promote the chosen build to the production track as a staged rollout, starting at 20% |

## Signing
- iOS: `fastlane match` in readonly mode in CI. Certificates and profiles are stored encrypted (a private repo or object storage). Authenticate with an App Store Connect API key (`.p8`) from CI secrets, never an Apple ID password.
- Android: the upload keystore is stored base64-encoded in CI secrets, decoded to a temp file in the job and deleted after. Use Play App Signing. The Google Play service account JSON is a CI secret.

## Versions
- The app's `package.json` `version` is the user-facing version. fastlane sets iOS `CFBundleShortVersionString` and Android `versionName` from it.
- The iOS build number and Android `versionCode` come from the CI run number (`github.run_number` on GitHub Actions).
