@echo off
chcp 65001 <nul >nul
setlocal EnableDelayedExpansion
title Cinema - chay kich ban demo
cd /d "%~dp0"

rem One-click runner for the e2e demo scenarios (frontend/e2e/demo-scenarios.spec.ts).
rem Starts the backend (:5000) and the SPA (:5173) if they are not running, then runs the
rem scenarios of the chosen role in a visible, maximised browser.

:menu
cls
echo ============================================================
echo    CINEMA - KỊCH BẢN DEMO TỰ ĐỘNG (Playwright, có giao diện)
echo ============================================================
echo.
echo    1. Luồng xuyên suốt: admin tạo phim + suất -^> khách đặt -^> quầy giao vé
echo    2. Khách hàng      : đặt vé, realtime, tranh ghế, idempotency, thẻ bị từ chối
echo    3. Quản trị        : quản lý phim, suất chiếu, chiến dịch khuyến mãi
echo    4. Nhân viên quầy  : menu giới hạn, bị chặn trang admin, tra cứu và giao vé
echo    5. Bảo mật         : chặn khách vào console, khoá đăng nhập, CSRF
echo    6. Tất cả
echo    0. Thoát
echo.
set "role="
set "choice="
set /p "choice=   Chọn vai trò [0-6]: "
if "%choice%"=="1" set "role=@flow"
if "%choice%"=="2" set "role=@customer"
if "%choice%"=="3" set "role=@admin"
if "%choice%"=="4" set "role=@staff"
if "%choice%"=="5" set "role=@security"
if "%choice%"=="6" set "role=all"
if "%choice%"=="0" exit /b 0
if not defined role goto menu

echo.
echo    Tốc độ:  1. Chậm - 1,5s/thao tác (thuyết trình)   2. Vừa   3. Nhanh   4. Chạy ngầm (không mở trình duyệt)
set "speed="
set /p "speed=   Chọn tốc độ [1-4, mặc định 1]: "
set "DEMO_HEADLESS="
set "DEMO_SLOWMO=1500"
if "%speed%"=="2" set "DEMO_SLOWMO=500"
if "%speed%"=="3" set "DEMO_SLOWMO=150"
if "%speed%"=="4" set "DEMO_HEADLESS=1"

call :ensure_servers || goto again

echo.
echo    Đang chạy kịch bản %role% ...
echo.
pushd frontend
if "%role%"=="all" (
  call npx playwright test e2e/demo-scenarios.spec.ts --reporter=list <nul
) else (
  call npx playwright test e2e/demo-scenarios.spec.ts --grep %role% --reporter=list <nul
)
set "rc=%errorlevel%"
popd
echo.
if "%rc%"=="0" (echo    KẾT QUẢ: TẤT CẢ ĐỀU QUA) else (echo    KẾT QUẢ: CÓ KỊCH BẢN LỖI - xem chi tiết ở trên, hoặc chạy: cd frontend ^&^& npx playwright show-report)

:again
echo.
set "back="
set /p "back=   Nhấn Enter để về menu, gõ 0 để thoát: "
if "%back%"=="0" exit /b 0
goto menu

rem ---------------------------------------------------------------------------
:ensure_servers
call :port 5433 || (
  echo    [!] Database PostgreSQL ^(cổng 5433^) chưa chạy. Hãy bật docker rồi thử lại.
  exit /b 1
)
call :port 5000 || (
  echo    Backend chưa chạy - đang mở cửa sổ backend ...
  start "Cinema backend :5000" cmd /k "set ASPNETCORE_ENVIRONMENT=Development&& dotnet run --project backend --urls http://localhost:5000"
)
call :port 5173 || (
  echo    Frontend chưa chạy - đang mở cửa sổ frontend ...
  start "Cinema web :5173" /d "%~dp0frontend" cmd /k "npm run dev -- --port 5173 --strictPort"
)
call :wait "http://localhost:5000/health" "Backend" || exit /b 1
call :wait "http://localhost:5173/" "Frontend" || exit /b 1
exit /b 0

:port
powershell -NoProfile -Command "try { $c = New-Object Net.Sockets.TcpClient; $c.Connect('localhost', %1); $c.Close(); exit 0 } catch { exit 1 }" <nul >nul 2>&1
exit /b %errorlevel%

:wait
echo    Chờ %~2 sẵn sàng ...
powershell -NoProfile -Command "for ($i = 0; $i -lt 90; $i++) { try { Invoke-WebRequest -UseBasicParsing -TimeoutSec 3 '%~1' | Out-Null; exit 0 } catch { Start-Sleep 2 } }; exit 1" <nul >nul 2>&1
if errorlevel 1 (
  echo    [!] %~2 không lên sau 3 phút. Xem cửa sổ %~2 để biết lỗi.
  exit /b 1
)
echo    %~2 OK.
exit /b 0
