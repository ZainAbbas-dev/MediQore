import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../theme/app_motion.dart';

/// A local photo gallery. Playback is opt-in and stops when the user swipes
/// or opens a photo, or when the app goes into the background.
class FieldPhotoGallery extends StatefulWidget {
  const FieldPhotoGallery({super.key});

  @override
  State<FieldPhotoGallery> createState() => _FieldPhotoGalleryState();
}

class _FieldPhotoGalleryState extends State<FieldPhotoGallery> {
  final _pages = PageController();
  late final AppLifecycleListener _lifecycle;
  int _selected = 0;
  Timer? _rotation;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _pause);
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

  void _play(int photoCount) {
    setState(() {
      _rotation = Timer.periodic(const Duration(seconds: 7), (_) {
        if (ModalRoute.of(context)?.isCurrent == false || MediaQuery.disableAnimationsOf(context)) {
          _pause();
          return;
        }
        if (!_pages.hasClients) return;
        final next = (_selected + 1) % photoCount;
        if (next == 0) {
          _pages.jumpToPage(next);
        } else {
          unawaited(_pages.animateToPage(next, duration: AppMotion.medium, curve: AppMotion.enter));
        }
      });
    });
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
    final formatNumber = MaterialLocalizations.of(context).formatDecimal;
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
      child: Column(
        children: [
          AspectRatio(
            aspectRatio: 16 / 9,
            child: NotificationListener<ScrollStartNotification>(
              onNotification: (event) {
                if (event.dragDetails != null) _pause();
                return false;
              },
              child: PageView.builder(
                controller: _pages,
                itemCount: captions.length,
                onPageChanged: (index) => setState(() => _selected = index),
                itemBuilder: (context, index) => InkWell(
                  onTap: () => _open(index, captions[index]),
                  child: Image.asset(
                    _asset(index),
                    fit: BoxFit.cover,
                    cacheWidth: 880,
                    semanticLabel: captions[index],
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
                Text('${formatNumber(_selected + 1)} / ${formatNumber(captions.length)}', textDirection: TextDirection.ltr),
                IconButton(
                  tooltip: playing ? l10n.fieldPhotosPause : l10n.fieldPhotosPlay,
                  onPressed: playing
                      ? _pause
                      : MediaQuery.disableAnimationsOf(context)
                      ? null
                      : () => _play(captions.length),
                  icon: Icon(playing ? Icons.pause : Icons.play_arrow),
                ),
              ],
            ),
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
      appBar: AppBar(title: Text(caption)),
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
