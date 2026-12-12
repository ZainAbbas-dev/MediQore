import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../settings/app_settings.dart';
import '../theme/app_theme.dart';
import 'choice_dropdown.dart';

class LanguageDropdown extends StatelessWidget {
  const LanguageDropdown({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => ChoiceDropdown<Locale>(
        label: Text(l10n.languageLabel),
        choices: {
          AppSettings.english: const _LanguageName(locale: AppSettings.english),
          AppSettings.urdu: const _LanguageName(locale: AppSettings.urdu),
        },
        value: settings.locale,
        onSelected: settings.setLocale,
      ),
    );
  }
}

/// Each language is shown in its own script in both the row and the menu.
class _LanguageName extends StatelessWidget {
  const _LanguageName({required this.locale});

  final Locale locale;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (locale == AppSettings.urdu) {
      return Text(
        l10n.languageNameUrdu,
        textDirection: TextDirection.rtl,
        style: const TextStyle(
          fontFamily: AppTheme.urduFontFamily,
          fontSize: 20,
          height: AppTheme.urduLineHeight,
        ),
      );
    }
    return Text(
      l10n.languageNameEnglish,
      textDirection: TextDirection.ltr,
      style: const TextStyle(fontFamily: AppTheme.latinFontFamily),
    );
  }
}
