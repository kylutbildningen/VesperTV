// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: spelarens överlägg för film och serier.
//
//   Spolstapel med tid och längd: höger/vänster spolar 10 s, håll inne för
//   att accelerera (10 s, 30 s, 1 min per steg). OK pausar. Pil ner: Ljud,
//   Undertext och Börja om. VOD-strömmen har längd och spolas direkt i
//   spelaren (Range mot hubben), till skillnad från catch-up.
//   Positionen sparas i hubben var 15:e sekund och vid Bakåt; hubben markerar
//   titeln som sedd vid 90 %. När ett avsnitt är slut startar nästa efter en
//   nedräkning på 10 sekunder som går att avbryta.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:video_player_hdr/video_player_hdr.dart';

import '../models/channel.dart';
import '../services/app_preferences.dart';
import '../services/playback_service.dart';
import '../services/subtitle_tracks.dart';
import '../utils/video_fit.dart';
import '../widgets/player_controls.dart';
import '../widgets/subtitle_overlay.dart';
import 'gm_ui.dart';
import 'gm_vod.dart';

enum _Mode { hidden, bar, audio, subs, next }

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

  bool _subOn(SubtitleTrack t) =>
      _subPicked ? (t.group, t.track) == _subPick : t.selected;
  var _menuIndex = 0;
  String? _notice;
  Timer? _noticeTimer;
  var _last = Duration.zero;
  var _lastDur = Duration.zero;

  @override
  void initState() {
    super.initState();
    _playback = context.read<PlaybackService>();
    _playback.addListener(_attach);
    _attach();
    _second = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    _armHide();
  }

  @override
  void dispose() {
    _save();
    _playback.removeListener(_attach);
    _c?.removeListener(_onValue);
    _hide?.cancel();
    _second?.cancel();
    _seekTimer?.cancel();
    _countdown?.cancel();
    _noticeTimer?.cancel();
    _focus.dispose();
    super.dispose();
  }

  void _attach() {
    final c = _playback.controller;
    final s = GmVod.session;
    if (!identical(s, _session)) {
      _session = s;
      _started = false;
      _ended = false;
      _last = Duration.zero;
      _lastDur = Duration.zero;
    }
    if (identical(c, _c)) return;
    _c?.removeListener(_onValue);
    _c = c;
    _subPicked = false;
    c?.addListener(_onValue);
    _onValue();
  }

  VideoPlayerHdrValue? get _v => _c?.value;
  bool get _ready => _v?.isInitialized ?? false;
  Duration get _dur => _ready ? _v!.duration : Duration.zero;
  Duration get _pos => _ready ? _v!.position : Duration.zero;
  bool get _playing => _v?.isPlaying ?? false;

  void _onValue() {
    final v = _v;
    final s = _session;
    if (v == null || s == null || !v.isInitialized) return;
    if (!_started) {
      _started = true;
      if (s.start > const Duration(seconds: 5) &&
          s.start < v.duration - const Duration(seconds: 20)) {
        unawaited(_c!.seekTo(s.start));
      }
      unawaited(_loadTracks());
    }
    if (v.duration > const Duration(seconds: 30)) {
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
    if (_mode != _Mode.hidden) setState(() {});
    if (_playing && ++_sinceSave >= 15) _save();
  }

  void _save({bool? watched}) {
    final s = _session;
    _sinceSave = 0;
    if (s == null || _lastDur < const Duration(seconds: 30)) return;
    unawaited(GmVod.savePosition(s, _last, _lastDur, watched: watched));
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
    final next = _session?.following;
    if (next == null) return;
    setState(() {
      _mode = _Mode.bar;
      _btn = -1;
    });
    await GmVod.playNext(_playback, next);
    _attach();
    _armHide();
  }

  Future<void> _loadTracks() async {
    final c = _c;
    if (c == null) return;
    // Spåren finns först när filens huvud är läst: försök några gånger.
    for (var i = 0; i < 4; i++) {
      await Future<void>.delayed(Duration(seconds: i == 0 ? 1 : 3));
      if (!mounted || !identical(c, _c)) return;
      try {
        final audio = c.isAudioTrackSupportAvailable()
            ? await c.getAudioTracks()
            : const <VideoAudioTrack>[];
        final subs = await SubtitleTracks.list(SubtitleTracks.playerIdOf(c));
        if (!mounted) return;
        setState(() {
          _audio = audio;
          _subs = [
            for (final t in subs)
              if (!t.closedCaptions) t
          ];
        });
      } catch (_) {}
    }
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
    final media = k == LogicalKeyboardKey.mediaPlayPause ||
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
      case _Mode.audio:
      case _Mode.subs:
        final n = _mode == _Mode.audio ? _audio.length : _subs.length + 1;
        if (up) _menuIndex = (_menuIndex - 1).clamp(0, n - 1);
        if (down) _menuIndex = (_menuIndex + 1).clamp(0, n - 1);
        if (ok) _pick();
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
          if (left) _btn = (_btn - 1).clamp(0, 2);
          if (right) _btn = (_btn + 1).clamp(0, 2);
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
        if (_audio.length < 2) return _say('Filen har bara ett ljudspår.');
        _menuIndex = _audio.indexWhere((t) => t.isSelected).clamp(0, 99);
        _mode = _Mode.audio;
      case 1:
        if (_subs.isEmpty) return _say('Filen har inga undertexter.');
        final i = _subs.indexWhere(_subOn);
        _menuIndex = i < 0 ? 0 : i + 1;
        _mode = _Mode.subs;
      case 2:
        _seekTo = null;
        unawaited(_c?.seekTo(Duration.zero));
        _btn = -1;
    }
  }

  Future<void> _pick() async {
    final c = _c;
    if (c == null) return;
    final audio = _mode == _Mode.audio;
    final i = _menuIndex;
    setState(() => _mode = _Mode.bar);
    try {
      if (audio) {
        await c.selectAudioTrack(_audio[i].id);
        final tracks = await c.getAudioTracks();
        if (mounted) setState(() => _audio = tracks);
      } else {
        final id = SubtitleTracks.playerIdOf(c);
        final pick = i == 0 ? null : _subs[i - 1];
        await SubtitleTracks.select(id, pick);
        _subPick = pick == null ? null : (pick.group, pick.track);
        _subPicked = true;
        final subs = await SubtitleTracks.list(id);
        if (mounted) {
          setState(() => _subs = [
                for (final t in subs)
                  if (!t.closedCaptions) t
              ]);
        }
      }
    } catch (_) {
      if (mounted) _say('Spåret gick inte att byta.');
    }
  }

  void _back() {
    setState(() {
      if (_mode == _Mode.audio || _mode == _Mode.subs) {
        _mode = _Mode.bar;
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
          child: Stack(children: [
            Positioned.fill(
              child: VideoPlayerPane(
                key: ValueKey((_playback.currentChannel ?? widget.channel).id),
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
                bottom: MediaQuery.sizeOf(context).height *
                    (_mode == _Mode.hidden || _mode == _Mode.next
                        ? 0.08
                        : 0.285),
                child: IgnorePointer(child: SubtitleOverlay(controller: c)),
              ),
            if (_mode != _Mode.hidden || _notice != null)
              Positioned.fill(
                child: GmCanvas(
                  banner: false,
                  color: Colors.transparent,
                  child: Stack(children: [
                    if (_mode != _Mode.hidden)
                      const Positioned(
                          left: 0,
                          right: 0,
                          bottom: 0,
                          height: 480,
                          child: _Shade()),
                    if (_mode == _Mode.bar ||
                        _mode == _Mode.audio ||
                        _mode == _Mode.subs)
                      Positioned(
                          left: 80, right: 80, bottom: 60, child: _panel()),
                    if (_mode == _Mode.audio || _mode == _Mode.subs)
                      Positioned(right: 80, bottom: 300, child: _menu()),
                    if (_mode == _Mode.next)
                      Positioned(right: 80, bottom: 80, child: _nextPanel()),
                    if (_notice != null)
                      Positioned(
                          left: 0,
                          right: 0,
                          bottom: 300,
                          child: GmNotice(_notice!)),
                  ]),
                ),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _button2(int i, String text) => Container(
        margin: const EdgeInsets.only(right: 14),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
        decoration: BoxDecoration(
            color: _btn == i && _mode == _Mode.bar ? gmFocusYellow : gmChip,
            borderRadius: BorderRadius.circular(24)),
        child: Text(text,
            style: gmStyle(22,
                weight: FontWeight.w600,
                color: _btn == i && _mode == _Mode.bar ? gmInk : gmText)),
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
          borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(s?.title ?? widget.channel.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: gmStyle(34, weight: FontWeight.w700, color: gmAccent)),
              if ((s?.subtitle ?? '').isNotEmpty)
                Text(s!.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: gmStyle(22, color: gmMuted)),
            ]),
          ),
          const SizedBox(width: 16),
          GmTag(
              _seekTo != null
                  ? 'Spolar'
                  : !_ready || buffering
                      ? 'Laddar'
                      : _playing
                          ? '▶ Spelar'
                          : '❚❚ Pausad',
              size: 17),
          const SizedBox(width: 12),
          Text(
              dur > Duration.zero
                  ? '${gmVodDuration((dur - at).inSeconds)} kvar'
                  : '',
              style:
                  gmStyle(24, weight: FontWeight.w700, color: gmFocusYellow)),
        ]),
        const SizedBox(height: 16),
        Row(children: [
          SizedBox(
              width: 96,
              child: Text(gmVodClock(at), style: gmStyle(22, color: gmSoft))),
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
                      child: GmProgress(frac,
                          height: 8, track: const Color(0x55FFFFFF))),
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
          SizedBox(
              width: 110,
              child: Text(gmVodClock(dur),
                  textAlign: TextAlign.right,
                  style: gmStyle(22, color: gmSoft))),
        ]),
        const SizedBox(height: 14),
        Row(children: [
          _button2(0, 'Ljud${audio == null ? '' : ': ${_audioName(audio)}'}'),
          _button2(1, 'Undertext: ${sub == null ? 'av' : _subName(sub)}'),
          _button2(2, 'Börja om'),
          const Spacer(),
          Text('◀ ▶ spola 10 s (håll inne: snabbare)   OK paus   ▼ knappar',
              style: gmStyle(19, color: gmMuted)),
        ]),
      ]),
    );
  }

  Widget _menu() {
    final audio = _mode == _Mode.audio;
    final rows = audio
        ? [for (final t in _audio) (_audioName(t, long: true), t.isSelected)]
        : [
            ('Av', !_subs.any(_subOn)),
            for (final t in _subs) (_subName(t, long: true), _subOn(t))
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
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(audio ? 'Ljudspår' : 'Undertext',
            style: gmStyle(24, weight: FontWeight.w600, color: gmMuted)),
        for (var i = first; i < rows.length && i < first + 9; i++)
          Container(
            width: double.infinity,
            margin: const EdgeInsets.only(top: 6),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
            decoration: BoxDecoration(
              color: i == _menuIndex ? gmFocusYellow : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text('${rows[i].$2 ? '✓ ' : ''}${rows[i].$1}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(22,
                    weight: FontWeight.w600,
                    color: i == _menuIndex ? gmInk : gmText)),
          ),
      ]),
    );
  }

  Widget _nextPanel() {
    final n = _session?.following;
    Widget b(int i, String t) => Container(
          margin: const EdgeInsets.only(right: 14),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
          decoration: BoxDecoration(
              color: _btn == i ? gmFocusYellow : gmChip,
              borderRadius: BorderRadius.circular(24)),
          child: Text(t,
              style: gmStyle(23,
                  weight: FontWeight.w600, color: _btn == i ? gmInk : gmText)),
        );
    return Container(
      width: 760,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: const Color(0xF00E1C2B),
          borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Nästa avsnitt om $_count s',
            style: gmStyle(24, weight: FontWeight.w600, color: gmFocusYellow)),
        const SizedBox(height: 6),
        Text(n?.subtitle ?? '',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: gmStyle(30, weight: FontWeight.w700, color: gmAccent)),
        const SizedBox(height: 16),
        Row(children: [b(0, '▶  Spela nu'), b(1, 'Avbryt')]),
      ]),
    );
  }

  static const _langs = {
    'sv': 'Svenska',
    'swe': 'Svenska',
    'en': 'Engelska',
    'eng': 'Engelska',
    'no': 'Norska',
    'nor': 'Norska',
    'nb': 'Norska',
    'nob': 'Norska',
    'da': 'Danska',
    'dan': 'Danska',
    'fi': 'Finska',
    'fin': 'Finska',
    'de': 'Tyska',
    'ger': 'Tyska',
    'deu': 'Tyska',
    'fr': 'Franska',
    'fre': 'Franska',
    'fra': 'Franska',
    'es': 'Spanska',
    'spa': 'Spanska',
    'it': 'Italienska',
    'ita': 'Italienska',
    'nl': 'Nederländska',
    'dut': 'Nederländska',
    'nld': 'Nederländska',
    'pl': 'Polska',
    'pol': 'Polska',
    'pt': 'Portugisiska',
    'por': 'Portugisiska',
    'ja': 'Japanska',
    'jpn': 'Japanska',
    'ko': 'Koreanska',
    'kor': 'Koreanska',
    'is': 'Isländska',
    'ice': 'Isländska',
    'isl': 'Isländska',
  };

  String _lang(String? code) {
    final c = (code ?? '').toLowerCase().split('-').first;
    if (c.isEmpty || c == 'und') return 'Okänt språk';
    return _langs[c] ?? c.toUpperCase();
  }

  String _audioName(VideoAudioTrack t, {bool long = false}) {
    final ch = switch (t.channelCount) {
      null => '',
      1 => 'mono',
      2 => 'stereo',
      6 => '5.1',
      8 => '7.1',
      final n => '$n kan.'
    };
    final label = t.label ?? '';
    return [
      _lang(t.language),
      if (ch.isNotEmpty) ch,
      if (long && label.isNotEmpty && label.length < 40) label,
    ].join(' · ');
  }

  String _subName(SubtitleTrack t, {bool long = false}) => [
        _lang(t.language),
        if (t.forced) 'tvingad',
        if (long && (t.label ?? '').isNotEmpty && t.label!.length < 40)
          t.label!,
        if (long && t.image) 'bild',
      ].join(' · ');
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
