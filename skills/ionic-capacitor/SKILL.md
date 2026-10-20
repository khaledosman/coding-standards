---
name: ionic-capacitor
description: Ionic React and Capacitor rules on top of react. Use for code in an Ionic or Capacitor app, or when you edit capacitor.config.ts, ios/, android/ or fastlane files.
---

# Ionic and Capacitor

Applies [frontend-standards](../frontend-standards/SKILL.md) and [react](../react/SKILL.md) to an Ionic React app shipped as a PWA and as iOS and Android apps through Capacitor. This skill holds only what is specific to Ionic and Capacitor. Use the newest React version that `@ionic/react` supports.

## Critical rules

**Always**
- Use Ionic components first (`IonButton`, `IonList`, `IonItem`, `IonInput`, `IonModal`, `IonToast`). See [components.md](components.md).
- Every page's root is `IonPage` with `IonHeader` and `IonContent`. `IonContent` is the scroll container.
- Pages stay mounted in Ionic's navigation stack. Start and stop screen work (microphone, sockets, timers) in Ionic page lifecycle hooks, not only in `useEffect`. See [lifecycle-and-navigation.md](lifecycle-and-navigation.md).
- Navigate with `routerLink` or `useIonRouter`.
- Call Capacitor plugins only through wrappers in `src/shared/native/`, with a web fallback. See [native.md](native.md).
- Theme through Ionic CSS variables and our tokens. See [theming.md](theming.md).
- Test Ionic screens in a real browser. See [testing.md](testing.md).
- Any change to plugins, `capacitor.config.ts`, `ios/` or `android/` needs a store release. See [releases.md](releases.md).

**Never**
- Importing `@capacitor/*` in a feature. Use the wrapper.
- Mocking `@capacitor/*` in tests. Mock our wrapper.
- Forcing one platform mode (`ios` or `md`).
- Editing generated web assets inside the native folders.

## Topic files
- [components.md](components.md): which Ionic component to use, events, customizing, overlays, forms, icons
- [lifecycle-and-navigation.md](lifecycle-and-navigation.md): pages stay mounted, lifecycle hooks, `IonReactRouter`, tabs, back button
- [native.md](native.md): plugin wrappers, app state, safe areas, keyboard, secure storage, preferences, network, permissions, CORS origins, external links, native projects
- [theming.md](theming.md): Ionic color and global variables, dark palette, platform modes
- [testing.md](testing.md): why not jsdom, browser mode setup, Ionic events and overlays in tests, mocking native wrappers
- [releases.md](releases.md): live updates vs store releases, fastlane lanes, signing, versioning
