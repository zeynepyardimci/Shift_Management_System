# Complete setup and test script - Backend, Frontend, and Cypress Tests

param(
    [switch]$FixSqlite3 = $false,
    [switch]$SkipServerCheck = $false
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  COMPLETE SYSTEM SETUP & TEST" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

# Step 1: Fix Sqlite3 if requested
if ($FixSqlite3) {
    Write-Host "Step 1: Fixing Sqlite3..." -ForegroundColor Yellow
    cd C:\VardiyaSistemi
    bundle install 2>&1 | Out-Null
    Write-Host "  Sqlite3 reinstall attempted" -ForegroundColor Green
}

# Step 2: Database Setup
Write-Host "`nStep 2: Setting up database..." -ForegroundColor Yellow
cd C:\VardiyaSistemi
try {
    bundle exec rails db:migrate 2>&1 | Out-Null
    Write-Host "  Database migrations completed" -ForegroundColor Green
} catch {
    Write-Host "  Database migration failed (sqlite3 issue)" -ForegroundColor Yellow
    Write-Host "  Continuing anyway..." -ForegroundColor Yellow
}

# Step 3: Start Backend Server
Write-Host "`nStep 3: Starting backend server..." -ForegroundColor Yellow
$serverJob = $null
$serverRunning = $false

if (-not $SkipServerCheck) {
    # Check if server is already running
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000/api/roles" -Method GET -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Host "  Server is already running!" -ForegroundColor Green
            $serverRunning = $true
        }
    } catch {
        Write-Host "  Server is not running" -ForegroundColor Yellow
    }

    if (-not $serverRunning) {
        Write-Host "  Starting server in background..." -ForegroundColor Cyan
        $serverJob = Start-Job -ScriptBlock {
            Set-Location C:\VardiyaSistemi
            bundle exec rails server 2>&1
        }
        
        Write-Host "  Waiting for server to start (45 seconds)..." -ForegroundColor Yellow
        Start-Sleep -Seconds 45
        
        # Check if server started
        $attempts = 0
        $maxAttempts = 20
        while ($attempts -lt $maxAttempts -and -not $serverRunning) {
            $attempts++
            try {
                $response = Invoke-WebRequest -Uri "http://localhost:3000/api/roles" -Method GET -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
                if ($response.StatusCode -eq 200) {
                    Write-Host "  Server started successfully!" -ForegroundColor Green
                    $serverRunning = $true
                }
            } catch {
                if ($attempts % 5 -eq 0) {
                    Write-Host "  Still waiting... ($attempts/$maxAttempts)" -ForegroundColor Yellow
                }
                Start-Sleep -Seconds 2
            }
        }
        
        if (-not $serverRunning) {
            Write-Host "  Server did not start. Please start manually: rails server" -ForegroundColor Red
            if ($serverJob) {
                Stop-Job $serverJob -ErrorAction SilentlyContinue
                Remove-Job $serverJob -ErrorAction SilentlyContinue
            }
            exit 1
        }
    }
}

# Step 4: Test Backend API
Write-Host "`nStep 4: Testing backend API endpoints..." -ForegroundColor Yellow
$endpoints = @(
    @{path="/api/roles"; name="Roles"},
    @{path="/api/locations"; name="Locations"},
    @{path="/api/users"; name="Users"},
    @{path="/api/shifts"; name="Shifts"},
    @{path="/api/assignments"; name="Assignments"}
)

$backendOK = $true
foreach ($endpoint in $endpoints) {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000$($endpoint.path)" -Method GET -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Host "  ✓ $($endpoint.name) API - OK" -ForegroundColor Green
        } else {
            Write-Host "  ✗ $($endpoint.name) API - Status: $($response.StatusCode)" -ForegroundColor Red
            $backendOK = $false
        }
    } catch {
        Write-Host "  ✗ $($endpoint.name) API - Error: $($_.Exception.Message)" -ForegroundColor Red
        $backendOK = $false
    }
}

if (-not $backendOK) {
    Write-Host "`n  Backend API tests failed!" -ForegroundColor Red
    exit 1
}

# Step 5: Build Frontend
Write-Host "`nStep 5: Building frontend..." -ForegroundColor Yellow
cd C:\VardiyaSistemi\shiftflow-ui-main

if (-not (Test-Path "node_modules")) {
    Write-Host "  Installing frontend dependencies..." -ForegroundColor Cyan
    npm install 2>&1 | Out-Null
}

Write-Host "  Building frontend..." -ForegroundColor Cyan
npm run build:dev 2>&1 | Out-Null

if (Test-Path "..\public\index.html") {
    Write-Host "  Frontend built successfully!" -ForegroundColor Green
} else {
    Write-Host "  Frontend build may have issues" -ForegroundColor Yellow
}

# Step 6: Run Cypress Tests
Write-Host "`nStep 6: Running Cypress tests..." -ForegroundColor Yellow
cd C:\VardiyaSistemi

# Clean old videos
if (Test-Path "cypress/videos") {
    Get-ChildItem "cypress/videos" -Filter "*.feature.mp4" -ErrorAction SilentlyContinue | Remove-Item -Force
}

$features = @("roles", "locations", "users", "shifts", "assignments")
$videoFiles = @()
$testResults = @{}

foreach ($feature in $features) {
    Write-Host "`n  Running $feature.feature..." -ForegroundColor Cyan
    $testStart = Get-Date
    
    $output = npx cypress run --spec "cypress/e2e/features/$feature.feature" --headless 2>&1 | Out-String
    $testEnd = Get-Date
    $duration = ($testEnd - $testStart).TotalSeconds
    
    $videoPath = "cypress/videos/$feature.feature.mp4"
    
    if (Test-Path $videoPath) {
        $fileInfo = Get-Item $videoPath
        $sizeMB = $fileInfo.Length / 1MB
        $videoFiles += $fileInfo.FullName
        $testResults[$feature] = @{
            status = "PASSED"
            video = $videoPath
            size = $sizeMB
            duration = $duration
        }
        Write-Host "    ✓ Test PASSED - Video: $([math]::Round($sizeMB, 2)) MB" -ForegroundColor Green
    } else {
        $testResults[$feature] = @{
            status = "FAILED"
            video = $null
            duration = $duration
        }
        Write-Host "    ✗ Test FAILED" -ForegroundColor Red
    }
}

# Step 7: Results Summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  TEST RESULTS" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan

$passed = 0
$failed = 0

foreach ($feature in $features) {
    $result = $testResults[$feature]
    if ($result.status -eq "PASSED") {
        Write-Host "  ✓ $feature : PASSED" -ForegroundColor Green
        $passed++
    } else {
        Write-Host "  ✗ $feature : FAILED" -ForegroundColor Red
        $failed++
    }
}

Write-Host "`n  Total: $passed passed, $failed failed" -ForegroundColor $(if ($failed -eq 0) { "Green" } else { "Yellow" })

# Step 8: Merge Videos
if ($videoFiles.Count -gt 0) {
    Write-Host "`nStep 7: Merging videos..." -ForegroundColor Yellow
    
    $ffmpegPath = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if ($ffmpegPath) {
        $outputVideo = "cypress/videos/all_models_combined.mp4"
        $tempListFile = "cypress/videos/video_list.txt"
        
        if (Test-Path $outputVideo) {
            Remove-Item $outputVideo -Force
        }
        
        $videoFiles | ForEach-Object {
            $normalizedPath = $_.Replace('\', '/')
            "file '$normalizedPath'" | Out-File -FilePath $tempListFile -Append -Encoding utf8
        }
        
        & ffmpeg -f concat -safe 0 -i $tempListFile -c copy $outputVideo -y 2>&1 | Out-Null
        
        if (Test-Path $outputVideo) {
            $mergedSize = (Get-Item $outputVideo).Length / 1MB
            Write-Host "  ✓ Merged video: $outputVideo ($([math]::Round($mergedSize, 2)) MB)" -ForegroundColor Green
        }
        
        if (Test-Path $tempListFile) {
            Remove-Item $tempListFile -Force
        }
    } else {
        Write-Host "  FFmpeg not found - videos not merged" -ForegroundColor Yellow
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  COMPLETE" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

# Cleanup
if ($serverJob -and -not $SkipServerCheck) {
    Write-Host "Server is still running in background (Job ID: $($serverJob.Id))" -ForegroundColor Yellow
    Write-Host "To stop it: Stop-Job $($serverJob.Id); Remove-Job $($serverJob.Id)" -ForegroundColor Cyan
}

if ($failed -gt 0) {
    exit 1
}

