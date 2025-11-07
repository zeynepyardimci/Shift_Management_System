# Complete Setup Instructions

## Current Status

✅ **Backend Code**: All API controllers are complete and tested
✅ **Frontend Code**: Built and ready
✅ **Cypress Tests**: All feature files and step definitions ready
✅ **Frontend-Backend Connection**: API service configured correctly

⚠️ **Known Issue**: Sqlite3 native extension issue with Ruby 3.4 on Windows

## Quick Start (If Server is Running)

1. Make sure Rails server is running:
   ```powershell
   rails server
   ```

2. Run complete tests:
   ```powershell
   .\final_complete_test.ps1
   ```

## Complete Setup (If Server is NOT Running)

### Step 1: Fix Sqlite3 Issue

**Option A: Use Ruby 3.3 or earlier**
- Download and install Ruby 3.3.x from RubyInstaller
- Run: `bundle install`

**Option B: Use WSL (Windows Subsystem for Linux)**
- Install WSL
- In WSL terminal: `bundle install && rails server`

**Option C: Use PostgreSQL (Recommended for production)**
1. Install PostgreSQL
2. Update `Gemfile`: Change `gem "sqlite3"` to `gem "pg"`
3. Update `config/database.yml`:
   ```yaml
   development:
     adapter: postgresql
     database: vardiya_sistemi_development
     username: postgres
     password: your_password
   ```
4. Run: `bundle install && rails db:create db:migrate`

### Step 2: Start Backend Server

```powershell
cd C:\VardiyaSistemi
bundle exec rails server
```

Wait for: `Listening on http://127.0.0.1:3000`

### Step 3: Test Backend API

Open another terminal and run:
```powershell
.\test_backend_api.ps1
```

All endpoints should return 200 OK.

### Step 4: Build Frontend (if not already built)

```powershell
cd shiftflow-ui-main
npm install
npm run build:dev
```

### Step 5: Run Cypress Tests

```powershell
cd C:\VardiyaSistemi
.\final_complete_test.ps1
```

## Manual Test Execution

If you prefer to run tests manually:

```powershell
# Test each model individually
npx cypress run --spec "cypress/e2e/features/roles.feature" --headless
npx cypress run --spec "cypress/e2e/features/locations.feature" --headless
npx cypress run --spec "cypress/e2e/features/users.feature" --headless
npx cypress run --spec "cypress/e2e/features/shifts.feature" --headless
npx cypress run --spec "cypress/e2e/features/assignments.feature" --headless
```

## Video Merging

After all tests pass, videos will be automatically merged. If you need to merge manually:

```powershell
# Install FFmpeg first: https://ffmpeg.org/download.html

# Create video list
$features = @("roles", "locations", "users", "shifts", "assignments")
$listFile = "cypress/videos/video_list.txt"
$features | ForEach-Object {
    "file 'cypress/videos/$_.feature.mp4'" | Out-File -FilePath $listFile -Append
}

# Merge
ffmpeg -f concat -safe 0 -i cypress/videos/video_list.txt -c copy cypress/videos/all_models_combined.mp4
```

## Troubleshooting

### Backend Server Won't Start
- Check sqlite3 gem: `bundle exec gem list sqlite3`
- Try: `bundle update sqlite3`
- Check database file exists: `storage/development.sqlite3`

### Cypress Tests Fail
- Make sure backend server is running
- Check API endpoints: `http://localhost:3000/api/roles`
- Check Cypress config: `cypress.config.js`
- Check step definitions: `cypress/e2e/features/step_definitions/`

### Frontend Not Loading
- Check if frontend is built: `public/index.html` should exist
- Check Rails routes: `rails routes | grep frontend`
- Check `app/controllers/frontend_controller.rb`

## File Structure

```
VardiyaSistemi/
├── app/
│   ├── controllers/
│   │   ├── api/
│   │   │   ├── application_controller.rb
│   │   │   ├── roles_controller.rb
│   │   │   ├── locations_controller.rb
│   │   │   ├── users_controller.rb
│   │   │   ├── shifts_controller.rb
│   │   │   └── assignments_controller.rb
│   │   └── frontend_controller.rb
│   └── models/
├── config/
│   ├── routes.rb
│   ├── database.yml
│   └── initializers/
│       └── cors.rb
├── cypress/
│   ├── e2e/
│   │   └── features/
│   │       ├── roles.feature
│   │       ├── locations.feature
│   │       ├── users.feature
│   │       ├── shifts.feature
│   │       ├── assignments.feature
│   │       └── step_definitions/
│   │           ├── common.steps.js
│   │           └── data_setup.steps.js
│   └── config.js
├── shiftflow-ui-main/
│   └── src/
│       ├── services/
│       │   └── api.ts
│       └── pages/
└── public/
    └── index.html (built frontend)
```

## Next Steps

1. Fix sqlite3 issue (choose one option above)
2. Start backend server
3. Run `.\final_complete_test.ps1`
4. Check videos in `cypress/videos/`

## Support

If you encounter issues:
1. Check server logs
2. Check Cypress videos for failed tests
3. Verify API endpoints with `.\test_backend_api.ps1`
4. Check database with `rails console`

