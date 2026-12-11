
import 'package:material_ui/material_ui.dart';

import '../models/station.dart';
import '../services/station_monitor.dart';
import '../theme/app_theme.dart';
import '../widgets/drain_digital_twin.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() =>
      _DashboardScreenState();
}

class _DashboardScreenState
    extends State<DashboardScreen> {

  late Stream<Station> stationStream;

  @override
  void initState() {
    super.initState();
    stationStream = StationMonitor.watch();
  }

  void reconnect() {
    setState(() {
      stationStream = StationMonitor.watch();
    });
  }

  Color riskColor(RiskLevel severity) {
    switch (severity) {
      case RiskLevel.normal:
        return AppTheme.normal;

      case RiskLevel.elevated:
        return AppTheme.elevated;

      case RiskLevel.warning:
        return AppTheme.warning;

      case RiskLevel.critical:
        return AppTheme.critical;

      case RiskLevel.unknown:
        return AppTheme.offline;
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Station>(
      stream: stationStream,
      initialData: StationMonitor.latestStation,
      builder: (context, snapshot) {

        if (snapshot.hasError) {
          return connectionError(
            snapshot.error.toString(),
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: Column(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(
                  color: AppTheme.primary,
                ),
                SizedBox(height: 20),
                Text('Connexion à Node-RED...'),
              ],
            ),
          );
        }

        final station = snapshot.data!;

        if (station.isStale) {
          return connectionError(
            'Les dernières mesures sont obsolètes.',
          );
        }

        return buildDashboard(station);
      },
    );
  }

  Widget connectionError(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.wifi_off,
              size: 65,
              color: AppTheme.offline,
            ),

            const SizedBox(height: 20),

            const Text(
              'DONNÉES INDISPONIBLES',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: AppTheme.warning,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
              ),
            ),

            const SizedBox(height: 24),

            FilledButton.icon(
              onPressed: reconnect,
              icon: const Icon(Icons.refresh),
              label: const Text('Réessayer'),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildDashboard(Station station) {
    final color = riskColor(station.severity);

    final sourceLabel = station.isSimulation
        ? 'MODE SIMULATION'
        : station.dataSource == 'REAL'
            ? 'ARDUINO PHYSIQUE'
            : 'SOURCE INCONNUE';

    final time = station.timestamp
        .toLocal()
        .toString()
        .substring(11, 19);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment:
            CrossAxisAlignment.start,
        children: [

          const Text(
            'SUPERVISION URBAINE / MARRAKECH',
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.5,
              color: AppTheme.primary,
            ),
          ),

          const SizedBox(height: 10),

          const Text(
            'Tableau de bord',
            style: TextStyle(
              fontSize: 30,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 16),

          // Live connection status
          Card(
            child: ListTile(
              leading: const Icon(
                Icons.wifi,
                color: AppTheme.primary,
              ),
              title: const Text('Serveur accessible'),
              subtitle: Text(sourceLabel),
              trailing: const Icon(
                Icons.circle,
                color: AppTheme.primary,
                size: 12,
              ),
            ),
          ),

          const SizedBox(height: 16),

          // Infrastructure statistics
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics:
                const NeverScrollableScrollPhysics(),
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.45,
            children: [
              metric(
                '03',
                'Sites référencés',
                Icons.location_on_outlined,
                AppTheme.primary,
              ),

              metric(
                '01',
                'Station connectée',
                Icons.sensors,
                AppTheme.primary,
              ),

              metric(
                station.isCritical ? '01' : '00',
                'Alertes critiques',
                Icons.warning_amber,
                AppTheme.critical,
              ),

              metric(
                station.severity == RiskLevel.warning ||
                        station.severity == RiskLevel.elevated
                    ? '01'
                    : '00',
                'Stations en vigilance',
                Icons.monitor_heart_outlined,
                AppTheme.warning,
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Current risk
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.08),
              border: Border.all(color: color),
              borderRadius:
                  BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                Icon(
                  station.isCritical
                      ? Icons.warning_amber_rounded
                      : Icons.shield_outlined,
                  color: color,
                  size: 32,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        station.riskLabel,
                        style: TextStyle(
                          color: color,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 5),

                      Text(station.message),

                      if (station.isSimulation)
                        const Text(
                          'Événement de simulation',
                          style: TextStyle(
                            fontSize: 11,
                            color:
                                AppTheme.textSecondary,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          Text(
            station.name,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
            ),
          ),

          Text(
            '${station.id} • ${station.city}',
            style: const TextStyle(
              color: AppTheme.textSecondary,
            ),
          ),

          const SizedBox(height: 12),

          // LIVE DIGITAL TWIN
          DrainDigitalTwin(
            upperLevel: station.upperLevel,
            lowerLevel: station.lowerLevel,
            valveOpen: station.valveOpen,
            critical: station.isCritical,
          ),

          const SizedBox(height: 16),

          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.show_chart),
                  title: const Text('Tendance des eaux'),
                  trailing: Text(
                    station.rising
                        ? 'EN HAUSSE'
                        : 'STABLE / BAISSE',
                    style: TextStyle(
                      color: station.rising
                          ? AppTheme.warning
                          : AppTheme.primary,
                      fontSize: 12,
                    ),
                  ),
                ),

                const Divider(),

                ListTile(
                  leading:
                      const Icon(Icons.settings),
                  title:
                      const Text('Commande servo'),
                  trailing: Text('${station.servo}°'),
                ),

                const Divider(),

                ListTile(
                  leading: const Icon(Icons.water),
                  title: const Text('Débordement'),
                  trailing: Text(
                    station.overflow
                        ? 'DÉTECTÉ'
                        : 'NON DÉTECTÉ',
                    style: TextStyle(
                      color: station.overflow
                          ? AppTheme.critical
                          : AppTheme.primary,
                    ),
                  ),
                ),

                const Divider(),

                ListTile(
                  leading:
                      const Icon(Icons.schedule),
                  title:
                      const Text('Dernière mesure'),
                  trailing: Text(time),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Autres infrastructures',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 12),

          referenceSite('STEP Marrakech'),
          referenceSite('Oued Tensift'),

          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget metric(
    String value,
    String label,
    IconData icon,
    Color color,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Column(
            crossAxisAlignment:
                CrossAxisAlignment.start,
            children: [
              Icon(icon, color: color),

              const SizedBox(height: 8),

              Text(
                value,
                style: TextStyle(
                  fontSize: 30,
                  color: color,
                  fontWeight: FontWeight.bold,
                ),
              ),

              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppTheme.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget referenceSite(String name) {
    return Card(
      child: ListTile(
        leading: const Icon(
          Icons.location_on_outlined,
          color: AppTheme.offline,
        ),
        title: Text(name),
        subtitle: const Text(
          'Site référencé • Non instrumenté',
        ),
      ),
    );
  }
}
