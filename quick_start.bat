@echo off
chcp 65001 >nul
echo 🚀 Quick Start - CascadeProjects Servers
echo =====================================
echo.

REM Check current running servers
echo 🔍 Checking current server status...
echo.

REM Test AmazeBid
curl -s http://localhost:5173 >nul 2>&1
if %errorlevel% == 0 (
    echo ✅ AmazeBid Main (5173) - Running
) else (
    echo ❌ AmazeBid Main (5173) - Starting...
    start "AmazeBid" /d "AmazeBid" cmd /c "npm run dev"
    timeout /t 3 >nul
)

REM Test AmazeBid Shop
curl -s http://localhost:3000 >nul 2>&1
if %errorlevel% == 0 (
    echo ✅ AmazeBid Shop (3000) - Running
) else (
    echo ❌ AmazeBid Shop (3000) - Starting...
    start "AmazeBid-Shop" /d "AmazeBid-Shop-Bid-liver-trim" cmd /c "npm run dev"
    timeout /t 3 >nul
)

REM Test OpenSpace Frontend
curl -s http://localhost:3789 >nul 2>&1
if %errorlevel% == 0 (
    echo ✅ OpenSpace Frontend (3789) - Running
) else (
    echo ❌ OpenSpace Frontend (3789) - Starting...
    start "OpenSpace-Frontend" /d "OpenSpace\frontend" cmd /c "npm run dev"
    timeout /t 3 >nul
)

REM Test AI System
curl -s http://localhost:8001/health >nul 2>&1
if %errorlevel% == 0 (
    echo ✅ AI System (8001) - Running
) else (
    echo ❌ AI System (8001) - Starting...
    start "AI-System" cmd /c "python simple_ai_server.py"
    timeout /t 3 >nul
)

echo.
echo 📊 Server Status:
echo ┌─────────────────────────┬──────┬────────┐
echo │ SERVER                  │ PORT │ STATUS │
echo ├─────────────────────────┼──────┼────────┤

curl -s http://localhost:5173 >nul 2>&1
if %errorlevel% == 0 (
    echo │ AmazeBid Main           │ 5173 │ ✅ ON  │
) else (
    echo │ AmazeBid Main           │ 5173 │ ❌ OFF │
)

curl -s http://localhost:3000 >nul 2>&1
if %errorlevel% == 0 (
    echo │ AmazeBid Shop           │ 3000 │ ✅ ON  │
) else (
    echo │ AmazeBid Shop           │ 3000 │ ❌ OFF │
)

curl -s http://localhost:3789 >nul 2>&1
if %errorlevel% == 0 (
    echo │ OpenSpace Frontend      │ 3789 │ ✅ ON  │
) else (
    echo │ OpenSpace Frontend      │ 3789 │ ❌ OFF │
)

curl -s http://localhost:8001/health >nul 2>&1
if %errorlevel% == 0 (
    echo │ AI System               │ 8001 │ ✅ ON  │
) else (
    echo │ AI System               │ 8001 │ ❌ OFF │
)

echo └─────────────────────────┴──────┴────────┘

echo.
echo 🌐 Access URLs:
echo • AmazeBid Main:       http://localhost:5173
echo • AmazeBid Shop:       http://localhost:3000
echo • OpenSpace Frontend:  http://localhost:3789
echo • AI System Health:    http://localhost:8001/health
echo.
echo 💡 Tips:
echo • Wait 30-60 seconds for servers to fully start
echo • Check browser previews in your IDE
echo • Use 'tasklist | findstr node' to see running Node processes
echo • Use 'tasklist | findstr python' to see running Python processes
echo.
pause
