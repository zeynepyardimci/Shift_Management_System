# Cypress Test Çalıştırma Talimatları

## Ön Gereksinimler

1. **Rails Server'ı Başlatın:**
   ```bash
   rails server
   ```
   Server'ın `http://localhost:3000` adresinde çalıştığından emin olun.

2. **Bağımlılıkları Yükleyin:**
   ```bash
   bundle install
   npm install
   ```

## Testleri Çalıştırma

### Tüm Feature Testlerini Çalıştır ve Videoları Birleştir

```bash
npm run cypress:test:all
```

veya PowerShell ile:

```powershell
.\run_tests_and_merge_videos.ps1
```

Bu script:
1. Rails server'ın çalışıp çalışmadığını kontrol eder
2. Her model için testleri çalıştırır (roles, locations, users, shifts, assignments)
3. Her test için video kaydeder
4. FFmpeg kullanarak tüm videoları birleştirir

### Tekil Test Çalıştırma

Belirli bir feature'ı test etmek için:

```bash
npx cypress run --spec "cypress/e2e/features/roles.feature"
```

### Cypress UI ile Test

```bash
npm run cypress:open
```

## Video Birleştirme

Eğer FFmpeg yüklü değilse, videoları manuel olarak birleştirebilirsiniz:

1. `cypress/videos/` klasöründe tüm `.feature.mp4` dosyalarını bulun
2. Bir `video_list.txt` dosyası oluşturun:
   ```
   file 'roles.feature.mp4'
   file 'locations.feature.mp4'
   file 'users.feature.mp4'
   file 'shifts.feature.mp4'
   file 'assignments.feature.mp4'
   ```
3. FFmpeg ile birleştirin:
   ```bash
   ffmpeg -f concat -safe 0 -i video_list.txt -c copy all_models_combined.mp4
   ```

## Çıktılar

- **Videolar:** `cypress/videos/` klasöründe
- **Birleştirilmiş Video:** `cypress/videos/all_models_combined.mp4`
- **Screenshots (hata durumunda):** `cypress/screenshots/` klasöründe

## Sorun Giderme

### Server çalışmıyor hatası
- Rails server'ın çalıştığından emin olun: `rails server`
- Server'ın 3000 portunda dinlediğini kontrol edin

### FFmpeg bulunamadı
- FFmpeg'i yükleyin: https://ffmpeg.org/download.html
- Veya videoları manuel olarak birleştirin (yukarıdaki talimatlara bakın)

### Testler başarısız oluyor
- Rails server loglarını kontrol edin
- API endpoint'lerinin doğru çalıştığından emin olun
- Database'in migrate edildiğinden emin olun: `rails db:migrate`

