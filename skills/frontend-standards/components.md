# Components

## Design system first
The design system's components come with platform styles, touch handling, focus and accessibility. A hand-made `<button>` or `<div onClick>` has none of that.
- Use a design system component for every button, input, list, card, modal, toast, menu and loading state it offers.
- Write your own component only when the design system has none. Build it from design system parts and tokens.
- Customize in this order and stop at the first step that works: a component prop, a theme token (changes every use), the component's documented style hooks (CSS custom properties), and a documented part selector as the last resort with a comment saying why.
- Never target a library's internal class names or DOM structure. They change between versions.
- No second UI kit or utility CSS framework next to the design system.

## Pages compose, parts render
Split components into two kinds. This is the container and presentational (smart and dumb) split.
- A **page** (or container) reads data hooks, owns URL and screen state, and composes parts.
- A **part** (presentational) takes props and calls back through `on*` props. No data fetching, no router, no global state. That makes it easy to test and reuse.
- When a page file grows a modal body, a second list or a pure calculation, move it to its own file in the same feature folder.
- Keep components small, like functions (about 50 lines). Split a large one into smaller components. A piece used once, with no state or hooks of its own, can be a `renderX()` function in the same file instead.
- Pure logic goes in its own module, not in a component, and one component per file (see code-standards, functions-and-data.md and modules-and-files.md).

## Do not repeat markup
If the same layout appears in two places, extract it:
1. `children` when only the content changes (most cases)
2. named slot props (`header`, `actions`) when content goes in several places
3. a `variant` prop instead of a second near-copy component

## Overlays
- Mount overlays (modals, sheets, alerts) only while open. Mount a modal's heavy content only when it opens.
- Use a bottom sheet for quick actions on phones. It is easier to reach than a centered dialog.
- Confirm destructive actions with a dialog. Show short results with a toast.

## Forms
- Validate with the same schema the API uses for that request. Do not write separate rules.
- Show errors after the field is touched, next to the field.
- Set the right `type`, `inputmode`, `autocomplete` and `enterkeyhint` on every input (`autocomplete="one-time-code"` for login codes, `"email"` for email).
- Disable the submit button while the request is pending.
- No `autofocus` on page load (on phones it opens the keyboard over half the screen). Inside a dialog the user just opened, it is fine.

## Loading
- Inline spinner for small waits. Skeletons for content placeholders. Avoid a full-screen loading overlay.
- Pull to refresh calls the query's refetch.
