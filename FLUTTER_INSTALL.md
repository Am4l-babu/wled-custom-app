# Flutter Installation Guide - Windows

## Step-by-Step Installation

### Step 1: Download Flutter SDK

1. Open your browser and go to: **https://docs.flutter.dev/get-started/install/windows**

2. Click **"Download Flutter SDK"** button
   - Or direct link: https://storage.googleapis.com/flutter_infra_release/releases/stable/windows/flutter_windows_3.16.0-stable.zip
   - File size: ~1.5 GB

3. **Save** the ZIP file to your Downloads folder

---

### Step 2: Extract Flutter

1. **Create Flutter directory:**
   ```powershell
   # Open PowerShell
   New-Item -Path "C:\flutter" -ItemType Directory -Force
   ```

2. **Extract the ZIP:**
   - Right-click the downloaded `flutter_windows_xxx.zip`
   - Select "Extract All..."
   - Choose `C:\` as destination
   - This creates `C:\flutter`

   **OR use PowerShell:**
   ```powershell
   Expand-Archive -Path "$env:USERPROFILE\Downloads\flutter_windows_3.16.0-stable.zip" -DestinationPath "C:\"
   ```

---

### Step 3: Add Flutter to PATH

**Option A: Using PowerShell (Recommended)**

1. **Open PowerShell as Administrator:**
   - Press `Win + X`
   - Select "Windows PowerShell (Admin)" or "Terminal (Admin)"

2. **Add to PATH:**
   ```powershell
   [Environment]::SetEnvironmentVariable(
       "Path",
       [Environment]::GetEnvironmentVariable("Path", "Machine") + ";C:\flutter\bin",
       "Machine"
   )
   ```

3. **Close and reopen PowerShell** (to reload PATH)

**Option B: Using GUI**

1. Press `Win + R`, type `sysdm.cpl`, press Enter
2. Go to **"Advanced"** tab
3. Click **"Environment Variables"**
4. Under **"System variables"**, find **"Path"**
5. Click **"Edit"**
6. Click **"New"**
7. Add: `C:\flutter\bin`
8. Click **"OK"** on all dialogs
9. **Restart your terminal**

---

### Step 4: Verify Installation

1. **Open new PowerShell window**

2. **Check Flutter version:**
   ```powershell
   flutter --version
   ```
   
   You should see:
   ```
   Flutter 3.16.0 • channel stable
   Framework • revision ...
   Engine • revision ...
   Tools • Dart 3.2.0 • DevTools 2.28.4
   ```

3. **Run Flutter doctor:**
   ```powershell
   flutter doctor
   ```
   
   This checks for:
   - ✓ Flutter SDK
   - ✗ Android toolchain (optional - we'll fix this)
   - ✗ Chrome (optional)
   - ✗ Visual Studio (optional)

---

### Step 5: Accept Android Licenses (Optional but Recommended)

1. **Install Android SDK** (if not already):
   ```powershell
   flutter doctor --android-licenses
   ```

2. **Accept all licenses** by typing `y` when prompted

3. If Android SDK is not found:
   - Download Android Studio: https://developer.android.com/studio
   - Install and open Android Studio
   - Go to Tools → SDK Manager
   - Install Android SDK Platform-Tools

---

### Step 6: Build Your App!

Now you're ready to build:

```powershell
# Navigate to project
cd c:\wled\wled_distributed_control

# Get dependencies
flutter pub get

# Build APK (release mode)
flutter build apk --release
```

**Output location:** `build\app\outputs\flutter-apk\app-release.apk`

---

## Quick Verification Checklist

| Step | Command | Expected Result |
|------|---------|----------------|
| Flutter installed | `flutter --version` | Version 3.x.x shown |
| In PATH | `where flutter` | Shows `C:\flutter\bin\flutter` |
| Dependencies work | `flutter doctor` | At least Flutter checked ✓ |
| Can build | `flutter build apk` | APK created successfully |

---

## Troubleshooting

### "flutter is not recognized"
- **Solution**: PATH not set correctly
- Restart terminal after Step 3
- Verify with: `echo $env:Path` (should include `C:\flutter\bin`)

### "Android SDK not found"
- **Solution**: Not critical for building APK
- Install Android Studio if you want full dev environment
- Or run: `flutter doctor --android-licenses`

### "cmdline-tools component is missing"
- **Solution**: Optional, ignore for basic APK building
- Or install Android Studio

### Build fails with "Gradle error"
- **Solution**: Delete `.gradle` folder:
  ```powershell
  Remove-Item -Recurse -Force "$env:USERPROFILE\.gradle"
  ```
- Run `flutter pub get` again

---

## What Gets Installed

- **Flutter SDK**: `C:\flutter\` (~1.5 GB)
- **Pub cache** (packages): `C:\Users\YourName\AppData\Local\Pub\` (~200 MB)
- **Android SDK** (optional): `C:\Users\YourName\AppData\Local\Android\` (~3 GB)

**Total space needed**: 2-5 GB depending on options

---

## Next Steps After Installation

1. **Build the APK:**
   ```powershell
   cd c:\wled\wled_distributed_control
   flutter build apk --release
   ```

2. **Find APK:**
   - Location: `build\app\outputs\flutter-apk\app-release.apk`
   - Size: ~25 MB

3. **Install on phone:**
   - Copy APK to phone
   - Open and tap "Install"
   - Launch app!

---

## Time Estimates

- Download: 5-10 minutes (depends on internet)
- Installation: 2-3 minutes
- PATH setup: 1 minute
- First build: 5-10 minutes
- Total: **15-25 minutes**

---

## Alternative: Skip Flutter Installation

If you don't want to install Flutter, use the **GitHub Actions method** (see `GITHUB_SETUP.md`)
