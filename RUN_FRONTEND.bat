@echo off
setlocal EnableExtensions
chcp 65001 >nul
title ARES Frontend (Vite - Port 5173)
cd /d "%~dp0frontend"

echo ====================================================
echo   DANG KHOI CHAY ARES FRONTEND (VITE - PORT 5173)
echo ====================================================

where node >nul 2>nul
if errorlevel 1 (
  echo [LOI] Khong tim thay Node.js ^(yeu cau Node 20+^).
  echo Cai dat nhanh: winget install --id OpenJS.NodeJS.LTS -e
  echo Hoac tai tai: https://nodejs.org/
  pause
  exit /b 1
)

where npm >nul 2>nul
if errorlevel 1 (
  echo [LOI] Khong tim thay npm. Vui long cai lai Node.js LTS.
  pause
  exit /b 1
)

if not exist "node_modules\.bin\vite.cmd" (
  echo [INFO] Chua co thu vien frontend. Dang chay npm install...
  call npm install
  if errorlevel 1 (
    echo [LOI] npm install that bai. Vui long kiem tra mang Internet.
    pause
    exit /b 1
  )
)

call npm run dev
pause
