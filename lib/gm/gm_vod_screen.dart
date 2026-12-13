// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: Filmer och Serier (samma upplägg som Barn och Sport).
//
//   Vald titel stort uppe till vänster med bakgrundsbild, sedan raderna
//   Fortsätt titta, Nytt, Tjänster (loggor utan ruta, OK öppnar tjänstens
//   sida), Populärt, Svenskt, 4K & Dolby Vision och en rad per genre.
//   Samma sida visar en tjänst när [service] är satt.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../services/viewer_profile_service.dart';
import 'gm_ui.dart';
import 'gm_vod.dart';
import 'gm_vod_detail.dart';

enum _Zone { rail, rows }

class GmVodScreen extends StatefulWidget {
  const GmVodScreen({super.key, required this.series, this.service});

  /// false = Filmer, true = Serier.
  final bool series;

  /// Bara den här tjänsten (sidan saknar då sidomeny; Bakåt går tillbaka).
  final GmVodService? service;

  @override
  State<GmVodScreen> createState() => _GmVodScreenState();
}

class _GmVodScreenState extends State<GmVodScreen> {
  static const _left = 150.0;
  static const _rowPitch = 370.0;

  final _focus = FocusNode(debugLabel: 'gm-vod');
  List<GmVodRow> _rows = const [];
  var _loading = true;
  String? _error;
  var _zone = _Zone.rows;
  late var _railIndex = gmRailIndexOf(_railId);
  var _sec = 0;
  final _index = <String, int>{};
  final _first = <String, int>{};
  var _opening = false;

  String get _railId => widget.series ? 'serier' : 'film';
  String get _kind => widget.series ? 'series' : 'movie';
  bool get _top => widget.service == null;

  @override
  void initState() {
    super.initState();
    GmVod.profile = context.read<ViewerProfileService>().active.name;
    _load();
    unawaited(GmVod.caps());
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final s = widget.service;
      final d = s == null
          ? await GmVod.home(_kind)
          : await GmVod.service(s.id, _kind);
      if (!mounted) return;
      setState(() {
        _rows = GmVodRow.parse(d['rows']);
        _loading = false;
        _error = null;
        if (_sec >= _rows.length) _sec = _rows.isEmpty ? 0 : _rows.length - 1;
        for (final r in _rows) {
          final i = (_index[r.id] ?? 0).clamp(0, r.length - 1);
          _index[r.id] = i;
          _show(r, i);
        }
        if (_rows.isEmpty && _top) _zone = _Zone.rail;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Katalogen gick inte att hämta från hubben.';
        if (_rows.isEmpty && _top) _zone = _Zone.rail;
      });
    }
  }

  int _per(GmVodRow r) => r.isServices ? 6 : 7;

  void _show(GmVodRow r, int i) {
    var first = _first[r.id] ?? 0;
    if (i < first) first = i;
    if (i > first + _per(r) - 1) first = i - _per(r) + 1;
    _first[r.id] = first < 0 ? 0 : first;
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
    if (_zone == _Zone.rail) {
      _railIndex = (_railIndex + dy).clamp(0, gmRailItems.length - 1);
      if (dx > 0 && _rows.isNotEmpty) _zone = _Zone.rows;
      if (ok) _railOk();
    } else if (_rows.isNotEmpty) {
      final r = _rows[_sec];
      final i = _index[r.id] ?? 0;
      if (dx < 0 && i == 0) {
        if (_top) _zone = _Zone.rail;
      } else if (dx != 0) {
        final j = (i + dx).clamp(0, r.length - 1);
        _index[r.id] = j;
        _show(r, j);
      }
      if (dy != 0) _sec = (_sec + dy).clamp(0, _rows.length - 1);
      if (ok) _open(r, i);
    }
    setState(() {});
    return KeyEventResult.handled;
  }

  void _railOk() {
    final id = gmRailItems[_railIndex].id;
    if (id == _railId) {
      if (_rows.isNotEmpty) _zone = _Zone.rows;
    } else {
      Navigator.of(context).pop(id);
    }
  }

  Future<void> _open(GmVodRow r, int i) async {
    if (_opening) return;
    _opening = true;
    final nav = Navigator.of(context);
    try {
      final picked = await nav.push(MaterialPageRoute<Object?>(
          builder: (_) => r.isServices
              ? GmVodScreen(series: widget.series, service: r.services[i])
              : GmVodDetail(card: r.cards[i])));
      if (!mounted) return;
      // Ett menyval gjort längre in skickas vidare till Live-start.
      if (picked is String) return nav.pop(picked);
      _focus.requestFocus();
      if (!r.isServices) unawaited(_load());
    } finally {
      _opening = false;
    }
  }

  void _back() {
    if (_top && _zone != _Zone.rail) {
      setState(() => _zone = _Zone.rail);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final row = _rows.isEmpty ? null : _rows[_sec];
    final card =
        row == null || row.isServices ? null : row.cards[_index[row.id] ?? 0];
    final svc = row != null && row.isServices
        ? row.services[_index[row.id] ?? 0]
        : null;
    final heading =
        widget.service?.name ?? (widget.series ? 'Serier' : 'Filmer');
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
            if (card != null && card.backdrop.isNotEmpty)
              Positioned(
                top: 0,
                right: 0,
                width: 1100,
                height: 620,
                child: GmImage(card.backdrop,
                    key: ValueKey(card.backdrop),
                    cacheWidth: 1100,
                    alignment: Alignment.topCenter),
              ),
            const Positioned.fill(child: GmVodShade()),
            Positioned(
                left: _left,
                top: 50,
                child: Text(
                    _top
                        ? heading
                        : '$heading · ${widget.series ? 'serier' : 'filmer'}',
                    style:
                        gmStyle(30, weight: FontWeight.w600, color: gmMuted))),
            if (card != null)
              Positioned(
                  left: _left,
                  top: 106,
                  width: 1000,
                  child: GmVodHero(card: card)),
            if (svc != null)
              Positioned(
                left: _left,
                top: 110,
                width: 1000,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(svc.name,
                          style: gmStyle(52,
                              weight: FontWeight.w700, color: gmAccent)),
                      const SizedBox(height: 8),
                      Text(
                          '${svc.count} ${widget.series ? 'serier' : 'filmer'} · OK öppnar tjänstens sida',
                          style: gmStyle(24, color: gmMuted)),
                    ]),
              ),
            if (_rows.isEmpty)
              Positioned(
                left: _left,
                top: 150,
                child: Text(
                    _loading
                        ? 'Hämtar ${widget.series ? 'serier' : 'filmer'}…'
                        : _error ?? 'Inget att visa här just nu.',
                    style: gmStyle(28, color: gmSoft)),
              ),
            for (var r = 0; r < 2 && _sec + r < _rows.length; r++)
              Positioned(
                left: _left - 20,
                right: 0,
                top: 392 + r * _rowPitch,
                height: _rowPitch,
                child: _row(_rows[_sec + r], r == 0),
              ),
            if (_top)
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: GmRail(
                  selected: _railId,
                  focused: _zone == _Zone.rail ? _railIndex : null,
                  profile: context.read<ViewerProfileService>().active.name,
                  onTap: (i) {
                    _railIndex = i;
                    _railOk();
                  },
                ),
              ),
          ]),
        ),
      ),
    );
  }

  Widget _row(GmVodRow r, bool here) {
    final first = _first[r.id] ?? 0;
    final focused = here && _zone == _Zone.rows ? _index[r.id] ?? 0 : -1;
    return Opacity(
      opacity: here ? 1 : .55,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Text(r.title,
              style: gmStyle(30, weight: FontWeight.w500, color: gmMuted)),
        ),
        const SizedBox(height: 12),
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: SizedBox(
            height: 300,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topLeft,
                maxWidth: 2600,
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = first;
                          i < r.length && i < first + _per(r) + 2;
                          i++)
                        Padding(
                          padding: EdgeInsets.only(
                              right: r.isServices ? 30 : 26, top: 4, left: 2),
                          child: r.isServices
                              ? GmVodServiceTile(r.services[i],
                                  focused: i == focused)
                              : GmVodPoster(r.cards[i], focused: i == focused),
                        ),
                    ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }
}

/// Vald titel: namn, år, längd, betyg, genre och handling.
class GmVodHero extends StatelessWidget {
  const GmVodHero({super.key, required this.card, this.plotLines = 3});
  final GmVodCard card;
  final int plotLines;

  @override
  Widget build(BuildContext context) {
    final resume = card.resume;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(card.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: gmStyle(52, weight: FontWeight.w700, color: gmAccent)),
      const SizedBox(height: 8),
      Text(card.meta,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: gmStyle(24, color: gmMuted)),
      const SizedBox(height: 12),
      Row(children: [
        if (card.quality.isNotEmpty && card.quality != 'HD') ...[
          GmTag(gmVodQuality(card.quality),
              color: gmPast, textColor: gmInk, bold: true),
          const SizedBox(width: 10),
        ],
        GmTag(card.isSeries ? 'Serie' : 'Film'),
        if (resume != null) ...[
          const SizedBox(width: 10),
          GmTag(card.isSeries
              ? 'Fortsätt ${resume['label']}'
              : 'Fortsätt från ${gmVodDuration((resume['pos'] as num?) ?? 0)}'),
        ],
      ]),
      const SizedBox(height: 12),
      SizedBox(
        width: 860,
        child: Text(card.plot,
            maxLines: plotLines,
            overflow: TextOverflow.ellipsis,
            style: gmStyle(22, color: gmSoft, height: 1.4)),
      ),
    ]);
  }
}

/// "4K DV" -> "4K Dolby Vision".
String gmVodQuality(String q) => q == '4K DV' ? '4K Dolby Vision' : q;

/// Affisch med namn under; markerad får vit ram.
class GmVodPoster extends StatelessWidget {
  const GmVodPoster(this.card, {super.key, required this.focused});
  final GmVodCard card;
  final bool focused;

  static const width = 190.0;

  @override
  Widget build(BuildContext context) {
    final resume = card.resume;
    final pos = (resume?['pos'] as num?)?.toDouble() ?? 0;
    final dur = (resume?['dur'] as num?)?.toDouble() ?? 0;
    return SizedBox(
      width: width,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          height: 258,
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: focused ? gmText : Colors.transparent, width: 4),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(fit: StackFit.expand, children: [
              GmImage(card.poster,
                  cacheWidth: 190, fallback: _NamePlate(card.title)),
              if (card.quality.startsWith('4K') || card.quality == '8K')
                Positioned(
                    top: 10,
                    left: 10,
                    child: GmTag(
                        card.quality == '4K DV' ? '4K DV' : card.quality,
                        size: 15,
                        color: gmPast,
                        textColor: gmInk,
                        bold: true)),
              if (resume != null && dur > 0)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: GmProgress((pos / dur).clamp(0, 1),
                      radius: 0, track: const Color(0x66000000)),
                ),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        Text(
            resume != null && card.isSeries
                ? '${resume['label']} · ${card.title}'
                : card.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: gmStyle(20,
                weight: focused ? FontWeight.w600 : FontWeight.w400,
                color: focused ? gmAccent : gmMuted)),
      ]),
    );
  }
}

class _NamePlate extends StatelessWidget {
  const _NamePlate(this.title);
  final String title;

  @override
  Widget build(BuildContext context) => Stack(fit: StackFit.expand, children: [
        GmPlate(title),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Align(
            alignment: Alignment.bottomLeft,
            child: Text(title,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(20, weight: FontWeight.w600)),
          ),
        ),
      ]);
}

/// Tjänstens logga utan ruta (vit); markerad får turkos list under.
class GmVodServiceTile extends StatelessWidget {
  const GmVodServiceTile(this.service, {super.key, required this.focused});
  final GmVodService service;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final name = Text(service.name,
        maxLines: 2,
        textAlign: TextAlign.center,
        overflow: TextOverflow.ellipsis,
        style: gmStyle(30, weight: FontWeight.w700));
    return SizedBox(
      width: 240,
      child: Column(children: [
        const SizedBox(height: 40),
        SizedBox(
          height: 96,
          child: Opacity(
            opacity: focused ? 1 : .72,
            child: Center(
              child: service.logo.isEmpty
                  ? name
                  : ColorFiltered(
                      colorFilter:
                          const ColorFilter.mode(gmText, BlendMode.srcIn),
                      child: GmImage(service.logo,
                          fit: BoxFit.contain, cacheWidth: 240, fallback: name),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 22),
        Container(
          height: 5,
          width: 150,
          decoration: BoxDecoration(
            color: focused ? gmAccent : Colors.transparent,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(height: 14),
        Text('${service.count}', style: gmStyle(19, color: gmMuted)),
      ]),
    );
  }
}

/// Toning över bakgrundsbilden (samma som Barn och Sport).
class GmVodShade extends StatelessWidget {
  const GmVodShade({super.key});

  @override
  Widget build(BuildContext context) => const Stack(
        fit: StackFit.expand,
        children: [
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [gmBg, Color(0x9906101A), Color(0x3306101A)],
                stops: [.42, .7, 1],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.bottomCenter,
                end: Alignment.topCenter,
                colors: [gmBg, Color(0x0006101A)],
                stops: [.46, .8],
              ),
            ),
          ),
        ],
      );
}
