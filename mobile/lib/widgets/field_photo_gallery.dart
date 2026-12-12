import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import 'curved_header.dart';

const _photoCount = 5;
String _photoAsset(int index) => 'assets/field-photos/visit-${index + 1}.webp';

/// An offline gallery that advances only while the dashboard is visible.
class FieldPhotoGallery extends StatefulWidget {
  const FieldPhotoGallery({super.key});

  @override
  State<FieldPhotoGallery> createState() => _FieldPhotoGalleryState();
}

class _FieldPhotoGalleryState extends State<FieldPhotoGallery> {
  static const _firstPage = _photoCount * 1000;
  static const _interval = Duration(seconds: 3);
  final _pages = PageController(initialPage: _firstPage);
  late final AppLifecycleListener _lifecycle;
  int _page = _firstPage;
  bool _foreground = true;
  bool _dragging = false;
  bool _viewerOpen = false;
  bool _paginationFocused = false;
  Timer? _rotation;

  int get _selected => _page % _photoCount;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onStateChange: (state) {
        _foreground = state == AppLifecycleState.resumed;
        _scheduleRotation();
      },
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _scheduleRotation();
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _rotation?.cancel();
    _pages.dispose();
    super.dispose();
  }

  void _scheduleRotation() {
    _rotation?.cancel();
    final media = MediaQuery.of(context);
    final isCurrent = ModalRoute.isCurrentOf(context) != false;
    if (!_foreground || _dragging || _viewerOpen || _paginationFocused || !isCurrent ||
        media.disableAnimations || media.accessibleNavigation) {
      return;
    }
    _rotation = Timer(_interval, () {
      if (_pages.hasClients) {
        unawaited(_pages.animateToPage(_page + 1, duration: AppMotion.medium, curve: AppMotion.enter));
      }
      _scheduleRotation();
    });
  }

  bool _onScroll(ScrollNotification event) {
    if (event is ScrollStartNotification && event.dragDetails != null) {
      _dragging = true;
      _rotation?.cancel();
    } else if (event is ScrollEndNotification && _dragging) {
      _dragging = false;
      _scheduleRotation();
    }
    return false;
  }

  void _select(int index) {
    _pages.jumpToPage(_page - _selected + index);
    _scheduleRotation();
  }

  Future<void> _open(int index, List<String> captions) async {
    _viewerOpen = true;
    _rotation?.cancel();
    await Navigator.of(context).push<void>(
      AppRoutes.screen(_FieldPhotoViewer(initialPhoto: index, captions: captions)),
    );
    if (!mounted) return;
    _viewerOpen = false;
    _scheduleRotation();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final captions = [
      l10n.fieldPhotoRegistration,
      l10n.fieldPhotoBloodPressure,
      l10n.fieldPhotoNewborn,
      l10n.fieldPhotoPolio,
      l10n.fieldPhotoSupervisor,
    ];
    final slotWidth = MediaQuery.accessibleNavigationOf(context) ? 48.0 : 16.0;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final previous = (_selected - 1) % _photoCount;
    final next = (_selected + 1) % _photoCount;
    return Card(
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: AppColors.border),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(6),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: AspectRatio(
                aspectRatio: 16 / 9,
                child: NotificationListener<ScrollNotification>(
                  onNotification: _onScroll,
                  child: PageView.builder(
                    controller: _pages,
                    onPageChanged: (page) => setState(() => _page = page),
                    itemBuilder: (context, page) {
                      final index = page % _photoCount;
                      return InkWell(
                        onTap: () => _open(index, captions),
                        child: Image.asset(
                          _photoAsset(index), fit: BoxFit.cover, cacheWidth: 880, semanticLabel: captions[index],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 8, 12, 0),
            child: Text(captions[_selected], style: theme.textTheme.titleMedium, textAlign: TextAlign.center),
          ),
          Center(
            child: Focus(
              onFocusChange: (focused) {
                setState(() => _paginationFocused = focused);
                _scheduleRotation();
              },
              onKeyEvent: (_, event) {
                if (event is! KeyDownEvent) return KeyEventResult.ignored;
                final key = event.logicalKey;
                if (key != LogicalKeyboardKey.arrowLeft && key != LogicalKeyboardKey.arrowRight) {
                  return KeyEventResult.ignored;
                }
                _select((key == LogicalKeyboardKey.arrowRight) != rtl ? next : previous);
                return KeyEventResult.handled;
              },
              child: Semantics(
                label: l10n.homeFieldPhotos,
                value: captions[_selected],
                increasedValue: captions[next],
                decreasedValue: captions[previous],
                slider: true,
                onIncrease: () => _select(next),
                onDecrease: () => _select(previous),
                excludeSemantics: true,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTapUp: (details) {
                    final slot = (details.localPosition.dx / slotWidth).floor().clamp(0, _photoCount - 1).toInt();
                    _select(rtl ? _photoCount - 1 - slot : slot);
                  },
                  child: SizedBox(
                    height: 48,
                    width: slotWidth * _photoCount,
                    child: Center(
                      child: Container(
                        height: 28,
                        decoration: BoxDecoration(
                          color: AppColors.primarySoft,
                          borderRadius: BorderRadius.circular(14),
                          border: _paginationFocused ? Border.all(color: AppColors.primaryDark) : null,
                        ),
                        child: Row(
                          children: [
                            for (var index = 0; index < _photoCount; index++)
                              Expanded(
                                child: Semantics(
                                  label: captions[index],
                                  selected: index == _selected,
                                  child: Tooltip(
                                    message: captions[index],
                                    child: Center(
                                      child: AnimatedContainer(
                                        duration: AppMotion.of(context, AppMotion.short),
                                        width: index == _selected ? 14 : 7,
                                        height: 7,
                                        decoration: BoxDecoration(
                                          borderRadius: BorderRadius.circular(999),
                                          color: index == _selected ? AppColors.primaryDark : AppColors.fieldBorder,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FieldPhotoViewer extends StatefulWidget {
  const _FieldPhotoViewer({required this.initialPhoto, required this.captions});

  final int initialPhoto;
  final List<String> captions;

  @override
  State<_FieldPhotoViewer> createState() => _FieldPhotoViewerState();
}

class _FieldPhotoViewerState extends State<_FieldPhotoViewer> {
  final _transform = TransformationController();
  final _pointers = <int>{};
  late int _selected = widget.initialPhoto;
  Offset? _swipeStart;

  @override
  void dispose() {
    _transform.dispose();
    super.dispose();
  }

  void _changePhoto(int step) {
    _transform.value = Matrix4.identity();
    setState(() => _selected = (_selected + step) % _photoCount);
  }

  void _finishSwipe(PointerUpEvent event) {
    _pointers.remove(event.pointer);
    final start = _swipeStart;
    _swipeStart = null;
    if (start == null || _transform.value.getMaxScaleOnAxis() > 1.01) return;
    final delta = event.localPosition - start;
    if (delta.dx.abs() < 48 || delta.dx.abs() < delta.dy.abs() * 1.5) return;
    final forward = Directionality.of(context) == TextDirection.rtl ? delta.dx > 0 : delta.dx < 0;
    _changePhoto(forward ? 1 : -1);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final caption = widget.captions[_selected];
    return Scaffold(
      appBar: PlumAppBar(title: Text(caption)),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Listener(
                behavior: HitTestBehavior.opaque,
                onPointerDown: (event) {
                  _pointers.add(event.pointer);
                  _swipeStart = _pointers.length == 1 && _transform.value.getMaxScaleOnAxis() <= 1.01
                      ? event.localPosition
                      : null;
                },
                onPointerUp: _finishSwipe,
                onPointerCancel: (event) {
                  _pointers.remove(event.pointer);
                  _swipeStart = null;
                },
                child: InteractiveViewer(
                  transformationController: _transform,
                  maxScale: 4,
                  child: SizedBox.expand(
                    child: Image.asset(_photoAsset(_selected), fit: BoxFit.contain, semanticLabel: caption),
                  ),
                ),
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  tooltip: l10n.fieldPhotoPrevious,
                  onPressed: () => _changePhoto(-1),
                  icon: const BackButtonIcon(),
                ),
                Flexible(child: Text(l10n.fieldPhotoIllustration, textAlign: TextAlign.center)),
                IconButton(
                  tooltip: l10n.fieldPhotoNext,
                  onPressed: () => _changePhoto(1),
                  icon: const Icon(Icons.arrow_forward),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
