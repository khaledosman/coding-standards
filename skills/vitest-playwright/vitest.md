# Vitest

## Two projects
| Project | Files | Runs in | Covers |
|---|---|---|---|
| `unit` | `*.test.ts` | Node, no DOM | helpers, state machines, protocol parsing, query rules, backend code. Fastest |
| `components` | `*.test.tsx` | Vitest browser mode, real headless Chromium | anything that renders UI |

- No rendering: write a `.test.ts` file. Put logic in pure modules so most tests can live here.
- Renders anything: write a `.test.tsx` file.
- Browser mode is set in `vite.config.ts` (`test.browser`, Playwright provider, a phone viewport such as 390 x 844).
- A setup file runs in the browser before each test file: UI library setup, i18n in the source language, global CSS, and the MSW worker.

## Why not jsdom
jsdom has no layout, no real events for custom elements, and no media or audio APIs. UI libraries built on web components can lose props and events there, so the test checks something that does not match the app. Do not add jsdom or happy-dom. Use browser mode.

## Finding and acting
- Locators from `vitest/browser`: `page.getByRole`, `page.getByLabelText`, `page.getByText`, then `page.getByTestId` with a comment saying why.
- Act with `await locator.click()`, `await locator.fill("...")`, or `userEvent` from `vitest/browser`. They drive a real browser.
- Overlays (modals, toasts, alerts) often render outside the page root. `page` locators find them anywhere.
- Render through the real app shell and routes at a path (a `renderApp(path)` helper), with a fresh data cache and retries off. Do not render a page component alone.

## Waiting
- `await expect.element(locator).toBeVisible()` retries until the condition holds, then finishes right away.
- `await expect.poll(() => value).toBe(expected)` for values that are not elements.
- Never `await new Promise((resolve) => setTimeout(resolve, ms))`.

## Fake timers
- `vi.useFakeTimers()`, then advance with `await vi.advanceTimersByTimeAsync(ms)`.
- Always `vi.useRealTimers()` in `afterEach`.

## Resets
- `vi.clearAllMocks()` in `beforeEach` when a file uses spies.
- Restore any stubbed global (`vi.stubGlobal`) with `vi.unstubAllGlobals()` in `afterEach`.
- Set `TZ=UTC` and a fixed locale in the test config.

## Table tests
`it.each([...])` (see testing-standards, writing-tests.md).

## Prove a test is stable
- `pnpm vitest run <file> --sequence.shuffle`, several times.
- Or add `{ repeats: 20 }` to the test while checking, then remove it.
