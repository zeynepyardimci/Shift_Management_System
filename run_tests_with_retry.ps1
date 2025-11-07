# Run tests with retry and server check

Write-Host "=== Cypress Test Runner ===" -ForegroundColor Cyan

# Check if server is running
Write-Host "`nChecking Rails server..." -ForegroundColor Yellow
$serverRunning = $false
try {
    $response = Invoke-WebRequest -Uri "http://localhost:3000/api/roles" -Method GET -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
    if ($response.StatusCode -eq 200) {
        Write-Host "Server is running!" -ForegroundColor Green
        $serverRunning = $true
    }
} catch {
    Write-Host "Server is not running." -ForegroundColor Red
    Write-Host "Please start Rails server in another terminal:" -ForegroundColor Yellow
    Write-Host "  rails server" -ForegroundColor White
    Write-Host "`nOr wait 30 seconds for automatic start attempt..." -ForegroundColor Yellow
    
    # Try to start server
    try {
        $job = Start-Job -ScriptBlock {
            Set-Location C:\VardiyaSistemi
            bundle exec rails server 2>&1
        }
        
        Write-Host "Waiting for server to start (30 seconds)..." -ForegroundColor Yellow
        Start-Sleep -Seconds 30
        
        # Check again
        try {
            $response = Invoke-WebRequest -Uri "http://localhost:3000/api/roles" -Method GET -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
            if ($response.StatusCode -eq 200) {
                Write-Host "Server started!" -ForegroundColor Green
                $serverRunning = $true
            }
        } catch {
            Write-Host "Server did not start automatically." -ForegroundColor Red
            Stop-Job $job -ErrorAction SilentlyContinue
            Remove-Job $job -ErrorAction SilentlyContinue
        }
    } catch {
        Write-Host "Could not start server automatically: $_" -ForegroundColor Red
    }
}

if (-not $serverRunning) {
    Write-Host "`nCannot proceed without server. Please start it manually and run again." -ForegroundColor Red
    exit 1
}

# Run tests
Write-Host "`n=== Running Tests ===" -ForegroundColor Cyan
.\run_tests_simple.ps1

Write-Host "`n=== Complete ===" -ForegroundColor Green

