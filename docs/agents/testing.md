# Testing

[← AGENTS.md](../../AGENTS.md)

The results of the last run and every case are in [../TEST_CASES.md](../TEST_CASES.md).

## xUnit: `tests/Cinema.Api.Tests`

- `Unit/` holds pure tests with no DB, for validation, uploads, lockout, JWT, startup checks,
  paging and log masking.
- `Integration/` boots the real app with `CinemaAppFactory` (`WebApplicationFactory<Program>`):
  - It uses the Development environment and the same connection string as the app.
  - The database name gets the suffix `_test`, so the dev DB is never touched.
  - Startup migrates and seeds that test DB.
- Writing an integration test:
  - Mark it `[DbFact]`. It is skipped when `CINEMA_SKIP_DB_TESTS=1`.
  - Put the class in `[Collection(AppCollection.Name)]`, so all classes share one app and migration
    runs once (two hosts racing on an empty DB collide).
  - Helpers live in the `Http` class: `BearerToken`, `FormLogin`, `AntiforgeryToken`, `Json()`.
    `_app.Client()` gives a client that does not follow redirects but keeps cookies.
  - Use unique e-mails (`Guid.NewGuid()`) for anything you create.
- Number each new case (`TC-Uxx` / `TC-Ixx`) in a comment above the test, and add a row to
  `docs/TEST_CASES.md`.

## Playwright e2e: `frontend/e2e`

- Needs the backend on :5000 and the SPA dev server running.
- Console login selectors are `#email` / `#password`, because the MVC form uses those ids.
- `all-flows.spec.ts` is intermittent: it books the first showtime returned and needs 2 free seats.
  It is not a regression signal on its own.

## UI regression

For console views, take screenshots at 1366×900 before and after the change, then compare them
pixel by pixel. Expect 0 % difference unless the change is intended.
