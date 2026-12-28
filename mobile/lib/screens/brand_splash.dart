// The opening of the app: Android's own splash shows the MediQore logo while
// the app starts; this shows the same logo at the same place and writes the
// name under it, letter by letter. The app builds underneath in the meantime,
// and a tap skips the rest, so nobody waits for the animation.
import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';

class BrandSplash extends StatefulWidget {
  const BrandSplash({super.key, required this.show, required this.child});

  /// Whether the splash plays, once, when this widget is first built.
  final bool show;

  final Widget child;

  @override
  State<BrandSplash> createState() => _BrandSplashState();
}

class _BrandSplashState extends State<BrandSplash> with SingleTickerProviderStateMixin {
  /// Writing the name, a short hold and the fade into the app.
  static const _full = Duration(milliseconds: 2200);

  /// With "Remove animations" on, the finished name shows for a moment.
  static const _still = Duration(milliseconds: 900);

  late final AnimationController _controller = AnimationController(vsync: this);
  late bool _showing = widget.show;
  bool _started = false;
  bool _reduced = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_showing || _started) return;
    _started = true;
    _reduced = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _controller
      ..duration = _reduced ? _still : _full
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed) _finish();
      })
      ..forward();
  }

  void _finish() {
    if (mounted && _showing) setState(() => _showing = false);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Hidden from the screen reader until the splash is gone.
        ExcludeSemantics(excluding: _showing, child: widget.child),
        if (_showing)
          GestureDetector(
            key: const ValueKey('brand-splash'),
            behavior: HitTestBehavior.opaque,
            onTap: _finish,
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final t = _reduced ? 1.0 : _controller.value;
                final fade = _reduced ? 0.0 : const Interval(0.88, 1, curve: Curves.easeOut).transform(t);
                return Opacity(opacity: 1 - fade, child: _SplashPage(progress: t));
              },
            ),
          ),
      ],
    );
  }
}

class _SplashPage extends StatelessWidget {
  const _SplashPage({required this.progress});

  final double progress;

  // Drawn at the size of Android's splash (android/app/src/main/res), so the
  // logo does not move when this page takes over: the shield is 165 high, and
  // the picture has a clear margin around it.
  static const double _markSize = 213;
  static const double _shieldHeight = 165;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      child: LayoutBuilder(
        builder: (context, constraints) => Stack(
          children: [
            Center(child: Image.asset('assets/branding/mediqore-mark.png', width: _markSize, height: _markSize)),
            Positioned(
              top: constraints.maxHeight / 2 + _shieldHeight / 2 + 20,
              left: 24,
              right: 24,
              child: FittedBox(fit: BoxFit.scaleDown, child: BrandWordmark(progress: progress)),
            ),
          ],
        ),
      ),
    );
  }
}

/// "MediQore" being written: each letter rises into place after the one before
/// it, then a line is drawn under the name. The name is Latin, so it runs left
/// to right in both languages.
class BrandWordmark extends StatelessWidget {
  const BrandWordmark({super.key, required this.progress});

  /// 0 is an empty line, 1 the finished name.
  final double progress;

  static const _style = TextStyle(
    fontFamily: 'Roboto',
    fontSize: 44,
    height: 1.2,
    fontWeight: FontWeight.w800,
    letterSpacing: 1.5,
    color: Colors.white, // The gradient paints over it.
  );

  // When the letters and the line are drawn, as parts of the whole animation.
  static const double _writeFrom = 0.08;
  static const double _writeTo = 0.6;
  static const double _letterTakes = 0.16;

  @override
  Widget build(BuildContext context) {
    final name = AppLocalizations.of(context).appTitle;
    final letters = name.characters.toList();
    final step = (_writeTo - _writeFrom - _letterTakes) / (letters.length - 1);
    final line = const Interval(0.52, 0.74, curve: Curves.easeInOut).transform(progress);
    return Semantics(
      label: name,
      excludeSemantics: true,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: MediaQuery.withNoTextScaling(
          child: IntrinsicWidth(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ShaderMask(
                  blendMode: BlendMode.srcIn,
                  shaderCallback: (bounds) => const LinearGradient(
                    colors: [AppColors.primaryDark, AppColors.primary, Color(0xFFB0679F)],
                  ).createShader(bounds),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (index, letter) in letters.indexed)
                        _letter(letter, _writeFrom + index * step),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Transform.scale(
                  scaleX: line,
                  alignment: Alignment.centerLeft,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(gradient: AppColors.headerGradient, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _letter(String letter, double from) {
    final t = Interval(from, from + _letterTakes, curve: Curves.easeOutCubic).transform(progress);
    return Opacity(
      opacity: t,
      child: Transform.translate(
        offset: Offset(-10 * (1 - t), 18 * (1 - t)),
        child: Text(letter, style: _style),
      ),
    );
  }
}
