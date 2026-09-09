@echo off
setlocal enabledelayedexpansion

color 0A
echo.
echo  ============================================================
echo   ___  __  __    _    ____ _____   _____  ___    _    __  __
echo  / __||  \/  |  / \  |  _ \_   _| | ____|/ _ \  / \  |  \/  |
echo  \__ \| |\/| | / _ \ | |_) || |   |  _| | |_| |/ _ \ | |\/| |
echo  |___/|_|  |_|/_/ \_\|____/ |_|   |_|    \__,_/_/ \_\|_|  |_|
echo.
echo        Smart Online Assessment - Docker Launcher
echo  ============================================================
echo.

:: ── Step 0: Ensure Docker is running ────────────────────────────
docker info >nul 2>&1
if %ERRORLEVEL% neq 0 (
    echo  [ERROR] Docker Desktop is not running!
    echo  Please start Docker Desktop and try again.
    pause
    exit /b 1
)

:: ── Step 1: Clean up any old stopped containers ──────────────────
echo  [1/3] Removing any old stopped containers...
docker compose down >nul 2>&1
echo        Done.
echo.

:: ── Step 2: Build images (skip if already built) ─────────────────
echo  [2/3] Building and starting containers...
echo        (This may take a few minutes on first run)
echo.
docker compose up --build -d
if %ERRORLEVEL% neq 0 (
    echo.
    echo  [ERROR] Failed to start containers.
    echo  Tip: Run "docker compose logs" to see what went wrong.
    pause
    exit /b %ERRORLEVEL%
)

:: ── Step 3: Wait for backend health check ────────────────────────
echo.
echo  [3/3] Waiting for services to become healthy...
set MAX_WAIT=30
set COUNT=0

:HEALTH_LOOP
set /a COUNT+=1
if %COUNT% gtr %MAX_WAIT% goto SHOW_LINKS

powershell -Command "try { $r = Invoke-RestMethod -Uri http://localhost:5000/api/health -TimeoutSec 2; if ($r.status -eq 'ok') { exit 0 } else { exit 1 } } catch { exit 1 }" >nul 2>&1
if %ERRORLEVEL% equ 0 goto SHOW_LINKS

<nul set /p=.
timeout /t 2 /nobreak >nul
goto HEALTH_LOOP

:: ── Show Links ───────────────────────────────────────────────────
:SHOW_LINKS
echo.
echo.
echo  ============================================================
echo                   APPLICATION IS READY!
echo  ============================================================
echo.
echo   Open your browser and go to:
echo.
echo     Frontend App  -->  http://localhost:3000
echo     Frontend App  -->  http://localhost:5173
echo     Backend API   -->  http://localhost:5000/api/health
echo.
echo  ============================================================
echo   Demo Login Credentials:
echo  ============================================================
echo.
echo     Admin   :  admin@smartexam.com   /  admin123
echo     Student :  asha@student.com      /  student123
echo     Student :  ravi@student.com      /  student123
echo.
echo  ============================================================
echo.
echo   To view live logs   :  docker compose logs -f
echo   To stop containers  :  docker compose down
echo  ============================================================
echo.

:: ── Auto-open in default browser ─────────────────────────────────
echo  Opening http://localhost:3000 in your browser...
start http://localhost:3000

echo.
pause
