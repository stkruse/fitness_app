import 'package:fitness_app/core/widgets/empty_state.dart';
import 'package:fitness_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Lists the user's training plans. Placeholder until phase 1.
class PlansScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navPlans)),
      body: EmptyState(
        icon: Icons.fitness_center_outlined,
        title: l10n.plansEmptyTitle,
        message: l10n.plansEmptyBody,
      ),
    );
  }
}
