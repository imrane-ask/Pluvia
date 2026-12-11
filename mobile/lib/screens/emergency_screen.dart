
import 'package:material_ui/material_ui.dart';

import '../models/station.dart';
import '../services/emergency_controller.dart';
import '../theme/app_theme.dart';

class EmergencyScreen extends StatefulWidget {
  final Station station;

  const EmergencyScreen({
    super.key,
    required this.station,
  });

  @override
  State<EmergencyScreen> createState() =>
      _EmergencyScreenState();
}

class _EmergencyScreenState
    extends State<EmergencyScreen> {

  bool muted = false;
  bool acknowledging = false;
    final String? alertId =
    EmergencyController.currentAlertId;

  @override
  Widget build(BuildContext context) {
    final station = widget.station;

    return PopScope(
      canPop: false,
      child: Scaffold(
        backgroundColor: AppTheme.background,

        appBar: AppBar(
          automaticallyImplyLeading: false,
          title: const Text('PLUVIA | بلوفيا'),
        ),

        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),

            child: Column(
              children: [
                const SizedBox(height: 20),

                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppTheme.critical
                        .withValues(alpha: 0.12),
                    border: Border.all(
                      color: AppTheme.critical,
                      width: 2,
                    ),
                  ),
                  child: const Icon(
                    Icons.warning_amber_rounded,
                    size: 65,
                    color: AppTheme.critical,
                  ),
                ),

                const SizedBox(height: 24),

                const Text(
                  'ALERTE CRITIQUE',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.critical,
                  ),
                ),

                const SizedBox(height: 8),

                const Text(
                  "Risque d'inondation",
                  style: TextStyle(fontSize: 22),
                ),

                const SizedBox(height: 8),

                Text(
                  '${station.name} • ${station.id}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: AppTheme.textSecondary,
                  ),
                ),

                const SizedBox(height: 20),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: AppTheme.critical,
                    ),
                    borderRadius:
                        BorderRadius.circular(10),
                  ),
                  child: Text(
                    station.isSimulation
                        ? 'SIMULATION — ALERTE DE TEST'
                        : 'ARDUINO PHYSIQUE',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: AppTheme.critical,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),

                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: measurement(
                        'Drain principal',
                        station.upperLevel,
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: measurement(
                        'Bassin de réserve',
                        station.lowerLevel,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 20),

                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Diagnostic automatique',
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),

                        const SizedBox(height: 12),

                        Text(station.message),

                        const Divider(),

                        Text(
                          'Vanne : ${station.valveOpen
                              ? "OUVERTE"
                              : "FERMÉE"}',
                        ),

                        const SizedBox(height: 8),

                        Text(
                          'Tendance : ${station.rising
                              ? "EN HAUSSE"
                              : "STABLE / BAISSE"}',
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  "Mesures au déclenchement de l'alerte",
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 24),

                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: AppTheme.critical,
                      foregroundColor: AppTheme.background,
                    ),

                    onPressed: acknowledging
                        ? null
                        : () async {
                            setState(() {
                              acknowledging = true;
                            });
                            try {
                              await EmergencyController.acknowledge(
                                alertId: alertId,
                            );

                            if (!context.mounted) return;

                            Navigator.of(context).pop();
                            } catch (error) {
                              if (!mounted) return;

                              setState(() {
                                acknowledging = false;
                              });

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Impossible d'arrêter l'alarme.",
                                  ),
                                ),
                              );
                            }
                          },

                    icon: const Icon(Icons.check_circle),

                    label: const Text(
                      "Acquitter l'alerte",
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: muted || acknowledging
                        ? null
                        : () async {
                            try {
                              await EmergencyController
                                  .silence();

                              if (!mounted) return;

                              setState(() {
                                muted = true;
                              });
                            } catch (error) {
                              if (!context.mounted) return;

                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "Erreur audio.",
                                  ),
                                ),
                              );
                            }
                          },

                    icon: const Icon(Icons.volume_off),

                    label: Text(
                      muted
                          ? 'Son désactivé'
                          : 'Couper le son',
                    ),
                  ),
                ),

                const SizedBox(height: 30),

                const Text(
                  'Centre de supervision PLUVIA',
                  style: TextStyle(
                    color: AppTheme.textSecondary,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget measurement(String label, double value) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          children: [
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppTheme.textSecondary,
                fontSize: 12,
              ),
            ),

            const SizedBox(height: 10),

            Text(
              '${value.toStringAsFixed(1)} cm',
              style: const TextStyle(
                fontSize: 27,
                fontWeight: FontWeight.bold,
                color: AppTheme.critical,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
