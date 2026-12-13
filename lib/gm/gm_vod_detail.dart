// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: detaljsidan för en film eller serie.
//
//   Film: Spela / Fortsätt från X min, Börja om, versionsval (bästa versionen
//   boxen kan spela är förvald), skådespelare och liknande titlar.
//   Serie: Fortsätt S2 A5, säsongsval och avsnittslista med bild, längd och
//   sett-markering. Nästa avsnitt startar av sig självt i spelaren.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'gm_ui.dart';
import 'gm_vod.dart';
import 'gm_vod_screen.dart';

enum _Zone { buttons, seasons, episodes, similar, versions }

class GmVodDetail extends StatefulWidget {
  const GmVodDetail({super.key, required this.card});
  final GmVodCard card;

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

  bool get _series => widget.card.isSeries;

  @override
  void initState() {
    super.initState();
    _load(first: true);
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Future<void> _load({bool first = false}) async {
    try {
      final caps = await GmVod.caps();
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
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'Titeln gick inte att hämta.');
    }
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

  List<String> get _buttons {
    if (_d == null) return const [];
    if (_series) {
      final r = _resume;
      if (_seasons.isEmpty) return const [];
      return [r != null ? '▶  Fortsätt ${r['label']}' : '▶  Spela S1 A1'];
    }
    if (_versions.isEmpty) return const [];
    final v = _version;
    return [
      _canResume
          ? '▶  Fortsätt från ${gmVodDuration((_position!['pos'] as num))}'
          : '▶  Spela',
      if (_canResume) 'Börja om',
      if (_versions.length > 1) 'Version: ${v == null ? '' : _versionName(v)}',
    ];
  }

  String _versionName(Map<String, dynamic> v) =>
      '${gmVodQuality(v['quality'] as String? ?? '')} · ${v['service_name'] ?? ''}';

  String _versionInfo(Map<String, dynamic> v) {
    final video = v['video'] as Map<String, dynamic>?;
    final audio = v['audio'] as Map<String, dynamic>?;
    final hdr = switch (video?['hdr']) {
      'dv' => ' Dolby Vision',
      'hdr10' => ' HDR10',
      'hlg' => ' HLG',
      _ => ''
    };
    return [
      if (video != null)
        '${'${video['codec']}'.toUpperCase()} ${video['width']}×${video['height']}$hdr',
      if (audio != null)
        '${'${audio['codec']}'.toUpperCase()} ${audio['channels'] ?? ''} kan.',
      '${v['ext']}'.toUpperCase(),
      if (!_caps.plays(v)) 'boxen kan troligen inte spela den',
    ].join(' · ');
  }

  void _showEp() {
    if (_ep < _epFirst) _epFirst = _ep;
    if (_ep > _epFirst + 2) _epFirst = _ep - 2;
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
        if (dy < 0 && _ep == 0) {
          _zone = _seasons.length > 1 ? _Zone.seasons : _Zone.buttons;
        } else if (dy != 0) {
          _ep = (_ep + dy).clamp(0, _episodes.length - 1);
          _showEp();
        }
        if (ok && _episodes.isNotEmpty) _playEpisode(_season, _ep);
      case _Zone.similar:
        if (dx != 0) {
          _sim = (_sim + dx).clamp(0, _similar.length - 1);
          _showSim();
        }
        if (dy < 0) _zone = _Zone.buttons;
        if (ok) _openSimilar();
    }
    setState(() {});
    return KeyEventResult.handled;
  }

  void _button() {
    final label = _buttons[_btn];
    if (label.startsWith('Version')) {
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
                top: 60,
                width: 1000,
                child: GmVodHero(card: card, plotLines: _series ? 3 : 4)),
            if (d == null)
              Positioned(
                  left: _left,
                  top: 420,
                  child: Text(_error ?? 'Hämtar…',
                      style: gmStyle(26, color: gmSoft))),
            if (d != null)
              Positioned(
                  left: _left, top: _series ? 362 : 398, child: _buttonRow()),
            if (d != null && !_series) ..._movie(d),
            if (d != null && _series) ..._seriesBody(),
            if (_zone == _Zone.versions)
              Positioned(left: _left, top: 300, child: _versionPanel()),
          ]),
        ),
      ),
    );
  }

  Widget _buttonRow() {
    final b = _buttons;
    if (b.isEmpty) {
      return Text('Inget att spela just nu.',
          style: gmStyle(24, color: gmSoft));
    }
    return Row(children: [
      for (var i = 0; i < b.length; i++)
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: _Pill(b[i],
              focused: _zone == _Zone.buttons && i == _btn, primary: i == 0),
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
    return [
      Positioned(
        left: _left,
        top: 448,
        right: 0,
        height: 56,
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
      for (var r = 0; r < 4 && _epFirst + r < eps.length; r++)
        Positioned(
          left: _left,
          top: 524.0 + r * 172,
          width: 1500,
          height: 160,
          child: _episode(eps[_epFirst + r],
              _zone == _Zone.episodes && _epFirst + r == _ep),
        ),
    ];
  }

  Widget _episode(Map<String, dynamic> e, bool focused) {
    final dur = (e['duration'] as num?) ?? 0;
    final pos = (e['pos'] as num?) ?? 0;
    final watched = e['watched'] == true;
    final image = '${e['image'] ?? ''}';
    return Container(
      decoration: BoxDecoration(
        color: focused ? gmChipSolid : const Color(0x66102030),
        borderRadius: BorderRadius.circular(14),
        border:
            Border.all(color: focused ? gmText : Colors.transparent, width: 3),
      ),
      padding: const EdgeInsets.all(10),
      child: Row(children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            width: 240,
            height: 135,
            child: Stack(fit: StackFit.expand, children: [
              GmImage(GmVod.abs(image),
                  cacheWidth: 240, fallback: GmPlate('${e['title']}')),
              if (!watched && pos > 0 && dur > 0)
                Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: GmProgress((pos / dur).clamp(0, 1).toDouble(),
                        radius: 0, track: const Color(0x66000000))),
            ]),
          ),
        ),
        const SizedBox(width: 22),
        Expanded(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Row(children: [
                  Flexible(
                    child: Text('${e['episode']}. ${e['title']}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: gmStyle(26,
                            weight: FontWeight.w600,
                            color: focused ? gmText : gmAccent)),
                  ),
                  const SizedBox(width: 14),
                  if (dur > 0)
                    Text(gmVodDuration(dur),
                        style: gmStyle(20, color: gmMuted)),
                  if (watched) ...[
                    const SizedBox(width: 14),
                    const Icon(Icons.check_circle, color: gmAccent, size: 26),
                    const SizedBox(width: 6),
                    Text('Sett', style: gmStyle(20, color: gmAccent)),
                  ],
                ]),
                const SizedBox(height: 8),
                Text('${e['plot'] ?? ''}',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: gmStyle(20, color: gmSoft, height: 1.35)),
              ]),
        ),
      ]),
    );
  }

  Widget _versionPanel() => Container(
        width: 900,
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
          for (var i = 0; i < _versions.length && i < 8; i++)
            Container(
              margin: const EdgeInsets.only(top: 6),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              decoration: BoxDecoration(
                color: i == _verIndex ? gmFocusYellow : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(children: [
                SizedBox(
                  width: 380,
                  child: Text(
                      '${_versions[i] == _version ? '✓ ' : ''}${_versionName(_versions[i])}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: gmStyle(23,
                          weight: FontWeight.w600,
                          color: i == _verIndex ? gmInk : gmText)),
                ),
                Expanded(
                  child: Text(_versionInfo(_versions[i]),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          gmStyle(19, color: i == _verIndex ? gmInk : gmMuted)),
                ),
              ]),
            ),
        ]),
      );
}

class _Pill extends StatelessWidget {
  const _Pill(this.text,
      {required this.focused,
      this.primary = false,
      this.selected = false,
      this.small = false});
  final String text;
  final bool focused;
  final bool primary;
  final bool selected;
  final bool small;

  @override
  Widget build(BuildContext context) => Container(
        padding: EdgeInsets.symmetric(
            horizontal: small ? 20 : 28, vertical: small ? 9 : 13),
        decoration: BoxDecoration(
          color: focused
              ? gmFocusYellow
              : primary || selected
                  ? gmChipSolid
                  : const Color(0x99203A52),
          borderRadius: BorderRadius.circular(40),
        ),
        child: Text(text,
            style: gmStyle(small ? 21 : 25,
                weight: FontWeight.w600, color: focused ? gmInk : gmText)),
      );
}
