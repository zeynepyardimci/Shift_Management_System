# Cypress Video Test Çalıştırma Rehberi

## Hızlı Başlangıç

### 1. Rails Server'ı Başlatın

**ÖNEMLİ:** Testler çalışmadan önce Rails server'ın çalışıyor olması gerekiyor!

Yeni bir terminal penceresi açın:
```bash
cd C:\VardiyaSistemi
rails server
```

Server başladığında şu mesajı göreceksiniz:
```
=> Booting Puma
=> Rails 8.0.3 application starting in development
* Listening on http://127.0.0.1:3000
```

### 2. Testleri Çalıştırın ve Videoları Oluşturun

**Başka bir terminal penceresi açın** (server'ı çalıştırdığınız pencereyi kapatmayın!):

```powershell
cd C:\VardiyaSistemi
.\run_tests_with_server_check.ps1
```

Veya server'ı otomatik başlatmak isterseniz:
```powershell
.\run_tests_with_server_check.ps1 -StartServer
```

### 3. Sonuçları Kontrol Edin

Testler tamamlandıktan sonra:

- **Ayrı Videolar:** `cypress/videos/` klasöründe
  - `roles.feature.mp4`
  - `locations.feature.mp4`
  - `users.feature.mp4`
  - `shifts.feature.mp4`
  - `assignments.feature.mp4`

- **Birleştirilmiş Video:** `cypress/videos/all_models_combined.mp4`

## Test Senaryoları

Her model için şu testler çalıştırılır:

### Roles (Roller)
- ✅ List all roles
- ✅ Create a new role
- ✅ Get a specific role
- ✅ Update a role
- ✅ Delete a role

### Locations (Lokasyonlar)
- ✅ List all locations
- ✅ Create a new location
- ✅ Get a specific location
- ✅ Update a location
- ✅ Delete a location

### Users (Kullanıcılar)
- ✅ List all users
- ✅ Create a new user
- ✅ Get a specific user
- ✅ Update a user
- ✅ Delete a user

### Shifts (Vardiyalar)
- ✅ List all shifts
- ✅ Create a new shift
- ✅ Get a specific shift
- ✅ Update a shift
- ✅ Delete a shift

### Assignments (Atamalar)
- ✅ List all assignments
- ✅ Create a new assignment
- ✅ Get a specific assignment
- ✅ Update an assignment
- ✅ Delete an assignment

## Çıktı Örnekleri

### Başarılı Test
```
[Roles] Running test...
  ✓ Test PASSED
  ✓ Video: cypress/videos/roles.feature.mp4
  ✓ Size: 2.45 MB
  ✓ Duration: 12.3s
```

### Test Sonuç Özeti
```
========================================
  TEST RESULTS SUMMARY
========================================
  ✓ Roles : PASSED
  ✓ Locations : PASSED
  ✓ Users : PASSED
  ✓ Shifts : PASSED
  ✓ Assignments : PASSED

  Total: 5 passed, 0 failed
```

## Sorun Giderme

### Server Çalışmıyor Hatası
```
ERROR: Rails server is not running!
Please start it manually:
  rails server
```

**Çözüm:** Yeni bir terminal açın ve `rails server` komutunu çalıştırın.

### Testler Başarısız Oluyor
- Server loglarını kontrol edin
- Database'in migrate edildiğinden emin olun: `rails db:migrate`
- API endpoint'lerinin çalıştığını kontrol edin: `http://localhost:3000/api/roles`

### Videolar Oluşmuyor
- Testlerin başarılı olduğundan emin olun
- `cypress/videos/` klasörünü kontrol edin
- Cypress loglarını inceleyin

### FFmpeg Bulunamadı (Video Birleştirme)
FFmpeg yüklü değilse videolar birleştirilmeyecek ama ayrı videolar oluşturulacak.

**FFmpeg Yükleme:**
- Windows: https://ffmpeg.org/download.html
- Chocolatey: `choco install ffmpeg`

## Komutlar

```powershell
# Server kontrolü ile test çalıştır
.\run_tests_with_server_check.ps1

# Server'ı otomatik başlat ve test çalıştır
.\run_tests_with_server_check.ps1 -StartServer

# Server kontrolünü atla (server çalışıyorsa)
.\run_tests_with_server_check.ps1 -SkipServerCheck
```

## Video Dosyaları

Her test için bir video dosyası oluşturulur:
- Format: MP4
- Konum: `cypress/videos/`
- İsim: `{model}.feature.mp4`

Tüm videolar birleştirilerek tek bir dosya oluşturulur:
- İsim: `all_models_combined.mp4`
- İçerik: Tüm model testlerinin sıralı birleşimi

---

**Not:** Server'ın çalışıyor olması zorunludur. Testler API endpoint'lerine bağlanır ve server olmadan çalışamaz.

