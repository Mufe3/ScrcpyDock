class DeviceInfo {
  final String serial;
  final String model;
  final String state;
  final bool isWifi;

  DeviceInfo({
    required this.serial,
    required this.model,
    required this.state,
    required this.isWifi,
  });

  String get displayName => model.isNotEmpty ? '$model ($serial)' : serial;
}
