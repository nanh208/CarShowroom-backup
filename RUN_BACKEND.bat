@echo off
setlocal EnableExtensions
chcp 65001 >nul
title ARES Backend (Spring Boot - Port 8080)
cd /d "%~dp0backend"

echo ====================================================
echo   DANG KHOI CHAY ARES BACKEND (SPRING BOOT - PORT 8080)
echo ====================================================

where java >nul 2>nul
if errorlevel 1 (
  echo [LOI] Khong tim thay Java ^(JDK 21^).
  echo Cai dat nhanh: winget install --id EclipseAdoptium.Temurin.21.JDK -e
  echo Hoac tai tai: https://adoptium.net/temurin/releases/?version=21
  pause
  exit /b 1
)

if not exist "%~dp0.env.mssql" (
  if exist "%~dp0.env.mssql.example" (
    copy /Y "%~dp0.env.mssql.example" "%~dp0.env.mssql" >nul
    echo [THONG BAO] Da tao file .env.mssql tu file mau.
    echo Hay cap nhat MSSQL_PASSWORD trong .env.mssql neu SQL Server co mat khau khac.
  )
)

for %%F in ("%~dp0.env.mssql" "%~dp0.env.payment.sandbox" "%~dp0.env.integrations") do (
  if exist "%%~F" (
    for /f "usebackq eol=# tokens=1,* delims==" %%A in ("%%~F") do (
      if not "%%~A"=="" set "%%~A=%%~B"
    )
  )
)

if "%MSSQL_PASSWORD%"=="CHANGE_ME" (
  echo [CANH BAO] MSSQL_PASSWORD trong .env.mssql van la CHANGE_ME.
  echo Neu ket noi SQL Server that bai, hay mo .env.mssql va dien mat khau sa.
)

if exist "%~dp0backend\mvnw.cmd" (
  echo [INFO] Dang dung Maven Wrapper ^(tu tai Maven 3.9.9 va thu vien Java lan dau^)...
  call "%~dp0backend\mvnw.cmd" spring-boot:run
) else (
  where mvn >nul 2>nul
  if %errorlevel%==0 (
    call mvn spring-boot:run
  ) else if exist "C:\Program Files\Apache NetBeans\java\maven\bin\mvn.cmd" (
    call "C:\Program Files\Apache NetBeans\java\maven\bin\mvn.cmd" spring-boot:run
  ) else (
    echo [LOI] Khong tim thay mvnw.cmd hoac Maven ^(mvn^).
    pause
    exit /b 1
  )
)
pause
