# Metered Usage

For any feature that calls a paid API (AI models, speech, SMS, maps) on behalf of a user who pays per use. The rule: a user can never spend more than their balance.

## Units
- Keep the balance in one internal unit tied to real vendor cost, stored as an integer (for example micros: 1 unit = $0.000001). Never floats.
- Prices live in a table: vendor, unit (token, second, character), price per unit, valid from. Every usage event stores the price it used.

## Tables
| Table | Holds | Changes |
|---|---|---|
| `balances` | one row per user: `available_micros`, `reserved_micros` | atomic conditional updates only |
| `reservations` | open holds for one unit of work: amount, owner, created at | created, then settled or released |
| `ledger` | every balance change: amount (+/-), reason, source id | append only |
| `usage_events` | every vendor call: vendor, unit, amount, price, cost | append only |

The balance row and the ledger change in the same transaction. The sum of the ledger must always equal the balance.

## The lifecycle of one unit of work
```
reserve(estimated max cost)
  -> call vendors (outside any transaction)
  -> settle(actual cost)   on success
  -> release()             on failure, timeout, cancel or disconnect
```
1. **Reserve**: one conditional update moves the estimate from available to reserved (see database.md, Atomic updates). If it fails, stop with `BALANCE_EXHAUSTED`.
2. **Call vendors** with metering on every call.
3. **Settle**: in one transaction, write `usage_events`, write a ledger debit for the actual cost, remove the reservation, and return the unused part to available.
4. **Release**: return the whole reservation. Use `try/finally` (or the language's equivalent) so every exit path ends in settle or release. No path may leave a reservation open.

Decide in the product spec whether a failed unit of work is charged. Record its usage events for cost tracking either way.

## Fail closed
- If a vendor does not report usage, charge the reserved estimate and log a warning.
- If a price is missing for a vendor unit, do not make the call. Error `PRICING_MISSING`, alert.
- A cost of `0` is a real value. Check for absence explicitly, not with a falsy check (see code-standards, types-and-data.md).

## Background jobs
- Stale reservation sweep: every minute, release reservations older than the max time one unit of work can take. Log each one, because it means a code path missed release.
- Periodic grants (monthly plan balance): unique on (user, period), so running twice is safe.
- Expiry: each expiry is a ledger row, never a silent change to the balance.

## Free tier caps
- A per-user free balance.
- A global daily cap on total free cost, checked in reserve for free users. When reached, stop free usage with its own error code.

## Payments
- The payment provider is the source of truth for subscriptions and payments. Store only its ids and the state you need.
- Each provider event is processed once (unique event id) in one transaction: update the subscription, write ledger rows.
- A refund removes the unused balance from that payment, never more than the user has.
- Use the provider's sandbox in development and tests (see ci-cd-standards, pipeline.md).
- Webhook security rules are in security.md.

## Tests you owe
Any change here needs tests for: reserve with not enough balance, settle, release on vendor error, release on timeout, release on client disconnect, concurrent reserves for the same user, a duplicate webhook, and the ledger sum matching the balance.
