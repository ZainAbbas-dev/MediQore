import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../settings/app_settings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// Shows the current language in one row and opens an anchored language menu.
class LanguageDropdown extends StatelessWidget {
  const LanguageDropdown({super.key, required this.settings});

  final AppSettings settings;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => MenuAnchor(
        consumeOutsideTap: true,
        alignmentOffset: const Offset(0, 4),
        style: const MenuStyle(
          alignment: AlignmentDirectional.bottomEnd,
          backgroundColor: WidgetStatePropertyAll(AppColors.surface),
          surfaceTintColor: WidgetStatePropertyAll(Colors.transparent),
          minimumSize: WidgetStatePropertyAll(Size(152, 0)),
          padding: WidgetStatePropertyAll(EdgeInsets.all(4)),
        ),
        menuChildren: [
          for (final locale in const [AppSettings.english, AppSettings.urdu])
            MenuItemButton(
              onPressed: () => settings.setLocale(locale),
              style: MenuItemButton.styleFrom(
                minimumSize: const Size(0, 48),
                backgroundColor: settings.locale == locale ? AppColors.primaryLight : null,
                foregroundColor: settings.locale == locale ? AppColors.primaryDark : AppColors.text,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
              ),
              trailingIcon: settings.locale == locale ? const Icon(Icons.check, size: 20) : null,
              child: Semantics(
                selected: settings.locale == locale,
                child: _LanguageName(locale: locale),
              ),
            ),
        ],
        builder: (context, controller, _) => TextButton(
          onPressed: () {
            if (controller.isOpen) {
              controller.close();
            } else {
              controller.open();
            }
          },
          style: TextButton.styleFrom(
            minimumSize: const Size(0, 48),
            foregroundColor: AppColors.text,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          child: Row(
            children: [
              Expanded(child: Text(l10n.languageLabel)),
              const SizedBox(width: 12),
              Flexible(
                child: _LanguageName(locale: settings.locale),
              ),
              const SizedBox(width: 8),
              Icon(controller.isOpen ? Icons.expand_less : Icons.expand_more, color: AppColors.primary, size: 20),
            ],
          ),
        ),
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
