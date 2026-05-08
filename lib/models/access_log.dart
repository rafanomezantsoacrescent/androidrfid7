import 'device.dart';
import 'authorized_user.dart';

class AccessLog {
  final int id;
  final int deviceId;
  final int? rfidCardId;
  final int? authorizedUserId;
  final int? assignmentId;
  final String uidScanned;
  final String accessStatus;
  final String? accessDirection;
  final String? reason;
  final DateTime scannedAt;
  final bool doorOpened;
  final DateTime createdAt;

  final Device? device;
  final AuthorizedUser? authorizedUser;

  AccessLog({
    required this.id,
    required this.deviceId,
    this.rfidCardId,
    this.authorizedUserId,
    this.assignmentId,
    required this.uidScanned,
    required this.accessStatus,
    this.accessDirection,
    this.reason,
    required this.scannedAt,
    required this.doorOpened,
    required this.createdAt,
    this.device,
    this.authorizedUser,
  });

  factory AccessLog.fromJson(Map<String, dynamic> j) => AccessLog(
    id: int.tryParse(j['id']?.toString() ?? '0') ?? 0,
    deviceId: int.tryParse(j['device_id']?.toString() ?? '0') ?? 0,
    rfidCardId: j['rfid_card_id'] != null ? int.tryParse(j['rfid_card_id'].toString()) : null,
    authorizedUserId: j['authorized_user_id'] != null ? int.tryParse(j['authorized_user_id'].toString()) : null,
    assignmentId: j['assignment_id'] != null ? int.tryParse(j['assignment_id'].toString()) : null,
    uidScanned: j['uid_scanned']?.toString() ?? '',
    accessStatus: j['access_status']?.toString() ?? '',
    accessDirection: j['access_direction']?.toString(),
    reason: j['reason']?.toString(),
    scannedAt: DateTime.tryParse(j['scanned_at']?.toString() ?? '') ?? DateTime.now(),
    doorOpened: j['door_opened'] ?? false,
    createdAt: DateTime.tryParse(j['created_at']?.toString() ?? '') ?? DateTime.now(),
    device: j['device'] != null ? Device.fromJson(j['device']) : null,
    authorizedUser: j['authorized_user'] != null
        ? AuthorizedUser.fromJson(j['authorized_user'])
        : null,
  );
}
