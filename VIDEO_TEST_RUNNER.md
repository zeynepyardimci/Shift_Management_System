# Cypress Video Test Runner - Her Model İçin Video

## 🎯 Amaç
Her model (Roles, Locations, Users, Shifts, Assignments) için Cypress testlerini çalıştırıp video kaydetmek.

## ⚠️ ÖNEMLİ: Rails Server Gereklidir!

Testler çalışmadan önce Rails server'ın çalışıyor olması **ZORUNLUDUR**.

## 🚀 Hızlı Başlangıç

### Adım 1: Rails Server'ı Başlatın

**Yeni bir PowerShell/Terminal penceresi açın:**

```powershell
cd C:\VardiyaSistemi
rails server
```

Server başladığında şu mesajı göreceksiniz:
```
=> Booting Puma
* Listening on http://127.0.0.1:3000
```

**Bu pencereyi açık bırakın!**

### Adım 2: Testleri Çalıştırın

**Başka bir PowerShell/Terminal penceresi açın:**

```powershell
cd C:\VardiyaSistemi
.\run_tests_with_server_check.ps1
```

## 📹 Oluşturulacak Videolar

Testler başarılı olduğunda şu videolar oluşturulacak:

1. **roles.feature.mp4** - Roles model testleri
2. **locations.feature.mp4** - Locations model testleri
3. **users.feature.mp4** - Users model testleri
4. **shifts.feature.mp4** - Shifts model testleri
5. **assignments.feature.mp4** - Assignments model testleri
6. **all_models_combined.mp4** - Tüm videoların birleşimi

## 📁 Video Konumu

Tüm videolar şu klasörde oluşturulur:
```
cypress/videos/
```

## ✅ Test Senaryoları

Her model için 5 test senaryosu çalıştırılır:

### Roles
- List all roles
- Create a new role
- Get a specific role
- Update a role
- Delete a role

### Locations
- List all locations
- Create a new location
- Get a specific location
- Update a location
- Delete a location

### Users
- List all users
- Create a new user
- Get a specific user
- Update a user
- Delete a user

### Shifts
- List all shifts
- Create a new shift
- Get a specific shift
- Update a shift
- Delete a shift

### Assignments
- List all assignments
- Create a new assignment
- Get a specific assignment
- Update an assignment
- Delete an assignment

## 🔧 Komutlar

```powershell
# Normal çalıştırma (server kontrolü ile)
.\run_tests_with_server_check.ps1

# Server'ı otomatik başlat ve test çalıştır
.\run_tests_with_server_check.ps1 -StartServer

# Server kontrolünü atla
.\run_tests_with_server_check.ps1 -SkipServerCheck
```

## 📊 Çıktı Örneği

```
========================================
  CYPRESS VIDEO RECORDER
========================================

Step 1: Server Management
  Server is running!

Step 2: Preparing videos directory...
  Old videos cleaned

Step 3: Running tests for each model...

  [Roles] Running test...
    ✓ Test PASSED
    ✓ Video: cypress/videos/roles.feature.mp4
    ✓ Size: 2.45 MB
    ✓ Duration: 12.3s

  [Locations] Running test...
    ✓ Test PASSED
    ...

========================================
  TEST RESULTS SUMMARY
========================================
  ✓ Roles : PASSED
  ✓ Locations : PASSED
  ✓ Users : PASSED
  ✓ Shifts : PASSED
  ✓ Assignments : PASSED

  Total: 5 passed, 0 failed

Step 4: Merging videos...
  ✓ Merged video created: cypress/videos/all_models_combined.mp4
  ✓ Total size: 12.34 MB

========================================
  COMPLETE
========================================
```

## 🐛 Sorun Giderme

### Server Çalışmıyor
```
ERROR: Rails server is not running!
```

**Çözüm:**
1. Yeni bir terminal açın
2. `rails server` komutunu çalıştırın
3. Server başladıktan sonra test script'ini çalıştırın

### Testler Başarısız Oluyor
- Server loglarını kontrol edin
- Database'in migrate edildiğinden emin olun: `rails db:migrate`
- API endpoint'lerini test edin: `http://localhost:3000/api/roles`

### Videolar Oluşmuyor
- Testlerin başarılı olduğundan emin olun
- `cypress/videos/` klasörünü kontrol edin
- Cypress loglarını inceleyin

## 📝 Notlar

- Her test için ayrı video dosyası oluşturulur
- Videolar MP4 formatındadır
- FFmpeg yüklüyse videolar otomatik birleştirilir
- Test başarısız olursa video oluşturulmaz

---

**Hazır!** Server'ı başlattıktan sonra testleri çalıştırın ve videoları oluşturun! 🎬

