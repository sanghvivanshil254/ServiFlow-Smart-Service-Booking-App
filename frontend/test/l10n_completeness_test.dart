import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('app_en.arb and app_gu.arb contain identical localization keys', () {
    final enRaw = jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
        as Map<String, dynamic>;
    final guRaw = jsonDecode(File('lib/l10n/app_gu.arb').readAsStringSync())
        as Map<String, dynamic>;

    final enKeys = enRaw.keys.where((k) => !k.startsWith('@')).toSet();
    final guKeys = guRaw.keys.where((k) => !k.startsWith('@')).toSet();

    expect(
      enKeys.difference(guKeys),
      isEmpty,
      reason: 'Keys present in app_en.arb but missing from app_gu.arb',
    );
    expect(
      guKeys.difference(enKeys),
      isEmpty,
      reason: 'Keys present in app_gu.arb but missing from app_en.arb',
    );
  });
}
