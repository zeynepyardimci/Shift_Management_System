# Simple backend API test script

Write-Host "Testing Backend API Endpoints..." -ForegroundColor Cyan

$baseUrl = "http://localhost:3000/api"
$endpoints = @("roles", "locations", "users", "shifts", "assignments")

foreach ($endpoint in $endpoints) {
    Write-Host "`nTesting /api/$endpoint..." -ForegroundColor Yellow
    try {
        $response = Invoke-WebRequest -Uri "$baseUrl/$endpoint" -Method GET -TimeoutSec 3 -UseBasicParsing -ErrorAction Stop
        Write-Host "  Status: $($response.StatusCode)" -ForegroundColor Green
        $data = $response.Content | ConvertFrom-Json
        Write-Host "  Records: $($data.Count)" -ForegroundColor Green
    } catch {
        Write-Host "  Error: $($_.Exception.Message)" -ForegroundColor Red
    }
}

Write-Host "`nBackend API test completed!" -ForegroundColor Cyan

