# Sqlite3 Fix Solution

## Problem
Ruby 3.4 ile sqlite3 native extension uyumsuzluğu var. Windows'ta bu yaygın bir sorun.

## Solution 1: Use Ruby 3.3 or earlier
```powershell
# Install Ruby 3.3.x using RubyInstaller
# Then: bundle install
```

## Solution 2: Use pre-compiled sqlite3
```powershell
gem uninstall sqlite3 -aIx
gem install sqlite3 --platform=ruby -- --with-sqlite3-dir="C:/path/to/sqlite3"
```

## Solution 3: Use WSL (Windows Subsystem for Linux)
```bash
# In WSL
bundle install
rails server
```

## Solution 4: Temporary workaround - Use PostgreSQL
1. Install PostgreSQL
2. Update Gemfile: `gem "pg"` instead of `gem "sqlite3"`
3. Update database.yml
4. `bundle install`
5. `rails db:create db:migrate`

## Quick Test
After fixing, test with:
```powershell
rails console
Role.count  # Should work without errors
```

