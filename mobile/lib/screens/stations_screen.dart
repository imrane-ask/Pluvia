
import 'package:material_ui/material_ui.dart';

import '../models/station.dart';
import '../services/station_monitor.dart';
import '../theme/app_theme.dart';

class StationsScreen extends StatefulWidget {
  const StationsScreen({super.key});

  @override
  State<StationsScreen> createState() =>
      _StationsScreenState();
}

class _StationsScreenState
    extends State<StationsScreen> {

  late Stream<Station> stationStream;

  @override
  void initState() {
    super.initState();
    stationStream = StationMonitor.watch();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<Station>(
      stream: stationStream,
      initialData: StationMonitor.latestStation,

      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return unavailable(
            'Connexion au serveur indisponible.',
          );
        }

        if (!snapshot.hasData) {
          return const Center(
            child: CircularProgressIndicator(),
          );
        }

        final station = snapshot.data!;

        if (station.isStale) {
          return unavailable(
            'Les mesures sont obsolètes.',
          );
        }

        return stationDetails(station);
      },
    );
  }

  Widget unavailable(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.wifi_off,
              size: 60,
              color: AppTheme.critical,
            ),
            const SizedBox(height: 16),
            const Text(
              'STATION INDISPONIBLE',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppTheme.critical,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            const Text(
              'Reconnexion automatique en cours...',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: AppTheme.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget stationDetails(Station station) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text(
          'Supervision hydraulique',
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.bold,
          ),
        ),

        const SizedBox(height: 6),

        const Text(
          'Infrastructure et instrumentation',
          style: TextStyle(
            color: AppTheme.textSecondary,
          ),
        ),

        const SizedBox(height: 20),

        // Station identification
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 35,
                      color: AppTheme.primary,
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            station.name,
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight:
                                  FontWeight.bold,
                            ),
                          ),

                          Text(
                            '${station.id} • '
                            '${station.city}',
                            style: const TextStyle(
                              color:
                                  AppTheme.textSecondary,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const Icon(
                      Icons.wifi,
                      color: AppTheme.primary,
                    ),
                  ],
                ),

                const Divider(),

                detailRow(
                  'Connexion API',
                  'ACTIVE',
                  AppTheme.primary,
                ),

                detailRow(
                  'Source de données',
                  station.isSimulation
                      ? 'SIMULATION'
                      : station.dataSource == 'REAL'
                          ? 'ARDUINO PHYSIQUE'
                          : 'INCONNUE',
                  station.isSimulation
                      ? AppTheme.warning
                      : AppTheme.primary,
                ),

                detailRow(
                  'Niveau de risque',
                  station.riskLabel,
                  station.isCritical
                      ? AppTheme.critical
                      : AppTheme.primary,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 22),

        sectionTitle('Instrumentation'),

        sensorCard(
          title: 'Capteur supérieur',
          description: 'Drain principal',
          pins: 'TRIG D6 • ECHO D7',
          value: station.upperLevel,
          threshold: 5.0,
        ),

        sensorCard(
          title: 'Capteur inférieur',
          description: 'Bassin de réserve',
          pins: 'TRIG D2 • ECHO D3',
          value: station.lowerLevel,
          threshold: 3.0,
        ),

        const SizedBox(height: 22),

        sectionTitle('Actionneur hydraulique'),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.settings,
                      color: AppTheme.primary,
                      size: 42,
                    ),

                    const SizedBox(width: 12),

                    const Expanded(
                      child: Column(
                        crossAxisAlignment:
                            CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Servomoteur',
                            style: TextStyle(
                              fontWeight:
                                  FontWeight.bold,
                              fontSize: 18,
                            ),
                          ),
                          Text(
                            'Arduino Uno • D9',
                            style: TextStyle(
                              color:
                                  AppTheme.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),

                    Text(
                      '${station.servo}°',
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primary,
                      ),
                    ),
                  ],
                ),

                const Divider(),

                detailRow(
                  'Commande de la vanne',
                  station.valveOpen
                      ? 'OUVERTE'
                      : 'FERMÉE',
                  station.valveOpen
                      ? AppTheme.primary
                      : AppTheme.warning,
                ),

                detailRow(
                  'Débordement détecté',
                  station.overflow ? 'OUI' : 'NON',
                  station.overflow
                      ? AppTheme.critical
                      : AppTheme.primary,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 22),

        sectionTitle('Évolution du drain principal'),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                const Text(
                  'Trois dernières mesures',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                  ),
                ),

                const SizedBox(height: 16),

                if (station.history.isEmpty)
                  const Text(
                    'Historique indisponible',
                  )
                else
                  ...station.history.asMap().entries.map(
                    (entry) {
                      return Padding(
                        padding:
                            const EdgeInsets.symmetric(
                          vertical: 7,
                        ),
                        child: Row(
                          children: [
                            Text(
                              'M${entry.key + 1}',
                              style: const TextStyle(
                                color:
                                    AppTheme.textSecondary,
                              ),
                            ),

                            const SizedBox(width: 12),

                            Expanded(
                              child:
                                  LinearProgressIndicator(
                                minHeight: 10,
                                value: (entry.value / 5)
                                    .clamp(0.0, 1.0)
                                    .toDouble(),
                                color: entry.value >= 5
                                    ? AppTheme.critical
                                    : AppTheme.primary,
                              ),
                            ),

                            const SizedBox(width: 12),

                            Text(
                              '${entry.value.toStringAsFixed(1)} cm',
                            ),
                          ],
                        ),
                      );
                    },
                  ),

                const Divider(),

                Row(
                  children: [
                    Icon(
                      station.rising
                          ? Icons.trending_up
                          : Icons.trending_flat,
                      color: station.rising
                          ? AppTheme.critical
                          : AppTheme.primary,
                    ),

                    const SizedBox(width: 8),

                    Text(
                      station.rising
                          ? 'Niveau en hausse'
                          : 'Hausse significative non détectée',
                      style: TextStyle(
                        color: station.rising
                            ? AppTheme.critical
                            : AppTheme.primary,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 22),

        sectionTitle('Paramètres hydrauliques'),

        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                detailRow(
                  'Seuil du drain',
                  '5.0 cm',
                  AppTheme.primary,
                ),

                detailRow(
                  'Seuil du bassin',
                  '3.0 cm',
                  AppTheme.primary,
                ),

                detailRow(
                  'Hausse significative',
                  '0.3 cm',
                  AppTheme.primary,
                ),

                detailRow(
                  'Fenêtre de détection',
                  '3 mesures',
                  AppTheme.primary,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 20),

        Text(
          'Dernière mesure : '
          '${station.timestamp.toLocal()}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
          ),
        ),

        const SizedBox(height: 12),

        const Text(
          'Station pilote • Prototype expérimental',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: AppTheme.textSecondary,
            fontSize: 12,
          ),
        ),

        const SizedBox(height: 20),
      ],
    );
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget detailRow(
    String label,
    String value,
    Color color,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppTheme.textSecondary,
              ),
            ),
          ),

          const SizedBox(width: 10),

          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget sensorCard({
    required String title,
    required String description,
    required String pins,
    required double value,
    required double threshold,
  }) {
    final exceeded = value >= threshold;

    final color = exceeded
        ? AppTheme.critical
        : AppTheme.primary;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment:
              CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.sensors,
                  color: AppTheme.primary,
                  size: 35,
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text(
                        description,
                        style: const TextStyle(
                          color: AppTheme.textSecondary,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),

                Text(
                  '${value.toStringAsFixed(1)} cm',
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 23,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Text(
              'Ultrason • $pins',
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 15),

            LinearProgressIndicator(
              minHeight: 8,
              value: (value / threshold)
                  .clamp(0.0, 1.0)
                  .toDouble(),
              color: color,
            ),

            const SizedBox(height: 10),

            detailRow(
              'Seuil hydraulique',
              '${threshold.toStringAsFixed(1)} cm',
              AppTheme.textSecondary,
            ),

            Text(
              exceeded
                  ? 'SEUIL ATTEINT OU DÉPASSÉ'
                  : 'SOUS LE SEUIL',
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.bold,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

