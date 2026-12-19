@echo off
setlocal EnableExtensions
chcp 65001 >nul
title ARES Zalo QR Bridge (Port 8787)
cd /d "%~dp0zalo-qr-bridge"

echo ====================================================
echo   DANG KHOI CHAY ZALO QR BRIDGE (PORT 8787)
echo ====================================================

where node >nul 2>nul
if errorlevel 1 (
  echo [LOI] Khong tim thay Node.js ^(yeu cau Node 18+^).
  pause
  exit /b 1
)

where npm >nul 2>nul
if errorlevel 1 (
  echo [LOI] Khong tim thay npm.
  pause
  exit /b 1
)

if not exist "node_modules\zca-js" (
  echo [INFO] Chua co thu vien zalo-qr-bridge. Dang chay npm install...
  call npm install
  if errorlevel 1 (
    echo [LOI] npm install cho zalo-qr-bridge that bai.
    pause
    exit /b 1
  )
)

call npm start
pause
