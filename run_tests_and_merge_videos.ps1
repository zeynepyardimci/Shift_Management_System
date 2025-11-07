# Cypress testlerini çalıştır ve videoları birleştir

Write-Host "Cypress testlerini çalıştırıyor..." -ForegroundColor Green

# Server kontrolü yap
Write-Host "`nRails server kontrolü yapılıyor..." -ForegroundColor Yellow
try {
    $response = Invoke-WebRequest -Uri "http://localhost:3000/api/roles" -Method GET -TimeoutSec 5 -UseBasicParsing -ErrorAction Stop
    Write-Host "Rails server çalışıyor!" -ForegroundColor Green
} catch {
    Write-Host "Rails server çalışmıyor! Lütfen önce 'rails server' komutu ile server'ı başlatın." -ForegroundColor Red
    Write-Host "Testler çalıştırılmayacak." -ForegroundColor Red
    exit 1
}

# Testleri çalıştır ve video kaydet
$features = @("roles", "locations", "users", "shifts", "assignments")
$videoFiles = @()

# Eski videoları temizle
Write-Host "`nEski videolar temizleniyor..." -ForegroundColor Yellow
if (Test-Path "cypress/videos") {
    Get-ChildItem "cypress/videos" -Filter "*.feature.mp4" | Remove-Item -Force
}

foreach ($feature in $features) {
    Write-Host "`n$feature.feature testini çalıştırıyor..." -ForegroundColor Yellow
    $exitCode = 0
    try {
        npx cypress run --spec "cypress/e2e/features/$feature.feature" --headless 2>&1 | Out-Null
        $exitCode = $LASTEXITCODE
    } catch {
        Write-Host "Test çalıştırma hatası: $_" -ForegroundColor Red
        $exitCode = 1
    }
    
    $videoPath = "cypress/videos/$feature.feature.mp4"
    if (Test-Path $videoPath) {
        $videoFiles += (Resolve-Path $videoPath).Path
        Write-Host "$feature.feature video oluşturuldu: $videoPath" -ForegroundColor Green
    } else {
        Write-Host "$videoPath bulunamadı!" -ForegroundColor Red
    }
}

Write-Host "`nTüm testler tamamlandı. $($videoFiles.Count) video bulundu." -ForegroundColor Green

# FFmpeg ile videoları birleştir
if ($videoFiles.Count -gt 0) {
    # FFmpeg'in yüklü olup olmadığını kontrol et
    $ffmpegPath = Get-Command ffmpeg -ErrorAction SilentlyContinue
    
    if ($ffmpegPath) {
        $outputVideo = "cypress/videos/all_models_combined.mp4"
        $tempListFile = "cypress/videos/video_list.txt"
        
        # Eski birleştirilmiş videoyu sil
        if (Test-Path $outputVideo) {
            Remove-Item $outputVideo -Force
        }
        
        # Video listesi oluştur
        $videoFiles | ForEach-Object {
            $normalizedPath = $_.Replace('\', '/').Replace('C:', '')
            "file '$normalizedPath'" | Out-File -FilePath $tempListFile -Append -Encoding utf8
        }
        
        Write-Host "`nVideoları birleştiriyor..." -ForegroundColor Yellow
        
        # Videoları birleştir
        $ffmpegArgs = "-f", "concat", "-safe", "0", "-i", $tempListFile, "-c", "copy", $outputVideo
        & ffmpeg $ffmpegArgs 2>&1 | Out-Null
        
        if (Test-Path $outputVideo) {
            Write-Host "`nBirleştirilmiş video oluşturuldu: $outputVideo" -ForegroundColor Green
            $fileSize = (Get-Item $outputVideo).Length / 1MB
            Write-Host "Video boyutu: $([math]::Round($fileSize, 2)) MB" -ForegroundColor Green
        } else {
            Write-Host "`nVideo birleştirme başarısız oldu!" -ForegroundColor Red
        }
        
        # Geçici dosyayı sil
        if (Test-Path $tempListFile) {
            Remove-Item $tempListFile -Force
        }
    } else {
        Write-Host "`nFFmpeg bulunamadı! Videoları birleştirmek için FFmpeg yükleyin." -ForegroundColor Yellow
        Write-Host "Videolar şu konumlarda:" -ForegroundColor Yellow
        $videoFiles | ForEach-Object { Write-Host "  $_" -ForegroundColor Cyan }
        Write-Host "`nFFmpeg ile birleştirmek için:" -ForegroundColor Yellow
        Write-Host "ffmpeg -f concat -safe 0 -i video_list.txt -c copy all_models_combined.mp4" -ForegroundColor Cyan
    }
} else {
    Write-Host "`nBirleştirilecek video bulunamadı!" -ForegroundColor Red
}

Write-Host "`nTamamlandı!" -ForegroundColor Green
