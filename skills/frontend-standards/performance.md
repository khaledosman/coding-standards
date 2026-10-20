# Performance

Many users are on mid-range phones and mobile networks. Keep the first load small and the main screens smooth.

This file covers loading and component work. Frames, animation and paint cost are in [rendering-and-animation.md](rendering-and-animation.md). Layout shifts are in [layout-stability.md](layout-stability.md).

## Code splitting
- Every page is lazy loaded.
- Heavy parts that are not always shown (animations, charts, editors, image generators) are lazy loaded where they are used.
- Lazy fallbacks follow layout-stability.md.
- Build the app after adding a dependency and check the chunks. A new dependency in the main chunk is a review finding. Import from subpaths, not package roots.

## Lists
- Paginate at the API. Render pages with infinite scroll.
- Use a stable id as the list key, never the array index.
- If a list ever needs thousands of rows on screen, discuss virtualization first.

## Effects and listeners
- Every listener, timer, observer and subscription is removed in cleanup. That includes timers started from event handlers: keep the handle and clear it on the next start and on unmount.
- Screens that stay alive in a navigation stack keep running their timers. Stop work when the screen is hidden, not only when it is destroyed.

## Derive, do not copy
Compute values from props and query data during render. Do not copy them into local state and sync them by hand.

## Memoize with a reason
If the framework or its compiler memoizes for you, write the plain expression. Memoize by hand only for a measured cost or a library that checks identity, with a short comment.

## Assets
- Images and illustrations as SVG or WebP (AVIF where supported), sized for their slot, lazy loaded below the fold (`loading="lazy"`), with `width` and `height` set.
- Fonts: at most 2 families, self-hosted (no third-party font CDN). Loading rules in layout-stability.md.

## Targets
Measured on a mid-range phone over 4G (or DevTools with CPU 4x slower and Fast 4G):
| Metric | Target |
|---|---|
| Largest Contentful Paint (LCP) | under 2.5 s |
| Interaction to Next Paint (INP) | under 200 ms |
| Cumulative Layout Shift (CLS) | under 0.1 |
| Main JS chunk | under 250 KB gzipped |
| Frames during animation and scrolling | no drops below 60 fps |
