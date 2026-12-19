// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: film och serier ur hubbens VOD-katalog (/vod/...).
//
// Hubben slår ihop leverantörens kategorier till tjänster och samma titel till
// en titel med versioner; appen får bara hubbens egna id:n. Uppspelningen går
// genom Vespers egen spelare med en tillfällig kanal (ingen historik där):
// position och sett-status sparas i hubben, så att man kan fortsätta på en
// annan enhet.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/gm/gm_l10n.dart';
import '../models/channel.dart';
import '../screens/player_screen.dart';
import '../services/playback_service.dart';
import '../utils/constants.dart';
import 'gm_auth.dart';
import 'gm_hub.dart';
import 'gm_profiles.dart';
import 'gm_quality.dart';
import 'gm_tracks.dart';

/// Kort i en rad (film eller serie).
class GmVodCard {
  GmVodCard(this.j);
  final Map<String, dynamic> j;

  /// Nyckeln när AI-verktygen ger titeln en ref (VesperToolbox.refFor).
  @override
  String toString() => 'gm:${isSeries ? 'series' : 'movie'}:$id';

  int get id => (j['id'] as num).toInt();
  bool get isSeries => j['kind'] == 'series';
  String get title => gmPick(j['titles'], j['title'] as String? ?? '');
  int? get year => (j['year'] as num?)?.toInt();
  String get poster => GmVod.abs(j['poster'] as String? ?? '');
  String get backdrop => GmVod.abs(j['backdrop'] as String? ?? '');
  double get rating => (j['rating'] as num?)?.toDouble() ?? 0;
  int? get runtime => (j['runtime'] as num?)?.toInt();

  /// På profilens språk. En äldre hubb skickar bara de svenska namnen.
  List<String> get genres {
    final names = (j['genre_names'] as Map?)?[gmLanguage] as List?;
    return [
      for (final g in names ?? j['genres'] as List? ?? const [])
        names == null ? gtData('$g') : '$g',
    ];
  }

  String get quality => j['quality'] as String? ?? '';
  String get plot => gmPick(j['overview'], j['plot'] as String? ?? '');
  Map<String, dynamic>? get resume => j['resume'] as Map<String, dynamic>?;

  /// Finns titeln i profilens Min lista?
  bool get inList => j['inlist'] == true;
  set inList(bool v) => j['inlist'] = v;

  /// "1 tim 21 min kvar" för en påbörjad titel, annars tomt.
  String get left {
    final s = (resume?['left'] as num?) ?? 0;
    return s >= 60 ? gt('time.left', {'time': gmVodDuration(s)}) : '';
  }

  /// "2024 · 1 tim 52 min · ★ 7,4 · Drama, Thriller"
  String get meta => [
    if (year != null) '$year',
    if ((runtime ?? 0) > 0) gmVodDuration(runtime! * 60),
    if (rating > 0) '★ ${gmDecimal(rating, 1)}',
    if (genres.isNotEmpty) genres.take(3).join(', '),
  ].join(' · ');
}

/// En tjänst i raden Tjänster.
class GmVodService {
  GmVodService(this.j);
  final Map<String, dynamic> j;
  String get id => j['id'] as String? ?? '';
  String get name => gmPick(j['titles'], j['name'] as String? ?? '');
  String get logo => j['logo'] as String? ?? '';
  int get count => (j['count'] as num?)?.toInt() ?? 0;

  /// Tjänstens populäraste titel: bakgrundsbild och namn till hero.
  String get heroTitle {
    final hero = j['hero'] as Map?;
    return gmPick(hero?['titles'], hero?['title'] as String? ?? '');
  }

  String get heroBackdrop =>
      GmVod.abs((j['hero'] as Map?)?['backdrop'] as String? ?? '');
}

class GmVodRow {
  GmVodRow(
    this.id,
    this._title,
    this.cards,
    this.services, {
    this.type = 'titles',
    this.titles,
  });
  final String id;
  final String _title;

  /// Rubriken per språk, `{sv, en, es}`, när hubben skickar den.
  final Object? titles;
  String get title => gmPick(titles, _title);
  final List<GmVodCard> cards;
  final List<GmVodService> services;

  /// titles (affischer), wide (Fortsätt titta), top10 (siffror + affisch),
  /// services (tjänster) eller local (raden fylls av appen: tv, sport).
  final String type;
  bool get isServices => services.isNotEmpty;
  bool get isLocal => type == 'local';
  int get length => isServices ? services.length : cards.length;

  static List<GmVodRow> parse(Object? rows) => [
    for (final r in (rows as List? ?? const []))
      if (r is Map<String, dynamic> &&
          ((r['items'] as List).isNotEmpty || r['type'] == 'local'))
        GmVodRow(
          type: r['type'] as String? ?? 'titles',
          titles: r['titles'],
          r['id'] as String? ?? '',
          r['title'] as String? ?? '',
          r['type'] == 'services'
              ? const []
              : [
                  for (final i in r['items'] as List)
                    GmVodCard(i as Map<String, dynamic>),
                ],
          r['type'] == 'services'
              ? [
                  for (final i in r['items'] as List)
                    GmVodService(i as Map<String, dynamic>),
                ]
              : const [],
        ),
  ];
}

/// "1 tim 52 min", "45 min".
String gmVodDuration(num seconds) {
  final m = (seconds / 60).round();
  return gmMinutes(m);
}

/// "1:02:45" eller "42:05".
String gmVodClock(Duration d) {
  final s = d.inSeconds < 0 ? 0 : d.inSeconds;
  String two(int v) => v.toString().padLeft(2, '0');
  final h = s ~/ 3600;
  return h > 0
      ? '$h:${two(s % 3600 ~/ 60)}:${two(s % 60)}'
      : '${s ~/ 60}:${two(s % 60)}';
}

/// Det som spelas: en film eller ett avsnitt, och vad som kommer efter.
class GmVodPlay {
  GmVodPlay({
    required this.titleId,
    required this.series,
    required this.id,
    required this.ext,
    required this.title,
    this.subtitle = '',
    this.air = '',
    this.poster = '',
    this.start = Duration.zero,
    this.season,
    this.episode,
    this.next = const [],
    this.duration = Duration.zero,
    this.service = '',
    this.version = '',
    this.res = '',
    this.kbps = 0,
    this.versions = const [],
    this.switchTo,
    this.after,
    this.gm = false,
    this.prepare,
  });

  /// En GM-version: spelas direkt, med leverantörens version som reserv.
  final bool gm;

  /// Hämtar GM-versionerna för nästa avsnitt medan det här spelas.
  final Future<void> Function()? prepare;
  final int titleId;
  final bool series;

  /// Hubbens id för filmversionen eller avsnittet.
  final String id;
  final String ext;
  final String title;

  /// "S1 A2 · Avsnittets namn" eller kvaliteten för en film.
  final String subtitle;

  /// Avsnittets sändningsdatum ("2025-07-11"), '' om det saknas.
  final String air;
  final String poster;
  final Duration start;
  final int? season;
  final int? episode;

  /// Längden enligt hubben (uppmätt, annars TMDB): visas tills spelaren
  /// läst filen.
  final Duration duration;

  /// Tjänsten versionen kommer från ("Netflix") och versionens namn.
  final String service;
  final String version;

  /// Versionens upplösning enligt hubben ("4K", "1080p", "HD" = inte läst)
  /// och bithastighet (kbit/s, 0 = okänd).
  final String res;
  final num kbps;

  /// Alla versioner av filmen eller avsnittet: spelarens meny Kvalitet.
  final List<Map<String, dynamic>> versions;

  /// Samma film eller avsnitt i versionen [v], från läget [at].
  final GmVodPlay Function(Map<String, dynamic> v, Duration at)? switchTo;

  /// Nästa avsnitt, valt när det startar (seriens val kan ha ändrats).
  final GmVodPlay? Function()? after;

  /// Avsnitten efter detta, i ordning (nästa startar automatiskt).
  final List<GmVodPlay> next;

  /// Nästa avsnitt, med resten av kön efter sig.
  GmVodPlay? get following => after != null
      ? after!()
      : next.isEmpty
      ? null
      : GmVodPlay(
          titleId: next.first.titleId,
          series: true,
          id: next.first.id,
          ext: next.first.ext,
          title: next.first.title,
          subtitle: next.first.subtitle,
          poster: next.first.poster,
          season: next.first.season,
          episode: next.first.episode,
          duration: next.first.duration,
          service: next.first.service,
          version: next.first.version,
          next: next.skip(1).toList(),
        );
}

/// Boxens avkodare och skärm (MediaCodec och Display, läses en gång).
class GmVodCaps {
  const GmVodCaps(this.j);
  final Map<Object?, Object?> j;
  bool get hevc => j['hevc'] == true;
  bool get hevc4k => j['hevc4k'] == true;
  bool get hevc8k => j['hevc8k'] == true;
  bool get hevc10 => j['hevc10'] == true;
  bool get av1 => j['av1'] == true;
  bool get av14k => j['av14k'] == true;
  bool get dolbyVision => j['dolbyVision'] == true;
  bool get hdr10 => j['hdr10'] == true;
  bool get displayDv => j['displayDv'] == true;
  bool get hlg => j['hlg'] == true;
  int get displayWidth => (j['displayWidth'] as num?)?.toInt() ?? 0;
  bool get known => j.isNotEmpty;

  /// Flest kanaler i okomprimerat ljud (så går avkodat ljud ut); 0 = okänt.
  int get pcmChannels => bluetooth ? 2 : (j['hdmiPcm'] as num?)?.toInt() ?? 0;

  /// Dolby skickas orört till tv:n: kräver Vespers inställning för det.
  /// Till Bluetooth går bara avkodad stereo.
  bool get passthrough => j['passthrough'] == true && !bluetooth;
  bool get bluetooth => j['route'] == 'Bluetooth';

  /// Kanalerna som når tv:n eller soundbaren för ett ljudspår, och om Atmos
  /// finns kvar. Allt som inte skickas orört avkodas i boxen.
  ({int channels, bool atmos}) sound(String codec, int channels, bool atmos) {
    final c = codec.toLowerCase();
    final eac3 = c.contains('eac3') || c.startsWith('ec-3');
    final ac3 = !eac3 && (c.contains('ac3') || c.startsWith('ac-3'));
    if (passthrough &&
        (eac3 && j['hdmiEac3'] == true || ac3 && j['hdmiAc3'] == true)) {
      return (channels: channels, atmos: atmos && j['hdmiAtmos'] == true);
    }
    final most = pcmChannels;
    return (
      channels: most > 0 && channels > most ? most : channels,
      atmos: false,
    );
  }

  String get summary => !known
      ? 'okänt'
      : 'HEVC ${hevc ? (hevc8k
                      ? '8K'
                      : hevc4k
                      ? '4K'
                      : '1080p') : 'nej'}'
            '${hevc10 ? ' 10 bit' : ''}, '
            'AV1 ${av1 ? (av14k ? '4K' : '1080p') : 'nej'}, '
            'HDR10 ${hdr10 ? 'ja' : 'nej'}, '
            'Dolby Vision ${dolbyVision ? (displayDv ? 'ja' : 'avkodare, inte skärmen') : 'nej'}, '
            'skärm ${j['displayWidth']}×${j['displayHeight']}, '
            'HDMI-ljud PCM $pcmChannels kan., AC3 ${j['hdmiAc3'] == true}, '
            'E-AC3 ${j['hdmiEac3'] == true}, Atmos ${j['hdmiAtmos'] == true}, '
            'skickas orört $passthrough, ljudet går till ${j['route'] ?? '?'}';

  /// Kan boxen spela versionen? [v] är hubbens version (quality, video).
  bool plays(Map<String, dynamic> v) {
    if (!known) return (v['qrank'] as num? ?? 1) <= 2;
    final video = v['video'] as Map<String, dynamic>?;
    final codec = video?['codec'] as String? ?? '';
    final width = (video?['width'] as num?)?.toInt() ?? 0;
    final q = v['quality'] as String? ?? '';
    if (codec == 'av1') return width > 1920 ? av14k : av1;
    if (q == '8K' || width > 4096) return hevc8k;
    if (q.startsWith('4K') || width > 1920) {
      if (!hevc4k) return false;
      final dv = video?['hdr'] == 'dv' || (video == null && q == '4K DV');
      // Dolby Vision utan stöd ger fel färger på vissa profiler: välj hellre
      // en vanlig 4K-version om det finns en.
      if (dv && !(dolbyVision && displayDv)) return false;
      return true;
    }
    if (codec == 'hevc') return hevc;
    return true;
  }
}

class GmVod {
  GmVod._();

  /// Profilens id i hubben (position, Min lista och rader gäller profilen).
  static String get profile => '${GmProfiles.active?.id ?? ''}';

  /// Kvaliteterna boxen spelar, så att hubben märker korten med den version
  /// som faktiskt spelas här ("4K", inte "4K DV", utan Dolby Vision).
  static String _quals = '';
  static String _base = '';
  static GmVodCaps? _caps;
  static const _channel = MethodChannel('vespergm/codecs');

  static bool get enabled => GmHub.enabled;

  /// Hubbens bilder med relativ adress (leverantörens bilder går via hubben).
  static String abs(String url) =>
      url.startsWith('/') && _base.isNotEmpty ? '${GmHub.current}$url' : url;

  static Future<Uri> _uri(String path, [Map<String, String>? query]) async {
    _base = await GmHub.base();
    if (_quals.isEmpty) {
      final c = await caps();
      _quals = [
        'HD',
        'Bluray',
        if (c.hevc4k) '4K',
        if (c.hevc4k && c.dolbyVision && c.displayDv) '4K DV',
        if (c.hevc8k) '8K',
      ].join(',');
    }
    final u = Uri.parse('$_base$path');
    return u.replace(
      queryParameters: {'profile': profile, 'q': _quals, ...?query},
    );
  }

  static Future<Map<String, dynamic>> _get(
    String path, [
    Map<String, String>? query,
  ]) async {
    final res = await gmHttp
        .get(await _uri(path, query))
        .timeout(const Duration(seconds: 30));
    if (!GmAuth.check(res) || res.statusCode != 200) {
      throw Exception('Hubben svarade ${res.statusCode}');
    }
    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  }

  /// Raderna för Hem (home), Filmer (movie), Serier (series) eller Barn
  /// (kids). [service] filtrerar allt på en tjänst.
  static Future<Map<String, dynamic>> home(String kind, {String? service}) =>
      _get('/vod/home', {
        'kind': kind,
        if (service != null) 'service': service,
      });

  /// Lägger till eller tar bort en titel i profilens Min lista.
  static Future<bool> setMyList(int title, bool on) async {
    try {
      final res = await gmHttp
          .post(
            await _uri('/vod/mylist'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'profile': profile, 'title': title, 'on': on}),
          )
          .timeout(const Duration(seconds: 10));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> service(String id, String kind) =>
      _get('/vod/service/$id', {'kind': kind});

  /// all=1: seriens alla säsonger och avsnitt, också de som bara har GM som
  /// källa (en äldre app utan stöd för dem ber inte om det).
  static Future<Map<String, dynamic>> title(int id) =>
      _get('/vod/title/$id', {'all': '1'});

  /// Filmens versioner med vad filerna innehåller (upplösning, ljud, storlek).
  /// Första gången läser hubben filhuvudena, det tar några sekunder.
  static Future<List<Map<String, dynamic>>> versions(int id) async => [
    for (final v in (await _get('/vod/versions/$id'))['versions'] as List)
      v as Map<String, dynamic>,
  ];

  /// GM-versionerna av en film eller ett avsnitt. Hubben frågar källan högst
  /// var tionde sekund och minns svaret ett dygn. [pending]: svaret kommer
  /// om en stund, fråga igen. Fel ger en tom lista: titeln spelas ändå.
  static Future<({List<Map<String, dynamic>> versions, bool pending})> gm(
    int title, {
    int? season,
    int? episode,
    double wait = 4,
  }) async {
    try {
      final m = await _get('/vod/gm/$title', {
        if (season != null) 'season': '$season',
        if (episode != null) 'episode': '$episode',
        'wait': '$wait',
      });
      return (
        versions: [
          for (final v in m['versions'] as List? ?? const [])
            v as Map<String, dynamic>,
        ],
        pending: m['pending'] == true,
      );
    } catch (e) {
      debugPrint('GM VOD: inga GM-versioner (${e.runtimeType})');
      return (versions: const <Map<String, dynamic>>[], pending: false);
    }
  }

  /// Spårval för hand i en serie: gäller resten av serien i profilen.
  /// Titel -> språk; hubben sparar, appen minns under tiden.
  static final Map<int, Map<String, String>> tracks = {};

  static void noteTracks(int title, Object? saved) => tracks[title] = {
    if (saved is Map)
      for (final k in const ['audio', 'sub', 'version'])
        if (saved[k] is String) k: saved[k] as String,
  };

  static Future<void> chooseTrack(int title, String kind, String lang) async {
    (tracks[title] ??= {})[kind] = lang;
    try {
      await gmHttp
          .post(
            await _uri('/vod/tracks'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'profile': profile, 'title': title, kind: lang}),
          )
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('GM VOD: spårvalet sparades inte (${e.runtimeType})');
    }
  }

  /// Undertexten som filen saknar, hämtad av hubben: det första av [langs] som
  /// finns, som WebVTT. null när ingen finns eller hubben inte svarar.
  static Future<({String lang, String text})?> fetchSub(
    GmVodPlay s,
    List<String> langs,
  ) async {
    try {
      final res = await gmHttp
          .get(
            await _uri('/vod/subs', {
              'title': '${s.titleId}',
              'langs': langs.join(','),
              if (!s.series || s.gm) 'id': s.id,
              if (s.season != null) 'season': '${s.season}',
              if (s.episode != null) 'episode': '${s.episode}',
            }),
          )
          .timeout(const Duration(seconds: 90));
      if (res.statusCode != 200) return null;
      final m = jsonDecode(utf8.decode(res.bodyBytes)) as Map;
      final lang = m['lang'], text = m['text'];
      return lang is String && text is String ? (lang: lang, text: text) : null;
    } catch (e) {
      debugPrint('GM VOD: ingen hämtad undertext (${e.runtimeType})');
      return null;
    }
  }

  /// Kvalitet och källa för kanalen som spelas (hubbens fördelare), eller
  /// tomt när strömmen inte går genom hubben med enhetens inloggning.
  static Future<Map<String, dynamic>> liveInfo() async {
    try {
      final res = await gmHttp
          .get(Uri.parse('${await GmHub.base()}/enhet/spelas'))
          .timeout(const Duration(seconds: 5));
      if (res.statusCode != 200) return const {};
      return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    } catch (_) {
      return const {};
    }
  }

  static Future<List<GmVodCard>> search(String q, {String? kind}) async {
    final d = await _get('/vod/search', {
      'q': q,
      if (kind != null) 'kind': kind,
    });
    return [
      for (final i in d['items'] as List? ?? const [])
        GmVodCard(i as Map<String, dynamic>),
    ];
  }

  static Future<void> savePosition(
    GmVodPlay p,
    Duration pos,
    Duration dur, {
    bool? watched,
    int width = 0,
    int height = 0,
    List<String> audio = const [],
  }) async {
    try {
      await gmHttp
          .post(
            await _uri('/vod/position'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'profile': profile,
              'title': p.titleId,
              'ep': p.series ? p.id : '',
              // Bildens storlek: hubben märker versionen utan att läsa filen.
              'id': p.id,
              if (width > 0 && height > 0) ...{
                'width': width,
                'height': height,
              },
              // Ljudspråken i en GM-version: visas i versionsvalet nästa gång.
              if (audio.isNotEmpty) 'audio': audio,
              'pos': pos.inMilliseconds / 1000,
              'dur': dur.inMilliseconds / 1000,
              if (p.season != null) 'season': p.season,
              if (p.episode != null) 'episode': p.episode,
              if (watched != null) 'watched': watched,
            }),
          )
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('GM VOD: positionen sparades inte (${e.runtimeType})');
    }
  }

  /// Vart ljudet går just nu: 'Bluetooth', 'HDMI' eller '' (okänt).
  static Future<String> route() async {
    try {
      return await _channel.invokeMethod<String>('route') ?? '';
    } catch (_) {
      return '';
    }
  }

  /// [fresh]: läs om, för ljudutgången och inställningen kan ha ändrats.
  static Future<GmVodCaps> caps({bool fresh = false}) async {
    final c = _caps;
    if (c != null && !fresh) return c;
    Map<Object?, Object?> j = const {};
    try {
      j = await _channel.invokeMapMethod<Object?, Object?>('caps') ?? const {};
      final prefs = await SharedPreferences.getInstance();
      j = {
        ...j,
        'route': await route(),
        'passthrough': prefs.getBool(AppConstants.keyAudioPassthrough) ?? false,
      };
    } catch (_) {}
    final caps = _caps = GmVodCaps(j);
    if (c?.summary != caps.summary) {
      debugPrint('GM VOD: boxen klarar ${caps.summary}');
    }
    return caps;
  }

  /// Versionen som är förvald, se [gmRankVersions].
  /// Bara versioner inom enhetens gräns ([GmQuality.limit]). [choice] är
  /// seriens val ("1080p|netflix"): det gäller när det ryms inom gränsen.
  static Map<String, dynamic>? best(
    List<Map<String, dynamic>> versions,
    GmVodCaps caps, {
    String? choice,
  }) {
    final r = [
      for (final x in gmRankVersions(versions, caps, GmProfiles.lang))
        x.version,
    ];
    if (r.isEmpty) return versions.lastOrNull;
    final pool = gmWithin(r, GmQuality.limit(caps));
    return gmPreferGm(pool, choice, GmProfiles.lang.audio);
  }

  // ---------- Uppspelning ----------
  static const playlistId = 'gmvod';
  static GmVodPlay? session;
  static var _plays = 0;

  /// Ändras när spelaren stängts: Hem, Filmer och Serier läser om läget.
  static final closed = ValueNotifier(0);

  static bool isVod(Channel c) => c.playlistId == playlistId;

  static Future<Channel> _channelFor(GmVodPlay p) async {
    _base = await GmHub.base();
    final String url;
    if (p.gm) {
      // En GM-version spelas direkt från källan: hubben ger adressen, färsk.
      final res = await gmHttp
          .post(
            Uri.parse('$_base/vod/gm/play'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'id': p.id}),
          )
          .timeout(gmFallbackAfter);
      if (!GmAuth.check(res) || res.statusCode != 200) {
        throw Exception('Hubben svarade ${res.statusCode}');
      }
      url = (jsonDecode(utf8.decode(res.bodyBytes)) as Map)['url'] as String;
    } else {
      // Spelaren kan inte skicka Authorization: hubben ger en biljett som bara
      // gäller den här enheten och den här strömmen, i sex timmar.
      final path =
          '/vod/play/${p.series ? 'episode' : 'movie'}/${p.id}.${p.ext}';
      final res = await gmHttp
          .post(
            Uri.parse('$_base/enhet/biljett'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'path': path}),
          )
          .timeout(const Duration(seconds: 10));
      if (!GmAuth.check(res) || res.statusCode != 200) {
        throw Exception('Hubben svarade ${res.statusCode}');
      }
      url =
          '${GmHub.current}${(jsonDecode(utf8.decode(res.bodyBytes)) as Map)['url'] as String}';
    }
    // 'arc_vod_': en titel utan spellista bakom sig (som Vespers höjdpunkter),
    // annars vägrar PlaybackService med "spellistan är avstängd".
    final raw = 'arc_vod_gm_${p.series ? 'e' : 'm'}_${p.id}';
    return Channel(
      id: '$playlistId::$raw',
      rawId: raw,
      playlistId: playlistId,
      name: p.title,
      group: '',
      url: url,
      logoUrl: p.poster.isEmpty ? null : p.poster,
      onDemand: true,
      transientPlayback: true,
      httpHeaders: p.start > const Duration(seconds: 5)
          ? {'X-VesperTV-Start': '${p.start.inMilliseconds}'}
          : const {},
    );
  }

  /// Adressen för [p]. Går en GM-version inte att öppna tas leverantörens
  /// version i stället, utan felruta.
  static Future<(Channel, GmVodPlay)> _open(GmVodPlay p) async {
    try {
      return (await _channelFor(p), p);
    } catch (e) {
      final other = gmFallback(p, _caps ?? const GmVodCaps({}), p.start);
      if (other == null) rethrow;
      debugPrint('GM VOD: GM-versionen öppnades inte (${e.runtimeType}), '
          'leverantörens version i stället');
      return (await _channelFor(other), other);
    }
  }

  /// Startar [p] i Vespers spelare (GM-överlägget för VOD tar över där).
  static Future<void> play(
    BuildContext context,
    GmVodPlay p, {
    VoidCallback? onOpen,
  }) async {
    final playback = context.read<PlaybackService>();
    final nav = Navigator.of(context);
    final (channel, played) = await _open(p);
    p = played;
    final mine = ++_plays;
    session = p;
    await playback.play(channel);
    onOpen?.call();
    await nav.push(
      PlayerPageRoute<void>(builder: (_) => PlayerScreen(channel: channel)),
    );
    // Något nyare kan redan ha startats (AI-verktyget).
    if (mine == _plays) session = null;
    // Läget sparas när sidan försvinner, strax efter att den stängts.
    Timer(const Duration(milliseconds: 1500), () => closed.value++);
  }

  /// Byter till [p] i den öppna spelaren (nästa avsnitt).
  static Future<void> playNext(PlaybackService playback, GmVodPlay p) async {
    final (channel, played) = await _open(p);
    p = played;
    session = p;
    await playback.play(channel);
  }
}

// ---------- Det som knapparna på titelns sida startar ----------

/// En GM-version: spelas direkt från GM:s eget bibliotek.
bool gmIsGm(Map<String, dynamic> v) => v['gm'] == true;

/// Så länge får en GM-version på sig att starta innan leverantörens tar över.
const gmFallbackAfter = Duration(seconds: 12);

/// Förvalet i [pool] (bäst först, inom enhetens gräns). Seriens val gäller
/// när det pekar ut en version. Annars går GM före när den är minst lika
/// skarp, utom när vi vet att den saknar profilens ljudspråk [audio] och
/// den andra har det.
Map<String, dynamic> gmPreferGm(
  List<Map<String, dynamic>> pool,
  String? choice,
  String audio,
) {
  final exact = choice == null || choice.isEmpty
      ? null
      : pool.where((v) => gmVersionKey(v) == choice).firstOrNull;
  if (exact != null) return exact;
  final pick = gmChosen(pool, choice) ?? pool.first;
  if (gmIsGm(pick)) return pick;
  final want = gmResRank(gmVersionRes(pick));
  final g = pool
      .where((v) => gmIsGm(v) && gmResRank(gmVersionRes(v)) >= want)
      .firstOrNull;
  if (g == null) return pick;
  List<String> langs(Map<String, dynamic> v) => [
    for (final a in v['audios'] as List? ?? const [])
      gmLangCode('${(a as Map)['lang'] ?? ''}'),
  ]..removeWhere((x) => x.isEmpty);
  final has = langs(g);
  if (audio.isNotEmpty &&
      has.isNotEmpty &&
      !has.contains(audio) &&
      langs(pick).contains(audio)) {
    return pick;
  }
  return g;
}

/// Versionerna med [gm] som titelns GM-versioner (de gamla byts ut).
List<Map<String, dynamic>> gmWithGm(
  List<Map<String, dynamic>> versions,
  List<Map<String, dynamic>> gm,
) => [
  for (final v in versions)
    if (!gmIsGm(v)) v,
  ...gm,
];

/// Leverantörens version av det som [p] spelar i GM, från [at]. null när
/// [p] inte är GM eller ingen annan version finns.
GmVodPlay? gmFallback(GmVodPlay p, GmVodCaps caps, Duration at) {
  if (!p.gm || p.switchTo == null) return null;
  final rest = [
    for (final v in p.versions)
      if (!gmIsGm(v)) v,
  ];
  if (rest.isEmpty) return null;
  final v = GmVod.best(rest, caps);
  return v == null ? null : p.switchTo!(v, at);
}

/// "4K · Netflix", "1080p · GM"
String gmVersionName(Map<String, dynamic> v) {
  if (gmIsGm(v)) return '${gmVersionRes(v)} · ${v['service_name'] ?? 'GM'}';
  final q = v['quality'] as String? ?? '';
  return '${q == '4K DV' ? '4K Dolby Vision' : q} · ${gtData('${v['service_name'] ?? ''}')}';
}

/// Har filmen ett läge att fortsätta från?
bool gmCanResume(Map<String, dynamic>? position) =>
    position != null &&
    position['watched'] != true &&
    ((position['pos'] as num?) ?? 0) > 30;

/// Filmen i versionen [v], från läget man var på. [d] är hubbens /vod/title.
GmVodPlay gmMoviePlay(
  GmVodCard card,
  Map<String, dynamic>? d,
  Map<String, dynamic> v, {
  bool restart = false,
  Duration? at,
}) {
  final position = d?['position'] as Map<String, dynamic>?;
  final pos = gmCanResume(position) && !restart ? (position!['pos'] as num) : 0;
  final all = [
    for (final x in d?['versions'] as List? ?? const [])
      x as Map<String, dynamic>,
  ];
  return GmVodPlay(
    res: gmVersionRes(v),
    kbps: (v['kbps'] as num?) ?? 0,
    versions: all,
    switchTo: (x, t) => gmMoviePlay(card, d, x, at: t),
    gm: gmIsGm(v),
    titleId: card.id,
    series: false,
    id: '${v['id']}',
    ext: '${v['ext']}',
    title: d == null ? card.title : GmVodCard(d).title,
    subtitle: gmVersionName(v),
    poster: card.poster,
    start: at ?? Duration(milliseconds: (pos * 1000).round()),
    duration: Duration(seconds: ((d?['duration'] as num?) ?? 0).round()),
    service: gtData('${v['service_name'] ?? ''}'),
    version: '${v['quality_name'] ?? ''} · ${v['category'] ?? ''}',
  );
}

/// Avsnittets namn och handling och säsongens namn på profilens språk.
/// En äldre hubb skickar bara de svenska.
String gmEpisodeTitle(Map<String, dynamic> e) =>
    gmPick(e['titles'], gtData('${e['title'] ?? ''}'));
String gmEpisodePlot(Map<String, dynamic> e) =>
    gmPick(e['overview'], '${e['plot'] ?? ''}');

/// "sändes 11 juli 2025" på profilens språk ur "2025-07-11". Tomt utan datum,
/// vid annat format och för ett datum som inte har varit än.
String gmAired(Object? iso, {DateTime? now}) {
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})').firstMatch('${iso ?? ''}');
  if (m == null) return '';
  final y = int.parse(m[1]!), mo = int.parse(m[2]!), d = int.parse(m[3]!);
  if (y < 1900 || mo < 1 || mo > 12 || d < 1 || d > 31) return '';
  if (DateTime(y, mo, d).isAfter(now ?? DateTime.now())) return '';
  return gt('air.date', {
    'd': d,
    'month': gt('months.full').split(',')[mo - 1],
    'y': y,
  });
}

String gmSeasonName(Map<String, dynamic> s) =>
    gmPick(s['names'], gtData('${s['name'] ?? ''}'));

/// Seriens alla avsnitt i ordning.
List<Map<String, dynamic>> gmEpisodes(Map<String, dynamic>? d) => [
  for (final s in d?['seasons'] as List? ?? const [])
    for (final e in (s as Map)['episodes'] as List? ?? const [])
      e as Map<String, dynamic>,
];

/// Ett avsnitt som leverantören saknar: GM är enda källan, och den slås upp
/// först när avsnittet ska spelas.
bool gmOnly(Map<String, dynamic> e) => e['gm_only'] == true;

/// Har avsnittet något att spela? Leverantörens avsnitt har det alltid, ett
/// avsnitt med bara GM som källa först när källan har svarat.
bool gmEpisodeHasSource(Map<String, dynamic> e) =>
    !gmOnly(e) || (e['versions'] as List? ?? const []).isNotEmpty;

/// Avsnitten efter det första i [eps], från det första som går att spela:
/// nästa avsnitt hoppar över dem som inte är tillgängliga.
List<Map<String, dynamic>> gmNextPlayable(List<Map<String, dynamic>> eps) {
  final i = eps.indexWhere(gmEpisodeHasSource, 1);
  return i < 0 ? const [] : eps.sublist(i);
}

/// Hämtar GM-versionerna för det som kommer efter det första avsnittet i
/// [eps], medan det spelas: för nästa avsnitt, och är det ett som bara har GM
/// och saknar ström, för de följande tills ett går att spela (högst [max]
/// uppslag, hubben frågar källan högst var tionde sekund).
Future<void> gmPrepareNext(
  int title,
  List<Map<String, dynamic>> eps, {
  int max = 4,
  Future<bool> Function(int title, Map<String, dynamic> e) fetch =
      gmFetchEpisodeGm,
}) async {
  var asked = 0;
  for (final e in eps.skip(1)) {
    if (!gmOnly(e)) {
      if (asked == 0) await fetch(title, e);
      return;
    }
    if (gmEpisodeHasSource(e)) return;
    if (e['unavailable'] == true) continue;
    if (asked++ >= max) return;
    await fetch(title, e);
    if (gmEpisodeHasSource(e)) return;
  }
}

/// Lägger GM-versionerna till avsnittet [e] (hubbens avsnitt, ändras på
/// plats). Väntar högst [wait] sekunder på svaret, frågar en gång till efter
/// [gap] om det dröjer när [retry] är satt. false = svaret har inte kommit än.
/// Ett avsnitt med bara GM som saknar ström märks unavailable.
Future<bool> gmFetchEpisodeGm(
  int title,
  Map<String, dynamic> e, {
  double wait = 8,
  bool retry = true,
  Duration gap = const Duration(seconds: 15),
}) async {
  final s = (e['season'] as num?)?.toInt(), n = (e['episode'] as num?)?.toInt();
  if (s == null || n == null) return true;
  final tries = retry ? 2 : 1;
  for (var i = 0; i < tries; i++) {
    final got = await GmVod.gm(title, season: s, episode: n, wait: wait);
    if (got.versions.isNotEmpty) {
      e['versions'] = gmWithGm([
        for (final x in e['versions'] as List? ?? const [])
          x as Map<String, dynamic>,
      ], got.versions);
      e.remove('unavailable');
    }
    if (!got.pending) {
      if (gmOnly(e) && !gmEpisodeHasSource(e)) e['unavailable'] = true;
      return true;
    }
    if (i + 1 < tries) await Future<void>.delayed(gap);
  }
  return false;
}

/// Första avsnittet i [all] med resten som kö. Ett påbörjat avsnitt
/// fortsätter där man var ([from] går före), ett sett börjar om.
GmVodPlay gmEpisodePlay(
  GmVodCard card,
  Map<String, dynamic>? d,
  List<Map<String, dynamic>> all,
  GmVodCaps caps, {
  num? from,
  Map<String, dynamic>? pick,
}) {
  GmVodPlay one(
    List<Map<String, dynamic>> eps, {
    num at = 0,
    Map<String, dynamic>? pick,
    bool queue = true,
  }) {
    final e = eps.first;
    Future<void>? prep;
    final versions = [
      for (final x in e['versions'] as List? ?? const [])
        x as Map<String, dynamic>,
    ];
    // Seriens val gäller alla avsnitt, läst när avsnittet startar.
    final v =
        pick ??
        GmVod.best(versions, caps, choice: GmVod.tracks[card.id]?['version']) ??
        e;
    return GmVodPlay(
      gm: gmIsGm(v),
      prepare: queue && eps.length > 1
          ? () => prep ??= gmPrepareNext(card.id, eps)
          : null,
      titleId: card.id,
      series: true,
      id: '${v['id']}',
      ext: '${v['ext']}',
      title: d == null ? card.title : GmVodCard(d).title,
      subtitle:
          '${gt('tag.epShort', {'s': e['season'], 'e': e['episode']})} · ${gmEpisodeTitle(e)}',
      air: '${e['air'] ?? ''}',
      poster: card.poster,
      start: Duration(milliseconds: (at * 1000).round()),
      season: (e['season'] as num?)?.toInt(),
      episode: (e['episode'] as num?)?.toInt(),
      duration: Duration(seconds: ((e['duration'] as num?) ?? 0).round()),
      service: gtData('${v['service_name'] ?? ''}'),
      version: '${v['quality_name'] ?? ''} · ${v['category'] ?? ''}',
      res: versions.isEmpty ? '' : gmVersionRes(v),
      kbps: (v['kbps'] as num?) ?? 0,
      versions: versions,
      switchTo: (x, t) =>
          one(eps, at: t.inMilliseconds / 1000, pick: x, queue: queue),
      // Avsnitt som inte är tillgängliga hoppas över.
      after: queue && eps.length > 1
          ? () {
              final rest = gmNextPlayable(eps);
              return rest.isEmpty ? null : one(rest);
            }
          : null,
      next: queue
          ? [
              for (var i = 1; i < eps.length; i++)
                if (gmEpisodeHasSource(eps[i]))
                  one(eps.sublist(i, i + 1), queue: false),
            ]
          : const [],
    );
  }

  final e = all.first;
  // [pick] gäller bara det första avsnittet: nästa följer seriens val.
  return one(
    all,
    pick: pick,
    at: from ?? (e['watched'] == true ? 0 : (e['pos'] as num?) ?? 0),
  );
}
