import 'package:fitness_app/core/widgets/empty_state.dart';
import 'package:fitness_app/features/plans/presentation/plans_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('EmptyState shows icon, title and message', (tester) async {
    await tester.pumpApp(
      const EmptyState(icon: Icons.inbox, title: 'Title', message: 'Message'),
    );

    expect(find.byIcon(Icons.inbox), findsOneWidget);
    expect(find.text('Title'), findsOneWidget);
    expect(find.text('Message'), findsOneWidget);
  });

  testWidgets('screens are translated to German', (tester) async {
    await tester.pumpApp(const PlansScreen(), locale: const Locale('de'));

    expect(find.text('Noch keine Pläne'), findsOneWidget);
  });
}
