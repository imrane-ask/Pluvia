
import 'package:shared_preferences/shared_preferences.dart';

class ServerConfig {
  static const String hostKey = 'server_host';
  static const String portKey = 'server_port';

  static Future<void> save({
    required String host,
    required int port,
  }) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(hostKey, host.trim());
    await prefs.setInt(portKey, port);
  }

  static Future<String> getHost() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString(hostKey) ?? '';
  }

  static Future<int> getPort() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getInt(portKey) ?? 1880;
  }
}
