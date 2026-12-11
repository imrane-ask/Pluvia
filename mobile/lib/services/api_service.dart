
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../models/station.dart';

class ApiService {
  final String host;
  final int port;

  const ApiService({
    required this.host,
    this.port = 1880,
  });

  Future<Station> fetchStation() async {
    final uri = Uri(
      scheme: 'http',
      host: host.trim(),
      port: port,
      path: '/api/stations/MRK-ISSIL-01',
    );

    final response = await http.get(
      uri,
      headers: {
        'Accept': 'application/json',
      },
    ).timeout(
      const Duration(seconds: 5),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body)
          as Map<String, dynamic>;

      return Station.fromJson(data);
    }

    if (response.statusCode == 503) {
      throw Exception(
        'Aucune mesure disponible sur le serveur.',
      );
    }

    throw Exception(
      'Erreur serveur : ${response.statusCode}',
    );
  }

  Future<bool> testConnection() async {
    try {
      await fetchStation();
      return true;
    } catch (_) {
      return false;
    }
  }
}
