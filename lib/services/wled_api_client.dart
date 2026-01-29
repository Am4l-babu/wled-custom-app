import 'dart:convert';
import 'dart:async';
import 'package:http/http.dart' as http;
import '../models/wled_device.dart';

/// HTTP client for communicating with WLED devices via JSON API
class WLEDApiClient {
  final String baseUrl;
  final Duration timeout;

  WLEDApiClient({
    required String ip,
    this.timeout = const Duration(seconds: 5),
  }) : baseUrl = 'http://$ip';

  /// Get device info (LED count, version, name, etc.)
  Future<Map<String, dynamic>> getInfo() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/json/info'))
          .timeout(timeout);
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Failed to get info: ${response.statusCode}');
    } catch (e) {
      throw Exception('Failed to connect to device: $e');
    }
  }

  /// Get current device state (on/off, brightness, colors, effects)
  Future<Map<String, dynamic>> getState() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/json/state'))
          .timeout(timeout);
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Failed to get state: ${response.statusCode}');
    } catch (e) {
      throw Exception('Failed to get state: $e');
    }
  }

  /// Get combined info and state
  Future<Map<String, dynamic>> getFull() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/json'))
          .timeout(timeout);
      
      if (response.statusCode == 200) {
        return json.decode(response.body);
      }
      throw Exception('Failed to get full data: ${response.statusCode}');
    } catch (e) {
      throw Exception('Failed to get full data: $e');
    }
  }

  /// Set device state
  Future<void> setState(Map<String, dynamic> state) async {
    try {
      final response = await http.post(
        Uri.parse('$baseUrl/json/state'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(state),
      ).timeout(timeout);

      if (response.statusCode != 200) {
        throw Exception('Failed to set state: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Failed to set state: $e');
    }
  }

  /// Turn device on/off
  Future<void> setPower(bool on) async {
    await setState({'on': on});
  }

  /// Set brightness (0-255)
  Future<void> setBrightness(int brightness) async {
    await setState({'bri': brightness.clamp(0, 255)});
  }

  /// Set effect by ID
  Future<void> setEffect(int effectId, {int? speed, int? intensity}) async {
    final state = <String, dynamic>{
      'seg': [
        {
          'fx': effectId,
          if (speed != null) 'sx': speed,
          if (intensity != null) 'ix': intensity,
        }
      ],
    };
    await setState(state);
  }

  /// Set primary color (RGB or RGBW)
  Future<void> setPrimaryColor(List<int> color) async {
    await setState({
      'seg': [
        {
          'col': [color]
        }
      ]
    });
  }

  /// Set palette
  Future<void> setPalette(int paletteId) async {
    await setState({
      'seg': [
        {'pal': paletteId}
      ]
    });
  }

  /// Configure distributed mode
  Future<void> setDistributedMode({
    required bool enabled,
    String? role,
    int? offset,
    int? totalVirtualLeds,
  }) async {
    final distributedConfig = <String, dynamic>{
      'enabled': enabled,
      if (role != null) 'role': role,
      if (offset != null) 'offset': offset,
      if (totalVirtualLeds != null) 'virtualLeds': totalVirtualLeds,
    };

    await setState({
      'distributed': distributedConfig,
    });
  }

  /// Get list of available effects
  Future<List<WLEDEffect>> getEffects() async {
    try {
      final data = await getFull();
      final effectsList = data['effects'] as List? ?? [];
      
      return effectsList.asMap().entries.map((entry) {
        final id = entry.key;
        final name = entry.value as String;
        final isDistributed = name.startsWith('[D]') || name.contains('Global');
        
        return WLEDEffect(
          id: id,
          name: name,
          distributedCapable: isDistributed,
        );
      }).toList();
    } catch (e) {
      throw Exception('Failed to get effects: $e');
    }
  }

  /// Get list of available palettes
  Future<List<String>> getPalettes() async {
    try {
      final data = await getFull();
      final palettesList = data['palettes'] as List? ?? [];
      return palettesList.cast<String>();
    } catch (e) {
      throw Exception('Failed to get palettes: $e');
    }
  }

  /// Get all segments
  Future<List<WLEDSegment>> getSegments() async {
    try {
      final data = await getState();
      final segments = data['seg'] as List? ?? [];
      return segments.asMap().entries.map((entry) {
        return WLEDSegment.fromJson(entry.value, entry.key);
      }).toList();
    } catch (e) {
      throw Exception('Failed to get segments: $e');
    }
  }

  /// Update a segment
  Future<void> updateSegment(WLEDSegment segment) async {
    await setState({
      'seg': [segment.toJson()],
    });
  }

  /// Delete a segment
  Future<void> deleteSegment(int segmentId) async {
    await setState({
      'seg': [
        {'id': segmentId, 'stop': 0}
      ],
    });
  }

  /// Reset all segments
  Future<void> resetSegments() async {
    await setState({'seg': []});
  }

  /// Get all presets
  Future<List<WLEDPreset>> getPresets() async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/presets.json'))
          .timeout(timeout);

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as Map<String, dynamic>;
        final presets = <WLEDPreset>[];

        data.forEach((key, value) {
          final id = int.tryParse(key);
          if (id != null && value != null) {
            presets.add(WLEDPreset.fromJson(id, value));
          }
        });

        presets.sort((a, b) => a.id.compareTo(b.id));
        return presets;
      }
      return [];
    } catch (e) {
      return [];
    }
  }

  /// Load a preset
  Future<void> loadPreset(int presetId) async {
    await setState({'ps': presetId});
  }

  /// Save current state as preset
  Future<void> savePreset(int presetId, String name, {bool quickLoad = false}) async {
    await http.post(
      Uri.parse('$baseUrl/json/state'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({
        'psave': presetId,
        'n': name,
        'ql': quickLoad,
      }),
    ).timeout(timeout);
  }

  /// Delete a preset
  Future<void> deletePreset(int presetId) async {
    await http.post(
      Uri.parse('$baseUrl/json/state'),
      headers: {'Content-Type': 'application/json'},
      body: json.encode({'pdel': presetId}),
    ).timeout(timeout);
  }
}
