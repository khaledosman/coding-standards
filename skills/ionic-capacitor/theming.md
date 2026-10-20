# Ionic Theming

The universal token rules are in [frontend-standards, theming.md](../frontend-standards/theming.md). Tokens live in `src/theme/variables.css`.

## Ionic variables
| Family | Examples | Use for |
|---|---|---|
| Ionic colors | `--ion-color-primary`, `--ion-color-success`, `--ion-color-danger` (each with `-contrast`, `-shade`, `-tint`, `-rgb`) | component `color` props |
| Ionic globals | `--ion-background-color`, `--ion-text-color`, `--ion-font-family` | page background, base text |

Our own tokens (spacing, radius, type scale) sit next to them with the project prefix.

## Dark mode
Import Ionic's system dark palette in `main.tsx` (`@ionic/react/css/palettes/dark.system.css`). It follows the device setting.

## Right-to-left
Ionic reads `dir` on `<html>` and flips its components.

## Platform modes
Ionic renders `ios` style on iOS and `md` style elsewhere. Keep that default so the app feels native. Do not force one mode. Brand styling applies on top of both.

## Motion
Ionic follows `prefers-reduced-motion` for its own transitions. Custom animations use `createAnimation` (Web Animations API) or CSS, with their own reduced motion block.
