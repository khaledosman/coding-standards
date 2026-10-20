# Layout Stability

Nothing on screen should jump. A shift makes the user tap the wrong thing and lose their place in what they are reading. Target: Cumulative Layout Shift (CLS) under 0.1 on every screen.

## Reserve space before content arrives
- Every element that loads later gets its final size up front: images and illustrations have `width` and `height` (or `aspect-ratio`), embeds and players have a fixed box.
- A skeleton has the exact size of the content it replaces. A skeleton that is shorter than the content is worse than none, because everything below it jumps.
- A lazy-loading fallback for something on screen at load is a placeholder with the final size. For something the user just opened, render nothing (see performance.md).
- Lists keep their height while the next page loads (see data-fetching.md). Never blank a list to a skeleton on a refetch or a key change.
- Reserve the space for an error or empty message where the content would be, so the layout around it does not move.

## Never push content down
- Do not insert banners, toasts or notices above content that is already on screen. Use an overlay toast, or a space reserved from the first render.
- New items in a live feed or chat are added at the end, and the view scrolls to them on purpose. Text that streams in updates in place in a box that grows only downward.
- Content that belongs to an item (details, feedback, replies) appears below it, never above it.

## Loading states
- Keep cached content on screen while it refreshes (see data-fetching.md).
- No full-screen spinner over content that is already shown. Show progress inline.
- The app shell (tabs, headers) lives in `src/app` and never remounts on navigation, so it never flickers.

## Fonts
- Self-hosted fonts with `font-display: swap` and a fallback font whose metrics are matched with `size-adjust`, `ascent-override` and `descent-override`, so the swap does not move text.
- Preload only the one font file used above the fold on first load.

## Theme
If the user can pick a theme by hand, apply it before the first paint (a tiny inline script in the HTML entry), never only after the framework starts, or the app flashes the wrong theme.

## Recovering from stale data
A full page reload is not a refresh button. It throws away every cache and re-runs startup. Invalidate the affected queries instead. The only allowed reload is in the root error boundary.

## Check it
- Browser DevTools Performance panel with layout shifts shown, at phone size, with network throttled to Fast 4G and CPU throttled 4x.
- Lighthouse CLS for each new screen. Anything above 0.1 is a review finding.
