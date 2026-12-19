// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: Vespers AI-verktyg (och AI-appar över MCP) mot GM-sidorna.
//
//   Film och serier söks i hubbens katalog och spelas i GM-spelaren, precis
//   som från Filmer och Serier: profilens version och språk, biljett,
//   position och sluttid. En serie öppnar sin sida. Det som startas härifrån
//   ligger alltid ovanpå GM-hem, så Bakåt och stopp hamnar där.
//   Kärnan har en krok i VesperToolbox.call; allt som inte hanteras här går
//   vidare till Vespers egna verktyg.
import 'dart:async';

import 'package:flutter/material.dart';

import '../models/channel.dart';
import '../screens/player_screen.dart';
import '../screens/vesper_ai/vesper_host.dart';
import '../services/playback_service.dart';
import '../services/vesper_ai/vesper_tools.dart';
import 'gm_play.dart';
import 'gm_profiles.dart';
import 'gm_tracks.dart';
import 'gm_vod.dart';
import 'gm_vod_detail.dart';

/// GM:s startsida, anmäld av GmLiveHome.
abstract class GmHome {
  static GmHome? current;

  /// Öppna spelarvyer (räknas av vyerna själva).
  static int players = 0;

  /// Sant medan verktyget själv byter det som spelas: spelarsidan som stängs
  /// får då inte stoppa det nya.
  static bool takeover = false;

  BuildContext get homeContext;

  /// Stänger allt ovanför och visar GM-hem (Barn för en barnprofil).
  void showHome();

  /// En sida ovanpå GM-hem.
  void showPage(Widget page);

  static GmHome get _ready =>
      current ?? (throw VesperToolError('The app is not signed in yet.'));

  /// Till GM-hem med det som spelades stoppat.
  static Future<GmHome> open(PlaybackService playback) async {
    final home = _ready;
    takeover = true;
    try {
      home.showHome();
      // Sidan som stängs sparar positionen när den försvinner.
      for (var i = 0; players > 0 && i < 40; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
      await playback.stop();
    } finally {
      takeover = false;
    }
    return home;
  }
}

/// Vespers tomma vy ("Select a channel to start watching") finns inte i GM:
/// svart, och en spelarsida utan något att spela stänger sig själv.
class GmEmptyPlayer extends StatefulWidget {
  const GmEmptyPlayer({super.key, required this.playback});
  final PlaybackService playback;

  @override
  State<GmEmptyPlayer> createState() => _GmEmptyPlayerState();
}

class _GmEmptyPlayerState extends State<GmEmptyPlayer> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) {
      final p = widget.playback;
      if (p.currentChannel != null || p.switching || p.error != null) return;
      if (context.findAncestorWidgetOfExactType<PlayerScreen>() == null) return;
      final route = ModalRoute.of(context);
      if (route == null || !route.isCurrent || route.isFirst) return;
      _timer?.cancel();
      Navigator.of(context).pop();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const ColoredBox(color: Colors.black);
}

/// "Severance S2 A5", "Severance säsong 2 avsnitt 5" eller "Severance S02E05".
({String name, int? season, int? episode}) gmSpokenEpisode(String text) {
  final m = RegExp(
          r'^(.+?)[\s,·:-]+(?:säsong|season|s)\s*(\d{1,2})[\s,·:-]*'
          r'(?:avsnitt|episode|ep|a|e)\s*(\d{1,3})$',
          caseSensitive: false)
      .firstMatch(text.trim());
  return m == null
      ? (name: text.trim(), season: null, episode: null)
      : (
          name: m[1]!.trim(),
          season: int.parse(m[2]!),
          episode: int.parse(m[3]!)
        );
}

/// Titeln som menas med [name]: samma namn först, sedan hubbens ordning
/// (börjar på namnet, populärast först).
GmVodCard? gmBestTitle(String name, List<GmVodCard> hits) =>
    hits.where((h) => spokenRank(name, h.title) == 0).firstOrNull ??
    hits.firstOrNull;

/// Kanalval och sidor från verktygen, på GM:s egna sidor.
class GmAiHost extends AppVesperHost {
  GmAiHost(
      {required super.navigatorKey,
      required super.playback,
      required super.prefs});

  @override
  Future<void> playChannel(Channel channel) async {
    if (!channel.isLive) {
      // Film och serier spelas bara ur hubbens katalog.
      final hit =
          gmBestTitle(channel.name, await GmAi._search(channel.name, 'movie'));
      if (hit == null) {
        throw VesperToolError('${channel.name} is not in the catalog.');
      }
      await GmAi._playMovie(playback, hit);
      return;
    }
    if (GmAi._zapping && GmHome.players > 0) {
      await playback.play(channel);
      return;
    }
    final zap = playback.zapList;
    final list =
        zap != null && zap.any((c) => c.id == channel.id) ? zap : <Channel>[];
    final home = await GmHome.open(playback);
    if (!home.homeContext.mounted) return;
    await _started(
        (open) => gmPlayLive(home.homeContext, channel, list, onOpen: open));
  }
}

/// Väntar tills spelaren är öppen, inte tills den stängs.
Future<void> _started(Future<void> Function(VoidCallback open) play) {
  final started = Completer<void>();
  void open() {
    if (!started.isCompleted) started.complete();
  }

  unawaited(play(open).then((_) => open(), onError: (Object e) {
    if (!started.isCompleted) started.completeError(e);
  }));
  return started.future;
}

class GmAi {
  GmAi._();

  static bool _zapping = false;

  static Future<List<GmVodCard>> _search(String query, String kind) async {
    try {
      final all = await GmVod.search(query, kind: kind);
      if (all.isNotEmpty) return all;
      // "Dune 2021": årtalet står inte i titeln.
      final m = RegExp(r'^(.+?)\s*\(?((?:19|20)\d\d)\)?$').firstMatch(query);
      if (m == null) return all;
      return [
        for (final c in await GmVod.search(m[1]!, kind: kind))
          if (c.year == int.parse(m[2]!)) c
      ];
    } catch (_) {
      throw VesperToolError('The movie and series catalog did not answer.');
    }
  }

  /// Svaret på ett verktyg, eller null när Vespers eget ska svara.
  static Future<Map<String, Object?>?> call(
      VesperToolbox box,
      String name,
      Map<String, Object?> args,
      Future<void> Function(String question, Map<String, Object?> args)
          confirm) async {
    String arg(String k) => '${args[k] ?? ''}'.trim();
    switch (name) {
      case 'search':
        return _find(box, args, arg('query'), arg('kind'));
      case 'play':
        final ref = arg('ref');
        if (ref.isNotEmpty) {
          final item = box.lookup(ref);
          return item is GmVodCard ? _open(box, item, confirm) : null;
        }
        return _playName(box, arg('name'), arg('kind'), confirm);
      case 'now_playing':
        return _nowPlaying(box, args);
      case 'player':
        return _player(box, arg('action'), args);
    }
    return null;
  }

  static Future<Map<String, Object?>?> _find(VesperToolbox box,
      Map<String, Object?> args, String query, String kind) async {
    if (query.isEmpty || kind == 'live') return null;
    final limit = (int.tryParse('${args['limit']}') ?? 8).clamp(1, 30);
    final all = kind.isEmpty || kind == 'all';
    // Svarar inte hubben ger en sökning på allt ändå kanalerna.
    Future<List<GmVodCard>> hits(String k) => all
        ? _search(query, k).catchError((Object _) => const <GmVodCard>[])
        : _search(query, k);
    return {
      if (all)
        ...await box
            .tool('search')!
            .run(box, {...args, 'kind': 'live'}, VesperCaller.viewer),
      for (final (k, key) in const [('movie', 'movies'), ('series', 'series')])
        if (all || kind == k)
          key: [for (final c in (await hits(k)).take(limit)) _describe(box, c)],
    };
  }

  static Map<String, Object?> _describe(VesperToolbox box, GmVodCard c) => {
        'ref': box.refFor(c),
        'title': c.title,
        'kind': c.isSeries ? 'series' : 'movie',
        if (c.year != null) 'year': c.year,
        if (c.quality.isNotEmpty) 'quality': c.quality,
      };

  static Future<Map<String, Object?>?> _playName(
      VesperToolbox box,
      String text,
      String kind,
      Future<void> Function(String, Map<String, Object?>) confirm) async {
    if (text.isEmpty || kind == 'live') return null;
    if (kind.isEmpty && (await box.findLive(text, limit: 1)).isNotEmpty) {
      return null; // en kanal
    }
    final ep = gmSpokenEpisode(text);
    for (final k in ep.episode != null
        ? const ['series']
        : kind.isEmpty
            ? const ['movie', 'series']
            : [kind]) {
      final hits = await _search(ep.name, k);
      final hit = gmBestTitle(ep.name, hits);
      if (hit == null) continue;
      final others = [
        for (final h in hits.take(6))
          if (h.id != hit.id)
            '${h.title}${h.year == null ? '' : ' (${h.year})'}'
      ];
      return {
        ...await _open(box, hit, confirm,
            season: ep.season, episode: ep.episode),
        if (others.isNotEmpty) 'other_matches': others,
      };
    }
    throw VesperToolError('Nothing called "$text" among the channels, movies '
        'or series.');
  }

  static Future<Map<String, Object?>> _open(VesperToolbox box, GmVodCard card,
      Future<void> Function(String, Map<String, Object?>) confirm,
      {int? season, int? episode}) async {
    GmHome._ready;
    // En träff från en annan profil öppnar inget i en barnprofil.
    if (GmProfiles.kids &&
        !(await _search(card.title, card.isSeries ? 'series' : 'movie'))
            .any((c) => c.id == card.id)) {
      throw VesperToolError('${card.title} is not available in this profile.');
    }
    if (!card.isSeries) {
      await confirm('An AI app wants to play {title}.', {'title': card.title});
      return _playing(await _playMovie(box.playback, card), 'movie');
    }
    if (episode != null) {
      final play = await _episode(card, season ?? 1, episode);
      await confirm('An AI app wants to play {title}.', {'title': card.title});
      await _start(box.playback, play);
      return _playing(play, 'episode');
    }
    await confirm('An AI app wants to open {title}.', {'title': card.title});
    final home = await GmHome.open(box.playback);
    home.showPage(GmVodDetail(card: card));
    return {
      'opened': card.title,
      'kind': 'series',
      'note': 'The show page is open on the TV; the viewer picks the episode. '
          'To play one directly, use play with a name like '
          '"${card.title} S1 E2".'
    };
  }

  static Map<String, Object?> _playing(GmVodPlay p, String kind) => {
        'playing': p.title,
        'kind': kind,
        kind == 'movie' ? 'version' : 'episode': p.subtitle,
        'from': gmVodClock(p.start),
        if (p.duration > Duration.zero) 'ends_at': gmEnds(p.duration - p.start),
      };

  static Future<void> _start(PlaybackService playback, GmVodPlay p) async {
    final home = await GmHome.open(playback);
    if (!home.homeContext.mounted) return;
    await _started((open) => GmVod.play(home.homeContext, p, onOpen: open));
  }

  /// Filmen som knappen Spela/Fortsätt på dess sida.
  static Future<GmVodPlay> _playMovie(
      PlaybackService playback, GmVodCard card) async {
    final caps = await GmVod.caps(fresh: true);
    final d = await GmVod.title(card.id);
    var versions = [
      for (final v in d['versions'] as List? ?? const [])
        v as Map<String, dynamic>
    ];
    // Vad filerna innehåller avgör förvalet; första gången tar det några
    // sekunder, och dröjer det spelas den bästa ändå.
    try {
      final read =
          await GmVod.versions(card.id).timeout(const Duration(seconds: 12));
      if (read.isNotEmpty) versions = read;
    } catch (_) {}
    final v = GmVod.best(versions, caps);
    if (v == null) throw VesperToolError('${card.title} has no file to play.');
    final p = gmMoviePlay(card, d, v);
    await _start(playback, p);
    return p;
  }

  /// Avsnittet med resten av serien efter sig.
  static Future<GmVodPlay> _episode(
      GmVodCard card, int season, int episode) async {
    final caps = await GmVod.caps(fresh: true);
    final d = await GmVod.title(card.id);
    GmVod.noteTracks(card.id, d['tracks']);
    final all = gmEpisodes(d);
    final i =
        all.indexWhere((e) => e['season'] == season && e['episode'] == episode);
    if (i < 0) {
      throw VesperToolError(
          '${card.title} has no season $season episode $episode.');
    }
    // Ett avsnitt med bara GM som källa slås upp nu.
    if (!gmEpisodeHasSource(all[i])) {
      await gmFetchEpisodeGm(card.id, all[i],
          gap: const Duration(seconds: 3));
      if (!gmEpisodeHasSource(all[i])) {
        throw VesperToolError('${card.title} season $season episode $episode '
            'is not available right now.');
      }
    }
    return gmEpisodePlay(card, d, all.sublist(i), caps);
  }

  static GmVodPlay? _session(PlaybackService p) {
    final c = p.currentChannel;
    return c != null && GmVod.isVod(c) ? GmVod.session : null;
  }

  static Future<Map<String, Object?>?> _nowPlaying(
      VesperToolbox box, Map<String, Object?> args) async {
    final s = _session(box.playback);
    if (s == null) return null;
    final out =
        await box.tool('now_playing')!.run(box, args, VesperCaller.viewer)
          ..remove('ref')
          ..remove('group')
          ..remove('playlist');
    final v = box.playback.controller?.value;
    final ready = v?.isInitialized ?? false;
    final at = ready ? v!.position : s.start;
    final length =
        ready && v!.duration > Duration.zero ? v.duration : s.duration;
    return {
      ...out,
      'title': s.title,
      'kind': s.series ? 'episode' : 'movie',
      s.series ? 'episode' : 'version': s.subtitle,
      if (s.service.isNotEmpty) 'service': s.service,
      if (!ready) ...{'loading': true, 'paused': false},
      'position': gmVodClock(at),
      'position_min': at.inMinutes,
      if (length > Duration.zero) ...{
        'length': gmVodClock(length),
        'length_min': length.inMinutes,
        'ends_at': gmEnds(length - at),
      },
      if (s.following case final next?) 'next_episode': next.subtitle,
    };
  }

  static Future<Map<String, Object?>?> _player(
      VesperToolbox box, String action, Map<String, Object?> args) async {
    final playback = box.playback;
    if (action == 'stop') {
      if (playback.currentChannel == null) {
        return {'done': 'nothing was playing'};
      }
      await GmHome.open(playback);
      return {'done': 'stopped'};
    }
    final s = _session(playback);
    if (s == null) {
      if (action != 'channel_up' && action != 'channel_down') return null;
      _zapping = true;
      try {
        return await box.tool('player')!.run(box, args, VesperCaller.viewer);
      } finally {
        _zapping = false;
      }
    }
    switch (action) {
      case 'seek':
        final c = playback.controller;
        if (c == null || !c.value.isInitialized) {
          throw VesperToolError('It is still loading. Try again shortly.');
        }
        final by = (int.tryParse('${args['seconds']}') ?? -30)
            .clamp(-7200, 7200)
            .toInt();
        var to = c.value.position + Duration(seconds: by);
        final end = c.value.duration - const Duration(seconds: 3);
        if (end > Duration.zero && to > end) to = end;
        if (to < Duration.zero) to = Duration.zero;
        await c.seekTo(to);
        return {'done': 'at ${gmVodClock(to)}'};
      case 'next_episode' || 'channel_up':
        final next = s.following;
        if (next == null) throw VesperToolError('No next episode.');
        await GmVod.playNext(playback, next);
        return _playing(next, 'episode');
      case 'previous_episode' || 'channel_down':
        if (!s.series) throw VesperToolError('No previous episode.');
        final card = GmVodCard({
          'id': s.titleId,
          'kind': 'series',
          'title': s.title,
          'poster': s.poster
        });
        final all = gmEpisodes(await GmVod.title(s.titleId));
        final i = all.indexWhere(
            (e) => e['season'] == s.season && e['episode'] == s.episode);
        if (i < 1) throw VesperToolError('No previous episode.');
        final p = await _episode(card, (all[i - 1]['season'] as num).toInt(),
            (all[i - 1]['episode'] as num).toInt());
        await GmVod.playNext(playback, p);
        return _playing(p, 'episode');
    }
    return null;
  }
}
