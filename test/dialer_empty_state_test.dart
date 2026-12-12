import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mnscloud_phoneweb/main.dart';
import 'package:mnscloud_phoneweb/src/access/access_preferences.dart';

void main() {
  setUp(() => accessLocale.value = const Locale('en', 'US'));
  tearDown(() => accessLocale.value = null);

  testWidgets(
    'empty state explains and opens account setup, dock and desktop',
    (tester) async {
      var opened = 0;
      final view = DialerNoAccount(
        iconSize: 34,
        onSetupAccount: () => opened++,
      );
      for (final size in const [Size(380, 220), Size(1200, 900)]) {
        await tester.binding.setSurfaceSize(size);
        await tester.pumpWidget(MaterialApp(home: Center(child: view)));
        expect(find.text('No phone account on this device'), findsOneWidget);
        await tester.tap(find.byKey(const Key('setupAccount')));
        expect(tester.takeException(), isNull);
      }
      await tester.binding.setSurfaceSize(null);
      expect(opened, 2);
    },
  );
}
