# Gotchas

[← AGENTS.md](../../AGENTS.md)

## Build and run

- A running backend locks `bin/`. Stop it before `dotnet build` or `dotnet test`.
- User-secrets load only when `ASPNETCORE_ENVIRONMENT=Development`. Without them the app refuses to
  start, and the error names the missing settings.
- Git warns that LF will become CRLF. That is harmless.

## Data

- `ExecuteSqlRaw` treats `{` and `}` as format placeholders. Seed SQL goes through `EscapeFormat`
  (`Data/DatabaseSetup.cs`); do the same for any new raw SQL.
- Seed data runs only on an empty database.
- Seat base prices come from migration `SeedSeatBasePrices`. Without them, seat holds fail.
- Demo accounts: `admin@cinema.local/admin123`, `staff@cinema.local/staff123`,
  `customer@cinema.local/customer123`.

## Behaviour that looks like a bug but is intended

- Customers cannot sign in to the console: the login form rejects them with an error and no
  redirect.
- Admins can create only `staff` or `admin` accounts from the console.
- The public `GET /api/v1/movies` hides movies that are not `showing`. Operators see all of them.
- A cookie-authenticated API write without `X-CSRF-TOKEN` gets 403 `csrf_failed`, by design. JWT
  requests are not affected.
- A malformed JSON body returns 40001 with generic details. Internal parameter names and .NET types
  are stripped on purpose.
