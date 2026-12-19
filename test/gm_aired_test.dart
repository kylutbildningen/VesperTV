// SPDX-License-Identifier: GPL-3.0-only
// Vesper GM: avsnittets sändningsdatum på profilens språk.
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/gm/gm_vod.dart';
import 'package:nox_iptv/l10n/l10n.dart';

void main() {
  final now = DateTime(2026, 12, 19);
  tearDown(() => L10n.code = 'sv');

  test('datumet följer profilens språk', () {
    L10n.code = 'sv';
    expect(gmAired('2025-07-11', now: now), 'sändes 11 juli 2025');
    L10n.code = 'en';
    expect(gmAired('2025-07-11', now: now), 'aired July 11, 2025');
    L10n.code = 'es';
    expect(gmAired('2025-07-11', now: now), 'emitido el 11 de julio de 2025');
  });

  test('saknas datum visas ingenting', () {
    L10n.code = 'sv';
    for (final x in [null, '', '2025', '0000-00-00', '11/07/2025', 'okänt']) {
      expect(gmAired(x, now: now), '', reason: '$x');
    }
  });

  test('klockslag efter datumet går bra, framtida datum visas inte', () {
    L10n.code = 'sv';
    expect(gmAired('2022-11-16 00:00:00', now: now), 'sändes 16 november 2022');
    expect(gmAired('2026-12-19', now: now), 'sändes 19 december 2026');
    expect(gmAired('2027-01-01', now: now), '');
  });

  test('avsnittet bär med sig datumet till spelaren', () {
    final card = GmVodCard({'id': 9, 'kind': 'series', 'title': 'Serien'});
    final eps = [
      {
        'season': 1,
        'episode': 1,
        'title': 'Ett bultande hjärta',
        'air': '2025-07-11',
        'id': 'e1',
        'ext': 'mkv',
      },
      {'season': 1, 'episode': 2, 'title': 'Två', 'id': 'e2', 'ext': 'mkv'},
    ];
    final p = gmEpisodePlay(card, null, eps, const GmVodCaps({}));
    expect(p.air, '2025-07-11');
    expect(p.subtitle, contains('Ett bultande hjärta'));
    expect(p.following!.air, '');
  });
}
