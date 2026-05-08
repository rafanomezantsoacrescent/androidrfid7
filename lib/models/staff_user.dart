class StaffUser {
  final int id;
  final String firstName;
  final String lastName;
  final String email;
  final String roleName;
  final bool isActive;
  final String? profileImage; // Nouveau champ

  StaffUser({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.roleName,
    required this.isActive,
    this.profileImage,
  });

  String get fullName => '$firstName $lastName';

  factory StaffUser.fromJson(Map<String, dynamic> j) {
    String rName = '';
    final roleData = j['role'];
    if (roleData != null) {
      if (roleData is Map) {
        rName = (roleData['name'] ?? roleData['label'] ?? '').toString();
      } else {
        rName = roleData.toString();
      }
    }
    if (rName.isEmpty) {
      rName = (j['role_name'] ?? j['roleName'] ?? j['role_label'] ?? '').toString();
    }

    return StaffUser(
      id: int.tryParse(j['id']?.toString() ?? '0') ?? 0,
      firstName: j['first_name'] ?? j['firstName'] ?? '',
      lastName: j['last_name'] ?? j['lastName'] ?? '',
      email: j['email'] ?? '',
      roleName: rName,
      isActive: j['is_active'] ?? j['isActive'] ?? true,
      profileImage: j['profile_image']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'first_name': firstName,
    'last_name': lastName,
    'email': email,
    'role_name': roleName,
    'is_active': isActive,
    'profile_image': profileImage,
  };
}
