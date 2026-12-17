@echo off
REM === Comprueba que toda la infraestructura responde. Ejecutalo despues de start.bat ===
cd /d "%~dp0"
set FALLOS=0
echo.
echo [1/7] Motor de Docker
docker info >nul 2>&1 && (echo     OK) || (echo     FALLO: Docker no esta en marcha & set FALLOS=1 & goto resumen)

echo [2/7] Contenedores (todos deben estar en "running")
docker compose ps --format "    {{.Name}}  {{.State}}"

echo [3/7] n8n en http://localhost:5678
curl -sf -o nul -w "    HTTP %%{http_code}\n" http://localhost:5678/healthz || set FALLOS=1

echo [4/7] Tunel ngrok (direccion publica activa)
docker compose logs ngrok --tail 20 2>nul | findstr /i "started tunnel url=" >nul && (echo     OK) || (echo     Revisa: docker compose logs ngrok & set FALLOS=1)
(echo     URL publica: la de WEBHOOK_URL en tu .env)

echo [5/7] Portainer (perfil admin)
set ADM=0
findstr /b /i /r "COMPOSE_PROFILES=.*admin" .env >nul 2>&1 && set ADM=1
if "%ADM%"=="1" curl -sk -o nul -w "    HTTP %%{http_code}\n" https://localhost:9443 || set FALLOS=1
if not "%ADM%"=="1" echo     No activado en .env: se omite

set MON=0
findstr /b /i /r "COMPOSE_PROFILES=.*monitoring" .env >nul 2>&1 && set MON=1
echo [6/7] Prometheus (perfil monitoring)
if "%MON%"=="1" curl -sf -o nul -w "    HTTP %%{http_code}\n" http://localhost:9090/-/ready || set FALLOS=1
if not "%MON%"=="1" echo     No activado en .env: se omite

echo [7/7] Grafana (perfil monitoring)
if "%MON%"=="1" curl -sf -o nul -w "    HTTP %%{http_code}\n" http://localhost:3000/api/health || set FALLOS=1
if not "%MON%"=="1" echo     No activado en .env: se omite

:resumen
echo.
if "%FALLOS%"=="1" (echo HAY ALGO QUE REVISAR: mira las lineas marcadas arriba.) else (echo Todo responde.)
echo Lo normal es HTTP 200 (Portainer puede dar 200 o 307).
echo Ultima prueba, la de verdad: manda /generar al bot de Telegram.
pause
