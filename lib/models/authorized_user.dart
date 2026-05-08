class AuthorizedUser {
  final int id;
  final String firstName;
  final String lastName;
  final String? gender;
  final String? phone;
  final String? email;
  final String? referenceCode;
  final DateTime? validFrom;
  final DateTime? validUntil;
  final bool isActive;
  final String? notes;
  final String? profileImage; // URL ou Base64
  final DateTime? deletedAt;
  final DateTime createdAt;
  final DateTime updatedAt;

  AuthorizedUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    this.gender,
    this.phone,
    this.email,
    this.referenceCode,
    this.validFrom,
    this.validUntil,
    required this.isActive,
    this.notes,
    this.profileImage,
    this.deletedAt,
    required this.createdAt,
    required this.updatedAt,
  });

  String get fullName => '$firstName $lastName';

  factory AuthorizedUser.fromJson(Map<String, dynamic> j) => AuthorizedUser(
    id: int.tryParse(j['id']?.toString() ?? '0') ?? 0,
    firstName: j['first_name'] ?? j['firstName'] ?? '',
    lastName: j['last_name'] ?? j['lastName'] ?? '',
    gender: j['gender']?.toString(),
    phone: j['phone']?.toString(),
    email: j['email']?.toString(),
    referenceCode: j['reference_code'] ?? j['referenceCode']?.toString(),
    validFrom: j['valid_from'] != null ? DateTime.tryParse(j['valid_from'].toString()) : null,
    validUntil: j['valid_until'] != null ? DateTime.tryParse(j['valid_until'].toString()) : null,
    isActive: j['is_active'] ?? j['isActive'] ?? true,
    notes: j['notes']?.toString(),
    profileImage: j['profile_image']?.toString(),
    deletedAt: j['deleted_at'] != null ? DateTime.tryParse(j['deleted_at'].toString()) : null,
    createdAt: DateTime.tryParse(j['created_at']?.toString() ?? '') ?? DateTime.now(),
    updatedAt: DateTime.tryParse(j['updated_at']?.toString() ?? '') ?? DateTime.now(),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'first_name': firstName,
    'last_name': lastName,
    'gender': gender,
    'phone': phone,
    'email': email,
    'reference_code': referenceCode,
    'valid_from': validFrom?.toIso8601String(),
    'valid_until': validUntil?.toIso8601String(),
    'is_active': isActive,
    'notes': notes,
    'profile_image': profileImage,
  };
}
