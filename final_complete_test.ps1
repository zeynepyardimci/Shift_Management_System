# Final complete test script - assumes server is running

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  FINAL COMPLETE TEST" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

# Check if server is running
Write-Host "Step 1: Checking backend server..." -ForegroundColor Yellow
$serverReady = $false

try {
    $response = Invoke-WebRequest -Uri "http://localhost:3000/api/roles" -Method GET -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Host "  Backend server is running!" -ForegroundColor Green
        $serverReady = $true
    }
} catch {
    Write-Host "  Backend server is NOT running!" -ForegroundColor Red
    Write-Host "  Please start it manually: rails server" -ForegroundColor Yellow
    Write-Host "  Or use: .\start_server_fixed.ps1" -ForegroundColor Yellow
    exit 1
}

# Test all endpoints
Write-Host "`nStep 2: Testing all API endpoints..." -ForegroundColor Yellow
$endpoints = @("roles", "locations", "users", "shifts", "assignments")
$allOK = $true

foreach ($endpoint in $endpoints) {
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000/api/$endpoint" -Method GET -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            $data = $response.Content | ConvertFrom-Json
            Write-Host "  OK: /api/$endpoint ($($data.Count) records)" -ForegroundColor Green
        } else {
            Write-Host "  FAIL: /api/$endpoint (Status: $($response.StatusCode))" -ForegroundColor Red
            $allOK = $false
        }
    } catch {
        Write-Host "  FAIL: /api/$endpoint" -ForegroundColor Red
        $allOK = $false
    }
}

if (-not $allOK) {
    Write-Host "`n  Some endpoints failed!" -ForegroundColor Red
    exit 1
}

# Build frontend
Write-Host "`nStep 3: Building frontend..." -ForegroundColor Yellow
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
    Write-Host "  Frontend build failed!" -ForegroundColor Red
    exit 1
}

# Run Cypress tests
Write-Host "`nStep 4: Running Cypress tests..." -ForegroundColor Yellow
cd C:\VardiyaSistemi

# Clean old videos
if (Test-Path "cypress/videos") {
    Get-ChildItem "cypress/videos" -Filter "*.feature.mp4" -ErrorAction SilentlyContinue | Remove-Item -Force
    Get-ChildItem "cypress/videos" -Filter "*combined*.mp4" -ErrorAction SilentlyContinue | Remove-Item -Force
}

$features = @("roles", "locations", "users", "shifts", "assignments")
$videoFiles = @()
$results = @{}

foreach ($feature in $features) {
    Write-Host "`n  Testing $feature.feature..." -ForegroundColor Cyan
    $start = Get-Date
    
    $output = npx cypress run --spec "cypress/e2e/features/$feature.feature" --headless 2>&1
    $exitCode = $LASTEXITCODE
    
    $videoPath = "cypress/videos/$feature.feature.mp4"
    
    if (Test-Path $videoPath -and $exitCode -eq 0) {
        $fileInfo = Get-Item $videoPath
        $sizeMB = $fileInfo.Length / 1MB
        $videoFiles += $fileInfo.FullName
        $results[$feature] = "PASSED"
        Write-Host "    PASSED - Video: $([math]::Round($sizeMB, 2)) MB" -ForegroundColor Green
    } else {
        $results[$feature] = "FAILED"
        Write-Host "    FAILED - Exit code: $exitCode" -ForegroundColor Red
        if ($output -match "Error|error|FAILED") {
            $output -split "`n" | Where-Object { $_ -match "Error|error|FAILED" } | Select-Object -First 3 | ForEach-Object {
                Write-Host "      $_" -ForegroundColor Yellow
            }
        }
    }
}

# Results summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  TEST RESULTS" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan

$passed = 0
$failed = 0

foreach ($feature in $features) {
    $status = $results[$feature]
    if ($status -eq "PASSED") {
        Write-Host "  $feature : PASSED" -ForegroundColor Green
        $passed++
    } else {
        Write-Host "  $feature : FAILED" -ForegroundColor Red
        $failed++
    }
}

Write-Host "`n  Total: $passed passed, $failed failed" -ForegroundColor $(if ($failed -eq 0) { "Green" } else { "Yellow" })

# Merge videos
if ($videoFiles.Count -gt 0) {
    Write-Host "`nStep 5: Merging videos..." -ForegroundColor Yellow
    
    $ffmpeg = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if ($ffmpeg) {
        $outputVideo = "cypress/videos/all_models_combined.mp4"
        $listFile = "cypress/videos/video_list.txt"
        
        if (Test-Path $outputVideo) {
            Remove-Item $outputVideo -Force
        }
        if (Test-Path $listFile) {
            Remove-Item $listFile -Force
        }
        
        $videoFiles | ForEach-Object {
            $normalized = $_.Replace('\', '/').Replace('C:', 'C:')
            "file '$normalized'" | Out-File -FilePath $listFile -Append -Encoding utf8
        }
        
        Write-Host "  Merging $($videoFiles.Count) videos..." -ForegroundColor Cyan
        & ffmpeg -f concat -safe 0 -i $listFile -c copy $outputVideo -y 2>&1 | Out-Null
        
        if (Test-Path $outputVideo) {
            $mergedSize = ((Get-Item $outputVideo).Length / 1MB)
            Write-Host "  Merged video created: $outputVideo ($([math]::Round($mergedSize, 2)) MB)" -ForegroundColor Green
        } else {
            Write-Host "  Video merge failed" -ForegroundColor Red
        }
        
        if (Test-Path $listFile) {
            Remove-Item $listFile -Force
        }
    } else {
        Write-Host "  FFmpeg not found - install FFmpeg to merge videos" -ForegroundColor Yellow
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  COMPLETE" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

if ($failed -gt 0) {
    Write-Host "Some tests failed. Check the output above for details." -ForegroundColor Yellow
    exit 1
} else {
    Write-Host "All tests passed successfully! ✓" -ForegroundColor Green
}

