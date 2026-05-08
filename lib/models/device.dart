class Device {
  final int id;
  final String deviceName;
  final String deviceCode;
  final String? location;
  final bool isActive;
  final DateTime? lastSeenAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  Device({
    required this.id,
    required this.deviceName,
    required this.deviceCode,
    this.location,
    required this.isActive,
    this.lastSeenAt,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Device.fromJson(Map<String, dynamic> j) => Device(
    id: int.tryParse(j['id']?.toString() ?? '0') ?? 0,
    deviceName: j['device_name'] ?? j['deviceName'] ?? '',
    deviceCode: j['device_code'] ?? j['deviceCode'] ?? '',
    location: j['location']?.toString(),
    isActive: j['is_active'] ?? j['isActive'] ?? true,
    lastSeenAt: j['last_seen_at'] != null ? DateTime.tryParse(j['last_seen_at'].toString()) : null,
    createdAt: DateTime.tryParse(j['created_at']?.toString() ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse(j['updated_at']?.toString() ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'device_name': deviceName,
    'device_code': deviceCode,
    'location': location,
    'is_active': isActive,
  };
}
