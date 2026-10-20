# Theming

## One source of tokens
All colors, spacing, radii and type sizes are design tokens (CSS custom properties) in one file in `src/theme/`. Nothing else defines a color.

| Token family | Examples | Use for |
|---|---|---|
| Design system colors | primary, success, warning, danger (each with contrast, shade and tint) | component color props |
| Globals | background color, text color, font family | page background, base text |
| Spacing | `--<prefix>-space-1` to `--<prefix>-space-8` (rem steps) | gaps, padding |
| Radius | `--<prefix>-radius-sm`, `-md`, `-lg` | cards, bubbles |
| Type scale | `--<prefix>-text-caption`, `-body`, `-title`, `-display` | text sizes |

Our own tokens start with one short project prefix (the project skill names it). Add a token before you use a new value.

## Rules
- No hex, `rgb()` or named colors outside the tokens file.
- Status colors: success for right, danger for errors, warning for caution, never color alone (see accessibility.md).
- Every color must work in light and dark mode. Check both before you finish.
- Text contrast follows accessibility.md.

## Dark mode
- Follow the device setting through `prefers-color-scheme`, so the first paint already has the right colors.
- Our tokens get dark values in a `@media (prefers-color-scheme: dark)` block in the tokens file.
- A manual theme switch is applied before the first paint (see layout-stability.md).

## Styles next to components
- Custom styles go in a scoped style file next to the component (CSS module or the framework's scoped styles).
- Use them for layout (flex, grid, gap) and for setting design system custom properties.
- No inline styles, except for a value computed at runtime that no class can express (a progress width in percent).
- No global class names except in the global styles file in `src/theme/`.

## Units and layout
- `rem` for sizes and spacing so text scaling works. `px` only for 1px borders.
- Space children with `gap` on the parent, not margins on each child.
- Use logical properties (`margin-inline-start`, `padding-inline-end`, `inset-inline-start`) so right-to-left layouts work.
- Flex and grid, no fixed widths for containers.
- Add `min-width: 0` to flex children that hold long text.

## Platform look
If the design system renders a different style per platform (iOS and Android), keep that default so the app feels native. Brand styling (colors, fonts, illustrations) applies on top of both.

## Brand
Brand colors, fonts and image assets come from the project's brand guide and live in `src/theme/` and `src/shared/components/`.
