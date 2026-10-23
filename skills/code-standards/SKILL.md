---
name: code-standards
description: Coding rules for any language: naming, functions, data modeling, errors, async, modules and files. Use whenever you write or review code, with the tool skill for the language.
---

# Code Standards

These rules apply to every language and every project, so code reads the same everywhere. Stack skills (one per language or framework) add the tool details on top. They never contradict these.

## Critical rules

**Always**
- Names read like plain English at the place they are used. See [naming.md](naming.md).
- Booleans read as a yes/no question: `isActive`, `hasAccess`, `canRetry`, `shouldShowPaywall`.
- Functions start with a verb: `formatDueDate`, `archiveTask`, `parseInvoice`.
- One word per concept, from the project's vocabulary, the same in code, UI, docs and specs.
- Units go in the name when a number has one: `durationMs`, `amountCents`, `timeoutSeconds`.
- Validate every input from outside the process with a schema. The schema is the single source of truth for that shape. See [types-and-data.md](types-and-data.md).
- An absent value is the empty value of its type first. Widen the type with "missing" only where empty could be confused with a real value, with one spelling. See [types-and-data.md](types-and-data.md).
- Model anything with states as a tagged union and handle every case.
- Money is an integer in the smallest unit. Time is sent and stored as ISO 8601 UTC.
- Transforms (map, filter, find, some, reduce) over loops that push into a variable. See [functions-and-data.md](functions-and-data.md).
- Branch with `if` / `else if` / `else`. No guard `if` that ends in `return`, `throw`, `continue` or `break`, so a reader can skip the blocks that do not apply. In languages with braced blocks, every `if`, `else` and loop body has braces. See [functions-and-data.md](functions-and-data.md).
- Small functions, one job each, named after what they do. A larger function reads as a short list of calls to them, so its intent is clear. See [functions-and-data.md](functions-and-data.md).
- Run independent I/O at the same time. Every network call has a timeout. See [errors-and-async.md](errors-and-async.md).
- Folders by feature or domain first, then by layer inside. See [modules-and-files.md](modules-and-files.md).
- Named exports, one main thing per file, file named after it.
- A new dependency is the newest stable version, maintained, the only one for its job, with a reason in the PR. See [dependencies.md](dependencies.md).

**Never**
- Abbreviations in names (`usr`, `cfg`, `btn`, `msg`). Single letters only in a sort comparator `(a, b)` or a state updater.
- Bare `true` or `false` arguments at a call site.
- Silencing the type checker (casts, ignore comments) to hide an error.
- Swallowing an error (an empty `catch`, or one that only logs and goes on as if it worked).
- Waiting on independent I/O one call at a time, or calling I/O inside a loop when one batched call can do it.
- Retrying forever, or retrying an operation that is not safe to repeat.
- Default exports, re-export-only "barrel" files, or namespace imports.
- Code that does work at import time.
- A guard `if` that ends in `return`, `throw`, `continue` or `break`, an `if`, `else` or loop body without braces (in languages with braced blocks), or an immediately invoked function. See [functions-and-data.md](functions-and-data.md).

## Topic files
Load only the one your task touches.
- [naming.md](naming.md): reading like English, files, variables, booleans, functions, verbs by layer, event handlers, types, constants, acronyms, the naming map, the vocabulary
- [functions-and-data.md](functions-and-data.md): transforms vs loops, pure logic modules, function shape, immutability, dates and money
- [types-and-data.md](types-and-data.md): schemas at boundaries, absent values, null, zero, three-state booleans, tagged unions, unions instead of enums
- [errors-and-async.md](errors-and-async.md): error codes, throwing, catching, promises and futures, parallel work, timeouts and cancellation, retries
- [modules-and-files.md](modules-and-files.md): feature and domain folders, named exports, no barrels, no namespace imports, one thing per file, side effects, file size, shared packages
- [dependencies.md](dependencies.md): choosing, locking, installing and updating dependencies
