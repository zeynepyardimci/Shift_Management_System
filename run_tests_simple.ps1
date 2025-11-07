# Simple test runner - runs tests without server check

Write-Host "Running Cypress tests..." -ForegroundColor Green

$features = @("roles", "locations", "users", "shifts", "assignments")
$videoFiles = @()

# Clean old videos
Write-Host "`nCleaning old videos..." -ForegroundColor Yellow
if (Test-Path "cypress/videos") {
    Get-ChildItem "cypress/videos" -Filter "*.feature.mp4" -ErrorAction SilentlyContinue | Remove-Item -Force
}

foreach ($feature in $features) {
    Write-Host "`nRunning $feature.feature test..." -ForegroundColor Yellow
    
    # Run Cypress without server check
    $env:CYPRESS_baseUrl = "http://localhost:3000"
    npx cypress run --spec "cypress/e2e/features/$feature.feature" --headless 2>&1 | Out-Null
    
    $videoPath = "cypress/videos/$feature.feature.mp4"
    if (Test-Path $videoPath) {
        $videoFiles += (Resolve-Path $videoPath).Path
        Write-Host "$feature.feature video created: $videoPath" -ForegroundColor Green
    } else {
        Write-Host "$videoPath not found (test may have failed)" -ForegroundColor Yellow
    }
}

Write-Host "`nAll tests completed. Found $($videoFiles.Count) videos." -ForegroundColor Green

# Merge videos with FFmpeg
if ($videoFiles.Count -gt 0) {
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
        
        Write-Host "`nMerging videos..." -ForegroundColor Yellow
        
        & ffmpeg -f concat -safe 0 -i $tempListFile -c copy $outputVideo -y 2>&1 | Out-Null
        
        if (Test-Path $outputVideo) {
            Write-Host "`nMerged video created: $outputVideo" -ForegroundColor Green
            $fileSize = (Get-Item $outputVideo).Length / 1MB
            Write-Host "  Video size: $([math]::Round($fileSize, 2)) MB" -ForegroundColor Green
        } else {
            Write-Host "`nVideo merge failed!" -ForegroundColor Red
        }
        
        if (Test-Path $tempListFile) {
            Remove-Item $tempListFile -Force
        }
    } else {
        Write-Host "`nFFmpeg not found! Please merge videos manually." -ForegroundColor Yellow
        $videoFiles | ForEach-Object { Write-Host "  $_" -ForegroundColor Cyan }
    }
} else {
    Write-Host "`nNo videos found to merge!" -ForegroundColor Red
    Write-Host "Please ensure Rails server is running: rails server" -ForegroundColor Yellow
}

Write-Host "`nDone!" -ForegroundColor Green
