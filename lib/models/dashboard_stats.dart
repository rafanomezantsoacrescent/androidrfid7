class DashboardStats {
  final int totalAuthorizedUsers;
  final int activeUsers;
  final int expiredUsers;
  final int totalRfidCards;
  final int availableCards;
  final int assignedCards;
  final int abnormalCards;
  final int totalDevices;
  final int activeDevices;
  final int inactiveDevices;
  final int todayAccess;
  final int todayGranted;
  final int todayDenied;
  final int todayIgnored;
  final int todayEntries;
  final int activeAssignments;
  final int expiredAssignments;

  DashboardStats({
    required this.totalAuthorizedUsers,
    required this.activeUsers,
    required this.expiredUsers,
    required this.totalRfidCards,
    required this.availableCards,
    required this.assignedCards,
    required this.abnormalCards,
    required this.totalDevices,
    required this.activeDevices,
    required this.inactiveDevices,
    required this.todayAccess,
    required this.todayGranted,
    required this.todayDenied,
    required this.todayIgnored,
    required this.todayEntries,
    required this.activeAssignments,
    required this.expiredAssignments,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> j) => DashboardStats(
    totalAuthorizedUsers: int.tryParse(j['total_authorized_users']?.toString() ?? '0') ?? 0,
    activeUsers: int.tryParse(j['active_authorized_users']?.toString() ?? '0') ?? 0,
    expiredUsers: int.tryParse(j['expired_users']?.toString() ?? '0') ?? 0,
    totalRfidCards: int.tryParse(j['total_rfid_cards']?.toString() ?? '0') ?? 0,
    availableCards: int.tryParse(j['available_cards']?.toString() ?? '0') ?? 0,
    assignedCards: int.tryParse(j['assigned_cards']?.toString() ?? '0') ?? 0,
    abnormalCards: int.tryParse(j['abnormal_cards']?.toString() ?? '0') ?? 0,
    totalDevices: int.tryParse(j['total_devices']?.toString() ?? '0') ?? 0,
    activeDevices: int.tryParse(j['active_devices']?.toString() ?? '0') ?? 0,
    inactiveDevices: int.tryParse(j['inactive_devices']?.toString() ?? '0') ?? 0,
    todayAccess: (int.tryParse(j['granted_today']?.toString() ?? '0') ?? 0) +
                 (int.tryParse(j['denied_today']?.toString() ?? '0') ?? 0) +
                 (int.tryParse(j['ignored_today']?.toString() ?? '0') ?? 0),
    todayGranted: int.tryParse(j['granted_today']?.toString() ?? '0') ?? 0,
    todayDenied: int.tryParse(j['denied_today']?.toString() ?? '0') ?? 0,
    todayIgnored: int.tryParse(j['ignored_today']?.toString() ?? '0') ?? 0,
    todayEntries: int.tryParse(j['entries_today']?.toString() ?? '0') ?? 0,
    activeAssignments: int.tryParse(j['active_assignments']?.toString() ?? '0') ?? 0,
    expiredAssignments: int.tryParse(j['expired_assignments']?.toString() ?? '0') ?? 0,
  );

  factory DashboardStats.mock() => DashboardStats(
    totalAuthorizedUsers: 0, activeUsers: 0, expiredUsers: 0,
    totalRfidCards: 0, availableCards: 0, assignedCards: 0, abnormalCards: 0,
    totalDevices: 0, activeDevices: 0, inactiveDevices: 0,
    todayAccess: 0, todayGranted: 0, todayDenied: 0, todayIgnored: 0, todayEntries: 0,
    activeAssignments: 0, expiredAssignments: 0,
  );
}
