# Rendering and Animation

A phone at 60 Hz gives each frame 16 ms. A 120 Hz phone gives 8 ms. Style, layout, paint and our JavaScript all share that time. Miss it and the app stutters. Stutter also delays any audio or video work on the same thread.

## The cost of a change
| A change to | Makes the browser | Cost |
|---|---|---|
| `transform`, `opacity` | composite only (on the GPU) | cheap |
| `color`, `background-color`, `box-shadow`, `border-radius`, `filter` | repaint | medium to high |
| `width`, `height`, `top`, `left`, `margin`, `padding`, `font-size`, adding or removing elements | layout, then paint, then composite | high, and it spreads to neighbors |

## Animate only transform and opacity
- Move with `transform: translate()`, grow with `transform: scale()`, fade with `opacity`.
- Never animate `width`, `height`, `top`, `left`, `margin` or `padding`. To show a panel growing, scale it, or animate a wrapper with `transform`.
- Never animate `box-shadow` or `filter`. To make a shadow appear, fade in a pseudo-element that already has the shadow (`opacity` only).
- Use CSS transitions and keyframes, or the Web Animations API (or the design system's helper built on it). Never animate by updating component state every frame.
- If code must drive motion (following a finger, a live level meter), write to the element's `style.transform` directly inside `requestAnimationFrame`. Do not re-render components per frame.

## will-change and layers
- `will-change: transform` only on an element about to animate, and remove it after. Each layer costs GPU memory, and too many make things slower on cheap phones.
- Never put `will-change` on many list items or on large areas.

## Expensive paint
- `backdrop-filter: blur()`, large `filter: blur()`, and big soft `box-shadow` repaint slowly on mid-range phones. Use them on small, still elements only, never on something that scrolls or animates.
- Large gradients and many overlapping semi-transparent layers on a scrolling area also cost paint. Prefer solid colors there.
- Use `contain: content` on independent widgets (a card, a list item) so changes inside do not cause layout or paint outside.
- Use `content-visibility: auto` with `contain-intrinsic-size` for long off-screen sections (a long feed or log), so the browser skips rendering them until they are near the screen.

## Layout thrashing
Reading layout (`offsetHeight`, `getBoundingClientRect()`, `scrollTop`, `getComputedStyle`) forces the browser to finish any pending layout first. Reading and writing in turns, many times in one frame, forces layout again and again.

```ts
// Bad: read, write, read, write ... one forced layout per item
items.forEach((item) => {
  item.style.height = `${item.offsetHeight + 10}px`
})

// Good: all reads, then all writes, in one frame
requestAnimationFrame(() => {
  const heights = items.map((item) => item.offsetHeight)
  items.forEach((item, index) => {
    item.style.height = `${heights[index] + 10}px`
  })
})
```

- Read a value that cannot change during an interaction once, at the start, and keep it.
- Use `ResizeObserver` instead of reading sizes on `resize`. Use `IntersectionObserver` instead of reading positions on `scroll`.
- Coalesce work from frequent events (scroll, pointer move, sensor or audio level updates) into one `requestAnimationFrame` per frame.

## Keep the main thread free
- No task over 50 ms on the main thread. Long tasks block taps and make Interaction to Next Paint (INP) slow.
- Split heavy work, or move it off the main thread: audio processing in an `AudioWorklet`, other heavy computation in a Web Worker.
- Respond to a tap first (visual feedback in the same frame), then do the work.
- Events that fire often (`scroll`, `touchmove`, `wheel`) get `{ passive: true }` unless the handler calls `preventDefault`.

## Scrolling
- One scroll container per screen. Do not nest scroll containers.
- Do not run layout reads or state updates on every scroll event. Use `IntersectionObserver` for "is this visible" and an infinite scroll component for loading more.
- Keep scrolling areas free of expensive paint (see above).

## Motion
- Respect `prefers-reduced-motion`: turn off decorative motion (bounces, celebratory effects) and shorten the rest to a simple fade. Every custom animation has a `@media (prefers-reduced-motion: reduce)` block.
- Motion has a purpose: show where something came from, confirm an action, or celebrate a win. No motion only for decoration on screens the user reads.
- Durations: 150 to 250 ms for small changes, up to 400 ms for screen changes. Use ease-out for entering, ease-in for leaving.
- Illustrations and characters: vector animation files that animate `transform` and `opacity`, loaded lazily. Pause them off screen or when the app is in the background. One looping animation on screen at a time, at most.

## Measure
- Browser DevTools Performance panel at phone size with CPU throttled 4x: look for long tasks, forced reflows and dropped frames.
- Rendering tab: "Paint flashing" and "Layer borders" to find repaints and too many layers.
- Test animations on a real mid-range Android phone before release. A fast laptop hides problems.
