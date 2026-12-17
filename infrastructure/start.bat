@echo off
setlocal EnableDelayedExpansion
REM === Arranca IA-LOCAL: Docker Desktop + n8n + ngrok + Portainer + monitorizacion ===
REM Funciona desde cualquier carpeta y en cualquier PC: usa la carpeta donde esta este archivo.
REM Minutos hasta el apagado automatico de seguridad (0 = sin autostop, util en la presentacion):
set AUTOSTOP_MIN=30
set "DOCKER_EXE=%ProgramFiles%\Docker\Docker\Docker Desktop.exe"
cd /d "%~dp0"

if not exist ".env" (
  echo Falta el archivo .env en esta carpeta. Copia .env.example como .env y rellenalo.
  pause
  exit /b 1
)

REM 1) Asegurar que el motor de Docker esta activo
docker info >nul 2>&1
if not errorlevel 1 goto dockerready
echo Iniciando Docker Desktop...
start "" "%DOCKER_EXE%"
echo Esperando a que el motor de Docker este listo (puede tardar ~1 min la primera vez)...
set /a intentos=0
:waitdocker
timeout /t 3 >nul
docker info >nul 2>&1
if not errorlevel 1 goto dockerready
set /a intentos+=1
if !intentos! lss 40 goto waitdocker
echo No se pudo iniciar Docker a tiempo. Abre Docker Desktop a mano y reintenta.
pause
exit /b 1

:dockerready
echo Docker listo.

REM 2) Volumen de Portainer: lo crea si no existe (en un PC nuevo). Si ya existe, no hace nada.
docker volume inspect portainer_data >nul 2>&1 || docker volume create portainer_data >nul

REM 3) Levantar todos los servicios definidos en docker-compose.yml
docker compose up -d
if errorlevel 1 (
  echo.
  echo ERROR al levantar los contenedores. Revisa el mensaje de arriba.
  pause
  exit /b 1
)

REM 4) Apagado automatico de seguridad
if "%AUTOSTOP_MIN%"=="0" goto fin
set /a AUTOSTOP_SEC=%AUTOSTOP_MIN%*60
start "IA-LOCAL autostop" /min "%~dp0autostop.bat" !AUTOSTOP_SEC!

:fin
echo.
echo Servicios iniciados. Manda /generar al bot de Telegram para crear una propuesta.
echo Para comprobar que todo esta bien: check.bat
if not "%AUTOSTOP_MIN%"=="0" echo Apagado automatico en %AUTOSTOP_MIN% min. Para cancelarlo, cierra la ventana "IA-LOCAL autostop".
echo Para apagar antes: stop.bat
timeout /t 8 >nul
