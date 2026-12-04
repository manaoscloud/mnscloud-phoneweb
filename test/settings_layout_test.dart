import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mnscloud_phoneweb/main.dart';

Future<void> _openSettings(WidgetTester tester, Size size) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(const PhoneWebApp());
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.settings_outlined).first);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('narrow panel stacks the language selector under its label', (
    tester,
  ) async {
    await _openSettings(tester, const Size(360, 760));

    expect(find.byKey(const Key('settingsLanguageStacked')), findsOneWidget);
    final label = tester.getSize(find.text('Language'));
    // One line of text, not one character per line.
    expect(label.width, greaterThan(label.height));
    expect(label.height, lessThan(40));
    expect(tester.takeException(), isNull);
  });

  testWidgets('wide panel keeps the language selector inline', (tester) async {
    await _openSettings(tester, const Size(1200, 900));

    expect(find.byKey(const Key('settingsLanguage')), findsOneWidget);
    expect(find.byKey(const Key('settingsLanguageStacked')), findsNothing);
    final label = tester.getSize(find.text('Language'));
    expect(label.height, lessThan(40));
    expect(tester.takeException(), isNull);
  });

  testWidgets('mobile sheet clips section tiles inside the scroll area', (
    tester,
  ) async {
    await _openSettings(tester, const Size(360, 760));

    final surface = find.byKey(const Key('settingsSheetScrollSurface'));
    expect(surface, findsOneWidget);
    expect(tester.widget<Material>(surface).clipBehavior, Clip.hardEdge);
    // The section tiles paint on the clipped surface, not on the sheet.
    final tile = find.descendant(of: surface, matching: find.byType(ListTile));
    expect(tile, findsWidgets);
    expect(
      tester.widget(
        find.ancestor(of: tile.first, matching: find.byType(Material)).first,
      ),
      same(tester.widget(surface)),
    );
    expect(find.text('System (Language)'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
