# WLED Distributed Control - Quick Start Guide

## Installation

### Option 1: Run with Flutter (if installed)
```bash
cd c:\wled\wled_distributed_control
flutter pub get
flutter run
```

### Option 2: Build APK for Android
```bash
cd c:\wled\wled_distributed_control
flutter build apk --release
# Install: adb install build/app/outputs/flutter-apk/app-release.apk
```

### Option 3: Build for Web
```bash
flutter build web
# Serve from build/web directory
```

## First Time Setup

1. **Connect to Same Network**: Ensure your phone and WLED devices are on the same WiFi network

2. **Launch App**: Open WLED Distributed Control

3. **Discover Devices**: 
   - App automatically scans for devices on launch
   - Tap refresh icon to scan again
   - Devices appear as they're discovered

4. **Test Individual Control**:
   - Tap a device card to see details
   - Use the power switch to turn LEDs on/off
   - Go to "Effects" tab to try different effects

5. **Enable Distributed Mode** (Optional):
   - Need at least 2 devices
   - Toggle "Distributed Timeline Mode" on home screen
   - First device becomes master, others become slaves
   - Effects now synchronize across all devices

## Features at a Glance

### 📱 Home Screen
- Device count and status overview
- Total LED count across all devices
- Distributed mode toggle
- Quick access to device cards

### 🔧 Devices Screen
- List of all discovered WLED devices
- Drag-and-drop reordering
- Auto-calculate offsets button
- Device status indicators (online/offline)

### ✨ Effects Screen
- Color picker for primary color
- Brightness slider (0-255)
- Speed slider (0-255)
- Intensity slider (0-255)
- List of 218 WLED effects
- Apply button to send to devices

### 👁️ Visualizer Screen
- Real-time LED state display
- Individual device view (normal mode)
- Continuous strip view (distributed mode)
- Live updates every 100ms

## Troubleshooting

**Devices not found?**
- Check WiFi connection
- Ensure devices are powered on
- Try manual IP scan
- Check firewall settings

**Effects not applying?**
- Verify device is online (green indicator)
- Check network connectivity
- Ensure WLED firmware is up to date

**Distributed mode not working?**
- Requires modified WLED firmware (see implementation_plan.md)
- Verify all devices are online
- Check UDP port 21324 is not blocked

## Network Requirements

- **Ports**: TCP 80 (HTTP), UDP 21324 (WLED sync)
- **Protocols**: mDNS for discovery, HTTP for API, UDP for sync
- **Subnet**: All devices must be on same local network

## Next Steps

1. Explore all 218 built-in effects
2. Create custom color schemes
3. Set up distributed mode with multiple devices
4. Try different device arrangements and offsets
5. Experiment with speed and intensity settings

For advanced features and firmware modifications, see `implementation_plan.md` in the artifacts directory.
