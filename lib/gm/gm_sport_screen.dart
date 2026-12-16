// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: Sport och PPV (designens Sport- och PPV-skärmar, Moonfin GM:s
// gm_sport_screen som förlaga för upplägget). Data ur hubbens sports.json och
// health.json; uppspelning genom Vespers egen lista.
//
//   Överst sporterna (filtrerar allt nedanför), valt event stort uppe till
//   vänster, sedan rader: Pågår nu · Startar snart · Senare i dag · I morgon
//   (och följande dagar) · Tidigare i dag · Sportkanaler · Fungerar inte just
//   nu. Tomma rader visas inte. PPV-sidan visar bara PPV-event.
//
// Raderna ritas utan rullningslistor; skärmen håller själv markeringen.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/channel.dart';
import '../services/playlist_manager.dart';
import '../services/viewer_profile_service.dart';
import 'gm_hub.dart';
import 'gm_play.dart';
import 'gm_region.dart';
import 'gm_ui.dart';

class _Section {
  _Section(this.title, this.events);
  final String title;
  final List<GmSportEvent> events;
}

enum _Zone { rail, pills, rows }

const _weekdays = [
  'Måndag',
  'Tisdag',
  'Onsdag',
  'Torsdag',
  'Fredag',
  'Lördag',
  'Söndag'
];

class GmSportScreen extends StatefulWidget {
  const GmSportScreen({super.key, this.ppvOnly = false});
  final bool ppvOnly;

  @override
  State<GmSportScreen> createState() => _GmSportScreenState();
}

class _GmSportScreenState extends State<GmSportScreen> {
  static const _cardW = 340.0;
  static const _pitch = _cardW + 28;
  static const _perRow = 4;
  static const _left = 150.0;

  final _focus = FocusNode(debugLabel: 'gm-sport');
  GmSports? _data;
  String? _error;
  List<_Section> _sections = const [];
  List<String> _sports = const ['Alla'];
  var _sport = 0;
  var _pillFirst = 0;
  var _zone = _Zone.rows;
  late var _railIndex = gmRailIndexOf(widget.ppvOnly ? 'ppv' : 'sport');
  var _sec = 0;
  final _index = <String, int>{};
  final _first = <String, int>{};

  // Kanalväljaren.
  GmSportEvent? _pick;
  var _pickIndex = 0;
  var _reporting = false;

  Timer? _tick;
  Timer? _reload;
  String? _notice;
  Timer? _noticeTimer;
  var _opening = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(_build);
    });
    _reload =
        Timer.periodic(const Duration(minutes: 5), (_) => _load(force: true));
    GmRegion.changed.addListener(_regionChanged);
    _load();
  }

  void _regionChanged() => _load(force: true);

  @override
  void dispose() {
    GmRegion.changed.removeListener(_regionChanged);
    _tick?.cancel();
    _reload?.cancel();
    _noticeTimer?.cancel();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _load({bool force = false}) async {
    try {
      final data = await GmHub.instance.sports(force: force);
      if (!mounted) return;
      setState(() {
        _data = data;
        _error = null;
        _build();
      });
    } catch (_) {
      if (!mounted) return;
      setState(() => _error = 'Hubben svarar inte just nu.');
    }
  }

  /// Delar upp eventen i rader efter klockan nu.
  void _build() {
    final data = _data;
    if (data == null) return;
    final now = DateTime.now();
    final all = [
      for (final e in data.events)
        if (!widget.ppvOnly || e.ppv) e
    ];
    final names = [
      for (final s in data.sports)
        if (all.any((e) => e.sport == s)) s
    ];
    for (final e in all) {
      if (!names.contains(e.sport)) names.add(e.sport);
    }
    final picked = _sport < _sports.length ? _sports[_sport] : 'Alla';
    final leagues = widget.ppvOnly ? const <GmLeague>[] : GmRegion.leagues;
    _sports = ['Alla', for (final l in leagues) l.name, ...names];
    _sport = _sports.indexOf(picked).clamp(0, _sports.length - 1);
    final want = _sport == 0 ? null : _sports[_sport];
    final league = leagues.where((l) => l.name == want).firstOrNull;

    final today = DateTime(now.year, now.month, now.day);
    final soon = now.add(const Duration(hours: 3));
    final live = <GmSportEvent>[],
        starting = <GmSportEvent>[],
        later = <GmSportEvent>[],
        past = <GmSportEvent>[],
        filler = <GmSportEvent>[],
        broken = <GmSportEvent>[];
    final days = <DateTime, List<GmSportEvent>>{};
    for (final e in all) {
      if (league != null ? !league.has(e) : want != null && e.sport != want) {
        continue;
      }
      final state = e.stateAt(now);
      if (e.filler) {
        if (state == GmEventState.live) filler.add(e);
        continue;
      }
      if (state != GmEventState.past && e.brokenAt(now)) {
        broken.add(e);
        continue;
      }
      switch (state) {
        case GmEventState.live:
          live.add(e);
        case GmEventState.past:
          if (!e.start.isBefore(today)) past.add(e);
        case GmEventState.upcoming:
          final day = DateTime(e.start.year, e.start.month, e.start.day);
          if (e.start.isBefore(soon)) {
            starting.add(e);
          } else if (day == today) {
            later.add(e);
          } else {
            (days[day] ??= []).add(e);
          }
      }
    }
    int byStart(GmSportEvent a, GmSportEvent b) => a.start.compareTo(b.start);
    final dayKeys = days.keys.toList()..sort();
    _sections = [
      if (live.isNotEmpty) _Section('Pågår nu', live..sort(byStart)),
      if (starting.isNotEmpty)
        _Section('Startar snart', starting..sort(byStart)),
      if (later.isNotEmpty) _Section('Senare i dag', later..sort(byStart)),
      for (final d in dayKeys)
        _Section(
            d.difference(today).inHours <= 36
                ? 'I morgon'
                : '${_weekdays[d.weekday - 1]} ${d.day}/${d.month}',
            days[d]!..sort(byStart)),
      if (past.isNotEmpty)
        _Section('Tidigare i dag', past..sort((a, b) => byStart(b, a))),
      if (filler.isNotEmpty) _Section('Sportkanaler', filler..sort(byStart)),
      if (broken.isNotEmpty)
        _Section('Fungerar inte just nu', broken..sort(byStart)),
    ];
    if (_sec >= _sections.length) {
      _sec = _sections.isEmpty ? 0 : _sections.length - 1;
    }
    for (final s in _sections) {
      final i = (_index[s.title] ?? 0).clamp(0, s.events.length - 1);
      _index[s.title] = i;
      _show(s.title, i);
    }
    if (_zone == _Zone.rows && _sections.isEmpty) _zone = _Zone.pills;
  }

  void _show(String title, int i) {
    var first = _first[title] ?? 0;
    if (i < first) first = i;
    if (i > first + _perRow - 1) first = i - _perRow + 1;
    _first[title] = first < 0 ? 0 : first;
  }

  GmSportEvent? get _event {
    if (_sections.isEmpty) return null;
    final s = _sections[_sec];
    return s.events[_index[s.title] ?? 0];
  }

  void _say(String text) {
    _noticeTimer?.cancel();
    setState(() => _notice = text);
    _noticeTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _notice = null);
    });
  }

  // ---------- Fjärrkontroll ----------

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
    final pick = _pick;
    if (pick != null) {
      final n = pick.channels.length + (_reporting ? 0 : 1);
      _pickIndex = (_pickIndex + dy).clamp(0, n - 1);
      if (ok) _pickOk(pick);
      setState(() {});
      return KeyEventResult.handled;
    }
    switch (_zone) {
      case _Zone.rail:
        _railIndex = (_railIndex + dy).clamp(0, gmRailItems.length - 1);
        if (dx > 0) _zone = _sections.isEmpty ? _Zone.pills : _Zone.rows;
        if (ok) _railOk();
      case _Zone.pills:
        if (dx < 0 && _sport == 0) {
          _zone = _Zone.rail;
        } else if (dx != 0) {
          _sport = (_sport + dx).clamp(0, _sports.length - 1);
          if (_sport < _pillFirst) _pillFirst = _sport;
          if (_sport > _pillFirst + 7) _pillFirst = _sport - 7;
          _sec = 0;
          _index.clear();
          _first.clear();
          _build();
          _zone = _Zone.pills;
        }
        if (dy > 0 && _sections.isNotEmpty) _zone = _Zone.rows;
      case _Zone.rows:
        final s = _sections[_sec];
        final i = _index[s.title] ?? 0;
        if (dx < 0 && i == 0) {
          _zone = _Zone.rail;
        } else if (dx != 0) {
          final j = (i + dx).clamp(0, s.events.length - 1);
          _index[s.title] = j;
          _show(s.title, j);
        }
        if (dy < 0 && _sec == 0) _zone = _Zone.pills;
        if (dy != 0 && _zone == _Zone.rows) {
          _sec = (_sec + dy).clamp(0, _sections.length - 1);
        }
        if (ok) _open(s.events[i]);
    }
    setState(() {});
    return KeyEventResult.handled;
  }

  void _railOk() {
    final id = gmRailItems[_railIndex].id;
    if (id == (widget.ppvOnly ? 'ppv' : 'sport')) {
      _zone = _sections.isEmpty ? _Zone.pills : _Zone.rows;
    } else {
      Navigator.of(context).pop(id);
    }
  }

  void _open(GmSportEvent e) {
    if (e.channels.length == 1) {
      _play(e, e.channels.first);
    } else if (e.channels.isNotEmpty) {
      _pick = e;
      _reporting = false;
      final good = e.channels.indexWhere((c) => c.healthy != false);
      _pickIndex = good < 0 ? 0 : good;
    }
  }

  void _pickOk(GmSportEvent e) {
    if (_pickIndex >= e.channels.length) {
      _reporting = true;
      _pickIndex = 0;
      return;
    }
    final ref = e.channels[_pickIndex];
    if (_reporting) {
      _pick = null;
      GmHub.instance.reportBroken(ref.token).then((ok) {
        if (!mounted) return;
        _say(ok
            ? '${ref.name} är rapporterad som trasig.'
            : 'Rapporten gick inte fram till hubben.');
        setState(_build);
      });
      return;
    }
    _pick = null;
    _play(e, ref);
  }

  Future<void> _play(GmSportEvent e, GmChannelRef ref) async {
    if (_opening) return;
    final now = DateTime.now();
    final all = context.read<PlaylistManager>().visibleChannels(category: 'tv');
    final channel = GmHub.find(ref, all);
    if (channel == null) {
      _say('Hittar inte ${ref.name} i listan.');
      return;
    }
    final state = e.stateAt(now);
    if (state == GmEventState.upcoming &&
        e.start.difference(now) > const Duration(minutes: 15)) {
      _say('${e.title} börjar ${gmDayLabel(e.start, now).toLowerCase()} '
          '${gmClock(e.start)} på ${ref.name}.');
      return;
    }
    final past = state == GmEventState.past;
    if (past && !_replay(channel, e, now)) {
      _say('${ref.name} har ingen catch-up för sändningen.');
      return;
    }
    _opening = true;
    final list = <Channel>[
      for (final c in e.channels)
        if (GmHub.find(c, all) case final Channel found) found
    ];
    try {
      if (past) {
        await gmPlayCatchup(context, channel, e.start, list);
      } else {
        await gmPlayLive(context, channel, list);
      }
    } finally {
      _opening = false;
      if (mounted) {
        _focus.requestFocus();
        setState(_build);
      }
    }
  }

  bool _replay(Channel c, GmSportEvent e, DateTime now) =>
      c.hasCatchup &&
      e.start.isAfter(now.subtract(Duration(days: c.catchupDays)));

  /// Finns sändningen i någon av kanalernas arkiv?
  bool _hasReplay(GmSportEvent e, List<Channel> all, DateTime now) {
    for (final ref in e.channels) {
      final c = GmHub.find(ref, all);
      if (c != null && _replay(c, e, now)) return true;
    }
    return false;
  }

  void _back() {
    if (_pick != null) {
      setState(() => _pick = null);
    } else if (_zone != _Zone.rail) {
      setState(() => _zone = _Zone.rail);
    } else {
      Navigator.of(context).pop();
    }
  }

  // ---------- Utseende ----------

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final e = _event;
    final all = context.read<PlaylistManager>().visibleChannels(category: 'tv');
    final profile = context.read<ViewerProfileService>().active.name;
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
            if (e != null && e.image.isNotEmpty)
              Positioned(
                top: 0,
                right: 0,
                width: 1100,
                height: 560,
                child: GmImage(e.image,
                    cacheWidth: 1100, alignment: Alignment.topCenter),
              ),
            const Positioned.fill(child: _Shade()),
            Positioned(left: _left, top: 44, right: 40, child: _pills()),
            if (e != null)
              Positioned(
                  left: _left, top: 124, width: 1000, child: _hero(e, now)),
            if (_data == null || _sections.isEmpty)
              Positioned(
                left: _left,
                top: 150,
                child: Text(
                    _error ??
                        (_data == null
                            ? 'Hämtar sändningar…'
                            : widget.ppvOnly
                                ? 'Inga PPV-event just nu.'
                                : _sport > 0
                                    ? 'Inga sändningar i ${_sports[_sport]} de närmaste dagarna.'
                                    : 'Inga sändningar att visa.'),
                    style: gmStyle(28, color: gmSoft)),
              ),
            for (var r = 0; r < 2 && _sec + r < _sections.length; r++)
              Positioned(
                left: _left - 20,
                right: 0,
                top: 430 + r * 330,
                height: 320,
                child: _row(_sections[_sec + r], r == 0, all, now),
              ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: GmRail(
                selected: widget.ppvOnly ? 'ppv' : 'sport',
                focused: _zone == _Zone.rail ? _railIndex : null,
                profile: profile,
                onTap: (i) {
                  _railIndex = i;
                  _railOk();
                },
              ),
            ),
            if (_pick != null) Positioned.fill(child: _picker(_pick!)),
            if (_notice != null)
              Positioned(
                  left: 0, right: 0, bottom: 30, child: GmNotice(_notice!)),
          ]),
        ),
      ),
    );
  }

  Widget _pills() {
    final end = (_pillFirst + 9).clamp(0, _sports.length);
    return Row(children: [
      for (var i = _pillFirst; i < end; i++)
        Container(
          margin: const EdgeInsets.only(right: 12),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
          decoration: BoxDecoration(
            color: _zone == _Zone.pills && _sport == i
                ? gmFocusYellow
                : _sport == i
                    ? gmAccent
                    : gmChip,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Text(_sports[i],
              softWrap: false,
              style: gmStyle(22,
                  weight: FontWeight.w600,
                  color: _sport == i ? gmInk : gmText)),
        ),
    ]);
  }

  Widget _hero(GmSportEvent e, DateTime now) {
    final state = e.stateAt(now);
    final broken = state != GmEventState.past && e.brokenAt(now);
    final names = e.channels.map((c) => c.name).toSet().join(' · ');
    final when = '${gmDayLabel(e.start, now)} ${gmClock(e.start)} – '
        '${gmClock(e.stop)}';
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(e.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: gmStyle(52, weight: FontWeight.w700, color: gmAccent)),
      const SizedBox(height: 8),
      Text('$when · $names',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: gmStyle(24, color: gmMuted)),
      const SizedBox(height: 12),
      Row(children: [
        if (broken)
          const GmTag('Fungerar inte just nu', color: gmLive, bold: true)
        else if (state == GmEventState.live)
          const GmTag.live()
        else if (state == GmEventState.upcoming)
          GmTag('Börjar ${gmIn(e.start, now)}')
        else
          const GmTag('Sänt'),
        const SizedBox(width: 10),
        GmTag(e.sport),
        if (e.league.isNotEmpty) ...[
          const SizedBox(width: 10),
          GmTag(e.league)
        ],
        if (e.ppv) ...[const SizedBox(width: 10), const GmTag('PPV')],
        if (state == GmEventState.live) ...[
          const SizedBox(width: 18),
          SizedBox(
              width: 260,
              child: GmProgress(gmProgressOf(e.start, e.stop, now), height: 8)),
          const SizedBox(width: 12),
          Text(gmLeft(e.stop, now), style: gmStyle(21, color: gmSoft)),
        ],
      ]),
      const SizedBox(height: 12),
      SizedBox(
        width: 860,
        child: Text(e.desc,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: gmStyle(22, color: gmSoft, height: 1.4)),
      ),
    ]);
  }

  Widget _row(_Section s, bool here, List<Channel> all, DateTime now) {
    final first = _first[s.title] ?? 0;
    final focused = here && _zone == _Zone.rows ? _index[s.title] ?? 0 : -1;
    return Opacity(
      opacity: here ? 1 : .55,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Text('${s.title} · ${s.events.length}',
              style: gmStyle(30, weight: FontWeight.w500, color: gmMuted)),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: SizedBox(
            height: 262,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topLeft,
                maxWidth: 2400,
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = first;
                          i < s.events.length && i < first + _perRow + 2;
                          i++)
                        Padding(
                          padding:
                              const EdgeInsets.only(right: _pitch - _cardW),
                          child: GmEventCard(s.events[i],
                              now: now,
                              focused: i == focused,
                              replay: s.events[i].stateAt(now) ==
                                      GmEventState.past &&
                                  _hasReplay(s.events[i], all, now)),
                        ),
                    ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _picker(GmSportEvent e) {
    return ColoredBox(
      color: const Color(0xB306101A),
      child: Center(
        child: Container(
          width: 760,
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
              color: gmPanel,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: gmChipSolid, width: 2)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(_reporting ? 'Vilken kanal fungerar inte?' : e.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(30, weight: FontWeight.w700, color: gmAccent)),
            const SizedBox(height: 6),
            Text(
                _reporting
                    ? 'OK rapporterar kanalen till hubben.'
                    : 'Välj kanal',
                style: gmStyle(21, color: gmMuted)),
            const SizedBox(height: 14),
            for (var i = 0; i < e.channels.length; i++)
              _pickRow(
                  '${switch (e.channels[i].healthy) {
                    true => '✓',
                    false => '✕',
                    null => '○'
                  }}  ${e.channels[i].name}'
                  '${GmRegion.badge(e) == null ? '' : ' · ${e.channels[i].country}'}',
                  switch (e.channels[i].healthy) {
                    true => 'fungerar',
                    false => 'fungerar inte',
                    null => 'okänd'
                  },
                  i == _pickIndex),
            if (!_reporting)
              _pickRow('Rapportera att en kanal inte fungerar', '',
                  _pickIndex == e.channels.length),
          ]),
        ),
      ),
    );
  }

  Widget _pickRow(String text, String trailing, bool focused) => Container(
        width: double.infinity,
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        decoration: BoxDecoration(
            color: focused ? gmFocusYellow : gmChip,
            borderRadius: BorderRadius.circular(10)),
        child: Row(children: [
          Expanded(
            child: Text(text,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(24,
                    weight: FontWeight.w600, color: focused ? gmInk : gmText)),
          ),
          Text(trailing, style: gmStyle(20, color: focused ? gmInk : gmMuted)),
        ]),
      );
}

class _Shade extends StatelessWidget {
  const _Shade();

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
                stops: [.5, .8],
              ),
            ),
          ),
        ],
      );
}

/// Eventkort: programbilden om den finns, annars kanalens logga utan ruta.
class GmEventCard extends StatelessWidget {
  const GmEventCard(this.e,
      {super.key,
      required this.now,
      required this.focused,
      required this.replay});
  final GmSportEvent e;
  final DateTime now;
  final bool focused;
  final bool replay;

  @override
  Widget build(BuildContext context) {
    final state = e.stateAt(now);
    final ch = e.channels.isEmpty ? null : e.channels.first;
    final names = e.channels.length > 1
        ? '${ch!.name} +${e.channels.length - 1}'
        : ch?.name ?? '';
    final meta = switch (state) {
      GmEventState.live => '${gmClock(e.start)}–${gmClock(e.stop)} · '
          '${gmLeft(e.stop, now)}',
      GmEventState.upcoming =>
        e.start.difference(now) < const Duration(hours: 3)
            ? '${gmClock(e.start)} · ${gmIn(e.start, now)}'
            : '${gmDayLabel(e.start, now)} ${gmClock(e.start)}',
      GmEventState.past => '${gmClock(e.start)}–${gmClock(e.stop)}',
    };
    return SizedBox(
      width: 340,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          height: 172,
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: focused ? gmText : Colors.transparent, width: 4),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(fit: StackFit.expand, children: [
              if (e.image.isNotEmpty)
                GmImage(e.image, cacheWidth: 340, fallback: GmPlate(e.sport))
              else ...[
                GmPlate(e.sport),
                Padding(
                  padding: const EdgeInsets.all(34),
                  child:
                      GmLogo(ch?.logo, name: ch?.name ?? e.sport, height: 96),
                ),
              ],
              Positioned(
                top: 10,
                left: 10,
                child: state == GmEventState.live
                    ? const GmTag.live(size: 15)
                    : state == GmEventState.past
                        ? GmTag(replay ? '↻ CATCH-UP' : 'SÄNT',
                            size: 15,
                            color: replay ? gmPast : gmChip,
                            textColor: replay ? gmInk : gmText,
                            bold: replay)
                        : const SizedBox.shrink(),
              ),
              Positioned(
                top: 10,
                right: 10,
                child: Row(children: [
                  if (GmRegion.badge(e) case final String land)
                    GmTag(land, size: 15, bold: true),
                  if (e.ppv) ...const [
                    SizedBox(width: 8),
                    GmTag('PPV', size: 15)
                  ],
                ]),
              ),
              if (state == GmEventState.live)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: GmProgress(gmProgressOf(e.start, e.stop, now),
                      radius: 0, track: const Color(0x33FFFFFF)),
                ),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        Text(e.title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: gmStyle(24, weight: FontWeight.w600, color: gmAccent)),
        const SizedBox(height: 4),
        Row(children: [
          Expanded(
            child: Text(meta,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(18, color: gmMuted)),
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 150),
            child: Text(names,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(18, weight: FontWeight.w700)),
          ),
        ]),
      ]),
    );
  }
}
