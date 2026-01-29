import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import '../providers/device_provider.dart';
import '../providers/distributed_provider.dart';
import '../models/wled_device.dart';
import '../services/wled_api_client.dart';

class EffectsScreen extends StatefulWidget {
  const EffectsScreen({super.key});

  @override
  State<EffectsScreen> createState() => _EffectsScreenState();
}

class _EffectsScreenState extends State<EffectsScreen> {
  List<WLEDEffect> _effects = [];
  int _selectedEffectId = 0;
  int _speed = 128;
  int _intensity = 128;
  int _brightness = 128;
  Color _primaryColor = const Color(0xFFFF9900);
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEffects();
  }

  Future<void> _loadEffects() async {
    final deviceProvider = context.read<DeviceProvider>();
    if (deviceProvider.devices.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final firstDevice = deviceProvider.devices.first;
      final client = WLEDApiClient(ip: firstDevice.ip);
      final effects = await client.getEffects();
      setState(() {
        _effects = effects;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print('Failed to load effects: $e');
    }
  }

  Future<void> _applyEffect() async {
    final deviceProvider = context.read<DeviceProvider>();
    final distributedProvider = context.read<DistributedProvider>();

    if (distributedProvider.distributedModeEnabled) {
      // Apply to all devices via master
      await distributedProvider.setGlobalEffect(
        _selectedEffectId,
        speed: _speed,
        intensity: _intensity,
      );
      await distributedProvider.setGlobalBrightness(_brightness);
      await distributedProvider.setGlobalColor([
        _primaryColor.red,
        _primaryColor.green,
        _primaryColor.blue,
      ]);
    } else {
      // Apply to all devices individually
      for (final device in deviceProvider.devices) {
        if (!device.online) continue;
        try {
          await deviceProvider.setDeviceEffect(
            device.ip,
            _selectedEffectId,
            speed: _speed,
            intensity: _intensity,
          );
          await deviceProvider.setDeviceBrightness(device.ip, _brightness);
          await deviceProvider.setDeviceColor(device.ip, [
            _primaryColor.red,
            _primaryColor.green,
            _primaryColor.blue,
          ]);
        } catch (e) {
          print('Failed to apply effect to ${device.ip}: $e');
        }
      }
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Effect applied')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<DeviceProvider, DistributedProvider>(
      builder: (context, deviceProvider, distributedProvider, child) {
        if (deviceProvider.devices.isEmpty) {
          return const Center(
            child: Text('No devices available'),
          );
        }

        if (_isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            // Mode indicator
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              color: distributedProvider.distributedModeEnabled
                  ? Colors.deepPurple.withOpacity(0.2)
                  : Colors.grey.withOpacity(0.2),
              child: Row(
                children: [
                  Icon(
                    distributedProvider.distributedModeEnabled
                        ? Icons.cloud_done
                        : Icons.devices,
                    color: distributedProvider.distributedModeEnabled
                        ? Colors.deepPurple
                        : Colors.grey,
                  ),
                  const SizedBox(width: 12),
                  Text(
                    distributedProvider.distributedModeEnabled
                        ? 'Distributed Mode - Controlling ${distributedProvider.totalVirtualLeds} LEDs'
                        : 'Individual Mode - ${deviceProvider.devices.length} devices',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ],
              ),
            ),

            // Controls
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Quick Color Palette
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Quick Colors',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: QuickColor.presets.map((qc) {
                              return GestureDetector(
                                onTap: () {
                                  setState(() {
                                    _primaryColor = Color.fromARGB(255, qc.r, qc.g, qc.b);
                                  });
                                },
                                child: Container(
                                  width: 56,
                                  height: 56,
                                  decoration: BoxDecoration(
                                    color: Color.fromARGB(255, qc.r, qc.g, qc.b),
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: _primaryColor == Color.fromARGB(255, qc.r, qc.g, qc.b)
                                          ? Colors.white
                                          : Colors.white24,
                                      width: _primaryColor == Color.fromARGB(255, qc.r, qc.g, qc.b)
                                          ? 3
                                          : 1,
                                    ),
                                  ),
                                  child: qc.name == 'Black'
                                      ? const Center(
                                          child: Icon(
                                            Icons.power_settings_new,
                                            color: Colors.white54,
                                          ),
                                        )
                                      : null,
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Color Picker
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Color',
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          const SizedBox(height: 16),
                          GestureDetector(
                            onTap: () => _showColorPicker(),
                            child: Container(
                              height: 60,
                              decoration: BoxDecoration(
                                color: _primaryColor,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(color: Colors.white24),
                              ),
                              child: const Center(
                                child: Text(
                                  'Tap to change color',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Brightness
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Brightness',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text('$_brightness'),
                            ],
                          ),
                          Slider(
                            value: _brightness.toDouble(),
                            min: 0,
                            max: 255,
                            divisions: 255,
                            onChanged: (value) {
                              setState(() => _brightness = value.toInt());
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Speed
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Speed',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text('$_speed'),
                            ],
                          ),
                          Slider(
                            value: _speed.toDouble(),
                            min: 0,
                            max: 255,
                            divisions: 255,
                            onChanged: (value) {
                              setState(() => _speed = value.toInt());
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Intensity
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'Intensity',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text('$_intensity'),
                            ],
                          ),
                          Slider(
                            value: _intensity.toDouble(),
                            min: 0,
                            max: 255,
                            divisions: 255,
                            onChanged: (value) {
                              setState(() => _intensity = value.toInt());
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Effects List
                  Text(
                    'Effects',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 12),
                  ..._effects.map((effect) {
                    final isSelected = effect.id == _selectedEffectId;
                    final isDistributedEffect = effect.distributedCapable;

                    return Card(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primaryContainer
                          : null,
                      child: ListTile(
                        leading: Icon(
                          isDistributedEffect
                              ? Icons.cloud_circle
                              : Icons.auto_awesome,
                          color: isDistributedEffect
                              ? Colors.deepPurple
                              : null,
                        ),
                        title: Text(effect.name),
                        trailing: isSelected
                            ? const Icon(Icons.check_circle)
                            : null,
                        onTap: () {
                          setState(() => _selectedEffectId = effect.id);
                        },
                      ),
                    );
                  }),
                ],
              ),
            ),

            // Apply Button
            Container(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: _applyEffect,
                  icon: const Icon(Icons.check),
                  label: const Text('Apply Effect'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showColorPicker() {
    showDialog(
      context: context,
      builder: (context) {
        Color tempColor = _primaryColor;
        return AlertDialog(
          title: const Text('Select Color'),
          content: SingleChildScrollView(
            child: ColorPicker(
              pickerColor: _primaryColor,
              onColorChanged: (color) {
                tempColor = color;
              },
              pickerAreaHeightPercent: 0.8,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                setState(() => _primaryColor = tempColor);
                Navigator.pop(context);
              },
              child: const Text('Select'),
            ),
          ],
        );
      },
    );
  }
}
