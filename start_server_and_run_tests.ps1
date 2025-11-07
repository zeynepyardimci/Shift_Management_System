# Start Rails server and run tests

Write-Host "Starting Rails server and running tests..." -ForegroundColor Green

# Check if server is already running
try {
    $response = Invoke-WebRequest -Uri "http://localhost:3000/api/roles" -Method GET -TimeoutSec 2 -UseBasicParsing -ErrorAction Stop
    Write-Host "Server is already running!" -ForegroundColor Green
    $serverRunning = $true
} catch {
    Write-Host "Server is not running. Starting server..." -ForegroundColor Yellow
    $serverRunning = $false
    
    # Start Rails server in background
    $serverJob = Start-Job -ScriptBlock {
        Set-Location C:\VardiyaSistemi
        $env:BUNDLE_GEMFILE = "C:\VardiyaSistemi\Gemfile"
        bundle exec rails server
    }
    
    Write-Host "Waiting for server to start (this may take 30-60 seconds)..." -ForegroundColor Yellow
    
    # Wait for server to be ready
    $maxWait = 60
    $waited = 0
    $serverReady = $false
    
    while ($waited -lt $maxWait -and -not $serverReady) {
        Start-Sleep -Seconds 3
        $waited += 3
        
        try {
            $response = Invoke-WebRequest -Uri "http://localhost:3000/api/roles" -Method GET -TimeoutSec 2 -UseBasicParsing -ErrorAction Stop
            if ($response.StatusCode -eq 200) {
                Write-Host "Server is ready!" -ForegroundColor Green
                $serverReady = $true
            }
        } catch {
            if ($waited % 9 -eq 0) {
                Write-Host "Still waiting... ($waited seconds)" -ForegroundColor Yellow
            }
        }
    }
    
    if (-not $serverReady) {
        Write-Host "Server did not start in time. Please start it manually: rails server" -ForegroundColor Red
        Stop-Job $serverJob -ErrorAction SilentlyContinue
        Remove-Job $serverJob -ErrorAction SilentlyContinue
        exit 1
    }
}

# Run tests
Write-Host "`nRunning tests..." -ForegroundColor Green
.\run_tests_simple.ps1

# Stop server if we started it
if (-not $serverRunning -and $serverJob) {
    Write-Host "`nStopping server..." -ForegroundColor Yellow
    Stop-Job $serverJob -ErrorAction SilentlyContinue
    Remove-Job $serverJob -ErrorAction SilentlyContinue
}

Write-Host "`nAll done!" -ForegroundColor Green

