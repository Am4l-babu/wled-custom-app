import 'package:flutter/foundation.dart';
import '../models/wled_device.dart';
import '../services/device_discovery_service.dart';
import '../services/wled_api_client.dart';
import 'dart:async';

/// Provider for managing WLED devices
class DeviceProvider with ChangeNotifier {
  final List<WLEDDevice> _devices = [];
  final DeviceDiscoveryService _discoveryService = DeviceDiscoveryService();
  StreamSubscription? _discoverySubscription;
  bool _isScanning = false;

  List<WLEDDevice> get devices => List.unmodifiable(_devices);
  bool get isScanning => _isScanning;
  
  WLEDDevice? get masterDevice => _devices.firstWhere(
        (d) => d.distributedEnabled && d.role == 'master',
        orElse: () => _devices.isNotEmpty ? _devices.first : null as WLEDDevice,
      );

  DeviceProvider() {
    _discoverySubscription = _discoveryService.deviceStream.listen((device) {
      _addOrUpdateDevice(device);
    });
  }

  /// Start device discovery
  Future<void> startDiscovery() async {
    _isScanning = true;
    notifyListeners();

    try {
      await _discoveryService.startMdnsDiscovery();
    } catch (e) {
      print('Discovery error: $e');
    }

    _isScanning = false;
    notifyListeners();
  }

  /// Refresh status of all devices
  Future<void> refreshAllDevices() async {
    for (int i = 0; i < _devices.length; i++) {
      await _refreshDevice(_devices[i].ip);
    }
  }

  /// Refresh a single device
  Future<void> _refreshDevice(String ip) async {
    try {
      final client = WLEDApiClient(ip: ip);
      final data = await client.getFull();
      final device = WLEDDevice.fromJson(data, ip).copyWith(online: true);
      _addOrUpdateDevice(device);
    } catch (e) {
      // Mark device as offline
      final index = _devices.indexWhere((d) => d.ip == ip);
      if (index != -1) {
        _devices[index] = _devices[index].copyWith(online: false);
        notifyListeners();
      }
    }
  }

  /// Add or update device in list
  void _addOrUpdateDevice(WLEDDevice device) {
    final index = _devices.indexWhere((d) => d.ip == device.ip);
    if (index != -1) {
      _devices[index] = device;
    } else {
      _devices.add(device);
    }
    notifyListeners();
  }

  /// Remove device
  void removeDevice(String ip) {
    _devices.removeWhere((d) => d.ip == ip);
    notifyListeners();
  }

  /// Set device power
  Future<void> setDevicePower(String ip, bool on) async {
    final client = WLEDApiClient(ip: ip);
    await client.setPower(on);
    await _refreshDevice(ip);
  }

  /// Set device brightness
  Future<void> setDeviceBrightness(String ip, int brightness) async {
    final client = WLEDApiClient(ip: ip);
    await client.setBrightness(brightness);
  }

  /// Set device effect
  Future<void> setDeviceEffect(String ip, int effectId, {int? speed, int? intensity}) async {
    final client = WLEDApiClient(ip: ip);
    await client.setEffect(effectId, speed: speed, intensity: intensity);
    await _refreshDevice(ip);
  }

  /// Set device color
  Future<void> setDeviceColor(String ip, List<int> color) async {
    final client = WLEDApiClient(ip: ip);
    await client.setPrimaryColor(color);
  }

  /// Reorder devices (for distributed mode offset calculation)
  void reorderDevices(int oldIndex, int newIndex) {
    if (oldIndex < newIndex) {
      newIndex -= 1;
    }
    final device = _devices.removeAt(oldIndex);
    _devices.insert(newIndex, device);
    notifyListeners();
  }

  @override
  void dispose() {
    _discoverySubscription?.cancel();
    _discoveryService.dispose();
    super.dispose();
  }
}
