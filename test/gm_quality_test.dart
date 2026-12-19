// SPDX-License-Identifier: GPL-3.0-only
// Vesper GM: valet av version och enhetens gräns "Högsta kvalitet".
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/gm/gm_quality.dart';
import 'package:nox_iptv/gm/gm_vod.dart';
import 'package:nox_iptv/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

const box4k = GmVodCaps({'hevc': true, 'hevc4k': true, 'hevc10': true});
const box1080 = GmVodCaps({'hevc': true});

Map<String, dynamic> ver(String id, String res,
        {String svc = 'netflix',
        List<String> audio = const ['en'],
        List<String> sub = const [],
        int kbps = 0,
        bool read = true}) =>
    {
      'id': id,
      'ext': 'mkv',
      'quality': res == '4K' ? '4K' : 'HD',
      'qrank': res == '4K' ? 3 : 1,
      'res': read ? res : (res == '4K' ? '4K' : 'HD'),
      'service': svc,
      'service_name': svc,
      'langs': {'audio': audio, 'sub': sub},
      if (kbps > 0) 'kbps': kbps,
      if (read)
        'video': {
          'codec': 'hevc',
          'width': switch (res) {
            '4K' => 3840,
            '1080p' => 1920,
            '720p' => 1280,
            _ => 720
          },
          'height': switch (res) {
            '4K' => 2160,
            '1080p' => 1080,
            '720p' => 720,
            _ => 576
          },
        },
      if (read)
        'audios': [
          for (final a in audio) {'lang': a, 'codec': 'aac', 'channels': 2}
        ],
      if (read)
        'subs': [
          for (final s in sub) {'lang': s}
        ],
    };

void main() {
  setUp(() {
    L10n.code = 'sv';
    SharedPreferences.setMockInitialValues({});
    GmQuality.reset();
  });

  final all = [
    ver('a', '4K'),
    ver('b', '1080p'),
    ver('c', '720p'),
    ver('d', 'SD')
  ];
  String? best(List<Map<String, dynamic>> v, GmVodCaps caps,
          {String? choice}) =>
      GmVod.best(v, caps, choice: choice)?['id'] as String?;

  group('gränsen', () {
    test('Auto: 4K där boxen avkodar 4K, annars 1080p', () {
      expect(GmQuality.limit(box4k), '4K');
      expect(GmQuality.limit(box1080), '1080p');
      expect(GmQuality.limit(const GmVodCaps({})), '1080p',
          reason: 'okänd box');
      expect(GmQuality.label(box1080), 'Auto (1080p)');
    });

    test('ett fast val gäller oavsett boxen', () {
      GmQuality.setting = '720p';
      expect(GmQuality.limit(box4k), '720p');
      expect(GmQuality.label(box4k), '720p');
      GmQuality.setting = '4K';
      expect(GmQuality.limit(box1080), '4K');
    });

    test('Auto sänks till 1080p när 4K buffrat, ett fast val rörs inte',
        () async {
      expect(await GmQuality.lower(), isTrue);
      expect(GmQuality.limit(box4k), '1080p');
      expect(await GmQuality.lower(), isFalse, reason: 'redan sänkt');
      GmQuality.reset();
      GmQuality.setting = '4K';
      expect(await GmQuality.lower(), isFalse);
      expect(GmQuality.limit(box4k), '4K');
    });

    test('sänkningen och valet finns kvar efter omstart', () async {
      await GmQuality.lower();
      GmQuality.reset();
      await GmQuality.load();
      expect(GmQuality.lowered, isTrue);
      expect(GmQuality.limit(box4k), '1080p');
    });

    test('hubbens värde för enheten gäller, skräp gör det inte', () {
      GmQuality.fromHub('1080p');
      expect(GmQuality.setting, '1080p');
      GmQuality.fromHub('8K');
      GmQuality.fromHub(null);
      expect(GmQuality.setting, '1080p');
      GmQuality.fromHub('auto');
      expect(GmQuality.setting, 'auto');
    });
  });

  group('valet av version', () {
    test('Spela tar den bästa inom gränsen', () {
      expect(best(all, box4k), 'a');
      GmQuality.setting = '1080p';
      expect(best(all, box4k), 'b');
      GmQuality.setting = '720p';
      expect(best(all, box4k), 'c');
    });

    test('en box utan 4K-avkodning får 1080p med Auto', () {
      expect(best(all, box1080), 'b');
    });

    test('efter buffring i 4K ger Auto 1080p', () async {
      await GmQuality.lower();
      expect(best(all, box4k), 'b');
    });

    test('finns bara versioner över gränsen spelas den lägsta ändå', () {
      GmQuality.setting = '720p';
      expect(best([ver('a', '4K'), ver('b', '1080p')], box4k), 'b');
    });

    test('inte läst (HD) räknas som 1080p, inte som 4K', () {
      GmQuality.setting = '1080p';
      final v = [ver('a', '4K', read: false), ver('b', '1080p', read: false)];
      expect(gmVersionRes(v[1]), 'HD');
      expect(best(v, box4k), 'b');
    });

    test('språket går före upplösningen inom gränsen', () {
      final v = [
        ver('a', '1080p', audio: ['en']),
        ver('b', '720p', audio: ['sv'])
      ];
      expect(best(v, box4k), 'b');
    });
  });

  group('seriens val', () {
    final ep = [
      ver('n4', '4K'),
      ver('n1', '1080p'),
      ver('h1', '1080p', svc: 'hbo'),
      ver('n7', '720p'),
    ];

    test('nyckeln är upplösning och tjänst', () {
      expect(gmVersionKey(ep[2]), '1080p|hbo');
    });

    test('valet gäller avsnittets fil med samma upplösning och tjänst', () {
      expect(best(ep, box4k, choice: '1080p|hbo'), 'h1');
      expect(best(ep, box4k, choice: '720p|netflix'), 'n7');
    });

    test('saknar avsnittet tjänsten gäller upplösningen', () {
      expect(best(ep, box4k, choice: '1080p|disney'), 'n1');
    });

    test('saknar avsnittet upplösningen tas den bästa', () {
      expect(best([ep[0], ep[1]], box4k, choice: '720p|netflix'), 'n4');
    });

    test('tomt val är bästa inom gränsen', () {
      expect(best(ep, box4k, choice: ''), 'n4');
    });

    test('enhetens gräns går före seriens val', () {
      GmQuality.setting = '1080p';
      expect(best(ep, box4k, choice: '4K|netflix'), 'n1');
    });

    test('alla avsnitt i kön följer valet, även när det ändras', () {
      final card = GmVodCard({'id': 7, 'kind': 'series', 'title': 'Serien'});
      final eps = [
        for (var i = 1; i <= 3; i++)
          {
            'season': 1,
            'episode': i,
            'title': 'A$i',
            'versions': [ver('e$i-4k', '4K'), ver('e$i-hd', '1080p')],
          }
      ];
      GmVod.noteTracks(7, {'version': '1080p|netflix'});
      final p = gmEpisodePlay(card, null, eps, box4k);
      expect(p.id, 'e1-hd');
      expect(p.res, '1080p');
      expect(p.following!.id, 'e2-hd');
      expect(p.following!.following!.id, 'e3-hd');
      // Bytt i spelaren: samma avsnitt i 4K från samma läge, och nästa avsnitt
      // följer det nya valet.
      final q = p.switchTo!(
          (eps[0]['versions']! as List)[0] as Map<String, dynamic>,
          const Duration(minutes: 12));
      expect(q.id, 'e1-4k');
      expect(q.start, const Duration(minutes: 12));
      GmVod.noteTracks(7, {'version': '4K|netflix'});
      expect(q.following!.id, 'e2-4k');
      GmVod.noteTracks(7, null);
    });

    test('ett avsnitt i en annan version: nästa följer seriens val', () {
      final card = GmVodCard({'id': 8, 'kind': 'series', 'title': 'Serien'});
      final eps = [
        for (var i = 1; i <= 2; i++)
          {
            'season': 1,
            'episode': i,
            'title': 'A$i',
            'versions': [ver('e$i-4k', '4K'), ver('e$i-hd', '1080p')],
          }
      ];
      GmVod.noteTracks(8, {'version': '1080p|netflix'});
      final p = gmEpisodePlay(card, null, eps, box4k,
          pick: (eps[0]['versions']! as List)[0] as Map<String, dynamic>);
      expect(p.id, 'e1-4k');
      expect(p.following!.id, 'e2-hd');
      // Seriens val är orört.
      expect(GmVod.tracks[8]?['version'], '1080p|netflix');
      GmVod.noteTracks(8, null);
    });
  });

  group('namnen i listan', () {
    test('upplösning och ljudets språk', () {
      expect(gmQualityName(ver('a', '4K')), '4K · engelska');
      expect(gmQualityName(ver('a', '1080p', audio: ['sv', 'en'])),
          '1080p · svenska, engelska');
    });

    test('svensk text när ljudet inte är svenskt', () {
      expect(gmQualityName(ver('a', '1080p', sub: ['sv'])),
          '1080p · engelska · svensk text');
      expect(gmQualityName(ver('a', '1080p', audio: ['sv'], sub: ['sv'])),
          '1080p · svenska');
    });

    test('inte läst heter HD', () {
      expect(gmQualityName(ver('a', '1080p', read: false, audio: [])), 'HD');
    });

    test('tjänsten sätts ut när två annars heter lika', () {
      final n = gmQualityNames([
        ver('a', '1080p'),
        ver('b', '1080p', svc: 'hbo'),
        ver('c', '720p'),
      ]);
      expect(n, [
        '1080p · engelska · netflix',
        '1080p · engelska · hbo',
        '720p · engelska'
      ]);
    });
  });

  group('buffring', () {
    GmStallWatch run(List<(int, int, int)> ticks, {double need = 0}) {
      final w = GmStallWatch(needKbps: need);
      for (final (t, bytes, stalls) in ticks) {
        w.add(
            nowMs: t * 1000,
            bytes: bytes,
            bufferedMs: 5000,
            rebuffers: stalls,
            positionMs: t * 1000);
      }
      return w;
    }

    test('ett avbrott räcker inte, två gör det', () {
      expect(run([(0, 0, 0), (5, 0, 1), (10, 0, 1)]).troubled, isFalse);
      expect(run([(0, 0, 0), (5, 0, 1), (20, 0, 2)]).troubled, isTrue);
    });

    test('avbrott direkt efter en spolning räknas inte', () {
      final w = GmStallWatch();
      w.add(nowMs: 0, bytes: 0, bufferedMs: 0, rebuffers: 0, positionMs: 0);
      w.add(
          nowMs: 2000,
          bytes: 0,
          bufferedMs: 0,
          rebuffers: 0,
          positionMs: 600000);
      w.add(
          nowMs: 4000,
          bytes: 0,
          bufferedMs: 0,
          rebuffers: 2,
          positionMs: 600500);
      expect(w.troubled, isFalse);
    });

    test('trög start: långsammare än filen, och sedan ett avbrott', () {
      // 20 Mbit/s behövs, 10 Mbit/s kom de första tio sekunderna.
      final slow = run([(0, 0, 0), (10, 12500000, 0)], need: 20000);
      expect(slow.slowStart, isTrue);
      expect(slow.troubled, isFalse, reason: 'inget avbrott än');
      expect(
          run([(0, 0, 0), (10, 12500000, 0), (15, 20000000, 1)], need: 20000)
              .troubled,
          isTrue);
      final fast = run([(0, 0, 0), (10, 50000000, 0)], need: 20000);
      expect(fast.slowStart, isFalse);
    });
  });
}
