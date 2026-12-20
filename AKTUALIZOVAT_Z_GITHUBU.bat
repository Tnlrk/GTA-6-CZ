@echo off
chcp 65001 >nul
echo === GTA 6 CZ - Aktualizace z GitHubu ===
echo.
if exist "%~dp0.git" (
    where git >nul 2>nul
    if %errorlevel%==0 (
        echo Aktualizuji skripty z GitHubu...
        git -C "%~dp0" pull
        echo.
    )
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tools\install_cz.ps1" -Update
