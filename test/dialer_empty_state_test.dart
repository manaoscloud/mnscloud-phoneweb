import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mnscloud_phoneweb/main.dart';
import 'package:mnscloud_phoneweb/src/access/access_preferences.dart';
import 'package:mnscloud_phoneweb/src/voip/phoneweb_voip_controller.dart';

Widget _dialer({required String number, VoidCallback? onSetupAccount}) {
  return MaterialApp(
    home: Scaffold(
      body: MobileDialerView(
        dialNumber: number,
        voip: PhoneWebVoipController(),
        selectedAccount: null,
        onAppend: (_) {},
        onBackspace: () {},
        onClear: () {},
        onCall: () {},
        onSetupAccount: onSetupAccount,
      ),
    ),
  );
}

void main() {
  setUp(() => accessLocale.value = const Locale('en', 'US'));
  tearDown(() => accessLocale.value = null);

  for (final size in const [Size(380, 560), Size(1200, 900)]) {
    testWidgets('dialer without account offers account setup at $size', (
      tester,
    ) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = size;
      addTearDown(tester.view.reset);
      var opened = 0;

      await tester.pumpWidget(
        _dialer(number: '', onSetupAccount: () => opened++),
      );

      expect(find.text('No phone account on this device'), findsOneWidget);
      expect(find.text('MNSCloud'), findsNothing);
      await tester.tap(find.byKey(const Key('setupAccount')));
      expect(opened, 1);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('typed number replaces the empty state', (tester) async {
    await tester.pumpWidget(_dialer(number: '1001', onSetupAccount: () {}));

    expect(find.text('1001'), findsOneWidget);
    expect(find.byKey(const Key('setupAccount')), findsNothing);
  });
}
