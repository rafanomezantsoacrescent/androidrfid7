// lib/config/app_config.dart

class AppConfig {
  /// Basculez cette variable sur 'true' pour le développement local
  /// et sur 'false' pour utiliser le serveur Render en ligne.
  static const bool useLocal = false;
  static const String localUrl = 'http://192.168.0.250:8000';

  /// URL du serveur de production
  static const String prodUrl = 'https://rfid-door-platform.onrender.com';

  static const String baseUrl = useLocal ? localUrl : prodUrl;
  static const String apiBase = '$baseUrl/api';

  // Routes web (compatibilité session)
  static const String loginUrl = '$baseUrl/login';
  static const String dashboardUrl = '$baseUrl/dashboard';

  // API ESP32
  static const String esp32AccessUrl = '$apiBase/esp32/access/check';
  static const String esp32EnrollmentUrl = '$apiBase/esp32/enrollment/scan';

  // Couleurs de statut
  static const Map<String, int> statusColors = {
    'granted': 0xFF22C55E,
    'denied': 0xFFEF4444,
    'ignored': 0xFF94A3B8,
    'active': 0xFF22C55E,
    'expired': 0xFFF59E0B,
    'unassigned': 0xFF94A3B8,
    'revoked': 0xFFEF4444,
    'available': 0xFF22C55E,
    'assigned': 0xFF3B82F6,
    'lost': 0xFFF59E0B,
    'blocked': 0xFFEF4444,
    'damaged': 0xFF8B5CF6,
    'inactive': 0xFF94A3B8,
  };
}
