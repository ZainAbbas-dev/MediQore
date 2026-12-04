import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../settings/app_settings.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

/// The whole row opens a menu anchored to the language and arrow.
class LanguageDropdown extends StatefulWidget {
  const LanguageDropdown({super.key, required this.settings});

  final AppSettings settings;

  @override
  State<LanguageDropdown> createState() => _LanguageDropdownState();
}

class _LanguageDropdownState extends State<LanguageDropdown> {
  final _selector = GlobalKey<PopupMenuButtonState<Locale>>();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final settings = widget.settings;
    return ListenableBuilder(
      listenable: settings,
      builder: (context, _) => TextButton(
        onPressed: () => _selector.currentState?.showButtonMenu(),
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
            Expanded(
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: PopupMenuButton<Locale>(
                  key: _selector,
                  position: PopupMenuPosition.under,
                  constraints: const BoxConstraints.tightFor(width: 144),
                  menuPadding: const EdgeInsets.symmetric(vertical: 4),
                  color: AppColors.surface,
                  surfaceTintColor: Colors.transparent,
                  onSelected: settings.setLocale,
                  itemBuilder: (context) => [
                    for (final locale in const [AppSettings.english, AppSettings.urdu])
                      PopupMenuItem(
                        value: locale,
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Semantics(
                          selected: settings.locale == locale,
                          child: Ink(
                            decoration: BoxDecoration(
                              color: settings.locale == locale ? AppColors.primaryLight : null,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 48),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(horizontal: 12),
                                child: Row(
                                  children: [
                                    Expanded(child: _LanguageName(locale: locale)),
                                    if (settings.locale == locale)
                                      const Icon(Icons.check, color: AppColors.primaryDark, size: 20),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(child: _LanguageName(locale: settings.locale)),
                      const SizedBox(width: 8),
                      const Icon(Icons.expand_more, color: AppColors.primary, size: 20),
                    ],
                  ),
                ),
              ),
            ),
          ],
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
