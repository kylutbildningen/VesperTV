// Vesper GM: språket i profilens inställningar sparas direkt.
//
// Felet från boxen i Spanien, steg för steg: Vespers eget språk är spanska,
// profilen står på svenska, man väljer spanska i profilen, backar och går in
// igen. Valet ska nå hubben direkt, menyn ska byta direkt och valet ska ligga
// kvar efter Bakåt, omstart och profilbyte.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:nox_iptv/gm/gm_auth.dart';
import 'package:nox_iptv/gm/gm_hub.dart';
import 'package:nox_iptv/gm/gm_profile_screen.dart';
import 'package:nox_iptv/gm/gm_profiles.dart';
import 'package:nox_iptv/gm/gm_region.dart';
import 'package:nox_iptv/l10n/gm/gm_l10n.dart';
import 'package:nox_iptv/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Hubben som appen ser den: profilens sparade språkval slås ihop med det som
/// skickas (vodspar.lang_save), och det som inte är sparat följer kontot.
class Hub {
  var account = 'sv';
  var up = true;
  final lang = <int, Map<String, dynamic>>{
    1: {'ui': 'sv', 'audio': 'sv', 'audio2': 'en', 'sub': 'auto', 'sub2': 'en'},
    2: {},
  };
  final puts = <Map<String, dynamic>>[];

  List<Map<String, dynamic>> get profiles => [
        for (final (id, name) in [(1, 'Martin'), (2, 'Gemensam')])
          {
            'id': id,
            'name': name,
            'color': '#8E3A8C',
            'kids': false,
            'region': 'SE',
            'standard': 'SE',
            'lang': {'ui': account, ...lang[id]!},
          }
      ];

  Future<http.Response> answer(http.Request r) async {
    if (!up) throw http.ClientException('hubben svarar inte');
    final m = RegExp(r'^/app/vod/profiles(?:/(\d+))?$').firstMatch(r.url.path);
    if (m == null) return http.Response('{}', 404);
    if (r.method == 'PUT') {
      final body = jsonDecode(r.body) as Map<String, dynamic>;
      puts.add(body);
      lang[int.parse(m[1]!)]!.addAll((body['lang'] as Map?)?.cast() ?? {});
    }
    return http.Response.bytes(
        utf8.encode(jsonEncode({'profiles': profiles})), 200,
        headers: {'content-type': 'application/json'});
  }
}

void main() {
  late Hub hub;

  setUp(() {
    hub = Hub();
    gmHttpTest = MockClient(hub.answer);
    GmHub.testOrigin = 'http://hubben.test';
    SharedPreferences.setMockInitialValues({'gm_profile_id': 1});
    GmProfiles.reset();
    GmRegion.account = const ['SE'];
    // Steg 1: Vespers eget grundspråk på boxen är spanska.
    L10n.code = 'es';
    GmProfiles.onLanguage = (code) async => L10n.code = code;
  });

  tearDown(() {
    gmHttpTest = null;
    GmHub.testOrigin = null;
    GmProfiles.onLanguage = null;
    GmProfiles.reset();
    GmRegion.reset();
    L10n.code = 'en';
  });

  Future<void> open(WidgetTester tester) async {
    // Testernas typsnitt är bredare än appens: rader som då inte får plats
    // hör inte hit.
    final report = FlutterError.onError;
    FlutterError.onError = (d) {
      if (!'${d.exception}'.contains('overflowed')) report?.call(d);
    };
    addTearDown(() => FlutterError.onError = report);
    tester.view.physicalSize = const Size(1920, 1080);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const MaterialApp(home: GmProfileScreen()));
    await tester.pumpAndSettle();
  }

  /// Håll OK på den markerade profilen: redigeringen öppnas.
  Future<void> edit(WidgetTester tester) async {
    await tester.sendKeyDownEvent(LogicalKeyboardKey.select);
    await tester.pump(const Duration(milliseconds: 700));
    await tester.sendKeyUpEvent(LogicalKeyboardKey.select);
    await tester.pump();
  }

  /// Ned till raden "Språk" i redigeringen.
  Future<void> toLanguageRow(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    }
    await tester.pump();
  }

  testWidgets(
      'spanska i profilen: sparas direkt, menyn byter direkt, ligger kvar',
      (tester) async {
    await open(tester);
    // Profilen står på svenska, vad Vespers eget språk än är.
    expect(find.text('Vem tittar?'), findsOneWidget);

    // Steg 2: in på profilen och välj spanska (Svenska -> English -> Español).
    await edit(tester);
    expect(find.text('Redigera profil'), findsOneWidget);
    await toLanguageRow(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();

    // Steg 3: menyn byter direkt, utan "Spara".
    expect(find.text('Editar perfil'), findsOneWidget);
    expect(find.text('Idioma'), findsOneWidget);
    await tester.pumpAndSettle();
    // Hubben har fått valet: det sista av de två tryckningarna gäller.
    expect(hub.puts, isNotEmpty);
    expect(hub.puts.last.keys, ['lang']);
    expect(hub.lang[1]!['ui'], 'es');
    expect(hub.lang[1]!['sub'], 'auto'); // eget val sedan förut, rörs inte
    expect(L10n.code, 'es'); // Vespers egna skärmar följer med
    expect(find.text('Editar perfil'), findsOneWidget);

    // Steg 4: Bakåt, och in igen: profilen står kvar på spanska.
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('¿Quién está viendo?'), findsOneWidget);
    await edit(tester);
    expect(find.text('Editar perfil'), findsOneWidget);
    expect(find.text('Español'),
        findsWidgets); // menyspråket, och ljudet som följer det
    expect(find.text('Svenska'), findsNothing);
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();

    // Omstart: senast kända språk gäller före hubben, och hubben säger samma.
    // Kontots språk och Vespers eget tar inte över.
    GmProfiles.reset();
    L10n.code = 'sv';
    hub.account = 'sv';
    await tester.runAsync(GmProfiles.restore);
    expect(gmLanguage, 'es');
    expect(await tester.runAsync(GmProfiles.reload), isTrue);
    expect(GmProfiles.active!.lang.ui, 'es');
    expect(gmLanguage, 'es');
    expect(L10n.code, 'es');

    // Profilbyte: den andra profilen har svenska, och tillbaka är det spanska.
    await tester.runAsync(() => GmProfiles.select(GmProfiles.all[1]));
    expect(gmLanguage, 'sv');
    await tester.runAsync(GmProfiles.reload);
    await tester.runAsync(() => GmProfiles.select(GmProfiles.all[0]));
    expect(gmLanguage, 'es');
    expect(hub.lang[1]!['ui'], 'es');
  });

  testWidgets('hubben svarar inte: valet tas tillbaka och det sägs',
      (tester) async {
    await open(tester);
    await edit(tester);
    await toLanguageRow(tester);
    hub.up = false;
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pumpAndSettle();
    expect(hub.puts, isEmpty);
    expect(find.text('Profilen gick inte att spara.'), findsOneWidget);
    expect(find.text('Svenska'), findsOneWidget);
    expect(gmLanguage, 'sv');
  });

  test('ett gammalt svar på en läsning tar inte tillbaka ett nytt val',
      () async {
    await GmProfiles.reload();
    final old = Hub(); // svaret som var på väg: profilen på svenska
    gmHttpTest = MockClient((r) async {
      if (r.method != 'GET') return hub.answer(r);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      return old.answer(r);
    });
    final reading = GmProfiles.reload();
    await GmProfiles.saveLang(
        1, GmProfiles.all[0].lang.cycle(0, 1).cycle(0, 1));
    await reading;
    expect(GmProfiles.active!.lang.ui, 'es');
    expect(gmLanguage, 'es');
  });
}
