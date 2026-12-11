
enum RiskLevel {
  normal,
  elevated,
  warning,
  critical,
  unknown,
}

class Station {
  final String id;
  final String name;
  final String city;

  final double upperLevel;
  final double lowerLevel;

  final String valve;
  final bool overflow;
  final int servo;
  final bool rising;

  final RiskLevel severity;
  final String message;
  final bool triggerAlarm;

  final List<double> history;
  final DateTime timestamp;
  final String dataSource;

  const Station({
    required this.id,
    required this.name,
    required this.city,
    required this.upperLevel,
    required this.lowerLevel,
    required this.valve,
    required this.overflow,
    required this.servo,
    required this.rising,
    required this.severity,
    required this.message,
    required this.triggerAlarm,
    required this.history,
    required this.timestamp,
    required this.dataSource,
  });

  bool get valveOpen => valve == 'OPEN';

  bool get isCritical =>
      severity == RiskLevel.critical;

  bool get isSimulation =>
      dataSource == 'SIMULATION';

  bool get isStale {
    final now = DateTime.now().toUtc();
    final received = timestamp.toUtc();
    final difference = now.difference(received);

    return difference.abs() > const Duration(seconds: 15);
  }
  String get riskLabel {
    switch (severity) {
      case RiskLevel.normal:
        return 'NORMAL';

      case RiskLevel.elevated:
        return 'RISQUE ÉLEVÉ';

      case RiskLevel.warning:
        return 'VIGILANCE';

      case RiskLevel.critical:
        return 'CRITIQUE';

      case RiskLevel.unknown:
        return 'INCONNU';
    }
  }

  factory Station.fromJson(Map<String, dynamic> json) {
    return Station(
      id: json['station_id'] as String,
      name: json['station_name'] as String,
      city: json['city'] as String,

      upperLevel: (json['upper'] as num).toDouble(),
      lowerLevel: (json['lower'] as num).toDouble(),

      valve: json['valve'] as String,
      overflow: json['overflow'] as bool,
      servo: (json['servo'] as num).toInt(),
      rising: json['rising'] as bool,

      severity: parseRisk(json['severity']),
      message: json['message'] as String,
      triggerAlarm: json['triggerAlarm'] as bool,

      history: (json['history'] as List)
          .map((value) => (value as num).toDouble())
          .toList(),

      timestamp: DateTime.parse(
        json['timestamp'] as String,
      ),

      dataSource:
          json['data_source'] as String? ?? 'UNKNOWN',
    );
  }

  static RiskLevel parseRisk(dynamic value) {
    switch (value) {
      case 'NORMAL':
        return RiskLevel.normal;

      case 'ELEVATED':
        return RiskLevel.elevated;

      case 'WARNING':
        return RiskLevel.warning;

      case 'CRITICAL':
        return RiskLevel.critical;

      default:
        return RiskLevel.unknown;
    }
  }
}
