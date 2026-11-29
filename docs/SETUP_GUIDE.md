# SETUP_GUIDE.md — Environment Setup & Device Configuration

---

## Pre-Flight Checklist

### 1. Host OS & SDKs
- **Windows 10 Pro 64-bit:** ✓ (Confirmed)
- **Flutter 3.47.7:** ✓ (Confirmed at `F:\src\flutter`)
- **Dart 3.13.5:** ✓ (Confirmed)
- **Android SDK 36 + Studio:** ✓ (At `F:\Android\Sdk`)
- **git 2.49:** ✓ (Confirmed)
- **Java 23:** ✓ (Confirmed)
- **Node 22 + npm 10.8:** ✓ (Confirmed)

---

## 2. Android Setup

### Accept Android Licenses
```bash
flutter doctor --android-licenses
# Type 'y' and Enter for each prompt
```

### Add `adb` to PATH (Windows)
1. Right-click "This PC" → Properties → Advanced System Settings → Environment Variables
2. Edit `PATH` → Add: `F:\Android\Sdk\platform-tools`
3. Verify: `adb --version` in new terminal

### Create Emulator AVD (Optional, but Recommended)
```bash
# List available AVDs
emulator -list-avds

# Create a new one (e.g., Pixel 5 API 34)
avdmanager create avd -n pixel5-api34 -k "system-images;android-34;default;x86_64"

# Start emulator
emulator -avd pixel5-api34 -writable-system
```

---

## 3. Supabase Project Setup

### Create a Free Tier Project
1. Visit [supabase.com](https://supabase.com) → Sign up (free tier)
2. Create new project (name: `between-us-dev` or similar)
3. Wait for provisioning (~2 min)
4. Go to **Project Settings** → **API** → Copy:
   - **Project URL** (e.g., `https://xxxxxxxxxxx.supabase.co`)
   - **Anon Public Key** (service role not needed for Flutter client)

### Save to `.env`
```bash
SUPABASE_URL=https://xxxxxxxxxxx.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
```

### Create `.env.example` (for repo)
```
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your-anon-key-here
```

---

## 4. Firebase Setup (Day 8, but Set Up Now if Available)

### Create Spark Plan Project
1. Go to [console.firebase.google.com](https://console.firebase.google.com)
2. Create new project (name: `between-us-dev` or similar, free Spark plan)
3. Enable Realtime Database (for future; not used in core)
4. Go to **Project Settings** → **Service Accounts** → **Firebase Admin SDK**
5. Click "Generate New Private Key" → download `serviceAccountKey.json`
6. **Store in Supabase Secrets (Day 8), never in repo**

---

## 5. GitHub Private Repo (Optional Pre-Day 1, Required by Day 1)

### Create Repository
1. Go to [github.com/new](https://github.com/new)
2. Repository name: `between-us` (or similar)
3. Private: ✓ checked
4. No README/license yet (we'll initialize locally)

### Link Local Repo
```bash
cd F:\dev\us
git init
git remote add origin https://github.com/YOUR_USERNAME/between-us.git
git add .
git commit -m "Initial: environment setup and documentation"
git branch -M main
git push -u origin main
```

---

## 6. iOS Setup (Day 10, but Gather Credentials Now)

### Credentials Needed
- **Apple ID** (free tier OK; full access needed)
- **Codemagic Account** (free tier builds Unsigned IPA)
- **SideStore or AltStore** (free sideloading tools for free Apple ID)

### Codemagic Configuration (Day 10)
1. Sign up at [codemagic.io](https://codemagic.io) (free tier)
2. Connect GitHub repo
3. Create workflow for iOS builds (Unsigned IPA for free tier)
4. Document exact steps in `docs/SETUP_GUIDE.md` (Day 10)

### SideStore / AltStore (Day 10)
- **SideStore:** PC/Windows client for sideloading iOS apps
- **AltStore:** Alternative; also supports free Apple ID

---

## 7. Environment Variables for Flutter

### .env File Structure
```
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
# Firebase Service Account JSON (Day 8, in Supabase Secrets only)
# Do NOT add Firebase key to .env here
```

### Usage in Flutter
```bash
# Dev/Run
flutter run --dart-define-from-file=.env

# Build APK
flutter build apk --dart-define-from-file=.env

# Build IPA (Day 10)
flutter build ios --dart-define-from-file=.env
```

---

## 8. Secrets Audit Checklist

Before every git commit:
- [ ] `.env` NOT in `git status` (should be in .gitignore)
- [ ] No `*.jks` or `*.keystore` files in `git status`
- [ ] No `*.p8` files in `git status`
- [ ] No `service-account*.json` in `git status`
- [ ] No `secrets/` directory in `git status`
- [ ] No character art source files in `git status`

**Command:**
```bash
git status | grep -E "\.env|\.jks|\.p8|service-account|secrets/"
# Should return nothing
```

---

## 9. Project Directory Structure After Init

```
F:\dev\us\
├── CLAUDE.md
├── AGENTS.md
├── docs/
│   ├── PRD.md
│   ├── PLAN_10_DAYS.md
│   ├── ARCHITECTURE.md
│   ├── CONTRACTS.md
│   ├── art/
│   │   └── ART_PROMPTS.md
│   ├── SETUP_GUIDE.md ← You are here
│   ├── DECISIONS.md
├── progress/
│   ├── STATUS.md
│   ├── day-01.md (created on Day 1)
│   ├── HANDOFF.md
│   └── reports/ (QA reports)
├── .claude/
│   ├── agents/
│   │   ├── backend.md
│   │   ├── flutter.md
│   │   ├── native_widgets.md
│   │   └── qa.md
│   └── settings.json
├── .env (in .gitignore, never committed)
├── .env.example (in repo)
├── .gitignore
├── [Flutter project files — added Day 1]
└── supabase/ (migrations, functions — added Day 1)
```

---

## 10. Zero-Cost Verification

### Before Each Day, Verify:
- [ ] No paid tier in use (Supabase Free, Firebase Spark)
- [ ] Android builds to APK directly (no Play Store)
- [ ] iOS: Unsigned IPA + free Apple ID (no paid developer account)
- [ ] All credentials stored securely (Supabase Secrets, .env in .gitignore)

---

## 11. Git Workflow

### Daily Checkpoint
```bash
cd F:\dev\us
git add .
git commit -m "day-NN: <summary>"
git tag day-NN-done
git push origin main --tags
```

### No Force Push
- Avoid `git push --force`
- Use new commits for fixes, not amended history

---

## 12. Device Testing (Real Devices Preferred)

### Android
```bash
# Connect device via USB + USB debugging enabled
adb devices  # Should list device

# Run on device
flutter run --dart-define-from-file=.env

# Or direct APK install
flutter build apk --dart-define-from-file=.env
adb install build/app/outputs/flutter-apk/app-release.apk
```

### iOS
- Requires Mac or Codemagic (Day 10)
- Unsigned IPA + SideStore/AltStore for free Apple ID
- Testing: physical iPhone only (simulator may not support all features like WidgetKit + App Groups)

---

## Troubleshooting

| Issue | Solution |
|---|---|
| `flutter doctor` shows `!` for Android | Accept licenses: `flutter doctor --android-licenses` |
| `adb` command not found | Add `F:\Android\Sdk\platform-tools` to PATH; restart terminal |
| Supabase connection fails | Verify `.env` has correct URL + key; check network; restart app |
| iOS build fails | Requires Mac or Codemagic; mark as "unverified on Windows" |
| Firebase not set up | Day 8 task; in the meantime, use In-App Notifications only |

---

**Last Updated:** Pre-Day 1  
**Next Step:** Day 1 — `flutter create` and Database Schema Migration
