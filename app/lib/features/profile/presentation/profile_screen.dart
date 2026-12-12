import 'package:fitness_app/core/widgets/empty_state.dart';
import 'package:fitness_app/l10n/generated/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

/// Account and settings. Filled in with the auth feature.
class ProfileScreen extends StatelessWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l10n.profileTitle)),
      body: EmptyState(
        icon: Icons.person_outline,
        title: l10n.profileTitle,
        message: l10n.profileBody,
      ),
    );
  }
}
