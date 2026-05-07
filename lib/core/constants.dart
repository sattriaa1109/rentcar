class AppConstants {
  // Base URL
  static const String baseUrl = 'http://localhost:8081/api/v1';
  // static const String baseUrl = 'http://10.0.2.2:8081/api/v1'; // Android emulator
  // static const String baseUrl = 'http://192.168.x.x:8081/api/v1'; // device fisik

  // Colors
  static const int primaryColorValue = 0xFF0F172A;
  static const int accentColorValue = 0xFF3B82F6;
  static const int successColorValue = 0xFF10B981;
  static const int warningColorValue = 0xFFF59E0B;
  static const int errorColorValue = 0xFFEF4444;
  static const int bgColorValue = 0xFFF8FAFC;
  static const int cardColorValue = 0xFFFFFFFF;
  static const int textSecondaryValue = 0xFF64748B;

  // SharedPreferences keys
  static const String tokenKey = 'auth_token';
  static const String userKey = 'user_data';
  static const String roleKey = 'user_role';
}
