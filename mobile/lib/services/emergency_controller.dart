
import '../models/station.dart';

import 'alarm_service.dart';
import 'alert_history_service.dart';

class EmergencyController {
  static bool _incidentActive = false;
  static bool _acknowledged = false;

  static String? _source;
  static String? _currentAlertId;

  static bool get incidentActive => _incidentActive;
  static bool get acknowledged => _acknowledged;
  static String? get currentAlertId => _currentAlertId;

  static Future<bool> process(Station station) async {
    if (station.isStale) {
      return false;
    }

    if (station.dataSource != 'REAL' &&
        station.dataSource != 'SIMULATION') {
      return false;
    }

    if (_source != station.dataSource) {
      await reset();
      _source = station.dataSource;
    }

    if (!station.isCritical) {
      if (_incidentActive &&
          station.severity != RiskLevel.unknown) {
        await reset();
      }
      return false;
    }

    if (_incidentActive) {
      return false;
    }

    _incidentActive = true;
    _acknowledged = false;

    // Create an incident in persistent storage.
    try {
      _currentAlertId =
          await AlertHistoryService.add(station);
    } catch (_) {
      _currentAlertId = null;
    }

    // Activate sound and vibration.
    try {
      await AlarmService.startAlarm();
    } catch (_) {
      // Preserve visual alerts if audio fails.
    }

    return true;
  }

  static Future<void> acknowledge({
    String? alertId,
  }) async {
    final id = alertId ?? _currentAlertId;

    if (id != null) {
      await AlertHistoryService.acknowledge(id);
    }

    if (id == _currentAlertId) {
      _acknowledged = true;
      await AlarmService.stopAlarm();
    }
  }

  static Future<void> silence() async {
    await AlarmService.stopAlarm();
  }

  static Future<void> reset() async {
    _incidentActive = false;
    _acknowledged = false;
    _currentAlertId = null;

    await AlarmService.stopAlarm();
  }
}
