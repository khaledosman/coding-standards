---
name: react
description: React, React Compiler and TanStack Query rules on top of frontend-standards. Use whenever you write or review React components, hooks or React tests, or set up a React project.
---

# React

Applies [frontend-standards](../frontend-standards/SKILL.md) to React. This skill holds only what is specific to React and the libraries we pair with it. Also apply [typescript](../typescript/SKILL.md).

## Critical rules

**Always**
- Function components and hooks only.
- Turn on the React Compiler for the whole app, and its lint rules. See [components-and-hooks.md](components-and-hooks.md).
- Follow the rules of hooks strictly. The React Compiler silently skips components that break them. See [components-and-hooks.md](components-and-hooks.md).
- Server data goes through TanStack Query hooks in `src/shared/api/`. See [tanstack-query.md](tanstack-query.md).
- Guard with `isPending` for the skeleton and `isError && !data` for the error state. Keep old data on a key change with `placeholderData`. See [tanstack-query.md](tanstack-query.md).
- Every effect that starts something (listener, timer, subscription) returns a cleanup.
- Callback props are named `onX`. See [events.md](events.md).
- Pages are lazy loaded with the named export mapped to `default`. See [routing.md](routing.md).
- Styles in a CSS module next to the component. See [styling.md](styling.md).
- App text through `useTranslation()` and `t()`. See [i18n.md](i18n.md).

**Never**
- Fetching in `useEffect`, or raw `fetch()` in a component.
- `useMemo`, `useCallback` or `React.memo` by reflex. The compiler handles normal cases.
- Setting state every frame to animate. Write to a ref'd element inside `requestAnimationFrame`.
- `dangerouslySetInnerHTML`.

## Topic files
- [components-and-hooks.md](components-and-hooks.md): React Compiler and memoizing, rules of hooks, effects and cleanup, derived values, render errors
- [tanstack-query.md](tanstack-query.md): query hooks, keys, `staleTime`, loading guards, retries, mutations, infinite lists, live data, focus and online state
- [events.md](events.md): `onX` props, when to use `handleX`, when to pass an action directly
- [routing.md](routing.md): lazy pages with named exports, `Suspense` fallbacks
- [styling.md](styling.md): CSS modules, inline styles, class names
- [i18n.md](i18n.md): react-i18next setup, namespaces, plurals, lazy locales
