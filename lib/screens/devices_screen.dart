import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/device_provider.dart';
import '../providers/distributed_provider.dart';
import '../widgets/device_card.dart';

class DevicesScreen extends StatelessWidget {
  const DevicesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<DeviceProvider, DistributedProvider>(
      builder: (context, deviceProvider, distributedProvider, child) {
        final devices = deviceProvider.devices;

        return Scaffold(
          body: devices.isEmpty
              ? const Center(child: Text('No devices found'))
              : ReorderableListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: devices.length,
                  onReorder: (oldIndex, newIndex) {
                    deviceProvider.reorderDevices(oldIndex, newIndex);
                  },
                  itemBuilder: (context, index) {
                    final device = devices[index];
                    return Padding(
                      key: ValueKey(device.ip),
                      padding: const EdgeInsets.only(bottom: 12),
                      child: DeviceCard(device: device),
                    );
                  },
                ),
          floatingActionButton: distributedProvider.distributedModeEnabled &&
                  devices.length >= 2
              ? FloatingActionButton.extended(
                  onPressed: () async {
                    await distributedProvider.autoCalculateOffsets(devices);
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Offsets recalculated based on device order'),
                      ),
                    );
                  },
                  icon: const Icon(Icons.calculate),
                  label: const Text('Auto Calculate Offsets'),
                )
              : null,
        );
      },
    );
  }
}
