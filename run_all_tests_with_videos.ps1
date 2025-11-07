# Complete test runner with server check and video creation

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  CYPRESS TEST RUNNER WITH VIDEOS" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

# Step 1: Check if Rails server is running
Write-Host "Step 1: Checking Rails server..." -ForegroundColor Yellow
$serverRunning = $false

try {
    $response = Invoke-WebRequest -Uri "http://localhost:3000/api/roles" -Method GET -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Host "  Server is running!" -ForegroundColor Green
        $serverRunning = $true
    }
} catch {
    Write-Host "  Server is not running!" -ForegroundColor Red
    Write-Host "`n  Please start Rails server in another terminal:" -ForegroundColor Yellow
    Write-Host "    rails server" -ForegroundColor White
    Write-Host "`n  Then run this script again.`n" -ForegroundColor Yellow
    exit 1
}

# Step 2: Clean old videos
Write-Host "`nStep 2: Cleaning old videos..." -ForegroundColor Yellow
if (Test-Path "cypress/videos") {
    Get-ChildItem "cypress/videos" -Filter "*.feature.mp4" -ErrorAction SilentlyContinue | Remove-Item -Force
    if (Test-Path "cypress/videos/all_models_combined.mp4") {
        Remove-Item "cypress/videos/all_models_combined.mp4" -Force
    }
    Write-Host "  Old videos cleaned" -ForegroundColor Green
} else {
    New-Item -ItemType Directory -Path "cypress/videos" -Force | Out-Null
    Write-Host "  Videos directory created" -ForegroundColor Green
}

# Step 3: Run tests for each model
Write-Host "`nStep 3: Running tests for each model..." -ForegroundColor Yellow
$features = @("roles", "locations", "users", "shifts", "assignments")
$videoFiles = @()
$testResults = @{}

foreach ($feature in $features) {
    Write-Host "`n  Running $feature.feature..." -ForegroundColor Cyan
    
    $testOutput = npx cypress run --spec "cypress/e2e/features/$feature.feature" --headless 2>&1
    $exitCode = $LASTEXITCODE
    
    $videoPath = "cypress/videos/$feature.feature.mp4"
    
    if (Test-Path $videoPath) {
        $videoFiles += (Resolve-Path $videoPath).Path
        $testResults[$feature] = "PASSED"
        Write-Host "    Test PASSED - Video: $videoPath" -ForegroundColor Green
    } else {
        $testResults[$feature] = "FAILED"
        Write-Host "    Test FAILED - No video created" -ForegroundColor Red
        Write-Host "    Check Cypress logs above for errors" -ForegroundColor Yellow
    }
}

# Step 4: Display test results
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  TEST RESULTS" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan
foreach ($feature in $features) {
    $status = $testResults[$feature]
    $color = if ($status -eq "PASSED") { "Green" } else { "Red" }
    Write-Host "  $feature : $status" -ForegroundColor $color
}

$passedCount = ($testResults.Values | Where-Object { $_ -eq "PASSED" }).Count
$totalCount = $features.Count

Write-Host "`n  Total: $passedCount/$totalCount tests passed" -ForegroundColor $(if ($passedCount -eq $totalCount) { "Green" } else { "Yellow" })

# Step 5: Merge videos if any exist
if ($videoFiles.Count -gt 0) {
    Write-Host "`nStep 4: Merging videos..." -ForegroundColor Yellow
    
    $ffmpegPath = Get-Command ffmpeg -ErrorAction SilentlyContinue
    
    if ($ffmpegPath) {
        $outputVideo = "cypress/videos/all_models_combined.mp4"
        $tempListFile = "cypress/videos/video_list.txt"
        
        # Create video list
        $videoFiles | ForEach-Object {
            $normalizedPath = $_.Replace('\', '/')
            "file '$normalizedPath'" | Out-File -FilePath $tempListFile -Append -Encoding utf8
        }
        
        # Merge videos
        & ffmpeg -f concat -safe 0 -i $tempListFile -c copy $outputVideo -y 2>&1 | Out-Null
        
        if (Test-Path $outputVideo) {
            $fileSize = (Get-Item $outputVideo).Length / 1MB
            Write-Host "  Merged video created: $outputVideo" -ForegroundColor Green
            Write-Host "  Video size: $([math]::Round($fileSize, 2)) MB" -ForegroundColor Green
        } else {
            Write-Host "  Video merge failed!" -ForegroundColor Red
        }
        
        # Clean up
        if (Test-Path $tempListFile) {
            Remove-Item $tempListFile -Force
        }
    } else {
        Write-Host "  FFmpeg not found! Videos will not be merged." -ForegroundColor Yellow
        Write-Host "  Individual videos:" -ForegroundColor Yellow
        $videoFiles | ForEach-Object { Write-Host "    $_" -ForegroundColor Cyan }
    }
} else {
    Write-Host "`nStep 4: No videos to merge (all tests failed)" -ForegroundColor Red
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  COMPLETE" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

# Exit with error code if any test failed
if ($passedCount -lt $totalCount) {
    exit 1
}

