// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: Barn (designens Kids-skärm, samma upplägg som Sport).
//
//   Valt program stort uppe till vänster, sedan raderna Pågår nu, Startar
//   snart (inom 3 timmar), Senare i dag och Barnkanaler (alla barnkanaler med
//   logga och tid kvar). Tomma rader visas inte.
//
// Barnkanalerna är listans grupp "Barn" (hubbens kategori); saknas gruppen
// används de fasta barnkanalerna (SVT Barn, Disney, Nickelodeon m.fl.). Andra
// kanaler kommer med när de sänder ett program i guidens kategori Barn.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/channel.dart';
import '../services/epg_service.dart';
import '../services/playlist_manager.dart';
import '../services/viewer_profile_service.dart';
import 'gm_data.dart';
import 'gm_region.dart';
import '../services/app_exit.dart';
import 'gm_play.dart';
import 'gm_profiles.dart';
import 'gm_ui.dart';
import 'gm_vod.dart';
import 'gm_vod_detail.dart';
import 'gm_vod_screen.dart';

class _Section {
  _Section(this.title, this.items,
      {this.channels = false, this.vod = const []});
  final String title;
  final List<GmNowItem> items;

  /// Film och serier ur hubben (Disney+, DreamWorks, Nickelodeon, Familj).
  final List<GmVodCard> vod;
  bool get isVod => vod.isNotEmpty;
  int get length => isVod ? vod.length : items.length;
  List<Object> get keys => [
        for (final i in items) channels ? i.channel.id : i.key,
        for (final v in vod) '$v'
      ];

  /// Raden med kanalkort (Barnkanaler).
  final bool channels;
}

enum _Zone { rail, rows }

class GmKidsScreen extends StatefulWidget {
  const GmKidsScreen({super.key});

  @override
  State<GmKidsScreen> createState() => _GmKidsScreenState();
}

class _GmKidsScreenState extends State<GmKidsScreen> {
  static const _left = 150.0;

  final _focus = FocusNode(debugLabel: 'gm-kids');
  late PlaylistManager _manager;
  late EpgService _epg;
  List<_Section> _sections = const [];
  List<GmVodRow> _vodRows = const [];
  List<Channel> _kids = const [];
  var _zone = _Zone.rows;
  var _railIndex = gmRailIndexOf('barn');
  var _sec = 0;
  final _index = <String, int>{};
  final _first = <String, int>{};
  Timer? _tick;
  Timer? _refresh;
  String? _notice;
  Timer? _noticeTimer;
  var _opening = false;

  @override
  void initState() {
    super.initState();
    _manager = context.read<PlaylistManager>();
    unawaited(_loadVod());
    _epg = context.read<EpgService>();
    _epg.addListener(_changed);
    _epg.guideRowsLoaded.addListener(_changed);
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(_build);
    });
    _build();
  }

  @override
  void dispose() {
    _epg.removeListener(_changed);
    _epg.guideRowsLoaded.removeListener(_changed);
    _tick?.cancel();
    _refresh?.cancel();
    _noticeTimer?.cancel();
    _focus.dispose();
    super.dispose();
  }

  void _changed() {
    if (_refresh?.isActive ?? false) return;
    _refresh = Timer(const Duration(milliseconds: 500), () {
      if (mounted) setState(_build);
    });
  }

  void _build() {
    final now = DateTime.now();
    // Barnsidan är svensk oavsett profilens region.
    final all = GmRegion.channels(_manager,
        region: GmRegion.account.contains('SE') ? 'SE' : null);
    final kids = gmKidsChannels(all);
    _kids = kids;
    final kidIds = {for (final c in kids) c.id};
    final soonEnd = now.add(const Duration(hours: 3));
    final dayEnd = DateTime(now.year, now.month, now.day + 1);
    final live = <GmNowItem>[], soon = <GmNowItem>[], later = <GmNowItem>[];
    for (final c in kids) {
      for (final p in _epg.programsBetween(c.epgId, now, dayEnd)) {
        if (!p.start.isAfter(now)) {
          live.add(GmNowItem(c, p));
        } else if (p.start.isBefore(soonEnd)) {
          soon.add(GmNowItem(c, p, live: false));
        } else {
          later.add(GmNowItem(c, p, live: false));
        }
      }
    }
    // Barnprogram på vanliga kanaler (nu och närmast efter). En barnprofil
    // ser bara barnkanalerna.
    for (final c in all) {
      if (GmProfiles.kids) break;
      if (kidIds.contains(c.id) || gmIsPpv(c) || gmIsRadio(c)) continue;
      final p = _epg.getCurrentProgram(c.epgId);
      if (p?.extra?.gmCategory == 'Barn') live.add(GmNowItem(c, p));
      final n = _epg.getNextProgram(c.epgId);
      if (n != null && n.extra?.gmCategory == 'Barn') {
        (n.start.isBefore(soonEnd) ? soon : later)
            .add(GmNowItem(c, n, live: false));
      }
    }
    int byStart(GmNowItem a, GmNowItem b) =>
        a.program!.start.compareTo(b.program!.start);
    soon.sort(byStart);
    later.sort(byStart);
    final old = {for (final s in _sections) s.title: s.keys};
    final here = _sections.isEmpty ? null : _sections[_sec].title;
    _sections = [
      if (live.isNotEmpty) _Section('Pågår nu', live),
      if (soon.isNotEmpty) _Section('Startar snart', soon.take(40).toList()),
      if (later.isNotEmpty) _Section('Senare i dag', later.take(40).toList()),
      if (kids.isNotEmpty)
        _Section(
            'Barnkanaler',
            [
              for (final c in kids)
                GmNowItem(c, _epg.getCurrentProgram(c.epgId))
            ],
            channels: true),
      for (final r in _vodRows)
        if (!r.isServices) _Section(r.title, const [], vod: r.cards),
    ];
    final sec = _sections.indexWhere((s) => s.title == here);
    if (sec >= 0) _sec = sec;
    if (_sec >= _sections.length) {
      _sec = _sections.isEmpty ? 0 : _sections.length - 1;
    }
    for (final s in _sections) {
      var i = (_index[s.title] ?? 0).clamp(0, s.length - 1);
      final before = old[s.title];
      if (before != null && (i > 0 || _zone == _Zone.rows && s.title == here)) {
        final k = gmKeep(before, _index[s.title] ?? 0, s.keys);
        i = k.at;
        _first[s.title] = (_first[s.title] ?? 0) + k.shift;
      }
      _index[s.title] = i;
      _show(s, i);
    }
    if (_sections.isEmpty) _zone = _Zone.rail;
  }

  void _show(_Section s, int i) {
    final per = s.isVod
        ? 8
        : s.channels
            ? 6
            : 4;
    var first = _first[s.title] ?? 0;
    if (i < first) first = i;
    if (i > first + per - 1) first = i - per + 1;
    _first[s.title] = first < 0 ? 0 : first;
  }

  GmNowItem? get _item {
    if (_sections.isEmpty) return null;
    final s = _sections[_sec];
    return s.isVod ? null : s.items[_index[s.title] ?? 0];
  }

  GmVodCard? get _vodCard {
    if (_sections.isEmpty) return null;
    final s = _sections[_sec];
    return s.isVod ? s.vod[_index[s.title] ?? 0] : null;
  }

  Future<void> _loadVod() async {
    if (!GmVod.enabled) return;
    try {
      final d = await GmVod.home('kids');
      if (!mounted) return;
      setState(() {
        _vodRows = GmVodRow.parse(d['rows']);
        _build();
      });
    } catch (_) {}
  }

  Future<void> _openVod(GmVodCard card) async {
    if (_opening) return;
    _opening = true;
    final nav = Navigator.of(context);
    try {
      final picked = await nav.push(
          MaterialPageRoute<Object?>(builder: (_) => GmVodDetail(card: card)));
      if (!mounted) return;
      if (picked is String) return nav.pop(picked);
      _focus.requestFocus();
    } finally {
      _opening = false;
    }
  }

  void _say(String text) {
    _noticeTimer?.cancel();
    setState(() => _notice = text);
    _noticeTimer = Timer(const Duration(seconds: 4), () {
      if (mounted) setState(() => _notice = null);
    });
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
      if (dx > 0 && _sections.isNotEmpty) _zone = _Zone.rows;
      if (ok) _railOk();
    } else {
      final s = _sections[_sec];
      final i = _index[s.title] ?? 0;
      if (dx < 0 && i == 0) {
        _zone = _Zone.rail;
      } else if (dx != 0) {
        final j = (i + dx).clamp(0, s.length - 1);
        _index[s.title] = j;
        _show(s, j);
      }
      if (dy != 0) _sec = (_sec + dy).clamp(0, _sections.length - 1);
      if (ok) s.isVod ? _openVod(s.vod[i]) : _open(s.items[i]);
    }
    setState(() {});
    return KeyEventResult.handled;
  }

  void _railOk() {
    final id = gmRailItems[_railIndex].id;
    if (id == 'barn') {
      if (_sections.isNotEmpty) _zone = _Zone.rows;
    } else {
      Navigator.of(context).pop(id);
    }
  }

  Future<void> _open(GmNowItem item) async {
    final p = item.program;
    final now = DateTime.now();
    if (!item.live && p != null) {
      _say('${p.title} börjar ${gmDayLabel(p.start, now).toLowerCase()} '
          '${gmClock(p.start)} på ${item.channel.name}.');
      return;
    }
    if (_opening) return;
    _opening = true;
    try {
      await gmPlayLive(context, item.channel, _kids);
    } finally {
      _opening = false;
      if (mounted) {
        _focus.requestFocus();
        setState(_build);
      }
    }
  }

  void _back() {
    if (_zone != _Zone.rail) {
      setState(() => _zone = _Zone.rail);
    } else if (GmProfiles.kids) {
      // Barnprofilens enda sida: Bakåt i menyn lämnar appen.
      unawaited(AppExit.warm());
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final item = _item;
    final p = item?.program;
    final vod = _vodCard;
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
            if (vod != null && vod.backdrop.isNotEmpty)
              Positioned(
                top: 0,
                right: 0,
                width: 1100,
                height: 560,
                child: GmImage(vod.backdrop,
                    key: ValueKey(vod.backdrop),
                    cacheWidth: 1100,
                    alignment: Alignment.topCenter),
              ),
            if (p?.extra?.image != null)
              Positioned(
                top: 0,
                right: 0,
                width: 1100,
                height: 560,
                child: GmImage(p!.extra!.image,
                    cacheWidth: 1100, alignment: Alignment.topCenter),
              ),
            const Positioned.fill(child: _Shade()),
            Positioned(
                left: _left,
                top: 50,
                child: Text('Barn',
                    style:
                        gmStyle(30, weight: FontWeight.w600, color: gmMuted))),
            if (vod != null)
              Positioned(
                  left: _left,
                  top: 110,
                  width: 1000,
                  child: GmVodHero(card: vod)),
            if (item != null)
              Positioned(
                  left: _left, top: 110, width: 1000, child: _hero(item, now)),
            if (_sections.isEmpty)
              Positioned(
                left: _left,
                top: 150,
                child: Text(
                    _manager.isLoading
                        ? 'Laddar kanaler…'
                        : 'Inga barnkanaler eller barnprogram just nu.',
                    style: gmStyle(28, color: gmSoft)),
              ),
            for (var r = 0; r < 2 && _sec + r < _sections.length; r++)
              Positioned(
                left: _left - 20,
                right: 0,
                top: 430 + r * 330,
                height: 320,
                child: _row(_sections[_sec + r], r == 0, now),
              ),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: GmRail(
                selected: 'barn',
                focused: _zone == _Zone.rail ? _railIndex : null,
                profile: context.read<ViewerProfileService>().active.name,
                onTap: (i) {
                  _railIndex = i;
                  _railOk();
                },
              ),
            ),
            if (_notice != null)
              Positioned(
                  left: 0, right: 0, bottom: 30, child: GmNotice(_notice!)),
          ]),
        ),
      ),
    );
  }

  Widget _hero(GmNowItem item, DateTime now) {
    final c = item.channel;
    final p = item.program;
    final catchup = gmCatchupLabel(c);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(p?.title ?? c.name,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: gmStyle(52, weight: FontWeight.w700, color: gmAccent)),
      const SizedBox(height: 8),
      Text(
          p == null
              ? c.name
              : '${item.live ? '' : '${gmDayLabel(p.start, now)} '}'
                  '${gmClock(p.start)} – ${gmClock(p.stop)} · ${c.name}'
                  '${p.extra?.subtitle == null ? '' : ' · ${p.extra!.subtitle}'}',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: gmStyle(24, color: gmMuted)),
      const SizedBox(height: 12),
      Row(children: [
        if (p != null && item.live) const GmTag.live(),
        if (p != null && !item.live) GmTag('Börjar ${gmIn(p.start, now)}'),
        for (final t in gmProgramTags(p)) ...[
          const SizedBox(width: 10),
          GmTag(t)
        ],
        if (catchup != null) ...[const SizedBox(width: 10), GmTag(catchup)],
        if (p != null && item.live) ...[
          const SizedBox(width: 18),
          SizedBox(
              width: 240,
              child: GmProgress(gmProgressOf(p.start, p.stop, now), height: 8)),
          const SizedBox(width: 12),
          Text(gmLeft(p.stop, now), style: gmStyle(21, color: gmSoft)),
        ],
      ]),
      const SizedBox(height: 12),
      SizedBox(
        width: 860,
        child: Text(
            p?.description ??
                (p == null ? 'Ingen programinformation för kanalen.' : ''),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: gmStyle(22, color: gmSoft, height: 1.4)),
      ),
    ]);
  }

  Widget _row(_Section s, bool here, DateTime now) {
    final first = _first[s.title] ?? 0;
    final focused = here && _zone == _Zone.rows ? _index[s.title] ?? 0 : -1;
    final per = s.isVod
        ? 8
        : s.channels
            ? 6
            : 4;
    return Opacity(
      opacity: here ? 1 : .55,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Text('${s.title} · ${s.length}',
              style: gmStyle(30, weight: FontWeight.w500, color: gmMuted)),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: SizedBox(
            height: 266,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topLeft,
                maxWidth: 2600,
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = first;
                          i < s.length && i < first + per + 2;
                          i++)
                        Padding(
                          padding: EdgeInsets.only(
                              right: s.channels ? 20 : 28, top: 4, left: 2),
                          child: s.isVod
                              ? SizedBox(
                                  height: 258,
                                  child: FittedBox(
                                      alignment: Alignment.topLeft,
                                      child: GmVodPoster(s.vod[i],
                                          focused: i == focused)))
                              : s.channels
                                  ? _channelCard(s.items[i], i == focused, now)
                                  : GmProgramCard(
                                      channel: s.items[i].channel,
                                      program: s.items[i].program,
                                      live: s.items[i].live,
                                      now: now,
                                      focused: i == focused),
                        ),
                    ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _channelCard(GmNowItem item, bool focused, DateTime now) {
    final c = item.channel;
    final p = item.program;
    final n = _epg.getNextProgram(c.epgId);
    return GmChannelCard(
      name: c.name,
      logoUrl: c.logoUrl,
      number: c.number?.toString() ?? '',
      now: p == null ? c.name : '${gmClock(p.start)} ${p.title}',
      next: n == null ? '' : '${gmClock(n.start)} ${n.title}',
      left: p == null ? '' : gmShort(p.stop, now),
      progress: p == null ? null : gmProgressOf(p.start, p.stop, now),
      focused: focused,
    );
  }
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
