
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import '../models/station.dart';
import '../services/station_monitor.dart';
import '../services/emergency_controller.dart';

import 'dashboard_screen.dart';
import 'settings_screen.dart';
import 'emergency_screen.dart';
import 'alerts_screen.dart';
import 'stations_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int selectedIndex = 0;

  // Emergency monitoring variables
  StreamSubscription<Station>? _stationSubscription;

  bool _emergencyScreenOpen = false;
  bool _processingMeasurement = false;

  final List<String> titles = [
    'Tableau de bord',
    'Cartographie',
    'Supervision hydraulique',
    "Centre d'alertes",
    'Paramètres',
  ];

  final List<IconData> icons = [
    Icons.dashboard_outlined,
    Icons.map_outlined,
    Icons.water_outlined,
    Icons.notifications_outlined,
    Icons.settings_outlined,
  ];

  // Start central monitoring
  @override
  void initState() {
    super.initState();

    _stationSubscription = StationMonitor.watch().listen(
      (station) {
        _handleStation(station);
      },
      onError: (Object error) {
        debugPrint('Station monitoring error: $error');
      },
    );
  }

  // Process incoming station measurements
  Future<void> _handleStation(Station station) async {
    if (!mounted || _processingMeasurement) return;

    _processingMeasurement = true;

    bool newIncident = false;

    try {
      newIncident = await EmergencyController.process(
        station,
      );
    } catch (error) {
      debugPrint('Emergency controller error: $error');
    } finally {
      _processingMeasurement = false;
    }

    if (!mounted || !newIncident) return;

    debugPrint(
      'PLUVIA CRITICAL ALERT: '
      '${station.name} - ${station.dataSource}',
    );

    if (_emergencyScreenOpen) return;

    _emergencyScreenOpen = true;

    try {
      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) => EmergencyScreen(
            station: station,
          ),
        ),
      );
    } catch (error) {
      debugPrint('Emergency screen error: $error');
    } finally {
      _emergencyScreenOpen = false;
    }
  }

  // Release monitoring subscription
  @override
  void dispose() {
    _stationSubscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Application header
      appBar: AppBar(
        title: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'PLUVIA | بلوفيا',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                letterSpacing: 2,
              ),
            ),
            Text(
              'La pluie sous surveillance.',
              style: TextStyle(
                fontSize: 11,
                color: AppTheme.primary,
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(
              Icons.notifications_outlined,
            ),
            onPressed: () {
              setState(() {
                selectedIndex = 3;
              });
            },
          ),
        ],
      ),

      // Current page
      body: SafeArea(
        child: selectedIndex == 0
            ? const DashboardScreen()
            : selectedIndex == 3
                ? const AlertsScreen()
                : selectedIndex == 4
                    ? const SettingsScreen()
                    : selectedIndex == 2
                        ? const StationsScreen()
                        : Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [     
                            Icon(
                              icons[selectedIndex],
                              size: 70,
                              color: AppTheme.primary,
                            ),
                            const SizedBox(height: 20),
                            Text(
                              titles[selectedIndex],
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            const Text(
                              'Module en cours de développement',
                              style: TextStyle(
                                color: AppTheme.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
      ),

      // Bottom navigation
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,

        onDestinationSelected: (index) {
          setState(() {
            selectedIndex = index;
          });
        },

        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            label: 'Accueil',
          ),
          NavigationDestination(
            icon: Icon(Icons.map_outlined),
            label: 'Carte',
          ),
          NavigationDestination(
            icon: Icon(Icons.water_outlined),
            label: 'Stations',
          ),
          NavigationDestination(
            icon: Icon(Icons.notifications_outlined),
            label: 'Alertes',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Réglages',
          ),
        ],
      ),
    );
  }
}
