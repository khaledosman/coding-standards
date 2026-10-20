# Test Like a User

A test should use the code the way its real user does. For a frontend, that is a person with a screen. For an API, that is an HTTP or socket client.

## Screens
Render screens in a real browser when the UI library depends on browser behavior. A fake DOM that drops events or layout tests something that does not match the app.

Find things the way a person finds them, in this order:
1. by role with its accessible name: the button named "Archive task"
2. by label, for form fields
3. by visible text, for text that is not interactive
4. by test id, only when none of the above is possible. Add a comment saying why.

Never find elements with CSS selectors or class names.

If you cannot find an element by role or label, the screen is probably not accessible. Fix the screen, not the test.

Act the way a person acts:
- click, type and select through real browser events
- type into fields, do not set values directly
- go through the real navigation, not by rendering a page in a state the user cannot reach

Assert what a person sees or hears:
- text on screen, a toast, a button that is now disabled, a new screen
- a device indicator turned off, playback stopped
- not internal state, not which function was called

Use the real source-language translations in tests, so test text matches what a user reads.

## API
- Call routes over HTTP (or the framework's in-process request helper), the way the client does: same headers, same auth, same body shape.
- Assert the status code, the response body, and the effect you can read back through the API.
- For a socket gateway, connect a real socket client and exchange real protocol messages.
- For webhooks, send a payload signed the way the provider signs it.
- Do not call services or repositories directly in a route test. Unit tests of a service are fine when the service has logic with many cases.

## End-to-end
- Drive the real app in a phone-sized browser (or the main target device size) against the real API with fake vendors.
- Find elements by role, label and text, same order as above.
- Use assertions that wait for the condition by themselves.
- Each test signs up its own user. Do not share accounts between tests.
- Keep end-to-end tests to the critical flows in behavior-not-implementation.md. Test details in component and integration tests.
