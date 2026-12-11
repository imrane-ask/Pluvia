
import 'package:material_ui/material_ui.dart';

import 'theme/app_theme.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const PluviaApp());
}

class PluviaApp extends StatelessWidget {
  const PluviaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PLUVIA',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const SplashScreen(),
    );
  }
}
