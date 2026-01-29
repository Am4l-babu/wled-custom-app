import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/device_provider.dart';
import '../services/wled_api_client.dart';
import '../models/wled_device.dart';

class SegmentsScreen extends StatefulWidget {
  const SegmentsScreen({super.key});

  @override
  State<SegmentsScreen> createState() => _SegmentsScreenState();
}

class _SegmentsScreenState extends State<SegmentsScreen> {
  List<WLEDSegment> _segments = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSegments();
  }

  Future<void> _loadSegments() async {
    final deviceProvider = context.read<DeviceProvider>();
    if (deviceProvider.devices.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final firstDevice = deviceProvider.devices.first;
      final client = WLEDApiClient(ip: firstDevice.ip);
      final segments = await client.getSegments();
      setState(() {
        _segments = segments.where((s) => s.stop > 0).toList();
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print('Failed to load segments: $e');
    }
  }

  Future<void> _resetSegments() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Segments'),
        content: const Text('This will reset all segments to default. Continue?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Reset'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      final deviceProvider = context.read<DeviceProvider>();
      final firstDevice = deviceProvider.devices.first;
      final client = WLEDApiClient(ip: firstDevice.ip);
      await client.resetSegments();
      await _loadSegments();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Segments reset')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DeviceProvider>(
      builder: (context, deviceProvider, child) {
        if (deviceProvider.devices.isEmpty) {
          return const Center(child: Text('No devices available'));
        }

        if (_isLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            // Header
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome_mosaic,
                      color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Segments',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.refresh),
                    onPressed: _loadSegments,
                  ),
                ],
              ),
            ),

            // Segments list
            Expanded(
              child: _segments.isEmpty
                  ? const Center(child: Text('No segments configured'))
                  : ListView.builder(
                      padding: const EdgeInsets.all(16),
                      itemCount: _segments.length,
                      itemBuilder: (context, index) {
                        final segment = _segments[index];
                        return _SegmentCard(
                          segment: segment,
                          onRefresh: _loadSegments,
                        );
                      },
                    ),
            ),

            // Bottom buttons
            Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _resetSegments,
                      icon: const Icon(Icons.restore),
                      label: const Text('Reset Segments'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () {
                        // TODO: Add new segment
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Add segment - Coming soon')),
                        );
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('Add Segment'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SegmentCard extends StatelessWidget {
  final WLEDSegment segment;
  final VoidCallback onRefresh;

  const _SegmentCard({
    required this.segment,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final primaryColor = segment.colors.isNotEmpty
        ? Color.fromARGB(
            255,
            segment.colors[0][0],
            segment.colors[0][1],
            segment.colors[0][2],
          )
        : Colors.grey;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisOf: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: primaryColor,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        segment.name ?? 'Segment ${segment.id}',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        'LEDs ${segment.start}-${segment.stop - 1}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: segment.on,
                  onChanged: (value) async {
                    final device = context.read<DeviceProvider>().devices.first;
                    final client = WLEDApiClient(ip: device.ip);
                    final updated = WLEDSegment(
                      id: segment.id,
                      start: segment.start,
                      stop: segment.stop,
                      colors: segment.colors,
                      effectId: segment.effectId,
                      speed: segment.speed,
                      intensity: segment.intensity,
                      paletteId: segment.paletteId,
                      on: value,
                    );
                    await client.updateSegment(updated);
                    onRefresh();
                  },
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                _InfoChip(
                  icon: Icons.tungsten,
                  label: '${segment.stop - segment.start} LEDs',
                ),
                const SizedBox(width: 8),
                if (segment.reverse)
                  _InfoChip(
                    icon: Icons.flip,
                    label: 'Reversed',
                    color: Colors.blue,
                  ),
                if (segment.mirror)
                  _InfoChip(
                    icon: Icons.flip_camera_android,
                    label: 'Mirrored',
                    color: Colors.purple,
                  ),
              ],
            ),
          ],
        ),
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
        color: (color ?? Theme.of(context).colorScheme.surfaceVariant)
            .withOpacity(0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(fontSize: 12, color: color)),
        ],
      ),
    );
  }
}
