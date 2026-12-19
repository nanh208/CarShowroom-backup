@echo off
setlocal EnableExtensions
chcp 65001 >nul
title ARES Store - Setup & Run All

echo ============================================================
echo   ARES STORE - TU DONG CAI DAT THU VIEN ^& KHOI DONG HE THONG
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
if errorlevel 1 (
  echo May chua co winget. Vui long tai va cai thu cong:
  if "%MISSING_JAVA%"=="1" echo   - JDK 21: https://adoptium.net/temurin/releases/?version=21
  if "%MISSING_NODE%"=="1" echo   - Node.js LTS: https://nodejs.org/
  pause
  exit /b 1
)

set "DO_INSTALL="
set /p "DO_INSTALL=Ban co muon tu dong cai bang winget khong? (Y/N): "
if /I not "%DO_INSTALL%"=="Y" (
  echo Da huy. Vui long cai cac cong cu tren roi chay lai RUN_ALL.bat.
  pause
  exit /b 1
)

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
pause
exit /b 0

:tools_ok
echo [OK] Da co Java va Node.js/npm.
echo.

REM --- 1. Khoi tao cac file .env neu chua co ---
if not exist "%~dp0.env.mssql" (
  if exist "%~dp0.env.mssql.example" (
    copy /Y "%~dp0.env.mssql.example" "%~dp0.env.mssql" >nul
    echo [LAN DAU] Da tao .env.mssql tu file mau.
    set "SA_PASS="
    set /p "SA_PASS=Nhap mat khau sa cua SQL Server local (Enter de sua file sau): "
    if defined SA_PASS (
      powershell -NoProfile -Command "$p = '%~dp0.env.mssql'; $lines = Get-Content -Path $p | ForEach-Object { if ($_ -match '^MSSQL_PASSWORD=') { 'MSSQL_PASSWORD=' + $env:SA_PASS } else { $_ } }; Set-Content -Path $p -Value $lines -Encoding UTF8"
      set "SA_PASS="
      echo [OK] Da luu mat khau vao .env.mssql.
    ) else (
      echo [LUU Y] Hay mo .env.mssql va cap nhat MSSQL_PASSWORD truoc khi dung SQL Server.
    )
    echo.
  )
)

if not exist "%~dp0.env.payment.sandbox" (
  if exist "%~dp0.env.payment.sandbox.example" (
    copy /Y "%~dp0.env.payment.sandbox.example" "%~dp0.env.payment.sandbox" >nul
    echo [OK] Da tao .env.payment.sandbox tu file mau.
  )
)

REM --- 2. Tu dong tao database AresModelShop neu co sqlcmd va dung localhost ---
where sqlcmd >nul 2>nul
if not errorlevel 1 (
  if exist "%~dp0.env.mssql" (
    powershell -NoProfile -Command ^
      "$cfg = @{}; Get-Content '%~dp0.env.mssql' | ForEach-Object { $l=$_.Trim(); if($l -and -not $l.StartsWith('#') -and $l -match '^([^=]+)=(.*)$'){ $cfg[$matches[1].Trim()]=$matches[2].Trim() } }; " ^
      "if($cfg['MSSQL_URL'] -match 'localhost|127\.0\.0\.1' -and $cfg['MSSQL_PASSWORD'] -and $cfg['MSSQL_PASSWORD'] -ne 'CHANGE_ME'){ " ^
      "  sqlcmd -S localhost,1433 -U $cfg['MSSQL_USERNAME'] -P $cfg['MSSQL_PASSWORD'] -C -Q \"IF DB_ID(N'AresModelShop') IS NULL CREATE DATABASE [AresModelShop];\" | Out-Null; " ^
      "  if($LASTEXITCODE -eq 0){ Write-Host '[OK] Da kiem tra/tao database AresModelShop tren SQL Server.' } else { Write-Host '[CANH BAO] Khong ket noi duoc SQL Server localhost:1433. Kiem tra service SQL Server va .env.mssql.' } " ^
      "}"
  )
) else (
  echo [LUU Y] Khong tim thay sqlcmd. Hay dam bao database AresModelShop da ton tai tren SQL Server.
)

REM --- 3. Tu dong cai thu vien npm neu chua co ---
if not exist "%~dp0frontend\node_modules\.bin\vite.cmd" (
  echo [INFO] Dang cai thu vien frontend ^(npm install^)...
  pushd "%~dp0frontend"
  call npm install
  if errorlevel 1 (
    popd
    echo [LOI] npm install cho frontend that bai!
    pause
    exit /b 1
  )
  popd
  echo [OK] Da cai xong thu vien frontend.
  echo.
)

if exist "%~dp0zalo-qr-bridge\package.json" (
  if not exist "%~dp0zalo-qr-bridge\node_modules" (
    echo [INFO] Dang cai thu vien zalo-qr-bridge ^(npm install^)...
    pushd "%~dp0zalo-qr-bridge"
    call npm install
    popd
    echo [OK] Da cai xong thu vien zalo-qr-bridge.
    echo.
  )
)

REM --- 4. Khoi dong cac dich vu ---
echo [INFO] Dang khoi dong cac dich vu...
start "ARES Backend (Port 8080)" cmd /c "%~dp0RUN_BACKEND.bat"
timeout /t 3 /nobreak >nul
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
pause
