@echo off
title AI Anomaly Detector - Distributed System Launcher
echo ===================================================
echo   Starting AI Anomaly Detector Distributed Stack
echo ===================================================

:: Set Local Environment Variables for all child processes
set REDIS_HOST=127.0.0.1
set REDIS_PORT=6379
set DATA_COLLECTOR_URL=http://127.0.0.1:4000
set TRAINING_TARGET=4
set INTERVAL_SECONDS=1
set WS_PORT=8080
set PORT=3001
set BROWSER=none

:: 1. Start Windows Redis Server
echo [1/8] Starting Redis Server on port 6379...
start "1-Redis-Server" /min cmd /c "cd /d "D:\SEMESTER 7\PANdc\UNZIP Redis-x64-5.0.14.1" && redis-server.exe redis.windows.conf"
timeout /t 2 /nobreak >nul

:: 2. Start AI Anomaly Detection Service (Isolation Forest)
echo [2/8] Starting AI Service (Isolation Forest)...
start "2-AI-Service" cmd /k "cd /d "%~dp0" && .venv\Scripts\python.exe ai-service\detector.py"

:: 3. Start Stream Aggregator
echo [3/8] Starting Stream Aggregator...
start "3-Aggregator" cmd /k "cd /d "%~dp0" && .venv\Scripts\python.exe aggregator\aggregator.py"

:: 4. Start Data Collector
echo [4/8] Starting Data Collector (Port 4000)...
start "4-Data-Collector" cmd /k "cd /d "%~dp0" && .venv\Scripts\python.exe data-collector\collector.py"

:: 5. Start Service B (Target API)
echo [5/8] Starting Microservice B (Port 3000)...
start "5-Service-B" cmd /k "cd /d "%~dp0service-b" && node index.js"

:: 6. Start Service A (Traffic Generator)
echo [6/8] Starting Microservice A (Traffic Producer)...
start "6-Service-A" cmd /k "cd /d "%~dp0service-a" && node index.js"

:: 7. Start Dashboard BFF (WebSocket + API Gateway)
echo [7/8] Starting Dashboard BFF (Port 8080)...
start "7-Dashboard-BFF" cmd /k "cd /d "%~dp0dashboard-bff" && node index.js"

:: 8. Start React Dashboard UI
echo [8/8] Starting Dashboard UI (Port 3001)...
start "8-Dashboard-UI" cmd /k "cd /d "%~dp0dashboard-ui" && npm start"

timeout /t 5 /nobreak >nul
start http://localhost:3001

echo ===================================================
echo   All 8 distributed nodes launched!
echo   Dashboard URL: http://localhost:3001
echo ===================================================
pause