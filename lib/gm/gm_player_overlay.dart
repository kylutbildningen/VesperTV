// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: spelarens överlägg för live och catch-up (designens
// Player-skärm, Moonfin GM:s gm_player_overlay som förlaga för beteendet).
//
//   Banner när en kanal startar eller byts (logga, namn och nummer, pågående
//   program, förlopp, tid kvar och sluttid, nästa program).
//   Pil ner: kanalraden längst ned, höger/vänster bläddrar, OK byter kanal.
//   Pil upp: kanalens tablå som stora kort, höger/vänster bläddrar i tiden,
//   OK på pågående = börja om, på sänt = catch-up, på kommande = starttid.
//   Bakåt stänger överlägget steg för steg och lämnar sedan spelaren (då
//   stoppas uppspelningen, se PlayerScreen.dispose).
//
// Bilden är Vespers egen videoruta; uppspelningen går genom PlaybackService.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/channel.dart';
import '../models/epg_program.dart';
import '../services/app_preferences.dart';
import '../services/epg_service.dart';
import '../services/playback_service.dart';
import '../services/playlist_manager.dart';
import '../utils/video_fit.dart';
import '../widgets/player_controls.dart';
import 'gm_data.dart';
import 'gm_ui.dart';

/// GM-överlägget tar hand om live och catch-up; film och serier behåller
/// Vespers egen spelare.
bool gmOwnsPlayer(PlaybackService playback, Channel channel) =>
    channel.isLive || playback.catchup != null;

enum _Mode { none, banner, strip, schedule }

class GmPlayerView extends StatefulWidget {
  const GmPlayerView({super.key, required this.channel});
  final Channel channel;

  @override
  State<GmPlayerView> createState() => _GmPlayerViewState();
}

class _GmPlayerViewState extends State<GmPlayerView> {
  static const _stripPitch = GmChannelCard.width + 20;

  final _focus = FocusNode(debugLabel: 'gm-player');
  final _stripWin = GmRowWindow(_stripPitch, 6);
  late PlaybackService _playback;
  late EpgService _epg;

  var _mode = _Mode.banner;
  Timer? _hide;
  Timer? _tick;
  String? _shownId;
  List<Channel> _channels = const [];
  var _stripIndex = 0;
  List<EpgProgram> _sched = const [];
  var _schedIndex = 0;
  String? _notice;
  Timer? _noticeTimer;

  @override
  void initState() {
    super.initState();
    _playback = context.read<PlaybackService>();
    _epg = context.read<EpgService>();
    _playback.addListener(_onPlayback);
    _epg.guideRowsLoaded.addListener(_onGuide);
    _tick = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted && _mode != _Mode.none) setState(() {});
    });
    _shownId = _live.id;
    _loadChannels();
    _armHide();
  }

  @override
  void dispose() {
    _playback.removeListener(_onPlayback);
    _epg.guideRowsLoaded.removeListener(_onGuide);
    _hide?.cancel();
    _tick?.cancel();
    _noticeTimer?.cancel();
    _stripWin.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Kanalen som visas (vid catch-up: kanalen programmet sändes på).
  Channel get _live => _playback.liveChannel ?? widget.channel;

  bool get _inCatchup => _playback.catchup != null;

  /// Tiden bilden visar: nu, eller starten på det som spelas ur arkivet.
  DateTime get _at => _playback.catchup?.requestStart ?? DateTime.now();

  void _onPlayback() {
    final id = _live.id;
    if (id == _shownId || !mounted) return;
    _shownId = id;
    // Ny kanal: visa bannern (om inget annat är öppet).
    if (_mode == _Mode.none || _mode == _Mode.banner) {
      _mode = _Mode.banner;
      _armHide();
    }
    setState(() {});
  }

  void _onGuide() {
    if (!mounted) return;
    if (_mode == _Mode.schedule) _loadSchedule(keep: true);
    setState(() {});
  }

  void _loadChannels() {
    final zap = _playback.zapList;
    var list = zap != null && zap.isNotEmpty
        ? zap
        : gmChannelsFor(context.read<PlaylistManager>(), _epg, GmSection.hem);
    if (!list.any((c) => c.id == _live.id)) list = [_live, ...list];
    _channels = list;
  }

  void _armHide([int seconds = 6]) {
    _hide?.cancel();
    _hide = Timer(Duration(seconds: seconds), () {
      if (mounted && _mode == _Mode.banner) {
        setState(() => _mode = _Mode.none);
      }
    });
  }

  void _say(String text) {
    _noticeTimer?.cancel();
    setState(() => _notice = text);
    _noticeTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _notice = null);
    });
  }

  void _openStrip() {
    _loadChannels();
    final i = _channels.indexWhere((c) => c.id == _live.id);
    _stripIndex = i < 0 ? 0 : i;
    _stripWin.first = (_stripIndex - 2).clamp(0, 99999);
    _mode = _Mode.strip;
    _stripWin.show(_stripIndex);
  }

  void _loadSchedule({bool keep = false}) {
    final c = _live;
    final now = DateTime.now();
    final from =
        now.subtract(Duration(hours: c.hasCatchup ? c.catchupDays * 24 : 6));
    final list =
        _epg.programsBetween(c.epgId, from, now.add(const Duration(days: 2)));
    final old =
        keep && _schedIndex < _sched.length ? _sched[_schedIndex] : null;
    _sched = list;
    var i = old == null ? -1 : list.indexWhere((p) => p.start == old.start);
    if (i < 0) {
      final at = _at;
      i = list.indexWhere((p) => !p.start.isAfter(at) && p.stop.isAfter(at));
    }
    if (i < 0) i = list.indexWhere((p) => p.stop.isAfter(now));
    _schedIndex = i < 0 ? 0 : i;
  }

  void _openSchedule() {
    _loadSchedule();
    _mode = _Mode.schedule;
  }

  void _zap(Channel c) {
    _mode = _Mode.banner;
    _shownId = c.id;
    _armHide(8);
    unawaited(_playback.play(c));
  }

  void _zapBy(int step) {
    _loadChannels();
    if (_channels.isEmpty) return;
    final i = _channels.indexWhere((c) => c.id == _live.id);
    _zap(_channels[(i + step) % _channels.length]);
  }

  void _pickProgram() {
    if (_sched.isEmpty) return;
    final c = _live;
    final p = _sched[_schedIndex];
    final now = DateTime.now();
    if (p.start.isAfter(now)) {
      _say('${p.title} börjar ${gmDayLabel(p.start, now).toLowerCase()} '
          '${gmClock(p.start)}.');
      return;
    }
    if (!gmCanCatchup(c, p, now)) {
      _say(c.hasCatchup
          ? 'Programmet är äldre än kanalens arkiv (${c.catchupDays} dagar).'
          : '${c.name} har ingen catch-up.');
      return;
    }
    _mode = _Mode.banner;
    _armHide(8);
    unawaited(_playback.playCatchup(c, p.start).then((_) {
      if (mounted) setState(() {});
    }));
  }

  // ---------- Fjärrkontroll ----------

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final k = event.logicalKey;
    final ok = gmIsSelectKey(k);
    final repeat = event is KeyRepeatEvent;
    final left = k == LogicalKeyboardKey.arrowLeft;
    final right = k == LogicalKeyboardKey.arrowRight;
    final up = k == LogicalKeyboardKey.arrowUp;
    final down = k == LogicalKeyboardKey.arrowDown;
    if (k == LogicalKeyboardKey.channelUp || k == LogicalKeyboardKey.pageUp) {
      if (!repeat) _zapBy(1);
    } else if (k == LogicalKeyboardKey.channelDown ||
        k == LogicalKeyboardKey.pageDown) {
      if (!repeat) _zapBy(-1);
    } else if (k == LogicalKeyboardKey.mediaPlayPause ||
        k == LogicalKeyboardKey.mediaPlay ||
        k == LogicalKeyboardKey.mediaPause) {
      if (!repeat) unawaited(_playback.togglePlayPause());
    } else if (!(ok || left || right || up || down)) {
      return KeyEventResult.ignored;
    } else {
      switch (_mode) {
        case _Mode.none:
        case _Mode.banner:
          if (up && !repeat) {
            _openSchedule();
          } else if (down && !repeat) {
            _openStrip();
          } else if (ok && !repeat) {
            if (_inCatchup) unawaited(_playback.togglePlayPause());
            _mode = _Mode.banner;
            _armHide();
          }
        case _Mode.strip:
          if (left && _stripIndex > 0) _stripIndex--;
          if (right && _stripIndex < _channels.length - 1) _stripIndex++;
          _stripWin.show(_stripIndex);
          if (up && !repeat) _openSchedule();
          if (down && !repeat) _mode = _Mode.none;
          if (ok && !repeat && _channels.isNotEmpty) {
            final c = _channels[_stripIndex];
            if (c.id == _live.id && !_inCatchup) {
              _mode = _Mode.banner;
              _armHide();
            } else {
              _zap(c);
            }
          }
        case _Mode.schedule:
          if (left && _schedIndex > 0) _schedIndex--;
          if (right && _schedIndex < _sched.length - 1) _schedIndex++;
          if (down && !repeat) _openStrip();
          if (up && !repeat) _mode = _Mode.none;
          if (ok && !repeat) _pickProgram();
      }
    }
    setState(() {});
    return KeyEventResult.handled;
  }

  // ---------- Utseende ----------

  @override
  Widget build(BuildContext context) {
    // Byggs om när kanalen eller catch-up-läget ändras, inte för varje
    // uppdatering från uppspelningen.
    context.select<PlaybackService, String?>(
        (p) => '${p.liveChannel?.id}|${p.catchup?.requestStart}');
    final fit = context.select<AppPreferences, VideoFit>((p) => p.videoFit);
    final open = _mode == _Mode.strip || _mode == _Mode.schedule;
    return PopScope(
      canPop: !open,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _mode = _Mode.none);
      },
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Focus(
          focusNode: _focus,
          autofocus: true,
          onKeyEvent: _onKey,
          child: Stack(
            children: [
              Positioned.fill(
                child: VideoPlayerPane(
                  key:
                      ValueKey((_playback.currentChannel ?? widget.channel).id),
                  showControls: false,
                  showEpgBar: false,
                  fit: fit,
                  fullScreen: true,
                ),
              ),
              if (_mode != _Mode.none || _notice != null)
                Positioned.fill(
                  child: GmCanvas(
                    color: Colors.transparent,
                    child: Stack(children: [
                      if (_mode != _Mode.none)
                        const Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            height: 520,
                            child: _Shade()),
                      if (_mode == _Mode.banner)
                        Positioned(left: 80, bottom: 60, child: _banner()),
                      if (_mode == _Mode.strip) ..._strip(),
                      if (_mode == _Mode.schedule) ..._schedule(),
                      if (_notice != null)
                        Positioned(
                            left: 0,
                            right: 0,
                            bottom: 340,
                            child: GmNotice(_notice!)),
                    ]),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _banner() {
    final c = _live;
    final now = DateTime.now();
    final at = _at;
    final p =
        _inCatchup ? gmProgramAt(_epg, c, at) : _epg.getCurrentProgram(c.epgId);
    final next = _inCatchup ? null : _epg.getNextProgram(c.epgId);
    return Container(
      width: 1100,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: const Color(0xE60E1C2B),
          borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        SizedBox(
            width: 170,
            height: 100,
            child: GmImage(c.logoUrl,
                fit: BoxFit.contain,
                cacheWidth: 340,
                fallback: Center(
                    child: Text(c.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        style: gmStyle(26, weight: FontWeight.w800))))),
        const SizedBox(width: 26),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Flexible(
                child: Text(
                    '${c.number == null ? '' : '${c.number}  '}${c.name}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style:
                        gmStyle(24, weight: FontWeight.w600, color: gmMuted)),
              ),
              const SizedBox(width: 14),
              if (_inCatchup)
                const GmTag('↺ CATCH-UP',
                    size: 16, color: gmPast, textColor: gmInk, bold: true)
              else if (p != null)
                const GmTag.live(size: 16),
            ]),
            const SizedBox(height: 6),
            Text(p?.title ?? 'Ingen programinformation',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(38, weight: FontWeight.w700, color: gmAccent)),
            const SizedBox(height: 10),
            if (p != null && !_inCatchup) ...[
              GmProgress(gmProgressOf(p.start, p.stop, now), height: 8),
              const SizedBox(height: 10),
              Text(
                  '${gmClock(p.start)} – ${gmClock(p.stop)} · '
                  '${gmLeft(p.stop, now)} · slutar ${gmClock(p.stop)}',
                  style: gmStyle(22, color: gmSoft)),
            ],
            if (p != null && _inCatchup)
              Text(
                  'Sändes ${gmDayLabel(p.start, now).toLowerCase()} '
                  '${gmClock(p.start)} – ${gmClock(p.stop)} · OK pausar',
                  style: gmStyle(22, color: gmSoft)),
            if (next != null) ...[
              const SizedBox(height: 6),
              Text('Nästa: ${gmClock(next.start)} ${next.title}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: gmStyle(22, color: gmDim)),
            ],
          ]),
        ),
        const SizedBox(width: 20),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text('▲ TABLÅ',
              style: gmStyle(19, weight: FontWeight.w700, color: gmDim)),
          const SizedBox(height: 10),
          Text('▼ KANALER',
              style: gmStyle(19, weight: FontWeight.w700, color: gmDim)),
        ]),
      ]),
    );
  }

  List<Widget> _strip() {
    final now = DateTime.now();
    final c = _channels.isEmpty ? null : _channels[_stripIndex];
    final p = c == null ? null : _epg.getCurrentProgram(c.epgId);
    return [
      Positioned(
        left: 80,
        right: 80,
        bottom: 262,
        child: Row(children: [
          Expanded(
            child: Text(
                c == null
                    ? ''
                    : '${c.name}${p == null ? '' : ' · ${p.title} · ${gmLeft(p.stop, now)}'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(28, weight: FontWeight.w600)),
          ),
          Text('▲ TABLÅ   OK: byt kanal',
              style: gmStyle(19, weight: FontWeight.w700, color: gmDim)),
        ]),
      ),
      Positioned(
        left: 60,
        right: 0,
        bottom: 54,
        height: 192,
        child: ListView.builder(
          controller: _stripWin.controller,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(left: 20, right: 40),
          itemCount: _channels.length,
          itemExtent: _stripPitch,
          itemBuilder: (context, i) {
            final ch = _channels[i];
            final cp = _epg.getCurrentProgram(ch.epgId);
            final focused = i == _stripIndex;
            return Align(
              alignment: Alignment.centerLeft,
              child: Transform.scale(
                scale: focused ? 1.06 : 1,
                child: GmChannelCard(
                  name: ch.name,
                  logoUrl: ch.logoUrl,
                  number: ch.number?.toString() ?? '',
                  now: cp?.title ?? ch.name,
                  next: cp == null
                      ? ''
                      : ch.id == _live.id
                          ? 'Visas nu · ${gmLeft(cp.stop, now)}'
                          : gmLeft(cp.stop, now),
                  progress:
                      cp == null ? null : gmProgressOf(cp.start, cp.stop, now),
                  focused: focused,
                ),
              ),
            );
          },
        ),
      ),
    ];
  }

  List<Widget> _schedule() {
    final c = _live;
    final now = DateTime.now();
    if (_sched.isEmpty) {
      return [
        Positioned(
            left: 80,
            bottom: 120,
            child: Text('Ingen tablå för ${c.name}.',
                style: gmStyle(28, weight: FontWeight.w600))),
      ];
    }
    final i = _schedIndex;
    Widget small(int j) => j < 0 || j >= _sched.length
        ? const SizedBox(width: 300)
        : _SchedCard(c, _sched[j], now, big: false);
    return [
      Positioned(
        left: 80,
        right: 80,
        bottom: 316,
        child: Row(children: [
          Expanded(
            child: Text('${c.name} · tablå',
                style: gmStyle(28, weight: FontWeight.w600)),
          ),
          Text('◀ ▶ bläddra   ▼ KANALER',
              style: gmStyle(19, weight: FontWeight.w700, color: gmDim)),
        ]),
      ),
      Positioned(
        left: 80,
        bottom: 60,
        height: 240,
        width: 1840,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.centerLeft,
            maxWidth: 2400,
            child: Row(children: [
              small(i - 1),
              const SizedBox(width: 20),
              _SchedCard(c, _sched[i], now, big: true),
              const SizedBox(width: 20),
              small(i + 1),
              const SizedBox(width: 20),
              small(i + 2),
            ]),
          ),
        ),
      ),
    ];
  }
}

class _Shade extends StatelessWidget {
  const _Shade();

  @override
  Widget build(BuildContext context) => const DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [Color(0xE606101A), Color(0x0006101A)],
          ),
        ),
      );
}

/// Ett program i kanalens tablå: stort (markerat, 1000×240) eller litet (300).
class _SchedCard extends StatelessWidget {
  const _SchedCard(this.channel, this.p, this.now, {required this.big});
  final Channel channel;
  final EpgProgram p;
  final DateTime now;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final past = !p.stop.isAfter(now);
    final live = !past && !p.start.isAfter(now);
    final replay = gmCanCatchup(channel, p, now);
    final badge = live
        ? const GmTag.live(size: 16)
        : past
            ? (replay
                ? const GmTag('↺ CATCH-UP',
                    size: 16, color: gmPast, textColor: gmInk, bold: true)
                : const GmTag('SÄNT', size: 16))
            : const GmTag('SNART', size: 16);
    final time = '${gmDayLabel(p.start, now)} ${gmClock(p.start)} – '
        '${gmClock(p.stop)}';
    final image = GmImage(p.extra?.image,
        cacheWidth: big ? 400 : 300, fallback: GmPlate(p.title));
    if (!big) {
      return Opacity(
        opacity: .8,
        child: Container(
          width: 300,
          height: 240,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
              color: gmPanel, borderRadius: BorderRadius.circular(14)),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            SizedBox(
                height: 130,
                width: 300,
                child: Stack(fit: StackFit.expand, children: [
                  image,
                  Positioned(left: 10, top: 10, child: badge),
                ])),
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(p.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: gmStyle(21, weight: FontWeight.w600)),
                    const SizedBox(height: 4),
                    Text(time,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: gmStyle(18, color: gmMuted)),
                  ]),
            ),
          ]),
        ),
      );
    }
    final hint = live
        ? (replay ? 'OK: börja om' : 'Pågår nu')
        : past
            ? (replay ? 'OK: spela (catch-up)' : 'Ingen catch-up')
            : 'Börjar ${gmClock(p.start)}';
    return Container(
      width: 1000,
      height: 240,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
          color: gmPanel,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: gmText, width: 4)),
      child: Row(children: [
        SizedBox(width: 400, height: 240, child: image),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 16, 22, 14),
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Row(children: [
                badge,
                const SizedBox(width: 10),
                for (final t in gmProgramTags(p).take(2)) ...[
                  GmTag(t, size: 16),
                  const SizedBox(width: 8),
                ],
              ]),
              const SizedBox(height: 8),
              Text(p.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: gmStyle(32, weight: FontWeight.w700, color: gmAccent)),
              const SizedBox(height: 4),
              Text(time, style: gmStyle(21, color: gmMuted)),
              const SizedBox(height: 6),
              Expanded(
                child: Text(p.description ?? '',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: gmStyle(20, color: gmSoft, height: 1.35)),
              ),
              if (live) ...[
                GmProgress(gmProgressOf(p.start, p.stop, now)),
                const SizedBox(height: 8),
              ],
              Text(hint,
                  style: gmStyle(20,
                      weight: FontWeight.w700, color: gmFocusYellow)),
            ]),
          ),
        ),
      ]),
    );
  }
}
