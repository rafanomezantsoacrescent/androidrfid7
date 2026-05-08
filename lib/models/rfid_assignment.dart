import 'rfid_card.dart';
import 'authorized_user.dart';

class RfidAssignment {
  final int id;
  final int rfidCardId;
  final int authorizedUserId;
  final int assignedByStaffId;
  final DateTime assignedAt;
  final DateTime? expiredAt;
  final DateTime? unassignedAt;
  final String status;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  final RfidCard? rfidCard;
  final AuthorizedUser? authorizedUser;

  RfidAssignment({
    required this.id,
    required this.rfidCardId,
    required this.authorizedUserId,
    required this.assignedByStaffId,
    required this.assignedAt,
    this.expiredAt,
    this.unassignedAt,
    required this.status,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
    this.rfidCard,
    this.authorizedUser,
  });

  factory RfidAssignment.fromJson(Map<String, dynamic> j) => RfidAssignment(
    id: int.tryParse(j['id']?.toString() ?? '0') ?? 0,
    rfidCardId: int.tryParse(j['rfid_card_id']?.toString() ?? '0') ?? 0,
    authorizedUserId: int.tryParse(j['authorized_user_id']?.toString() ?? '0') ?? 0,
    assignedByStaffId: int.tryParse(j['assigned_by_staff_id']?.toString() ?? '0') ?? 0,
    assignedAt: DateTime.tryParse(j['assigned_at']?.toString() ?? '') ?? DateTime.now(),
    expiredAt: j['expired_at'] != null ? DateTime.tryParse(j['expired_at'].toString()) : null,
    unassignedAt: j['unassigned_at'] != null ? DateTime.tryParse(j['unassigned_at'].toString()) : null,
    status: j['status']?.toString() ?? 'active',
    notes: j['notes']?.toString(),
    createdAt: DateTime.tryParse(j['created_at']?.toString() ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse(j['updated_at']?.toString() ?? '') ?? DateTime.now(),
    rfidCard: j['rfid_card'] != null ? RfidCard.fromJson(j['rfid_card']) : null,
    authorizedUser: j['authorized_user'] != null
        ? AuthorizedUser.fromJson(j['authorized_user'])
        : null,
  );
}
