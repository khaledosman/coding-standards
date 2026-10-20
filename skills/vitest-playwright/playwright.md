# Playwright

Playwright runs the few end-to-end flows that must never break, on a built app.

## Config
- `playwright.config.ts` builds the app and serves it (for example with `vite preview`), and starts the API with fake vendors when flows need it.
- Device projects for the target phones, for example Pixel 7 (Chromium) and iPhone 15 (WebKit).
- `retries: 0`. Retries hide flaky tests.
- For microphone or camera flows, launch Chromium with fake media flags (`--use-fake-ui-for-media-stream`, `--use-fake-device-for-media-stream`) so `getUserMedia` works with a fake stream.

## Writing tests
- Locators by role, label and text: `page.getByRole("button", { name: "Archive task" })`.
- Web-first assertions only: `await expect(locator).toBeVisible()`, `await expect(locator).toHaveText(...)`. They wait by themselves.
- Never `page.waitForTimeout`.

## Prove a test is stable
`pnpm e2e --repeat-each=10 <file>`.
