// SPDX-License-Identifier: GPL-3.0-only
// Vesper GM: menyer och GM-skärmar på svenska, engelska och spanska.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/gm/gm_epg_extra.dart';
import 'package:nox_iptv/gm/gm_profiles.dart';
import 'package:nox_iptv/gm/gm_tracks.dart';
import 'package:nox_iptv/gm/gm_ui.dart';
import 'package:nox_iptv/gm/gm_vod.dart';
import 'package:nox_iptv/l10n/gm/en.dart';
import 'package:nox_iptv/l10n/gm/es.dart';
import 'package:nox_iptv/l10n/gm/gm_l10n.dart';
import 'package:nox_iptv/l10n/gm/sv.dart';
import 'package:nox_iptv/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

final _files = [
  for (final f in Directory('lib/gm').listSync())
    if (f is File && f.path.endsWith('.dart')) f
];

Set<String> _holes(String s) =>
    {for (final m in RegExp(r'\{(\w+)\}').allMatches(s)) m[1]!};

void main() {
  setUp(() => L10n.code = 'sv');

  test('samma nycklar och platshållare i alla tre språken', () {
    for (final (name, texts, data) in [
      ('en', kGmEn, kGmDataEn),
      ('es', kGmEs, kGmDataEs),
    ]) {
      expect(texts.keys.toSet(), kGmSv.keys.toSet(), reason: name);
      expect(data.keys.toSet(), kGmDataSv.keys.toSet(), reason: name);
      for (final k in kGmSv.keys) {
        if (k.startsWith('date.')) continue; // Datum skrivs olika.
        expect(_holes(texts[k]!), _holes(kGmSv[k]!), reason: '$name $k');
        expect(texts[k]!.trim(), isNotEmpty, reason: '$name $k');
      }
    }
    for (final t in [kGmSv, kGmEn, kGmEs]) {
      expect(t['days.short']!.split(','), hasLength(7));
      expect(t['days.long']!.split(','), hasLength(7));
      expect(t['months']!.split(','), hasLength(12));
    }
  });

  test('nycklarna i koden finns, och alla nycklar används', () {
    final code = _files.map((f) => f.readAsStringSync()).join('\n') +
        File('lib/l10n/gm/gm_l10n.dart').readAsStringSync();
    for (final m in RegExp(r"\bgt\(\s*'([\w.]+)'").allMatches(code)) {
      expect(kGmSv, contains(m[1]));
    }
    for (final m in RegExp(r"\bgtn\(\s*'([\w.]+)'").allMatches(code)) {
      expect(kGmSv, contains('${m[1]}.one'));
      expect(kGmSv, contains('${m[1]}.other'));
    }
    // De här byggs ihop av ett id.
    final built = RegExp(r'^(nav|region|lang|common)\.');
    expect([
      for (final k in kGmSv.keys)
        if (!built.hasMatch(k) &&
            !code.contains("'$k'") &&
            !code
                .contains("'${k.replaceFirst(RegExp(r'\.(one|other)$'), '')}'"))
          k
    ], isEmpty);
  });

  test('inga svenska texter är hårdkodade i GM-skärmarna', () {
    // Ord som är nycklar i logiken (hubbens och guidens), eller loggrader.
    final known = {...kGmDataSv.keys};
    const other = {
      'gm_epg_extra.dart', // Tolkar guidens ord.
      'gm_ai.dart', // Tolkar frågor; svaren till AI-appar är på engelska.
    };
    final left = <String>[];
    for (final f in _files) {
      final name = f.uri.pathSegments.last;
      if (other.contains(name)) continue;
      // Utan kommentarer, debugPrint och undantag (visas aldrig).
      final code = f
          .readAsStringSync()
          .replaceAll(RegExp(r'^\s*//.*$', multiLine: true), '')
          .replaceAll(RegExp(r'debugPrint\([\s\S]*?\);'), '')
          .replaceAll(RegExp(r'Exception\([\s\S]*?\);'), '')
          .replaceAll(RegExp(r'String get summary[\s\S]*?;\n'), '')
          .replaceAll(RegExp(r'why: video == null[\s\S]*?\)\);'), '')
          .replaceAll(RegExp(r'RegExp\((?:.|\n)*?\)'), '');
      for (final m in RegExp(r"'((?:[^'\\\n]|\\.)*)'").allMatches(code)) {
        final s = m[1]!;
        if (known.contains(s)) continue;
        if (RegExp('[åäöÅÄÖ]').hasMatch(s) ||
            RegExp(
                    r'\b(kvar|slutar|tim|och|inte|ingen|inga|spela|avsnitt|'
                    r'börjar|efter|välj|kanaler)\b',
                    caseSensitive: false)
                .hasMatch(s)) {
          left.add('$name: $s');
        }
      }
    }
    expect(left, isEmpty);
  });

  test('guidens kategorier och genrer finns på alla språk', () {
    for (final c in gmCategoryRank) {
      expect(kGmDataSv, contains(c));
    }
    final src = File('lib/gm/gm_epg_extra.dart').readAsStringSync();
    final map = src.substring(src.indexOf('const _genres = {'));
    for (final m
        in RegExp(r"^  '[^']+': '([^']+)',", multiLine: true).allMatches(map)) {
      expect(kGmDataSv, contains(m[1]));
    }
  });

  test('datum, veckodagar och tider följer språket', () {
    final now = DateTime(2026, 12, 14, 20, 0); // måndag
    final thursday = DateTime(2026, 12, 17, 21, 45);
    List<String> all(String Function() f) => [
          for (final c in gmLanguages)
            () {
              L10n.code = c;
              return f();
            }()
        ];
    expect(all(() => gmDayLabel(thursday, now)),
        ['tors 17/12', 'Thu 17 Dec', 'jue 17/12']);
    expect(all(() => gmLongDay(thursday)),
        ['Torsdag 17/12', 'Thursday 17 Dec', 'Jueves 17/12']);
    expect(all(() => gmFullDate(thursday)),
        ['2026-12-17', '17 Dec 2026', '17/12/2026']);
    expect(all(() => gmStartsText('Derbyt', thursday, now, 'TV4')), [
      'Derbyt börjar tors 17/12 21:45 på TV4.',
      'Derbyt starts on Thu 17 Dec at 21:45 on TV4.',
      'Derbyt empieza el jue 17/12 a las 21:45 en TV4.',
    ]);
    expect(
        all(() => gmStartsText('Derbyt', DateTime(2026, 12, 14, 21, 45), now)),
        [
          'Derbyt börjar idag 21:45.',
          'Derbyt starts today at 21:45.',
          'Derbyt empieza hoy a las 21:45.',
        ]);
    expect(all(() => gt('time.ends', {'time': gmClock(thursday)})),
        ['slutar 21:45', 'ends at 21:45', 'termina a las 21:45']);
    expect(all(() => gmLeft(DateTime(2026, 12, 14, 21, 5), now)),
        ['1 tim 5 min kvar', '1 h 5 min left', 'quedan 1 h 5 min']);
    expect(all(() => gmRate(7400)), ['7,4 Mbit/s', '7.4 Mbit/s', '7,4 Mbit/s']);
  });

  test('ord från hubben översätts vid visning, okända visas som de är', () {
    L10n.code = 'es';
    expect(gtData('Ishockey'), kGmDataEs['Ishockey']);
    expect(gtData('Säsong 2'), 'Temporada 2');
    expect(gtData('Drama / Crime'), 'Drama / Crimen');
    expect(gtData('Pingviner'), 'Pingviner');
    expect(gmEpisodeLabel('S2 A5'), 'T2 E5');
    expect(gt('player.next', {'time': '21:00', 'title': 'Filmen {time}'}),
        'Después: 21:00 Filmen {time}');
    L10n.code = 'sv';
    expect(gtData('Kids'), 'Barn');
    L10n.code = 'fr';
    expect(gt('nav.sok'), 'Sök',
        reason: 'annat språk i Vesper: kontots språk, aldrig engelska');
  });

  test('radtiteln på profilens språk, annars den som finns', () {
    final rows = GmVodRow.parse([
      {
        'id': 'new',
        'title': 'Nytt',
        'titles': {'sv': 'Nytt', 'en': 'New', 'es': 'Novedades'},
        'type': 'local',
        'items': const []
      },
      {'id': 'old', 'title': 'Nytt', 'type': 'local', 'items': const []},
    ]);
    L10n.code = 'es';
    expect([for (final r in rows) r.title], ['Novedades', 'Nytt']);
    L10n.code = 'en';
    expect(rows.first.title, 'New');
  });

  test('ljud och text följer profilens språk, utom egna val', () {
    expect(GmLang.fromJson(null).toJson(), const GmLang().toJson());
    final es = GmLang.fromJson(const {'ui': 'es'});
    expect((es.audio, es.audio2), ('es', 'en'));
    expect(GmLang.fromJson(const {'ui': 'xx'}).ui, 'sv');

    final en = const GmLang().cycle(0, 1);
    expect((en.ui, en.audio, en.sub), ('en', 'en', 'off'));
    final own = const GmLang(audio: 'en', sub: 'auto').cycle(0, -1);
    expect((own.ui, own.audio, own.sub), ('es', 'en', 'auto'));
    expect(own.label(0), 'Español');

    // Bara egna val sparas, resten fortsätter att följa språket.
    expect(GmLang.forLanguage('es').toSave(null), {'ui': 'es'});
    expect(const GmLang(sub: 'sv').toSave(const GmLang()),
        {'ui': 'sv', 'sub': 'sv'});
    expect(GmLang.forLanguage('en').toSave(const GmLang()), hasLength(5));

    GmTrackInfo t(String l, {bool forced = false}) =>
        (lang: l, forced: forced, isDefault: false);
    final subs = [t('swe'), t('spa', forced: true), t('spa')];
    const auto = GmLang(ui: 'es', audio: 'es', sub: 'auto');
    expect(gmPickAudio(['eng', 'spa'], auto), 1);
    expect(gmPickSub(subs, auto, 'eng'), 2);
    expect(gmPickSub(subs, auto, 'spa'), 1, reason: 'bara den tvingade');
  });

  test('profilen byter språk direkt, kontots språk är bara ett förval',
      () async {
    final spoken = <String>[];
    GmProfiles.onLanguage = (c) async {
      spoken.add(c);
      L10n.code = c;
    };
    addTearDown(() {
      GmProfiles.onLanguage = null;
      GmProfiles.active = null;
    });
    SharedPreferences.setMockInitialValues({});
    await GmProfiles.setAccountLanguage('es');
    expect(spoken, ['es']);
    GmProfile p(int id, String ui) =>
        GmProfile(id, 'P$id', Colors.red, false, lang: GmLang.forLanguage(ui));
    await GmProfiles.select(p(1, 'sv'));
    await GmProfiles.select(p(2, 'en'));
    await GmProfiles.setAccountLanguage('es');
    expect(spoken, ['es', 'sv', 'en']);
    await GmProfiles.setAccountLanguage(null);
    expect(GmProfiles.accountLanguage, 'sv', reason: 'fältet saknas');
    gmProfileLanguage = null;
  });

  group('profilens språk styr GM-skärmarna', () {
    setUp(() => SharedPreferences.setMockInitialValues({}));
    tearDown(() {
      GmProfiles.active = null;
      gmProfileLanguage = null;
      gmFallbackLanguage = 'sv';
    });
    GmProfile p(int id, String ui) =>
        GmProfile(id, 'P$id', Colors.red, false, lang: GmLang.forLanguage(ui));

    test('Vespers egna språkval och systemspråket ändrar ingenting', () async {
      await GmProfiles.select(p(1, 'es'));
      expect(gmLanguage, 'es');
      for (final code in ['en', 'fr', 'sv', 'de']) {
        L10n.code = code; // bytt i Vespers inställningar, eller boxens språk
        expect(gmLanguage, 'es');
        expect(gt('region.list'), 'Lista');
        expect(gt('region.ALLA'), 'Todas');
      }
    });

    test('engelska väljs aldrig av sig självt', () async {
      L10n.code = 'fr'; // inget av GM-språken
      gmFallbackLanguage = 'es'; // kontots språk
      expect(gmLanguage, 'es', reason: 'ingen profil vald än');
      gmFallbackLanguage = 'sv';
      expect(gmLanguage, 'sv');
      await GmProfiles.select(p(1, 'en'));
      expect(gmLanguage, 'en', reason: 'profilen har själv valt engelska');
    });

    test('senast kända språk gäller vid start tills hubben har svarat',
        () async {
      await GmProfiles.select(p(1, 'es'));
      await pumpEventQueue();
      // Omstart: ingen profil är läst än och appen startar på engelska.
      GmProfiles.active = null;
      gmProfileLanguage = null;
      L10n.code = 'en';
      await GmProfiles.restore();
      expect(gmLanguage, 'es');
    });
  });
}
