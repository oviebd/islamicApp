// The words of the app. They are written in the .arb files of this folder, one
// for each language; gen/ is made from them by `flutter gen-l10n`.

import 'package:flutter/widgets.dart';

import '../data/settings.dart';
import 'gen/app_localizations.dart';

export 'gen/app_localizations.dart';

/// The language to show: the one chosen, or the first of the phone's that the
/// app has, or English.
Locale localeFor(AppLanguage chosen, List<Locale> phone) {
  if (chosen.code case final code?) return Locale(code);
  for (final l in phone) {
    for (final ours in AppLocalizations.supportedLocales) {
      if (ours.languageCode == l.languageCode) return ours;
    }
  }
  return const Locale('en');
}

AppLocalizations _current = lookupAppLocalizations(const Locale('en'));

/// The words for rules that have no screen: reminders, widgets and dates. The
/// app keeps it equal to what the screens show.
AppLocalizations get tr => _current;

void useLocale(Locale locale) => _current = lookupAppLocalizations(locale);

/// [value] in the digits of the language.
String digits(Object value) {
  if (tr.localeName != 'bn') return '$value';
  return '$value'.replaceAllMapped(
    RegExp('[0-9]'),
    (m) => String.fromCharCode(0x9E6 + int.parse(m[0]!)),
  );
}

extension L10nContext on BuildContext {
  /// The words for a screen. The screen is drawn again when the language turns.
  AppLocalizations get l10n => AppLocalizations.of(this);
}
