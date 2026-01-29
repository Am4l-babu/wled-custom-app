import 'package:flutter/material.dart';
import '../models/wled_device.dart';
import '../providers/device_provider.dart';
import 'package:provider/provider.dart';

class DeviceCard extends StatelessWidget {
  final WLEDDevice device;

  const DeviceCard({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () {
          _showDeviceDetails(context);
        },
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  // Status indicator
                  Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: device.online ? Colors.green : Colors.red,
                    ),
                  ),
                  const SizedBox(width: 12),
                  
                  // Device name
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          device.name,
                          style: Theme.of(context).textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                        Text(
                          device.ip,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
                              ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Distributed mode badge
                  if (device.distributedEnabled) ...[
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: device.role == 'master' ? Colors.deepPurple : Colors.blue,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        device.role?.toUpperCase() ?? 'DIST',
                        style: const TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],

                  // Power switch
                  Consumer<DeviceProvider>(
                    builder: (context, provider, child) {
                      return Switch(
                        value: device.online,
                        onChanged: device.online
                            ? (value) async {
                                await provider.setDevicePower(device.ip, value);
                              }
                            : null,
                      );
                    },
                  ),
                ],
              ),
              
              const SizedBox(height: 16),
              
              // Device info
              Row(
                children: [
                  _InfoChip(
                    icon: Icons.lightbulb_outline,
                    label: '${device.ledCount} LEDs',
                  ),
                  const SizedBox(width: 8),
                  if (device.version != null)
                    _InfoChip(
                      icon: Icons.info_outline,
                      label: 'v${device.version}',
                    ),
                  const SizedBox(width: 8),
                  if (device.rssi != null)
                    _InfoChip(
                      icon: Icons.wifi,
                      label: '${device.rssi} dBm',
                    ),
                  const Spacer(),
                  if (device.distributedEnabled)
                    _InfoChip(
                      icon: Icons.filter_center_focus,
                      label: 'Offset: ${device.offset}',
                      color: Colors.deepPurple,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showDeviceDetails(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => DraggableScrollableSheet(
        initialChildSize: 0.6,
        minChildSize: 0.4,
        maxChildSize: 0.9,
        expand: false,
        builder: (context, scrollController) {
          return SingleChildScrollView(
            controller: scrollController,
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                
                Text(
                  device.name,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: 8),
                Text(
                  device.ip,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Colors.grey,
                      ),
                ),
                
                const SizedBox(height: 24),
                const Divider(),
                const SizedBox(height: 16),
                
                _DetailRow(label: 'LED Count', value: '${device.ledCount}'),
                _DetailRow(label: 'Version', value: device.version ?? 'Unknown'),
                _DetailRow(label: 'Status', value: device.online ? 'Online' : 'Offline'),
                if (device.rssi != null)
                  _DetailRow(label: 'Signal Strength', value: '${device.rssi} dBm'),
                
                if (device.distributedEnabled) ...[
                  const SizedBox(height: 16),
                  const Divider(),
                  const SizedBox(height: 16),
                  Text(
                    'Distributed Mode',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  _DetailRow(label: 'Role', value: device.role ?? 'Unknown'),
                  _DetailRow(label: 'Offset', value: '${device.offset} LEDs'),
                  _DetailRow(label: 'Virtual Strip Length', value: '${device.totalVirtualLeds} LEDs'),
                ],
                
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(context);
                      // Navigate to device control screen
                    },
                    icon: const Icon(Icons.tune),
                    label: const Text('Control Device'),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _InfoChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color? color;

  const _InfoChip({
    required this.icon,
    required this.label,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: (color ?? Theme.of(context).colorScheme.surfaceVariant).withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(fontSize: 12, color: color),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;

  const _DetailRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.grey,
                ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}
