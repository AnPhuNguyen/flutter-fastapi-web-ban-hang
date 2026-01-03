// File: shophub/lib/constants.dart
class ApiConstants {
  // FOR PC WEB (Chrome)
  static const String baseUrlWeb = "http://localhost:8000";

  // FOR ANDROID (same Wi-Fi network)
  static const String baseUrlAndroid = "http://192.168.1.11:8000"; // Replace with your PC's IP

  // Auto-detect or switch via build flavor / env
  static String get baseUrl {
    // Simple way: use different flavors or manually change
    return const String.fromEnvironment('API_URL', defaultValue: baseUrlWeb);
  }
}