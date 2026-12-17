// SPDX-License-Identifier: GPL-3.0-only
// Filmer och serier visas på profilens språk, ur hubbens fält per språk.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/gm/gm_auth.dart';
import 'package:nox_iptv/gm/gm_vod.dart';
import 'package:nox_iptv/l10n/l10n.dart';

Map<String, dynamic> _film() => {
      'id': 1,
      'kind': 'movie',
      'title': 'Svensk titel',
      'plot': 'Svensk handling',
      'genres': ['Skräck', 'Kriminal'],
      'titles': {'sv': 'Svensk titel', 'en': 'English', 'es': 'Español'},
      'overview': {'sv': 'Svensk handling', 'en': 'Plot', 'es': 'Trama'},
      'genre_names': {
        'sv': ['Skräck', 'Kriminal'],
        'en': ['Horror', 'Crime'],
        'es': ['Terror', 'Crimen'],
      },
    };

void main() {
  setUp(() => L10n.code = 'sv');
  tearDown(() => L10n.code = 'sv');

  test('titel, handling och genrer följer språket, även efter ett byte', () {
    final card = GmVodCard(_film());
    for (final (code, title, plot, meta) in [
      ('sv', 'Svensk titel', 'Svensk handling', 'Skräck, Kriminal'),
      ('en', 'English', 'Plot', 'Horror, Crime'),
      ('es', 'Español', 'Trama', 'Terror, Crimen'),
    ]) {
      L10n.code = code;
      expect(card.title, title);
      expect(card.plot, plot);
      expect(card.meta, meta);
    }
  });

  test('en äldre hubb utan fälten ger de gamla texterna', () {
    L10n.code = 'es';
    final card = GmVodCard(
      _film()
        ..remove('titles')
        ..remove('overview')
        ..remove('genre_names'),
    );
    expect(card.title, 'Svensk titel');
    expect(card.plot, 'Svensk handling');
    expect(card.meta, 'Terror, Crimen');
  });

  test('spelaren och tjänstens hero får titeln på språket', () {
    L10n.code = 'es';
    final card = GmVodCard(_film());
    final v = {'id': '7', 'ext': 'mkv'};
    expect(gmMoviePlay(card, _film(), v).title, 'Español');
    expect(gmMoviePlay(card, null, v).title, 'Español');
    final e = {'season': 1, 'episode': 1, 'title': 'Avsnitt 1', 'id': '8'};
    expect(
      gmEpisodePlay(card, _film(), [e], const GmVodCaps({})).title,
      'Español',
    );
    final s = GmVodService({
      'hero': {
        'title': 'Svensk titel',
        'titles': {'es': 'Español'},
      },
    });
    expect(s.heroTitle, 'Español');
  });

  test('hubben får språket i Accept-Language', () async {
    final server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    addTearDown(() => server.close(force: true));
    final got = <String?>[];
    server.listen((r) {
      got.add(r.headers.value('accept-language'));
      r.response.close();
    });
    for (final code in ['es', 'sv']) {
      L10n.code = code;
      await gmHttp.get(Uri.parse('http://127.0.0.1:${server.port}/app/x'));
    }
    expect(got, ['es', 'sv']);
  });
}
