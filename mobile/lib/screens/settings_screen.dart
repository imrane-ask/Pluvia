import 'package:material_ui/material_ui.dart';

import '../services/alarm_service.dart';
import '../services/api_service.dart';
import '../services/server_config.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final hostController = TextEditingController();
  final portController = TextEditingController(text: '1880');

  bool loading = true;
  bool testing = false;

  bool? connected;
  String status = 'Connexion non testée';

  @override
  void initState() {
    super.initState();
    loadSettings();
  }

  Future<void> loadSettings() async {
    final host = await ServerConfig.getHost();
    final port = await ServerConfig.getPort();

    if (!mounted) return;

    setState(() {
      hostController.text = host;
      portController.text = port.toString();
      loading = false;
    });
  }

  bool validateSettings() {
    final host = hostController.text.trim();
    final port = int.tryParse(portController.text);

    if (host.isEmpty ||
        host.contains('/') ||
        host.contains(' ') ||
        port == null ||
        port < 1 ||
        port > 65535) {
      setState(() {
        connected = false;
        status = 'Adresse IP ou port invalide';
      });

      return false;
    }

    return true;
  }

  Future<void> testConnection() async {
    if (!validateSettings()) return;

    setState(() {
      testing = true;
      connected = null;
      status = 'Connexion en cours...';
    });

    try {
      final api = ApiService(
        host: hostController.text.trim(),
        port: int.parse(portController.text),
      );

      final station = await api.fetchStation();

      if (!mounted) return;

      setState(() {
        connected = true;
        status = station.isStale
            ? 'Serveur accessible • Données obsolètes'
            : 'Connexion réussie • ${station.dataSource}';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        connected = false;
        status = 'Échec de connexion : $error';
      });
    } finally {
      if (mounted) {
        setState(() {
          testing = false;
        });
      }
    }
  }

  Future<void> saveSettings() async {
    if (!validateSettings()) return;

    await ServerConfig.save(
      host: hostController.text.trim(),
      port: int.parse(portController.text),
    );

    if (!mounted) return;

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('Configuration enregistrée')));
  }

  @override
  void dispose() {
    hostController.dispose();
    portController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final statusColor = connected == null
        ? AppTheme.textSecondary
        : connected!
        ? AppTheme.primary
        : AppTheme.critical;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Paramètres',
            style: TextStyle(fontSize: 30, fontWeight: FontWeight.bold),
          ),

          const Text(
            'Configuration et connectivité',
            style: TextStyle(color: AppTheme.textSecondary),
          ),

          const SizedBox(height: 24),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Row(
                    children: [
                      Icon(Icons.dns_outlined, color: AppTheme.primary),
                      SizedBox(width: 12),
                      Text(
                        'Serveur Node-RED',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  TextField(
                    controller: hostController,
                    enabled: !testing,
                    decoration: const InputDecoration(
                      labelText: 'Adresse IP du serveur',
                      hintText: '192.168.1.10',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.lan),
                    ),
                  ),

                  const SizedBox(height: 16),

                  TextField(
                    controller: portController,
                    enabled: !testing,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Port HTTP',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.settings_ethernet),
                    ),
                  ),

                  const SizedBox(height: 24),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: testing ? null : testConnection,
                      icon: const Icon(Icons.wifi),
                      label: Text(
                        testing
                            ? 'Connexion en cours...'
                            : 'Tester la connexion',
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: testing ? null : saveSettings,
                      icon: const Icon(Icons.save_outlined),
                      label: const Text('Enregistrer'),
                    ),
                  ),

                  const SizedBox(height: 20),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      border: Border.all(color: statusColor),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          connected == true
                              ? Icons.check_circle
                              : Icons.info_outline,
                          color: statusColor,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            status,
                            style: TextStyle(color: statusColor),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 20),

          const Card(
            child: ListTile(
              leading: Icon(Icons.sensors, color: AppTheme.primary),
              title: Text('Source des données'),
              subtitle: Text(
                'Détection automatique par Node-RED\n'
                'Simulation / Arduino physique',
              ),
              isThreeLine: true,
            ),
          ),

          const SizedBox(height: 20),

          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Test du système d'alerte",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 10),

                  const Text(
                    'Vérifier le fonctionnement du son '
                    'et des vibrations.',
                    style: TextStyle(color: AppTheme.textSecondary),
                  ),

                  const SizedBox(height: 16),

                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.critical,
                        foregroundColor: AppTheme.background,
                      ),
                      onPressed: () async {
                        await AlarmService.startAlarm();
                      },
                      icon: const Icon(Icons.warning_amber),
                      label: const Text("Tester l'alarme"),
                    ),
                  ),

                  const SizedBox(height: 10),

                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await AlarmService.stopAlarm();
                      },
                      icon: const Icon(Icons.volume_off),
                      label: const Text("Arrêter l'alarme"),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 30),

          const Center(
            child: Text(
              'PLUVIA • Version 1.0.0',
              style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
