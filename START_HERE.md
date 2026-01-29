# 📱 Get the App on Your Phone - Choose Your Method

## 🚀 Two Options Available

Choose the method that works best for you:

---

## ⚡ Option 1: GitHub Actions (NO Flutter Installation)

**Best for:** Quick start, no local setup needed

**Time:** 5 minutes setup + 7 minutes build

**Steps:**
1. Push code to GitHub
2. GitHub builds APK automatically in the cloud
3. Download APK from GitHub Actions
4. Install on phone

📖 **Full guide:** See `GITHUB_SETUP.md`

✅ **Pros:**
- No Flutter installation required
- No disk space used on your PC
- Automatic builds on every code change
- Easy sharing via GitHub

❌ **Cons:**
- Requires GitHub account (free)
- Need internet to download APK
- Build takes 5-7 minutes

---

## 💻 Option 2: Local Flutter Install

**Best for:** Faster builds, offline work, more control

**Time:** 15-25 minutes setup (one-time) + 2-10 minutes per build

**Steps:**
1. Download and install Flutter SDK
2. Add Flutter to Windows PATH
3. Build APK locally
4. Install on phone

📖 **Full guide:** See `FLUTTER_INSTALL.md`

✅ **Pros:**
- Faster builds after first time (1-2 min)
- Works offline (after initial setup)
- Can run app directly on connected phone
- Full development environment

❌ **Cons:**
- Uses 2-5 GB disk space
- Initial setup takes time
- Need to manage Flutter updates

---

## 🎯 Quick Decision Guide

**Choose GitHub Actions if:**
- ✓ You just want to try the app
- ✓ Don't plan to modify code often
- ✓ Want zero local installation
- ✓ Have stable internet connection

**Choose Local Flutter if:**
- ✓ You'll modify code frequently
- ✓ Want fastest possible builds
- ✓ Prefer working offline
- ✓ Want full Flutter development setup

---

## 📋 File Reference

| File | Description |
|------|-------------|
| `GITHUB_SETUP.md` | GitHub Actions automated building guide |
| `FLUTTER_INSTALL.md` | Step-by-step Flutter installation for Windows |
| `INSTALL_GUIDE.md` | General installation methods and troubleshooting |
| `build_apk.bat` | Quick build script (requires Flutter) |
| `.github/workflows/build-apk.yml` | GitHub Actions workflow (auto-created) |

---

## 🎬 Getting Started

### For GitHub Actions:
```powershell
# 1. Create GitHub repo and push code
cd c:\wled\wled_distributed_control
git init
git add .
git commit -m "Initial commit"
git remote add origin https://github.com/YOUR_USERNAME/wled-control.git
git push -u origin main

# 2. Wait 5-7 minutes for GitHub to build
# 3. Download APK from GitHub Actions tab
# 4. Install on phone
```

### For Local Flutter:
```powershell
# 1. Download Flutter from https://flutter.dev
# 2. Extract to C:\flutter
# 3. Add to PATH (see FLUTTER_INSTALL.md)
# 4. Build APK
cd c:\wled\wled_distributed_control
flutter pub get
flutter build apk --release

# 5. Get APK from build\app\outputs\flutter-apk\app-release.apk
# 6. Install on phone
```

---

## ❓ Need Help?

- **Flutter installation issues:** Check `FLUTTER_INSTALL.md` → Troubleshooting section
- **GitHub setup questions:** Check `GITHUB_SETUP.md` → Troubleshooting section
- **General install problems:** Check `INSTALL_GUIDE.md`

---

## 🎉 What's Next?

After you have the APK on your phone:

1. **Install APK** on your Android phone
2. **Launch app** - grant permissions when prompted
3. **Connect to WiFi** (same network as WLED devices)
4. **App auto-discovers** your WLED devices
5. **Start controlling** your LEDs!

Enjoy! 💡✨
