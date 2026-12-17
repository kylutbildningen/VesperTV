// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: kanalurval för GM-skärmarna ur Vespers egna listor (Xtream/M3U)
// och guide, plus den lokala räknaren bakom "Populärt på TV just nu".
import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/gm/gm_l10n.dart';
import '../models/channel.dart';
import '../models/epg_program.dart';
import '../services/epg_service.dart';
import '../services/playlist_manager.dart';
import 'gm_hub.dart';
import 'gm_region.dart';

/// Avdelningarna i menyraden som väljer kanaler.
enum GmSection { hem, sverige, film, barn, sport, ppv }

bool _groupIs(Channel c, String name) => c.group.trim().toLowerCase() == name;

bool gmIsPpv(Channel c) => c.group.toLowerCase().contains('ppv');
bool gmIsRadio(Channel c) => _groupIs(c, 'radio');

/// Fasta barnkanaler (utöver guidens barnkategorier).
final _kidsName = RegExp(
    r'svt\s*barn|barnkanalen|disney|nick|cartoon|boomerang|moonbug|cbeebies|'
    r'baby\s?tv|junior|minimax|duck\s?tv|kids|pikaboo|da\s?vinci|toon',
    caseSensitive: false);

bool gmIsKidsChannel(Channel c) => _kidsName.hasMatch(c.name);

/// Kanalen sänder ett program i [category] (designens sju) just nu.
bool gmNowIs(EpgService epg, Channel c, String category) =>
    epg.getCurrentProgram(c.epgId)?.extra?.gmCategory == category;

/// Kanalerna för en avdelning, i listans egen ordning.
List<Channel> gmChannelsFor(
    PlaylistManager manager, EpgService epg, GmSection section,
    {String? region}) {
  final all = GmRegion.channels(manager, region: region);
  bool tv(Channel c) => !gmIsPpv(c) && !gmIsRadio(c);
  switch (section) {
    case GmSection.hem:
    case GmSection.sverige:
      // Hubben lägger barnkanalerna i gruppen Barn; de hör hit också.
      final se = all
          .where((c) => _groupIs(c, 'sverige') || _groupIs(c, 'barn'))
          .toList();
      return se.isNotEmpty ? se : all.where(tv).toList();
    case GmSection.sport:
      final sport = all.where((c) => _groupIs(c, 'sport')).toList();
      return sport.isNotEmpty
          ? sport
          : all.where((c) => tv(c) && gmNowIs(epg, c, 'Sport')).toList();
    case GmSection.ppv:
      return all.where(gmIsPpv).toList();
    case GmSection.film:
      return all.where((c) => tv(c) && gmNowIs(epg, c, 'Film')).toList();
    case GmSection.barn:
      return all
          .where(
              (c) => tv(c) && (gmIsKidsChannel(c) || gmNowIs(epg, c, 'Barn')))
          .toList();
  }
}

/// Kanalens arkivlängd som den står i listan ("Catch-up 3 dagar"), eller null.
String? gmCatchupLabel(Channel c) {
  if (!c.hasCatchup) return null;
  final d = c.catchupDays;
  return gtn('tag.catchup', d);
}

/// Märken för ett program: typ, genre, år, säsong, avsnitt.
List<String> gmProgramTags(EpgProgram? p) {
  final x = p?.extra;
  if (x == null) return const [];
  final (season, episode) = x.seasonEpisode;
  return [
    if (x.kind != null) gtData(x.kind!),
    if (x.genre != null) gtData(x.genre!),
    if (x.year != null) '${x.year}',
    if (season != null) gt('tag.season', {'n': season}),
    if (episode != null) gt('tag.episode', {'n': episode}),
  ];
}

/// Lokal räknare över mest sedda kanaler ("Populärt på TV just nu").
///
/// Varje start av en livekanal räknas; äldre tittande väger mindre (halveras
/// på två veckor). Sparas på enheten, per kanalens id.
class GmPopular {
  GmPopular._();
  static final instance = GmPopular._();

  static const _key = 'gm_popular_v1';
  static const _halfLife = Duration(days: 14);
  static const _maxEntries = 200;

  Map<String, (double, int)> _scores = {};
  bool _loaded = false;
  Timer? _save;

  Future<void> load() async {
    if (_loaded) return;
    _loaded = true;
    try {
      final raw = (await SharedPreferences.getInstance()).getString(_key);
      if (raw == null) return;
      final map = jsonDecode(raw) as Map<String, dynamic>;
      _scores = {
        for (final e in map.entries)
          e.key: (
            ((e.value as List)[0] as num).toDouble(),
            ((e.value as List)[1] as num).toInt()
          )
      };
    } catch (_) {
      _scores = {};
    }
  }

  double _decayed(double score, int atMs, int nowMs) {
    final age = (nowMs - atMs) / _halfLife.inMilliseconds;
    return age <= 0 ? score : score * math.pow(2, -age);
  }

  /// En livekanal började spelas.
  void note(Channel channel) {
    if (!channel.isLive) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    final old = _scores[channel.id];
    final base = old == null ? 0.0 : _decayed(old.$1, old.$2, now);
    _scores[channel.id] = (base + 1, now);
    if (_scores.length > _maxEntries) {
      final sorted = _scores.entries.toList()
        ..sort((a, b) => _decayed(b.value.$1, b.value.$2, now)
            .compareTo(_decayed(a.value.$1, a.value.$2, now)));
      _scores = {for (final e in sorted.take(_maxEntries)) e.key: e.value};
    }
    _save?.cancel();
    _save = Timer(const Duration(seconds: 2), () async {
      try {
        await (await SharedPreferences.getInstance()).setString(
            _key,
            jsonEncode({
              for (final e in _scores.entries) e.key: [e.value.$1, e.value.$2]
            }));
      } catch (_) {}
    });
  }

  double scoreOf(String channelId) {
    final s = _scores[channelId];
    return s == null
        ? 0
        : _decayed(s.$1, s.$2, DateTime.now().millisecondsSinceEpoch);
  }

  /// De mest sedda av [channels] som sänder något nu, högst [limit]. Fylls på
  /// med kanaler ur [fill] (listans ordning) tills raden är full.
  List<Channel> top(EpgService epg, List<Channel> channels,
      {required List<Channel> fill, int limit = 10}) {
    bool onAir(Channel c) => gmOnAir(epg, c);
    final seen = channels.where((c) => scoreOf(c.id) > 0 && onAir(c)).toList()
      ..sort((a, b) => scoreOf(b.id).compareTo(scoreOf(a.id)));
    final out = seen.take(limit).toList();
    final ids = {for (final c in out) c.id};
    for (final c in fill) {
      if (out.length >= limit) break;
      if (ids.add(c.id) && onAir(c)) out.add(c);
    }
    return out;
  }
}

/// Kanalen sänder ett program nu, inte en platshållare som
/// "Sändningsuppehåll" (hubben håller reda på dem).
bool gmOnAir(EpgService epg, Channel c) {
  final p = epg.getCurrentProgram(c.epgId);
  return p != null && !GmHub.instance.isOffAir(c.epgId, DateTime.now());
}

/// Ett kort i raden under kanalerna: ett program på en kanal, pågående
/// ([live]) eller kommande.
class GmNowItem {
  const GmNowItem(this.channel, this.program, {this.live = true});
  final Channel channel;
  final EpgProgram? program;
  final bool live;

  /// Samma kort efter en omläsning.
  Object get key => (channel.id, program?.start);
}

/// Radens rubrik för avdelningen.
String gmSpotlightTitle(GmSection s) => switch (s) {
      GmSection.hem || GmSection.sverige => gt('row.popular'),
      GmSection.sport => gt('row.sportNow'),
      GmSection.ppv => gt('row.ppv'),
      GmSection.barn => gt('row.kidsNow'),
      GmSection.film => gt('row.moviesNow'),
    };

/// Raden under kanalerna följer avdelningen: populärt bland alla, sport som
/// sänds nu, pågående och kommande PPV, barnprogram, filmer.
List<GmNowItem> gmSpotlight(
    PlaylistManager manager, EpgService epg, GmSection section,
    {int limit = 14}) {
  final all = GmRegion.channels(manager);
  bool tv(Channel c) => !gmIsPpv(c) && !gmIsRadio(c);
  int byScore(Channel a, Channel b) => GmPopular.instance
      .scoreOf(b.id)
      .compareTo(GmPopular.instance.scoreOf(a.id));
  List<GmNowItem> nowOf(Iterable<Channel> cs) => [
        for (final c in cs.where((c) => gmOnAir(epg, c)).take(limit))
          GmNowItem(c, epg.getCurrentProgram(c.epgId))
      ];
  switch (section) {
    case GmSection.hem:
    case GmSection.sverige:
      return nowOf(GmPopular.instance.top(epg, all.where(tv).toList(),
          fill: gmChannelsFor(manager, epg, GmSection.hem), limit: limit));
    case GmSection.sport:
      final cs = all.where((c) => tv(c) && gmNowIs(epg, c, 'Sport')).toList();
      return nowOf(cs..sort(byScore));
    case GmSection.film:
      final cs = all.where((c) => tv(c) && gmNowIs(epg, c, 'Film')).toList();
      return nowOf(cs..sort(byScore));
    case GmSection.barn:
      final cs = all
          .where((c) =>
              tv(c) &&
              epg.getCurrentProgram(c.epgId) != null &&
              (gmNowIs(epg, c, 'Barn') || gmIsKidsChannel(c)))
          .toList();
      return nowOf(cs..sort(byScore));
    case GmSection.ppv:
      final live = <GmNowItem>[], soon = <GmNowItem>[], bare = <GmNowItem>[];
      for (final c in all.where(gmIsPpv)) {
        final now = epg.getCurrentProgram(c.epgId);
        final next = epg.getNextProgram(c.epgId);
        if (now != null) live.add(GmNowItem(c, now));
        if (next != null) soon.add(GmNowItem(c, next, live: false));
        if (now == null && next == null && !epg.hasPrograms(c.epgId)) {
          bare.add(GmNowItem(c, null));
        }
      }
      soon.sort((a, b) => a.program!.start.compareTo(b.program!.start));
      return [...live, ...soon, ...bare].take(limit).toList();
  }
}

/// Programmet som sänds på [c] vid [at] (ur de inlästa raderna).
EpgProgram? gmProgramAt(EpgService epg, Channel c, DateTime at) {
  for (final p in epg.getPrograms(c.epgId)) {
    if (!p.start.isAfter(at) && p.stop.isAfter(at)) return p;
  }
  return null;
}

/// Går [p] på [c] att spela ur arkivet nu?
bool gmCanCatchup(Channel c, EpgProgram p, DateTime now) =>
    c.hasCatchup &&
    p.start.isBefore(now) &&
    p.start.isAfter(now.subtract(Duration(days: c.catchupDays)));

/// Barnkanalerna: listans grupp "Barn" (hubbens kategori) om den finns,
/// annars de fasta barnkanalerna efter namn.
List<Channel> gmKidsChannels(List<Channel> all) {
  final group = all.where((c) => _groupIs(c, 'barn')).toList();
  if (group.isNotEmpty) return group;
  return all
      .where((c) => !gmIsPpv(c) && !gmIsRadio(c) && gmIsKidsChannel(c))
      .toList();
}
