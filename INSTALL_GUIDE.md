# How to Install WLED Distributed Control on Your Phone

## Method 1: Direct Install (Fastest)

### Prerequisites
- Flutter SDK installed on PC
- USB cable
- Android phone with Developer Mode enabled

### Steps

1. **Enable Developer Mode on Phone:**
   - Go to Settings → About Phone
   - Tap "Build Number" 7 times
   - Go back to Settings → System → Developer Options
   - Enable "USB Debugging"

2. **Connect Phone to PC:**
   - Connect via USB cable
   - Allow USB debugging when prompted on phone

3. **Run App:**
   ```powershell
   cd c:\wled\wled_distributed_control
   flutter pub get
   flutter run
   ```

4. **Wait for Installation:**
   - Flutter compiles and installs automatically
   - App launches on your phone
   - Takes 2-5 minutes first time

---

## Method 2: Build APK (Recommended)

### Steps

1. **Build APK:**
   ```powershell
   cd c:\wled\wled_distributed_control
   flutter pub get
   flutter build apk --release
   ```
   
   **OR** double-click `build_apk.bat`

2. **Find APK:**
   - Location: `build\app\outputs\flutter-apk\app-release.apk`
   - Size: ~20-30 MB

3. **Transfer to Phone:**
   - **Option A**: Copy via USB cable
   - **Option B**: Email to yourself
   - **Option C**: Upload to Google Drive and download on phone
   - **Option D**: Use ADB: `adb install build\app\outputs\flutter-apk\app-release.apk`

4. **Install on Phone:**
   - Open the APK file
   - Tap "Install"
   - If blocked, enable "Install from Unknown Sources" in Settings
   - Tap "Open" when done

---

## Method 3: Wireless Install (ADB over WiFi)

### Prerequisites
- Flutter installed
- Phone and PC on same WiFi

### Steps

1. **Enable Wireless Debugging (Android 11+):**
   - Settings → Developer Options → Wireless Debugging → ON
   - Tap "Pair device with pairing code"
   - Note the IP and port (e.g., `192.168.1.100:12345`)

2. **Pair from PC:**
   ```powershell
   adb pair 192.168.1.100:12345
   # Enter pairing code when prompted
   ```

3. **Connect:**
   ```powershell
   adb connect 192.168.1.100:5555
   ```

4. **Run App:**
   ```powershell
   cd c:\wled\wled_distributed_control
   flutter run
   ```

---

## Troubleshooting

### "Flutter not found"
- Install Flutter: https://docs.flutter.dev/get-started/install/windows
- Add to PATH: `C:\flutter\bin`

### "No devices found"
- Check USB cable (must support data transfer)
- Ensure USB debugging is enabled
- Try different USB port
- Run: `flutter devices` to check

### "Installation blocked"
- Go to Settings → Security
- Enable "Unknown Sources" or "Install Unknown Apps"
- Allow installation from Files/Downloads

### "App crashes on launch"
- Ensure your phone is Android 5.0+ (API level 21+)
- Check if WLED devices are on same WiFi network
- Grant all permissions when prompted

---

## Quick Test

After installation:

1. **Launch App**
2. **Grant Permissions**: Location and network access
3. **Wait for Scan**: App auto-discovers WLED devices
4. **Check Overview Tab**: Should show discovered devices

---

## System Requirements

**Phone:**
- Android 5.0+ (API level 21+)
- 50 MB free storage
- WiFi connection

**PC (for building):**
- Windows 10/11
- Flutter SDK 3.0+
- 2 GB free storage
- Internet connection (first build only)

---

## Next Steps

Once installed:
1. Connect phone to same WiFi as WLED devices
2. Launch app - it auto-discovers devices
3. Try the "Quick Colors" in Effects tab
4. Save your first preset
5. Enable Distributed Mode for multi-device sync

Enjoy! 🎉
