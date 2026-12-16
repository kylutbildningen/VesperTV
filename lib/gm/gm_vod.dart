// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: film och serier ur hubbens VOD-katalog (/vod/...).
//
// Hubben slår ihop leverantörens kategorier till tjänster och samma titel till
// en titel med versioner; appen får bara hubbens egna id:n. Uppspelningen går
// genom Vespers egen spelare med en tillfällig kanal (ingen historik där):
// position och sett-status sparas i hubben, så att man kan fortsätta på en
// annan enhet.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/channel.dart';
import '../screens/player_screen.dart';
import '../services/playback_service.dart';
import '../utils/constants.dart';
import 'gm_auth.dart';
import 'gm_hub.dart';
import 'gm_profiles.dart';
import 'gm_tracks.dart';

/// Kort i en rad (film eller serie).
class GmVodCard {
  GmVodCard(this.j);
  final Map<String, dynamic> j;

  int get id => (j['id'] as num).toInt();
  bool get isSeries => j['kind'] == 'series';
  String get title => j['title'] as String? ?? '';
  int? get year => (j['year'] as num?)?.toInt();
  String get poster => GmVod.abs(j['poster'] as String? ?? '');
  String get backdrop => GmVod.abs(j['backdrop'] as String? ?? '');
  double get rating => (j['rating'] as num?)?.toDouble() ?? 0;
  int? get runtime => (j['runtime'] as num?)?.toInt();
  List<String> get genres =>
      [for (final g in (j['genres'] as List? ?? const [])) '$g'];
  String get quality => j['quality'] as String? ?? '';
  String get plot => j['plot'] as String? ?? '';
  Map<String, dynamic>? get resume => j['resume'] as Map<String, dynamic>?;

  /// Finns titeln i profilens Min lista?
  bool get inList => j['inlist'] == true;
  set inList(bool v) => j['inlist'] = v;

  /// "1 tim 21 min kvar" för en påbörjad titel, annars tomt.
  String get left {
    final s = (resume?['left'] as num?) ?? 0;
    return s >= 60 ? '${gmVodDuration(s)} kvar' : '';
  }

  /// "2024 · 1 tim 52 min · ★ 7,4 · Drama, Thriller"
  String get meta => [
        if (year != null) '$year',
        if ((runtime ?? 0) > 0) gmVodDuration(runtime! * 60),
        if (rating > 0) '★ ${rating.toStringAsFixed(1).replaceAll('.', ',')}',
        if (genres.isNotEmpty) genres.take(3).join(', '),
      ].join(' · ');
}

/// En tjänst i raden Tjänster.
class GmVodService {
  GmVodService(this.j);
  final Map<String, dynamic> j;
  String get id => j['id'] as String? ?? '';
  String get name => j['name'] as String? ?? '';
  String get logo => j['logo'] as String? ?? '';
  int get count => (j['count'] as num?)?.toInt() ?? 0;

  /// Tjänstens populäraste titel: bakgrundsbild och namn till hero.
  String get heroTitle => (j['hero'] as Map?)?['title'] as String? ?? '';
  String get heroBackdrop =>
      GmVod.abs((j['hero'] as Map?)?['backdrop'] as String? ?? '');
}

class GmVodRow {
  GmVodRow(this.id, this.title, this.cards, this.services,
      {this.type = 'titles'});
  final String id;
  final String title;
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
              r['id'] as String? ?? '',
              r['title'] as String? ?? '',
              r['type'] == 'services'
                  ? const []
                  : [
                      for (final i in r['items'] as List)
                        GmVodCard(i as Map<String, dynamic>)
                    ],
              r['type'] == 'services'
                  ? [
                      for (final i in r['items'] as List)
                        GmVodService(i as Map<String, dynamic>)
                    ]
                  : const [],
            ),
      ];
}

/// "1 tim 52 min", "45 min".
String gmVodDuration(num seconds) {
  final m = (seconds / 60).round();
  if (m < 60) return '$m min';
  return '${m ~/ 60} tim${m % 60 == 0 ? '' : ' ${m % 60} min'}';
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
    this.poster = '',
    this.start = Duration.zero,
    this.season,
    this.episode,
    this.next = const [],
    this.duration = Duration.zero,
    this.service = '',
    this.version = '',
  });
  final int titleId;
  final bool series;

  /// Hubbens id för filmversionen eller avsnittet.
  final String id;
  final String ext;
  final String title;

  /// "S1 A2 · Avsnittets namn" eller kvaliteten för en film.
  final String subtitle;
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

  /// Avsnitten efter detta, i ordning (nästa startar automatiskt).
  final List<GmVodPlay> next;

  /// Nästa avsnitt, med resten av kön efter sig.
  GmVodPlay? get following => next.isEmpty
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
      atmos: false
    );
  }

  String get summary => !known
      ? 'okänt'
      : 'HEVC ${hevc ? (hevc8k ? '8K' : hevc4k ? '4K' : '1080p') : 'nej'}'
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
    return u
        .replace(queryParameters: {'profile': profile, 'q': _quals, ...?query});
  }

  static Future<Map<String, dynamic>> _get(String path,
      [Map<String, String>? query]) async {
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
      _get(
          '/vod/home', {'kind': kind, if (service != null) 'service': service});

  /// Lägger till eller tar bort en titel i profilens Min lista.
  static Future<bool> setMyList(int title, bool on) async {
    try {
      final res = await gmHttp
          .post(await _uri('/vod/mylist'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'profile': profile, 'title': title, 'on': on}))
          .timeout(const Duration(seconds: 10));
      return res.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  static Future<Map<String, dynamic>> service(String id, String kind) =>
      _get('/vod/service/$id', {'kind': kind});

  static Future<Map<String, dynamic>> title(int id) => _get('/vod/title/$id');

  /// Filmens versioner med vad filerna innehåller (upplösning, ljud, storlek).
  /// Första gången läser hubben filhuvudena, det tar några sekunder.
  static Future<List<Map<String, dynamic>>> versions(int id) async => [
        for (final v in (await _get('/vod/versions/$id'))['versions'] as List)
          v as Map<String, dynamic>
      ];

  /// Spårval för hand i en serie: gäller resten av serien i profilen.
  /// Titel -> språk; hubben sparar, appen minns under tiden.
  static final Map<int, Map<String, String>> tracks = {};

  static void noteTracks(int title, Object? saved) => tracks[title] = {
        if (saved is Map)
          for (final k in const ['audio', 'sub'])
            if (saved[k] is String) k: saved[k] as String
      };

  static Future<void> chooseTrack(int title, String kind, String lang) async {
    (tracks[title] ??= {})[kind] = lang;
    try {
      await gmHttp
          .post(await _uri('/vod/tracks'),
              headers: {'Content-Type': 'application/json'},
              body:
                  jsonEncode({'profile': profile, 'title': title, kind: lang}))
          .timeout(const Duration(seconds: 10));
    } catch (e) {
      debugPrint('GM VOD: spårvalet sparades inte (${e.runtimeType})');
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
    final d =
        await _get('/vod/search', {'q': q, if (kind != null) 'kind': kind});
    return [
      for (final i in d['items'] as List? ?? const [])
        GmVodCard(i as Map<String, dynamic>)
    ];
  }

  static Future<void> savePosition(GmVodPlay p, Duration pos, Duration dur,
      {bool? watched}) async {
    try {
      await gmHttp
          .post(await _uri('/vod/position'),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'profile': profile,
                'title': p.titleId,
                'ep': p.series ? p.id : '',
                'pos': pos.inMilliseconds / 1000,
                'dur': dur.inMilliseconds / 1000,
                if (p.season != null) 'season': p.season,
                if (p.episode != null) 'episode': p.episode,
                if (watched != null) 'watched': watched,
              }))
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
  static Map<String, dynamic>? best(
      List<Map<String, dynamic>> versions, GmVodCaps caps) {
    final r = gmRankVersions(versions, caps, GmProfiles.lang);
    return r.isEmpty ? versions.lastOrNull : r.first.version;
  }

  // ---------- Uppspelning ----------
  static const playlistId = 'gmvod';
  static GmVodPlay? session;

  static bool isVod(Channel c) => c.playlistId == playlistId;

  static Future<Channel> _channelFor(GmVodPlay p) async {
    _base = await GmHub.base();
    // Spelaren kan inte skicka Authorization: hubben ger en biljett som bara
    // gäller den här enheten och den här strömmen, i sex timmar.
    final path = '/vod/play/${p.series ? 'episode' : 'movie'}/${p.id}.${p.ext}';
    final res = await gmHttp
        .post(Uri.parse('$_base/enhet/biljett'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'path': path}))
        .timeout(const Duration(seconds: 10));
    if (!GmAuth.check(res) || res.statusCode != 200) {
      throw Exception('Hubben svarade ${res.statusCode}');
    }
    final ticketUrl =
        (jsonDecode(utf8.decode(res.bodyBytes)) as Map)['url'] as String;
    // 'arc_vod_': en titel utan spellista bakom sig (som Vespers höjdpunkter),
    // annars vägrar PlaybackService med "spellistan är avstängd".
    final raw = 'arc_vod_gm_${p.series ? 'e' : 'm'}_${p.id}';
    return Channel(
      id: '$playlistId::$raw',
      rawId: raw,
      playlistId: playlistId,
      name: p.title,
      group: '',
      url: '${GmHub.current}$ticketUrl',
      logoUrl: p.poster.isEmpty ? null : p.poster,
      onDemand: true,
      transientPlayback: true,
      httpHeaders: p.start > const Duration(seconds: 5)
          ? {'X-VesperTV-Start': '${p.start.inMilliseconds}'}
          : const {},
    );
  }

  /// Startar [p] i Vespers spelare (GM-överlägget för VOD tar över där).
  static Future<void> play(BuildContext context, GmVodPlay p) async {
    final playback = context.read<PlaybackService>();
    final nav = Navigator.of(context);
    final channel = await _channelFor(p);
    session = p;
    await playback.play(channel);
    await nav.push(
        PlayerPageRoute<void>(builder: (_) => PlayerScreen(channel: channel)));
    session = null;
  }

  /// Byter till [p] i den öppna spelaren (nästa avsnitt).
  static Future<void> playNext(PlaybackService playback, GmVodPlay p) async {
    final channel = await _channelFor(p);
    session = p;
    await playback.play(channel);
  }
}
