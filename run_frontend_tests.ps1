# Frontend Cypress Tests Runner with Video Recording

param(
    [switch]$SkipServerCheck = $false
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  FRONTEND CYPRESS TESTS" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

# Step 1: Check if backend server is running
if (-not $SkipServerCheck) {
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
        Write-Host "  Please start it: rails server" -ForegroundColor Yellow
        Write-Host "  Or use: bundle exec rails server" -ForegroundColor Yellow
        exit 1
    }
}

# Step 2: Build frontend if needed
Write-Host "`nStep 2: Building frontend..." -ForegroundColor Yellow
cd C:\VardiyaSistemi\shiftflow-ui-main

if (-not (Test-Path "node_modules")) {
    Write-Host "  Installing dependencies..." -ForegroundColor Cyan
    npm install 2>&1 | Out-Null
}

Write-Host "  Building frontend..." -ForegroundColor Cyan
npm run build:dev 2>&1 | Out-Null

if (Test-Path "..\public\index.html") {
    Write-Host "  Frontend built successfully!" -ForegroundColor Green
} else {
    Write-Host "  Frontend build failed!" -ForegroundColor Red
    exit 1
}

# Step 3: Run Cypress tests
Write-Host "`nStep 3: Running Cypress frontend tests..." -ForegroundColor Yellow
cd C:\VardiyaSistemi

# Clean old videos
if (Test-Path "cypress/videos") {
    Get-ChildItem "cypress/videos" -Filter "frontend/*.mp4" -Recurse -ErrorAction SilentlyContinue | Remove-Item -Force
    Get-ChildItem "cypress/videos" -Filter "*combined*.mp4" -ErrorAction SilentlyContinue | Remove-Item -Force
}

$frontendTests = @(
    "cypress/e2e/frontend/roles.cy.js",
    "cypress/e2e/frontend/users.cy.js",
    "cypress/e2e/frontend/locations.cy.js",
    "cypress/e2e/frontend/shifts.cy.js",
    "cypress/e2e/frontend/assignments.cy.js"
)

$videoFiles = @()
$results = @{}

foreach ($test in $frontendTests) {
    $testName = Split-Path $test -Leaf
    Write-Host "`n  Running $testName..." -ForegroundColor Cyan
    
    $start = Get-Date
    $output = npx cypress run --spec $test --headless 2>&1 | Out-String
    $exitCode = $LASTEXITCODE
    
    # Find video file
    $videoPath = "cypress/videos/frontend/$testName.mp4"
    if (-not (Test-Path $videoPath)) {
        $videoPath = "cypress/videos/$testName.mp4"
    }
    
    if ((Test-Path $videoPath) -and ($exitCode -eq 0)) {
        $fileInfo = Get-Item $videoPath
        $sizeMB = $fileInfo.Length / 1MB
        $videoFiles += $fileInfo.FullName
        $results[$testName] = "PASSED"
        Write-Host "    PASSED - Video: $([math]::Round($sizeMB, 2)) MB" -ForegroundColor Green
    } else {
        $results[$testName] = "FAILED"
        Write-Host "    FAILED - Exit code: $exitCode" -ForegroundColor Red
        if ($output -match "Error|error|FAILED") {
            $output -split "`n" | Where-Object { $_ -match "Error|error|FAILED" } | Select-Object -First 3 | ForEach-Object {
                Write-Host "      $_" -ForegroundColor Yellow
            }
        }
    }
}

# Step 4: Results summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  TEST RESULTS" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan

$passed = 0
$failed = 0

foreach ($test in $frontendTests) {
    $testName = Split-Path $test -Leaf
    $status = $results[$testName]
    if ($status -eq "PASSED") {
        Write-Host "  $testName : PASSED" -ForegroundColor Green
        $passed++
    } else {
        Write-Host "  $testName : FAILED" -ForegroundColor Red
        $failed++
    }
}

Write-Host "`n  Total: $passed passed, $failed failed" -ForegroundColor $(if ($failed -eq 0) { "Green" } else { "Yellow" })

# Step 5: Merge videos
if ($videoFiles.Count -gt 0) {
    Write-Host "`nStep 4: Merging videos..." -ForegroundColor Yellow
    
    $ffmpeg = Get-Command ffmpeg -ErrorAction SilentlyContinue
    if ($ffmpeg) {
        $outputVideo = "cypress/videos/frontend_all_tests_combined.mp4"
        $listFile = "cypress/videos/video_list_frontend.txt"
        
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
            Write-Host "  Merged video: $outputVideo ($([math]::Round($mergedSize, 2)) MB)" -ForegroundColor Green
        }
        
        Remove-Item $listFile -Force -ErrorAction SilentlyContinue
    } else {
        Write-Host "  FFmpeg not found - install FFmpeg to merge videos" -ForegroundColor Yellow
    }
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  COMPLETE" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

if ($failed -gt 0) {
    exit 1
}

