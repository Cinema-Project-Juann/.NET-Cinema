# Cinema .NET — ASP.NET Core MVC + Web API (hybrid với React SPA), EF Core Code-First

Port .NET 8 của backend Go (`D:\Code\Go\backend`), giữ nguyên React (`frontend/`, copy từ Go).

## Kiến trúc (web + api dùng chung Models/Services)

- **RESTful JSON** `Controllers/Api/*` → `/api/v1/*`, envelope `{code,message,data,reason,details}`,
  JSON snake_case, tương thích token/front React cũ.
- **MVC Razor** `Controllers/Web/*` + `Areas/Admin/*` (console cho staff/admin):
  - **MVC thuần (server-rendered)**: Phim (`MovieManagementController`) và Người dùng
    (`UserManagementController`) — list + tìm kiếm + phân trang phía server, form strongly-typed
    (`ViewModels/*`) với data annotations, `ModelState`, antiforgery, Post/Redirect/Get + TempData,
    upload ảnh qua form. Login console (`AccountController`) cũng là form MVC. Dashboard có bảng
    "suất sắp chiếu" truy vấn LINQ qua navigation properties.
  - Các trang còn lại: view Razor + Ajax gọi chính `/api/v1/*` bằng `wwwroot/js/api.js`.
- **React SPA** (`frontend/`): toàn bộ mặt khách hàng (xem phim, đặt vé, thanh toán, tài khoản).
- Chung: `Services/*` (nghiệp vụ), `Models/*` (entities + navigation properties),
  `Data/CinemaDbContext` (quan hệ/FK cấu hình trong `ConfigureRelationships`).

## Database (EF Core Code-First)

- Schema do **EF Core migrations** trong `backend/Migrations` quản lý:
  `InitialCreate` → `AddEntityRelationships` (26 FK) → `RestoreColumnDefaults` →
  `SeedSeatBasePrices`.
- Khi khởi động, app tự `Migrate()` rồi, nếu DB trống, nạp dữ liệu demo từ
  `backend/database/seed/*.sql` (trong một transaction). Lỗi migrate/seed ⇒ ghi log Critical và dừng
  app (không chạy tiếp với DB hỏng).
- Bản dump đầy đủ (schema + dữ liệu demo): `backend/database/cinema.sql`.
  Khôi phục: `createdb cinema && psql -d cinema -f backend/database/cinema.sql` (psql ≥ 17.6).
  Tạo lại dump: `make db-dump`.
- Tạo migration mới: `make migrate-add name=TenMigration`.

## Cấu hình & secrets

Không có secret nào trong git: `appsettings.json` để trống connection string, JWT secrets và
mock-payment secret. App **từ chối khởi động** nếu thiếu (`Common/StartupChecks.cs`;
JWT secret tối thiểu 32 ký tự).

- **Docker**: `cp .env.example .env` rồi điền giá trị thật (`.env` đã được gitignore).
- **Chạy trên máy (Development)** — dùng `dotnet user-secrets`:

  ```bash
  cd backend
  dotnet user-secrets set "ConnectionStrings:CinemaDb" "Host=localhost;Port=5433;Database=cinema;Username=postgres;Password=<mật khẩu>"
  dotnet user-secrets set "Jwt:AccessSecret"  "<chuỗi ngẫu nhiên ≥ 32 ký tự>"
  dotnet user-secrets set "Jwt:RefreshSecret" "<chuỗi ngẫu nhiên khác ≥ 32 ký tự>"
  dotnet user-secrets set "Payment:MockSecret" "<chuỗi ngẫu nhiên>"
  ```

  Hoặc đặt biến môi trường `ConnectionStrings__CinemaDb`, `Jwt__AccessSecret`, ...

## Bảo mật

- Mật khẩu băm BCrypt; khóa đăng nhập 5 phút sau 5 lần sai (theo email + IP); rate limit cho
  `/auth`, giữ ghế và API công khai.
- **CSRF**: form MVC có antiforgery token (`[AutoValidateAntiforgeryToken]` trên `WebController`);
  Ajax của console gửi header `X-CSRF-TOKEN` (lấy từ `<meta name="csrf-token">`);
  `CookieApiCsrfMiddleware` chặn request ghi vào `/api` chỉ dựa vào cookie mà không có token (403
  `csrf_failed`). React dùng JWT Bearer nên không bị ảnh hưởng. Logout là POST.
- **Validation** hai lớp: data annotations trên DTO/ViewModel (lỗi trả về cùng envelope
  `40001` + `details` theo tên field) và rule nghiệp vụ trong Services.
- **Upload ảnh**: tối đa 5 MB, chỉ jpg/png/webp, kiểm tra magic bytes, tên file GUID
  (`Common/MediaStorage.cs`). URL ảnh chỉ nhận http(s) hoặc `/media/...`.
- Chống open redirect sau login (`Url.IsLocalUrl`); cookie HttpOnly + SameSite.
- **Logging**: log một dòng có timestamp; ghi các sự kiện nghiệp vụ (đăng nhập/khóa, đặt/hủy
  vé, thanh toán/IPN/hoàn tiền, thay đổi phim/người dùng, CSRF bị chặn), email được che
  (`n***@domain`). Mọi API ghi còn được lưu vào bảng `audit_logs`.

## Kiểm thử

- `make test` (= `dotnet test tests/Cinema.Api.Tests`): 51 unit + 21 integration test. Integration
  chạy toàn bộ app thật (`WebApplicationFactory`) trên DB riêng `<tên DB>_test`, không đụng DB dev.
  `make test-unit` chỉ chạy unit test (không cần PostgreSQL).
- E2E UI: `cd frontend && npx playwright test` (backend :5000 + Vite :5173).
- Bảng test case (mục tiêu / input / kỳ vọng / thực tế / kết quả): [docs/TEST_CASES.md](docs/TEST_CASES.md).

## Auth hai mặt

- API/React: JWT Bearer HS256, claims `uid/email/role/typ`, 2 secret riêng (tương thích Go).
- Web/Razor: cookie scheme `"Web"` (`/account/login`, staff/admin only).
- Scheme mặc định `"Smart"`: có header `Authorization` → JWT, không có → cookie.
  Nên Ajax trong Razor không cần gắn token thủ công.
- `AccountStatusMiddleware`: token của account bị khóa/xóa → 403/401 ngay; role lấy từ DB.

## Chạy nhanh bằng Docker (Không cần cài .NET SDK hay Node.js)

Khởi động toàn bộ hệ thống (PostgreSQL, .NET backend tự migrate & seed, React frontend):

```bash
cp .env.example .env   # lần đầu: điền mật khẩu DB và các secret
docker compose up -d --build
```

- **Frontend (Khách hàng):** [http://localhost:3000](http://localhost:3000)
- **Backend / Admin Console:** [http://localhost:5000/admin](http://localhost:5000/admin) (Đăng nhập: `admin@cinema.local` / `admin123`)
- **Swagger API Docs:** [http://localhost:5000/swagger](http://localhost:5000/swagger)

Để dừng hệ thống:
```bash
docker compose down
```

---

## Chạy thủ công trên máy host (Local Development)

1. Cài .NET 10 SDK + .NET 8 runtime (app target net8.0):
   `winget install Microsoft.DotNet.SDK.10`, `Microsoft.DotNet.Runtime.8`,
   `Microsoft.DotNet.AspNetCore.8`.
2. PostgreSQL: `docker compose up -d postgres` (cổng 5433, cần `.env`) hoặc PostgreSQL có sẵn.
3. Đặt secrets bằng `dotnet user-secrets` (xem mục *Cấu hình & secrets*).
4. `dotnet build Cinema.sln` → `ASPNETCORE_ENVIRONMENT=Development dotnet run --project backend --urls http://localhost:5000`
   (user-secrets chỉ được nạp ở môi trường Development). Lần đầu app tự tạo schema + seed.
5. Tài khoản demo: `admin@cinema.local / admin123`, `staff@cinema.local / staff123`,
   `customer@cinema.local / customer123`.
6. React: `cd frontend && npm i && npm run dev` với `VITE_API_BASE_URL=http://localhost:5000/api/v1`.

## Tailwind cho Razor

- `backend/wwwroot/css/input.css` (Tailwind **v4**, `@theme` lấy màu từ
  `frontend/src/theme/tokens.ts`) → `backend/wwwroot/css/site.css`.
- Sửa view xong chạy `make css` (= `node scripts/build-razor-css.cjs`, dùng compiler Tailwind v4
  trong `frontend/node_modules`, cần `npm ci` ở `frontend/` một lần), rồi build lại (views compile
  lúc build). `tools/tailwindcss.exe` là bản v3.4, không đọc được `input.css` v4.

## Ranh giới Razor / React (chốt)

- **Razor SSR** (`Areas/Admin`, cookie `Web`): console operator — `/admin` dashboard,
  `/admin/catalog` (phim — MVC thuần, `/admin/movies/create`, `/admin/movies/{id}/edit`;
  phòng chiếu, suất chiếu, bắp nước), `/admin/users` (MVC thuần, `/admin/users/create`),
  bookings, promotions, pricing, monitoring, `/account/login`.
- **React** (`frontend/`, JWT Bearer): toàn bộ mặt khách (public, booking realtime,
  account) + staff **counter/check-in** (không cần SEO, giữ nguyên).
- Route React `/catalog /bookings /users /promotions /pricing-admin /monitoring`
  redirect sang console Razor (`routes/ConsoleRedirect.tsx`); menu operator chỉ còn
  dashboard + counter.

## Đã xong / còn thiếu

- Xong: envelope + errors, snake JSON, JWT tương thích Go, lockout login, refresh xoay vòng
  + chống replay, forgot/reset (file outbox), users/me + sessions + prefs + delete (ẩn danh),
  terms-accept, movies CRUD + rules F2, halls (templates, sinh ghế, clone, bulk, merge/split,
  add row/col/seat) + guards booking, showtimes (list công khai theo ngày, seatmap, CRUD +
  chống trùng giờ + buffer dọn phòng, cancel), pricing engine (base + rules) + admin,
  hold/init/refresh/cancel (merge tab, idempotency, fencing version, DB-time TTL),
  discount attach/remove, orders list/detail/transactions, counter sell, redeem + QR,
  payments (attempts, mock gateway 5 nút, IPN HMAC, return reconcile, finalize đơn +
  refund khi không ra vé), SSE realtime, combo/article/campaign/discount CRUD + public,
  staff dashboard/boxoffice/customers/collect, admin users/reports/batch/audit/orders,
  upload poster local, jobs (sweep 30s, email 2', closeDay, cleanup), audit tự động cho
  API writes, Razor console (dashboard, movies, halls, showtimes, orders, users,
  promotions, pricing, monitoring) + React đã dọn menu admin.
- Chưa có: SMTP thật (đang file outbox như Go mock), Cloudinary (đang local), PDF báo cáo,
  job queue RabbitMQ (đang cron in-process + gọi trực tiếp), TMDB import (FE gọi thẳng),
  social login (ngoài SPEC Go MVP).
- Lệch nhỏ so với Go (đã chủ ý): role check từ DB ngay (không chờ login sau); audit theo
  verb HTTP thay vì từng action; SSE không debounce 100ms; layout edit cho phép khi chỉ còn
  đơn expired (Go chặn pending/confirmed — giống nhau); rate-limit 429 trả text thuần.
