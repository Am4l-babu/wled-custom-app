import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import 'dart:math' as math;
import '../providers/device_provider.dart';
import '../providers/distributed_provider.dart';
import '../services/wled_api_client.dart';

class VisualizerScreen extends StatefulWidget {
  const VisualizerScreen({super.key});

  @override
  State<VisualizerScreen> createState() => _VisualizerScreenState();
}

class _VisualizerScreenState extends State<VisualizerScreen> {
  Timer? _refreshTimer;
  final Map<String, List<Color>> _deviceColors = {};

  @override
  void initState() {
    super.initState();
    _startRefresh();
  }

  void _startRefresh() {
    _refreshTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      _refreshColors();
    });
  }

  Future<void> _refreshColors() async {
    final deviceProvider = context.read<DeviceProvider>();
    
    for (final device in deviceProvider.devices) {
      if (!device.online) continue;

      try {
        final client = WLEDApiClient(ip: device.ip);
        final state = await client.getState();
        final wledState = WLEDState.fromJson({'state': state});
        
        // Simulate LED colors (in reality, we'd get actual pixel data)
        final colors = List.generate(
          device.ledCount,
          (i) => Color.fromARGB(
            255,
            wledState.primaryColor[0],
            wledState.primaryColor[1],
            wledState.primaryColor[2],
          ),
        );
        
        setState(() {
          _deviceColors[device.ip] = colors;
        });
      } catch (e) {
        // Device unreachable
      }
    }
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer2<DeviceProvider, DistributedProvider>(
      builder: (context, deviceProvider, distributedProvider, child) {
        final devices = deviceProvider.devices;

        if (devices.isEmpty) {
          return const Center(
            child: Text('No devices to visualize'),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Info card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.visibility,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'LED Visualizer',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                distributedProvider.distributedModeEnabled
                                    ? 'Showing ${distributedProvider.totalVirtualLeds} virtual LEDs'
                                    : 'Showing ${devices.length} devices individually',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Container(
                          width: 12,
                          height: 12,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.green,
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Text('Live', style: TextStyle(fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Distributed view
            if (distributedProvider.distributedModeEnabled) ...[
              Text(
                'Virtual LED Strip',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              _buildDistributedView(distributedProvider.orderedDevices),
            ] else ...[
              // Individual device views
              Text(
                'Individual Devices',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 16),
              ...devices.map((device) => Padding(
                    padding: const EdgeInsets.only(bottom: 24),
                    child: _buildDeviceView(device),
                  )),
            ],
          ],
        );
      },
    );
  }

  Widget _buildDistributedView(List devices) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.linear_scale, size: 20),
                const SizedBox(width: 8),
                Text(
                  'Continuous Virtual Strip',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 60,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final allColors = <Color>[];
                  final deviceBoundaries = <int>[];
                  
                  for (final device in devices) {
                    deviceBoundaries.add(allColors.length);
                    final colors = _deviceColors[device.ip] ?? 
                        List.filled(device.ledCount, Colors.grey);
                    allColors.addAll(colors);
                  }
                  
                  final ledWidth = constraints.maxWidth / allColors.length;
                  
                  return Stack(
                    children: [
                      // LEDs
                      Row(
                        children: allColors.asMap().entries.map((entry) {
                          return Container(
                            width: ledWidth,
                            height: 40,
                            decoration: BoxDecoration(
                              color: entry.value,
                              border: deviceBoundaries.contains(entry.key)
                                  ? const Border(
                                      left: BorderSide(
                                        color: Colors.white,
                                        width: 2,
                                      ),
                                    )
                                  : null,
                            ),
                          );
                        }).toList(),
                      ),
                      // Device labels
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Row(
                          children: devices.asMap().entries.map((entry) {
                            final device = entry.value;
                            final width = ledWidth * device.ledCount;
                            return Container(
                              width: width,
                              padding: const EdgeInsets.all(4),
                              child: Text(
                                device.name,
                                style: const TextStyle(fontSize: 10),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDeviceView(device) {
    final colors = _deviceColors[device.ip] ?? 
        List.filled(device.ledCount, Colors.grey.shade800);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: device.online ? Colors.green : Colors.red,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    device.name,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                Text(
                  '${device.ledCount} LEDs',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
            const SizedBox(height: 12),
            SizedBox(
              height: 40,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final ledWidth = constraints.maxWidth / colors.length;
                  return Row(
                    children: colors.map((color) {
                      return Container(
                        width: ledWidth,
                        height: 40,
                        color: color,
                      );
                    }).toList(),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
