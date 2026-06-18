@echo off
title RiskSIM Lab - Servidor local 3D
cd /d "%~dp0"
echo.
echo ==================================================
echo   RiskSIM Lab - Servidor local para modelos 3D
echo ==================================================
echo.
echo No cierres esta ventana mientras uses la pagina.
echo Abriendo: http://localhost:5500/app.html#risk3d
echo.
start "" http://localhost:5500/app.html#risk3d
py -m http.server 5500
if errorlevel 1 (
  echo.
  echo No se encontro el comando py. Intentando con python...
  python -m http.server 5500
)
pause
