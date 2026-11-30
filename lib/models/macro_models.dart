class MacroStep {
  final String action; // 'tap', 'double_tap', 'long_press', 'rapid_tap', 'swipe', 'swipe_up', 'swipe_down', 'swipe_left', 'swipe_right', 'edge_back', 'key_back', 'key_home', 'key_recent', 'key_notif'
  final int x;
  final int y;
  final int endX;
  final int endY;
  final int durationMs;
  final int delayMs;
  final int repeatCount;
  final String description;

  MacroStep({
    required this.action,
    this.x = 540,
    this.y = 960,
    this.endX = 540,
    this.endY = 400,
    this.durationMs = 300,
    this.delayMs = 500,
    this.repeatCount = 1,
    required this.description,
  });

  MacroStep copyWith({
    String? action,
    int? x,
    int? y,
    int? endX,
    int? endY,
    int? durationMs,
    int? delayMs,
    int? repeatCount,
    String? description,
  }) {
    return MacroStep(
      action: action ?? this.action,
      x: x ?? this.x,
      y: y ?? this.y,
      endX: endX ?? this.endX,
      endY: endY ?? this.endY,
      durationMs: durationMs ?? this.durationMs,
      delayMs: delayMs ?? this.delayMs,
      repeatCount: repeatCount ?? this.repeatCount,
      description: description ?? this.description,
    );
  }

  Map<String, dynamic> toJson() => {
    'action': action,
    'x': x,
    'y': y,
    'endX': endX,
    'endY': endY,
    'durationMs': durationMs,
    'delayMs': delayMs,
    'repeatCount': repeatCount,
    'description': description,
  };

  factory MacroStep.fromJson(Map<String, dynamic> json) => MacroStep(
    action: json['action'] as String? ?? 'tap',
    x: (json['x'] as num?)?.toInt() ?? 540,
    y: (json['y'] as num?)?.toInt() ?? 960,
    endX: (json['endX'] as num?)?.toInt() ?? 540,
    endY: (json['endY'] as num?)?.toInt() ?? 400,
    durationMs: (json['durationMs'] as num?)?.toInt() ?? 300,
    delayMs: (json['delayMs'] as num?)?.toInt() ?? 500,
    repeatCount: (json['repeatCount'] as num?)?.toInt() ?? 1,
    description: json['description'] as String? ?? '',
  );
}

class SavedMacro {
  final String id;
  final String name;
  final String createdAt;
  final int loopCount;
  final double speed;
  final int screenWidth;
  final int screenHeight;
  final List<MacroStep> steps;
  final String filePath;

  SavedMacro({
    required this.id,
    required this.name,
    required this.createdAt,
    this.loopCount = 1,
    this.speed = 1.0,
    this.screenWidth = 720,
    this.screenHeight = 1640,
    required this.steps,
    this.filePath = '',
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'createdAt': createdAt,
    'loopCount': loopCount,
    'speed': speed,
    'screenWidth': screenWidth,
    'screenHeight': screenHeight,
    'steps': steps.map((s) => s.toJson()).toList(),
  };

  factory SavedMacro.fromJson(Map<String, dynamic> json, [String filePath = '']) => SavedMacro(
    id: json['id'] as String? ?? DateTime.now().millisecondsSinceEpoch.toString(),
    name: json['name'] as String? ?? 'Makro',
    createdAt: json['createdAt'] as String? ?? '',
    loopCount: (json['loopCount'] as num?)?.toInt() ?? 1,
    speed: (json['speed'] as num?)?.toDouble() ?? 1.0,
    screenWidth: (json['screenWidth'] as num?)?.toInt() ?? 720,
    screenHeight: (json['screenHeight'] as num?)?.toInt() ?? 1640,
    steps: (json['steps'] as List<dynamic>?)
            ?.map((e) => MacroStep.fromJson(e as Map<String, dynamic>))
            .toList() ??
        [],
    filePath: filePath,
  );
}

typedef TinyTaskStep = MacroStep;

class DeviceRunnerStatus {
  final String serial;
  String? assignedMacroName;
  SavedMacro? assignedMacro;
  bool isRunning;
  int currentLoop;
  int currentStep;
  bool shouldStop;
  int loopCount;
  double speed;

  DeviceRunnerStatus({
    required this.serial,
    this.assignedMacroName,
    this.assignedMacro,
    this.isRunning = false,
    this.currentLoop = 0,
    this.currentStep = 0,
    this.shouldStop = false,
    this.loopCount = 1,
    this.speed = 1.0,
  });
}
