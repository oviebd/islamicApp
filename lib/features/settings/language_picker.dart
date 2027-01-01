import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/widgets/controls.dart';
import '../../data/settings.dart';
import '../../l10n/l10n.dart';
import 'settings_bloc.dart';

/// The language of the app: the phone's, English or Bangla.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final chosen = context.select((SettingsBloc b) => b.state.language);
    return Segments(
      // Each language is named in its own letters.
      labels: [l.languagePhone, 'English', 'বাংলা'],
      index: AppLanguage.values.indexOf(chosen),
      onChanged: (i) => context.read<SettingsBloc>().add(
        LanguageChosen(AppLanguage.values[i]),
      ),
    );
  }
}
