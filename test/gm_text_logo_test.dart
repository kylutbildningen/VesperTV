// Kanaler utan logga visar namnet som textlogga i tablåns loggruta.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/gm/gm_guide_screen.dart';
import 'package:nox_iptv/gm/gm_ui.dart';

void main() {
  for (final name in const ['BBC History', 'BBC Series', 'TV4', 'Movistar Plus+ Documentales']) {
    testWidgets('tablån utan logga: $name', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Center(
            child: SizedBox(
                width: 230,
                height: 62,
                child: GmGuideChannel(number: 509, name: name, logoUrl: null))),
      ));
      final logo = find.descendant(
          of: find.byType(GmTextLogo), matching: find.text(name));
      expect(logo, findsOneWidget);
      final style = tester.widget<Text>(logo).style!;
      expect(style.fontWeight, FontWeight.w800);
      expect(style.color, gmText);
      expect(find.text('509'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  test('största storleken där hela ord ryms på två rader', () {
    const box = Size(96, 40);
    expect(GmTextLogo.fit('TV4', box, 24), 24);
    final long = GmTextLogo.fit('BBC History', box, 24);
    expect(long, lessThan(24));
    expect(long, greaterThanOrEqualTo(GmTextLogo.minSize));
    expect(GmTextLogo.fit('Ettmycketlångtkanalnamnutanmellanslag', box, 24),
        GmTextLogo.minSize);
  });
}
