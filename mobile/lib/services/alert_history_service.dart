
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/station.dart';

class AlertHistoryService {
  static const String _key = 'pluvia_alert_history';

  static Future<List<Map<String, dynamic>>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);

    if (raw == null) return [];

    final decoded = jsonDecode(raw) as List;

    return decoded
        .map((item) => Map<String, dynamic>.from(item))
        .toList();
  }

  static Future<void> save(
    List<Map<String, dynamic>> alerts,
  ) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _key,
      jsonEncode(alerts),
    );
  }

  static Future<String> add(Station station) async {
    final alerts = await load();

    final id = DateTime.now()
        .microsecondsSinceEpoch
        .toString();

    alerts.insert(0, {
      'id': id,
      'station_id': station.id,
      'station_name': station.name,
      'upper': station.upperLevel,
      'lower': station.lowerLevel,
      'severity': 'CRITICAL',
      'message': station.message,
      'source': station.dataSource,
      'timestamp': station.timestamp.toIso8601String(),
      'acknowledged': false,
      'acknowledged_at': null,
    });

    // Keep the most recent 200 incidents.
    if (alerts.length > 200) {
      alerts.removeRange(200, alerts.length);
    }

    await save(alerts);

    return id;
  }

  static Future<void> acknowledge(String id) async {
    final alerts = await load();

    for (final alert in alerts) {
      if (alert['id'] == id) {
        alert['acknowledged'] = true;
        alert['acknowledged_at'] =
            DateTime.now().toIso8601String();
        break;
      }
    }

    await save(alerts);
  }
}
