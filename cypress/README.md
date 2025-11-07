How to run Cypress tests and where to find videos

Quick steps (PowerShell):

1. Install node dependencies (already done if you ran this once):

```powershell
cd C:\VardiyaSistemi
npm install
```

2. Start the Rails server (in a separate terminal) so tests that hit the app succeed:

```powershell
cd C:\VardiyaSistemi
# if using bundler
bundle install
bundle exec rails server -p 3000
# or if your repo has binstub
bin\rails server -p 3000
```

3. Run Cypress headless (produces videos and screenshots):

```powershell
cd C:\VardiyaSistemi
npm run cypress:run
```

Where outputs are saved:

- Videos: `cypress/videos/` (one .mp4 per spec)
- Screenshots on failure: `cypress/screenshots/`

Notes and troubleshooting:

- If you want `.feature` (Cucumber) specs to run, install the cucumber preprocessor and esbuild preprocessor packages (project currently doesn't include them).
- If you prefer to run interactively for debugging: `npm run cypress:open`.

If you'd like, I can:

- Re-run the suite after you start the Rails server.
- Install and wire up the cucumber preprocessor so `.feature` files run here.
- Expand model tests to cover UI CRUD flows (create/edit/delete) instead of simple smoke checks.
