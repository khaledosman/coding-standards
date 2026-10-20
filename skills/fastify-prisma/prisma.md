# Prisma

## Schema mapping
- Model: PascalCase singular, mapped to a snake_case plural table: `model InvoiceItem { ... @@map("invoice_items") }`.
- Field: camelCase, mapped with `@map("snake_case")` when the name has more than one word: `userId String @map("user_id")`.
- IDs: `String @id @default(uuid(7)) @db.Uuid` when the Prisma version supports v7, else `uuid()`.
- `createdAt DateTime @default(now()) @map("created_at") @db.Timestamptz`. Mutable tables: `updatedAt DateTime @updatedAt @map("updated_at") @db.Timestamptz`.
- Every relation sets `onDelete`, and its foreign key has `@@index`.
- Money: `Int` or `BigInt` in the smallest unit. Never `Float` or `Decimal`.
- Composite index for filter plus sort: `@@index([userId, createdAt])`.
- Uniqueness that must hold: `@@unique([userId, period])`, `@unique` on provider event ids.
- Prisma `enum` for small fixed sets. Values in camelCase to match the JSON.

## Query patterns
| Need | Prisma |
|---|---|
| Related rows in one call | nested `select` (`select: { tasks: { select: {...}, orderBy, take } }`) |
| Many ids | `findMany({ where: { id: { in: ids } } })` |
| Many inserts | `createMany` |
| Same change to many rows | `updateMany` |
| Count | `count` |
| Sum, group | `aggregate`, `groupBy` |
| Exists | `findFirst({ where, select: { id: true } })` |
| Page | `take` plus `cursor` and `skip: 1`, with `orderBy` on an indexed column and `id` |
| Complex report | `$queryRaw` tagged template, or TypedSQL |

- Always `select`. Do not load whole rows by default, and never `include` a growing relation without `take`.
- `Promise.all` over many `findUnique` calls is still many queries. Use `in`.

## Atomic conditional update
```ts
const { count } = await tx.balance.updateMany({
  where: { userId, availableMicros: { gte: amountMicros } },
  data: { availableMicros: { decrement: amountMicros }, reservedMicros: { increment: amountMicros } },
})
if (count === 0) {
  throw new AppError('BALANCE_EXHAUSTED', 'Not enough balance')
}
```

## Raw SQL
- `$queryRaw` with a tagged template only. Values are parameters.
- Never `$queryRawUnsafe` or `$executeRawUnsafe`.

## Null at the edge
Prisma returns `null` for nullable columns. Repositories convert it before returning: `dueDate: row.dueDate ?? undefined`.

## Transactions and the Db type
- `plugins/db.ts` creates the one Prisma client and exports `db.transaction(async (tx) => { ... })` (an interactive `$transaction`).
- `type Db = PrismaClient | Prisma.TransactionClient`. Every repository function takes `db: Db` as its first argument.
- Only services call `db.transaction`.

## Migrations
- Change `schema.prisma`, run `prisma migrate dev --name <change>` (through the package's `db:migrate` script), and commit the migration folder in the same change.
- Production runs `prisma migrate deploy` before the new code starts, as its own step or container.
- CI checks that the schema and migrations match: `prisma migrate diff --from-migrations prisma/migrations --to-schema prisma/schema.prisma --exit-code` (exit code 2 means they differ). The shadow database URL is set in `prisma.config.ts` (`datasource.shadowDatabaseUrl`).
- CI runs `prisma migrate reset --force` on an empty database to prove all migrations apply.

## Generated client
- Generate the client into `src/generated/` on install (`postinstall: prisma generate`). Do not commit it. Exclude it from lint.
- The client uses the `pg` driver adapter: `new PrismaClient({ adapter: new PrismaPg({ connectionString, max }) })` in `plugins/db.ts`. Set the pool size with `max` to match the database plan.
- Prisma settings (schema path, migrations path, datasource URL) live in `prisma.config.ts`.
