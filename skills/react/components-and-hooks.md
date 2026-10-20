# Components and Hooks

## React Compiler
Every React project turns on the React Compiler. It memoizes components and values at build time.
- With Vite 8 and `@vitejs/plugin-react` 6, run the compiler through the Babel plugin for Rolldown, for the whole app (not opt-in per file):
  ```ts
  import babel from '@rolldown/plugin-babel'
  import react, { reactCompilerPreset } from '@vitejs/plugin-react'

  plugins: [react(), babel({ presets: [reactCompilerPreset()] })]
  ```
  Dev dependencies: `@rolldown/plugin-babel`, `babel-plugin-react-compiler`, `@babel/core`.
- Turn on the compiler's lint rules (from `eslint-plugin-react-hooks`) in the project's linter, so code the compiler would skip fails lint instead of silently running unoptimized.
- Write the plain expression by default.
- Use `useMemo`, `useCallback` or `React.memo` only with a reason: an expensive calculation you can measure, a value a third-party library checks by identity, or a component the compiler skipped. Add a short comment with the reason.
- Follow the rules of hooks strictly. The compiler silently skips components that break them.
- Dependency arrays on `useEffect` must still be correct. The compiler does not fix effects.

## Hooks
- Call hooks at the top level, never inside conditions or loops.
- A custom hook starts with `use` and does one job. Query hooks are named after the data (`useTasks`), mutation hooks after the action (`useArchiveTask`). See code-standards, naming.md.

## Effects
- Effects sync with something outside React (a socket, a listener, a timer, a device). They are not for computing values or fetching data.
- The effect returns the cleanup (see frontend-standards, performance.md). A timer started from an event handler keeps its handle in a ref.

## Derive, do not copy
The rule is in frontend-standards, performance.md. In React:

```tsx
// Good
const openTasks = tasks.filter((task) => !task.isDone)

// Bad
const [openTasks, setOpenTasks] = useState<Task[]>([])
useEffect(() => setOpenTasks(tasks.filter((task) => !task.isDone)), [tasks])
```

## Render errors
React render errors reach error tracking through the `createRoot` error options (`onCaughtError`, `onUncaughtError`).
