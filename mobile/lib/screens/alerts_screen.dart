
import 'package:material_ui/material_ui.dart';

import '../services/alert_history_service.dart';
import '../theme/app_theme.dart';

class AlertsScreen extends StatefulWidget {
  const AlertsScreen({super.key});

  @override
  State<AlertsScreen> createState() => _AlertsScreenState();
}

class _AlertsScreenState extends State<AlertsScreen> {
  List<Map<String, dynamic>> alerts = [];

  bool loading = true;
  String? error;

  @override
  void initState() {
    super.initState();
    loadAlerts();
  }

  Future<void> loadAlerts() async {
    try {
      final result = await AlertHistoryService.load();

      if (!mounted) return;

      setState(() {
        alerts = result;
        loading = false;
        error = null;
      });
    } catch (_) {
      if (!mounted) return;

      setState(() {
        loading = false;
        error = "Impossible de charger l'historique.";
      });
    }
  }

  String formatDate(String value) {
    final date = DateTime.parse(value).toLocal();

    String two(int n) => n.toString().padLeft(2, '0');

    return '${two(date.day)}/${two(date.month)}/${date.year}'
        ' • ${two(date.hour)}:${two(date.minute)}:'
        '${two(date.second)}';
  }

  @override
  Widget build(BuildContext context) {
    final acknowledged = alerts
        .where((a) => a['acknowledged'] == true)
        .length;

    if (loading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    return RefreshIndicator(
      onRefresh: loadAlerts,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  "Centre d'alertes",
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              IconButton(
                onPressed: loadAlerts,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),

          const Text(
            'Historique des incidents hydrauliques',
            style: TextStyle(
              color: AppTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Expanded(
                child: stat(
                  'Total',
                  alerts.length,
                  AppTheme.primary,
                ),
              ),
              Expanded(
                child: stat(
                  'Non acquittées',
                  alerts.length - acknowledged,
                  AppTheme.critical,
                ),
              ),
              Expanded(
                child: stat(
                  'Acquittées',
                  acknowledged,
                  AppTheme.primary,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          if (error != null)
            Text(error!),

          if (alerts.isEmpty && error == null)
            const Padding(
              padding: EdgeInsets.all(30),
              child: Column(
                children: [
                  Icon(
                    Icons.notifications_none,
                    size: 65,
                    color: AppTheme.primary,
                  ),
                  SizedBox(height: 16),
                  Text('Aucune alerte enregistrée'),
                ],
              ),
            ),

          ...alerts.map(alertCard),

          const SizedBox(height: 20),

          const Text(
            'Historique enregistré localement',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: AppTheme.textSecondary,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget stat(String label, int value, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            Text(
              '$value',
              style: TextStyle(
                fontSize: 28,
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 11),
            ),
          ],
        ),
      ),
    );
  }

  Widget alertCard(Map<String, dynamic> alert) {
    final acknowledged = alert['acknowledged'] == true;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.warning_amber_rounded,
                  color: AppTheme.critical,
                ),
                SizedBox(width: 8),
                Text(
                  'ALERTE CRITIQUE',
                  style: TextStyle(
                    color: AppTheme.critical,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text(
              alert['station_name'].toString(),
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),

            Text(
              formatDate(alert['timestamp'].toString()),
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 8),

            Text(
              alert['source'] == 'SIMULATION'
                  ? 'SIMULATION — TEST'
                  : 'ARDUINO PHYSIQUE',
              style: const TextStyle(
                color: AppTheme.primary,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),

            const Divider(),

            Text(
              'Drain principal : '
              '${alert['upper']} cm',
            ),

            const SizedBox(height: 5),

            Text(
              'Bassin de réserve : '
              '${alert['lower']} cm',
            ),

            const SizedBox(height: 10),

            Text(alert['message'].toString()),

            const Divider(),

            Row(
              children: [
                Icon(
                  acknowledged
                      ? Icons.check_circle
                      : Icons.access_time,
                  color: acknowledged
                      ? AppTheme.primary
                      : AppTheme.critical,
                ),
                const SizedBox(width: 8),
                Text(
                  acknowledged
                      ? 'Acquittée'
                      : 'Non acquittée',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
