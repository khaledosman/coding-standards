---
name: vitest-playwright
description: Vitest, MSW and Playwright rules on top of testing-standards. Use when you write or fix tests that run on these tools.
---

# Vitest and Playwright

How to apply [testing-standards](../testing-standards/SKILL.md) with these tools. The principles (behavior over implementation, minimal mocks, no flakiness) live there. This skill covers only the tools.

## Critical rules

**Always**
- Pure logic goes in `*.test.ts` files that run in Node. Anything that renders UI goes in `*.test.tsx` files that run in Vitest browser mode (real Chromium). See [vitest.md](vitest.md).
- Find elements with `page.getByRole`, `page.getByLabelText`, `page.getByText`, in that order. Assert with `await expect.element(locator)`.
- Mock HTTP with MSW handlers built from the shared schemas. Unhandled requests fail the test. See [msw.md](msw.md).
- Playwright uses web-first assertions only and `retries: 0`. See [playwright.md](playwright.md).
- Restore real timers in `afterEach` whenever a test uses fake timers.

**Never**
- jsdom or happy-dom for UI tests.
- `page.waitForTimeout`, fixed `setTimeout` waits, or a per-test `{ timeout }` to make a test pass.
- `vi.mock` on our own modules.

## Topic files
- [vitest.md](vitest.md): unit vs browser projects, why not jsdom, locators and actions, waiting assertions, fake timers, resets, stability commands
- [msw.md](msw.md): service worker setup, default handlers from schemas, per-test overrides, unhandled requests
- [playwright.md](playwright.md): config, device projects, web-first assertions, fake media streams, stability commands
