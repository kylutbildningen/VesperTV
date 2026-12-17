// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: spelarens överlägg för live och catch-up (designens
// Player-skärm, Moonfin GM:s gm_player_overlay som förlaga för beteendet).
//
//   Banner när en kanal startar eller byts (logga, namn och nummer, pågående
//   program, förlopp, tid kvar och sluttid, nästa program).
//   Pil ner: kanalraden längst ned, höger/vänster bläddrar, OK byter kanal,
//   håll inne OK = favorit. Pil upp därifrån: gruppraden, sedan tablån.
//   Pil upp: kanalens tablå som stora kort, höger/vänster bläddrar i tiden,
//   OK på pågående = börja om, på sänt = catch-up, på kommande = starttid.
//   OK en gång till på bannern: Info (ström, buffert, källa).
//   Bakåt stänger överlägget steg för steg och lämnar sedan spelaren (då
//   stoppas uppspelningen, se PlayerScreen.dispose).
//
// Bilden är Vespers egen videoruta; uppspelningen går genom PlaybackService.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/gm/gm_l10n.dart';
import '../models/channel.dart';
import '../models/epg_program.dart';
import '../services/app_preferences.dart';
import '../services/epg_service.dart';
import '../services/playback_service.dart';
import '../services/playlist_manager.dart';
import '../services/subtitle_tracks.dart';
import '../utils/video_fit.dart';
import '../widgets/player_controls.dart';
import 'gm_ai.dart';
import 'gm_data.dart';
import 'gm_groups.dart';
import 'gm_region.dart';
import 'gm_tracks.dart';
import 'gm_ui.dart';
import 'gm_vod.dart';
import 'gm_vod_player.dart';

/// GM-överlägget tar hand om live, catch-up och hubbens film och serier;
/// film och serier ur Vespers egna listor behåller Vespers spelare.
bool gmOwnsPlayer(PlaybackService playback, Channel channel) =>
    channel.isLive || playback.catchup != null || GmVod.isVod(channel);

/// GM-vyn för det som spelas: film och serier ur hubben har en egen.
Widget gmPlayerFor(Channel channel) => GmVod.isVod(channel)
    ? GmVodPlayerView(channel: channel)
    : GmPlayerView(channel: channel);

enum _Mode { none, banner, strip, schedule }

class GmPlayerView extends StatefulWidget {
  const GmPlayerView({super.key, required this.channel});
  final Channel channel;

  @override
  State<GmPlayerView> createState() => _GmPlayerViewState();
}

class _GmPlayerViewState extends State<GmPlayerView> {
  final _focus = FocusNode(debugLabel: 'gm-player');
  final _stripWin = GmRowWindow(GmChannelCard.pitch, GmChannelCard.perRow);
  late PlaybackService _playback;
  late EpgService _epg;

  var _mode = _Mode.banner;
  Timer? _hide;
  Timer? _tick;

  // Catch-up: knapprad (-1 = spolstapeln, 0 = Börja om, 1 = Till live) och
  // en spolning som samlas ihop innan den skickas.
  var _btn = -1;
  DateTime? _seekTo;
  Timer? _seekTimer;
  Timer? _second;
  var _seekRepeats = 0;

  // Hubbens catch-up har ingen längd, så spelaren rapporterar läge 0. Läget
  // räknas därför här: begärans starttid plus spelad tid.
  Object? _cuSession;
  var _cuPlayed = Duration.zero;
  DateTime? _cuTick;
  DateTime? _cuAsked;
  String? _shownId;
  List<Channel> _channels = const [];
  var _stripIndex = 0;

  // Gruppraden ovanför kanalremsan.
  List<GmGroup> _groups = const [];
  var _group = GmChannels.recent;
  var _onGroups = false;
  final _hold = GmHoldOk();
  List<EpgProgram> _sched = const [];
  var _schedIndex = 0;
  String? _notice;
  Timer? _noticeTimer;

  // Märkena: spelarens uppgifter om strömmen och hubbens val av källa.
  static const _statsChannel = MethodChannel('vespertv/stats');
  Map<Object?, Object?> _stats = const {};
  Map<String, dynamic> _hub = const {};
  Object? _statsOf;
  var _hubTries = 0;
  final _meter = GmRateMeter();
  double? _rate;
  GmVodCaps _caps = const GmVodCaps({});
  var _info = false;

  @override
  void initState() {
    super.initState();
    GmHome.players++;
    _playback = context.read<PlaybackService>();
    _epg = context.read<EpgService>();
    _playback.addListener(_onPlayback);
    _epg.guideRowsLoaded.addListener(_onGuide);
    _tick = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted && _mode != _Mode.none) setState(() {});
    });
    _second = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!mounted) return;
      _trackCatchup();
      if (_mode == _Mode.banner) {
        if (_inCatchup) setState(() {});
        unawaited(_readStream());
      }
    });
    GmVod.caps().then((c) => _caps = c);
    _shownId = _live.id;
    _loadChannels();
    _armHide();
  }

  @override
  void dispose() {
    GmHome.players--;
    _playback.removeListener(_onPlayback);
    _epg.guideRowsLoaded.removeListener(_onGuide);
    _hold.cancel();
    _hide?.cancel();
    _tick?.cancel();
    _seekTimer?.cancel();
    _second?.cancel();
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

  /// Spelarens uppgifter varje sekund medan bannern syns. Hubben frågas när
  /// en ny ström fått bild: då är källan vald.
  Future<void> _readStream() async {
    final c = _playback.controller;
    if (c == null || !c.value.isInitialized) return;
    // Kanalen räknas med: ett kanalbyte kan återanvända samma spelare.
    final of = (c, _live.id);
    if (of != _statsOf) {
      _statsOf = of;
      _stats = const {};
      _hub = const {};
      _hubTries = 0;
      _rate = null;
    }
    try {
      final route = await GmVod.route();
      final m = await _statsChannel.invokeMapMethod<Object?, Object?>(
          'getStats', {'playerId': SubtitleTracks.playerIdOf(c)});
      if (m == null || !mounted || of != _statsOf) return;
      _rate = _meter.add(m) ?? _rate;
      setState(() => _stats = {...m, 'route': route});
      // Efter 2 s (då har förra kanalen släppt) och sedan var femte.
      if (!_inCatchup && _hubTries++ % 5 == 2) {
        final h = await GmVod.liveInfo();
        if (mounted && of == _statsOf && h.isNotEmpty) {
          setState(() => _hub = h);
        }
      }
    } catch (_) {}
  }

  /// "FHD 50 b/s · RAW" ur hubbens mätning, annars ur bilden som spelas.
  num get _height {
    final h = _hub['height'] as num? ?? 0;
    return h > 0 ? h : _stats['height'] as num? ?? 0;
  }

  String get _quality {
    final h = _height;
    return h >= 1500
        ? '4K'
        : h >= 1000
            ? 'FHD'
            : h >= 700
                ? 'HD'
                : 'SD';
  }

  List<String> get _badges {
    num n(Map m, String k) => m[k] as num? ?? 0;
    final fps = n(_hub, 'fps') > 0
        ? n(_hub, 'fps')
        : n(_stats, 'frameRate') > 0
            ? n(_stats, 'frameRate')
            : n(_stats, 'ptsFps');
    if (_height <= 0) return const [];
    return [
      [
        _quality,
        if (fps > 0) gt('info.fps', {'n': fps.round()}),
        if (_hub['raw'] == true) 'RAW'
      ].join(' '),
      // Upplösningen står redan först.
      ...gmPlayingBadges({..._stats, 'width': 0, 'height': 0}, _caps),
      if (_source.isNotEmpty) _source,
    ];
  }

  String get _source => ((_hub['variant'] as num?) ?? 0) > 0
      ? gt('info.sourceOf', {'n': _hub['variant'], 'total': _hub['variants']})
      : '';

  Widget _infoPanel() => GmInfoPanel([
        (gt('common.channel'), _live.name),
        ...gmInfoRows(_stats, _rate, _caps),
        (
          gt('info.measured'),
          ((_hub['kbps'] as num?) ?? 0) > 0
              ? gt('info.measuredValue', {'rate': gmRate(_hub['kbps'] as num)})
              : ''
        ),
        (
          gt('info.source'),
          [_source, if (_hub['raw'] == true) 'RAW']
              .where((x) => x.isNotEmpty)
              .join(' · ')
        ),
      ]);

  void _onGuide() {
    if (!mounted) return;
    if (_mode == _Mode.schedule) _loadSchedule(keep: true);
    setState(() {});
  }

  void _loadChannels() {
    final zap = _playback.zapList;
    var list = zap != null && zap.isNotEmpty
        ? zap
        : gmChannelsFor(context.read<PlaylistManager>(), _epg, GmSection.hem,
            region: GmRegion.of(_live));
    if (!list.any((c) => c.id == _live.id)) list = [_live, ...list];
    _channels = list;
  }

  void _armHide([int seconds = 6]) {
    _hide?.cancel();
    _hide = Timer(Duration(seconds: seconds), () {
      if (!mounted || _mode != _Mode.banner) return;
      // Inforutan eller pausad catch-up/pågående spolning: står kvar.
      if (_info || (_inCatchup && (!_playing || _seekTo != null))) {
        _armHide();
        return;
      }
      setState(() {
        _mode = _Mode.none;
        _btn = -1;
      });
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
    _info = false;
    _onGroups = false;
    _loadChannels();
    final all = context.read<PlaylistManager>().visibleChannels(category: 'tv');
    _groups = GmChannels.row(all, region: GmRegion.of(_live));
    if (_groups.isNotEmpty) {
      // Den senast valda gruppen om kanalen finns där, annars kanalens egen.
      bool holds(String id) =>
          GmChannels.channelsIn(all, id).any((c) => c.id == _live.id);
      final own = GmChannels.groupOf(_live);
      _group = GmChannels.group(_groups);
      if (!holds(_group) && _groups.any((g) => g.id == own)) _group = own;
      _channels = GmChannels.channelsIn(all, _group);
    }
    _mode = _Mode.strip;
    _stripAt();
  }

  /// Markerar kanalen som visas, annars den första.
  void _stripAt() {
    final i = _channels.indexWhere((c) => c.id == _live.id);
    _stripIndex = i < 0 ? 0 : i;
    _stripWin.first = (_stripIndex - 2).clamp(0, 99999);
    _stripWin.show(_stripIndex);
  }

  void _stepGroup(int by) {
    final to = GmChannels.step(_groups, _group, by);
    if (to == null) return;
    GmChannels.select(to);
    _group = to;
    _channels = GmChannels.channelsIn(
        context.read<PlaylistManager>().visibleChannels(category: 'tv'), to);
    _stripAt();
  }

  /// Håll inne OK: lägg till eller ta bort favoriten.
  Future<void> _favorite(Channel c) async {
    final text = await GmChannels.toggle(c);
    if (mounted) _say(text);
  }

  void _stripOk(Channel c, List<Channel> list) {
    setState(() {
      if (c.id == _live.id && !_inCatchup) {
        _mode = _Mode.banner;
        _armHide();
      } else {
        _playback.zapList = list;
        _zap(c);
      }
    });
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
    _info = false;
    _loadSchedule();
    _mode = _Mode.schedule;
  }

  void _zap(Channel c) {
    _info = false;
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
      _say(gmStartsText(p.title, p.start, now));
      return;
    }
    if (!gmCanCatchup(c, p, now)) {
      _say(c.hasCatchup
          ? gtn('catchup.tooOld', c.catchupDays)
          : gt('catchup.noneFor', {'channel': c.name}));
      return;
    }
    _mode = _Mode.banner;
    _armHide(8);
    unawaited(_playback.playCatchup(c, p.start).then((_) {
      if (mounted) setState(() {});
    }));
  }

  // ---------- Catch-up ----------

  bool get _playing => _playback.controller?.value.isPlaying ?? false;

  /// Ny begäran på väg in (ingen bild än, eller buffrar).
  bool get _loading {
    final v = _playback.controller?.value;
    return v == null || !v.isInitialized || v.isBuffering;
  }

  /// Räknar spelad tid i den pågående begäran och fortsätter (eller går till
  /// live) när begäran är slut: den innehåller bara det som sänts när den
  /// ställdes.
  void _trackCatchup() {
    final s = _playback.catchup;
    final now = DateTime.now();
    if (s == null) {
      _cuSession = null;
      return;
    }
    if (!identical(s, _cuSession)) {
      _cuSession = s;
      _cuPlayed = Duration.zero;
      _cuAsked = now;
      _cuTick = now;
      return;
    }
    final v = _playback.controller?.value;
    final last = _cuTick ?? now;
    _cuTick = now;
    if (v != null && v.isInitialized && v.isPlaying && !v.isBuffering) {
      _cuPlayed += now.difference(last);
    }
    final asked = _cuAsked;
    if (_seekTo == null &&
        asked != null &&
        !_playhead.isBefore(asked.subtract(const Duration(seconds: 5)))) {
      if (now.difference(_playhead) < const Duration(seconds: 90)) {
        _toLive();
      } else {
        // Läget läses innan räknaren nollställs (annars börjar nästa
        // begäran om från samma minut).
        final from = _playhead;
        _cuSession = null;
        unawaited(_playback.playCatchup(s.live, from, toProgrammeEnd: false));
      }
    }
  }

  /// Tiden i sändningen som visas nu.
  DateTime get _playhead {
    final s = _playback.catchup;
    if (s == null) return DateTime.now();
    return s.requestStart
        .add(identical(s, _cuSession) ? _cuPlayed : Duration.zero)
        .toLocal();
  }

  void _catchupKey(
      bool left, bool right, bool up, bool down, bool ok, bool repeat) {
    _mode = _Mode.banner;
    _armHide();
    if (left || right) {
      if (_btn >= 0) {
        if (!repeat) _btn = (_btn + (right ? 1 : -1)).clamp(0, 2);
        return;
      }
      // Håll inne: 30 s, sedan 1 min, sedan 5 min per steg.
      _seekRepeats = repeat ? _seekRepeats + 1 : 0;
      final step = _seekRepeats < 6
          ? 30
          : _seekRepeats < 16
              ? 60
              : 300;
      final now = DateTime.now();
      final oldest = now.subtract(Duration(days: _live.catchupDays));
      var t =
          (_seekTo ?? _playhead).add(Duration(seconds: right ? step : -step));
      if (t.isBefore(oldest)) t = oldest;
      if (t.isAfter(now)) t = now;
      _seekTo = t;
      _seekTimer?.cancel();
      _seekTimer = Timer(const Duration(milliseconds: 700), _commitSeek);
    } else if (repeat) {
      return;
    } else if (ok) {
      if (_btn == 0) {
        _startOver();
      } else if (_btn == 1) {
        _toLive();
      } else if (_btn == 2) {
        _info = !_info;
      } else {
        unawaited(_playback.togglePlayPause().then((_) {
          if (mounted) setState(() {});
        }));
      }
    } else if (down) {
      if (_btn < 0) {
        _btn = 0;
      } else {
        _btn = -1;
        _openStrip();
      }
    } else if (up) {
      if (_btn >= 0) {
        _btn = -1;
      } else {
        _openSchedule();
      }
    }
  }

  /// Skickar den samlade spolningen. Bortom live = kanalens livesändning.
  void _commitSeek() {
    final t = _seekTo;
    final s = _playback.catchup;
    if (t == null || s == null || !mounted) return;
    if (DateTime.now().difference(t) < const Duration(seconds: 90)) {
      _toLive();
      return;
    }
    // Leverantörens arkiv börjar på hel minut: spolningen landar på närmaste
    // minut, och alltid minst en minut åt det håll man spolade.
    final here = _playhead;
    var at = DateTime(
        t.year, t.month, t.day, t.hour, t.minute + (t.second >= 30 ? 1 : 0));
    final hereMin =
        DateTime(here.year, here.month, here.day, here.hour, here.minute);
    if (t.isAfter(here) && !at.isAfter(here)) {
      at = hereMin.add(const Duration(minutes: 1));
    } else if (t.isBefore(here) && !at.isBefore(hereMin)) {
      at = hereMin.subtract(Duration(minutes: here.second < 20 ? 1 : 0));
    }
    if (DateTime.now().difference(at) < const Duration(seconds: 90)) {
      _toLive();
      return;
    }
    final done = _playback.playCatchup(s.live, at, toProgrammeEnd: false);
    unawaited(done.whenComplete(() {
      if (!mounted) return;
      setState(() => _seekTo = null);
    }));
  }

  void _toLive() {
    _seekTo = null;
    _btn = -1;
    _armHide(8);
    unawaited(_playback.backToLive());
  }

  void _startOver() {
    final p = gmProgramAt(_epg, _live, _seekTo ?? _playhead);
    if (p == null) {
      _say(gt('player.noStart'));
      return;
    }
    _seekTo = null;
    _btn = -1;
    unawaited(_playback.playCatchup(_live, p.start, toProgrammeEnd: false));
  }

  // ---------- Fjärrkontroll ----------

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) {
      _hold.up(event);
      return KeyEventResult.ignored;
    }
    final k = event.logicalKey;
    final ok = gmIsSelectKey(k);
    if (!ok) _hold.cancel();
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
          if (_inCatchup) {
            _catchupKey(left, right, up, down, ok, repeat);
          } else if (up && !repeat) {
            _openSchedule();
          } else if (down && !repeat) {
            _openStrip();
          } else if (ok && !repeat) {
            _info = _mode == _Mode.banner && !_info;
            _mode = _Mode.banner;
            _armHide();
          }
        case _Mode.strip when _onGroups:
          if (left) _stepGroup(-1);
          if (right) _stepGroup(1);
          if (up && !repeat) _openSchedule();
          if ((down || ok) && !repeat && _channels.isNotEmpty) {
            _onGroups = false;
          }
        case _Mode.strip:
          if (left && _stripIndex > 0) _stripIndex--;
          if (right && _stripIndex < _channels.length - 1) _stripIndex++;
          _stripWin.show(_stripIndex);
          if (up && !repeat) {
            if (_groups.isEmpty) {
              _openSchedule();
            } else {
              _onGroups = true;
            }
          }
          if (down && !repeat) _mode = _Mode.none;
          if (ok && !repeat && _channels.isNotEmpty) {
            final c = _channels[_stripIndex], list = _channels;
            if (_groups.isEmpty) {
              _stripOk(c, list);
            } else {
              _hold.down(() => _stripOk(c, list), () => _favorite(c));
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
      canPop: !open && !_info,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        setState(() {
          if (_info) {
            _info = false;
            _armHide();
          } else {
            _mode = _Mode.none;
          }
        });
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
                    banner: false,
                    color: Colors.transparent,
                    child: Stack(children: [
                      if (_mode == _Mode.strip ||
                          _mode == _Mode.schedule ||
                          (_mode == _Mode.banner && _inCatchup))
                        const Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            height: 520,
                            child: _Shade()),
                      if (_mode == _Mode.banner && _inCatchup)
                        Positioned(
                            left: 80,
                            right: 80,
                            bottom: 60,
                            child: _seekPanel()),
                      if (_mode == _Mode.banner && !_inCatchup)
                        Positioned(right: 60, top: 184, child: _banner()),
                      if (_mode == _Mode.banner && _info)
                        Positioned(
                            right: _inCatchup ? 80 : 60,
                            top: _inCatchup ? 300 : 470,
                            child: _infoPanel()),
                      if (_mode == _Mode.strip) ..._strip(),
                      if (_mode == _Mode.schedule) ..._schedule(),
                      if (_notice != null)
                        Positioned(
                            left: 0,
                            right: 0,
                            bottom: _mode == _Mode.strip ? 400 : 340,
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
      width: 864,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
          color: const Color(0xE60E1C2B),
          borderRadius: BorderRadius.circular(16)),
      child: Row(children: [
        SizedBox(
            width: 180,
            child: GmLogo(c.logoUrl, name: c.name, height: 92, size: 24)),
        const SizedBox(width: 22),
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
            Text(p?.title ?? gt('epg.noInfo'),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(34, weight: FontWeight.w700, color: gmAccent)),
            const SizedBox(height: 10),
            if (p != null && !_inCatchup) ...[
              GmProgress(gmProgressOf(p.start, p.stop, now), height: 8),
              const SizedBox(height: 10),
              Text(
                  '${gmClock(p.start)} – ${gmClock(p.stop)} · '
                  '${gmLeft(p.stop, now)} · '
                  '${gt('time.ends', {'time': gmClock(p.stop)})}',
                  style: gmStyle(22, color: gmSoft)),
            ],
            if (p != null && _inCatchup)
              Text(
                  gt('player.airedOk', {
                    'day': gmDayInText(p.start, now),
                    'from': gmClock(p.start),
                    'to': gmClock(p.stop)
                  }),
                  style: gmStyle(22, color: gmSoft)),
            if (next != null) ...[
              const SizedBox(height: 6),
              Text(
                  gt('player.next',
                      {'time': gmClock(next.start), 'title': next.title}),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: gmStyle(22, color: gmDim)),
            ],
            if (_height > 0) ...[
              const SizedBox(height: 12),
              // En rad; resten står i Info.
              GmBadges([gmShortBadge(_quality, _stats, _caps)], size: 16),
            ],
          ]),
        ),
        const SizedBox(width: 20),
        Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
          Text(gt('player.upGuide'),
              style: gmStyle(19, weight: FontWeight.w700, color: gmDim)),
          const SizedBox(height: 10),
          Text(gt('player.downChannels'),
              style: gmStyle(19, weight: FontWeight.w700, color: gmDim)),
          const SizedBox(height: 10),
          Text(gt('player.okInfo'),
              style: gmStyle(19, weight: FontWeight.w700, color: gmDim)),
        ]),
      ]),
    );
  }

  /// Catch-up: spolstapel med programmets start och slut, läget nu, hur
  /// långt efter live man ligger, och knapparna Börja om / Till live.
  Widget _seekPanel() {
    final c = _live;
    final now = DateTime.now();
    final at = _seekTo ?? _playhead;
    final p = gmProgramAt(_epg, c, at);
    final start = p?.start ?? at.subtract(const Duration(minutes: 30));
    final stop = p?.stop ?? at.add(const Duration(minutes: 30));
    final behind = now.difference(at);
    final lag = behind.inMinutes >= 60
        ? '−${gmMinutes(behind.inMinutes)}'
        : behind.inMinutes >= 1
            ? '−${gmMinutes(behind.inMinutes)}'
            : '−${behind.inSeconds} s';
    final frac = gmProgressOf(start, stop, at);
    // Var live ligger på stapeln (om programmet pågår än).
    final liveFrac = now.isBefore(stop) ? gmProgressOf(start, stop, now) : 1.0;
    Widget button(int i, String text) => Container(
          margin: const EdgeInsets.only(right: 14),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          decoration: BoxDecoration(
              color: _btn == i ? gmFocusYellow : gmChip,
              borderRadius: BorderRadius.circular(24)),
          child: Text(text,
              style: gmStyle(22,
                  weight: FontWeight.w600, color: _btn == i ? gmInk : gmText)),
        );
    return Container(
      padding: const EdgeInsets.fromLTRB(26, 20, 26, 20),
      decoration: BoxDecoration(
          color: const Color(0xE60E1C2B),
          borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          SizedBox(
              width: 150,
              child: GmLogo(c.logoUrl, name: c.name, height: 56, size: 20)),
          const SizedBox(width: 20),
          Expanded(
            child: Text(p?.title ?? c.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(34, weight: FontWeight.w700, color: gmAccent)),
          ),
          const SizedBox(width: 16),
          const GmTag('↺ CATCH-UP',
              size: 17, color: gmPast, textColor: gmInk, bold: true),
          const SizedBox(width: 12),
          GmTag(
              _seekTo != null
                  ? gt('player.seeking')
                  : _playing
                      ? gt('player.playing')
                      : _loading
                          ? gt('player.loading')
                          : gt('player.paused'),
              size: 17),
          const SizedBox(width: 12),
          Text(
              p == null
                  ? gt('player.behindLive', {'lag': lag})
                  : gt('time.leftEnds', {
                      'left': gmVodDuration(stop.difference(at).inSeconds),
                      'time': gmEnds(stop.difference(at), now: now)
                    }),
              style:
                  gmStyle(24, weight: FontWeight.w700, color: gmFocusYellow)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Expanded(child: GmBadges(_badges)),
          Text(gt('player.behindLive', {'lag': lag}),
              style: gmStyle(20, color: gmMuted)),
        ]),
        const SizedBox(height: 12),
        Row(children: [
          Text(gmClock(start), style: gmStyle(22, color: gmSoft)),
          const SizedBox(width: 16),
          Expanded(
            child: LayoutBuilder(builder: (context, box) {
              final w = box.maxWidth;
              return SizedBox(
                height: 30,
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                      left: 0,
                      right: 0,
                      top: 11,
                      child: GmProgress(liveFrac,
                          height: 8,
                          color: const Color(0x66FFFFFF),
                          track: const Color(0x2EFFFFFF))),
                  Positioned(
                      left: 0,
                      width: w * frac,
                      top: 11,
                      child: const GmProgress(1, height: 8)),
                  Positioned(
                    left: (w * frac - 11).clamp(0.0, w - 22),
                    top: 4,
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                          color: _btn < 0 ? gmFocusYellow : gmText,
                          shape: BoxShape.circle),
                    ),
                  ),
                ]),
              );
            }),
          ),
          const SizedBox(width: 16),
          Text(gmClock(stop), style: gmStyle(22, color: gmSoft)),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          button(0, gt('play.startOver')),
          // Catch-up ligger alltid efter live; knappen finns bara här.
          if (behind > const Duration(seconds: 90))
            button(1, gt('player.toLive')),
          button(2, gt('player.info')),
          Expanded(
            child: Text(
                '${gmDayLabel(at, now)} ${gmClock(at)}   '
                '${gt('player.catchupHint')}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: gmStyle(19, weight: FontWeight.w600, color: gmDim)),
          ),
        ]),
      ]),
    );
  }

  List<Widget> _strip() {
    final now = DateTime.now();
    final c = _channels.isEmpty ? null : _channels[_stripIndex];
    final p = c == null ? null : _epg.getCurrentProgram(c.epgId);
    return [
      if (_groups.isNotEmpty)
        Positioned(
          left: 80,
          right: 40,
          bottom: 326,
          child: GmGroupRow(
              row: _groups,
              selected: _group,
              focused: _onGroups,
              onTap: (id) => setState(() => _stepGroup(
                  _groups.indexWhere((g) => g.id == id) -
                      _groups.indexWhere((g) => g.id == _group)))),
        ),
      Positioned(
        left: 80,
        right: 80,
        bottom: 266,
        child: Row(children: [
          Expanded(
            child: Text(
                c == null
                    ? _group == GmChannels.recent
                        ? gt('group.recentNone')
                        : ''
                    : '${c.name}${p == null ? '' : ' · ${p.title} · ${gmLeft(p.stop, now)}'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(28, weight: FontWeight.w600)),
          ),
          Text(_groups.isEmpty ? '' : gt('player.stripHint'),
              style: gmStyle(19, weight: FontWeight.w700, color: gmDim)),
        ]),
      ),
      Positioned(
        left: 60,
        right: 0,
        bottom: 54,
        height: 196,
        child: ListView.builder(
          controller: _stripWin.controller,
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(left: 20, right: 40),
          itemCount: _channels.length,
          itemExtent: GmChannelCard.pitch,
          itemBuilder: (context, i) {
            final ch = _channels[i];
            final focused = !_onGroups && i == _stripIndex;
            return Align(
              alignment: Alignment.centerLeft,
              child: Transform.scale(
                scale: focused ? 1.06 : 1,
                child: GmChannelCard(
                    channel: ch,
                    program: _epg.getCurrentProgram(ch.epgId),
                    next: _epg.getNextProgram(ch.epgId),
                    now: now,
                    focused: focused,
                    favorite: GmChannels.enabled && GmChannels.isFavorite(ch),
                    playing: ch.id == _live.id),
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
            child: Text(gt('epg.noneFor', {'channel': c.name}),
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
            child: Text(gt('player.scheduleOf', {'channel': c.name}),
                style: gmStyle(28, weight: FontWeight.w600)),
          ),
          Text(gt('player.scheduleHint'),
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
                : GmTag(gt('tag.aired'), size: 16))
            : GmTag(gt('tag.soon'), size: 16);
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
        ? (replay ? gt('player.okStartOver') : gt('row.onNow'))
        : past
            ? (replay ? gt('player.okCatchup') : gt('catchup.none'))
            : gt('time.starts', {'time': gmClock(p.start)});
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
