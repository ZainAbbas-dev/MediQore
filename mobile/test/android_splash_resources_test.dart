import 'dart:io';
import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

void main() {
  const resources = 'android/app/src/main/res';
  const mark = 'launch_splash_mark';
  const densities = {
    'mdpi': 288,
    'hdpi': 432,
    'xhdpi': 576,
    'xxhdpi': 864,
    'xxxhdpi': 1152,
  };

  test('both native splash layouts use the density-specific mark', () {
    final modern = File('$resources/values-v31/styles.xml').readAsStringSync();
    final legacy = File('$resources/drawable/launch_background.xml').readAsStringSync();

    expect(modern, contains('name="android:windowSplashScreenAnimatedIcon">@drawable/$mark<'));
    expect(legacy, contains('android:drawable="@drawable/$mark"'));
    expect(File('$resources/drawable-nodpi/$mark.png').existsSync(), isFalse);
  });

  for (final MapEntry(key: density, value: pixels) in densities.entries) {
    test('the $density Android splash asset has a ${pixels}px canvas', () async {
      final bytes = File('$resources/drawable-$density/$mark.png').readAsBytesSync();
      final buffer = await ImmutableBuffer.fromUint8List(bytes);
      addTearDown(buffer.dispose);
      final descriptor = await ImageDescriptor.encoded(buffer);
      addTearDown(descriptor.dispose);

      expect((descriptor.width, descriptor.height), (pixels, pixels));
    });
  }
}
