import 'package:flutter_test/flutter_test.dart';
import 'package:pluvia/main.dart';

void main() {
  testWidgets('PLUVIA starts on the main navigation', (tester) async {
    await tester.pumpWidget(const PluviaApp());

    expect(find.text('Initialisation de PLUVIA...'), findsOneWidget);

    await tester.pump(const Duration(seconds: 5));
    await tester.pump();

    expect(find.text('Accueil'), findsOneWidget);
  });
}