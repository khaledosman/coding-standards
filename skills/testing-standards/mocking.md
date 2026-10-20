# Mocking

Every mock is a place where the test stops checking real code. Mock as little as possible, and only at the edge of our system.

## The boundaries we replace
These are the only kinds of things a test may replace. Each boundary has one shared replacement in the project, so tests do not invent their own. The project skill lists each concrete boundary, its replacement and where it lives.

| Boundary | Replacement |
|---|---|
| HTTP from the frontend to our API | network-level mock handlers |
| Native or device APIs | mocks of our own wrappers around them |
| Outside vendors (AI models, maps, search) | fake adapters with the same interface |
| Payment provider | signed test payloads, a fake API client |
| Email and SMS | a fake sender with an outbox you can read |
| Time | fake timers (frontend), an injected clock (backend) |
| Randomness (codes, tokens, ids) | an injected generator, or read the value back |
| Device input (microphone, camera) | the browser's fake media streams |

Everything else is real: our modules, hooks, services, repositories, the ORM, the database, the data-fetching library, i18n, schemas, formatters.

## Never mock
- our own modules, hooks, services or repositories
- the ORM or the database (use a real database)
- the data-fetching library or the UI framework
- schemas or formatters
- the thing under test

If code is hard to test without mocking our own code, change the code: inject the dependency, or move the pure logic into its own module.

## Fakes over mocks
A **fake** is a small working version of a boundary. A **mock** is a stub with expectations about calls.

```
// Mock: brittle, checks how
sendEmail = mockFunction()
requestLoginCode(app, "ana@example.com")
expect(sendEmail).toHaveBeenCalledWith({ to: "ana@example.com", ... })

// Fake: checks what
requestLoginCode(app, "ana@example.com")
email = emailOutbox.lastTo("ana@example.com")
expect(email.subject).toBe("Your login code")
```

- Fakes keep state and behave like the real thing (a fake model streams output, reports usage and respects cancel signals).
- Fakes follow the same interface as the real adapter, so the type checker keeps them honest.
- Fakes can be told to fail ("next call times out") so error paths are easy to test.

## Mock data must be real-shaped
- Response data in mock handlers and fakes comes from builders that return full, schema-valid objects (see writing-tests.md).
- Mock handlers validate their responses with the shared schema, so a mock cannot drift from the real API contract.
- Never hand-write a partial object that the real API would never return.

## Spies
A spy that only records calls is fine on a boundary when the call itself is the behavior (the socket was closed). Never on our own code.
