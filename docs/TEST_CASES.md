# Test cases

How the Cinema system is tested, and the results of the last full run (2026-12-03).

| Level | Tool | Where | Count | Result |
| --- | --- | --- | --- | --- |
| Unit | xUnit | `tests/Cinema.Api.Tests/Unit` | 26 cases (51 runs incl. data rows) | 51 / 51 passed |
| Integration (real app + PostgreSQL) | xUnit + `WebApplicationFactory` | `tests/Cinema.Api.Tests/Integration` | 21 | 21 / 21 passed |
| End-to-end UI (Razor console + React SPA) | Playwright | `frontend/e2e` | 19 tests + 13 demo scenarios | 18 / 19 in the full-suite run; the 19th (`all-flows`) passes alone (see note) |
| UI regression vs. previous version | Playwright screenshots + pixel diff | manual run | 17 screens | no unintended change |

## How to run

```bash
# Unit + integration (needs PostgreSQL; uses a separate database "<db>_test",
# created, migrated and seeded automatically)
dotnet test tests/Cinema.Api.Tests

# Skip the database tests (unit tests only)
CINEMA_SKIP_DB_TESTS=1 dotnet test tests/Cinema.Api.Tests

# End-to-end (backend on :5000, Vite dev server on :5173)
cd frontend && npx playwright test
```

The integration tests read the connection string the same way the app does (user-secrets or the
`ConnectionStrings__CinemaDb` environment variable) and append `_test` to the database name, so the
development database is never modified.

## Unit tests

| ID | Objective | Input | Expected | Actual | Result |
| --- | --- | --- | --- | --- | --- |
| TC-U01 | Valid registration passes validation | `a@b.vn`, `secret123`, `Nguyen Van A` | no errors | no errors | Pass |
| TC-U02 | Invalid registration is rejected per field | email `not-an-email`, password `123`, empty name | errors on Email, Password, FullName | errors on Email, FullName, Password | Pass |
| TC-U03 | Password longer than bcrypt's 72-byte limit is rejected | 73-char password | error on Password | error on Password | Pass |
| TC-U04 | Valid movie request passes | complete `MovieRequest` | no errors | no errors | Pass |
| TC-U05 | Duration outside 1..600 is rejected | 0, 601 | error on Duration | error on Duration (both) | Pass |
| TC-U06 | Unknown age rating is rejected | `X18`, `p` | error on AgeRating | error on AgeRating (both) | Pass |
| TC-U07 | Release date must be `yyyy-MM-dd` | `01/12/2026`, `2026-1-1` | error on ReleaseDate | error on ReleaseDate (both) | Pass |
| TC-U08 | Unknown movie status is rejected | `archived` | error on Status | error on Status | Pass |
| TC-U09 | Seat hold needs at least one seat | empty `seat_ids` | error on SeatIds | error on SeatIds | Pass |
| TC-U10 | Create-operator form validates email and password length | `not-an-email`, `12345` | errors on Email, Password | errors on Email, Password | Pass |
| TC-U11 | Admin cannot create a customer account from the console | role `customer` | error on Role | error on Role | Pass |
| TC-U12 | Role change accepts known roles only | `admin` / `root` | valid / invalid | valid / invalid | Pass |
| TC-U13 | Image URL accepts http(s) or `/media/` only | 8 URLs incl. `/media/../appsettings.json`, `javascript:` | 3 accepted, 5 rejected | 3 accepted, 5 rejected | Pass |
| TC-U14 | Image URL: empty allowed, > 512 chars rejected | `null`, `""`, 532-char URL | valid, valid, invalid | valid, valid, invalid | Pass |
| TC-U15 | Upload checks file signature (magic bytes), not just the extension | PNG/JPEG/WebP headers; SVG text named `.png`; PNG bytes named `.jpg`; GIF | 3 accepted, 3 rejected | 3 accepted, 3 rejected | Pass |
| TC-U16 | Validation error keys are snake_case field names | `$.release_date`, `ReleaseDate`, `r.FullName`, `$.seat_ids[0]`, `$` | `release_date`, `release_date`, `full_name`, `seat_ids`, `body` | same | Pass |
| TC-U17 | Error envelope hides internal names and .NET types | ModelState with `r` and a `System.Guid` JSON error | `{ seat_ids: "invalid value" }` only | same | Pass |
| TC-U18 | Login lockout after N failures, per email + IP | 3 failures (max 3), mixed case / spaces | 429 `login_locked` with `retry_after_seconds`; other IP not locked; reset clears | as expected | Pass |
| TC-U19 | JWT pair round-trips claims | uid, email, role `admin` | same claims back; refresh `jti` matches | same | Pass |
| TC-U20 | JWT: refresh token cannot be used as access token; foreign key / garbage rejected | refresh token, token signed with another key, `not.a.jwt` | 401 each | 401 each | Pass |
| TC-U21 | Startup refuses to run without secrets | short access secret, nothing else | exception naming the 4 missing settings | exception naming all 4 | Pass |
| TC-U22 | Startup accepts complete configuration | all secrets set | no exception | no exception | Pass |
| TC-U23 | Paging input is normalised | `(null,null)`, `(3,20)`, `(-1,999)` | `(1,10)`, `(3,20)`, `(1,10)` | same | Pass |
| TC-U24 | Pager computes pages and links | 21 items, size 10 | 3 pages, `...&page=3&page_size=10` | same | Pass |
| TC-U25 | Seat row labels | 1, 26, 27 | `A`, `Z`, `AA` | same | Pass |
| TC-U26 | E-mail addresses are masked in logs | `nguyen.van.a@gmail.com`, `noatsign`, `null` | `n***@gmail.com`, `***`, `(empty)` | same | Pass |

## Integration tests (whole application, real PostgreSQL)

| ID | Objective | Input | Expected | Actual | Result |
| --- | --- | --- | --- | --- | --- |
| TC-I01 | Application starts (migrations + seed) and is healthy | `GET /api/v1/health` | 200 | 200 | Pass |
| TC-I02 | Data annotations produce the standard error envelope | register `{email:"bad",password:"1",full_name:""}` | 400, `code 40001`, `details.email/password/full_name` | as expected | Pass |
| TC-I03 | Malformed JSON gives a clean 40001 | body `{bad json` | 400, 40001, no `System.*`, no parameter name | as expected | Pass |
| TC-I04 | Wrong password | admin + wrong password | 401 | 401 | Pass |
| TC-I05 | Brute-force protection | 5 failed logins, then a 6th | 429 `login_locked` | 429 `login_locked` | Pass |
| TC-I06 | Register then log in | new e-mail, `secret123` | token; `/users/me` returns the e-mail, role `customer` | as expected | Pass |
| TC-I07 | Admin API needs authentication | `GET /api/v1/admin/users` without token | 401 | 401 | Pass |
| TC-I08 | Admin API needs the admin role | same, customer token | 403 | 403 | Pass |
| TC-I09 | Movie CRUD over the API (JWT) | invalid body, then valid movie with `/media/` poster, then delete | 400 with `title`,`duration`; 201; 200; delete OK; 404 | as expected | Pass |
| TC-I10 | Public list shows only movies on sale | `GET /api/v1/movies` anonymous | every item `showing` | as expected | Pass |
| TC-I11 | Console requires sign-in | `GET /admin` anonymous | 302 to `/account/login` | as expected | Pass |
| TC-I12 | CSRF: form post without antiforgery token | `POST /account/login` without token | 400 | 400 | Pass |
| TC-I13 | Server-side validation on the login form | `not-an-email`, empty password | form re-rendered with Email and Password errors | as expected | Pass |
| TC-I14 | Open-redirect protection | valid login with `ReturnUrl=https://evil.example/` | redirect stays on this site | as expected | Pass |
| TC-I15 | Customers cannot use the operator console | customer credentials on console login | form re-rendered, no cookie; `/admin/users` → login | as expected | Pass |
| TC-I16 | Dashboard query over navigation properties | `GET /admin` as admin | "upcoming showtimes" card rendered | as expected | Pass |
| TC-I17 | CSRF: cookie-authenticated API write without token | `POST /api/v1/movies` with console cookie only | 403 `csrf_failed` | 403 `csrf_failed` | Pass |
| TC-I18 | CSRF: same request with `X-CSRF-TOKEN` | token from page `<meta>` | passes CSRF, reaches validation (400 / 40001) | as expected | Pass |
| TC-I19 | Movie management MVC round trip | invalid form; create; edit; status → coming soon; delete without / with token | errors re-rendered; 302s; values saved; 400 without token; 302; then 404 | as expected | Pass |
| TC-I20 | User management MVC | invalid create; valid create (staff); role → admin; lock; log in as locked user | errors re-rendered; 302s; locked user cannot sign in | as expected | Pass |
| TC-I21 | Logout is POST + antiforgery only | `GET /account/logout`; then POST with token | 405; 302, `/admin` requires login again | as expected | Pass |

## End-to-end UI tests (Playwright, `frontend/e2e`)

| ID | Spec | What it covers | Result |
| --- | --- | --- | --- |
| TC-E01 | `admin-console.spec.ts` | every console page loads without script errors | Pass |
| TC-E02 | `admin-functions.spec.ts` › users | search; create in modal with server-side errors; password eye toggle; role change; lock switch; toasts | Pass |
| TC-E03 | `admin-functions.spec.ts` › bookings | filters + detail drawer | Pass |
| TC-E04 | `admin-functions.spec.ts` › discounts / campaigns / articles | full create–edit–delete cycles | Pass |
| TC-E05 | `admin-functions.spec.ts` › pricing / monitoring / counter / profile | base prices, rules, audit log, batch job, box office, profile and sessions | Pass |
| TC-E06 | `admin-functions.spec.ts` › login | login validation and error message | Pass |
| TC-E07 | `all-flows.spec.ts` | customer booking: seats → hold → mock payment → tickets | Intermittent (see note) |
| TC-E08 | `full-crawl.spec.ts` | every React and console route, no console errors | Pass |
| TC-E09 | `client-admin-nav.spec.ts`, `hop-console.spec.ts`, `avatar-menu.spec.ts` | navigation from the React site to the console and back | Pass |
| TC-E10 | `login-check.spec.ts`, `admin-react.spec.ts` | React login/register pages and React operator screens | Pass |

### Demo scenarios (`demo-scenarios.spec.ts`, visible browser)

Run with `demo.cmd` at the repo root (a menu by role and speed; it starts the backend and the SPA when
they are down), or with `cd frontend && npx playwright test e2e/demo-scenarios.spec.ts [--grep @staff]`.
Each scenario is tagged by role: `@flow`, `@customer`, `@admin`, `@staff`, `@security`. The browser
window opens maximised and every step is slowed down (`DEMO_SLOWMO`, ms) so it can be watched.
`DEMO_HEADLESS=1` runs it without a window.
Each test makes its own accounts and picks a showtime that still has free seats, so it does not depend
on earlier runs. Last run (2026-12-03): 13 / 13 passed, both headed and headless.

| ID | Scenario | Expected | Result |
| --- | --- | --- | --- |
| TC-E22 | End-to-end business flow, two windows (admin + customer): admin creates a movie (MVC form, "showing") and a showtime; the customer finds it on the website, picks day and time, books 2 seats and pays; admin finds the order in Bookings; the counter looks it up and hands the tickets over | movie and showtime saved; booking `confirmed`; order listed with the movie title; `collected_at` set; demo showtime cancelled afterwards | Pass |
| TC-E11 | Customer books 2 seats and pays (mock gateway "Pay now") | booking `confirmed`, 2 tickets, ticket page shown | Pass |
| TC-E12 | Realtime: customer A holds seats while customer B has the same seat map open | B's seats become disabled without reload; enabled again after A cancels | Pass |
| TC-E13 | Two customers hold the same seat at the same instant | exactly one 201, one 409 | Pass |
| TC-E14 | Same hold sent twice with one `idempotency_key` | same booking id both times | Pass |
| TC-E15 | Card declined at the gateway | booking not confirmed (stays `pending`, seats kept) | Pass |
| TC-E16 | Movie management (MVC): empty form, create, edit, delete | field errors re-rendered; saved / deleted toasts | Pass |
| TC-E17 | Showtimes tab order | start times ascending (nearest first) | Pass |
| TC-E18 | Attach / detach a discount code on a campaign | code appears, then disappears | Pass |
| TC-E23 | Counter staff: a customer has paid online; staff signs in to the console, opens `/admin/users` directly, then looks the order up at the counter and hands the ticket over | menu shows Counter but not Users; `/admin/users` redirects to `/account/denied`; the order gets `collected_at` | Pass |
| TC-E19 | Customer account on the console login | stays on the login page; `/admin/users` redirects to login | Pass |
| TC-E20 | Five wrong passwords, then a sixth attempt | "invalid email or password" ×5, then "locked" | Pass |
| TC-E21 | Cookie-only API write without / with `X-CSRF-TOKEN` | 403 `csrf_failed` / 400 validation | Pass |

TC-E12 found a real defect: the event stream sent `seats: ["<id>", …]` while the React seat map expects
`seats: [{ id, status }]` (and a first `connected` frame), so other customers' screens never updated.
`SseController` now sends the same frames as the original service.

Note: `all-flows.spec.ts` passed in 3 of 5 runs (always when run alone or after the console specs; it
failed twice inside the full suite at `expect(avail.length).toBe(2)`). The spec always books the first
showtime returned by `GET /showtimes` and needs two free seats there, so the result depends on the
clock and on seats left by earlier runs. It does not touch the parts changed in this version (it uses the
React site and the JSON API); the same booking flow is verified by the API script below.

## API booking flow (manual script against :5000)

| Step | Request | Expected | Actual |
| --- | --- | --- | --- |
| 1 | customer login | token | token |
| 2 | seat map of an upcoming showtime | seats with `showtime_seat_id` and price | standard seat 70 000 ₫ |
| 3 | `POST /orders/hold` one seat | 201, booking id, total 70 000 | as expected |
| 4 | `POST /orders/hold` with no seats | 400, `details.seat_ids` | as expected |
| 5 | `POST /orders/{id}/pay` (mock) | redirect URL + `txn_ref` | as expected |
| 6 | mock gateway "pay" (IPN) | 302 to return URL | 302 |
| 7 | status / confirm / tickets | `confirmed`, tickets issued | `confirmed`, tickets issued |

## UI regression check

The console of the previous version (git `HEAD`) and of this version were run side by side on copies
of the same database. 17 screens were captured at 1366×900 and compared pixel by pixel.

| Screen | Difference | Explanation |
| --- | --- | --- |
| Movies list, Users list, Movie edit modal, User create modal | 0.00 % | identical (now server-rendered MVC) |
| Movie create modal | 0.04 % | release date now pre-filled with today |
| Halls, Showtimes, Concessions, Bookings, Promotions, Pricing, Counter, Profile, Login (invalid) | 0.00 % | unchanged |
| Dashboard | new card at the bottom | "Upcoming showtimes" table added; everything above unchanged |
