@echo off
cd /d "%~dp0"
echo ======================================================================
echo  Gerador de Ambiente Python 100%% Portatil com Tkinter
echo ======================================================================
echo.
powershell -ExecutionPolicy Bypass -File "%~dp0criar_env_portatil.ps1" -TargetDir "env01"
echo.
pause
