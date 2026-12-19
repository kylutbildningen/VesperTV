// SPDX-License-Identifier: GPL-3.0-only
// Vesper GM: GM-versionen, en extra version som spelas direkt.
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/gm/gm_quality.dart';
import 'package:nox_iptv/gm/gm_vod.dart';
import 'package:nox_iptv/l10n/l10n.dart';
import 'package:shared_preferences/shared_preferences.dart';

const box4k = GmVodCaps({'hevc': true, 'hevc4k': true, 'hevc10': true});
const box1080 = GmVodCaps({'hevc': true});

Map<String, dynamic> ver(String id, String res,
        {bool gm = false,
        String svc = 'netflix',
        List<String> audio = const ['en'],
        int kbps = 0}) =>
    {
      'id': id,
      'ext': 'mkv',
      if (gm) 'gm': true,
      'quality': res == '4K' ? '4K' : 'HD',
      'qrank': res == '4K' ? 3 : 1,
      'res': res,
      'service': gm ? 'gm' : svc,
      'service_name': gm ? 'GM' : svc,
      'langs': {'audio': audio, 'sub': const <String>[]},
      if (kbps > 0) 'kbps': kbps,
      'video': {
        'codec': 'hevc',
        'width': res == '4K' ? 3840 : 1920,
        'height': res == '4K' ? 2160 : 1080,
      },
      'audios': [
        for (final a in audio.isEmpty ? const [''] : audio)
          {'lang': a, 'codec': 'aac', 'channels': 2}
      ],
      'subs': const <Map<String, dynamic>>[],
    };

GmVodPlay play(Map<String, dynamic> v, List<Map<String, dynamic>> all,
        {Duration at = Duration.zero}) =>
    GmVodPlay(
      titleId: 1,
      series: false,
      id: '${v['id']}',
      ext: 'mkv',
      title: 'Film',
      start: at,
      gm: gmIsGm(v),
      versions: all,
      switchTo: (x, t) => play(x, all, at: t),
    );

void main() {
  setUp(() {
    L10n.code = 'sv';
    SharedPreferences.setMockInitialValues({});
    GmQuality.reset();
  });

  group('förvalet', () {
    test('GM går före när den är lika skarp', () {
      final v = [ver('s1', '1080p'), ver('gm1', '1080p', gm: true, audio: [])];
      expect(GmVod.best(v, box1080)!['id'], 'gm1');
    });

    test('GM går före när den är skarpare', () {
      final v = [ver('s1', '1080p'), ver('gm1', '4K', gm: true, audio: [])];
      expect(GmVod.best(v, box4k)!['id'], 'gm1');
    });

    test('en suddigare GM väljs inte', () {
      final v = [ver('s1', '4K'), ver('gm1', '1080p', gm: true, audio: [])];
      expect(GmVod.best(v, box4k)!['id'], 's1');
    });

    test('enhetens gräns gäller också GM', () {
      final v = [
        ver('s1', '1080p'),
        ver('gm4', '4K', gm: true, audio: []),
        ver('gm1', '1080p', gm: true, audio: []),
      ];
      expect(GmVod.best(v, box1080)!['id'], 'gm1');
      GmQuality.setting = '1080p';
      expect(GmVod.best(v, box4k)!['id'], 'gm1');
    });

    test('seriens val av en annan tjänst står kvar', () {
      final v = [ver('s1', '1080p'), ver('gm1', '1080p', gm: true, audio: [])];
      expect(GmVod.best(v, box1080, choice: '1080p|netflix')!['id'], 's1');
      expect(GmVod.best(v, box1080, choice: '1080p|gm')!['id'], 'gm1');
      // Valet pekar på en tjänst som avsnittet saknar: GM tar över.
      expect(GmVod.best(v, box1080, choice: '1080p|hbo')!['id'], 'gm1');
    });

    test('känt ljud utan profilens språk: den andra versionen', () {
      final pool = [
        ver('s1', '1080p', audio: ['sv']),
        ver('gm1', '1080p', gm: true, audio: ['en']),
      ];
      expect(gmPreferGm(pool, null, 'sv')['id'], 's1');
      expect(gmPreferGm(pool, null, 'en')['id'], 'gm1');
      expect(gmPreferGm(pool, null, '')['id'], 'gm1');
      // Okänt ljud i GM (inte spelad än): GM ändå.
      final unknown = [pool[0], ver('gm2', '1080p', gm: true, audio: [])];
      expect(gmPreferGm(unknown, null, 'sv')['id'], 'gm2');
    });
  });

  group('namnet', () {
    test('GM står alltid utsatt, källan aldrig', () {
      final g = ver('gm1', '4K', gm: true, audio: []);
      expect(gmVersionName(g), '4K · GM');
      expect(gmQualityName(g), '4K · GM');
      expect(gmVersionName(ver('gm2', '1080p', gm: true)), '1080p · GM');
      expect(gmQualityNames([ver('s1', '4K', audio: []), g]),
          ['4K', '4K · GM']);
      expect(gmVersionKey(g), '4K|gm');
    });
  });

  group('listan', () {
    test('nya GM-versioner byter ut de gamla', () {
      final old = [ver('s1', '1080p'), ver('gm1', '1080p', gm: true)];
      final got = gmWithGm(old, [ver('gm2', '4K', gm: true)]);
      expect([for (final v in got) v['id']], ['s1', 'gm2']);
      expect([for (final v in gmWithGm(old, const [])) v['id']], ['s1']);
    });
  });

  group('reserven', () {
    test('leverantörens bästa version från samma läge', () {
      final all = [
        ver('s1', '1080p'),
        ver('s2', '4K'),
        ver('gm1', '4K', gm: true),
      ];
      final f = gmFallback(play(all[2], all), box4k,
          const Duration(minutes: 12));
      expect(f!.id, 's2');
      expect(f.gm, isFalse);
      expect(f.start, const Duration(minutes: 12));
      expect(gmFallback(play(all[2], all), box1080, Duration.zero)!.id, 's1');
    });

    test('ingen reserv för leverantörens version eller utan annan', () {
      final all = [ver('s1', '1080p'), ver('gm1', '1080p', gm: true)];
      expect(gmFallback(play(all[0], all), box4k, Duration.zero), isNull);
      final only = [ver('gm1', '1080p', gm: true)];
      expect(gmFallback(play(only[0], only), box4k, Duration.zero), isNull);
    });

    test('tolv sekunder', () {
      expect(gmFallbackAfter, const Duration(seconds: 12));
    });
  });
}
