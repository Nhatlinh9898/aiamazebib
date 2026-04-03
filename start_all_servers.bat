@echo off
chcp 65001 >nul
setlocal enabledelayedexpansion

echo 🔍 Universal Server Starter for CascadeProjects
echo.

REM Check if PowerShell is available
where pwsh >nul 2>&1
if %errorlevel% == 0 (
    echo ✅ Using PowerShell Core
    pwsh -ExecutionPolicy Bypass -File "%~dp0start_all_servers.ps1" %*
) else (
    where powershell >nul 2>&1
    if %errorlevel% == 0 (
        echo ✅ Using Windows PowerShell
        powershell -ExecutionPolicy Bypass -File "%~dp0start_all_servers.ps1" %*
    ) else (
        echo ❌ PowerShell not found, trying Python...
        where python >nul 2>&1
        if %errorlevel% == 0 (
            echo ✅ Using Python
            python "%~dp0start_all_servers.py" %*
        ) else (
            echo ❌ Neither PowerShell nor Python found
            echo Please install PowerShell or Python to use this script
            pause
            exit /b 1
        )
    )
)

pause
