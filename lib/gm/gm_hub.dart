// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: klient mot EPG-hubbens färdiga listor (sports.json och
// health.json). Hubben bygger sportsändningar med gren, liga och alla kanaler
// som visar samma match (PPV inräknat); uppspelningen går sedan genom Vespers
// egen lista. Hemnätets adress ges vid bygget; inloggningen står i gm_auth.dart.
import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../models/channel.dart';
import 'gm_auth.dart';
import 'gm_epg_extra.dart';
import 'gm_region.dart';

const String kGmHubUrl = String.fromEnvironment('GM_HUB_URL');
const String kGmHubRemote = String.fromEnvironment('GM_HUB_REMOTE');

class GmHealth {
  const GmHealth(this.ok, this.checked);
  final bool ok;
  final DateTime checked;
}

class GmChannelRef {
  const GmChannelRef(
      {required this.number,
      required this.name,
      required this.tune,
      required this.logo,
      required this.start,
      required this.ppv,
      required this.token,
      this.country = 'SE'});
  final int number;
  final String name;

  /// Kanalnamnet i listan. För PPV är [name] etiketten och detta t.ex.
  /// "21:00 Djurgården – AIK".
  final String tune;
  final String logo;
  final DateTime? start;
  final bool ppv;
  final String token;

  /// Kanalens region (SE, ES).
  final String country;

  factory GmChannelRef.fromJson(Map<String, dynamic> j) => GmChannelRef(
        number: (j['number'] as num?)?.toInt() ?? 0,
        name: j['name'] as String? ?? '',
        tune: j['tune'] as String? ?? j['name'] as String? ?? '',
        logo: j['logo'] as String? ?? '',
        start: DateTime.tryParse(j['start'] as String? ?? '')?.toLocal(),
        ppv: j['ppv'] == true,
        token: j['token'] as String? ?? '',
        country: j['country'] as String? ?? 'SE',
      );

  /// true = fungerar, false = fungerar inte, null = inte testad (eller bara
  /// testad före start + 2 min, då PPV ofta visar en platshållare).
  bool? get healthy {
    final h = GmHub.instance.health[token];
    if (h == null) return null;
    final s = start;
    if (!h.ok &&
        s != null &&
        h.checked.isBefore(s.add(const Duration(minutes: 2)))) {
      return null;
    }
    return h.ok;
  }
}

enum GmEventState { live, upcoming, past }

class GmSportEvent {
  const GmSportEvent(
      {required this.title,
      required this.league,
      required this.sport,
      required this.start,
      required this.stop,
      required this.image,
      required this.desc,
      required this.ppv,
      required this.filler,
      required this.channels});
  final String title;
  final String league;
  final String sport;
  final DateTime start;
  final DateTime stop;
  final String image;
  final String desc;
  final bool ppv;

  /// Kanalens dygnsprogram, inget riktigt event.
  final bool filler;
  final List<GmChannelRef> channels;

  factory GmSportEvent.fromJson(Map<String, dynamic> j) => GmSportEvent(
        title: gmSplitLive(j['title'] as String? ?? '').$1,
        league: j['league'] as String? ?? '',
        sport: j['sport'] as String? ?? 'Övrigt',
        start: DateTime.parse(j['start'] as String).toLocal(),
        stop: DateTime.parse(j['stop'] as String).toLocal(),
        image: j['image'] as String? ?? '',
        desc: j['desc'] as String? ?? '',
        ppv: j['ppv'] == true,
        filler: j['filler'] == true,
        channels: [
          for (final c in (j['channels'] as List? ?? const []))
            GmChannelRef.fromJson(Map<String, dynamic>.from(c as Map)),
        ],
      );

  /// Läget räknat från klockan nu, inte från när hubben skrev filen.
  GmEventState stateAt(DateTime now) => now.isBefore(start)
      ? GmEventState.upcoming
      : now.isBefore(stop)
          ? GmEventState.live
          : GmEventState.past;

  /// Pågått minst 5 min och alla kanaler testade och fallerade efter
  /// start + 2 min.
  bool brokenAt(DateTime now) {
    if (channels.isEmpty) return false;
    if (now.difference(start) < const Duration(minutes: 5)) return false;
    return channels.every((c) => c.healthy == false);
  }
}

class GmSports {
  const GmSports(this.sports, this.events);
  final List<String> sports;
  final List<GmSportEvent> events;
}

class GmHub {
  GmHub._();
  static final instance = GmHub._();

  static String _strip(String u) => u.replaceAll(RegExp(r'/+$'), '');
  static final _local = _strip(kGmHubUrl);

  /// Den publika adressen utan sökväg. Äldre byggen gav en appnyckel i
  /// adressen (/app/<nyckel>): den används inte längre, enhetens token gäller.
  static final _remote = _originOf(_strip(kGmHubRemote));
  static String _origin = _local.isNotEmpty ? _local : _remote;
  static DateTime? _checked;

  static String _originOf(String u) {
    final uri = Uri.tryParse(u);
    return uri == null || !uri.hasScheme ? u : uri.origin;
  }

  /// Hubbens adress i testerna (bygget där har ingen).
  @visibleForTesting
  static String? testOrigin;

  static bool get enabled =>
      testOrigin != null || _local.isNotEmpty || _remote.isNotEmpty;

  /// Hubben i hemnätet om den svarar snabbt, annars den publika adressen.
  /// Utan sökväg: för inloggningen (/device/code, /device/token).
  static Future<String> origin() async {
    if (testOrigin != null) return testOrigin!;
    if (_remote.isEmpty || _local.isEmpty) return _origin;
    final at = _checked;
    if (at != null &&
        DateTime.now().difference(at) < const Duration(minutes: 2)) {
      return _origin;
    }
    _checked = DateTime.now();
    try {
      final res = await gmHttp
          .get(Uri.parse('$_local/out/health.json'))
          .timeout(const Duration(milliseconds: 1500));
      _origin = res.statusCode == 200 ? _local : _remote;
    } catch (_) {
      _origin = _remote;
    }
    return _origin;
  }

  /// Adressen för appens anrop: <hubb>/app (token går som Authorization).
  static Future<String> base() async => '${await origin()}/app';

  /// Den adress som användes senast, utan sökväg (hubbens öppna bilder).
  static String get current => _origin;

  /// Pekar adressen på hubben (hemma eller utifrån)? Används för att hitta
  /// listor som lagts in för hand med en hubbinloggning.
  static bool isHub(String? server) {
    final h = Uri.tryParse(server ?? '')?.host ?? '';
    if (h.isEmpty) return false;
    return [_local, _remote].any((o) => o.isNotEmpty && Uri.parse(o).host == h);
  }

  static final _logoPath =
      RegExp(r'^(?:/app)?/(?:logos|live/logo/[^/]+)/([^/]+)$');

  /// Filnamnet när [url] är en av hubbens logotyper, hur adressen än är
  /// skriven: hemnätets öppna (/logos/<fil>), kontots publika
  /// (/live/logo/<nyckel>/<fil>) eller appens egen (/app/logos/<fil>).
  /// [hub] avgör om adressen pekar på hubben (standard: [isHub]).
  static String? logoFile(String? url, {bool Function(String?)? hub}) {
    if (url == null || url.isEmpty) return null;
    final uri = Uri.tryParse(url);
    if (uri == null || !(hub ?? isHub)(url)) return null;
    return _logoPath.firstMatch(uri.path)?.group(1);
  }

  /// Hubbens logotyp via appens väg på den adress som svarar just nu
  /// (hemma eller utifrån), med enhetens token som Authorization. Listan kan
  /// vara hämtad hemma och visas ute: adressen i den går inte att lita på.
  /// Null för andra bilder och när appen inte är inloggad.
  static ({String url, Map<String, String> headers, String cacheKey})? logo(
      String? url) {
    final file = logoFile(url);
    final headers = GmAuth.headers;
    if (file == null || headers.isEmpty) return null;
    return (
      url: '$_origin/app/logos/$file',
      headers: headers,
      cacheKey: 'gm-logo:$file'
    );
  }

  /// Senaste kanaltester (token -> status).
  Map<String, GmHealth> health = const {};
  GmSports? _sports;
  DateTime? _sportsAt;
  String? _sportsFor;

  Future<void> loadHealth() async {
    try {
      final res = await gmHttp
          .get(Uri.parse('${await base()}/out/health.json'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode != 200) return;
      final data =
          jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
      health = {
        for (final e in ((data['channels'] as Map?) ?? const {}).entries)
          e.key.toString(): GmHealth(
            (e.value as Map)['ok'] == true,
            DateTime.fromMillisecondsSinceEpoch(
                (((e.value as Map)['checked'] as num?) ?? 0).toInt() * 1000),
          ),
      };
    } catch (_) {}
  }

  /// Rapportera en kanal som trasig (gäller till hubbens nästa lyckade test).
  Future<bool> reportBroken(String token) async {
    if (token.isEmpty) return false;
    try {
      final res = await gmHttp
          .post(Uri.parse('${await base()}/health/report/$token'))
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        health = {...health, token: GmHealth(false, DateTime.now())};
        return true;
      }
    } catch (_) {}
    return false;
  }

  /// Guidens kanal-id -> tiderna då kanalen bara visar en platshållare
  /// ("Sändningsuppehåll"). Hubben avgör vad som är en platshållare.
  Map<String, List<(DateTime, DateTime)>> _offAir = const {};
  DateTime? _offAirAt;

  bool isOffAir(String epgId, DateTime t) =>
      _offAir[epgId]?.any((w) => !t.isBefore(w.$1) && t.isBefore(w.$2)) ??
      false;

  /// Hämtar tiderna, högst var tionde minut. Sant om de är nya. Svarar inte
  /// hubben gäller de förra.
  Future<bool> loadOffAir() async {
    final at = _offAirAt, now = DateTime.now();
    if (!enabled ||
        (at != null && now.difference(at) < const Duration(minutes: 10))) {
      return false;
    }
    _offAirAt = now;
    try {
      final res = await gmHttp
          .get(Uri.parse('${await base()}/out/lineup.json'))
          .timeout(const Duration(seconds: 15));
      if (res.statusCode != 200) return false;
      _offAir = parseOffAir(
          jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>);
      return true;
    } catch (_) {
      return false;
    }
  }

  static Map<String, List<(DateTime, DateTime)>> parseOffAir(
      Map<String, dynamic> lineup) {
    DateTime at(num s) => DateTime.fromMillisecondsSinceEpoch(s.toInt() * 1000);
    return {
      for (final c in (lineup['channels'] as List? ?? const []))
        if (c case {'id': final String id, 'off_air': final List<dynamic> raw}
            when id.isNotEmpty && raw.isNotEmpty)
          id: [
            for (final w in raw)
              if (w case [final num a, final num b]) (at(a), at(b)),
          ],
    };
  }

  Future<GmSports> sports({bool force = false}) async {
    final cached = _sports;
    final region = GmRegion.choice;
    if (!force &&
        cached != null &&
        _sportsFor == region &&
        DateTime.now().difference(_sportsAt!) < const Duration(minutes: 2)) {
      return cached;
    }
    final res = await gmHttp
        .get(Uri.parse('${await base()}/out/sports.json?region=$region'))
        .timeout(const Duration(seconds: 15));
    if (!GmAuth.check(res) || res.statusCode != 200) {
      throw Exception('Hubben svarade ${res.statusCode}');
    }
    final data = jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
    final out = GmSports([
      for (final s in (data['sports'] as List? ?? const []))
        (s as Map)['name'] as String,
    ], [
      for (final e in (data['events'] as List? ?? const []))
        GmSportEvent.fromJson(Map<String, dynamic>.from(e as Map)),
    ]);
    await loadHealth();
    _sports = out;
    _sportsFor = region;
    _sportsAt = DateTime.now();
    return out;
  }

  /// Jämförbart kanalnamn: "SE: TV4 Hockey ᴴᴰ" och "TV4 Hockey" blir lika.
  static String norm(String s) {
    var t = s.toLowerCase();
    t = t.replaceAll(RegExp(r'[ʰ-˿ᴀ-ᶿ⁰-₟■-◿☀-➿]'), ' ');
    t = t.replaceAll(RegExp(r'\([^)]*\)|\[[^\]]*\]'), ' ');
    t = t.replaceFirst(
        RegExp(r'^\s*(se|swe|sv|sverige|nordic)\s*[:|\-–]\s*'), '');
    t = t.replaceAll(
        RegExp(r'\b(hd|fhd|uhd|sd|4k|hevc|h265|raw|50fps|fps|backup|se|swe)\b'),
        ' ');
    return t.replaceAll(RegExp(r'[^a-z0-9åäöæøéü]+'), '');
  }

  /// Hubbens kanal i Vespers lista: samma namn (PPV: sändningens namn),
  /// annars samma kanalnummer.
  static Channel? find(GmChannelRef ref, List<Channel> all) {
    final channels = [
      for (final c in all)
        if (GmRegion.of(c) == ref.country) c
    ];
    for (final want in {norm(ref.tune), norm(ref.name)}) {
      if (want.isEmpty) continue;
      for (final c in channels) {
        if (norm(c.name) == want) return c;
      }
    }
    // Numret gäller bara listans första land.
    if (ref.number > 0 && ref.country == GmRegion.account.first) {
      for (final c in channels) {
        if (c.number == ref.number) return c;
      }
    }
    return null;
  }
}
