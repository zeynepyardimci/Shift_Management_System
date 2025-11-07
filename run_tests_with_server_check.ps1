# Comprehensive test runner with server management

param(
    [switch]$StartServer = $false,
    [switch]$SkipServerCheck = $false
)

Write-Host "========================================" -ForegroundColor Cyan
Write-Host "  CYPRESS VIDEO RECORDER" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

# Step 1: Server Management
Write-Host "Step 1: Server Management" -ForegroundColor Yellow

if (-not $SkipServerCheck) {
    $serverRunning = $false
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000/api/roles" -Method GET -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Host "  Server is running!" -ForegroundColor Green
            $serverRunning = $true
        }
    } catch {
        Write-Host "  Server is not running" -ForegroundColor Red
    }

    if (-not $serverRunning) {
        if ($StartServer) {
            Write-Host "  Attempting to start server..." -ForegroundColor Yellow
            $serverJob = Start-Job -ScriptBlock {
                Set-Location C:\VardiyaSistemi
                bundle exec rails server 2>&1
            }
            
            Write-Host "  Waiting for server to start (45 seconds)..." -ForegroundColor Yellow
            Start-Sleep -Seconds 45
            
            # Check again
            try {
                $response = Invoke-WebRequest -Uri "http://localhost:3000/api/roles" -Method GET -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
                if ($response.StatusCode -eq 200) {
                    Write-Host "  Server started successfully!" -ForegroundColor Green
                    $serverRunning = $true
                }
            } catch {
                Write-Host "  Server did not start in time" -ForegroundColor Red
                Stop-Job $serverJob -ErrorAction SilentlyContinue
                Remove-Job $serverJob -ErrorAction SilentlyContinue
            }
        } else {
            Write-Host "`n  ERROR: Rails server is not running!" -ForegroundColor Red
            Write-Host "  Please start it manually:" -ForegroundColor Yellow
            Write-Host "    rails server" -ForegroundColor White
            Write-Host "`n  Or run this script with -StartServer flag" -ForegroundColor Yellow
            Write-Host "    .\run_tests_with_server_check.ps1 -StartServer`n" -ForegroundColor Cyan
            exit 1
        }
    }
}

# Step 2: Clean videos
Write-Host "`nStep 2: Preparing videos directory..." -ForegroundColor Yellow
if (Test-Path "cypress/videos") {
    Get-ChildItem "cypress/videos" -Filter "*.feature.mp4" -ErrorAction SilentlyContinue | Remove-Item -Force
    Write-Host "  Old videos cleaned" -ForegroundColor Green
} else {
    New-Item -ItemType Directory -Path "cypress/videos" -Force | Out-Null
    Write-Host "  Videos directory created" -ForegroundColor Green
}

# Step 3: Run tests for each model
Write-Host "`nStep 3: Running tests for each model..." -ForegroundColor Yellow
$features = @(
    @{name="roles"; display="Roles"},
    @{name="locations"; display="Locations"},
    @{name="users"; display="Users"},
    @{name="shifts"; display="Shifts"},
    @{name="assignments"; display="Assignments"}
)

$videoFiles = @()
$results = @{}

foreach ($feature in $features) {
    $featureName = $feature.name
    $displayName = $feature.display
    
    Write-Host "`n  [$displayName] Running test..." -ForegroundColor Cyan
    
    $testStart = Get-Date
    $output = npx cypress run --spec "cypress/e2e/features/$featureName.feature" --headless 2>&1 | Out-String
    $testEnd = Get-Date
    $duration = ($testEnd - $testStart).TotalSeconds
    
    $videoPath = "cypress/videos/$featureName.feature.mp4"
    
    if (Test-Path $videoPath) {
        $fileInfo = Get-Item $videoPath
        $sizeMB = $fileInfo.Length / 1MB
        $videoFiles += $fileInfo.FullName
        $results[$featureName] = @{
            status = "PASSED"
            video = $videoPath
            size = $sizeMB
            duration = $duration
        }
        Write-Host "    ✓ Test PASSED" -ForegroundColor Green
        Write-Host "    ✓ Video: $videoPath" -ForegroundColor Green
        Write-Host "    ✓ Size: $([math]::Round($sizeMB, 2)) MB" -ForegroundColor Green
        Write-Host "    ✓ Duration: $([math]::Round($duration, 1))s" -ForegroundColor Green
    } else {
        $results[$featureName] = @{
            status = "FAILED"
            video = $null
            duration = $duration
        }
        Write-Host "    ✗ Test FAILED - No video created" -ForegroundColor Red
        Write-Host "    Check output above for errors" -ForegroundColor Yellow
    }
}

# Step 4: Results Summary
Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  TEST RESULTS SUMMARY" -ForegroundColor Green
Write-Host "========================================" -ForegroundColor Cyan

$passed = 0
$failed = 0

foreach ($feature in $features) {
    $featureName = $feature.name
    $displayName = $feature.display
    $result = $results[$featureName]
    
    if ($result.status -eq "PASSED") {
        Write-Host "  ✓ $displayName : PASSED" -ForegroundColor Green
        Write-Host "    Video: $($result.video)" -ForegroundColor Gray
        Write-Host "    Size: $([math]::Round($result.size, 2)) MB" -ForegroundColor Gray
        $passed++
    } else {
        Write-Host "  ✗ $displayName : FAILED" -ForegroundColor Red
        $failed++
    }
}

Write-Host "`n  Total: $passed passed, $failed failed" -ForegroundColor $(if ($failed -eq 0) { "Green" } else { "Yellow" })

# Step 5: Merge videos
if ($videoFiles.Count -gt 0) {
    Write-Host "`nStep 4: Merging videos..." -ForegroundColor Yellow
    
    $ffmpegPath = Get-Command ffmpeg -ErrorAction SilentlyContinue
    
    if ($ffmpegPath) {
        $outputVideo = "cypress/videos/all_models_combined.mp4"
        $tempListFile = "cypress/videos/video_list.txt"
        
        # Remove old merged video
        if (Test-Path $outputVideo) {
            Remove-Item $outputVideo -Force
        }
        
        # Create video list file
        $videoFiles | ForEach-Object {
            $normalizedPath = $_.Replace('\', '/')
            "file '$normalizedPath'" | Out-File -FilePath $tempListFile -Append -Encoding utf8
        }
        
        Write-Host "  Merging $($videoFiles.Count) videos..." -ForegroundColor Cyan
        
        # Merge videos
        & ffmpeg -f concat -safe 0 -i $tempListFile -c copy $outputVideo -y 2>&1 | Out-Null
        
        if (Test-Path $outputVideo) {
            $mergedSize = (Get-Item $outputVideo).Length / 1MB
            Write-Host "  ✓ Merged video created: $outputVideo" -ForegroundColor Green
            Write-Host "  ✓ Total size: $([math]::Round($mergedSize, 2)) MB" -ForegroundColor Green
        } else {
            Write-Host "  ✗ Video merge failed" -ForegroundColor Red
        }
        
        # Clean up
        if (Test-Path $tempListFile) {
            Remove-Item $tempListFile -Force
        }
    } else {
        Write-Host "  FFmpeg not found. Videos cannot be merged automatically." -ForegroundColor Yellow
        Write-Host "  Individual videos:" -ForegroundColor Yellow
        $videoFiles | ForEach-Object { Write-Host "    $_" -ForegroundColor Cyan }
    }
} else {
    Write-Host "`nStep 4: No videos to merge" -ForegroundColor Red
}

Write-Host "`n========================================" -ForegroundColor Cyan
Write-Host "  COMPLETE" -ForegroundColor Green
Write-Host "========================================`n" -ForegroundColor Cyan

if ($failed -gt 0) {
    exit 1
}

