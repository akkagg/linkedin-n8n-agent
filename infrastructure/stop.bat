@echo off
REM Pon CERRAR_DOCKER=1 para cerrar Docker Desktop del todo al terminar.
REM Dejalo en 0 si usas Docker para otros proyectos a la vez.
set CERRAR_DOCKER=1

cd /d "%~dp0"
echo Deteniendo todos los servicios (n8n, ngrok, Portainer, Prometheus, Grafana, cAdvisor)...
docker compose down

if "%CERRAR_DOCKER%"=="1" (
  echo Cerrando Docker Desktop...
  "C:\Program Files\Docker\Docker\DockerCli.exe" -Stop >nul 2>&1
  taskkill /IM "Docker Desktop.exe" /F >nul 2>&1
)
echo.
echo Sesion concluida.
timeout /t 5 >nul
