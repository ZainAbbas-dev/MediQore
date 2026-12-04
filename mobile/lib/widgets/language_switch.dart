import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../settings/app_settings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Both languages are visible and take effect as soon as they are selected.
class LanguageToggle extends StatelessWidget {
  const LanguageToggle({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => Semantics(
        label: l10n.languageLabel,
        container: true,
        child: Directionality(
          // Keep each option in the same physical position after switching.
          textDirection: TextDirection.ltr,
          child: SegmentedButton<Locale>(
            expandedInsets: EdgeInsets.zero,
            style: SegmentedButton.styleFrom(
              minimumSize: const Size(0, 48),
              visualDensity: VisualDensity.standard,
              backgroundColor: AppColors.surface,
              foregroundColor: AppColors.text,
              selectedBackgroundColor: AppColors.primaryLight,
              selectedForegroundColor: AppColors.primaryDark,
              side: const BorderSide(color: AppColors.fieldBorder),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            ),
            segments: [
              ButtonSegment(
                value: AppSettings.english,
                label: Text(l10n.languageNameEnglish, style: const TextStyle(fontFamily: AppTheme.latinFontFamily)),
              ),
              ButtonSegment(
                value: AppSettings.urdu,
                label: Text(
                  l10n.languageNameUrdu,
                  textDirection: TextDirection.rtl,
                  style: const TextStyle(
                    fontFamily: AppTheme.urduFontFamily,
                    fontSize: 20,
                    height: AppTheme.urduLineHeight,
                  ),
                ),
              ),
            ],
            selected: {settings.locale},
            onSelectionChanged: (selection) => settings.setLocale(selection.single),
          ),
        ),
      ),
    );
  }
}

class LanguageSettingTile extends StatelessWidget {
  const LanguageSettingTile({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(AppLocalizations.of(context).languageLabel, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          LanguageToggle(settings: settings),
        ],
      ),
    );
  }
}
