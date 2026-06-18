@echo off
title RiskSIM Lab - Abrir en Chrome
cd /d "%~dp0"
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0servidor_risksim_chrome.ps1"
pause
