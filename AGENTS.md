# AGENTS.md — Cinema (.NET 8 MVC + Web API + React SPA)

Entry point for AI coding agents. It stays short on purpose: open a detail file from the
table below only when your task touches that area. Cite symbols, not line numbers.

## What this is

A cinema booking system. There is one ASP.NET Core 8 project with three faces. All three share
`backend/Services/` (business rules) and `backend/Models/` (EF Core entities).

| Face | Code | Auth | Users |
| --- | --- | --- | --- |
| JSON API `/api/v1/*` | `backend/Controllers/Api/*` | JWT Bearer | React SPA, Postman |
| Razor console `/admin/*`, `/account/*` | `backend/Areas/Admin/*`, `backend/Controllers/Web/*` | cookie `Web` | staff and admin |
| React SPA | `frontend/` | JWT | customers |

The database is PostgreSQL 17, accessed through EF Core 8 Code-First (migrations in
`backend/Migrations`).

## Commands

```bash
make build      # must end with 0 warnings, 0 errors (stop a running backend first: it locks bin/)
make run        # backend on :5000 (ASPNETCORE_ENVIRONMENT=Development to load user-secrets)
make test       # unit + integration, uses DB "<name>_test"   |  make test-unit: no DB needed
make css        # rebuild Razor CSS (Tailwind v4) after editing classes in .cshtml
cd frontend && npm run dev && npx playwright test   # SPA and e2e
```

## Read next

| Task touches | Read |
| --- | --- |
| API, services, entities, migrations, auth, config/secrets | [docs/agents/backend.md](docs/agents/backend.md) |
| Razor console views/controllers, CSS, console JS | [docs/agents/console-ui.md](docs/agents/console-ui.md) |
| Tests (xUnit, Playwright), test case document | [docs/agents/testing.md](docs/agents/testing.md) |
| Debugging something odd, seed data, demo accounts | [docs/agents/gotchas.md](docs/agents/gotchas.md) |
| React SPA | [docs/agents/frontend.md](docs/agents/frontend.md) |
| Setup for humans | `README.md` |

## Rules that always apply

1. Keep the API contract stable: the envelope `{code,message,data,reason,details}`,
   snake_case JSON, error codes and `reason` strings. React and `postman/` depend on it.
2. Put business rules in `Services/`. Controllers and views stay thin, and the API and MVC call the
   same service methods.
3. The console UI must look identical to before: reuse the existing antd-class markup and do not
   restyle.
4. Never commit secrets, `.env`, uploads in `backend/wwwroot/media/`, or one-off scripts.
5. Done means `make build` is clean and `make test` is green. If views changed, run `make css` too.
   Add every new test case to `docs/TEST_CASES.md`.
6. Commits: Conventional Commits in English, one feature per commit, on a branch rather than `main`.
