import 'dart:async';
import 'dart:io';
import 'package:multicast_dns/multicast_dns.dart';
import '../models/wled_device.dart';
import 'wled_api_client.dart';

/// Service for discovering WLED devices on the local network
class DeviceDiscoveryService {
  final _deviceController = StreamController<WLEDDevice>.broadcast();
  Stream<WLEDDevice> get deviceStream => _deviceController.stream;
  
  final Set<String> _discoveredIps = {};
  bool _isScanning = false;

  /// Start mDNS discovery for WLED devices
  Future<void> startMdnsDiscovery() async {
    if (_isScanning) return;
    _isScanning = true;
    _discoveredIps.clear();

    try {
      final MDnsClient client = MDnsClient();
      await client.start();

      // Look for _wled._tcp service
      await for (final PtrResourceRecord ptr in client.lookup<PtrResourceRecord>(
        ResourceRecordQuery.serverPointer('_wled._tcp'),
      )) {
        // Get service details
        await for (final SrvResourceRecord srv in client.lookup<SrvResourceRecord>(
          ResourceRecordQuery.service(ptr.domainName),
        )) {
          final target = srv.target;
          
          // Get IP address
          await for (final IPAddressResourceRecord ip in client.lookup<IPAddressResourceRecord>(
            ResourceRecordQuery.addressIPv4(target),
          )) {
            final deviceIp = ip.address.address;
            
            if (!_discoveredIps.contains(deviceIp)) {
              _discoveredIps.add(deviceIp);
              _fetchDeviceInfo(deviceIp);
            }
          }
        }

        // Stop after 5 seconds of discovery
        await Future.delayed(const Duration(seconds: 5));
        break;
      }

      client.stop();
    } catch (e) {
      print('mDNS discovery error: $e');
      // Fall back to IP scan
      await startIpScan();
    }
    
    _isScanning = false;
  }

  /// Fallback: Scan local network IP range
  Future<void> startIpScan() async {
    try {
      // Get local IP to determine subnet
      final interfaces = await NetworkInterface.list();
      String? subnet;

      for (final interface in interfaces) {
        for (final addr in interface.addresses) {
          if (addr.type == InternetAddressType.IPv4 && !addr.isLoopback) {
            final parts = addr.address.split('.');
            if (parts.length == 4) {
              subnet = '${parts[0]}.${parts[1]}.${parts[2]}';
              break;
            }
          }
        }
        if (subnet != null) break;
      }

      if (subnet == null) {
        print('Could not determine subnet');
        return;
      }

      // Scan common IP range (192.168.x.1-254)
      final futures = <Future>[];
      for (int i = 1; i <= 254; i++) {
        final ip = '$subnet.$i';
        if (_discoveredIps.contains(ip)) continue;

        futures.add(_checkWLEDDevice(ip));
        
        // Batch requests to avoid overwhelming network
        if (futures.length >= 20) {
          await Future.wait(futures);
          futures.clear();
          await Future.delayed(const Duration(milliseconds: 100));
        }
      }

      if (futures.isNotEmpty) {
        await Future.wait(futures);
      }
    } catch (e) {
      print('IP scan error: $e');
    }
  }

  /// Check if IP is a WLED device
  Future<void> _checkWLEDDevice(String ip) async {
    try {
      final client = WLEDApiClient(ip: ip);
      await client.getInfo().timeout(const Duration(seconds: 2));
      
      if (!_discoveredIps.contains(ip)) {
        _discoveredIps.add(ip);
        _fetchDeviceInfo(ip);
      }
    } catch (e) {
      // Not a WLED device or unreachable
    }
  }

  /// Fetch full device information
  Future<void> _fetchDeviceInfo(String ip) async {
    try {
      final client = WLEDApiClient(ip: ip);
      final data = await client.getFull();
      
      final device = WLEDDevice.fromJson(data, ip);
      final onlineDevice = device.copyWith(online: true);
      
      _deviceController.add(onlineDevice);
    } catch (e) {
      print('Failed to fetch device info for $ip: $e');
    }
  }

  /// Stop all discovery
  void stop() {
    _isScanning = false;
  }

  void dispose() {
    stop();
    _deviceController.close();
  }
}
