import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_colors.dart';
import '../theme/app_motion.dart';
import 'curved_header.dart';

/// A local photo gallery that pauses when the worker interacts with it.
class FieldPhotoGallery extends StatefulWidget {
  const FieldPhotoGallery({super.key});

  @override
  State<FieldPhotoGallery> createState() => _FieldPhotoGalleryState();
}

class _FieldPhotoGalleryState extends State<FieldPhotoGallery> {
  static const _photoCount = 5;
  static const _interval = Duration(seconds: 3);
  final _pages = PageController();
  late final AppLifecycleListener _lifecycle;
  int _page = 0;
  bool _checkedInitialMotion = false;
  Timer? _rotation;

  int get _selected => _page % _photoCount;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _pause);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (!_checkedInitialMotion && !reduceMotion) _startRotation();
    _checkedInitialMotion = true;
    if (reduceMotion) {
      _rotation?.cancel();
      _rotation = null;
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    _rotation?.cancel();
    _pages.dispose();
    super.dispose();
  }

  void _pause() {
    if (_rotation == null) return;
    _rotation!.cancel();
    setState(() => _rotation = null);
  }

  void _startRotation() {
    _rotation = Timer.periodic(_interval, (_) {
      if (ModalRoute.isCurrentOf(context) == false) {
        _pause();
        return;
      }
      if (_pages.hasClients) {
        unawaited(_pages.animateToPage(_page + 1, duration: AppMotion.medium, curve: AppMotion.enter));
      }
    });
  }

  void _select(int index) {
    _pause();
    _pages.jumpToPage(_page - _selected + index);
  }

  String _asset(int index) => 'assets/field-photos/visit-${index + 1}.webp';

  void _open(int index, String caption) {
    _pause();
    Navigator.of(context).push(
      AppRoutes.screen(_FieldPhotoViewer(asset: _asset(index), caption: caption)),
    );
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
    final playing = _rotation != null;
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
                child: NotificationListener<ScrollStartNotification>(
                  onNotification: (event) {
                    if (event.dragDetails != null) _pause();
                    return false;
                  },
                  child: PageView.builder(
                    controller: _pages,
                    onPageChanged: (page) => setState(() => _page = page),
                    itemBuilder: (context, page) {
                      final index = page % _photoCount;
                      return InkWell(
                        onTap: () => _open(index, captions[index]),
                        onFocusChange: (focused) {
                          if (focused) _pause();
                        },
                        child: Image.asset(
                          _asset(index), fit: BoxFit.cover, cacheWidth: 880, semanticLabel: captions[index],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(12, 0, 4, 0),
            child: Row(
              children: [
                Expanded(child: Text(captions[_selected], style: theme.textTheme.titleMedium)),
                IconButton(
                  tooltip: playing ? l10n.fieldPhotosPause : l10n.fieldPhotosPlay,
                  onPressed: playing
                      ? _pause
                      : MediaQuery.disableAnimationsOf(context)
                      ? null
                      : () => setState(_startRotation),
                  icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                ),
              ],
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              for (var index = 0; index < _photoCount; index++)
                Semantics(
                  label: captions[index],
                  selected: index == _selected,
                  child: IconButton(
                    tooltip: captions[index],
                    onPressed: () => _select(index),
                    style: IconButton.styleFrom(
                      minimumSize: const Size(26, 48),
                      maximumSize: const Size(26, 48),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      padding: EdgeInsets.zero,
                    ),
                    icon: AnimatedContainer(
                      duration: AppMotion.of(context, AppMotion.short),
                      width: index == _selected ? 12 : 8,
                      height: index == _selected ? 12 : 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: index == _selected ? AppColors.primaryDark : AppColors.fieldBorder,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _FieldPhotoViewer extends StatelessWidget {
  const _FieldPhotoViewer({required this.asset, required this.caption});

  final String asset;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: PlumAppBar(title: Text(caption)),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: InteractiveViewer(
                maxScale: 4,
                child: SizedBox.expand(
                  child: Image.asset(asset, fit: BoxFit.contain, semanticLabel: caption),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Text(l10n.fieldPhotoIllustration, textAlign: TextAlign.center),
            ),
          ],
        ),
      ),
    );
  }
}
