# Structure

## Folders
```
src/
  main                    entry: setup, providers, render
  app/                    the shell: root component, providers, routes, tabs or layout
  features/<feature>/     one folder per feature: pages and their parts
  shared/
    api/                  API client, query functions per domain, query keys
    components/           components used by 2+ features
    hooks/                stateful helpers used by 2+ features
    helpers/              pure helpers (formatting, math)
    i18n/                 i18n setup and locale files
  theme/                  design tokens, global styles
  tests/                  test setup, render helpers, network mocks
```

Folders follow [code-standards, modules-and-files.md](../code-standards/modules-and-files.md) (by feature first). Feature folders match the product's features (`auth`, `projects`, `tasks`, `billing`, `account`). The project skill lists them.

## Layer import rules
| Files in | May import | May not import |
|---|---|---|
| `src/app` | everything | |
| `src/features/<a>` | `src/shared`, own folder | `src/app`, other features |
| `src/shared` | `src/shared` | `src/app`, `src/features` |
| `src/tests` | everything | |

If two features need the same thing, move it to `src/shared`. Enforce these rules with the linter (restricted imports per folder), so a break is a lint error.

## Routing
- Use the router that the UI framework is built for. Do not add a second router.
- All routes are declared in one place in `src/app`. Pages are lazy loaded (see performance.md).
- Route paths are constants in one file (`src/app/paths`). Never type a path string twice.
- Never pass a URL or path that comes from user input, the API or a query string to a link or a navigate call. Navigate only to constants from the paths file, with ids filled into their params. This keeps open redirect bugs out of reach.
- Routes that need login are wrapped by one guard component in `src/app`. Pages do not check auth themselves.
- Use the router for in-app navigation. Never a plain `<a href>` or `window.location`.

## Error tracking
- The error tracking SDK starts in the entry file, before anything renders. A config value (DSN or URL) decides where events go. No value, no events.
- Render errors reach it through the framework's root error hook.
- No personal data: data collection is off and DOM breadcrumbs are off, because they can hold user content. No session replay and no user tracking integrations.
