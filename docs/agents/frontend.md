# React SPA (`frontend/`)

[← AGENTS.md](../../AGENTS.md)

This is the customer-facing site: browsing movies, booking seats, payment and the customer account.
Operator screens live in the Razor console, not here.

## Stack and commands

- React 18, TypeScript, Vite, antd 5 + Tailwind v4, TanStack Query v5, zustand, axios, i18next
  (`vi` / `en`).
- Commands, run in `frontend/`:
  - `npm run dev`, `npm run build`, `npm run lint`
  - `npm test` (vitest)
  - `npm run test:e2e` (Playwright)
- `frontend/.env` sets `VITE_API_BASE_URL=http://localhost:5000/api/v1` (this repo's backend) and
  `VITE_CONSOLE_BASE_URL=http://localhost:5000`.

## Layout

- `src/api/client.ts` is the single axios instance:
  - It adds the Bearer token and refreshes once on a 401.
  - `unwrap()` returns the envelope's `data`.
- `src/api/<domain>.api.ts` holds one API object per domain. Field names match the backend's
  snake_case JSON.
- `src/features/<domain>/` holds the screens, with their own `components/` and `hooks/`.
- `src/routes/`:
  - `index.tsx` is the router and `paths.ts` holds the paths.
  - `ProtectedRoute.tsx` and `RequireRole.tsx` guard routes.
- `src/stores/` holds the zustand stores (auth, app settings). `src/locales/vi.json` and `en.json`
  hold the strings.

## Rules

- Operator routes (`/login`, `/dashboard`, `/counter`, `/catalog`, `/users`, ...) redirect to the
  Razor console:
  - `consolePathFor` in `src/routes/navigation.tsx` maps the route.
  - `src/routes/StaffRedirect.tsx` performs the redirect.
  - `src/utils/console.ts` provides the origin.
  - Do not rebuild operator screens in React.
- Read error details from the envelope (`code`, `reason`, `details`), not from HTTP text.
- Every user-visible string goes through i18n, with keys in both `vi.json` and `en.json`.
