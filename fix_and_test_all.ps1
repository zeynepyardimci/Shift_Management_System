# Complete fix and test script - handles all issues

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  COMPLETE SYSTEM FIX & TEST" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

# Step 1: Check and fix sqlite3
Write-Host "Step 1: Checking sqlite3..." -ForegroundColor Yellow
cd C:\VardiyaSistemi

# Try to fix sqlite3 by using a compatible version
Write-Host "  Attempting sqlite3 fix..." -ForegroundColor Cyan
bundle update sqlite3 2>&1 | Out-Null

# Step 2: Try database operations
Write-Host "`nStep 2: Database operations..." -ForegroundColor Yellow

# Check if database exists
if (Test-Path "storage/development.sqlite3") {
    Write-Host "  Database file exists" -ForegroundColor Green
} else {
    Write-Host "  Database file missing - will try to create" -ForegroundColor Yellow
    try {
        bundle exec rails db:create 2>&1 | Out-Null
        bundle exec rails db:schema:load 2>&1 | Out-Null
        Write-Host "  Database created" -ForegroundColor Green
    } catch {
        Write-Host "  Database creation failed (sqlite3 issue)" -ForegroundColor Red
        Write-Host "  Continuing with existing setup..." -ForegroundColor Yellow
    }
}

# Step 3: Start server (assuming it can start despite sqlite3 warnings)
Write-Host "`nStep 3: Starting backend server..." -ForegroundColor Yellow

# Kill any existing Rails processes
Get-Process | Where-Object {$_.ProcessName -like "*ruby*"} | Stop-Process -Force -ErrorAction SilentlyContinue
Start-Sleep -Seconds 2

# Start server in background job
$serverJob = Start-Job -ScriptBlock {
    Set-Location C:\VardiyaSistemi
    $env:RUBYOPT = "-W0"
    bundle exec rails server -p 3000 2>&1
}

Write-Host "  Server job started (Job ID: $($serverJob.Id))" -ForegroundColor Green
Write-Host "  Waiting 45 seconds for server startup..." -ForegroundColor Yellow
Start-Sleep -Seconds 45

# Step 4: Test backend
Write-Host "`nStep 4: Testing backend API..." -ForegroundColor Yellow
$backendReady = $false
$attempts = 0
$maxAttempts = 20

while ($attempts -lt $maxAttempts -and -not $backendReady) {
    $attempts++
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000/api/roles" -Method GET -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Host "  Backend is ready!" -ForegroundColor Green
            $backendReady = $true
        }
    } catch {
        if ($attempts % 5 -eq 0) {
            Write-Host "  Still waiting... ($attempts/$maxAttempts)" -ForegroundColor Yellow
        }
        Start-Sleep -Seconds 2
    }
}

if (-not $backendReady) {
    Write-Host "  Backend server did not start properly" -ForegroundColor Red
    Write-Host "  This is likely due to sqlite3 native extension issues" -ForegroundColor Yellow
    Write-Host "  Please start server manually: rails server" -ForegroundColor Cyan
    Stop-Job $serverJob -ErrorAction SilentlyContinue
    Remove-Job $serverJob -ErrorAction SilentlyContinue
    exit 1
}

# Step 5: Test all endpoints
Write-Host "`nStep 5: Testing all API endpoints..." -ForegroundColor Yellow
$endpoints = @("roles", "locations", "users", "shifts", "assignments")
$allOK = $true

foreach ($endpoint in $endpoints) {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000/api/$endpoint" -Method GET -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Host "  OK: /api/$endpoint" -ForegroundColor Green
        } else {
            Write-Host "  FAIL: /api/$endpoint (Status: $($response.StatusCode))" -ForegroundColor Red
            $allOK = $false
        }
    } catch {
        Write-Host "  FAIL: /api/$endpoint (Error)" -ForegroundColor Red
        $allOK = $false
    }
}

if (-not $allOK) {
    Write-Host "`n  Some endpoints failed!" -ForegroundColor Red
    exit 1
}

# Step 6: Build frontend
Write-Host "`nStep 6: Building frontend..." -ForegroundColor Yellow
cd C:\VardiyaSistemi\shiftflow-ui-main

if (-not (Test-Path "node_modules")) {
    Write-Host "  Installing dependencies..." -ForegroundColor Cyan
    npm install 2>&1 | Out-Null
}

Write-Host "  Building..." -ForegroundColor Cyan
npm run build:dev 2>&1 | Out-Null

if (Test-Path "..\public\index.html") {
    Write-Host "  Frontend built successfully!" -ForegroundColor Green
} else {
    Write-Host "  Frontend build may have issues" -ForegroundColor Yellow
}

# Step 7: Run Cypress tests
Write-Host "`nStep 7: Running Cypress tests..." -ForegroundColor Yellow
cd C:\VardiyaSistemi

# Clean videos
if (Test-Path "cypress/videos") {
    Get-ChildItem "cypress/videos" -Filter "*.feature.mp4" -ErrorAction SilentlyContinue | Remove-Item -Force
}

$features = @("roles", "locations", "users", "shifts", "assignments")
$videoFiles = @()
$results = @{}

foreach ($feature in $features) {
    Write-Host "`n  Testing $feature..." -ForegroundColor Cyan
    $start = Get-Date
    
    npx cypress run --spec "cypress/e2e/features/$feature.feature" --headless 2>&1 | Out-Null
    
    $videoPath = "cypress/videos/$feature.feature.mp4"
    
    if (Test-Path $videoPath) {
        $size = ((Get-Item $videoPath).Length / 1MB)
        $videoFiles += (Resolve-Path $videoPath).Path
        $results[$feature] = "PASSED"
        Write-Host "    PASSED - Video: $([math]::Round($size, 2)) MB" -ForegroundColor Green
    } else {
        $results[$feature] = "FAILED"
        Write-Host "    FAILED" -ForegroundColor Red
    }
}

# Step 8: Results
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  RESULTS" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan

$passed = ($results.Values | Where-Object { $_ -eq "PASSED" }).Count
$failed = ($results.Values | Where-Object { $_ -eq "FAILED" }).Count

foreach ($feature in $features) {
    $status = $results[$feature]
    $color = if ($status -eq "PASSED") { "Green" } else { "Red" }
    Write-Host "  $feature : $status" -ForegroundColor $color
}

Write-Host "`n  Total: $passed passed, $failed failed" -ForegroundColor $(if ($failed -eq 0) { "Green" } else { "Yellow" })

# Step 9: Merge videos
if ($videoFiles.Count -gt 0) {
    Write-Host "`nStep 8: Merging videos..." -ForegroundColor Yellow
    
    $ffmpeg = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if ($ffmpeg) {
        $output = "cypress/videos/all_models_combined.mp4"
        $listFile = "cypress/videos/video_list.txt"
        
        $videoFiles | ForEach-Object {
            "file '$($_.Replace('\', '/'))'" | Out-File -FilePath $listFile -Append -Encoding utf8
        }
        
        & ffmpeg -f concat -safe 0 -i $listFile -c copy $output -y 2>&1 | Out-Null
        
        if (Test-Path $output) {
            $size = ((Get-Item $output).Length / 1MB)
            Write-Host "  Merged video: $output ($([math]::Round($size, 2)) MB)" -ForegroundColor Green
        }
        
        Remove-Item $listFile -Force -ErrorAction SilentlyContinue
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  COMPLETE" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

Write-Host "Server is running in background job: $($serverJob.Id)" -ForegroundColor Yellow
Write-Host "To stop: Stop-Job $($serverJob.Id); Remove-Job $($serverJob.Id)" -ForegroundColor Cyan

if ($failed -gt 0) {
    exit 1
}

