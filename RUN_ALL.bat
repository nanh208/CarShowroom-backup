@echo off
setlocal EnableExtensions
chcp 65001 >nul
title ARES Store - Setup and Run All

set "NO_PAUSE=0"
if /I "%~1"=="--no-pause" set "NO_PAUSE=1"

echo ============================================================
echo   ARES STORE - TU DONG CAI DAT THU VIEN VA KHOI DONG
echo ============================================================
echo.

set "MISSING_JAVA=0"
set "MISSING_NODE=0"

where java >nul 2>nul
if errorlevel 1 set "MISSING_JAVA=1"

where node >nul 2>nul
if errorlevel 1 set "MISSING_NODE=1"

where npm >nul 2>nul
if errorlevel 1 set "MISSING_NODE=1"

if "%MISSING_JAVA%"=="1" goto :missing_tools
if "%MISSING_NODE%"=="1" goto :missing_tools
goto :tools_ok

:missing_tools
echo [THIEU CONG CU]
if "%MISSING_JAVA%"=="1" echo   - Chua co Java ^(JDK 21^)
if "%MISSING_NODE%"=="1" echo   - Chua co Node.js / npm ^(LTS 20+^)
echo.

where winget >nul 2>nul
if errorlevel 1 goto :no_winget

set "DO_INSTALL="
set /p "DO_INSTALL=Ban co muon tu dong cai bang winget khong? (Y/N): "
if /I not "%DO_INSTALL%"=="Y" goto :install_cancelled

if "%MISSING_JAVA%"=="1" (
  echo [INFO] Dang cai Eclipse Temurin JDK 21...
  winget install --id EclipseAdoptium.Temurin.21.JDK -e --accept-source-agreements --accept-package-agreements
)
if "%MISSING_NODE%"=="1" (
  echo [INFO] Dang cai Node.js LTS...
  winget install --id OpenJS.NodeJS.LTS -e --accept-source-agreements --accept-package-agreements
)

echo.
echo [HOAN TAT] Vui long DONG cua so nay va chay lai RUN_ALL.bat de Windows cap nhat PATH!
if "%NO_PAUSE%"=="0" pause
exit /b 0

:no_winget
echo May chua co winget. Vui long tai va cai thu cong:
if "%MISSING_JAVA%"=="1" echo   - JDK 21: https://adoptium.net/temurin/releases/?version=21
if "%MISSING_NODE%"=="1" echo   - Node.js LTS: https://nodejs.org/
if "%NO_PAUSE%"=="0" pause
exit /b 1

:install_cancelled
echo Da huy. Vui long cai cac cong cu tren roi chay lai RUN_ALL.bat.
if "%NO_PAUSE%"=="0" pause
exit /b 1

:tools_ok
echo [OK] Da co Java va Node.js/npm.
echo.

REM --- 1. Khoi tao .env va kiem tra/tao database SQL Server ---
if exist "%~dp0scripts\Bootstrap-Env.ps1" (
  if "%NO_PAUSE%"=="1" (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Bootstrap-Env.ps1" -NonInteractive
  ) else (
    powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Bootstrap-Env.ps1"
  )
  echo.
)

REM --- 2. Tu dong cai thu vien frontend neu chua co ---
if not exist "%~dp0frontend\node_modules\.bin\vite.cmd" (
  echo [INFO] Dang cai thu vien frontend ^(npm install^)...
  pushd "%~dp0frontend"
  call npm install
  if errorlevel 1 (
    popd
    echo [LOI] npm install cho frontend that bai!
    if "%NO_PAUSE%"=="0" pause
    exit /b 1
  )
  popd
  echo [OK] Da cai xong thu vien frontend.
  echo.
)

REM --- 3. Tu dong cai thu vien zalo-qr-bridge neu chua co ---
if not exist "%~dp0zalo-qr-bridge\package.json" goto :start_services
if exist "%~dp0zalo-qr-bridge\node_modules\zca-js" goto :start_services
echo [INFO] Dang cai thu vien zalo-qr-bridge ^(npm install^)...
pushd "%~dp0zalo-qr-bridge"
call npm install
if errorlevel 1 (
  popd
  echo [CANH BAO] npm install cho zalo-qr-bridge that bai ^(khong anh huong web chinh^).
) else (
  popd
  echo [OK] Da cai xong thu vien zalo-qr-bridge.
)
echo.

:start_services
echo [INFO] Dang khoi dong cac dich vu...
start "ARES Backend (Port 8080)" cmd /c "%~dp0RUN_BACKEND.bat"
ping -n 4 127.0.0.1 >nul
start "ARES Frontend (Port 5173)" cmd /c "%~dp0RUN_FRONTEND.bat"
if exist "%~dp0zalo-qr-bridge\server.mjs" (
  start "ARES Zalo QR Bridge (Port 8787)" cmd /c "%~dp0RUN_ZALO_BRIDGE.bat"
)

echo.
echo ============================================================
echo   HE THONG DANG KHOI CHAY:
echo   - Frontend : http://localhost:5173/
echo   - Backend  : http://localhost:8080/
echo   - Swagger  : http://localhost:8080/swagger-ui.html
echo   - Zalo QR  : http://127.0.0.1:8787/ ^(tuy chon^)
echo.
echo   Tai khoan mau ^(DataSeeder tu tao khi DB trong^):
echo   - ADMIN    : admin@ares.vn / admin123
echo   - STAFF    : staff@ares.vn / staff123
echo   - KHACH    : khach@ares.vn / 123456
echo ============================================================
if "%NO_PAUSE%"=="0" pause
