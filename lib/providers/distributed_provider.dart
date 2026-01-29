import 'package:flutter/foundation.dart';
import '../models/wled_device.dart';
import '../services/wled_api_client.dart';

/// Provider for managing distributed mode settings
class DistributedProvider with ChangeNotifier {
  bool _distributedModeEnabled = false;
  List<WLEDDevice> _orderedDevices = [];

  bool get distributedModeEnabled => _distributedModeEnabled;
  List<WLEDDevice> get orderedDevices => List.unmodifiable(_orderedDevices);
  
  int get totalVirtualLeds {
    return _orderedDevices.fold(0, (sum, device) => sum + device.ledCount);
  }

  /// Enable or disable distributed mode for all devices
  Future<void> setDistributedMode(List<WLEDDevice> devices, bool enabled) async {
    _distributedModeEnabled = enabled;
    
    if (enabled && devices.isNotEmpty) {
      // Set first device as master, rest as slaves
      await _configureDistributedDevices(devices);
    } else {
      // Disable distributed mode on all devices
      for (final device in devices) {
        try {
          final client = WLEDApiClient(ip: device.ip);
          await client.setDistributedMode(enabled: false);
        } catch (e) {
          print('Failed to disable distributed mode on ${device.ip}: $e');
        }
      }
    }
    
    notifyListeners();
  }

  /// Configure devices for distributed mode with calculated offsets
  Future<void> _configureDistributedDevices(List<WLEDDevice> devices) async {
    _orderedDevices = List.from(devices);
    final totalLeds = totalVirtualLeds;
    int currentOffset = 0;

    for (int i = 0; i < _orderedDevices.length; i++) {
      final device = _orderedDevices[i];
      final role = i == 0 ? 'master' : 'slave';

      try {
        final client = WLEDApiClient(ip: device.ip);
        await client.setDistributedMode(
          enabled: true,
          role: role,
          offset: currentOffset,
          totalVirtualLeds: totalLeds,
        );

        // Update local device object
        _orderedDevices[i] = device.copyWith(
          distributedEnabled: true,
          role: role,
          offset: currentOffset,
          totalVirtualLeds: totalLeds,
        );

        print('Configured ${device.name} as $role with offset $currentOffset');
      } catch (e) {
        print('Failed to configure ${device.ip}: $e');
      }

      currentOffset += device.ledCount;
    }
  }

  /// Auto-calculate and apply offsets based on device order
  Future<void> autoCalculateOffsets(List<WLEDDevice> devices) async {
    await _configureDistributedDevices(devices);
    notifyListeners();
  }

  /// Set effect on all devices in distributed mode
  Future<void> setGlobalEffect(int effectId, {int? speed, int? intensity}) async {
    if (!_distributedModeEnabled || _orderedDevices.isEmpty) return;

    // Set effect on master device (it will broadcast to slaves via UDP)
    final master = _orderedDevices.first;
    final client = WLEDApiClient(ip: master.ip);
    await client.setEffect(effectId, speed: speed, intensity: intensity);
  }

  /// Set color on all devices
  Future<void> setGlobalColor(List<int> color) async {
    if (!_distributedModeEnabled || _orderedDevices.isEmpty) return;

    final master = _orderedDevices.first;
    final client = WLEDApiClient(ip: master.ip);
    await client.setPrimaryColor(color);
  }

  /// Set brightness on all devices
  Future<void> setGlobalBrightness(int brightness) async {
    if (!_distributedModeEnabled || _orderedDevices.isEmpty) return;

    final master = _orderedDevices.first;
    final client = WLEDApiClient(ip: master.ip);
    await client.setBrightness(brightness);
  }

  /// Update device order (for manual offset adjustment)
  void updateDeviceOrder(List<WLEDDevice> newOrder) {
    _orderedDevices = List.from(newOrder);
    notifyListeners();
  }
}
