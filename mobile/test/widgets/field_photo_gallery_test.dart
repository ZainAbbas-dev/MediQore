import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/l10n/app_localizations.dart';
import 'package:mediqore/theme/app_colors.dart';
import 'package:mediqore/widgets/field_photo_gallery.dart';

void main() {
  for (final media in [
    const MediaQueryData(disableAnimations: true),
    const MediaQueryData(accessibleNavigation: true),
  ]) {
    testWidgets('keeps rotation off for accessibility preference ${media.disableAnimations}', (tester) async {
      await tester.pumpWidget(MaterialApp(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            disableAnimations: media.disableAnimations,
            accessibleNavigation: media.accessibleNavigation,
          ),
          child: child!,
        ),
        home: Scaffold(body: ListView(children: const [FieldPhotoGallery()])),
      ));
      await tester.pumpAndSettle();
      final paginator = find.byWidgetPredicate((widget) => widget is Semantics && widget.properties.slider == true);
      expect(tester.getSize(paginator).height, greaterThanOrEqualTo(48));
      expect(tester.getSize(paginator).width, greaterThanOrEqualTo(48));
      final strip = find.descendant(
        of: paginator,
        matching: find.byWidgetPredicate((widget) =>
          widget is Container && widget.decoration is BoxDecoration &&
          (widget.decoration as BoxDecoration).color == AppColors.primarySoft),
      );
      expect(tester.getSize(strip), Size(media.accessibleNavigation ? 240 : 80, 28));
      final pageView = tester.widget<PageView>(find.byType(PageView));
      final initial = pageView.controller!.page;
      await tester.pump(const Duration(seconds: 6));
      expect(pageView.controller!.page, initial);

      final l10n = AppLocalizations.of(tester.element(find.byType(FieldPhotoGallery)));
      await tester.tap(find.byTooltip(l10n.fieldPhotoBloodPressure));
      await tester.pumpAndSettle();
      expect(pageView.controller!.page, initial! + 1);
      await tester.pump(const Duration(seconds: 6));
      expect(pageView.controller!.page, initial + 1);
    });
  }
}
