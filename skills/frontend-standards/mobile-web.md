# Mobile Web

The same code may run in a mobile browser, an installed PWA, and native app shells. Test on a real phone before you call a mobile feature done.

## Native features
- All native platform calls go through small wrappers in `src/shared/native/`. Each has a web fallback (or does nothing on web).
- Features import the wrapper, never the native plugin directly.

## App state
- Listen to app state (foreground and background) in one wrapper (`visibilitychange` on web, the native app state event in a shell).
- When the app goes to the background, stop live work that costs money or holds a device (microphone, camera, streams).
- When the app comes back, refetch stale data (see data-fetching.md).

## Back button
- The router handles normal back navigation, including the Android back button.
- Custom cases (closing a sheet, leaving a live session) are handled in one shared hook.
- Leaving a screen with unsaved work or a live session asks for confirmation.

## Safe areas and keyboard
- Fixed elements respect `env(safe-area-inset-*)`.
- Inputs must stay visible when the keyboard opens. Test on iOS and Android. Configure keyboard behavior once, not per screen.

## Permissions
- Ask for a permission (microphone, camera, notifications, location) only when the user starts the action that needs it, after a short screen that explains why.
- If permission is denied, show how to turn it on in settings. Do not ask again in a loop.
- Native permission texts are written in simple English.

## Storage
- Small non-secret settings (theme, last tab) in simple key-value storage.
- No user content in local storage. Server data lives in the query cache.
- Wrap every storage read in try/catch and work without it.

## External links
External links open in the system browser on native and a new tab on web.
