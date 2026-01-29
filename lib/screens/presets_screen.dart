import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/device_provider.dart';
import '../services/wled_api_client.dart';
import '../models/wled_device.dart';

class PresetsScreen extends StatefulWidget {
  const PresetsScreen({super.key});

  @override
  State<PresetsScreen> createState() => _PresetsScreenState();
}

class _PresetsScreenState extends State<PresetsScreen> {
  List<WLEDPreset> _presets = [];
  bool _isLoading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadPresets();
  }

  Future<void> _loadPresets() async {
    final deviceProvider = context.read<DeviceProvider>();
    if (deviceProvider.devices.isEmpty) {
      setState(() => _isLoading = false);
      return;
    }

    setState(() => _isLoading = true);

    try {
      final firstDevice = deviceProvider.devices.first;
      final client = WLEDApiClient(ip: firstDevice.ip);
      final presets = await client.getPresets();
      setState(() {
        _presets = presets;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      print('Failed to load presets: $e');
    }
  }

  Future<void> _loadPreset(int presetId) async {
    final deviceProvider = context.read<DeviceProvider>();
    final firstDevice = deviceProvider.devices.first;
    final client = WLEDApiClient(ip: firstDevice.ip);

    try {
      await client.loadPreset(presetId);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Loaded preset: ${_presets.firstWhere((p) => p.id == presetId).name}')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Failed to load preset')),
        );
      }
    }
  }

  Future<void> _saveCurrentAsPreset() async {
    final nameController = TextEditingController();
    final presetId = _presets.isEmpty ? 1 : _presets.last.id + 1;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Save Preset'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Preset Name',
                hintText: 'My Preset',
              ),
              autofocus: true,
            ),
            const SizedBox(height: 8),
            Text(
              'Will be saved as preset #$presetId',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (confirmed == true && nameController.text.isNotEmpty) {
      final deviceProvider = context.read<DeviceProvider>();
      final firstDevice = deviceProvider.devices.first;
      final client = WLEDApiClient(ip: firstDevice.ip);

      try {
        await client.savePreset(presetId, nameController.text);
        await _loadPresets();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Preset saved')),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to save preset')),
          );
        }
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

        final filteredPresets = _presets.where((preset) {
          if (_searchQuery.isEmpty) return true;
          return preset.name.toLowerCase().contains(_searchQuery.toLowerCase());
        }).toList();

        return Column(
          children: [
            // Header with search
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.bookmark,
                          color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Presets',
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.refresh),
                        onPressed: _loadPresets,
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    decoration: InputDecoration(
                      hintText: 'Search presets...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchQuery.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onChanged: (value) {
                      setState(() => _searchQuery = value);
                    },
                  ),
                ],
              ),
            ),

            // Presets list
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : filteredPresets.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.bookmark_border,
                                size: 64,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                _searchQuery.isEmpty
                                    ? 'No presets saved'
                                    : 'No presets found',
                                style: Theme.of(context).textTheme.titleMedium,
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: filteredPresets.length,
                          itemBuilder: (context, index) {
                            final preset = filteredPresets[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 12),
                              child: ListTile(
                                leading: CircleAvatar(
                                  child: Text('${preset.id}'),
                                ),
                                title: Text(preset.name),
                                trailing: preset.quickLoad
                                    ? Icon(
                                        Icons.star,
                                        color: Colors.amber,
                                        size: 20,
                                      )
                                    : null,
                                onTap: () => _loadPreset(preset.id),
                              ),
                            );
                          },
                        ),
            ),

            // Save button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton.icon(
                  onPressed: _saveCurrentAsPreset,
                  icon: const Icon(Icons.save),
                  label: const Text('Save Current State'),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
