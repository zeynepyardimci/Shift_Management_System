# Cypress Cucumber Test Setup

Bu proje, 5 model (Roles, Locations, Users, Shifts, Assignments) için Cucumber senaryoları içermektedir.

## Kurulum

1. Backend bağımlılıklarını yükleyin:
```bash
bundle install
```

2. Frontend bağımlılıklarını yükleyin:
```bash
cd shiftflow-ui-main
npm install
cd ..
```

3. Cypress bağımlılıklarını yükleyin (zaten yüklü):
```bash
npm install
```

## Test Çalıştırma

### Backend'i Başlatın

```bash
rails server
```

Backend `http://localhost:3000` adresinde çalışmalı.

### Testleri Çalıştırma

Cypress UI'yi açmak için:
```bash
npm run cypress:open
```

Veya headless modda çalıştırmak için:
```bash
npm run cypress:run
```

### Belirli Feature Dosyalarını Test Etme

Tüm feature dosyalarını test etmek için:
```bash
npx cypress run --spec "cypress/e2e/features/**/*.feature"
```

Sadece belirli bir model için:
```bash
npx cypress run --spec "cypress/e2e/features/roles.feature"
```

## Feature Dosyaları

- `cypress/e2e/features/roles.feature` - Roles CRUD işlemleri
- `cypress/e2e/features/locations.feature` - Locations CRUD işlemleri
- `cypress/e2e/features/users.feature` - Users CRUD işlemleri
- `cypress/e2e/features/shifts.feature` - Shifts CRUD işlemleri
- `cypress/e2e/features/assignments.feature` - Assignments CRUD işlemleri

## API Endpoints

Tüm API endpoint'leri `/api` namespace'i altında:
- `GET /api/roles` - Tüm rolleri listele
- `POST /api/roles` - Yeni rol oluştur
- `GET /api/roles/:id` - Rol detayı
- `PATCH /api/roles/:id` - Rol güncelle
- `DELETE /api/roles/:id` - Rol sil

Aynı pattern diğer modeller için de geçerlidir (locations, users, shifts, assignments).

## Frontend Bağlantısı

Frontend, backend API'sine `http://localhost:3000/api` adresinden bağlanır.
API_BASE_URL environment variable'ı ile özelleştirilebilir.

Frontend'i build etmek için:
```bash
npm run build:frontend
```

Bu komut frontend'i `public` klasörüne build eder ve Rails tarafından serve edilir.

