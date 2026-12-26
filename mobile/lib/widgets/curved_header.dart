import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_theme.dart';

const _headerShape = RoundedRectangleBorder(
  borderRadius: BorderRadius.vertical(bottom: Radius.circular(AppTheme.headerRadius)),
);
const _headerVerticalInset = 12.0;

/// Rounded plum surface used by custom screen headers.
class PlumHeaderSurface extends StatelessWidget {
  const PlumHeaderSurface({super.key, required this.child, this.color});

  final Widget child;

  /// A plain colour instead of plum, for the risk result (M4).
  final Color? color;

  @override
  Widget build(BuildContext context) => Material(
    color: color ?? AppColors.primary,
    shape: _headerShape,
    child: Ink(
      decoration: ShapeDecoration(
        shape: _headerShape,
        color: color,
        gradient: color == null ? AppColors.headerGradient : null,
      ),
      child: Padding(padding: const EdgeInsets.symmetric(vertical: _headerVerticalInset), child: child),
    ),
  );
}

/// Plum app bar for screens that use the platform back button and title layout.
class PlumAppBar extends AppBar {
  PlumAppBar({super.key, required super.title})
    : super(
        shape: _headerShape,
        clipBehavior: Clip.antiAlias,
        toolbarHeight: kToolbarHeight + 2 * _headerVerticalInset,
        flexibleSpace: const DecoratedBox(decoration: BoxDecoration(gradient: AppColors.headerGradient)),
      );
}

/// The plum header with rounded bottom corners from the final design (P0-7):
/// a back button when the screen can go back, a title, an optional subtitle,
/// actions such as the settings gear, and optional content under the title.
///
/// [overlap] adds room at the bottom so the first card of the screen can sit
/// over the header's lower edge (give that card a negative top offset of the
/// same size). Layout follows the language: right to left in Urdu.
class CurvedHeader extends StatelessWidget {
  const CurvedHeader({
    super.key,
    required this.title,
    this.titleLeading,
    this.titleFontSize,
    this.titleRowDirection,
    this.subtitle,
    this.actions = const [],
    this.child,
    this.overlap = 0,
    this.showBack,
    this.close = false,
    this.color,
  });

  final String title;
  final Widget? titleLeading;
  final double? titleFontSize;

  /// An optional direction for the top row. Content below follows the locale.
  final TextDirection? titleRowDirection;

  final String? subtitle;
  final List<Widget> actions;

  /// Extra content under the title, for example a patient's name and ID.
  final Widget? child;

  /// Room left at the bottom for a card that overlaps the header.
  final double overlap;

  /// Shows the back button; by default only when the screen can go back.
  final bool? showBack;

  /// A close (X) button instead of the back arrow, for a form that is left
  /// without saving (the registration and visit wizards).
  final bool close;

  /// A plain colour instead of plum, dark enough for white text.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canPop = showBack ?? ModalRoute.of(context)?.canPop ?? false;
    final subtitleText = subtitle;
    return Semantics(
      container: true,
      header: true,
      child: PlumHeaderSurface(
        color: color,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsetsDirectional.fromSTEB(12, 8, 12, 16 + overlap),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  textDirection: titleRowDirection,
                  children: [
                    if (canPop) ...[
                      HeaderIconButton(
                        icon: close ? const Icon(Icons.close) : const BackButtonIcon(),
                        tooltip: close
                            ? MaterialLocalizations.of(context).closeButtonTooltip
                            : MaterialLocalizations.of(context).backButtonTooltip,
                        onPressed: () => Navigator.of(context).maybePop(),
                      ),
                      const SizedBox(width: 8),
                    ] else
                      const SizedBox(width: 8),
                    if (titleLeading != null) ...[titleLeading!, const SizedBox(width: 8)],
                    Expanded(
                      child: Column(
                        textDirection: titleRowDirection,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            style: theme.textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                              fontSize: titleFontSize,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          if (subtitleText != null)
                            Text(
                              subtitleText,
                              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                            ),
                        ],
                      ),
                    ),
                    for (final action in actions) ...[const SizedBox(width: 8), action],
                  ],
                ),
                if (child != null) ...[const SizedBox(height: 12), child!],
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A round icon button for the plum header: white icon on a translucent white circle.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({super.key, required this.icon, required this.tooltip, required this.onPressed});

  final Widget icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: icon,
      tooltip: tooltip,
      onPressed: onPressed,
      color: Colors.white,
      style: IconButton.styleFrom(
        backgroundColor: Colors.white.withValues(alpha: 0.14),
        minimumSize: const Size(48, 48),
      ),
    );
  }
}
