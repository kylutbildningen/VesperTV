// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: spelarens överlägg för film och serier.
//
//   Spolstapel med tid och längd: höger/vänster spolar 10 s, håll inne för
//   att accelerera (10 s, 30 s, 1 min per steg). OK pausar. Pil ner: Ljud,
//   Undertext, Börja om och Info. VOD-strömmen har längd och spolas direkt i
//   spelaren (Range mot hubben), till skillnad från catch-up.
//   Positionen sparas i hubben var 15:e sekund och vid Bakåt; hubben markerar
//   titeln som sedd vid 90 %. När ett avsnitt är slut startar nästa efter en
//   nedräkning på 10 sekunder som går att avbryta.
//   Längd och sluttid visas direkt ur hubbens uppgifter, spåren väljs efter
//   profilens språk (gm_tracks.dart) och märkena visar det som faktiskt spelas.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:video_player_hdr/video_player_hdr.dart';

import '../l10n/gm/gm_l10n.dart';
import '../models/channel.dart';
import '../services/app_preferences.dart';
import '../services/playback_service.dart';
import '../services/subtitle_tracks.dart';
import '../utils/video_fit.dart';
import '../widgets/player_controls.dart';
import '../widgets/subtitle_overlay.dart';
import 'gm_ai.dart';
import 'gm_profiles.dart';
import 'gm_quality.dart';
import 'gm_tracks.dart';
import 'gm_ui.dart';
import 'gm_vod.dart';

enum _Mode { hidden, bar, audio, subs, quality, info, next, ask }

class GmVodPlayerView extends StatefulWidget {
  const GmVodPlayerView({super.key, required this.channel});
  final Channel channel;

  @override
  State<GmVodPlayerView> createState() => _GmVodPlayerViewState();
}

class _GmVodPlayerViewState extends State<GmVodPlayerView> {
  final _focus = FocusNode(debugLabel: 'gm-vod-player');
  late PlaybackService _playback;
  VideoPlayerHdrController? _c;
  GmVodPlay? _session;

  var _mode = _Mode.bar;
  var _btn = -1;
  Timer? _hide;
  Timer? _second;
  var _sinceSave = 0;

  Duration? _seekTo;
  Timer? _seekTimer;
  var _repeats = 0;
  var _started = false;
  var _ended = false;
  var _count = 10;
  Timer? _countdown;

  List<VideoAudioTrack> _audio = const [];
  List<SubtitleTrack> _subs = const [];

  /// Tittarens val av undertext (grupp, spår), null = av. Spelarens egen lista
  /// hinner inte alltid visa valet direkt efter bytet.
  (int, int)? _subPick;
  var _subPicked = false;

  /// Vald i menyn: då byter en text som kommer senare inte ut valet.
  var _subByHand = false;

  /// Texten hubben hämtat för det som spelas (filen saknade språket).
  ({String lang, String text})? _fetched;

  bool _subOn(SubtitleTrack t) =>
      _subPicked ? (t.group, t.track) == _subPick : t.selected;
  var _menuIndex = 0;
  String? _notice;
  Timer? _noticeTimer;
  var _last = Duration.zero;
  var _lastDur = Duration.zero;

  /// Spelarens egna uppgifter om strömmen, lästa när överlägget visas.
  static const _statsChannel = MethodChannel('vespertv/stats');
  Map<Object?, Object?> _stats = const {};
  final _meter = GmRateMeter();
  double? _rate;
  GmVodCaps _caps = const GmVodCaps({});

  /// Följer buffringen: efter flera avbrott frågar spelaren om en lägre
  /// version, en gång per uppspelning.
  var _watch = GmStallWatch();
  var _asked = false;
  Map<String, dynamic>? _offer;
  Timer? _askTimer;
  Timer? _gmTimer;
  var _switching = false;

  @override
  void initState() {
    super.initState();
    GmHome.players++;
    _playback = context.read<PlaybackService>();
    _playback.addListener(_attach);
    _attach();
    GmVod.caps().then((c) => _caps = c);
    _second = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _armHide();
  }

  @override
  void dispose() {
    GmHome.players--;
    _save();
    _playback.removeListener(_attach);
    _c?.removeListener(_onValue);
    _hide?.cancel();
    _second?.cancel();
    _seekTimer?.cancel();
    _countdown?.cancel();
    _noticeTimer?.cancel();
    _askTimer?.cancel();
    _gmTimer?.cancel();
    _focus.dispose();
    super.dispose();
  }

  void _attach() {
    final c = _playback.controller;
    final s = GmVod.session;
    if (!identical(s, _session)) {
      // Bytt utifrån (AI-verktyget): avsnittet som lämnas sparas.
      if (_session != null && !_ended) _save();
      _session = s;
      _watch = GmStallWatch(needKbps: (s?.kbps ?? 0).toDouble());
      // GM spelas direkt: startar den inte i tid tar leverantörens över.
      _gmTimer?.cancel();
      if (s != null && s.gm) {
        _gmTimer = Timer(gmFallbackAfter, () => _gmFallback(s, late: true));
      }
      if (s?.prepare != null) unawaited(s!.prepare!().catchError((_) {}));
      _asked = false;
      _offer = null;
      _started = false;
      _starting = true;
      _ended = false;
      _last = Duration.zero;
      _lastDur = Duration.zero;
    }
    if (identical(c, _c)) return;
    _stats = const {};
    _rate = null;
    _audio = const [];
    _subs = const [];
    _c?.removeListener(_onValue);
    _c = c;
    _subPicked = false;
    _subByHand = false;
    _fetched = null;
    c?.addListener(_onValue);
    _onValue();
  }

  VideoPlayerHdrValue? get _v => _c?.value;
  bool get _ready => _v?.isInitialized ?? false;

  /// Längden: filens egen när spelaren läst den, tills dess hubbens.
  Duration get _dur => _ready && _v!.duration > Duration.zero
      ? _v!.duration
      : _session?.duration ?? Duration.zero;

  /// Läget: startläget tills spelaren hunnit dit.
  Duration get _pos =>
      _ready && !_starting ? _v!.position : _session?.start ?? Duration.zero;
  var _starting = true;
  var _wasPlaying = false;
  bool get _playing => _v?.isPlaying ?? false;

  /// Spelaren öppnar filen på startläget (X-VesperTV-Start), på den hela
  /// bildrutan närmast före. Spolar bara om den ändå står någon annanstans.
  Future<void> _toStart(VideoPlayerHdrController c, Duration start) async {
    final at = await c.position;
    if (at == null || (at - start).abs() > const Duration(seconds: 30)) {
      await c.seekTo(start);
    }
  }

  /// GM-versionen [s] startade inte eller gav fel: samma film eller avsnitt
  /// i leverantörens version, utan felruta.
  Future<void> _gmFallback(GmVodPlay s, {bool late = false}) async {
    if (!mounted || !identical(s, _session) || _switching) return;
    if (late && _ready) return;
    final at = _ready && !_starting ? _v!.position : s.start;
    final other = gmFallback(s, _caps, at);
    debugPrint('GM VOD: GM-versionen spelar inte (${late ? 'sen' : 'fel'}), '
        '${other == null ? 'ingen annan version' : 'leverantörens i stället'}');
    if (other == null) {
      // Bara GM som källa och strömmen gav fel: kort besked, ingen felruta.
      if (!late) {
        _gmTimer?.cancel();
        _say(gt('vod.unavailable'));
        Timer(const Duration(milliseconds: 2500), () {
          if (mounted && identical(s, _session)) {
            Navigator.of(context).maybePop();
          }
        });
      }
      return;
    }
    _gmTimer?.cancel();
    _switching = true;
    try {
      await GmVod.playNext(_playback, other);
      _attach();
    } catch (_) {
    } finally {
      _switching = false;
    }
  }

  void _onValue() {
    final v = _v;
    final s = _session;
    if (v != null && s != null && s.gm && v.hasError) {
      unawaited(_gmFallback(s));
      return;
    }
    if (v == null || s == null || !v.isInitialized) return;
    _gmTimer?.cancel();
    if (!_started) {
      _started = true;
      if (s.start > const Duration(seconds: 5) &&
          s.start < v.duration - const Duration(seconds: 20)) {
        final c = _c!;
        unawaited(
          _toStart(c, s.start).whenComplete(() {
            if (identical(c, _c)) _starting = false;
          }),
        );
      } else {
        _starting = false;
      }
      unawaited(_loadTracks());
    }
    // Paus utifrån (AI-verktyget) syns och sparas som med fjärrkontrollen.
    if (_wasPlaying && !v.isPlaying && !_starting && !_ended && mounted) {
      _save();
      if (_mode == _Mode.hidden) {
        scheduleMicrotask(() {
          if (mounted && !_playing && _mode == _Mode.hidden) {
            setState(() => _mode = _Mode.bar);
            _armHide();
          }
        });
      }
    }
    _wasPlaying = v.isPlaying;
    if (!_starting && v.duration > const Duration(seconds: 30)) {
      _last = v.position;
      _lastDur = v.duration;
      final left = v.duration - v.position;
      if (!_ended && (v.isCompleted || left < const Duration(seconds: 1))) {
        _ended = true;
        _finish();
      }
    }
  }

  void _tick() {
    if (!mounted) return;
    if (_mode != _Mode.hidden) {
      setState(() {});
      unawaited(_readStats());
    } else if (_ready && _sinceSave.isEven) {
      // Dold meny: buffringen följs ändå, varannan sekund.
      unawaited(_readStats());
    }
    if (_playing && ++_sinceSave >= 15) {
      _save();
    } else if (!_playing) {
      _sinceSave++;
    }
  }

  /// Versionerna att byta till: de boxen kan spela.
  List<Map<String, dynamic>> get _options => [
    for (final v in _session?.versions ?? const <Map<String, dynamic>>[])
      if (_caps.plays(v) || '${v['id']}' == _session?.id) v,
  ];

  bool get _canSwitch => _options.length > 1 && _session?.switchTo != null;

  /// Uppspelningen har buffrat flera gånger: Auto sänks på enheten om det
  /// var 4K, och finns en lägre version frågar spelaren om den.
  void _trouble() {
    final s = _session;
    if (_asked || s == null || _switching) return;
    _asked = true;
    final now = gmResRank(s.res);
    if (now >= gmResRank('4K')) unawaited(GmQuality.lower());
    final lower = [
      for (final v in _options)
        if (gmResRank(gmVersionRes(v)) < now) v,
    ];
    final v = lower.isEmpty ? null : GmVod.best(lower, _caps);
    debugPrint(
      'GM VOD: buffrar (${_watch.stalls} avbrott, trög start '
      '${_watch.slowStart}), ${s.res} -> ${v == null ? 'inget lägre' : gmVersionRes(v)}',
    );
    if (v == null || s.switchTo == null) return;
    if (_mode != _Mode.hidden && _mode != _Mode.bar) return;
    setState(() {
      _offer = v;
      _mode = _Mode.ask;
      _btn = 0;
    });
    _askTimer?.cancel();
    _askTimer = Timer(const Duration(seconds: 20), () {
      if (mounted && _mode == _Mode.ask) {
        setState(() {
          _mode = _Mode.hidden;
          _btn = -1;
        });
      }
    });
  }

  /// Byter version utan att börja om: samma film eller avsnitt öppnas i
  /// versionen [v] på läget man var på.
  Future<void> _switch(Map<String, dynamic> v) async {
    final s = _session;
    if (s == null || s.switchTo == null || _switching) return;
    if ('${v['id']}' == s.id) return;
    final at = _seekTo ?? (_ready && !_starting ? _v!.position : _last);
    _save();
    _switching = true;
    setState(() {
      _mode = _Mode.bar;
      _btn = -1;
    });
    try {
      // För en serie gäller valet alla avsnitt, tills man ändrar det.
      if (s.series) {
        unawaited(GmVod.chooseTrack(s.titleId, 'version', gmVersionKey(v)));
      }
      await GmVod.playNext(_playback, s.switchTo!(v, at));
      _attach();
      _asked = true;
    } catch (_) {
      if (mounted) _say(gt('quality.switchFailed'));
    } finally {
      _switching = false;
    }
    _armHide();
  }

  Future<void> _readStats() async {
    final c = _c;
    if (c == null || !_ready) return;
    try {
      final route = await GmVod.route();
      final m = await _statsChannel.invokeMapMethod<Object?, Object?>(
        'getStats',
        {'playerId': SubtitleTracks.playerIdOf(c)},
      );
      if (m == null || !mounted || !identical(c, _c)) return;
      _rate = _meter.add(m) ?? _rate;
      final v = _v;
      if (v != null && !_starting && !_ended && m['nowMs'] is num) {
        _watch.add(
          nowMs: m['nowMs']! as num,
          bytes: (m['bytes'] as num?) ?? 0,
          bufferedMs: (m['bufferedMs'] as num?) ?? 0,
          rebuffers: (m['rebuffers'] as num?) ?? 0,
          positionMs: v.position.inMilliseconds,
        );
        if (_watch.troubled) _trouble();
      }
      if (_mode == _Mode.hidden) {
        _stats = {...m, 'route': route};
      } else {
        setState(() => _stats = {...m, 'route': route});
      }
    } catch (_) {}
  }

  void _save({bool? watched}) {
    final s = _session;
    _sinceSave = 0;
    if (s == null || _lastDur < const Duration(seconds: 30)) return;
    unawaited(
      GmVod.savePosition(
        s,
        _last,
        _lastDur,
        watched: watched,
        width: (_stats['width'] as num?)?.toInt() ?? 0,
        height: (_stats['height'] as num?)?.toInt() ?? 0,
        audio: s.gm
            ? [
                for (final t in _audio)
                  if ((t.language ?? '').isNotEmpty) t.language!,
              ]
            : const [],
      ),
    );
  }

  /// Filmen eller avsnittet är slut: nästa avsnitt efter nedräkning.
  void _finish() {
    _last = _lastDur;
    _save(watched: true);
    final next = _session?.following;
    if (next == null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).maybePop();
      });
      return;
    }
    _countdown?.cancel();
    setState(() {
      _mode = _Mode.next;
      _count = 10;
      _btn = 0;
    });
    _countdown = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      setState(() => _count--);
      if (_count <= 0) {
        t.cancel();
        _playNext();
      }
    });
  }

  Future<void> _playNext() async {
    _countdown?.cancel();
    // Nästa avsnitts källa kan fortfarande slås upp (hoppar man tidigt).
    final s = _session;
    await s?.prepare
        ?.call()
        .timeout(const Duration(seconds: 20), onTimeout: () {})
        .catchError((_) {});
    if (!mounted || !identical(s, _session)) return;
    final next = s?.following;
    if (next == null) return _say(gt('vod.unavailable'));
    setState(() {
      _mode = _Mode.bar;
      _btn = -1;
    });
    await GmVod.playNext(_playback, next);
    _attach();
    _armHide();
  }

  Future<void> _readTracks(VideoPlayerHdrController c) async {
    try {
      final audio = c.isAudioTrackSupportAvailable()
          ? await c.getAudioTracks()
          : const <VideoAudioTrack>[];
      final subs = await SubtitleTracks.list(SubtitleTracks.playerIdOf(c));
      if (!mounted || !identical(c, _c)) return;
      setState(() {
        _audio = audio;
        _subs = [
          for (final t in subs)
            if (!t.closedCaptions) t,
          if (_fetched case final f?) gmFetchedSub(f.lang),
        ];
      });
    } catch (_) {}
  }

  Future<void> _loadTracks() async {
    final c = _c;
    if (c == null) return;
    // Spåren finns först när filens huvud är läst: försök tills de kommer.
    for (var i = 0; i < 30; i++) {
      await _readTracks(c);
      if (!mounted || !identical(c, _c)) return;
      if (_audio.isNotEmpty) break;
      await Future<void>.delayed(const Duration(milliseconds: 200));
    }
    try {
      await _applyLanguage(c);
    } catch (e) {
      debugPrint('GM VOD: språkvalet gick inte (${e.runtimeType})');
    }
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (mounted && identical(c, _c)) await _readTracks(c);
  }

  /// Profilens språk, eller det man valt för hand i serien.
  Future<void> _applyLanguage(VideoPlayerHdrController c) async {
    final s = _session;
    if (s == null) return;
    final want = GmProfiles.lang;
    final own = s.series ? GmVod.tracks[s.titleId] : null;
    final now = _audio.where((t) => t.isSelected).firstOrNull;
    var lang = gmLangCode(now?.language);
    final i = gmPickAudio(
      [for (final t in _audio) t.language ?? ''],
      want,
      remembered: own?['audio'],
    );
    if (i >= 0 && gmLangCode(_audio[i].language) != lang) {
      await c.selectAudioTrack(_audio[i].id);
      lang = gmLangCode(_audio[i].language);
    }
    if (!mounted || !identical(c, _c) || _subPicked) return;
    final subs = [
      for (final t in _subs)
        (lang: t.language ?? '', forced: t.forced, isDefault: t.isDefault),
    ];
    final k = gmPickSub(subs, want, lang, remembered: own?['sub']);
    if (k >= 0) await _selectSub(c, _subs[k]);
    debugPrint(
      'GM VOD: ljud ${lang.isEmpty ? 'okänt' : lang}, undertext '
      '${k < 0 ? 'av' : gmLangCode(_subs[k].language)}',
    );
    // Utan ljudspår är filen inte läst, och då vet vi inte vad som saknas.
    if (_audio.isEmpty) return;
    final missing = gmMissingSubs(subs, want, lang, remembered: own?['sub']);
    if (missing.isNotEmpty) unawaited(_fetchSub(c, s, missing));
  }

  /// Ber hubben om texten som filen saknar och visar den när den kommer.
  /// Finns ingen händer ingenting.
  Future<void> _fetchSub(
    VideoPlayerHdrController c,
    GmVodPlay s,
    List<String> langs,
  ) async {
    final got = await GmVod.fetchSub(s, langs);
    debugPrint('GM VOD: hämtad undertext ${got?.lang ?? 'finns inte'}');
    if (got == null || !mounted || !identical(c, _c)) return;
    final track = gmFetchedSub(got.lang);
    setState(() {
      _fetched = got;
      _subs = [..._subs, track];
    });
    if (_subByHand) return;
    try {
      await _selectSub(c, track);
      if (mounted) setState(() {});
    } catch (e) {
      debugPrint('GM VOD: den hämtade texten visas inte (${e.runtimeType})');
    }
  }

  Future<void> _selectSub(
    VideoPlayerHdrController c,
    SubtitleTrack? pick,
  ) async {
    final fetched = _fetched;
    if (pick != null && gmIsFetched(pick) && fetched != null) {
      await SubtitleTracks.useExternal(c, fetched.text);
    } else {
      await SubtitleTracks.clearExternal(c);
      await SubtitleTracks.select(SubtitleTracks.playerIdOf(c), pick);
    }
    _subPick = pick == null ? null : (pick.group, pick.track);
    _subPicked = true;
  }

  void _armHide() {
    _hide?.cancel();
    _hide = Timer(const Duration(seconds: 5), () {
      if (!mounted || _mode != _Mode.bar) return;
      if (!_playing || _seekTo != null) return _armHide();
      setState(() {
        _mode = _Mode.hidden;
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

  void _seek(int dir, bool repeat) {
    if (!_ready || _dur <= Duration.zero) return;
    _repeats = repeat ? _repeats + 1 : 0;
    final step = _repeats < 6
        ? 10
        : _repeats < 16
        ? 30
        : 60;
    var to = (_seekTo ?? _pos) + Duration(seconds: dir * step);
    if (to < Duration.zero) to = Duration.zero;
    final max = _dur - const Duration(seconds: 3);
    if (to > max) to = max;
    _seekTo = to;
    _seekTimer?.cancel();
    _seekTimer = Timer(const Duration(milliseconds: 450), () async {
      final target = _seekTo;
      final c = _c;
      if (target == null || c == null) return;
      await c.seekTo(target);
      if (!mounted) return;
      setState(() => _seekTo = null);
      _last = target;
    });
  }

  Future<void> _toggle() async {
    final c = _c;
    if (c == null) return;
    _playing ? await c.pause() : await c.play();
    if (!_playing) _save();
    if (mounted) setState(() {});
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) {
      _repeats = 0;
      return KeyEventResult.ignored;
    }
    final k = event.logicalKey;
    final repeat = event is KeyRepeatEvent;
    final ok = gmIsSelectKey(k);
    final left = k == LogicalKeyboardKey.arrowLeft;
    final right = k == LogicalKeyboardKey.arrowRight;
    final up = k == LogicalKeyboardKey.arrowUp;
    final down = k == LogicalKeyboardKey.arrowDown;
    final media =
        k == LogicalKeyboardKey.mediaPlayPause ||
        k == LogicalKeyboardKey.mediaPlay ||
        k == LogicalKeyboardKey.mediaPause;
    if (media && !repeat) {
      _toggle();
      setState(() => _mode = _mode == _Mode.hidden ? _Mode.bar : _mode);
      _armHide();
      return KeyEventResult.handled;
    }
    if (!(ok || left || right || up || down)) return KeyEventResult.ignored;
    if (ok && repeat) return KeyEventResult.handled;
    switch (_mode) {
      case _Mode.next:
        if (left || right) _btn = _btn == 0 ? 1 : 0;
        if (ok) {
          if (_btn == 0) {
            _playNext();
          } else {
            _countdown?.cancel();
            Navigator.of(context).maybePop();
          }
        }
      case _Mode.ask:
        if (left || right) _btn = _btn == 0 ? 1 : 0;
        if (ok) {
          _askTimer?.cancel();
          final v = _offer;
          if (_btn == 0 && v != null) {
            unawaited(_switch(v));
          } else {
            _mode = _Mode.hidden;
            _btn = -1;
          }
        }
      case _Mode.quality:
        final n = _options.length;
        if (up) _menuIndex = (_menuIndex - 1).clamp(0, n - 1);
        if (down) _menuIndex = (_menuIndex + 1).clamp(0, n - 1);
        if (ok && n > 0) unawaited(_switch(_options[_menuIndex]));
      case _Mode.audio:
      case _Mode.subs:
        final n = _mode == _Mode.audio ? _audio.length : _subs.length + 1;
        if (up) _menuIndex = (_menuIndex - 1).clamp(0, n - 1);
        if (down) _menuIndex = (_menuIndex + 1).clamp(0, n - 1);
        if (ok) _pick();
      case _Mode.info:
        if (ok || down) _mode = _Mode.bar;
      case _Mode.hidden:
        _mode = _Mode.bar;
        _btn = -1;
        if (left || right) _seek(right ? 1 : -1, repeat);
        if (ok) _toggle();
      case _Mode.bar:
        if (_btn < 0) {
          if (left || right) _seek(right ? 1 : -1, repeat);
          if (ok) _toggle();
          if (down) _btn = 0;
          if (up) {
            _mode = _Mode.hidden;
          }
        } else {
          if (left) _btn = (_btn - 1).clamp(0, _canSwitch ? 4 : 3);
          if (right) _btn = (_btn + 1).clamp(0, _canSwitch ? 4 : 3);
          if (up) _btn = -1;
          if (ok) _button();
        }
    }
    _armHide();
    setState(() {});
    return KeyEventResult.handled;
  }

  void _button() {
    switch (_btn) {
      case 0:
        if (_audio.length < 2) return _say(gt('player.oneAudio'));
        _menuIndex = _audio.indexWhere((t) => t.isSelected).clamp(0, 99);
        _mode = _Mode.audio;
      case 1:
        if (_subs.isEmpty) return _say(gt('player.noSubs'));
        final i = _subs.indexWhere(_subOn);
        _menuIndex = i < 0 ? 0 : i + 1;
        _mode = _Mode.subs;
      case 2:
        _seekTo = null;
        unawaited(_c?.seekTo(Duration.zero));
        _btn = -1;
      case 3:
        _mode = _Mode.info;
        unawaited(_readStats());
      case 4:
        final i = _options.indexWhere((v) => '${v['id']}' == _session?.id);
        _menuIndex = i < 0 ? 0 : i;
        _mode = _Mode.quality;
    }
  }

  Future<void> _pick() async {
    final c = _c;
    if (c == null) return;
    final audio = _mode == _Mode.audio;
    final i = _menuIndex;
    setState(() => _mode = _Mode.bar);
    try {
      final s = _session;
      if (audio) {
        final lang = gmLangCode(_audio[i].language);
        await c.selectAudioTrack(_audio[i].id);
        if (s != null && s.series && lang.isNotEmpty) {
          unawaited(GmVod.chooseTrack(s.titleId, 'audio', lang));
        }
      } else {
        final pick = i == 0 ? null : _subs[i - 1];
        _subByHand = true;
        await _selectSub(c, pick);
        final lang = pick == null ? 'off' : gmLangCode(pick.language);
        if (s != null && s.series && lang.isNotEmpty) {
          unawaited(GmVod.chooseTrack(s.titleId, 'sub', lang));
        }
      }
      await _readTracks(c);
    } catch (_) {
      if (mounted) _say(gt('player.trackFailed'));
    }
  }

  void _back() {
    setState(() {
      if (_mode == _Mode.audio ||
          _mode == _Mode.subs ||
          _mode == _Mode.quality ||
          _mode == _Mode.info) {
        _mode = _Mode.bar;
      } else if (_mode == _Mode.ask) {
        _askTimer?.cancel();
        _mode = _Mode.hidden;
        _btn = -1;
      } else if (_mode == _Mode.next) {
        _countdown?.cancel();
        _mode = _Mode.hidden;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) Navigator.of(context).maybePop();
        });
      } else {
        _mode = _Mode.hidden;
        _btn = -1;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    context.select<PlaybackService, String?>((p) => p.currentChannel?.id);
    final fit = context.select<AppPreferences, VideoFit>((p) => p.videoFit);
    final c = _playback.controller;
    return PopScope(
      canPop: _mode == _Mode.hidden,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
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
                  key: ValueKey(
                    (_playback.currentChannel ?? widget.channel).id,
                  ),
                  showControls: false,
                  showEpgBar: false,
                  fit: fit,
                  fullScreen: true,
                ),
              ),
              // Undertexten längst ner (8 % marginal), ovanför spolstapeln när
              // överlägget visas.
              if (c != null)
                AnimatedPositioned(
                  duration: const Duration(milliseconds: 200),
                  left: 0,
                  right: 0,
                  bottom:
                      MediaQuery.sizeOf(context).height *
                      (_mode == _Mode.hidden ||
                              _mode == _Mode.next ||
                              _mode == _Mode.ask
                          ? 0.08
                          : 0.33),
                  child: IgnorePointer(child: SubtitleOverlay(controller: c)),
                ),
              if (_mode != _Mode.hidden || _notice != null)
                Positioned.fill(
                  child: GmCanvas(
                    banner: false,
                    color: Colors.transparent,
                    child: Stack(
                      children: [
                        if (_mode != _Mode.hidden)
                          const Positioned(
                            left: 0,
                            right: 0,
                            bottom: 0,
                            height: 540,
                            child: _Shade(),
                          ),
                        if (_mode == _Mode.bar ||
                            _mode == _Mode.audio ||
                            _mode == _Mode.subs ||
                            _mode == _Mode.quality ||
                            _mode == _Mode.info)
                          Positioned(
                            left: 80,
                            right: 80,
                            bottom: 60,
                            child: _panel(),
                          ),
                        if (_mode == _Mode.audio ||
                            _mode == _Mode.subs ||
                            _mode == _Mode.quality)
                          Positioned(right: 80, bottom: 345, child: _menu()),
                        if (_mode == _Mode.ask)
                          Positioned(right: 80, bottom: 80, child: _askPanel()),
                        if (_mode == _Mode.info)
                          Positioned(right: 80, bottom: 345, child: _info()),
                        if (_mode == _Mode.next)
                          Positioned(
                            right: 80,
                            bottom: 80,
                            child: _nextPanel(),
                          ),
                        if (_notice != null)
                          Positioned(
                            left: 0,
                            right: 0,
                            bottom: 345,
                            child: GmNotice(_notice!),
                          ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _button2(int i, String text) => Container(
    margin: const EdgeInsets.only(right: 14),
    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
    decoration: BoxDecoration(
      color: _btn == i && _mode == _Mode.bar ? gmFocusYellow : gmChip,
      borderRadius: BorderRadius.circular(24),
    ),
    child: Text(
      text,
      style: gmStyle(
        22,
        weight: FontWeight.w600,
        color: _btn == i && _mode == _Mode.bar ? gmInk : gmText,
      ),
    ),
  );

  Widget _panel() {
    final s = _session;
    final dur = _dur;
    final at = _seekTo ?? _pos;
    final frac = dur.inMilliseconds <= 0
        ? 0.0
        : (at.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0);
    final buffering = _v?.isBuffering ?? false;
    final audio = _audio.where((t) => t.isSelected).firstOrNull;
    final sub = _subs.where(_subOn).firstOrNull;
    return Container(
      padding: const EdgeInsets.fromLTRB(26, 20, 26, 20),
      decoration: BoxDecoration(
        color: const Color(0xE60E1C2B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s?.title ?? widget.channel.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: gmStyle(
                        34,
                        weight: FontWeight.w700,
                        color: gmAccent,
                      ),
                    ),
                    if ((s?.subtitle ?? '').isNotEmpty)
                      // Avsnittets sändningsdatum står sist på raden, inte bland märkena.
                      Text(
                        [
                          s!.subtitle,
                          gmAired(s.air),
                        ].where((x) => x.isNotEmpty).join(' · '),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: gmStyle(22, color: gmMuted),
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              GmTag(
                _seekTo != null
                    ? gt('player.seeking')
                    : !_ready || buffering
                    ? gt('player.loading')
                    : _playing
                    ? gt('player.playing')
                    : gt('player.paused'),
                size: 17,
              ),
              const SizedBox(width: 12),
              Text(
                dur > Duration.zero
                    ? gt('time.leftEnds', {
                        'left': gmVodDuration((dur - at).inSeconds),
                        'time': gmEnds(dur - at),
                      })
                    : '',
                style: gmStyle(
                  24,
                  weight: FontWeight.w700,
                  color: gmFocusYellow,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Platsen hålls fri tills spelaren vet vad filen innehåller.
          SizedBox(height: 32, child: GmBadges(_badges(audio, sub))),
          const SizedBox(height: 12),
          Row(
            children: [
              SizedBox(
                width: 96,
                child: Text(gmVodClock(at), style: gmStyle(22, color: gmSoft)),
              ),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) {
                    final w = box.maxWidth;
                    return SizedBox(
                      height: 30,
                      child: Stack(
                        clipBehavior: Clip.none,
                        children: [
                          Positioned(
                            left: 0,
                            right: 0,
                            top: 11,
                            child: GmProgress(
                              frac,
                              height: 8,
                              track: const Color(0x55FFFFFF),
                            ),
                          ),
                          Positioned(
                            left: (w * frac - 11).clamp(0.0, w - 22),
                            top: 4,
                            child: Container(
                              width: 22,
                              height: 22,
                              decoration: BoxDecoration(
                                color: _btn < 0 ? gmFocusYellow : gmText,
                                shape: BoxShape.circle,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              SizedBox(
                width: 110,
                child: Text(
                  gmVodClock(dur),
                  textAlign: TextAlign.right,
                  style: gmStyle(22, color: gmSoft),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              _button2(
                0,
                audio == null
                    ? gt('player.audio')
                    : gt('player.audioIs', {'lang': _audioName(audio)}),
              ),
              _button2(
                1,
                gt('player.subsIs', {
                  'lang': sub == null ? gt('player.subsOff') : gmSubName(sub),
                }),
              ),
              _button2(2, gt('play.startOver')),
              _button2(3, gt('player.info')),
              if (_canSwitch)
                _button2(4, gt('quality.button', {'name': _playingRes})),
              Expanded(
                child: Text(
                  gt('player.vodHint'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: gmStyle(19, color: gmMuted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  List<String> _badges(VideoAudioTrack? audio, SubtitleTrack? sub) =>
      _stats['width'] == null
      ? [if ((_session?.service ?? '').isNotEmpty) _session!.service]
      : gmPlayingBadges(
          _stats,
          _caps,
          audioLang: audio?.language,
          audioCodec: audio?.codec,
          sub: sub == null ? gt('player.subsOff') : gmSubName(sub),
          service: _session?.service ?? '',
        );

  Widget _info() {
    final s = _session;
    final size = (_stats['fileSizeBytes'] as num?) ?? 0;
    final secs = _dur.inSeconds;
    final audio = _audio.where((t) => t.isSelected).firstOrNull;
    return GmInfoPanel([
      ...gmInfoRows(_stats, _rate, _caps),
      if (audio != null)
        (
          gt('player.audioTrack'),
          [
            gmLangName(audio.language),
            gmAudioCodec(audio.codec),
            gmChannels(audio.channelCount),
          ].where((x) => x.isNotEmpty).join(' · '),
        ),
      if (size > 0 && secs > 0)
        (
          gt('info.file'),
          gt('info.fileValue', {
            'size': gmSize(size),
            'rate': gmRate(size * 8 / secs / 1000),
          }),
        ),
      // Det som spelas (bildens verkliga upplösning) och enhetens gräns.
      (
        gt('quality.name'),
        gt('quality.infoValue', {
          'res': _playingRes,
          'limit': GmQuality.label(_caps),
        }),
      ),
      (gt('info.version'), s?.version ?? ''),
      (gt('info.source'), s?.service ?? ''),
    ]);
  }

  /// Upplösningen som spelas: bildens egen när spelaren läst den, annars
  /// hubbens uppgift om versionen.
  String get _playingRes {
    final r = gmResolution(
      (_stats['width'] as num?)?.toInt() ?? 0,
      (_stats['height'] as num?)?.toInt() ?? 0,
    );
    return r.isNotEmpty ? r : _session?.res ?? '';
  }

  Widget _askPanel() {
    Widget b(int i, String t) => Container(
      margin: const EdgeInsets.only(right: 14),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
      decoration: BoxDecoration(
        color: _btn == i ? gmFocusYellow : gmChip,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        t,
        style: gmStyle(
          23,
          weight: FontWeight.w600,
          color: _btn == i ? gmInk : gmText,
        ),
      ),
    );
    final v = _offer;
    return Container(
      width: 760,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xF00E1C2B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            gt('quality.ask', {'res': v == null ? '' : gmVersionRes(v)}),
            style: gmStyle(30, weight: FontWeight.w700, color: gmAccent),
          ),
          const SizedBox(height: 6),
          Text(gt('quality.askWhy'), style: gmStyle(22, color: gmMuted)),
          const SizedBox(height: 16),
          Row(children: [b(0, gt('quality.yes')), b(1, gt('quality.no'))]),
        ],
      ),
    );
  }

  Widget _menu() {
    final audio = _mode == _Mode.audio;
    final quality = _mode == _Mode.quality;
    final names = quality ? gmQualityNames(_options) : const <String>[];
    final rows = quality
        ? [
            for (var i = 0; i < names.length; i++)
              (names[i], '${_options[i]['id']}' == _session?.id),
          ]
        : audio
        ? [for (final t in _audio) (_audioName(t, long: true), t.isSelected)]
        : [
            (gt('player.off'), !_subs.any(_subOn)),
            for (final t in _subs) (gmSubName(t, long: true), _subOn(t)),
          ];
    final first = (_menuIndex - 7).clamp(0, 999);
    return Container(
      width: 620,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: gmPanel,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: gmChipSolid, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            quality
                ? gt('quality.name')
                : audio
                ? gt('player.audioTrack')
                : gt('player.subtitles'),
            style: gmStyle(24, weight: FontWeight.w600, color: gmMuted),
          ),
          for (var i = first; i < rows.length && i < first + 9; i++)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
              decoration: BoxDecoration(
                color: i == _menuIndex ? gmFocusYellow : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${rows[i].$2 ? '✓ ' : ''}${rows[i].$1}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(
                  22,
                  weight: FontWeight.w600,
                  color: i == _menuIndex ? gmInk : gmText,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _nextPanel() {
    final n = _session?.following;
    Widget b(int i, String t) => Container(
      margin: const EdgeInsets.only(right: 14),
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
      decoration: BoxDecoration(
        color: _btn == i ? gmFocusYellow : gmChip,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(
        t,
        style: gmStyle(
          23,
          weight: FontWeight.w600,
          color: _btn == i ? gmInk : gmText,
        ),
      ),
    );
    return Container(
      width: 760,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xF00E1C2B),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            gt('player.nextIn', {'n': _count}),
            style: gmStyle(24, weight: FontWeight.w600, color: gmFocusYellow),
          ),
          const SizedBox(height: 6),
          Text(
            n?.subtitle ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: gmStyle(30, weight: FontWeight.w700, color: gmAccent),
          ),
          const SizedBox(height: 16),
          Row(
            children: [b(0, gt('player.playNow')), b(1, gt('common.cancel'))],
          ),
        ],
      ),
    );
  }

  String _audioName(VideoAudioTrack t, {bool long = false}) {
    final ch = gmChannels(t.channelCount).toLowerCase();
    final label = t.label ?? '';
    return [
      gmLangName(t.language),
      // Spårets kanaler, inte det som går ut: bara i listan.
      if (long && ch.isNotEmpty) ch,
      if (long && label.isNotEmpty && label.length < 40) label,
    ].join(' · ');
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
