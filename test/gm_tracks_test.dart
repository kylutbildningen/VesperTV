// SPDX-License-Identifier: GPL-3.0-only
// Vesper GM: språkval för ljud och undertext, sluttid och märken.
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/gm/gm_ai.dart';
import 'package:nox_iptv/gm/gm_tracks.dart';
import 'package:nox_iptv/gm/gm_vod.dart';
import 'package:nox_iptv/l10n/l10n.dart';
import 'package:video_player_hdr/video_player_hdr.dart';

GmTrackInfo sub(String l, {bool forced = false, bool def = false}) =>
    (lang: l, forced: forced, isDefault: def);

void main() {
  setUp(() => L10n.code = 'sv');

  const auto = GmLang(sub: 'auto');

  test('ljud: första hand, andra hand, filens standard, serieval', () {
    expect(gmPickAudio(['eng', 'swe'], auto), 1);
    expect(gmPickAudio(['ger', 'en-US'], auto), 1);
    expect(gmPickAudio(['ger', 'fre'], auto), -1);
    expect(gmPickAudio(['', 'und'], auto), -1);
    expect(gmPickAudio(['swe', 'eng'], auto, remembered: 'en'), 1);
    expect(gmPickAudio(['swe', 'eng'], auto, remembered: 'de'), 0);
    expect(gmPickAudio(['swe', 'eng'], const GmLang(audio: '')), -1);
  });

  test('undertext: svenska när ljudet inte är svenska', () {
    final s = [sub('eng'), sub('swe', forced: true), sub('swe')];
    expect(gmPickSub(s, auto, 'eng'), 2);
    expect(gmPickSub(s, auto, 'swe'), 1, reason: 'bara den tvingade');
    expect(gmPickSub([sub('swe')], auto, 'swe'), -1);
    expect(gmPickSub([sub('eng')], auto, 'eng'), 0, reason: 'andra hand');
    expect(gmPickSub([sub('ger'), sub('fre', def: true)], auto, 'eng'), 1);
    expect(gmPickSub([sub('ger')], auto, 'eng'), -1);
  });

  test('undertext: av, fast språk och serieval', () {
    final s = [sub('eng'), sub('swe', forced: true), sub('swe')];
    expect(gmPickSub(s, const GmLang(), 'eng'), -1);
    expect(gmPickSub(s, const GmLang(sub: 'sv'), 'swe'), 1);
    expect(gmPickSub(s, const GmLang(sub: 'sv'), 'eng'), 2);
    expect(gmPickSub(s, auto, 'eng', remembered: 'off'), -1);
    expect(gmPickSub(s, const GmLang(), 'swe', remembered: 'en'), 0);
  });

  test('undertext att hämta: språken som filen saknar, i profilens ordning',
      () {
    const sv = GmLang(sub: 'sv');
    expect(gmMissingSubs([], sv, 'eng'), ['sv', 'en']);
    expect(gmMissingSubs([sub('eng')], sv, 'eng'), ['sv']);
    expect(gmMissingSubs([sub('swe'), sub('eng')], sv, 'eng'), isEmpty);
    expect(gmMissingSubs([], const GmLang(sub: 'sv', sub2: ''), 'eng'), ['sv']);
    expect(gmMissingSubs([], const GmLang(sub: 'sv', sub2: 'sv'), ''), ['sv']);
    expect(gmMissingSubs([sub('swe', forced: true)], sv, 'eng'), ['sv', 'en'],
        reason: 'bara skyltar är ingen text');
  });

  test('undertext att hämta: aldrig när texten är av eller ljudet räcker', () {
    expect(gmMissingSubs([], const GmLang(), 'eng'), isEmpty);
    expect(gmMissingSubs([], auto, 'swe'), isEmpty);
    expect(gmMissingSubs([], auto, 'eng'), ['sv', 'en']);
    expect(gmMissingSubs([], auto, 'eng', remembered: 'off'), isEmpty);
  });

  test('undertext att hämta: språket man valt för hand i serien först', () {
    expect(gmMissingSubs([], const GmLang(), 'eng', remembered: 'es'), ['es']);
    expect(
        gmMissingSubs([sub('spa')], const GmLang(sub: 'sv'), 'eng',
            remembered: 'es'),
        isEmpty);
    expect(gmMissingSubs([], const GmLang(sub: 'sv'), 'eng', remembered: 'en'),
        ['en', 'sv']);
    expect(gmMissingSubs([], const GmLang(), 'eng', remembered: 'de'), isEmpty,
        reason: 'hubben har sv, en och es');
  });

  test('hämtad text: namnet på tre språk och rutorna ur WebVTT', () {
    for (final (code, name) in [
      ('sv', 'Svenska (hämtad)'),
      ('en', 'Swedish (downloaded)'),
      ('es', 'Sueco (descargado)'),
    ]) {
      L10n.code = code;
      expect(gmSubName(gmFetchedSub('sv')), name);
    }
    final c = WebVTTCaptionFile('WEBVTT\n\n00:00:01.000 --> 00:00:02.500\n'
            '<i>Hej på dig</i>\n\n00:01:00.000 --> 00:01:02.000\nRad ett\nRad två & tre\n')
        .captions
        .toList();
    expect(c.length, 2);
    expect(c[0].text, contains('Hej på dig'));
    expect(c[1].text, 'Rad ett\nRad två & tre');
    expect(c[1].start, const Duration(minutes: 1));
  });

  test('språkraderna går runt', () {
    var l = const GmLang();
    l = l.cycle(3, -1);
    expect(l.sub, 'auto');
    expect(l.label(3), 'Svenska när ljudet inte är svenska');
    expect(GmLang.fromJson(l.toJson()).sub, 'auto');
  });

  test('sluttid', () {
    expect(
        gmEnds(const Duration(hours: 2, minutes: 10),
            now: DateTime(2026, 12, 16, 20, 25)),
        '22:35');
    expect(
        gmEnds(const Duration(minutes: 90), now: DateTime(2026, 12, 16, 23, 0)),
        '00:30');
  });

  test('märken: det som faktiskt visas', () {
    const sdr = GmVodCaps({'hevc4k': true, 'displayWidth': 3840});
    const hdr = GmVodCaps({
      'dolbyVision': true, 'hdr10': true, 'displayWidth': 3840 //
    });
    const stats = {
      'width': 3832,
      'height': 1600,
      'hdr': 'dolby_vision',
      'dvBase': 'hdr10',
      'mime': 'video/hevc',
      'audioMime': 'audio/eac3-joc',
      'audioChannels': 6,
      'outPcm': true,
      'outChannels': 6,
    };
    expect(
        gmPlayingBadges(stats, sdr,
            audioLang: 'eng', sub: 'Svenska', service: 'Netflix'),
        [
          '4K', 'DV → SDR', 'HEVC', 'Atmos → 5.1', 'E-AC3', 'Ljud: Engelska', //
          'Text: Svenska', 'Netflix'
        ]);
    expect(gmPlayingBadges(stats, hdr)[1], 'DV → HDR10');
    expect(gmPlayingBadges({...stats, 'outPcm': false}, hdr)[3], 'Atmos');
    expect(gmPlayingBadges(stats, const GmVodCaps({'displayWidth': 1920}))[0],
        '4K → 1080p');
  });

  test('märken: avkodat ljud blir högst det HDMI tar emot', () {
    const stats = {
      'audioMime': 'audio/eac3-joc',
      'audioChannels': 6,
      'outPcm': true,
      'outChannels': 6,
    };
    const caps = GmVodCaps({'hdmiPcm': 2, 'hdmiAtmos': false});
    expect(gmPlayingBadges(stats, caps), ['Atmos → stereo', 'E-AC3']);
    expect(gmPlayingBadges({...stats, 'outPcm': false}, caps),
        ['Atmos → 5.1', 'E-AC3']);
  });

  group('förvald version', () {
    Map<String, dynamic> v(String id, int width, String codec,
            {int ch = 6,
            bool atmos = false,
            String lang = 'eng',
            List<String> subs = const ['swe'],
            int kbps = 5000}) =>
        {
          'id': id,
          'quality': width > 1920 ? '4K' : 'HD',
          'video': {'codec': 'hevc', 'width': width, 'height': 800, 'hdr': ''},
          'audios': [
            {'codec': codec, 'channels': ch, 'atmos': atmos, 'lang': lang}
          ],
          'subs': [
            for (final s in subs) {'lang': s}
          ],
          'kbps': kbps,
        };
    const box = {
      'hevc': true, 'hevc4k': true, 'hdmiPcm': 2, 'hdmiAc3': true, //
      'hdmiEac3': true, 'hdmiAtmos': false
    };
    const pcm = GmVodCaps(box);
    const dolby = GmVodCaps({...box, 'passthrough': true});
    const martin = GmLang(sub: 'auto');
    String first(List<Map<String, dynamic>> l, GmVodCaps c, GmLang w) =>
        '${gmRankVersions(l, c, w).first.version['id']}';

    test('språket går före upplösningen', () {
      final l = [
        v('4k', 3840, 'eac3', subs: ['dan']),
        v('hd', 1920, 'aac', ch: 2)
      ];
      expect(first(l, pcm, martin), 'hd');
      expect(first(l, pcm, const GmLang()), '4k');
      expect(
          first(
              [l[0], v('sv', 1920, 'aac', lang: 'swe', subs: [])], pcm, martin),
          'sv');
    });

    test('4K före 1080p, sedan ljudet, sedan starten', () {
      final top = v('top', 3840, 'eac3',
          atmos: true, subs: ['swe', for (var i = 0; i < 38; i++) 'dan']);
      final nord = v('nord', 3840, 'aac');
      final hd = v('hd', 1920, 'eac3');
      // Allt blir stereo: färre textspår avgör. Orört Dolby: 5.1 avgör.
      expect(first([hd, top, nord], pcm, martin), 'nord');
      expect(first([hd, nord, top], dolby, martin), 'top');
      // Atmos räknas som 5.1 när tv:n inte tar emot det.
      expect(first([top, v('51', 3840, 'eac3')], dolby, martin), '51');
    });

    test('en oläst version kommer efter de lästa', () {
      final l = [
        <String, dynamic>{'id': 'x', 'quality': '4K'},
        v('hd', 1920, 'aac')
      ];
      expect(first(l, pcm, martin), 'hd');
      expect(first([l[0]], pcm, martin), 'x');
    });
  });

  test('märken per version ur hubbens uppgifter', () {
    final v = {
      'video': {'codec': 'h264', 'width': 1920, 'height': 800, 'hdr': ''},
      'audio': {'codec': 'aac', 'channels': 6, 'atmos': false},
      'audios': [
        {'lang': 'eng'},
        {'lang': 'ger'}
      ],
      'subs': [
        {'lang': 'swe'},
        {'lang': 'dan'}
      ],
      'kbps': 4198,
      'size': 4565913263,
    };
    expect(gmVersionBadges(v, const GmVodCaps({})), [
      '1080p', 'SDR', 'H.264', '5.1 AAC', 'Ljud: Engelska +1', //
      'Text: Svenska +1', '4,2 Mbit/s', '4,6 GB'
    ]);
    expect(gmVersionBadges(v, const GmVodCaps({'hdmiPcm': 2}))[3],
        '5.1 → stereo AAC');
    expect(gmVersionBadges({'quality': 'HD'}, const GmVodCaps({})), isEmpty);
  });

  test('ljudet som går ut, och vart', () {
    const caps = GmVodCaps({'hdmiPcm': 2});
    const film = {'audioChannels': 6, 'outPcm': true, 'outChannels': 6};
    expect(gmSoundOut({}, caps), '');
    expect(gmSoundOut({...film, 'route': 'Bluetooth'}, const GmVodCaps({})),
        '5.1 → stereo, Bluetooth');
    expect(gmSoundOut({...film, 'route': 'HDMI'}, caps), '5.1 → stereo, HDMI');
    expect(gmSoundOut({...film, 'outPcm': false, 'route': 'HDMI'}, caps),
        '5.1, HDMI');
    expect(
        gmSoundOut(
            {'audioChannels': 2, 'outPcm': true, 'route': 'Bluetooth'}, caps),
        'Stereo, Bluetooth');
  });

  test('Bluetooth: Dolby räknas aldrig som orört', () {
    const caps = GmVodCaps({
      'hdmiPcm': 8, 'hdmiEac3': true, 'passthrough': true, //
      'route': 'Bluetooth'
    });
    expect(caps.sound('eac3', 6, true), (channels: 2, atmos: false));
  });

  test('tv-bannern: ett märke på en rad', () {
    const caps = GmVodCaps({'hdmiPcm': 2});
    const stereo = {'audioChannels': 2, 'outPcm': true, 'route': 'Bluetooth'};
    expect(gmShortBadge('FHD', stereo, caps), 'FHD · Stereo · BT');
    expect(gmShortBadge('4K', {...stereo, 'audioChannels': 6}, caps),
        '4K · 5.1 → stereo · BT');
    expect(gmShortBadge('HD', const {}, caps), 'HD');
  });

  test('AI-verktyget: avsnitt ur namnet, rätt titel bland träffarna', () {
    for (final s in [
      'Severance S2 A5',
      'Severance S02E05',
      'Severance, säsong 2 avsnitt 5',
      'Severance - season 2 episode 5'
    ]) {
      expect(gmSpokenEpisode(s), (name: 'Severance', season: 2, episode: 5),
          reason: s);
    }
    expect(gmSpokenEpisode('Spider-Man 2'),
        (name: 'Spider-Man 2', season: null, episode: null));
    GmVodCard c(int id, String t) =>
        GmVodCard({'id': id, 'kind': 'movie', 'title': t});
    final hits = [c(1, 'Dune: Part Two'), c(2, 'Dune')];
    expect(gmBestTitle('dune', hits)!.id, 2);
    expect(gmBestTitle('dune part', hits)!.id, 1);
    expect(gmBestTitle('dune', []), null);
  });

  test('avsnitt: fortsätter där man var, resten i kö', () {
    final card = GmVodCard({'id': 7, 'kind': 'series', 'title': 'X'});
    final d = {
      'title': 'X',
      'seasons': [
        {
          'episodes': [
            {'season': 1, 'episode': 1, 'title': 'a', 'id': 'a', 'pos': 90},
          ]
        },
        {
          'episodes': [
            {'season': 2, 'episode': 1, 'title': 'b', 'id': 'b'},
          ]
        },
      ]
    };
    final all = gmEpisodes(d);
    final p = gmEpisodePlay(card, d, all, const GmVodCaps({}));
    expect(p.start, const Duration(seconds: 90));
    expect(p.following!.subtitle, 'S2 A1 · b');
    expect(
        gmEpisodePlay(
            card,
            d,
            [
              {...all.first, 'watched': true}
            ],
            const GmVodCaps({})).start,
        Duration.zero);
  });
}
