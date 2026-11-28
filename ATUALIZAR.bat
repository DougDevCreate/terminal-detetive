@echo off
title Atualizar Terminal Detetive
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0app\atualizar.ps1"
echo.
pause
