import 'package:fitness_app/app/fitness_app.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/pump_app.dart';

void main() {
  Future<void> pumpFitnessApp(WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: FitnessApp()));
    await tester.pumpAndSettle();
  }

  group('FitnessApp', () {
    testWidgets('starts on the plans screen', (tester) async {
      await pumpFitnessApp(tester);

      expect(find.text('No plans yet'), findsOneWidget);
    });

    testWidgets('uses a bottom navigation bar on phones', (tester) async {
      tester.setScreenSize(const Size(390, 844));
      await pumpFitnessApp(tester);

      expect(find.byType(NavigationBar), findsOneWidget);
      expect(find.byType(NavigationRail), findsNothing);
    });

    testWidgets('uses a navigation rail on wide screens', (tester) async {
      tester.setScreenSize(const Size(1024, 768));
      await pumpFitnessApp(tester);

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
    });

    testWidgets('navigates between sections', (tester) async {
      tester.setScreenSize(const Size(390, 844));
      await pumpFitnessApp(tester);

      await tester.tap(find.text('Progress'));
      await tester.pumpAndSettle();
      expect(find.text('No workouts yet'), findsOneWidget);

      await tester.tap(find.text('Profile'));
      await tester.pumpAndSettle();
      expect(find.text('Account settings will appear here.'), findsOneWidget);

      await tester.tap(find.text('Plans'));
      await tester.pumpAndSettle();
      expect(find.text('No plans yet'), findsOneWidget);
    });
  });
}
