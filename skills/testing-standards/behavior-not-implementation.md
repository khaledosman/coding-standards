# Behavior, Not Implementation

## What behavior means
Behavior is what someone outside the code can see:
- a user sees text, a button turns disabled, a screen changes, a sound stops
- a client gets a status code, a response body, an error code
- data ends up in the database (read back through the API or a repository)
- a message goes out at a boundary (an email in the fake outbox, a socket message, a call to a vendor fake)

Implementation is how the code gets there: which function called which, what is in component state, which hook ran, which database method was used.

## The refactor test
Ask: "If I rewrite the inside of this code and keep the behavior the same, does this test still pass?"
If not, the test checks implementation. Rewrite it to check the outcome.

```
// Bad: checks how
expect(invoiceRepository.insert).toHaveBeenCalledWith(tx, { projectId, amountCents: 5000 })

// Good: checks what
response = createInvoice(app, user, { projectId, amountCents: 5000 })
expect(response.status).toBe(201)
expect(listInvoices(app, user)).toContain({ amountCents: 5000 })
```

## Do not assert on
- component state, props passed to children, or how many times a component rendered
- private or unexported functions (test them through the public function that uses them)
- which internal function was called, or with which arguments
- CSS classes, DOM structure, element order that the user cannot notice
- exact SQL or ORM calls
- log lines (unless the log is the feature, like an alert)

## Allowed exceptions
Some behavior can only be seen at a boundary or as a cost. These assertions are fine, and the test name says why:
- a vendor fake received a cancel signal when the user stopped the request ("stops the vendor call when the user cancels")
- the number of database queries for a list stays the same as rows grow ("loads the task list in a fixed number of queries")
- a device resource was released ("releases the camera when the page is left")

## Which kind of test
Pick the cheapest test that proves the behavior the way it is really used.

| Kind | Use for | Share of tests |
|---|---|---|
| Unit | pure logic with many cases: price math, date rules, grouping, protocol parsing | many, very fast |
| Component | one screen or part, rendered with real hooks and a mocked network | the main frontend tests |
| Integration | API routes with a real database and fake vendors | the main backend tests |
| End-to-end | the few flows that must never break: sign up, the core flow, payment, account deletion | few, slow |

- Do not unit test a function only to reach a coverage number when an integration or component test already proves its behavior.
- Do write unit tests for logic with many edge cases. It is faster than testing each case through HTTP.

## One behavior per test
A test checks one behavior. It may need several assertions to prove it. If the name needs "and", split it.
