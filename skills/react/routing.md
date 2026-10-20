# Routing and Lazy Pages

The universal routing rules (one routes file, paths as constants, safe navigation, one auth guard) are in [frontend-standards, structure.md](../frontend-standards/structure.md).

## Lazy pages with named exports
Every page is lazy loaded. `React.lazy` needs a default export, so map the named export:
```tsx
const ProjectPage = lazy(() =>
  import('#/features/projects/ProjectPage.tsx').then((module) => ({ default: module.ProjectPage })),
)
```

## Suspense fallbacks
`null` or a sized placeholder, as frontend-standards, layout-stability.md says.

## Router version
If the UI library ships its own router integration, use the router version it lists as a peer dependency. Do not add another router.
