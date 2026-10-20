# Reliability

A flaky test is worse than no test: it teaches everyone to ignore red builds. Tests must give the same result every run, on every machine, in any order.

## Wait for conditions, not time
- Screens: use assertions that retry until the condition is true, then finish right away.
- End-to-end: use web-first assertions that wait by themselves. Never a fixed wait.
- API: wait for the request. For async effects (a job, a socket message), wait for the event or poll the condition with a short loop that has a max attempt count.
- Wait for the content, not its container. A container can show up before its children.

## No timeouts as fixes
- Never add a longer timeout to one assertion or test to make it pass. It hides which wait is slow and makes the suite slower.
- If the environment needs more time, change it once in the shared config, with a comment saying why.
- A test that needs a long timeout is waiting on real time. Use fake time instead.

## Control time
- Frontend: fake timers, advanced by the test. Always restore real timers after each test.
- Backend: inject a `clock` and set it in the test. Never read the system time directly in code under test.
- Test runs use the UTC time zone and a fixed locale, set in the test config. A test about another time zone sets it on purpose.
- Never wait out a real timer (a 30 second expiry, a 60 second idle limit). Move the clock.

## Control randomness
- Codes, tokens and ids that a test needs to know come from an injected generator, or the test reads them back (from the fake email outbox, from the response).
- No random test data that can change the result. If you use generated data, it must not affect what is asserted.

## Isolation
- Each test creates its own data (its own user, its own project). Never rely on data from another test.
- Each test file resets what it changes: mocks, storage, globals, fake timers, the data cache.
- Override a global only with a clean restore after the test.
- Tests run in parallel. Use unique emails and ids per test so tests never collide.
- Never assert on the order of rows unless the code sorts them.

## Nothing real outside
- No real network, vendors, payment provider, email or app stores in tests.
- No dependence on files outside the repo, the developer's machine, or the current date.

## Prove a new test is stable
Run new and changed tests many times, in shuffled order, before you finish. The stack skill for the test tool has the commands.
Also confirm the test fails when the behavior is broken (break the code, see red, put it back).

## Flaky test policy
- No automatic retries in any test runner. Retries hide the problem.
- A flaky test is a bug. Fix it in the same week, or delete it and open an issue to replace it.
- Never mark a flaky test as skipped and merge.
- When you fix a flaky test, say the cause in the PR (timing, shared state, order, time zone).
