@echo off
REM Apagado automatico de seguridad. Recibe los segundos de espera como argumento.
REM Lo lanza start.bat en segundo plano; puedes cerrar su ventana para cancelarlo.
timeout /t %1 >nul
call "%~dp0stop.bat"
