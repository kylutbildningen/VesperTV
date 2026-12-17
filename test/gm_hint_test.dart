import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/gm/gm_hint.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<GmDownHint> start() async {
  final h = GmDownHint();
  await h.load();
  return h;
}

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('hjälptexten visas en gång per profil', () async {
    var h = await start();
    expect(h.show(null, visible: true), isFalse);
    expect(h.show(1, visible: true), isTrue);
    expect(h.show(1, visible: true), isTrue, reason: 'kvar tills NED');
    h.done();
    expect(h.show(1, visible: true), isFalse);

    h = await start();
    expect(h.show(1, visible: true), isFalse, reason: 'efter omstart');
    expect(h.show(2, visible: true), isTrue, reason: 'annan profil');

    h = await start();
    expect(h.show(2, visible: true), isFalse, reason: 'sedd utan NED');
  });

  test('bakom en annan sida räknas den inte som sedd', () async {
    (await start()).show(1, visible: false);
    expect((await start()).show(1, visible: true), isTrue);
  });
}
