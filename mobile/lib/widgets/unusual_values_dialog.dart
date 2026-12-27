// M3 FE-1, M6 FE-2: asks about values outside the plausible range of the
// Clinical Rules Table, which may be typing errors.
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

/// A value outside the plausible range, as typed.
class UnusualValue {
  const UnusualValue(this.label, this.value, this.unit, this.range);

  final String label;
  final String value;
  final String unit;

  /// The usual range, in [unit].
  final (num, num) range;
}

String _text(num n) => n == n.roundToDouble() ? '${n.toInt()}' : '$n';

/// True when there is nothing unusual, or when the LHW says the values are right.
Future<bool> confirmUnusualValues(BuildContext context, List<UnusualValue> unusual) async {
  if (unusual.isEmpty) return true;
  final l10n = AppLocalizations.of(context);
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) {
      final theme = Theme.of(context);
      return AlertDialog(
        icon: const Icon(Icons.warning_amber_rounded, size: 40, color: AppColors.statusPending),
        title: Text(l10n.rangeCheckTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(l10n.rangeCheckIntro),
              for (final item in unusual) ...[
                const SizedBox(height: 12),
                Text(item.label, style: theme.textTheme.titleMedium),
                // Numbers and units read left to right in both languages.
                Text(
                  '${item.value} ${item.unit}',
                  textDirection: TextDirection.ltr,
                  textAlign: TextAlign.start,
                  style: theme.textTheme.titleLarge?.copyWith(color: theme.colorScheme.error),
                ),
                Wrap(
                  spacing: 8,
                  children: [
                    Text(l10n.rangeCheckUsual),
                    Text(
                      '${_text(item.range.$1)}–${_text(item.range.$2)} ${item.unit}',
                      textDirection: TextDirection.ltr,
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
        // Two full-width buttons, as large as the rest of the app's.
        actions: [
          SizedBox(
            width: double.infinity,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton(onPressed: () => Navigator.of(context).pop(true), child: Text(l10n.rangeCheckConfirm)),
                const SizedBox(height: 10),
                OutlinedButton(onPressed: () => Navigator.of(context).pop(false), child: Text(l10n.rangeCheckCorrect)),
              ],
            ),
          ),
        ],
      );
    },
  );
  return confirmed ?? false;
}
