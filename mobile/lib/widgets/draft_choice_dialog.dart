import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// True resumes the draft. False discards it after confirmation. Null cancels.
Future<bool?> showDraftChoice(
  BuildContext context, {
  required String title,
  required String progress,
  required String resumeLabel,
  required String newLabel,
  required String discardTitle,
  required String discardLabel,
}) async {
  final l10n = AppLocalizations.of(context);
  final resume = await showDialog<bool>(
    context: context,
    builder: (dialog) {
      final choiceStyle = FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        minimumSize: const Size(0, 48),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        textStyle: Theme.of(dialog).textTheme.labelLarge,
      );
      return AlertDialog(
        scrollable: true,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        title: Text(title),
        content: Text(progress),
        actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        actions: [
          IntrinsicHeight(
            child: Row(
              textDirection: TextDirection.ltr,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(dialog).pop(true),
                    style: choiceStyle,
                    child: Text(resumeLabel, textAlign: TextAlign.center),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(dialog).pop(false),
                    style: choiceStyle,
                    child: Text(newLabel, textAlign: TextAlign.center),
                  ),
                ),
              ],
            ),
          ),
        ],
      );
    },
  );
  if (resume != false || !context.mounted) return resume;

  final discard = await showDialog<bool>(
    context: context,
    builder: (dialog) => AlertDialog(
      scrollable: true,
      title: Text(discardTitle),
      actions: [
        TextButton(onPressed: () => Navigator.of(dialog).pop(false), child: Text(l10n.actionCancel)),
        FilledButton(onPressed: () => Navigator.of(dialog).pop(true), child: Text(discardLabel)),
      ],
    ),
  );
  return discard == true ? false : null;
}
