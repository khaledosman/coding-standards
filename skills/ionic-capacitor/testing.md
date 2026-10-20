# Testing Ionic Screens

The principles are in [testing-standards](../testing-standards/SKILL.md). The Vitest and Playwright setup is in [vitest-playwright](../vitest-playwright/SKILL.md). This file covers only what Ionic needs.

## Why not jsdom
We tested it: with Ionic 9 and React 19, jsdom drops props and events on Ionic components. `IonInput` gets no `label`, `IonNote` gets no `role`, and `IonToggle` never calls `onIonChange`. A jsdom test of an Ionic screen tests something that does not match the app. jsdom also has no layout and no microphone or audio APIs. Do not add jsdom or happy-dom. `@ionic/react-test-utils` is no longer published, so do not add it either.

## Setup
- The browser test setup file calls `setupIonicReact()` and loads the Ionic CSS.
- Locator actions drive a real browser, so Ionic inputs and selects work as on a phone.
- Overlays (`useIonModal`, `useIonToast`, `useIonAlert`) render outside the page. `page` locators find them anywhere.
- Ionic page lifecycle hooks run only with the real router. Test leaving a page by navigating away.

## Native wrappers
Mock our wrappers in `src/shared/native/` with shared mocks in `src/tests/mocks/native.ts`. Never mock `@capacitor/*` directly.

## On device
Before each store release, run the device checklist in ci-cd-standards, releases.md.
