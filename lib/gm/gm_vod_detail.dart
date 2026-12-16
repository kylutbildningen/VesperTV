// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: detaljsidan för en film eller serie.
//
//   Film: Spela / Fortsätt från X min, Börja om, Min lista, versionsval (bästa
//   versionen boxen kan spela är förvald), skådespelare och liknande titlar.
//   Serie (designens Series): Fortsätt S2 A5 · X min kvar, Min lista,
//   säsongspiller, avsnittskort med Sett/Fortsätt-brickor och raden Eftersom
//   du såg X. Nästa avsnitt startar av sig självt i spelaren.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'gm_profiles.dart';
import 'gm_tracks.dart';
import 'gm_ui.dart';
import 'gm_vod.dart';
import 'gm_vod_screen.dart';

enum _Zone { buttons, seasons, episodes, similar, versions }

class GmVodDetail extends StatefulWidget {
  const GmVodDetail({super.key, required this.card, this.autoPlay = false});
  final GmVodCard card;

  /// Starta uppspelningen direkt (knappen Fortsätt/Spela på Filmer/Serier).
  final bool autoPlay;

  @override
  State<GmVodDetail> createState() => _GmVodDetailState();
}

class _GmVodDetailState extends State<GmVodDetail> {
  static const _left = 110.0;

  final _focus = FocusNode(debugLabel: 'gm-vod-detail');
  Map<String, dynamic>? _d;
  String? _error;
  GmVodCaps _caps = const GmVodCaps({});
  var _zone = _Zone.buttons;
  var _btn = 0;
  var _season = 0;
  var _ep = 0;
  var _epFirst = 0;
  var _sim = 0;
  var _simFirst = 0;
  var _verIndex = 0;
  Map<String, dynamic>? _version;
  var _opening = false;

  /// Versionen är vald för hand: byts inte när filhuvudena lästs.
  var _picked = false;
  Timer? _clock;
  var _auto = false;
  bool? _inList;
  String? _notice;
  Timer? _noticeTimer;

  bool get _series => widget.card.isSeries;

  @override
  void initState() {
    super.initState();
    _load(first: true);
    // Sluttiden vid knapparna följer klockan.
    _clock = Timer.periodic(const Duration(seconds: 20), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _noticeTimer?.cancel();
    _clock?.cancel();
    _focus.dispose();
    super.dispose();
  }

  void _say(String text) {
    _noticeTimer?.cancel();
    setState(() => _notice = text);
    _noticeTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _notice = null);
    });
  }

  Future<void> _load({bool first = false}) async {
    try {
      final caps = await GmVod.caps(fresh: true);
      final d = await GmVod.title(widget.card.id);
      if (!mounted) return;
      setState(() {
        _d = d;
        _caps = caps;
        _error = null;
        if (!_series) {
          final keep = _version?['id'];
          _version = _versions.where((v) => v['id'] == keep).firstOrNull ??
              GmVod.best(_versions, caps);
        } else if (first) {
          // Börja på säsongen man håller på med.
          final r = d['resume'] as Map<String, dynamic>?;
          final i = _seasons.indexWhere((s) => s['season'] == r?['season']);
          if (i >= 0) {
            _season = i;
            final j =
                _episodes.indexWhere((e) => e['episode'] == r?['episode']);
            if (j >= 0) _ep = j;
            _showEp();
          }
        }
        _ep = _ep.clamp(0, _episodes.isEmpty ? 0 : _episodes.length - 1);
        _inList = d['inlist'] == true;
      });
      if (_series) GmVod.noteTracks(widget.card.id, d['tracks']);
      if (first && !_series && _versions.isNotEmpty) unawaited(_readVersions());
      if (first && widget.autoPlay && !_auto && _buttons.isNotEmpty) {
        _auto = true;
        _btn = 0;
        _button();
      }
    } catch (e) {
      if (mounted) setState(() => _error = 'Titeln gick inte att hämta.');
    }
  }

  /// Vad versionerna innehåller (hubben läser filhuvudena första gången).
  Future<void> _readVersions() async {
    try {
      final v = await GmVod.versions(widget.card.id);
      if (!mounted || _d == null || v.isEmpty) return;
      setState(() {
        final keep = _version?['id'];
        _d!['versions'] = v;
        _version = (_picked || _opening
                ? v.where((x) => x['id'] == keep).firstOrNull
                : null) ??
            GmVod.best(v, _caps);
        for (final r in gmRankVersions(v, _caps, GmProfiles.lang)) {
          debugPrint('GM VOD: förval ${widget.card.id}: '
              '${_versionName(r.version)} · ${r.why}');
        }
        _verIndex = _verIndex.clamp(0, v.length - 1);
      });
    } catch (_) {}
  }

  /// Det som är kvar att se om man trycker på knappen nu.
  Duration get _remaining {
    num secs;
    if (_series) {
      final r = _resume;
      if (r == null) {
        secs = _episodes.isEmpty
            ? 0
            : (_list(_seasons.first['episodes']).first['duration'] as num?) ??
                0;
      } else {
        secs = ((r['next'] == true ? r['dur'] : r['left']) as num?) ?? 0;
      }
      if (_zone == _Zone.episodes && _episodes.isNotEmpty) {
        final e = _episodes[_ep];
        final dur = (e['duration'] as num?) ?? 0;
        secs = e['watched'] == true ? dur : dur - ((e['pos'] as num?) ?? 0);
      }
    } else {
      secs = (_d?['duration'] as num?) ?? 0;
      final again =
          _zone == _Zone.buttons && _btn == 1 && _buttons[1] == 'Börja om';
      if (_canResume && !again) secs -= _position!['pos'] as num;
    }
    return Duration(seconds: secs.round());
  }

  List<Map<String, dynamic>> _list(Object? v) =>
      [for (final x in (v as List? ?? const [])) x as Map<String, dynamic>];

  List<Map<String, dynamic>> get _versions => _list(_d?['versions']);
  List<Map<String, dynamic>> get _seasons => _list(_d?['seasons']);
  List<Map<String, dynamic>> get _episodes =>
      _seasons.isEmpty ? const [] : _list(_seasons[_season]['episodes']);
  List<GmVodCard> get _similar =>
      [for (final x in _list(_d?['similar'])) GmVodCard(x)];
  Map<String, dynamic>? get _position =>
      _d?['position'] as Map<String, dynamic>?;
  Map<String, dynamic>? get _resume => _d?['resume'] as Map<String, dynamic>?;

  bool get _canResume {
    final p = _position;
    return !_series &&
        p != null &&
        p['watched'] != true &&
        ((p['pos'] as num?) ?? 0) > 30;
  }

  String get _listLabel => _inList == true ? 'I Min lista' : 'Min lista';

  List<String> get _buttons {
    if (_d == null) return const [];
    if (_series) {
      final r = _resume;
      if (_seasons.isEmpty) return [_listLabel];
      final left = ((r?['left'] as num?) ?? 0) >= 60 && r?['next'] != true
          ? ' · ${gmVodDuration(r!['left'] as num)} kvar'
          : '';
      return [
        r != null ? 'Fortsätt ${r['label']}$left' : 'Spela S1 A1',
        _listLabel,
      ];
    }
    if (_versions.isEmpty) return [_listLabel];
    final v = _version;
    return [
      _canResume
          ? 'Fortsätt från ${gmVodDuration((_position!['pos'] as num))}'
          : 'Spela',
      if (_canResume) 'Börja om',
      _listLabel,
      if (_versions.length > 1) 'Version: ${v == null ? '' : _versionName(v)}',
    ];
  }

  bool get _canPlay => _series ? _seasons.isNotEmpty : _versions.isNotEmpty;

  void _toggleList() {
    final on = _inList != true;
    setState(() => _inList = on);
    GmVod.setMyList(widget.card.id, on).then((ok) {
      if (!mounted) return;
      if (!ok) {
        setState(() => _inList = !on);
        _say('Min lista gick inte att ändra.');
      } else {
        widget.card.inList = on;
        _say(on ? 'Tillagd i Min lista.' : 'Borttagen ur Min lista.');
      }
    });
  }

  String _versionName(Map<String, dynamic> v) =>
      '${gmVodQuality(v['quality'] as String? ?? '')} · ${v['service_name'] ?? ''}';

  void _showEp() {
    if (_ep < _epFirst) _epFirst = _ep;
    if (_ep > _epFirst + 3) _epFirst = _ep - 3;
    if (_epFirst < 0) _epFirst = 0;
  }

  void _showSim() {
    if (_sim < _simFirst) _simFirst = _sim;
    if (_sim > _simFirst + 6) _simFirst = _sim - 6;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final k = event.logicalKey;
    final ok = gmIsSelectKey(k);
    if (ok && event is KeyRepeatEvent) return KeyEventResult.handled;
    final dx = k == LogicalKeyboardKey.arrowLeft
        ? -1
        : k == LogicalKeyboardKey.arrowRight
            ? 1
            : 0;
    final dy = k == LogicalKeyboardKey.arrowUp
        ? -1
        : k == LogicalKeyboardKey.arrowDown
            ? 1
            : 0;
    if (dx == 0 && dy == 0 && !ok) return KeyEventResult.ignored;
    if (_d == null) return KeyEventResult.handled;
    switch (_zone) {
      case _Zone.versions:
        _verIndex = (_verIndex + dy).clamp(0, _versions.length - 1);
        if (ok) {
          _version = _versions[_verIndex];
          _picked = true;
          _zone = _Zone.buttons;
        }
      case _Zone.buttons:
        _btn = (_btn + dx).clamp(0, _buttons.isEmpty ? 0 : _buttons.length - 1);
        if (dy > 0) {
          if (_series && _seasons.isNotEmpty) {
            _zone = _seasons.length > 1 ? _Zone.seasons : _Zone.episodes;
          } else if (!_series && _similar.isNotEmpty) {
            _zone = _Zone.similar;
          }
        }
        if (ok && _buttons.isNotEmpty) _button();
      case _Zone.seasons:
        if (dx != 0) {
          _season = (_season + dx).clamp(0, _seasons.length - 1);
          _ep = 0;
          _epFirst = 0;
        }
        if (dy < 0) _zone = _Zone.buttons;
        if (dy > 0 || ok) _zone = _Zone.episodes;
      case _Zone.episodes:
        // Avsnitten ligger i en rad: vänster/höger bläddrar.
        if (dx != 0) {
          _ep = (_ep + dx).clamp(0, _episodes.length - 1);
          _showEp();
        }
        if (dy < 0) {
          _zone = _seasons.length > 1 ? _Zone.seasons : _Zone.buttons;
        }
        if (dy > 0 && _similar.isNotEmpty) _zone = _Zone.similar;
        if (ok && _episodes.isNotEmpty) _playEpisode(_season, _ep);
      case _Zone.similar:
        if (dx != 0) {
          _sim = (_sim + dx).clamp(0, _similar.length - 1);
          _showSim();
        }
        if (dy < 0) {
          _zone =
              _series && _episodes.isNotEmpty ? _Zone.episodes : _Zone.buttons;
        }
        if (ok) _openSimilar();
    }
    setState(() {});
    return KeyEventResult.handled;
  }

  void _button() {
    final label = _buttons[_btn];
    if (label == _listLabel) {
      _toggleList();
    } else if (label.startsWith('Version')) {
      _verIndex = _versions.indexOf(_version ?? _versions.first).clamp(0, 99);
      _zone = _Zone.versions;
    } else if (_series) {
      final r = _resume;
      if (r == null) return _playEpisode(0, 0);
      for (var s = 0; s < _seasons.length; s++) {
        final eps = _list(_seasons[s]['episodes']);
        final e = eps.indexWhere(
            (e) => e['season'] == r['season'] && e['episode'] == r['episode']);
        if (e >= 0) {
          return _playEpisode(s, e,
              from: r['next'] == true ? 0 : (r['pos'] as num?) ?? 0);
        }
      }
      _playEpisode(0, 0);
    } else {
      _playMovie(restart: label == 'Börja om');
    }
  }

  Future<void> _run(GmVodPlay p) async {
    if (_opening) return;
    _opening = true;
    try {
      await GmVod.play(context, p);
    } finally {
      _opening = false;
      if (mounted) {
        _focus.requestFocus();
        unawaited(_load());
      }
    }
  }

  void _playMovie({required bool restart}) {
    final v = _version;
    if (v == null) return;
    final pos = _canResume && !restart ? (_position!['pos'] as num) : 0;
    _run(GmVodPlay(
      titleId: widget.card.id,
      series: false,
      id: '${v['id']}',
      ext: '${v['ext']}',
      title: _d?['title'] as String? ?? widget.card.title,
      subtitle: _versionName(v),
      poster: widget.card.poster,
      start: Duration(milliseconds: (pos * 1000).round()),
      duration: Duration(seconds: ((_d?['duration'] as num?) ?? 0).round()),
      service: '${v['service_name'] ?? ''}',
      version: '${v['quality_name'] ?? ''} · ${v['category'] ?? ''}',
    ));
  }

  GmVodPlay _episodePlay(Map<String, dynamic> e, {num from = 0}) {
    final v = GmVod.best(_list(e['versions']), _caps) ?? e;
    return GmVodPlay(
      titleId: widget.card.id,
      series: true,
      id: '${v['id']}',
      ext: '${v['ext']}',
      title: _d?['title'] as String? ?? widget.card.title,
      subtitle: 'S${e['season']} A${e['episode']} · ${e['title']}',
      poster: widget.card.poster,
      start: Duration(milliseconds: (from * 1000).round()),
      season: (e['season'] as num?)?.toInt(),
      episode: (e['episode'] as num?)?.toInt(),
      duration: Duration(seconds: ((e['duration'] as num?) ?? 0).round()),
      service: '${v['service_name'] ?? ''}',
      version: '${v['quality_name'] ?? ''} · ${v['category'] ?? ''}',
    );
  }

  void _playEpisode(int season, int index, {num? from}) {
    final all = [
      for (var s = season; s < _seasons.length; s++)
        ..._list(_seasons[s]['episodes']).skip(s == season ? index : 0)
    ];
    if (all.isEmpty) return;
    final e = all.first;
    // Ett påbörjat avsnitt fortsätter där man var; ett sett börjar om.
    final start = from ?? (e['watched'] == true ? 0 : (e['pos'] as num?) ?? 0);
    final first = _episodePlay(e, from: start);
    _run(GmVodPlay(
      titleId: first.titleId,
      series: true,
      id: first.id,
      ext: first.ext,
      title: first.title,
      subtitle: first.subtitle,
      poster: first.poster,
      start: first.start,
      season: first.season,
      episode: first.episode,
      duration: first.duration,
      service: first.service,
      version: first.version,
      next: [for (final n in all.skip(1)) _episodePlay(n)],
    ));
  }

  Future<void> _openSimilar() async {
    final nav = Navigator.of(context);
    final picked = await nav.push(MaterialPageRoute<Object?>(
        builder: (_) => GmVodDetail(card: _similar[_sim])));
    if (!mounted) return;
    if (picked is String) return nav.pop(picked);
    _focus.requestFocus();
  }

  void _back() {
    if (_zone == _Zone.versions) {
      setState(() => _zone = _Zone.buttons);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final d = _d;
    final card = d == null ? widget.card : GmVodCard(d);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _onKey,
        child: GmCanvas(
          child: Stack(children: [
            if (card.backdrop.isNotEmpty)
              Positioned(
                top: 0,
                right: 0,
                width: 1280,
                height: 720,
                child: GmImage(card.backdrop,
                    cacheWidth: 1280, alignment: Alignment.topCenter),
              ),
            const Positioned.fill(child: GmVodShade()),
            Positioned(
                left: _left,
                top: _series ? 56 : 60,
                width: 1000,
                child: GmVodHero(
                    card: card,
                    plotLines: 3,
                    kicker: !_series || d == null
                        ? ''
                        : [
                            'Serie',
                            if ('${d['service_name'] ?? ''}'.isNotEmpty)
                              '${d['service_name']}',
                            if (_seasons.isNotEmpty)
                              _seasons.length == 1
                                  ? '1 säsong'
                                  : '${_seasons.length} säsonger',
                          ].join(' · '))),
            if (d == null)
              Positioned(
                  left: _left,
                  top: 420,
                  child: Text(_error ?? 'Hämtar…',
                      style: gmStyle(26, color: gmSoft))),
            if (d != null)
              Positioned(
                  left: _left, top: _series ? 396 : 384, child: _buttonRow()),
            if (d != null && !_series) ..._movie(d),
            if (d != null && _series) ..._seriesBody(),
            if (_zone == _Zone.versions)
              Positioned(left: _left, top: 300, child: _versionPanel()),
            if (_notice != null)
              Positioned(
                  left: 0, right: 0, bottom: 36, child: GmNotice(_notice!)),
          ]),
        ),
      ),
    );
  }

  Widget _buttonRow() {
    final b = _buttons;
    final left = _canPlay ? _remaining : Duration.zero;
    return Row(children: [
      if (!_canPlay)
        Padding(
          padding: const EdgeInsets.only(right: 22),
          child: Text('Inget att spela just nu.',
              style: gmStyle(24, color: gmSoft)),
        ),
      for (var i = 0; i < b.length; i++)
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: GmVodButton(b[i],
              icon: b[i] == _listLabel
                  ? (_inList == true ? Icons.check : Icons.add)
                  : i == 0
                      ? Icons.play_arrow
                      : null,
              primary: i == 0 && _canPlay,
              focused: _zone == _Zone.buttons && i == _btn),
        ),
      if (left > const Duration(minutes: 1))
        Padding(
          padding: const EdgeInsets.only(left: 6),
          child: Text('Slutar ca ${gmEnds(left)} om du börjar nu',
              style: gmStyle(22, color: gmSoft)),
        ),
    ]);
  }

  List<Widget> _movie(Map<String, dynamic> d) {
    final cast = _list(d['cast']).take(8).toList();
    final sim = _similar;
    return [
      if (cast.isNotEmpty)
        Positioned(
          left: _left,
          top: 490,
          right: 0,
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Skådespelare',
                style: gmStyle(26, weight: FontWeight.w500, color: gmMuted)),
            const SizedBox(height: 12),
            Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (final c in cast)
                Padding(
                  padding: const EdgeInsets.only(right: 22),
                  child: SizedBox(
                    width: 180,
                    child: Row(children: [
                      ClipOval(
                        child: SizedBox(
                          width: 64,
                          height: 64,
                          child: GmImage(c['photo'] as String?,
                              cacheWidth: 64,
                              fallback: GmPlate('${c['name']}')),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${c['name']}',
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: gmStyle(18, weight: FontWeight.w600)),
                              if ('${c['role'] ?? ''}'.isNotEmpty)
                                Text('${c['role']}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: gmStyle(16, color: gmMuted)),
                            ]),
                      ),
                    ]),
                  ),
                ),
            ]),
          ]),
        ),
      if (sim.isNotEmpty)
        Positioned(
          left: _left,
          top: 650,
          right: 0,
          height: 420,
          child: Opacity(
            opacity: _zone == _Zone.similar ? 1 : .7,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Liknande titlar',
                  style: gmStyle(26, weight: FontWeight.w500, color: gmMuted)),
              const SizedBox(height: 12),
              SizedBox(
                height: 300,
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    maxWidth: 2600,
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (var i = _simFirst;
                              i < sim.length && i < _simFirst + 9;
                              i++)
                            Padding(
                              padding: const EdgeInsets.only(
                                  right: 26, top: 4, left: 2),
                              child: GmVodPoster(sim[i],
                                  focused: _zone == _Zone.similar && i == _sim),
                            ),
                        ]),
                  ),
                ),
              ),
            ]),
          ),
        ),
    ];
  }

  List<Widget> _seriesBody() {
    final seasons = _seasons;
    final eps = _episodes;
    final sim = _similar;
    final resume = _resume;
    return [
      Positioned(
        left: _left,
        top: 480,
        right: 0,
        height: 52,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.centerLeft,
            maxWidth: 6000,
            child: Row(children: [
              for (var i = (_season - 6).clamp(0, 999); i < seasons.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _Pill('${seasons[i]['name']}',
                      focused: _zone == _Zone.seasons && i == _season,
                      selected: i == _season,
                      small: true),
                ),
            ]),
          ),
        ),
      ),
      Positioned(
        left: _left,
        top: 552,
        right: 0,
        height: 330,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.topLeft,
            maxWidth: 3000,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              for (var i = _epFirst; i < eps.length && i < _epFirst + 6; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 24, top: 4, left: 2),
                  child: _episode(
                      eps[i],
                      _zone == _Zone.episodes && i == _ep,
                      resume != null &&
                          resume['season'] == eps[i]['season'] &&
                          resume['episode'] == eps[i]['episode']),
                ),
            ]),
          ),
        ),
      ),
      if (sim.isNotEmpty)
        Positioned(
          left: _left,
          top: 892,
          right: 0,
          height: 188,
          child: Opacity(
            opacity: _zone == _Zone.similar ? 1 : .7,
            child:
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('Eftersom du såg ${_d?['title'] ?? widget.card.title}',
                  maxLines: 1,
                  style: gmStyle(28, weight: FontWeight.w600, color: gmMuted)),
              const SizedBox(height: 12),
              SizedBox(
                height: 128,
                child: ClipRect(
                  child: OverflowBox(
                    alignment: Alignment.topLeft,
                    maxWidth: 2600,
                    child: Row(children: [
                      for (var i = _simFirst;
                          i < sim.length && i < _simFirst + 9;
                          i++)
                        Padding(
                          padding:
                              const EdgeInsets.only(right: 20, top: 2, left: 2),
                          child: Container(
                            width: 214,
                            height: 120,
                            foregroundDecoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(
                                  color: _zone == _Zone.similar && i == _sim
                                      ? gmText
                                      : Colors.transparent,
                                  width: 4),
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Stack(fit: StackFit.expand, children: [
                                GmImage(
                                    sim[i].backdrop.isEmpty
                                        ? sim[i].poster
                                        : sim[i].backdrop,
                                    cacheWidth: 214,
                                    fallback: GmPlate(sim[i].title)),
                                Positioned(
                                  left: 0,
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    padding:
                                        const EdgeInsets.fromLTRB(8, 14, 8, 6),
                                    decoration: const BoxDecoration(
                                      gradient: LinearGradient(
                                        begin: Alignment.topCenter,
                                        end: Alignment.bottomCenter,
                                        colors: [
                                          Color(0x0006101A),
                                          Color(0xE606101A)
                                        ],
                                      ),
                                    ),
                                    child: Text(sim[i].title,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: gmStyle(17,
                                            weight: FontWeight.w600)),
                                  ),
                                ),
                              ]),
                            ),
                          ),
                        ),
                    ]),
                  ),
                ),
              ),
            ]),
          ),
        ),
    ];
  }

  /// Avsnittskort 360 brett: bild 186 hög med bricka (Sett eller Fortsätt)
  /// och förloppsstapel, sedan nummer, längd, namn och kort handling.
  Widget _episode(Map<String, dynamic> e, bool focused, bool current) {
    final dur = (e['duration'] as num?) ?? 0;
    final pos = (e['pos'] as num?) ?? 0;
    final watched = e['watched'] == true;
    final image = '${e['image'] ?? ''}';
    final badge = watched
        ? '✓ Sett'
        : current
            ? 'Fortsätt'
            : '';
    return SizedBox(
      width: 360,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Opacity(
          opacity: watched && !focused ? .7 : 1,
          child: Container(
            height: 186,
            foregroundDecoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: focused ? gmText : Colors.transparent, width: 4),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Stack(fit: StackFit.expand, children: [
                GmImage(GmVod.abs(image),
                    cacheWidth: 360, fallback: GmPlate('${e['title']}')),
                if (badge.isNotEmpty)
                  Positioned(
                    top: 10,
                    left: 10,
                    child: GmTag(badge,
                        size: 16,
                        bold: true,
                        color: watched ? const Color(0xD906101A) : gmAccent,
                        textColor: watched ? gmText : const Color(0xFF06101A)),
                  ),
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: GmProgress(
                      watched
                          ? 1
                          : dur > 0
                              ? (pos / dur).clamp(0, 1).toDouble()
                              : 0,
                      radius: 0,
                      track: const Color(0x33FFFFFF)),
                ),
              ]),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('A${e['episode']}', style: gmStyle(20, weight: FontWeight.w700)),
          Text(dur > 0 ? gmVodDuration(dur) : '',
              style: gmStyle(20, color: const Color(0xFF9FB3C3))),
        ]),
        const SizedBox(height: 4),
        Text('${e['title']}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: gmStyle(22,
                weight: FontWeight.w600, color: focused ? gmAccent : gmText)),
        const SizedBox(height: 4),
        Text('${e['plot'] ?? ''}',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: gmStyle(18, color: gmMuted, height: 1.4)),
      ]),
    );
  }

  Widget _versionPanel() {
    // Åtta rader får plats: listan följer markeringen.
    final first = (_verIndex - 7).clamp(0, 999);
    return Container(
      width: 1640,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: gmPanel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: gmChipSolid, width: 2),
      ),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Välj version',
            style: gmStyle(26, weight: FontWeight.w600, color: gmMuted)),
        const SizedBox(height: 10),
        for (var i = first; i < _versions.length && i < first + 8; i++)
          _versionRow(_versions[i], i == _verIndex),
      ]),
    );
  }

  Widget _versionRow(Map<String, dynamic> v, bool focused) {
    final badges = gmVersionBadges(v, _caps);
    return Container(
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: focused ? gmFocusYellow : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(children: [
        SizedBox(
          width: 330,
          child: Text(
              '${v['id'] == _version?['id'] ? '✓ ' : ''}${_versionName(v)}',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: gmStyle(23,
                  weight: FontWeight.w600, color: focused ? gmInk : gmText)),
        ),
        Expanded(
          child: GmBadges([
            if (badges.isEmpty) '${v['ext']}'.toUpperCase(),
            ...badges,
            if (!_caps.plays(v)) 'Boxen kan troligen inte spela den',
          ], ink: focused),
        ),
      ]),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill(this.text,
      {required this.focused, this.selected = false, this.small = false});
  final String text;
  final bool focused;
  final bool selected;
  final bool small;

  @override
  Widget build(BuildContext context) => Container(
        height: small ? 48 : 56,
        padding: EdgeInsets.symmetric(horizontal: small ? 22 : 28),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: focused
              ? gmFocusYellow
              : selected
                  ? gmAccent
                  : Colors.transparent,
          borderRadius: BorderRadius.circular(40),
          border: Border.all(
              color: focused || selected
                  ? Colors.transparent
                  : const Color(0x59B9C9D6),
              width: 2),
        ),
        child: Text(text,
            style: gmStyle(small ? 20 : 25,
                weight: FontWeight.w600,
                color: focused || selected ? const Color(0xFF06101A) : gmSoft)),
      );
}
