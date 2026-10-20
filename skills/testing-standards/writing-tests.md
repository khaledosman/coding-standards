# Writing Tests

## Names
- The outer group names the thing from the outside: a screen, a route, a function. `"POST /v1/projects/:projectId/tasks"`, `"ProjectPage"`.
- Each test is a sentence about behavior that would make sense to a product person: `"shows the new total after an invoice is paid"`, `"returns 404 for another user's project"`.
- Not: `"works"`, `"calls insert"`, `"test 1"`.

## Structure
Arrange, act, assert, with a blank line between each part.

```
test("closes the project when its last task is done", () => {
  user = createUser(app)
  project = createProject(app, user, { tasks: [{ title: "Ship it" }] })

  completeTask(app, user, project.tasks[0])

  expect(getProject(app, user, project.id)).toMatchObject({ status: "closed" })
})
```

- Keep setup short and readable. Move repeated setup into helpers with clear names (`createUser`, `createProject`), not into a big shared "before each" that hides what a test needs.
- No logic in tests: no loops, no `if`, no calculations that repeat the code under test. Write the expected value as a literal.

## Builders
- Test data comes from builders: `buildTask({ status: "done" })` returns a full, schema-valid object, and the test sets only the fields it cares about.
- Builders live in one place per app. Do not hand-write full objects in tests.
- Builders for backend tests write to the database through repositories or the API, so data is real.

## Many cases
Use a table test for one behavior with many inputs:

```
test.each([
  { amountCents: 0, expected: "$0.00" },
  { amountCents: 1999, expected: "$19.99" },
  { amountCents: 100000, expected: "$1,000.00" },
])("formats $amountCents cents as $expected", ({ amountCents, expected }) => {
  expect(formatAmount(amountCents, "en-US", "USD")).toBe(expected)
})
```

## Assertions
- Assert the specific outcome: exact equality, or a partial match on the fields that matter.
- Not vague checks like "is truthy" or "is defined" when you know the value.
- For errors, assert the error code, not the message text.
- For "something did not happen", assert it at the point it would have happened (after the action), and make sure the test would fail if it did happen.

## Snapshots
- No snapshots of components, pages or large responses. They break on every small change and nobody reads the diff.
- A small inline snapshot is fine for a short, stable value, like a formatted string or an error body.

## Coverage
- No global coverage percentage gate. A number does not show whether behavior is tested.
- Money, billing, auth and any wire protocol must have every branch and every error path tested. The project skill may name more.
- When you change code, the tests must cover what you changed.
- Look at the coverage report to find untested behavior, then write a behavior test for it.

## Speed
- Unit and component tests run in milliseconds. If one is slow, it probably waits on real time or does real I/O.
- Keep test files focused. Split a file when it has several unrelated groups, so tests run in parallel.
- Tests sit next to the code they test: `task-service.ts` and `task-service.test.ts`.
