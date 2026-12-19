@echo off
setlocal EnableExtensions
chcp 65001 >nul
title ARES Store - Docker Compose

echo ============================================================
echo   ARES STORE - KHOI DONG BANG DOCKER (1 LENH)
echo ============================================================
echo.

where docker >nul 2>nul
if errorlevel 1 (
  echo [LOI] Chua cai Docker Desktop.
  echo Tai tai: https://www.docker.com/products/docker-desktop/
  pause
  exit /b 1
)

docker info >nul 2>nul
if errorlevel 1 (
  echo [LOI] Docker Desktop chua duoc mo. Hay khoi dong Docker Desktop roi thu lai!
  pause
  exit /b 1
)

cd /d "%~dp0"
echo [INFO] Dang build va khoi dong SQL Server + Backend + Frontend + Zalo Bridge...
docker compose up -d --build
if errorlevel 1 (
  echo [LOI] Khoi dong Docker that bai. Kiem tra thong bao loi ben tren.
  pause
  exit /b 1
)

echo.
echo ============================================================
echo   DA KHOI DONG XONG TREN DOCKER!
echo   - Frontend : http://localhost:5173/
echo   - Backend  : http://localhost:8080/
echo   - Swagger  : http://localhost:8080/swagger-ui.html
echo   - Dung lai : docker compose down
echo   - Xem log  : docker compose logs -f backend
echo.
echo   Tai khoan mau ^(DataSeeder tu tao khi DB trong^):
echo   - ADMIN    : admin@ares.vn / admin123
echo   - STAFF    : staff@ares.vn / staff123
echo   - KHACH    : khach@ares.vn / 123456
echo ============================================================
pause
