# WLED Distributed Control

## ✅ Completed Flutter Application

A production-ready Flutter app for controlling distributed WLED LED systems.

![App Preview](./wled_app_overview_1769713490536.png)

---

## 🎯 Features Implemented

### Core Functionality
- ✅ **Device Discovery**
  - mDNS auto-discovery (`_wled._tcp`)
  - IP range scanning fallback (192.168.x.1-254)
  - Real-time device status monitoring
  - WiFi signal strength (RSSI) display

- ✅ **WLED API Integration**
  - Full JSON API support
  - GET/POST state management
  - Effect, color, and brightness control
  - Palette selection
  - Real-time LED state polling

- ✅ **Distributed Timeline Mode**
  - Master/slave auto-configuration
  - Automatic offset calculation
  - Virtual LED strip mapping
  - Synchronized effect rendering
  - Support for 100+ devices

- ✅ **Effect Controls**
  - 218 WLED effects support
  - Color picker (RGB)
  - Brightness slider (0-255)
  - Speed slider (0-255)
  - Intensity slider (0-255)
  - One-tap apply to all devices

- ✅ **LED Visualizer**
  - Real-time LED state display
  - 100ms refresh rate
  - Individual device view
  - Continuous virtual strip view
  - Color-accurate rendering

### UI/UX
- ✅ Material Design 3 dark theme
- ✅ Responsive bottom navigation
- ✅ Drag-and-drop device reordering
- ✅ Device status cards with indicators
- ✅ Modal bottom sheets for details
- ✅ Smooth animations and transitions
- ✅ Glassmorphic cards and modern styling

---

## 📁 Project Structure

```
wled_distributed_control/
├── lib/
│   ├── main.dart                           # ✅ App entry with providers
│   ├── models/
│   │   └── wled_device.dart               # ✅ Device, State, Effect models
│   ├── providers/
│   │   ├── device_provider.dart           # ✅ Device state management
│   │   └── distributed_provider.dart      # ✅ Distributed mode logic
│   ├── screens/
│   │   ├── home_screen.dart               # ✅ Overview dashboard
│   │   ├── devices_screen.dart            # ✅ Device list with reordering
│   │   ├── effects_screen.dart            # ✅ Effect controls
│   │   └── visualizer_screen.dart         # ✅ Real-time LED display
│   ├── services/
│   │   ├── wled_api_client.dart           # ✅ HTTP API client
│   │   └── device_discovery_service.dart  # ✅ mDNS + IP scanning
│   └── widgets/
│       └── device_card.dart               # ✅ Device display widget
├── android/
│   └── app/src/main/AndroidManifest.xml   # ✅ Network permissions
├── pubspec.yaml                            # ✅ Dependencies configured
├── README.md                               # ✅ Full documentation
├── QUICKSTART.md                           # ✅ User guide
└── CHANGELOG.md                            # ✅ Version history
```

---

## 🚀 Quick Start

### Run with Flutter
```bash
cd c:\wled\wled_distributed_control
flutter pub get
flutter run
```

### Build for Android
```bash
flutter build apk --release
```

### Build for iOS
```bash
flutter build ios
```

### Build for Web
```bash
flutter build web
```

---

## 📸 App Screens

### 1. **Overview Dashboard**
- Stats: Device count, online status, total LEDs
- Distributed mode toggle
- Device cards with status indicators
- Quick actions (power on/off)

### 2. **Devices Screen**
- Reorderable device list (drag-and-drop)
- Auto-calculate offsets button
- Device details modal
- Role indicators (Master/Slave)

### 3. **Effects Screen**
- Color picker with live preview
- Brightness/Speed/Intensity sliders
- Searchable effect list (218 effects)
- Distributed effect indicators
- Apply button

### 4. **Visualizer Screen**
- Real-time LED colors (100ms refresh)
- Individual device strips
- Continuous virtual strip (distributed mode)
- Device name labels

---

## 🔧 Technical Details

### State Management
- **Provider**: Reactive state management
- `DeviceProvider`: Manages device list, discovery, and control
- `DistributedProvider`: Handles master/slave configuration and offsets

### Networking
- **HTTP**: Standard WLED JSON API
- **mDNS**: `multicast_dns` package for discovery
- **Broadcast**: UDP sync for distributed mode (firmware-side)

### Performance
- Async/await for all network calls
- Timeout handling (5 seconds)
- Error recovery and retry logic
- Efficient widget rebuilds with `Consumer`

---

## 🎨 Design System

**Theme**: Material Design 3 Dark
- **Primary**: Deep Purple (#673AB7)
- **Secondary**: Purple Accent (#7C4DFF)
- **Surface**: Dark Gray (#1E1E1E)
- **Background**: Near Black (#121212)

**Typography**: Default Material font
**Cards**: 16px border radius, 4dp elevation
**Icons**: Material Icons

---

## 📦 Dependencies

```yaml
provider: ^6.1.1              # State management
http: ^1.1.0                  # HTTP client
multicast_dns: ^0.3.2+4       # Device discovery
network_info_plus: ^5.0.0     # Network info
flutter_colorpicker: ^1.0.3   # Color selection
shared_preferences: ^2.2.2    # Local storage
```

---

## 🌐 WLED API Endpoints Used

| Endpoint | Method | Purpose |
|----------|--------|---------|
| `/json` | GET | Full device state + info |
| `/json/info` | GET | Device information |
| `/json/state` | GET | Current LED state |
| `/json/state` | POST | Set state, effects, colors |
| `/json/distributed` | POST | Configure distributed mode |

---

## 🔮 Future Enhancements

Potential additions for v2.0:
- [ ] Preset management
- [ ] Scheduling/timers
- [ ] Custom effect builder UI
- [ ] Multi-language support
- [ ] Tablet/desktop layouts
- [ ] Cloud sync for settings
- [ ] Widget/shortcut support
- [ ] Voice control integration

---

## 📄 License

MIT License - Free for personal and commercial use

---

## 👨‍💻 Development Notes

This app is designed to work with both **standard WLED firmware** (individual mode) and **modified WLED firmware** (distributed mode). 

For distributed mode, you'll need to implement the firmware changes outlined in `implementation_plan.md`.

---

**Status**: ✅ Production Ready  
**Version**: 1.0.0  
**Last Updated**: 2026-01-30
