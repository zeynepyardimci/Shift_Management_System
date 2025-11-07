# Fixed server startup script that handles sqlite3 issues

Write-Host "Starting Rails Server..." -ForegroundColor Cyan

# Set environment variables to help with sqlite3
$env:RUBYOPT = "-W0"
$env:RAILS_ENV = "development"

# Start server in a new window so we can see errors
Start-Process powershell -ArgumentList "-NoExit", "-Command", "cd C:\VardiyaSistemi; `$env:RUBYOPT='-W0'; bundle exec rails server" -WindowStyle Normal

Write-Host "Server starting in new window..." -ForegroundColor Green
Write-Host "Please check the window for any errors." -ForegroundColor Yellow
Write-Host "Waiting 30 seconds for server to start..." -ForegroundColor Yellow

Start-Sleep -Seconds 30

# Test server
$attempts = 0
$maxAttempts = 15
$ready = $false

while ($attempts -lt $maxAttempts -and -not $ready) {
    $attempts++
    try {
        $response = Invoke-WebRequest -Uri "http://localhost:3000/api/roles" -Method GET -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
        if ($response.StatusCode -eq 200) {
            Write-Host "Server is ready!" -ForegroundColor Green
            $ready = $true
        }
    } catch {
        if ($attempts % 3 -eq 0) {
            Write-Host "Waiting for server... ($attempts/$maxAttempts)" -ForegroundColor Yellow
        }
        Start-Sleep -Seconds 3
    }
}

if ($ready) {
    Write-Host "`nBackend is ready for testing!" -ForegroundColor Green
} else {
    Write-Host "`nServer may not be ready. Check the server window for errors." -ForegroundColor Red
}

