class RfidCard {
  final int id;
  final String uid;
  final String? cardLabel;
  final String status;
  final DateTime? issuedAt;
  final String? notes;
  final DateTime createdAt;
  final DateTime updatedAt;

  RfidCard({
    required this.id,
    required this.uid,
    this.cardLabel,
    required this.status,
    this.issuedAt,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  factory RfidCard.fromJson(Map<String, dynamic> j) => RfidCard(
    id: int.tryParse(j['id']?.toString() ?? '0') ?? 0,
    uid: j['uid']?.toString() ?? '',
    cardLabel: j['card_label'] ?? j['cardLabel']?.toString(),
    status: j['status']?.toString() ?? 'available',
    issuedAt: j['issued_at'] != null ? DateTime.tryParse(j['issued_at'].toString()) : null,
    notes: j['notes']?.toString(),
    createdAt: DateTime.tryParse(j['created_at']?.toString() ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse(j['updated_at']?.toString() ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'uid': uid,
    'card_label': cardLabel,
    'status': status,
    'issued_at': issuedAt?.toIso8601String(),
    'notes': notes,
  };
}
