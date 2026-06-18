@echo off
title RiskSIM Lab - Servidor local sin Python
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0servidor_risksim_sin_python.ps1"
pause
