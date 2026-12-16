import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mediqore/app.dart';
import 'package:mediqore/app_services.dart';
import 'package:mediqore/auth/session.dart';
import 'package:mediqore/l10n/app_localizations.dart';
import 'package:mediqore/screens/activation_screen.dart';
import 'package:mediqore/screens/home_screen.dart';
import 'package:mediqore/screens/lock_screen.dart';
import 'package:mediqore/screens/pin_create_screen.dart';
import 'package:mediqore/screens/pin_reset_screen.dart';
import 'package:mediqore/screens/sign_in_again_screen.dart';
import 'package:mediqore/settings/app_settings.dart';
import 'package:mediqore/theme/app_colors.dart';
import 'package:mediqore/widgets/field_photo_gallery.dart';
import 'package:mediqore/widgets/language_switch.dart';

import '../helpers.dart';
import '../support/fake_dialer.dart';
import '../support/fake_sync_server.dart';

/// The whole app through activation, the PIN, the lock screen, PIN reset and
/// sign-out (M1 FE-2, FE-3), in Urdu.
void main() {
  final l10n = lookupAppLocalizations(AppSettings.urdu);
  late FakeSyncServer server;
  late FakeDialer dialer;
  late AppServices services;
  late DateTime now;

  setUp(() {
    server = FakeSyncServer();
    dialer = FakeDialer();
    now = DateTime.utc(2026, 10, 10, 9);
    services = testServices(server, null, null, null, dialer, () => now);
  });
  tearDown(() => services.dispose());

  Future<void> pumpApp(WidgetTester tester) async {
    // Tall enough that every line of each screen is built and can be found.
    tester.view.physicalSize = const Size(1080, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MediQoreApp(services: services));
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
    await tester.pumpAndSettle();
  }

  // Drift, the PIN hash isolate and the fake HTTP client finish their work
  // outside the test's fake clock, so each action runs inside runAsync before
  // the screen is rebuilt.
  Future<void> settle(WidgetTester tester) async {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 300)));
    await tester.pumpAndSettle();
  }

  Future<void> tapAndWait(WidgetTester tester, Finder finder) async {
    await tester.runAsync(() async {
      await tester.tap(finder);
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
  }

  Future<void> typePin(WidgetTester tester, String pin) async {
    await tester.runAsync(() async {
      for (final digit in pin.split('')) {
        await tester.tap(find.widgetWithText(TextButton, digit));
        await tester.pump();
      }
      await Future<void>.delayed(const Duration(milliseconds: 300));
    });
    await tester.pumpAndSettle();
  }

  Future<void> activateOnScreen(WidgetTester tester, {String password = 'demo-password', String? code}) async {
    await tester.enterText(find.byType(TextFormField).at(0), 'lhw.demo');
    await tester.enterText(find.byType(TextFormField).at(1), password);
    await tester.enterText(find.byType(TextFormField).at(2), code ?? 'K7QM-4R2X');
    await tapAndWait(tester, find.text(l10n.activateButton));
  }

  Future<void> openSettings(WidgetTester tester) async {
    await tester.tap(find.byTooltip(l10n.homeSettingsSection));
    await tester.pumpAndSettle();
  }

  Future<void> lockApp(WidgetTester tester) async {
    services.session.lock(null);
    await tester.runAsync(() => services.session.closed);
    await tester.pumpAndSettle();
  }

  testWidgets('a new phone is activated with its code, gets a PIN and opens the home screen', (tester) async {
    server.addFromAnotherDevice('3f2b6c1a-5d4e-4f7a-9b8c-0d1e2f3a4b5c', 'Dhok Syedan');
    await pumpApp(tester);
    expect(find.text(l10n.activateNote), findsOneWidget);
    final wordmark = find.text(l10n.appTitle);
    final style = tester.widget<Text>(wordmark).style!;
    final headline = Theme.of(tester.element(wordmark)).textTheme.headlineMedium!;
    expect(style.fontFamily, headline.fontFamily);
    expect(style.fontSize, headline.fontSize! + 4);
    expect(style.fontWeight, FontWeight.w800);
    for (final label in [l10n.loginUsername, l10n.fieldPassword, l10n.activateCodeLabel]) {
      expect(find.text('$label *'), findsOneWidget);
    }
    expect(
      find.byWidgetPredicate(
        (widget) => widget is Image && widget.image is AssetImage &&
            (widget.image as AssetImage).assetName == 'assets/branding/activation-newborn.webp',
      ),
      findsOneWidget,
    );

    await activateOnScreen(tester);
    expect(find.text(l10n.activateCodeInvalid), findsOneWidget, reason: 'no code issued yet');

    server.issueActivationCode();
    await activateOnScreen(tester, code: 'k7qm4r2x');
    expect(find.byType(PinCreateScreen), findsOneWidget);
    expect(find.text('${l10n.pinStepEnter} *'), findsOneWidget);

    await typePin(tester, '246810');
    expect(find.text('${l10n.pinStepRepeat} *'), findsOneWidget);
    await typePin(tester, '246811');
    expect(find.text(l10n.pinMismatch), findsOneWidget);
    expect(find.text('${l10n.pinStepEnter} *'), findsOneWidget);

    await typePin(tester, '246810');
    await typePin(tester, '246810');
    await settle(tester);

    expect(find.byType(HomeScreen), findsOneWidget);
    expect(find.text('Demo LHW'), findsOneWidget);
    expect(find.text('Demo Area 1 · LHW-DEMO-001'), findsOneWidget);
  });

  testWidgets('a wrong password and a missing connection are explained', (tester) async {
    server.issueActivationCode();
    await pumpApp(tester);

    await activateOnScreen(tester, password: 'wrong');
    expect(find.text(l10n.loginWrongPassword), findsOneWidget);

    server.offline = true;
    await activateOnScreen(tester);
    expect(find.text(l10n.loginNeedsInternet), findsOneWidget);
    expect(find.byType(PinCreateScreen), findsNothing);
  });

  testWidgets('Home uses the verified Urdu name when the phone switches language offline', (tester) async {
    server.fullName = 'Sadia Khan';
    server.fullNameUr = 'سعدیہ خان';
    await tester.runAsync(() => activateApp(services, server));
    server.offline = true;
    await pumpApp(tester);
    expect(find.text('سعدیہ خان'), findsOneWidget);
    await services.settings.setLocale(AppSettings.english);
    await tester.pumpAndSettle();
    expect(find.text('Sadia Khan'), findsOneWidget);
  });

  group('on an activated phone', () {
    setUp(() async {
      await activateApp(services, server);
    });

    testWidgets('Home keeps its logo beside the wordmark and uses the requested sizes in both languages', (tester) async {
      await pumpApp(tester);
      final home = find.byType(HomeScreen);
      final gradient = find.descendant(
        of: home,
        matching: find.byWidgetPredicate(
          (widget) => widget is Ink &&
              widget.decoration is ShapeDecoration &&
              (widget.decoration as ShapeDecoration).gradient is LinearGradient,
        ),
      );
      expect(gradient, findsOneWidget);
      final fill = (tester.widget<Ink>(gradient).decoration as ShapeDecoration).gradient as LinearGradient;
      expect(fill.colors, const [Color(0xFF572B4F), Color(0xFF723D67), Color(0xFF87517C)]);
      final logo = find.descendant(of: home, matching: find.byKey(const ValueKey('mediqore-brand-mark')));
      final wordmark = find.descendant(of: home, matching: find.text('MediQore'));
      final workerName = find.descendant(of: home, matching: find.text('Demo LHW'));
      final settings = find.descendant(of: home, matching: find.byIcon(Icons.settings));

      void checkHeader({required double titleSize, required double nameSize, required TextDirection direction}) {
        expect(tester.widget<Text>(wordmark).style?.fontSize, titleSize);
        expect(tester.widget<Text>(workerName).style?.fontSize, nameSize);
        expect(Directionality.of(tester.element(workerName)), direction);
        expect(tester.getCenter(logo).dx, lessThan(tester.getCenter(wordmark).dx));
        expect(tester.getCenter(logo).dy, closeTo(tester.getCenter(wordmark).dy, 1));
        expect(tester.getCenter(wordmark).dx, lessThan(tester.getCenter(settings).dx));
      }

      checkHeader(titleSize: 25, nameSize: 22.4, direction: TextDirection.rtl);
      await services.settings.setLocale(AppSettings.english);
      await tester.pumpAndSettle();
      checkHeader(titleSize: 24, nameSize: 20, direction: TextDirection.ltr);
    });

    testWidgets('Today’s Work keeps the three actions equal on a narrow dashboard', (tester) async {
      await pumpApp(tester);
      tester.view.physicalSize = const Size(640, 1800);
      await tester.pumpAndSettle();
      for (final locale in [AppSettings.urdu, AppSettings.english]) {
        await services.settings.setLocale(locale);
        await tester.pumpAndSettle();
        final strings = lookupAppLocalizations(locale);
        final actions = [strings.patientsNewButton, strings.homePatientsButton, strings.polioCampaignsTitle]
            .map((title) => find.ancestor(of: find.text(title), matching: find.byType(Card)).first)
            .toList();
        for (final action in actions) {
          expect(tester.widget<Card>(action).color, AppColors.primaryLight);
        }
        expect(find.descendant(of: actions[1], matching: find.byIcon(Icons.monitor_heart_outlined)), findsOneWidget);
        expect(tester.takeException(), isNull);
        final cards = actions.map(tester.getRect).toList();
        for (final card in cards.skip(1)) {
          expect(card.top, closeTo(cards.first.top, 1));
          expect(card.width, closeTo(cards.first.width, 1));
          expect(card.height, closeTo(cards.first.height, 1));
        }
      }
    });

    testWidgets('the field gallery works offline between Today’s Work and Recent Visits', (tester) async {
      server.offline = true;
      await pumpApp(tester);
      final gallery = find.byType(FieldPhotoGallery);
      expect(tester.getTopLeft(find.text(l10n.homeTodayTasks)).dy, lessThan(tester.getTopLeft(gallery).dy));
      expect(tester.getBottomLeft(gallery).dy, lessThan(tester.getTopLeft(find.text(l10n.homeRecentVisits)).dy));

      String? assetName(Image widget) {
        final provider = widget.image;
        final asset = provider is ResizeImage ? provider.imageProvider : provider;
        return asset is AssetImage ? asset.assetName : null;
      }

      Finder photo(int index) => find.byWidgetPredicate(
        (widget) => widget is Image && assetName(widget) == 'assets/field-photos/visit-$index.webp',
      );
      final carousel = find.descendant(of: gallery, matching: find.byType(PageView));
      final dots = find.descendant(
        of: gallery,
        matching: find.byWidgetPredicate((widget) => widget is Semantics && widget.properties.selected != null),
      );
      expect(dots, findsNWidgets(5));
      final dotCenters = [for (var index = 0; index < 5; index++) tester.getCenter(dots.at(index)).dx];
      for (var index = 1; index < dotCenters.length; index++) {
        expect((dotCenters[index] - dotCenters[index - 1]).abs(), closeTo(16, 1));
      }
      expect(photo(1).hitTestable(), findsOneWidget);
      for (final index in [2, 3, 4, 5, 1]) {
        await tester.pump(const Duration(seconds: 3));
        await tester.pumpAndSettle();
        expect(photo(index).hitTestable(), findsOneWidget);
        final selected = find.descendant(
          of: gallery,
          matching: find.byWidgetPredicate((widget) => widget is Semantics && widget.properties.selected == true),
        );
        expect(tester.widget<Semantics>(selected).properties.label, tester.widget<Image>(photo(index).hitTestable()).semanticLabel);
      }

      // The right-to-left carousel advances with a rightward swipe.
      await tester.drag(carousel, const Offset(460, 0));
      await tester.pumpAndSettle();
      expect(photo(2).hitTestable(), findsOneWidget);

      expect(find.descendant(of: gallery, matching: find.byIcon(Icons.pause)), findsNothing);
      expect(find.descendant(of: gallery, matching: find.byIcon(Icons.play_arrow)), findsNothing);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(photo(3).hitTestable(), findsOneWidget);

      await tester.tap(photo(3).hitTestable());
      await tester.pumpAndSettle();
      final viewer = find.byType(InteractiveViewer);
      expect(viewer, findsOneWidget);
      final fullPhoto = find.descendant(of: viewer, matching: photo(3));
      final initialWidth = tester.getRect(fullPhoto).width;
      final center = tester.getCenter(viewer);
      final left = await tester.startGesture(center - const Offset(48, 0), pointer: 1);
      final right = await tester.startGesture(center + const Offset(48, 0), pointer: 2);
      await left.moveTo(center - const Offset(88, 0));
      await right.moveTo(center + const Offset(88, 0));
      await tester.pump();
      expect(tester.getRect(fullPhoto).width, greaterThan(initialWidth));
      await left.moveTo(center - const Offset(48, 0));
      await right.moveTo(center + const Offset(48, 0));
      await left.up();
      await right.up();
      await tester.pumpAndSettle();
      expect(tester.getRect(fullPhoto).width, closeTo(initialWidth, 2));
      await tester.drag(viewer, const Offset(130, 0));
      await tester.pumpAndSettle();
      expect(find.descendant(of: viewer, matching: photo(4)), findsOneWidget);
      await tester.pump(const Duration(seconds: 9));
      expect(find.descendant(of: viewer, matching: photo(4)), findsOneWidget);
      await tester.drag(viewer, const Offset(-130, 0));
      await tester.pumpAndSettle();
      expect(find.descendant(of: viewer, matching: photo(3)), findsOneWidget);
      final backTooltip = MaterialLocalizations.of(tester.element(viewer)).backButtonTooltip;
      await tester.tap(find.byTooltip(backTooltip));
      await tester.pumpAndSettle();
      expect(photo(3).hitTestable(), findsOneWidget);
      await tester.pump(const Duration(seconds: 3));
      await tester.pumpAndSettle();
      expect(photo(4).hitTestable(), findsOneWidget);
      await tester.tap(dots.at(0));
      await tester.pumpAndSettle();
      expect(photo(1).hitTestable(), findsOneWidget);
    });

    testWidgets('Settings opens its language menu below the opposite corner in Urdu and English', (tester) async {
      await pumpApp(tester);
      await openSettings(tester);
      tester.view.physicalSize = const Size(640, 1280);
      await tester.pumpAndSettle();

      final row = find.byType(LanguageDropdown);
      final selector = find.descendant(of: row, matching: find.byType(PopupMenuButton<Locale>));
      final english = find.widgetWithText(PopupMenuItem<Locale>, 'English');
      final urdu = find.widgetWithText(PopupMenuItem<Locale>, 'اردو');

      Future<void> openMenu(Locale locale) async {
        final label = find.descendant(of: row, matching: find.text(lookupAppLocalizations(locale).languageLabel));
        final trigger = tester.getRect(selector);
        expect(tester.getCenter(label).dy, closeTo(trigger.center.dy, 1));
        await tester.tap(selector);
        await tester.pumpAndSettle();
        final menu = tester.getRect(english);
        expect(menu.top - trigger.bottom, inInclusiveRange(0, 4));
        if (locale == AppSettings.english) {
          expect(tester.getCenter(label).dx, lessThan(trigger.center.dx));
          expect(menu.right, closeTo(trigger.right, 1));
        } else {
          expect(tester.getCenter(label).dx, greaterThan(trigger.center.dx));
          expect(menu.left, closeTo(trigger.left, 1));
        }
      }

      await openMenu(AppSettings.urdu);
      await tester.tap(english);
      await tester.pumpAndSettle();
      await openMenu(AppSettings.english);
      await tester.tap(urdu);
      await tester.pumpAndSettle();
      expect(services.settings.locale, AppSettings.urdu);
    });

    testWidgets('the lock screen opens the app with the PIN, offline', (tester) async {
      await pumpApp(tester);
      await lockApp(tester);
      server.offline = true;

      expect(find.byType(LockScreen), findsOneWidget);
      expect(find.text(l10n.lockGreeting('Demo')), findsOneWidget);
      await typePin(tester, testPin);

      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('shows two and one attempts left, then counts down 30 seconds after each wrong PIN', (tester) async {
      await pumpApp(tester);
      await lockApp(tester);

      final key = find.widgetWithText(TextButton, '1');
      for (final remaining in [2, 1]) {
        await typePin(tester, '000000');
        expect(find.text(l10n.lockAttemptsLeft(remaining)), findsOneWidget);
        expect(find.text(l10n.lockWaitNote), findsNothing);
        expect(tester.widget<TextButton>(key).onPressed, isNotNull);
      }

      Future<void> expectCountdown(String time) async {
        // Tap on the test clock so the countdown can advance with pump().
        for (var i = 0; i < 6; i++) {
          await tester.tap(find.widgetWithText(TextButton, '0'));
          await tester.pump();
        }
        final countdown = find.text(time);
        for (var i = 0; i < 5 && countdown.evaluate().isEmpty; i++) {
          await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 200)));
          await tester.pump();
        }
        expect(countdown, findsOneWidget);
        expect(tester.widget<TextButton>(key).onPressed, isNull);
      }

      await expectCountdown('0:30');
      await tester.pump(const Duration(seconds: 6));
      expect(find.text('0:24'), findsOneWidget);

      await tester.tap(find.text(l10n.emergencyCallButton));
      await tester.pumpAndSettle();
      expect(dialer.dialled, ['0000-1112223']);
      expect(tester.widget<TextButton>(find.widgetWithText(TextButton, '1')).onPressed, isNull);

      await tester.pump(const Duration(seconds: 24));
      now = now.add(const Duration(seconds: 30));
      expect(find.text(l10n.lockWrongPin), findsNothing);

      await expectCountdown('0:30');
      await tester.pump(const Duration(seconds: 30));
      now = now.add(const Duration(seconds: 30));
      expect(find.text(l10n.lockWrongPin), findsNothing);
      await typePin(tester, testPin);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('a forgotten PIN is reset offline with the supervisor\'s reply code', (tester) async {
      await tester.runAsync(() => services.households.create(village: 'Kept'));
      await pumpApp(tester);
      await lockApp(tester);
      server.offline = true;

      await tester.tap(find.text(l10n.lockForgotPin));
      await tester.pumpAndSettle();
      expect(find.byType(PinResetScreen), findsOneWidget);
      final shown = tester.widgetList<Text>(find.byType(Text)).map((t) => t.data ?? '').firstWhere(
            (text) => RegExp(r'^\d{3} \d{3}$').hasMatch(text),
          );
      final challenge = shown.replaceAll(' ', '');
      final call = find.widgetWithText(OutlinedButton, l10n.resetCallSupervisor);
      final replyEntry = find.byType(TextFormField);
      expect(tester.getBottomLeft(find.text(shown)).dy, lessThan(tester.getTopLeft(call).dy));
      expect(tester.getBottomLeft(call).dy, lessThan(tester.getTopLeft(replyEntry).dy));

      await tester.tap(call);
      await tester.pumpAndSettle();
      expect(dialer.dialled, ['0000-1112223']);
      expect(find.text(shown), findsOneWidget);

      await tester.enterText(replyEntry, '11112222');
      await tapAndWait(tester, find.text(l10n.resetCheckButton));
      expect(find.text(l10n.resetWrongReply), findsOneWidget);

      await tester.enterText(find.byType(TextFormField), server.replyCodeFor(challenge));
      await tapAndWait(tester, find.text(l10n.resetCheckButton));
      expect(find.text(l10n.pinResetNewTitle), findsOneWidget);

      await typePin(tester, '777777');
      await typePin(tester, '777777');
      await settle(tester);

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(find.byType(PinResetScreen), findsNothing);
      expect((await tester.runAsync(services.households.all))!.single.village, 'Kept');
    });

    testWidgets('the lock screen dials an updated supervisor number and keeps it for offline calls', (tester) async {
      await pumpApp(tester);
      await lockApp(tester);
      server.supervisors = [
        {'name': 'Syn Supervisor', 'phone': '0000-4445556'},
      ];

      final emergencyCall = find.text(l10n.emergencyCallButton);
      await tapAndWait(tester, emergencyCall);
      expect(dialer.dialled, ['0000-4445556']);
      expect(services.session.stage, SessionStage.locked);

      server.offline = true;
      await tapAndWait(tester, emergencyCall);
      expect(dialer.dialled, ['0000-4445556', '0000-4445556']);
    });

    testWidgets('the emergency call offers every supervisor and reports a dial failure', (tester) async {
      server.supervisors = [
        {'name': 'First Supervisor', 'phone': '0000-1000001'},
        {'name': 'Second Supervisor', 'phone': '0000-2000002'},
      ];
      await tester.runAsync(() => services.session.signInAgain('demo-password'));
      await pumpApp(tester);
      await lockApp(tester);

      await tester.tap(find.text(l10n.emergencyCallButton));
      await tester.pumpAndSettle();
      expect(find.text(l10n.emergencyChooseSupervisor), findsOneWidget);
      await tester.tap(find.text('Second Supervisor'));
      await tester.pumpAndSettle();
      expect(dialer.dialled, ['0000-2000002']);

      dialer.works = false;
      await tester.tap(find.text(l10n.emergencyCallButton));
      await tester.pumpAndSettle();
      await tester.tap(find.text('First Supervisor'));
      await tester.pumpAndSettle();
      expect(find.text(l10n.emergencyCallFailed('0000-1000001')), findsOneWidget);
    });

    testWidgets('locks itself after ten minutes without a touch', (tester) async {
      await pumpApp(tester);
      expect(find.byType(HomeScreen), findsOneWidget);

      await tester.pump(const Duration(minutes: 9));
      await tester.tap(find.text('Demo LHW')); // a touch restarts the timer
      await tester.pump(const Duration(minutes: 9));
      expect(services.session.isUnlocked, isTrue);

      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      expect(find.byType(LockScreen), findsOneWidget);
      expect(find.text(l10n.loginLockedNotice), findsOneWidget);
    });

    testWidgets('sync shows a centered confirmation for seven seconds on the open screen', (tester) async {
      final l10n = lookupAppLocalizations(AppSettings.urdu);
      await tester.runAsync(() => services.households.create(village: 'Pending home').timeout(const Duration(seconds: 15)));
      await pumpApp(tester);
      await openSettings(tester);

      await tester.runAsync(() => services.autoSync.run().timeout(const Duration(seconds: 15)));
      await tester.pumpAndSettle();
      final feedback = find.byKey(const ValueKey('sync-feedback'));
      expect(find.descendant(of: feedback, matching: find.text(l10n.syncSent)), findsOneWidget);
      expect(tester.widget<Material>(feedback).color, AppColors.statusSyncedBackground);
      final rect = tester.getRect(feedback);
      final viewport = tester.view.physicalSize / tester.view.devicePixelRatio;
      expect(rect.center, viewport.center(Offset.zero));
      expect(rect.width, lessThan(viewport.width / 2));

      await tester.pump(const Duration(milliseconds: 6900));
      expect(feedback, findsOneWidget);
      await tester.pump(const Duration(milliseconds: 100));
      expect(feedback, findsNothing);
      final emptySync = await tester.runAsync(() => services.autoSync.run().timeout(const Duration(seconds: 15)));
      expect(emptySync?.report?.pushed, 0);
      await settle(tester);
      expect(feedback, findsNothing);
    }, timeout: const Timeout(Duration(minutes: 1)));

    testWidgets('received and refused changes show labels without counts', (tester) async {
      await services.settings.setLocale(AppSettings.english);
      await pumpApp(tester);
      await tester.runAsync(() async {
        final home = await services.households.create(village: 'Refused home');
        server.rejectIds.add(home.id);
        server.addFromAnotherDevice('3f2b6c1a-5d4e-4f7a-9b8c-0d1e2f3a4b5c', 'Received home');
        await services.autoSync.run();
      });
      await tester.pumpAndSettle();
      final feedback = find.byKey(const ValueKey('sync-feedback'));
      final labels = find.descendant(of: feedback, matching: find.text('Received · Refused'));
      expect(labels, findsOneWidget);
      expect(tester.widget<Material>(feedback).color, AppColors.statusSyncedBackground);
      expect(tester.widget<Text>(labels).style?.color, AppColors.statusSynced);
      await lockApp(tester);
      expect(feedback, findsNothing);
    });

    testWidgets('locking closes every open screen', (tester) async {
      await pumpApp(tester);
      await openSettings(tester);
      await tapAndWait(tester, find.text(l10n.devHomeTitle));
      expect(find.byType(HomeScreen), findsNothing);

      await lockApp(tester);

      expect(find.byType(LockScreen), findsOneWidget);
      expect(find.byType(BackButton), findsNothing);
    });

    testWidgets('a deactivated account is locked out at the next sync, until it signs in again (M1 FE-3)', (tester) async {
      await pumpApp(tester);
      server.deactivated = true;

      await tapAndWait(tester, find.text(l10n.syncNowButton));

      expect(find.byType(LockScreen), findsOneWidget);
      expect(find.text(l10n.loginDeactivated), findsOneWidget);
      expect(find.widgetWithText(TextButton, '1'), findsNothing, reason: 'no keypad while deactivated');

      server.deactivated = false;
      await tapAndWait(tester, find.text(l10n.homeSignInAgainButton));
      expect(find.byType(SignInAgainScreen), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'demo-password');
      await tapAndWait(tester, find.text(l10n.signInButton));

      expect(find.byType(LockScreen), findsOneWidget);
      expect(find.text(l10n.loginDeactivated), findsNothing);
      await typePin(tester, testPin);
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('after a password reset the home screen asks to sign in again; the records stay', (tester) async {
      await pumpApp(tester);
      server
        ..password = 'reset-by-admin'
        ..expireAccessTokens()
        ..validRefreshTokens.clear();

      await tapAndWait(tester, find.text(l10n.syncNowButton));
      expect(find.text(l10n.homeSyncNeedsSignIn), findsOneWidget);

      await tapAndWait(tester, find.text(l10n.homeSignInAgainButton));
      await tester.enterText(find.byType(TextFormField), 'reset-by-admin');
      await tapAndWait(tester, find.text(l10n.signInButton));

      expect(find.byType(HomeScreen), findsOneWidget);
      expect(services.session.canSync, isTrue);
    });

    testWidgets('Change PIN in the settings needs the current PIN', (tester) async {
      await pumpApp(tester);
      await openSettings(tester);
      await tapAndWait(tester, find.text(l10n.pinChangeTitle));

      await typePin(tester, '000000');
      await typePin(tester, '111111');
      await typePin(tester, '111111');
      expect(find.text(l10n.pinChangeWrong), findsOneWidget);

      await typePin(tester, testPin);
      await typePin(tester, '111111');
      await typePin(tester, '111111');
      expect(find.text(l10n.pinChanged), findsOneWidget);

      await lockApp(tester);
      await typePin(tester, '111111');
      expect(find.byType(HomeScreen), findsOneWidget);
    });

    testWidgets('sign-out waits for records to sync, asks first, then returns to activation', (tester) async {
      await tester.runAsync(() => services.households.create(village: 'Waiting'));
      await pumpApp(tester);
      await openSettings(tester);

      await tapAndWait(tester, find.text(l10n.homeSignOutButton));
      expect(find.text(l10n.signOutBlocked(1)), findsOneWidget);
      expect(services.session.stage, SessionStage.unlocked);

      await tester.runAsync(services.session.sync);
      await tapAndWait(tester, find.text(l10n.homeSignOutButton));
      expect(find.text(l10n.signOutConfirmText), findsOneWidget);
      await tapAndWait(tester, find.widgetWithText(FilledButton, l10n.homeSignOutButton));

      expect(find.byType(ActivationScreen), findsOneWidget);
      expect(find.text(l10n.loginSignedOutNotice), findsOneWidget);
      expect(server.revokedRefreshTokens, hasLength(1));
    });
  });
}
