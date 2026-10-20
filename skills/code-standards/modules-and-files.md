# Modules and Files

## Organize by feature or domain
- Top-level folders are features or domains (`tasks/`, `billing/`, `auth/`), not technical kinds (`controllers/`, `services/`, `components/`, `hooks/`, `utils/`).
- Inside a feature, split by layer or kind when it helps: `tasks/task-service.ts`, `tasks/TaskCard.tsx`.
- Everything a feature needs lives in its folder. Deleting a feature means deleting one folder.
- A feature does not reach into another feature's files. It goes through that feature's public entry (its service or its pages), or the shared code moves to a shared folder.
- Code moves to a shared folder only when two or more features use it.
- App-wide parts that belong to no feature (entry point, app shell, framework plugins, vendor adapters, small generic helpers) may have their own top-level folders.

## Named exports only
- Export each thing by its name. No default exports. A named export keeps one name at every call site and works with find-and-rename.
- A framework that requires a default export (some config files) is the only exception. The stack skill lists where.

## No barrel files
Do not add a file that only re-exports other files (`index.ts`, `__init__.py` full of re-exports, `mod.rs` that only does `pub use`). Barrels slow builds, break tree-shaking and cause circular imports. Import the file itself.

Where the language requires a module file (Rust `mod.rs`, Python packages), keep it to what the language needs.

## No namespace imports
In languages with named imports (TypeScript, JavaScript, Python `from x import y`), import the names you use, not "everything as x". A library whose docs require a namespace import is the only exception, and it needs a comment. Languages where every import is a package namespace (Go, `import json` in Python for the standard library) follow their own idiom.

## One main thing per file
- One component, class or main function per file, and the file is named after it. In languages where a file holds a package's related functions (Go, Rust), follow the language's package convention instead.
- Small private helpers used only by that thing may stay in the same file.
- A file over about 250 lines is a sign it does more than one job. Split it in the change that would make it bigger.

## No side effects at import
- Importing a module must not do work: no network calls, no timers, no global setup at the top level.
- Anything that must run at startup is an exported function called once from the entry point (`initErrorTracking()`, `initI18n()`).
- Style files are the only imports allowed just for their side effects.

## Import paths
- One import style per package. The stack skill sets it.
- Import order is set by the formatter. Do not fight it.

## Shared packages
When two apps (client and server) share code, it lives in one shared package that holds only:
- schemas and types for requests, responses and socket messages
- constants both apps need (error codes, supported values)
- pure helpers both apps need

What does not go there: UI code, server-only code, database types, anything with side effects. The shared package depends only on the schema library and itself.
