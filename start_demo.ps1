Write-Host "===================================================" -ForegroundColor Cyan
Write-Host "  Starting AI Anomaly Detector Distributed Stack" -ForegroundColor Cyan
Write-Host "===================================================" -ForegroundColor Cyan

$root = $PSScriptRoot
$py = "$root\.venv\Scripts\python.exe"
$redisDir = "D:\SEMESTER 7\PANdc\UNZIP Redis-x64-5.0.14.1"

# Set environment variables inherited by all child processes
$env:REDIS_HOST = "127.0.0.1"
$env:REDIS_PORT = "6379"
$env:DATA_COLLECTOR_URL = "http://127.0.0.1:4000"
$env:TRAINING_TARGET = "4"
$env:INTERVAL_SECONDS = "1"
$env:WS_PORT = "8080"
$env:PORT = "3001"
$env:BROWSER = "none"

# 1. Start Redis Server
Write-Host "[1/8] Starting Redis Server on port 6379..."
Start-Process -FilePath "$redisDir\redis-server.exe" -ArgumentList "redis.windows.conf" -WorkingDirectory $redisDir -WindowStyle Minimized
Start-Sleep -Seconds 2

# 2. Start AI Anomaly Detection Service
Write-Host "[2/8] Starting AI Service (Isolation Forest)..."
Start-Process -FilePath $py -ArgumentList "ai-service\detector.py" -WorkingDirectory $root

# 3. Start Stream Aggregator
Write-Host "[3/8] Starting Stream Aggregator..."
Start-Process -FilePath $py -ArgumentList "aggregator\aggregator.py" -WorkingDirectory $root

# 4. Start Data Collector
Write-Host "[4/8] Starting Data Collector (Port 4000)..."
Start-Process -FilePath $py -ArgumentList "data-collector\collector.py" -WorkingDirectory $root

# 5. Start Service B
Write-Host "[5/8] Starting Microservice B (Port 3000)..."
Start-Process -FilePath "node" -ArgumentList "index.js" -WorkingDirectory "$root\service-b"

# 6. Start Service A
Write-Host "[6/8] Starting Microservice A (Traffic Producer)..."
Start-Process -FilePath "node" -ArgumentList "index.js" -WorkingDirectory "$root\service-a"

# 7. Start Dashboard BFF
Write-Host "[7/8] Starting Dashboard BFF (Port 8080)..."
Start-Process -FilePath "node" -ArgumentList "index.js" -WorkingDirectory "$root\dashboard-bff"

# 8. Start React Dashboard UI
Write-Host "[8/8] Starting Dashboard UI (Port 3001)..."
Start-Process -FilePath "node" -ArgumentList "node_modules\react-scripts\scripts\start.js" -WorkingDirectory "$root\dashboard-ui"

Start-Sleep -Seconds 10
Start-Process "http://localhost:3001"
Write-Host "All 8 services launched! Dashboard URL: http://localhost:3001" -ForegroundColor Green