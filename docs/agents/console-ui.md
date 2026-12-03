# Razor console (`/admin`, `/account`)

[← AGENTS.md](../../AGENTS.md)

## Two styles of page

- **Pure MVC**: movies and users.
  - Controllers: `Areas/Admin/Controllers/MovieManagementController.cs` and
    `UserManagementController.cs`.
  - Search, filter and paging run on the server. Forms are strongly typed (`ViewModels/*`), with
    ModelState and Post/Redirect/Get.
  - The console login (`Controllers/Web/AccountController.cs`) is an MVC form too.
- **Razor shell + Ajax**: halls, showtimes, concessions, bookings, promotions, pricing, monitoring,
  counter.
  - The view renders the frame, and `wwwroot/js/<page>.js` calls `/api/v1` through
    `wwwroot/js/api.js`.
  - `api.js` sends `X-CSRF-TOKEN`, read from `<meta name="csrf-token">`.

All MVC controllers derive from `Controllers/Web/WebController.cs`, which provides
`[AutoValidateAntiforgeryToken]` and the TempData flash helpers.

## Conventions

- **Identical look**: the markup copies antd class names (`ant-modal`, `ant-switch`,
  `ant-form-item-explain`, ...). Copy existing markup and do not invent styles. After touching a
  view, compare screenshots with the previous version.
- **Create/edit is a server-rendered modal, not a separate page.** Example:
  - `GET /admin/movies/create` renders the Catalog page with
    `Areas/Admin/Views/MovieManagement/_FormModal.cshtml` open (`.ant-modal-mask open`,
    `data-close-href`).
  - Invalid posts re-render the same page with errors.
  - Users work the same way with `Users/_CreateModal.cshtml`.
- When a controller renders another controller's view:
  - Set `ViewData["NavPath"]` so the breadcrumb and active menu stay right.
  - Reference partials by absolute path (`/Areas/Admin/Views/...`).
- Flash: set TempData. `Views/Shared/_Flash.cshtml` shows it as a `CP.toast`.
- Paging: `Views/Shared/_Pager.cshtml` with `ViewModels/PagerModel`.
- Every POST needs the antiforgery token (`<form method="post">` adds it). Logout is POST.
- `wwwroot/js/console.js` holds shared behaviour: the password eye toggle (`data-toggle-password`)
  and the modal-close URL restore.

## i18n

- Views call `@Html.T("key")`. The language comes from the `cp.lang` cookie, default `vi`.
- `Views/LangData.cs` is a generated dictionary. Do not hand-edit it.
- Extra keys go in `Views/Lang.cs`: add each one to both `ViExtra` and `EnExtra`.

## CSS

- Source: `wwwroot/css/input.css` (Tailwind **v4**). Output: `wwwroot/css/site.css`.
- `make css` (`scripts/build-razor-css.cjs`) uses the compiler in `frontend/node_modules`, so run
  `npm ci` in `frontend/` once.
- A new utility class in a `.cshtml` exists only after `make css`. Views compile at build time, so
  rebuild after changing them.
- `tools/tailwindcss.exe` is v3 and cannot read `input.css`. Do not use it.

## React side

Every operator route in React (`/login`, `/dashboard`, `/counter`, `/catalog`, `/users`, ...)
redirects to this console:

- `consolePathFor` in `frontend/src/routes/navigation.tsx` maps the route.
- `frontend/src/routes/StaffRedirect.tsx` performs the redirect.
- `frontend/src/utils/console.ts` provides the console origin.

Do not rebuild operator screens in React.
