
import 'dart:async';

import '../models/station.dart';
import 'api_service.dart';
import 'server_config.dart';

class StationMonitor {
  static final StreamController<Station> _controller =
      StreamController<Station>.broadcast();

  static Station? latestStation;

  static bool _running = false;

  static Stream<Station> watch() {
    start();
    return _controller.stream;
  }

  static void start() {
    if (_running) return;

    _running = true;
    _poll();
  }

  static Future<void> _poll() async {
    while (_running) {
      try {
        final host = await ServerConfig.getHost();
        final port = await ServerConfig.getPort();

        if (host.isEmpty) {
          throw Exception(
            'Serveur non configuré. Consultez les réglages.',
          );
        }

        final api = ApiService(
          host: host,
          port: port,
        );

        final station = await api.fetchStation();

        latestStation = station;

        _controller.add(station);

      } catch (error) {
        latestStation = null;
        _controller.addError(error);
      }

      await Future<void>.delayed(
        const Duration(seconds: 2),
      );
    }
  }
}
