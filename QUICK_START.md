# Hızlı Başlangıç - Cypress Testleri ve Video Birleştirme

## Önemli Not

**Rails server çalışıyor olmalı!** Testler çalışmadan önce server'ı başlatın.

## Adımlar

### 1. Rails Server'ı Başlatın

Yeni bir terminal penceresi açın ve:

```bash
cd C:\VardiyaSistemi
rails server
```

veya

```bash
bundle exec rails server
```

Server'ın `http://localhost:3000` adresinde çalıştığından emin olun.

### 2. Testleri Çalıştırın ve Videoları Birleştirin

Server çalışırken, başka bir terminal'de:

```powershell
cd C:\VardiyaSistemi
.\run_tests_simple.ps1
```

Bu script:
- Her model için testleri çalıştırır (roles, locations, users, shifts, assignments)
- Her test için video kaydeder
- FFmpeg ile tüm videoları birleştirir

### 3. Sonuçları Kontrol Edin

- **Ayrı videolar:** `cypress/videos/{model}.feature.mp4`
- **Birleştirilmiş video:** `cypress/videos/all_models_combined.mp4`

## FFmpeg Yüklü Değilse

Eğer FFmpeg yüklü değilse:
1. FFmpeg'i yükleyin: https://ffmpeg.org/download.html
2. Veya videoları manuel olarak birleştirin (aşağıya bakın)

## Manuel Video Birleştirme

1. `cypress/videos/` klasöründe `video_list.txt` dosyası oluşturun:
   ```
   file 'roles.feature.mp4'
   file 'locations.feature.mp4'
   file 'users.feature.mp4'
   file 'shifts.feature.mp4'
   file 'assignments.feature.mp4'
   ```

2. FFmpeg ile birleştirin:
   ```bash
   cd cypress/videos
   ffmpeg -f concat -safe 0 -i video_list.txt -c copy all_models_combined.mp4
   ```

## Sorun Giderme

### Server çalışmıyor
- Rails server'ın çalıştığından emin olun
- `http://localhost:3000/api/roles` adresine browser'dan erişmeyi deneyin
- Server loglarını kontrol edin

### Testler başarısız oluyor
- Server loglarını kontrol edin
- Database'in migrate edildiğinden emin olun: `rails db:migrate`
- API endpoint'lerinin çalıştığını kontrol edin

### Videolar oluşmuyor
- Testlerin başarılı olduğundan emin olun
- `cypress/videos/` klasörünü kontrol edin
- Cypress loglarını kontrol edin

## Hızlı Komutlar

```powershell
# Sadece testleri çalıştır (server kontrolü olmadan)
.\run_tests_simple.ps1

# Server'ı başlat ve testleri çalıştır (deneme)
.\start_server_and_run_tests.ps1
```

