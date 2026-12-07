@echo off
cd /d "%~dp0"
py -m pip install -r requirements.txt
if errorlevel 1 ( echo Error instalando dependencias. & pause & exit /b 1 )
py crear_bd.py
if errorlevel 1 ( echo No se pudo crear la base de datos. Revisa SQL Server. & pause & exit /b 1 )
start "" http://127.0.0.1:5000
py app.py
pause
