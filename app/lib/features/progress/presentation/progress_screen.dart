import 'package:fitness_app/core/widgets/empty_state.dart';
import 'package:fitness_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Shows training history and records. Placeholder until phase 3.
class ProgressScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.navProgress)),
      body: EmptyState(
        icon: Icons.insights_outlined,
        title: l10n.progressEmptyTitle,
        message: l10n.progressEmptyBody,
      ),
    );
  }
}
