---
name: frontend-standards
description: Rules for UI code in any framework: structure, components, theming, data fetching, layout stability, animation, performance, accessibility, i18n. Use whenever you write or review UI code.
---

# Frontend Standards

Rules for any user interface, whatever the framework. Write every screen for a phone first. Stack skills (listed in the project's `AGENTS.md`) add rules for the tools. They never contradict these.

Also apply [code-standards](../code-standards/SKILL.md), and [testing-standards](../testing-standards/SKILL.md) for tests.

## Critical rules

**Always**
- Use the design system's components first. Write your own only when it has none. See [components.md](components.md).
- Pages (containers) read data and own screen state. Parts (presentational components) take props and call back through `on*` props. See [components.md](components.md).
- Keep components small. Split a large one into smaller components or `renderX()` functions. See [components.md](components.md).
- Style with design tokens from one source. No raw colors or pixel sizes outside it. See [theming.md](theming.md).
- Fetch server data only through the data layer (one client, query functions per domain). The server-state cache is the only copy of server data. See [data-fetching.md](data-fetching.md).
- Keep data that is already on screen while new data loads. Never blank a loaded screen to a spinner.
- Reserve space for anything that loads later, so nothing on screen jumps. See [layout-stability.md](layout-stability.md).
- Animate only `transform` and `opacity`. See [rendering-and-animation.md](rendering-and-animation.md).
- Every user-facing string goes through i18n. Format numbers and dates with locale-aware formatters. Support right-to-left. See [i18n-and-formatting.md](i18n-and-formatting.md).
- Touch targets at least 44px. Icon-only buttons have an accessible name. See [accessibility.md](accessibility.md).
- Release the microphone, camera, sockets, timers and listeners when the user leaves the screen or the app goes to the background. See [mobile-web.md](mobile-web.md) and [performance.md](performance.md).

**Never**
- Raw network calls in a component. Use the data layer.
- Copying server data into local state and syncing it by hand.
- Fetching a whole collection to filter, sort or count it in the client. Change the API instead.
- Several requests joined in the client for one screen. Ask for one endpoint shaped for that screen.
- Full page reloads to refresh data. Invalidate the cached data.
- Navigating to a URL or path that comes from user input, the API or a query string.
- Rendering HTML from data (user text, AI text, API text). Show it as plain text.
- Hover-only controls (phones have no hover).
- Importing from the app shell inside features or shared code. See [structure.md](structure.md).
- Animating layout properties (`width`, `height`, `top`, `margin`), reading layout inside loops, or updating component state every frame.
- Inserting content above what the user is reading.

## Topic files
Load only the ones your task touches.
- [structure.md](structure.md): folders, layer import rules, routes as constants, safe navigation, error tracking
- [components.md](components.md): design system first, pages vs parts, reuse without copies, forms
- [theming.md](theming.md): tokens, dark mode, contrast, units, logical properties, styles next to components
- [data-fetching.md](data-fetching.md): API client, query functions and keys, cache freshness, loading guards, mutations, pagination, live data, offline
- [layout-stability.md](layout-stability.md): reserving space, skeletons, no content pushed down, fonts, theme flash, no reload
- [rendering-and-animation.md](rendering-and-animation.md): frame budget, cheap vs expensive CSS, animation, paint cost, layout thrashing, long tasks, scrolling, reduced motion
- [performance.md](performance.md): code splitting, lists, effects and listeners, derived values, assets, Core Web Vitals targets
- [accessibility.md](accessibility.md): labels, names, touch targets, color, motion, screen readers
- [i18n-and-formatting.md](i18n-and-formatting.md): translations, keys, plurals, right-to-left, number and date formatting
- [mobile-web.md](mobile-web.md): one codebase on phones, app state, back button, safe areas, keyboard, permissions, storage, external links
- [security.md](security.md): auth token handling, Content-Security-Policy, no HTML from data
