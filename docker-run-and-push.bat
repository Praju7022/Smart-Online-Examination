@echo off
setlocal enabledelayedexpansion

echo =======================================================
echo   Smart Online Assessment - Docker Run & Push Script
echo =======================================================

:: Set your Docker Hub username (defaults to praju7022)
if "%DOCKER_USERNAME%"=="" (
    set /p DOCKER_USERNAME="Enter your Docker Hub username [default: praju7022]: "
    if "!DOCKER_USERNAME!"=="" set DOCKER_USERNAME=praju7022
)

echo.
echo Using Docker Hub Username: !DOCKER_USERNAME!
echo.

:: 1. Clean up old containers to avoid name conflicts
echo [1/5] Removing any stopped containers...
docker compose down >nul 2>&1
echo       Done.

:: 2. Build images
echo.
echo [2/5] Building Docker images...
docker compose build
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Docker build failed.
    exit /b %ERRORLEVEL%
)

:: 3. Run containers locally
echo.
echo [3/5] Starting containers in background...
docker compose up -d
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to start containers.
    exit /b %ERRORLEVEL%
)

:: Wait for backend to become healthy
echo.
echo       Waiting for services to be ready...
set COUNT=0
:WAIT_LOOP
set /a COUNT+=1
if %COUNT% gtr 30 goto SKIP_WAIT
powershell -Command "try { $r = Invoke-RestMethod -Uri http://localhost:5000/api/health -TimeoutSec 2; if ($r.status -eq 'ok') { exit 0 } else { exit 1 } } catch { exit 1 }" >nul 2>&1
if %ERRORLEVEL% equ 0 goto SKIP_WAIT
<nul set /p=.
timeout /t 2 /nobreak >nul
goto WAIT_LOOP
:SKIP_WAIT
echo.
echo.
echo  ============================================================
echo              APPLICATION IS READY!
echo  ============================================================
echo.
echo    Open your browser:
echo.
echo      Frontend  -->  http://localhost:3000
echo      Frontend  -->  http://localhost:5173
echo      API       -->  http://localhost:5000/api/health
echo.
echo    Login Credentials:
echo      Admin   :  admin@smartexam.com  /  admin123
echo      Student :  asha@student.com     /  student123
echo  ============================================================
echo.
start http://localhost:3000

:: 4. Login to Docker Hub
echo.
echo [4/5] Checking Docker Hub login...
docker login
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Docker login failed. Skipping push.
    exit /b %ERRORLEVEL%
)

:: 5. Push images to Docker Hub
echo.
echo [5/5] Pushing images to Docker Hub...
docker compose push
if %ERRORLEVEL% neq 0 (
    echo [ERROR] Failed to push images to Docker Hub.
    exit /b %ERRORLEVEL%
)

echo.
echo =======================================================
echo   Success! Containers running & pushed to Docker Hub:
echo     - !DOCKER_USERNAME!/smart-exam-backend:latest
echo     - !DOCKER_USERNAME!/smart-exam-frontend:latest
echo =======================================================
pause
