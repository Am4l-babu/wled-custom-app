import 'package:equatable/equatable.dart';

/// Represents a WLED device on the network
class WLEDDevice extends Equatable {
  final String ip;
  final String name;
  final int ledCount;
  final bool online;
  final int? rssi;
  final String? version;
  final bool distributedCapable;
  
  // Distributed mode settings
  final bool distributedEnabled;
  final String? role;
  final int offset;
  final int totalVirtualLeds;

  const WLEDDevice({
    required this.ip,
    required this.name,
    required this.ledCount,
    this.online = false,
    this.rssi,
    this.version,
    this.distributedCapable = false,
    this.distributedEnabled = false,
    this.role,
    this.offset = 0,
    this.totalVirtualLeds = 0,
  });

  WLEDDevice copyWith({
    String? ip,
    String? name,
    int? ledCount,
    bool? online,
    int? rssi,
    String? version,
    bool? distributedCapable,
    bool? distributedEnabled,
    String? role,
    int? offset,
    int? totalVirtualLeds,
  }) {
    return WLEDDevice(
      ip: ip ?? this.ip,
      name: name ?? this.name,
      ledCount: ledCount ?? this.ledCount,
      online: online ?? this.online,
      rssi: rssi ?? this.rssi,
      version: version ?? this.version,
      distributedCapable: distributedCapable ?? this.distributedCapable,
      distributedEnabled: distributedEnabled ?? this.distributedEnabled,
      role: role ?? this.role,
      offset: offset ?? this.offset,
      totalVirtualLeds: totalVirtualLeds ?? this.totalVirtualLeds,
    );
  }

  factory WLEDDevice.fromJson(Map<String, dynamic> json, String ip) {
    final info = json['info'] ?? {};
    final leds = info['leds'] ?? {};
    final distributed = json['distributed'];
    
    return WLEDDevice(
      ip: ip,
      name: info['name'] ?? 'WLED Device',
      ledCount: leds['count'] ?? 30,
      version: info['ver'] ?? 'Unknown',
      rssi: info['wifi']?['rssi'],
      distributedCapable: distributed != null,
      distributedEnabled: distributed?['enabled'] ?? false,
      role: distributed?['role'],
      offset: distributed?['offset'] ?? 0,
      totalVirtualLeds: distributed?['virtualLeds'] ?? 0,
    );
  }

  @override
  List<Object?> get props => [
        ip,
        name,
        ledCount,
        online,
        rssi,
        version,
        distributedCapable,
        distributedEnabled,
        role,
        offset,
        totalVirtualLeds,
      ];
}

/// Represents the current state of a WLED device
class WLEDState {
  final bool on;
  final int brightness;
  final int effectId;
  final int paletteId;
  final int speed;
  final int intensity;
  final List<int> primaryColor;
  final List<int> secondaryColor;

  const WLEDState({
    required this.on,
    required this.brightness,
    required this.effectId,
    required this.paletteId,
    required this.speed,
    required this.intensity,
    required this.primaryColor,
    required this.secondaryColor,
  });

  factory WLEDState.fromJson(Map<String, dynamic> json) {
    final state = json['state'] ?? {};
    final seg = (state['seg'] as List?)?.first ?? {};
    final col = seg['col'] as List? ?? [];
    
    return WLEDState(
      on: state['on'] ?? false,
      brightness: state['bri'] ?? 128,
      effectId: seg['fx'] ?? 0,
      paletteId: seg['pal'] ?? 0,
      speed: seg['sx'] ?? 128,
      intensity: seg['ix'] ?? 128,
      primaryColor: col.isNotEmpty ? List<int>.from(col[0] ?? [255, 160, 0]) : [255, 160, 0],
      secondaryColor: col.length > 1 ? List<int>.from(col[1] ?? [0, 0, 0]) : [0, 0, 0],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'on': on,
      'bri': brightness,
      'seg': [
        {
          'fx': effectId,
          'sx': speed,
          'ix': intensity,
          'pal': paletteId,
          'col': [primaryColor, secondaryColor],
        }
      ],
    };
  }
}

/// Represents an available WLED effect
class WLEDEffect {
  final int id;
  final String name;
  final bool distributedCapable;

  const WLEDEffect({
    required this.id,
    required this.name,
    this.distributedCapable = false,
  });
}

/// Represents a WLED segment
class WLEDSegment extends Equatable {
  final int id;
  final int start;
  final int stop;
  final int grouping;
  final int spacing;
  final int offset;
  final List<List<int>> colors;
  final int effectId;
  final int speed;
  final int intensity;
  final int paletteId;
  final bool on;
  final bool reverse;
  final bool mirror;
  final String? name;

  const WLEDSegment({
    required this.id,
    required this.start,
    required this.stop,
    this.grouping = 1,
    this.spacing = 0,
    this.offset = 0,
    required this.colors,
    required this.effectId,
    required this.speed,
    required this.intensity,
    required this.paletteId,
    this.on = true,
    this.reverse = false,
    this.mirror = false,
    this.name,
  });

  factory WLEDSegment.fromJson(Map<String, dynamic> json, int index) {
    final col = json['col'] as List? ?? [];
    final colors = col.map((c) => List<int>.from(c ?? [0, 0, 0])).toList();
    if (colors.isEmpty) colors.add([255, 160, 0]);

    return WLEDSegment(
      id: json['id'] ?? index,
      start: json['start'] ?? 0,
      stop: json['stop'] ?? 0,
      grouping: json['grp'] ?? 1,
      spacing: json['spc'] ?? 0,
      offset: json['of'] ?? 0,
      colors: colors,
      effectId: json['fx'] ?? 0,
      speed: json['sx'] ?? 128,
      intensity: json['ix'] ?? 128,
      paletteId: json['pal'] ?? 0,
      on: json['on'] ?? true,
      reverse: json['rev'] ?? false,
      mirror: json['mi'] ?? false,
      name: json['n'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'start': start,
      'stop': stop,
      'grp': grouping,
      'spc': spacing,
      'of': offset,
      'col': colors,
      'fx': effectId,
      'sx': speed,
      'ix': intensity,
      'pal': paletteId,
      'on': on,
      'rev': reverse,
      'mi': mirror,
      if (name != null) 'n': name,
    };
  }

  @override
  List<Object?> get props => [
        id,
        start,
        stop,
        grouping,
        spacing,
        offset,
        colors,
        effectId,
        speed,
        intensity,
        paletteId,
        on,
        reverse,
        mirror,
        name,
      ];
}

/// Represents a WLED preset
class WLEDPreset extends Equatable {
  final int id;
  final String name;
  final bool quickLoad;

  const WLEDPreset({
    required this.id,
    required this.name,
    this.quickLoad = false,
  });

  factory WLEDPreset.fromJson(int id, dynamic data) {
    if (data is String) {
      return WLEDPreset(id: id, name: data);
    } else if (data is Map) {
      return WLEDPreset(
        id: id,
        name: data['n'] ?? 'Preset $id',
        quickLoad: data['ql'] ?? false,
      );
    }
    return WLEDPreset(id: id, name: 'Preset $id');
  }

  @override
  List<Object?> get props => [id, name, quickLoad];
}

/// Quick color presets
class QuickColor {
  final String name;
  final int r;
  final int g;
  final int b;

  const QuickColor({
    required this.name,
    required this.r,
    required this.g,
    required this.b,
  });

  static const List<QuickColor> presets = [
    QuickColor(name: 'Red', r: 255, g: 0, b: 0),
    QuickColor(name: 'Orange', r: 255, g: 160, b: 0),
    QuickColor(name: 'Yellow', r: 255, g: 200, b: 0),
    QuickColor(name: 'Warm White', r: 255, g: 224, b: 160),
    QuickColor(name: 'White', r: 255, g: 255, b: 255),
    QuickColor(name: 'Magenta', r: 255, g: 0, b: 255),
    QuickColor(name: 'Blue', r: 0, g: 0, b: 255),
    QuickColor(name: 'Cyan', r: 0, g: 255, b: 200),
    QuickColor(name: 'Green', r: 8, g: 255, b: 0),
    QuickColor(name: 'Black', r: 0, g: 0, b: 0),
  ];
}
