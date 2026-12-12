import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

/// The whole row opens a menu anchored to the value and arrow.
class ChoiceDropdown<T extends Object> extends StatefulWidget {
  const ChoiceDropdown({super.key, required this.label, required this.choices, required this.onSelected, this.value, this.placeholder});

  final Widget label;
  final Map<T, Widget> choices;
  final ValueChanged<T>? onSelected;
  final T? value;
  final Widget? placeholder;

  @override
  State<ChoiceDropdown<T>> createState() => _ChoiceDropdownState<T>();
}

class _ChoiceDropdownState<T extends Object> extends State<ChoiceDropdown<T>> {
  final _selector = GlobalKey<PopupMenuButtonState<T>>();

  @override
  Widget build(BuildContext context) {
    final selected = widget.value;
    final enabled = widget.onSelected != null;
    return TextButton(
      onPressed: enabled ? () => _selector.currentState?.showButtonMenu() : null,
      style: TextButton.styleFrom(
        minimumSize: const Size(0, 48),
        foregroundColor: AppColors.text,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: Row(
        children: [
          Expanded(child: widget.label),
          const SizedBox(width: 12),
          Expanded(
            child: Align(
              alignment: AlignmentDirectional.centerEnd,
              child: PopupMenuButton<T>(
                key: _selector,
                enabled: enabled,
                position: PopupMenuPosition.under,
                constraints: const BoxConstraints.tightFor(width: 144),
                menuPadding: const EdgeInsets.symmetric(vertical: 4),
                color: AppColors.surface,
                surfaceTintColor: Colors.transparent,
                onSelected: widget.onSelected,
                itemBuilder: (context) => [
                  for (final MapEntry(:key, :value) in widget.choices.entries)
                    PopupMenuItem<T>(
                      value: key,
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      child: Semantics(
                        selected: selected == key,
                        child: Ink(
                          decoration: BoxDecoration(
                            color: selected == key ? AppColors.primaryLight : null,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(minHeight: 48),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 12),
                              child: Row(
                                children: [
                                  Expanded(child: value),
                                  if (selected == key) const Icon(Icons.check, color: AppColors.primaryDark, size: 20),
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
                    if ((widget.choices[selected] ?? widget.placeholder) case final label?) Flexible(child: label),
                    const SizedBox(width: 8),
                    const Icon(Icons.expand_more, color: AppColors.primary, size: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
