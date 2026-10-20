# Styling

The token and unit rules are in [frontend-standards, theming.md](../frontend-standards/theming.md).

- Custom styles go in `Component.module.css` next to the component, with the same name.
- Import the module and use its classes: `className={styles.header}`.
- The global styles file is `src/theme/global.css`.
- `"sideEffects"` for CSS is set as typescript, modules.md says.
- No Tailwind next to the design system.
