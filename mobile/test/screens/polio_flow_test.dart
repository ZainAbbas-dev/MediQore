import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/app_services.dart';
import 'package:mediqore/data/polio_repository.dart';
import 'package:mediqore/l10n/app_localizations.dart';
import 'package:mediqore/location/location_service.dart';
import 'package:mediqore/screens/polio_screen.dart';
import 'package:mediqore/settings/app_settings.dart';
import 'package:mediqore/sync/sync_service.dart';
import 'package:mediqore/theme/app_colors.dart';
import 'package:mediqore/theme/app_theme.dart';
import 'package:mediqore/widgets/app_cards.dart';
import 'package:mediqore/widgets/curved_header.dart';
import 'package:mediqore/widgets/form_fields.dart';
import 'package:mediqore/widgets/sync_feedback.dart';

import '../helpers.dart';
import '../support/fake_location_service.dart';
import '../support/fake_sync_server.dart';

void main() {
  const queuedSave = 'Saved on this phone. It will be sent at the next sync.';
  const roundId = 'c4297b00-f76b-4caf-9f2e-2c6199862821';
  final now = DateTime.now().toUtc().add(const Duration(hours: 5));
  final today = DateTime.utc(now.year, now.month, now.day);
  late FakeSyncServer server;
  late AppServices services;
  late FakeLocationService gps;
  late String householdId;

  String day(DateTime date) => date.toIso8601String().substring(0, 10);

  Map<String, String> round(String id, String name, int startOffset, int endOffset) => {
    'id': id,
    'name': name,
    'startsOn': day(today.add(Duration(days: startOffset))),
    'endsOn': day(today.add(Duration(days: endOffset))),
    'vaccineType': 'OPV',
  };

  setUp(() {
    server = FakeSyncServer();
    gps = FakeLocationService();
    services = testServices(server, null, null, gps);
  });
  tearDown(() => services.dispose());

  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pumpAndSettle();
  }

  Future<void> open(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    expect(finder.hitTestable(), findsOneWidget);
    await tester.runAsync(() async {
      await tester.tap(finder);
      await Future<void>.delayed(const Duration(milliseconds: 200));
    });
    await tester.pumpAndSettle();
    await settle(tester);
  }

  Future<void> expectAfterNavigation(WidgetTester tester, Finder finder) async {
    for (var frame = 0; frame < 12 && finder.evaluate().isEmpty; frame++) {
      await settle(tester);
    }
    final route = tester.widgetList<CurvedHeader>(find.byType(CurvedHeader)).map((header) => header.title).join(' | ');
    expect(finder, findsOneWidget, reason: 'Actual: visible header $route');
  }

  Finder outcome(String child, String label) => find.descendant(
    of: find.ancestor(of: find.text(child), matching: find.byType(SectionCard)),
    matching: find.widgetWithText(ChoiceChip, label),
  );

  Finder field(String label) => find.descendant(
    of: find.byWidgetPredicate((widget) => widget is AppTextField && widget.label == label),
    matching: find.byType(TextFormField),
  );

  Future<void> pumpCampaign(WidgetTester tester, Locale locale, {bool withChildren = true, bool online = false}) async {
    tester.view.physicalSize = const Size(780, 3040);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.runAsync(() async {
      await activateApp(services, server);
      server.offline = !online;
      await services.autoSync.run();
      final user = services.session.user!;
      await services.db.writeState(SyncService.configKey, jsonEncode({
        'campaigns': [
          round(roundId, 'December round', -1, 2),
          round('3b6c5922-e5f7-4cfc-8e77-f9af7fc6c8b7', 'Future round', 3, 5),
          round('b44a2501-4a67-4281-834f-89ad7707bf9f', 'Ended round', -6, -2),
        ],
      }));
      final household = await services.households.create(
        householdNumber: 'HH-7', village: 'Synthetic village', areaId: user.areaId, createdBy: user.id,
      );
      householdId = household.id;
      if (withChildren) {
        final dob = today.subtract(const Duration(days: 500));
        await services.data.polio.addChild(
          user: user, householdId: householdId, name: 'Ali', dateOfBirth: dob, sex: ChildSex.male,
        );
        await services.data.polio.addChild(
          user: user, householdId: householdId, name: 'Fatima', dateOfBirth: dob, sex: ChildSex.female,
        );
      }
    });
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.light(urdu: locale == AppSettings.urdu),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => SyncFeedback(services: services, child: child!),
      home: PolioScreen(services: services),
    ));
    await settle(tester);
  }

  testWidgets('records a refusal with reason offline and opens the same-round revisit', (tester) async {
    final l10n = lookupAppLocalizations(AppSettings.english);
    await pumpCampaign(tester, AppSettings.english);
    expect(find.text('Future round'), findsNothing);
    expect(find.text('Ended round'), findsNothing);
    await open(tester, find.text('December round'));
    await open(tester, find.text(l10n.polioHouseholdNumber('HH-7')));

    await open(tester, outcome('Ali', l10n.polioVaccinated));
    await open(tester, outcome('Fatima', l10n.polioRefused));
    final revisitAlert = find.widgetWithText(NoticeCard, l10n.polioRevisitScheduled);
    expect(tester.widget<NoticeCard>(revisitAlert).tone, NoticeTone.attention);
    expect(find.descendant(of: revisitAlert, matching: find.text('Fatima')), findsOneWidget);
    final addChild = find.widgetWithText(FilledButton, l10n.polioNewChild);
    await tester.ensureVisible(revisitAlert);
    await settle(tester);
    expect(tester.getRect(addChild).center.dx, closeTo(tester.view.physicalSize.width / tester.view.devicePixelRatio / 2, 1));
    expect(tester.getRect(revisitAlert).top - tester.getRect(addChild).bottom, greaterThanOrEqualTo(12));
    await open(tester, find.text(l10n.polioSaveHouseholdVisit));
    expect(find.text(l10n.polioChooseReason), findsOneWidget);
    expect(
      await tester.runAsync(() => services.data.polio.latestVisit(roundId, householdId, services.session.user!.areaId!)),
      isNull,
    );

    await open(tester, find.byType(DropdownButtonFormField<PolioRefusalReason>));
    await open(tester, find.text(l10n.polioMisinformation).last);
    expect(find.text(l10n.polioPartiallyCovered), findsOneWidget);
    await open(tester, find.text(l10n.polioSaveHouseholdVisit));
    expect(find.text(queuedSave), findsOneWidget);
    await open(tester, find.text(l10n.polioRevisitListTitle));
    expect(find.text('Fatima'), findsOneWidget);
    expect(find.text('Ali'), findsNothing);
    expect(find.text(l10n.polioRevisitsByDate), findsOneWidget);
    expect(find.text(l10n.polioLocationFallback), findsNothing);
    expect(find.text(l10n.polioRetryLocation), findsNothing);
    expect(find.byIcon(Icons.my_location), findsNothing);
    expect(gps.calls, 0);
    await open(tester, find.text('Fatima'));
    expect(tester.widget<ChoiceChip>(outcome('Ali', l10n.polioVaccinated)).onSelected, isNull);
    expect(tester.widget<ChoiceChip>(outcome('Fatima', l10n.polioRefused)).selected, isTrue);
  });

  testWidgets('shows the Urdu priority list and saves a visit with no eligible children', (tester) async {
    final l10n = lookupAppLocalizations(AppSettings.urdu);
    await pumpCampaign(tester, AppSettings.urdu, withChildren: false);
    final header = tester.element(find.text(l10n.polioCampaignsTitle));
    expect(Directionality.of(header), TextDirection.rtl);
    await open(tester, find.text(l10n.polioNoOpvTitle));
    expect(find.text(l10n.polioNoPriorityChildren), findsOneWidget);
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await settle(tester);
    await open(tester, find.text('December round'));
    await open(tester, find.text(l10n.polioHouseholdNumber('HH-7')));
    expect(find.text(l10n.polioNoEligibleChild), findsWidgets);
    await open(tester, find.text(l10n.polioSaveHouseholdVisit));
    final latest = await tester.runAsync(
      () => services.data.polio.latestVisit(roundId, householdId, services.session.user!.areaId!),
    );
    expect(latest?.status, PolioHouseholdStatus.noEligibleChild);
  });

  testWidgets('campaign actions are compact and centered on a narrow phone', (tester) async {
    final l10n = lookupAppLocalizations(AppSettings.english);
    await pumpCampaign(tester, AppSettings.english, withChildren: false);
    tester.view.physicalSize = const Size(640, 1280);
    await tester.pumpAndSettle();
    final title = tester.getTopLeft(find.text(l10n.polioCampaignsTitle));
    final surface = tester.getTopLeft(find.byType(PlumHeaderSurface));
    expect(title.dy - surface.dy, greaterThanOrEqualTo(20));

    Rect buttonRect(String label, Color background) {
      final button = find.widgetWithText(FilledButton, label);
      final style = tester.widget<FilledButton>(button).style;
      expect(style?.backgroundColor?.resolve({}), background);
      expect(style?.minimumSize?.resolve({}), const Size(48, 48));
      final rect = tester.getRect(button);
      expect(rect.height, greaterThanOrEqualTo(48));
      expect(rect.width, lessThanOrEqualTo(288));
      return rect;
    }

    expect(buttonRect(l10n.polioNoOpvTitle, AppColors.primary).center.dx, closeTo(160, 1));
    await open(tester, find.text('December round'));
    final revisit = buttonRect(l10n.polioRevisitListTitle, AppColors.primaryLight);
    final household = buttonRect(l10n.polioNewHousehold, AppColors.primaryLight);
    if (revisit.top == household.top) {
      expect(revisit.expandToInclude(household).center.dx, closeTo(160, 1));
    } else {
      expect(revisit.center.dx, closeTo(160, 1));
      expect(household.center.dx, closeTo(160, 1));
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('registers a household and a child offline and shows the new child on the visit', (tester) async {
    final l10n = lookupAppLocalizations(AppSettings.english);
    await pumpCampaign(tester, AppSettings.english, withChildren: false);
    await open(tester, find.text('December round'));
    await open(tester, find.text(l10n.polioNewHousehold));
    expect(find.text('${l10n.regHouseholdNumber} *'), findsNothing);
    expect(find.text('${l10n.gpsLabel} *'), findsNothing);
    await tester.enterText(field(l10n.regVillage), 'New village');
    await open(tester, find.text(l10n.kitSaveButton));
    expect(find.text(l10n.polioHouseholdRequired), findsOneWidget);
    await tester.enterText(field(l10n.regAddress), 'House near the mosque');
    await open(tester, find.text(l10n.kitSaveButton));
    final homes = await tester.runAsync(services.households.all);
    final home = homes!.singleWhere((home) => home.village == 'New village');
    expect(home.householdNumber, isNull);
    expect(home.latitude, isNull);
    expect(home.longitude, isNull);
    expect(find.text(queuedSave), findsOneWidget);
    await expectAfterNavigation(tester, find.text('House near the mosque'));
    await open(tester, find.text('House near the mosque'));
    await open(tester, find.text(l10n.polioNewChild));
    await tester.enterText(field(l10n.polioChildName), 'Amina');
    await open(tester, find.text(l10n.polioChooseDate));
    await open(tester, find.text('OK'));
    final sexSelector = find.byType(PopupMenuButton<ChildSex>);
    final girlOption = find.widgetWithText(PopupMenuItem<ChildSex>, l10n.polioFemale);
    await open(tester, sexSelector);
    expect(tester.getRect(girlOption).top, greaterThanOrEqualTo(tester.getRect(sexSelector).bottom));
    await open(tester, girlOption);
    await open(tester, sexSelector);
    expect(find.descendant(of: girlOption, matching: find.byIcon(Icons.check)), findsOneWidget);
    await open(tester, girlOption);
    await open(tester, find.text(l10n.kitSaveButton));
    expect(find.text('Amina'), findsOneWidget);
    expect(find.text(queuedSave), findsOneWidget);
    await open(tester, outcome('Amina', l10n.polioNotAvailable));
    await open(tester, find.text(l10n.polioSaveHouseholdVisit));
    expect(find.text(queuedSave), findsOneWidget);

    final user = services.session.user!;
    final priority = await tester.runAsync(() => services.data.polio.noOpvChildren(user.areaId!));
    expect(priority?.map((child) => child.name), ['Amina']);

    server.offline = false;
    final syncOutcome = await tester.runAsync(services.autoSync.run);
    expect(tester.takeException(), isNull);
    expect(syncOutcome?.report?.pushed, greaterThan(0));
    await settle(tester);
    expect(find.text(queuedSave), findsNothing);
    expect(find.text('Sent'), findsOneWidget);
  });

  testWidgets('an online polio household registration waits for the server confirmation', (tester) async {
    final l10n = lookupAppLocalizations(AppSettings.english);
    await pumpCampaign(tester, AppSettings.english, withChildren: false, online: true);
    await open(tester, find.text('December round'));
    await open(tester, find.text(l10n.polioNewHousehold));
    await tester.enterText(field(l10n.regHouseholdNumber), 'HH-99');
    await tester.enterText(field(l10n.regVillage), 'New village');
    await tester.enterText(field(l10n.regAddress), 'House 99');
    await open(tester, find.text(l10n.gpsCaptureButton));
    await open(tester, find.text(l10n.kitSaveButton));
    expect(find.text(queuedSave), findsNothing);
    expect(find.text('Sent'), findsNothing);

    final syncOutcome = await tester.runAsync(services.autoSync.run);
    expect(tester.takeException(), isNull);
    expect(syncOutcome?.report?.pushed, greaterThan(0));
    await settle(tester);
    expect(find.text(queuedSave), findsNothing);
    expect(find.text('Sent'), findsOneWidget);
  });

  testWidgets('falls back to due dates and retries nearest-first sorting if GPS fails', (tester) async {
    final l10n = lookupAppLocalizations(AppSettings.english);
    await pumpCampaign(tester, AppSettings.english, withChildren: false);
    await tester.runAsync(() async {
      final user = services.session.user!;
      final repo = services.data.polio;
      final round = (await repo.activeRounds()).single;
      for (final (name, latitude, visitDay) in [
        ('Zara', 33.69, today),
        ('Aman', 34.9, today),
        ('Ayesha', null, today.subtract(const Duration(days: 1))),
      ]) {
        final house = await services.households.create(
          householdNumber: 'House $name', areaId: user.areaId, createdBy: user.id,
          latitude: latitude, longitude: latitude == null ? null : 73,
        );
        final child = await repo.addChild(
          user: user, householdId: house.id, name: name,
          dateOfBirth: today.subtract(const Duration(days: 500)), sex: ChildSex.female,
        );
        await repo.saveVisit(
          user: user,
          round: round,
          householdId: house.id,
          visitedOn: visitDay,
          outcomes: [PolioOutcome(childId: child.id, status: PolioChildStatus.notAvailable)],
        );
      }
    });
    gps.result = const LocationResult.failed(LocationProblem.denied);
    await open(tester, find.text('December round'));
    await open(tester, find.text(l10n.polioRevisitListTitle));
    expect(find.byIcon(Icons.my_location), findsNothing);
    expect(find.text(l10n.polioLocationFallback), findsOneWidget);
    expect(find.text(l10n.polioLocationMissing), findsNothing);
    expect(tester.getTopLeft(find.text('Ayesha')).dy, lessThan(tester.getTopLeft(find.text('Aman')).dy));
    expect(tester.getTopLeft(find.text('Aman')).dy, lessThan(tester.getTopLeft(find.text('Zara')).dy));

    gps.result = const LocationResult.found(LocationFix(latitude: 33.684412, longitude: 73, accuracyMetres: 8));
    await open(tester, find.widgetWithText(TextButton, l10n.polioRetryLocation));
    expect(find.text(l10n.polioLocationFallback), findsNothing);
    expect(find.text(l10n.polioLocationMissing), findsOneWidget);
    expect(find.text(l10n.polioRetryLocation), findsNothing);
    expect(tester.getTopLeft(find.text('Zara')).dy, lessThan(tester.getTopLeft(find.text('Aman')).dy));
    expect(tester.getTopLeft(find.text('Aman')).dy, lessThan(tester.getTopLeft(find.text('Ayesha')).dy));
  });
}
