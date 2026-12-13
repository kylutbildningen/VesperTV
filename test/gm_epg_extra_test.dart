// SPDX-License-Identifier: GPL-3.0-only
// Vesper GM: programbild, kategori, avsnitt och undertitel ur XMLTV.
// Körs med --dart-define=VESPER_GM=true (tolken packar bara då).
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/gm/gm_epg_extra.dart';
import 'package:nox_iptv/services/epg_database.dart';
import 'package:nox_iptv/services/xmltv_parser.dart';
import 'package:nox_iptv/utils/alpha_build.dart';

void main() {
  String two(int v) => v.toString().padLeft(2, '0');
  String t(DateTime d) {
    final u = d.toUtc();
    return '${u.year}${two(u.month)}${two(u.day)}'
        '${two(u.hour)}${two(u.minute)}${two(u.second)} +0000';
  }

  final now = DateTime.utc(2026, 12, 13, 19, 0);

  Future<List<EpgRow>> parse(String body) async {
    final start = now.subtract(const Duration(minutes: 10));
    final stop = now.add(const Duration(minutes: 50));
    final xml = '<?xml version="1.0"?><tv>'
        '<programme start="${t(start)}" stop="${t(stop)}" channel="svt1.se">'
        '$body</programme></tv>';
    final rows = <EpgRow>[];
    await parseXmltv(Stream.value(utf8.encode(xml)),
        XmltvParseSetup(sourceUrl: 'http://g/x.xml', now: now, noTitle: '-'),
        onRows: (r) async => rows.addAll(r));
    return rows;
  }

  test('pack / unpack round trip', () {
    final packed = packEpgExtra('Dagens nyheter.',
        image: 'https://img/p.jpg',
        categories: ['News', 'Nyheter'],
        episodeRaw: 'xmltv_ns:1.4.',
        subtitle: 'Del 5');
    final (desc, extra) = unpackEpgExtra(packed);
    expect(desc, 'Dagens nyheter.');
    expect(extra!.image, 'https://img/p.jpg');
    expect(extra.categories, ['News', 'Nyheter']);
    expect(extra.seasonEpisode, (2, 5));
    expect(extra.subtitle, 'Del 5');
    expect(extra.gmCategory, 'Nyheter');
  });

  test('nothing extra = the description as it was', () {
    expect(packEpgExtra('Text'), 'Text');
    expect(packEpgExtra(null), isNull);
    expect(unpackEpgExtra('Text'), ('Text', null));
    expect(unpackEpgExtra(null), (null, null));
  });

  test('no description but a picture', () {
    final (desc, extra) =
        unpackEpgExtra(packEpgExtra(null, image: 'https://i/x'));
    expect(desc, isNull);
    expect(extra!.image, 'https://i/x');
  });

  test('a description cut short still unpacks', () {
    final packed = packEpgExtra('Lång text',
        image: 'https://img/p.jpg', categories: ['Sports'])!;
    final (desc, extra) = unpackEpgExtra(packed.substring(0, 20));
    expect(desc, 'Lång text');
    expect(extra?.categories ?? const [], isEmpty);
  });

  test('onscreen episode numbers', () {
    expect(const EpgExtra(episodeRaw: 'onscreen:S2 E5').seasonEpisode, (2, 5));
    expect(
        const EpgExtra(episodeRaw: 'onscreen:Säsong 3 Avsnitt 12')
            .seasonEpisode,
        (3, 12));
    expect(
        const EpgExtra(episodeRaw: 'onscreen:Del 7').seasonEpisode, (null, 7));
    expect(const EpgExtra(episodeRaw: 'xmltv_ns:.9/12.').seasonEpisode,
        (null, 10));
  });

  test('categories map to the design\'s seven', () {
    expect(gmCategoryOf('Sports'), 'Sport');
    expect(gmCategoryOf('Children'), 'Barn');
    expect(gmCategoryOf('Movie'), 'Film');
    expect(gmCategoryOf('Dokumentär'), 'Dokumentär');
    expect(gmCategoryOf('Drama series'), 'Serier');
    expect(gmCategoryOf('Game show'), 'Underhållning');
    expect(gmCategoryOf('Other'), isNull);
    // Flera kategorier: den mest talande vinner över "Series".
    expect(
        const EpgExtra(categories: ['Series', 'Children', 'Animated'])
            .gmCategory,
        'Barn');
    expect(const EpgExtra(categories: ['Series', 'Documentary']).gmCategory,
        'Dokumentär');
    expect(
        const EpgExtra(categories: ['Series', 'Sitcom']).gmCategory, 'Serier');
  });

  test('the guide reader stores the extras behind the description', () async {
    final rows = await parse('<title lang="sv">Rapport</title>'
        '<sub-title>Kvällens sändning</sub-title>'
        '<category lang="en">News</category><category lang="sv">Nyheter</category>'
        '<desc lang="sv">Nyheter från hela världen.</desc>'
        '<episode-num system="onscreen">S2026 E290</episode-num>'
        '<episode-num system="xmltv_ns">2025.289.</episode-num>'
        '<icon src="https://img/icon.jpg"/>'
        '<image>https://img/image.jpg</image>');
    final row = rows.single;
    expect(row.title, 'Rapport');
    final (desc, extra) = unpackEpgExtra(row.description);
    if (!kGmBuild) {
      expect(row.description, 'Nyheter från hela världen.');
      return;
    }
    expect(desc, 'Nyheter från hela världen.');
    expect(extra!.image, 'https://img/icon.jpg');
    expect(extra.categories, ['News', 'Nyheter']);
    expect(extra.seasonEpisode, (2026, 290));
    expect(extra.subtitle, 'Kvällens sändning');
  });

  test('<image> alone, and a programme without extras', () async {
    final withImage =
        await parse('<title>A</title><image>https://img/i.jpg</image>');
    final plain = await parse('<title>B</title><desc>Bara text</desc>');
    expect(plain.single.description, 'Bara text');
    if (!kGmBuild) return;
    expect(unpackEpgExtra(withImage.single.description).$2!.image,
        'https://img/i.jpg');
  });
}
