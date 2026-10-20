# Native (Capacitor)

The general rules are in frontend-standards, mobile-web.md. This file covers Capacitor.

## Native calls go through wrappers
- All Capacitor plugin calls live in `src/shared/native/` (`app-state.ts`, `keyboard.ts`, `haptics.ts`, `secure-storage.ts`, `network.ts`).
- Each wrapper checks `Capacitor.isNativePlatform()` and has a web fallback (or does nothing on web).
- Features import the wrapper, never `@capacitor/*` directly.
- Use official `@capacitor/*` plugins first. A community plugin needs a reason in the PR.

## App state
- The app state wrapper listens to `@capacitor/app` `appStateChange` on native and `visibilitychange` on web, and calls `focusManager.setFocused` (see react, tanstack-query.md).

## Safe areas and keyboard
- `IonHeader`, `IonFooter` and `IonContent` handle safe areas. Custom fixed elements use `env(safe-area-inset-*)`.
- Configure `@capacitor/keyboard` resize mode in `capacitor.config.ts`, not per screen. Test inputs with the keyboard open on iOS and Android.

## Storage
- The auth token is stored only through `src/shared/native/secure-storage.ts`: iOS Keychain and Android Keystore on native, `localStorage` on web.
- `@capacitor/preferences` for small non-secret settings (theme, last tab).

## Network
Drive TanStack Query's `onlineManager` from the `@capacitor/network` plugin on native.

## Permissions
iOS permission texts go in `Info.plist` (for example `NSMicrophoneUsageDescription`). Android permissions go in `AndroidManifest.xml` (for example `RECORD_AUDIO`).

## CORS origins
The API must allow the native app origins: `capacitor://localhost` on iOS and `https://localhost` on Android by default.

## External links
External links open with `@capacitor/browser` on native.

## Native projects
- `ios/` and `android/` are committed. Run `pnpm exec cap sync` after adding a plugin or changing `capacitor.config.ts`.
- Never edit generated web assets inside the native folders.
- Version and build numbers are set by CI (see releases.md), not by hand. App ids live in the fastlane `Appfile`.
