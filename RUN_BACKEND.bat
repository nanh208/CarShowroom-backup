@echo off
setlocal EnableExtensions
chcp 65001 >nul
title ARES Backend (Spring Boot - Port 8080)
cd /d "%~dp0backend"

echo ====================================================
echo   DANG KHOI CHAY ARES BACKEND (SPRING BOOT - 8080)
echo ====================================================

where java >nul 2>nul
if errorlevel 1 (
  echo [LOI] Khong tim thay Java ^(JDK 21^).
  echo Cai dat nhanh: winget install --id EclipseAdoptium.Temurin.21.JDK -e
  pause
  exit /b 1
)

if not exist "%~dp0.env.mssql" (
  if exist "%~dp0.env.mssql.example" (
    copy /Y "%~dp0.env.mssql.example" "%~dp0.env.mssql" >nul
    echo [THONG BAO] Da tao .env.mssql tu file mau.
  )
)

for %%F in ("%~dp0.env.mssql" "%~dp0.env.payment.sandbox" "%~dp0.env.integrations") do (
  if exist "%%~F" (
    for /f "usebackq eol=# tokens=1,* delims==" %%A in ("%%~F") do (
      if not "%%~A"=="" set "%%~A=%%~B"
    )
  )
)

if exist "%~dp0scripts\Bootstrap-Env.ps1" (
  for /f "usebackq delims=" %%U in (`powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0scripts\Bootstrap-Env.ps1" -PrintFallbackUrl`) do (
    if not "%%U"=="" (
      set "MSSQL_URL=%%U"
      echo [CANH BAO] Tu dong chuyen SQL Server sang localhost:1433 vi dia chi trong .env.mssql khong truy cap duoc.
    )
  )
)

if "%MSSQL_PASSWORD%"=="CHANGE_ME" (
  echo [CANH BAO] MSSQL_PASSWORD trong .env.mssql van la CHANGE_ME.
  echo Neu ket noi SQL Server that bai, hay mo .env.mssql va dien mat khau sa.
)

if exist "%~dp0backend\mvnw.cmd" (
  echo [INFO] Dang dung Maven Wrapper ^(mvnw.cmd^)...
  call "%~dp0backend\mvnw.cmd" spring-boot:run
  pause
  exit /b %errorlevel%
)

where mvn >nul 2>nul
if not errorlevel 1 (
  call mvn spring-boot:run
  pause
  exit /b %errorlevel%
)

if exist "C:\Program Files\Apache NetBeans\java\maven\bin\mvn.cmd" (
  call "C:\Program Files\Apache NetBeans\java\maven\bin\mvn.cmd" spring-boot:run
  pause
  exit /b %errorlevel%
)

echo [LOI] Khong tim thay mvnw.cmd hoac Maven ^(mvn^).
pause
exit /b 1
