import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

// RoidNet standard (Muhammad, 2026-12-29, all apps, no exceptions):
// Android back on home = double-press to exit with a clear notice;
// back from another tab returns home first.
void main() {
  test('home shell has double-press back-to-exit', () {
    final home = File('lib/features/home_page.dart').readAsStringSync();
    expect(home, contains('PopScope'));
    expect(home, contains('canPop: false'));
    expect(home, contains('press_back_again'));
    expect(home, contains('SystemNavigator.pop()'));
    expect(home, contains('Duration(seconds: 2)'));
  });

  test('press-back notice exists in English and Arabic', () {
    final strings = File('lib/core/strings.dart').readAsStringSync();
    expect(strings, contains('Press back again to exit'));
    expect(strings, contains('اضغط مرة ثانية للخروج'));
  });
}
