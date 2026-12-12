import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mnscloud_phoneweb/main.dart';
import 'package:mnscloud_phoneweb/src/access/access_preferences.dart';
import 'package:mnscloud_phoneweb/src/voip/phoneweb_voip_controller.dart';

void main() {
  setUp(() => accessLocale.value = const Locale('en', 'US'));
  tearDown(() => accessLocale.value = null);

  testWidgets(
    'dialer without account offers setup in the dock and on desktop',
    (tester) async {
      var opened = 0;
      Widget dialer(String number) => MaterialApp(
        home: Scaffold(
          body: MobileDialerView(
            dialNumber: number,
            voip: PhoneWebVoipController(),
            selectedAccount: null,
            onAppend: (_) {},
            onBackspace: () {},
            onClear: () {},
            onCall: () {},
            onSetupAccount: () => opened++,
          ),
        ),
      );
      for (final size in const [Size(380, 560), Size(1200, 900)]) {
        await tester.binding.setSurfaceSize(size);
        await tester.pumpWidget(dialer(''));
        expect(find.text('No phone account on this device'), findsOneWidget);
        await tester.tap(find.byKey(const Key('setupAccount')));
        expect(tester.takeException(), isNull);
      }
      await tester.pumpWidget(dialer('1001'));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('setupAccount')), findsNothing);
      await tester.binding.setSurfaceSize(null);
      expect(opened, 2);
    },
  );
}
