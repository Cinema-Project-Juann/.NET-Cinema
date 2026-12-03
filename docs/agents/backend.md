# Backend (`backend/`)

[← AGENTS.md](../../AGENTS.md)

## Startup and wiring: `Program.cs`

- Registers DI. Most services are scoped; `JwtService`, `MediaStorage`, `LoginLockout` and `SseHub`
  are singletons, and `JobsHostedService` runs background jobs.
- Auth: the default scheme `Smart` picks JWT when an `Authorization` header is present, otherwise the
  `Web` cookie. Razor Ajax therefore needs no token.
- Configures antiforgery (header `X-CSRF-TOKEN`) and the rate-limit policies `auth`, `hold` and
  `public`.
- Startup order: `StartupChecks` (secrets) → EF `Migrate()` → seed if the DB is empty. Any failure
  is logged as Critical and the app stops.

## Data

- `Models/Entities*.cs` are the entities, with snake_case columns. Relationships and FKs are
  configured in `Data/CinemaDbContext.ConfigureRelationships`.
- `Migrations/` holds the schema history (`InitialCreate` → `AddEntityRelationships` →
  `RestoreColumnDefaults` → `SeedSeatBasePrices`).
  - Never edit an applied migration. Add a new one with `make migrate-add name=X`.
- `Data/DatabaseSetup.cs` seeds from `database/seed/*.sql` in one transaction.
- `database/cinema.sql` is the full dump. Refresh it with `make db-dump`.

## API layer

- Controllers in `Controllers/Api/*` derive from `ApiController` (`Common/ApiEnvelope.cs`) and return
  `OkData`, `CreatedData` or `PagedData`.
- Errors: services throw `ApiException.BadRequest/NotFound/Conflict/Forbidden/...`.
  `ApiExceptionMiddleware` turns them into the envelope.
  - The numeric codes are in `ErrorCodes`. Example: `40001` is a validation error, with `details`
    keyed by snake_case field.
- Validation has two layers:
  - Data annotations on the request records in `Dtos/`. Custom attributes are in
    `Common/ValidationAttributes.cs`, and `Common/ValidationResponse.cs` maps `ModelState` to
    `details`.
  - DB-dependent rules live in the service.
- Writes are audited automatically (`Services/AuditFilter.cs` → table `audit_logs`).

## Auth and security

- JWT: `Common/JwtService.cs` (HS256, two secrets, claims `uid/email/role/typ`).
- Login lockout: `Services/LoginLockout.cs` locks for 5 minutes after 5 failures, keyed by email and
  IP.
- `Middleware/AccountStatus.cs` refuses locked or deleted accounts on every request and reads the
  role from the DB.
- `Middleware/CookieApiCsrf.cs` blocks a cookie-only `/api` write without the antiforgery token
  (403 `csrf_failed`).
- `Common/MediaStorage.cs` validates uploads: 5 MB, jpg/png/webp, magic bytes, random file names.
- Logging: use `ILogger` for business events, and mask e-mail addresses with `Common/LogMask.cs`.

## Configuration and secrets

- `appsettings.json` leaves these empty: `ConnectionStrings:CinemaDb`, `Jwt:AccessSecret`,
  `Jwt:RefreshSecret` (≥ 32 chars) and `Payment:MockSecret`. `Common/StartupChecks.cs` refuses to
  start without them.
- Local: `dotnet user-secrets` (id `cinema-api-dev-secrets`, loaded in Development only), or env
  vars such as `ConnectionStrings__CinemaDb`.
- Docker: copy `.env.example` to `.env` (gitignored) and fill it in.
