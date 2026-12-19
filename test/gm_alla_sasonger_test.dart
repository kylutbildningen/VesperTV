// Alla säsonger: avsnitt som bara har GM som källa slås upp vid uppspelning,
// och nästa avsnitt hoppar över dem som inte är tillgängliga.
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/gm/gm_quality.dart';
import 'package:nox_iptv/gm/gm_vod.dart';
import 'package:nox_iptv/l10n/gm/gm_l10n.dart';
import 'package:nox_iptv/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'gm_elysium_test.dart' show box4k, ver;

Map<String, dynamic> ep(int s, int n,
        {List<Map<String, dynamic>> versions = const [],
        bool only = false,
        bool gone = false}) =>
    {
      'season': s,
      'episode': n,
      'id': versions.isEmpty ? 'gm-$s-$n' : versions.first['id'],
      'ext': 'mkv',
      'title': 'Avsnitt $n',
      'versions': [...versions],
      if (only) 'gm_only': true,
      if (gone) 'unavailable': true,
    };

final card = GmVodCard({'id': 7, 'kind': 'series', 'title': 'Serien'});

void main() {
  setUp(() {
    L10n.code = 'sv';
    SharedPreferences.setMockInitialValues({});
    GmQuality.reset();
    GmVod.tracks.clear();
  });

  test('texten finns på tre språk', () {
    for (final (code, text) in [
      ('sv', 'Inte tillgängligt just nu'),
      ('en', 'Not available right now'),
      ('es', 'No disponible en este momento'),
    ]) {
      L10n.code = code;
      expect(gt('vod.unavailable'), text);
    }
  });

  test('nästa avsnitt hoppar över dem som saknar källa', () {
    final eps = [
      ep(1, 1, versions: [ver('p1', '1080p')]),
      ep(1, 2, only: true, gone: true),
      ep(1, 3, only: true),
      ep(2, 1, only: true, versions: [ver('gm1', '1080p', gm: true)]),
      ep(2, 2, versions: [ver('p2', '1080p')]),
    ];
    final p = gmEpisodePlay(card, null, eps, box4k);
    final next = p.following!;
    expect((next.season, next.episode, next.id, next.gm), (2, 1, 'gm1', true));
    expect(next.following!.id, 'p2');
    expect(next.following!.following, isNull);
    expect([for (final x in p.next) x.id], ['gm1', 'p2']);
  });

  test('inget kvar att spela: ingen fortsättning', () {
    final eps = [
      ep(1, 1, versions: [ver('p1', '1080p')]),
      ep(1, 2, only: true),
    ];
    expect(gmEpisodePlay(card, null, eps, box4k).following, isNull);
  });

  test('källan som kommit under tiden gäller när nästa startar', () {
    final eps = [
      ep(1, 1, versions: [ver('p1', '1080p')]),
      ep(1, 2, only: true),
    ];
    final p = gmEpisodePlay(card, null, eps, box4k);
    eps[1]['versions'] = [ver('gm2', '1080p', gm: true)];
    expect(p.following!.id, 'gm2');
  });

  test('seriens versionsval gäller GM-avsnitten', () {
    final eps = [
      ep(1, 1, versions: [ver('p1', '1080p')]),
      ep(1, 2, only: true, versions: [
        ver('gm4k', '4K', gm: true),
        ver('gmhd', '1080p', gm: true),
      ]),
    ];
    expect(gmEpisodePlay(card, null, eps, box4k).following!.id, 'gm4k');
    GmVod.tracks[7] = {'version': gmVersionKey(eps[1]['versions'][1])};
    expect(gmEpisodePlay(card, null, eps, box4k).following!.id, 'gmhd');
  });

  group('förberedelsen', () {
    test('frågar vidare tills ett avsnitt går att spela', () async {
      final eps = [
        ep(1, 1, versions: [ver('p1', '1080p')]),
        ep(1, 2, only: true, gone: true),
        ep(1, 3, only: true),
        ep(1, 4, only: true),
        ep(1, 5, only: true),
      ];
      final asked = <int>[];
      await gmPrepareNext(7, eps, fetch: (_, e) async {
        asked.add(e['episode'] as int);
        if (e['episode'] == 4) e['versions'] = [ver('gm4', '1080p', gm: true)];
        return true;
      });
      expect(asked, [3, 4]); // 2 är redan frågad, 5 behövs inte
    });

    test('högst fyra uppslag', () async {
      final eps = [
        ep(1, 1, versions: [ver('p1', '1080p')]),
        for (var n = 2; n < 12; n++) ep(1, n, only: true),
      ];
      var asked = 0;
      await gmPrepareNext(7, eps, fetch: (_, e) async {
        asked++;
        return true;
      });
      expect(asked, 4);
    });

    test('leverantörens nästa avsnitt: ett uppslag för dess GM-version',
        () async {
      final eps = [
        ep(1, 1, versions: [ver('p1', '1080p')]),
        ep(1, 2, versions: [ver('p2', '1080p')]),
        ep(1, 3, only: true),
      ];
      final asked = <int>[];
      await gmPrepareNext(7, eps, fetch: (_, e) async {
        asked.add(e['episode'] as int);
        return true;
      });
      expect(asked, [2]);
    });

    test('ett GM-avsnitt som redan har källa frågas inte igen', () async {
      final eps = [
        ep(1, 1, versions: [ver('p1', '1080p')]),
        ep(1, 2, only: true, versions: [ver('gm2', '1080p', gm: true)]),
      ];
      var asked = 0;
      await gmPrepareNext(7, eps, fetch: (_, e) async {
        asked++;
        return true;
      });
      expect(asked, 0);
    });
  });
}
