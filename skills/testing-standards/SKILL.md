---
name: testing-standards
description: How to write tests in any language: test behavior, not implementation, mock only outside boundaries, no sleeps or flaky tests. Use whenever you write, fix or review a test.
---

# Testing Standards

A test proves that something a user or client cares about works. It should break only when that behavior breaks, never because the code was refactored, and never at random.

These rules do not depend on a test tool. Stack skills add the how-to for each tool. The project skill lists the project's concrete boundaries, fakes and test helpers.

## Critical rules

**Always**
- Test behavior: what goes in from outside and what comes out where a user or client can see it. See [behavior-not-implementation.md](behavior-not-implementation.md).
- Test the way the user or client uses it: the screen through roles and labels, the API through HTTP. See [like-a-user.md](like-a-user.md).
- Use real code for everything we own. Replace only the outside boundaries (network, vendors, payments, native APIs, time, randomness). See [mocking.md](mocking.md).
- Prefer a fake (a small working version) to a mock with call expectations.
- Wait for a condition, never for a time. See [reliability.md](reliability.md).
- Control time and randomness. Never depend on the real clock, time zone, locale or test order.
- Name a test as a sentence about behavior: `"archives the task when the project is closed"`.
- Cover the error paths, not only the happy path.
- A bug fix comes with a test that fails without the fix.
- Run a new or changed test many times before you trust it (see reliability.md).

**Never**
- Assert on internal state, private functions, framework internals, CSS classes or component structure.
- Mock our own modules, services, repositories, the database or the data-fetching layer.
- Sleeps, fixed waits, or a bigger timeout to make a test pass.
- Retries to hide a flaky test.
- Snapshots of components or pages, or large snapshots of responses.
- Logic in tests (loops, `if`, calculations that repeat the code under test).
- Tests that depend on other tests or on running in a certain order.
- Skipped or focused tests in a merged change.

## Topic files
- [behavior-not-implementation.md](behavior-not-implementation.md): what to test, what not to assert, the refactor test, which kind of test to write
- [like-a-user.md](like-a-user.md): screen tests through roles and labels, API tests through HTTP, end-to-end flows
- [mocking.md](mocking.md): the boundaries we replace, fakes vs mocks, real-shaped mock data, spies
- [reliability.md](reliability.md): no sleeps or timeouts, time, randomness, isolation, flaky test policy
- [writing-tests.md](writing-tests.md): test names, structure, builders, table tests, assertions, snapshots, coverage, speed
