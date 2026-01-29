import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/device_provider.dart';
import '../providers/distributed_provider.dart';
import 'devices_screen.dart';
import 'effects_screen.dart';
import 'segments_screen.dart';
import 'presets_screen.dart';
import 'visualizer_screen.dart';
import '../widgets/device_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedScreen = 0;

  @override
  void initState() {
    super.initState();
    // Start device discovery on app launch
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DeviceProvider>().startDiscovery();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('WLED Distributed Control'),
        elevation: 0,
        actions: [
          Consumer<DeviceProvider>(
            builder: (context, deviceProvider, child) {
              return IconButton(
                icon: deviceProvider.isScanning
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.refresh),
                onPressed: deviceProvider.isScanning
                    ? null
                    : () => deviceProvider.startDiscovery(),
                tooltip: 'Scan for devices',
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: IndexedStack(
        index: _selectedScreen,
        children: const [
          _DevicesOverview(),
          DevicesScreen(),
          EffectsScreen(),
          SegmentsScreen(),
          PresetsScreen(),
          VisualizerScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedScreen,
        onDestinationSelected: (index) {
          setState(() {
            _selectedScreen = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Overview',
          ),
          NavigationDestination(
            icon: Icon(Icons.devices_outlined),
            selectedIcon: Icon(Icons.devices),
            label: 'Devices',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'Effects',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_mosaic_outlined),
            selectedIcon: Icon(Icons.auto_awesome_mosaic),
            label: 'Segments',
          ),
          NavigationDestination(
            icon: Icon(Icons.bookmark_outline),
            selectedIcon: Icon(Icons.bookmark),
            label: 'Presets',
          ),
          NavigationDestination(
            icon: Icon(Icons.lightbulb_outline),
            selectedIcon: Icon(Icons.lightbulb),
            label: 'Visualizer',
          ),
        ],
      ),
    );
  }
}

class _DevicesOverview extends StatelessWidget {
  const _DevicesOverview();

  @override
  Widget build(BuildContext context) {
    return Consumer2<DeviceProvider, DistributedProvider>(
      builder: (context, deviceProvider, distributedProvider, child) {
        final devices = deviceProvider.devices;

        if (devices.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.devices_other,
                  size: 80,
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                ),
                const SizedBox(height: 24),
                Text(
                  'No devices found',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  'Tap the refresh button to scan for WLED devices',
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                      ),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }

        return ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Distributed Mode Card
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          distributedProvider.distributedModeEnabled
                              ? Icons.cloud_done
                              : Icons.cloud_off_outlined,
                          color: distributedProvider.distributedModeEnabled
                              ? Colors.green
                              : Colors.grey,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Distributed Timeline Mode',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                              Text(
                                distributedProvider.distributedModeEnabled
                                    ? 'Active - ${distributedProvider.totalVirtualLeds} virtual LEDs'
                                    : 'Disabled',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: distributedProvider.distributedModeEnabled,
                          onChanged: devices.length >= 2
                              ? (value) async {
                                  await distributedProvider.setDistributedMode(
                                    devices,
                                    value,
                                  );
                                  if (value) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text('Distributed mode enabled'),
                                      ),
                                    );
                                  }
                                }
                              : null,
                        ),
                      ],
                    ),
                    if (devices.length < 2) ...[
                      const SizedBox(height: 8),
                      Text(
                        'Need at least 2 devices for distributed mode',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Colors.orange,
                            ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Stats Row
            Row(
              children: [
                Expanded(
                  child: _StatCard(
                    icon: Icons.devices,
                    label: 'Devices',
                    value: '${devices.length}',
                    color: Colors.blue,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.wifi,
                    label: 'Online',
                    value: '${devices.where((d) => d.online).length}',
                    color: Colors.green,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _StatCard(
                    icon: Icons.lightbulb,
                    label: 'Total LEDs',
                    value: '${devices.fold<int>(0, (sum, d) => sum + d.ledCount)}',
                    color: Colors.purple,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // Device List
            Text(
              'Devices',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            ...devices.map((device) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: DeviceCard(device: device),
                )),
          ],
        );
      },
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}
