# Cypress Testleri ve Video Birleştirme - Final Talimatlar

## ⚠️ ÖNEMLİ: Rails Server Çalışıyor Olmalı!

Testleri çalıştırmadan önce Rails server'ı başlatmanız **ZORUNLUDUR**.

## Hızlı Başlangıç

### 1. Rails Server'ı Başlatın

**Yeni bir PowerShell/Terminal penceresi açın** ve şu komutu çalıştırın:

```powershell
cd C:\VardiyaSistemi
rails server
```

veya

```powershell
bundle exec rails server
```

Server başladığında şu mesajı göreceksiniz:
```
=> Booting Puma
=> Rails 8.0.3 application starting in development
=> Run `bin/rails server --help` for more startup options
Puma starting in single mode...
* Listening on http://127.0.0.1:3000
```

### 2. Server'ın Çalıştığını Doğrulayın

Browser'da şu adresi açın:
```
http://localhost:3000/api/roles
```

200 OK yanıtı veya JSON verisi görmelisiniz.

### 3. Testleri Çalıştırın ve Videoları Birleştirin

**Başka bir PowerShell/Terminal penceresi açın** (server'ı çalıştırdığınız pencereyi kapatmayın!) ve:

```powershell
cd C:\VardiyaSistemi
.\run_tests_simple.ps1
```

Bu script:
- ✅ Her model için testleri çalıştırır (roles, locations, users, shifts, assignments)
- ✅ Her test için video kaydeder
- ✅ FFmpeg ile tüm videoları birleştirir
- ✅ Sonuç: `cypress/videos/all_models_combined.mp4`

## Çıktılar

- **Ayrı videolar:** 
  - `cypress/videos/roles.feature.mp4`
  - `cypress/videos/locations.feature.mp4`
  - `cypress/videos/users.feature.mp4`
  - `cypress/videos/shifts.feature.mp4`
  - `cypress/videos/assignments.feature.mp4`

- **Birleştirilmiş video:** 
  - `cypress/videos/all_models_combined.mp4`

## FFmpeg Gereksinimi

Video birleştirme için FFmpeg yüklü olmalıdır.

**FFmpeg yüklü değilse:**
1. İndirin: https://ffmpeg.org/download.html
2. Veya videoları manuel olarak birleştirin (aşağıya bakın)

## Manuel Video Birleştirme (FFmpeg olmadan)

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

### Server çalışmıyor hatası
- Rails server'ın çalıştığından emin olun
- Server loglarını kontrol edin
- `http://localhost:3000/api/roles` adresine browser'dan erişmeyi deneyin

### Testler başarısız oluyor
- Server loglarını kontrol edin
- Database'in migrate edildiğinden emin olun: `rails db:migrate`
- API endpoint'lerinin çalıştığını kontrol edin

### Videolar oluşmuyor
- Testlerin başarılı olduğundan emin olun
- `cypress/videos/` klasörünü kontrol edin
- Cypress loglarını kontrol edin

### Sqlite3 hatası
Eğer sqlite3 gem'i ile ilgili hata alıyorsanız:
```bash
bundle install
```

## Test Senaryoları

Her model için şu testler çalıştırılır:

1. **Roles** - CRUD işlemleri
2. **Locations** - CRUD işlemleri  
3. **Users** - CRUD işlemleri
4. **Shifts** - CRUD işlemleri
5. **Assignments** - CRUD işlemleri

Her test için video kaydedilir ve sonunda tüm videolar birleştirilir.

## Özet Komutlar

```powershell
# Terminal 1: Server'ı başlat
cd C:\VardiyaSistemi
rails server

# Terminal 2: Testleri çalıştır
cd C:\VardiyaSistemi
.\run_tests_simple.ps1
```

---

**Hazır!** Server'ı başlattıktan sonra testleri çalıştırabilirsiniz! 🚀

