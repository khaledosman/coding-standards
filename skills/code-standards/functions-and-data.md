# Functions and Data

## Transforms over loops
A loop that builds a value is a transform written the long way. The method name tells the reader which transform it is.

```ts
// Good
const openTasks = tasks.filter((task) => !task.isDone)
const tasksById = new Map(tasks.map((task) => [task.id, task]))
const totalCents = invoices.reduce((sum, invoice) => sum + invoice.amountCents, 0)
const hasOverdue = tasks.some((task) => task.isOverdue)

// Bad
const openTasks = []
for (const task of tasks) {
  if (!task.isDone) {
    openTasks.push(task)
  }
}
```

- Use the language's version: array methods in TypeScript, comprehensions or `map`/`filter` in Python, iterator chains in Rust. In Go, where a plain loop is the idiom, keep the loop short and give the result a clear name.
- A side effect with no result (appending to a request, writing to a log) is not a transform. Write it as a side effect, not inside `map`.
- A loop is right when each step decides whether there is a next one: reading a stream, retrying, walking pages until one is short.
- In the backend, never filter, sort or count rows you loaded from the database in code. The database does that. See [backend-standards, database.md](../backend-standards/database.md).

## Pure logic in its own module
Business rules that do not need I/O (price math, due date rules, grouping, permission rules) live in their own module as pure functions. That makes them easy to test and reuse. UI components, routes and services call them.

## Function shape
- Branch with `if` / `else if` / `else`. When you read or debug, one chain shows which blocks apply and which you can skip.
  ```ts
  // Wrong: three early exits, so every line below each one depends on the ones above
  if (event !== undefined) { return { value: event, done: false } }
  if (failure) { throw failure.error }
  return { value: undefined, done: true }

  // Right: one chain, one block per case
  if (event !== undefined) {
    return { value: event, done: false }
  } else if (failure) {
    throw failure.error
  } else {
    return { value: undefined, done: true }
  }
  ```
- No guard `if` that ends in `return`, `throw`, `continue` or `break` with more code after it. Put the rest of the work in the `else` branch.
- In languages with braced blocks, every `if`, `else` and loop body has braces, even for one line. Elsewhere, use the language's own block syntax.
- One job per function. If you need "and" to describe it, split it.
- Keep functions small: about 50 lines at most, not counting blank lines. Move each step into a function named after what it does. The larger function then reads as a short list of steps, and each step can be read, tested and debugged alone.
- Deep nesting is also a sign to extract a function. Without early returns, small functions keep each branch short.
- More than 3 parameters: pass one object with named fields (or the language's equivalent: keyword arguments, a struct).
- Do not change arguments. Return new values. Copy when you need a changed version.
- No immediately invoked functions (`(async () => { ... })()`), anywhere. Name the function, then call it: `const result = runCleanup()`.

## Dates and money
- Store and send time as ISO 8601 UTC strings. Convert to local time only for display.
- Never do time zone math by hand. Use the platform's date and time zone library for display.
- A calendar date without a time (a due date, a birthday) stays a date. Do not turn it into a date-time, because that can shift it by a day.
- Money is an integer in the smallest unit (`amountCents`, or micros for very small amounts). Never floats for money. Convert to a display string only at the edge.
