// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: Hem, Filmer och Serier (designens Movies).
//
//   Tjänstpiller överst (filtrerar allt), vald titel stort med bakgrundsbild
//   och knapparna Fortsätt/Spela och Min lista, sedan hubbens rader för
//   profilen: Fortsätt titta (breda kort med tid kvar), Topp 10 i Sverige
//   (stora konturerade siffror), Trendar nu, Eftersom du såg X, Nytt,
//   Tjänster, genrer, Svenskt, 4K och Kortfilmer. Tomma rader visas inte.
//
//   Hem (husikonen) är en blandad startsida: samma rader för film och serier
//   ihop, plus Pågår nu på TV (kanalkorten) och Sport i kväll ur appens egna
//   listor.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/gm/gm_l10n.dart';
import '../models/channel.dart';
import '../services/app_exit.dart';
import '../services/epg_service.dart';
import '../services/playlist_manager.dart';
import 'gm_data.dart';
import 'gm_hub.dart';
import 'gm_region.dart';
import 'gm_play.dart';
import 'gm_sport_screen.dart';
import 'gm_ui.dart';
import 'gm_update.dart';
import 'gm_vod.dart';
import 'gm_vod_detail.dart';

enum _Zone { rail, pills, hero, rows }

class GmVodScreen extends StatefulWidget {
  const GmVodScreen({super.key, this.series = false, this.home = false});

  /// false = Filmer, true = Serier.
  final bool series;

  /// Den blandade startsidan (film, serier, TV och sport).
  final bool home;

  @override
  State<GmVodScreen> createState() => _GmVodScreenState();
}

class _GmVodScreenState extends State<GmVodScreen> {
  static const _left = 160.0;
  static const _rowsTop = 520.0;

  final _focus = FocusNode(debugLabel: 'gm-vod');
  late PlaylistManager _manager;
  late EpgService _epg;

  List<GmVodRow> _all = const [];
  List<GmVodRow> _rows = const [];
  List<GmVodService> _pills = const [];
  String? _service;
  var _pill = 0;
  var _pillFirst = 0;
  var _btn = 0;
  var _loading = true;
  String? _error;
  var _zone = _Zone.rows;
  late var _railIndex = gmRailIndexOf(_railId);
  var _sec = 0;
  final _index = <String, int>{};
  final _first = <String, int>{};
  var _opening = false;

  // Hem: kanaler och kvällens sport ur appens egna listor.
  List<Channel> _channels = const [];
  List<GmSportEvent> _events = const [];
  Timer? _tick;
  Timer? _refresh;
  String? _notice;
  Timer? _noticeTimer;

  String get _railId => widget.home
      ? 'hem'
      : widget.series
          ? 'serier'
          : 'film';
  String get _kind => widget.home
      ? 'home'
      : widget.series
          ? 'series'
          : 'movie';
  String get _noun => gt(widget.series ? 'vod.series' : 'vod.movies');

  @override
  void initState() {
    super.initState();
    _manager = context.read<PlaylistManager>();
    _epg = context.read<EpgService>();
    if (widget.home) {
      _manager.addListener(_changed);
      _epg.addListener(_changed);
      _tick = Timer.periodic(const Duration(seconds: 45), (_) => _local());
      unawaited(_manager.ensureLiveChannelsLoaded().then((_) => _local()));
      GmRegion.changed.addListener(_regionChanged);
      unawaited(_loadSport());
      _local(notify: false);
    }
    GmVod.closed.addListener(_load);
    _load();
    if (widget.home) {
      GmUpdate.available.addListener(_offerUpdate);
      GmVod.closed.addListener(_offerUpdate);
      GmUpdate.start();
      WidgetsBinding.instance.addPostFrameCallback((_) => _offerUpdate());
    }
  }

  /// Ny version bakom /v: rutan visas här på hemskärmen, aldrig under
  /// uppspelning (GmUpdate.offer kontrollerar det).
  void _offerUpdate() {
    if (mounted) unawaited(GmUpdate.offer(context));
  }

  @override
  void dispose() {
    GmUpdate.available.removeListener(_offerUpdate);
    GmVod.closed.removeListener(_offerUpdate);
    GmVod.closed.removeListener(_load);
    if (widget.home) {
      GmRegion.changed.removeListener(_regionChanged);
      _manager.removeListener(_changed);
      _epg.removeListener(_changed);
    }
    _tick?.cancel();
    _refresh?.cancel();
    _noticeTimer?.cancel();
    _focus.dispose();
    super.dispose();
  }

  void _changed() {
    if (_refresh?.isActive ?? false) return;
    _refresh = Timer(const Duration(milliseconds: 700), _local);
  }

  /// Kanalkorten till raden Pågår nu på TV.
  void _local({bool notify = true}) {
    if (!mounted) return;
    final channels =
        gmChannelsFor(_manager, _epg, GmSection.hem).take(40).toList();
    _keep('tv', [for (final c in _channels) c.id],
        [for (final c in channels) c.id]);
    _channels = channels;
    _arrange();
    if (notify) setState(() {});
  }

  /// En omläst rad: markeringen följer kortet, inte platsen i raden.
  void _keep(String row, List<Object> before, List<Object> after) {
    final at = _index[row] ?? 0;
    if (at == 0 && (_zone != _Zone.rows || _row?.id != row)) return;
    final k = gmKeep(before, at, after);
    _index[row] = k.at;
    _first[row] = (_first[row] ?? 0) + k.shift;
  }

  void _regionChanged() {
    _index.remove('tv');
    _first.remove('tv');
    _channels = const [];
    _local();
    unawaited(_loadSport());
  }

  Future<void> _loadSport() async {
    try {
      final s = await GmHub.instance.sports();
      if (!mounted) return;
      final now = DateTime.now();
      final end = DateTime(now.year, now.month, now.day + 1, 3);
      final events = [
        for (final e in s.events)
          if (!e.filler &&
              e.channels.isNotEmpty &&
              e.stateAt(now) != GmEventState.past &&
              e.start.isBefore(end))
            e
      ]..sort((a, b) => a.start.compareTo(b.start));
      final next = events.take(24).toList();
      _keep('sport', [for (final e in _events) (e.title, e.start)],
          [for (final e in next) (e.title, e.start)]);
      _events = next;
      _arrange();
      setState(() {});
    } catch (_) {}
  }

  Future<void> _load() async {
    try {
      final d = await GmVod.home(_kind, service: _service);
      if (!mounted) return;
      // Första svaret: börja på översta raden (Fortsätt titta), inte på den
      // rad som appens egna rader hann visa först.
      final first = _all.isEmpty && _zone == _Zone.rows;
      _all = GmVodRow.parse(d['rows']);
      if (first) {
        _rows = const [];
        _sec = 0;
      }
      _pills = [
        if (d['services'] is List && (d['services'] as List).isNotEmpty)
          GmVodService(const {'id': '', 'name': 'Alla'}),
        for (final s in (d['services'] as List? ?? const []))
          GmVodService(s as Map<String, dynamic>),
      ];
      _loading = false;
      _error = null;
      _arrange();
      if (_rows.isEmpty && _zone == _Zone.rows) {
        _zone = _pills.isNotEmpty ? _Zone.pills : _Zone.rail;
      }
      setState(() {});
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = gt('vod.catalogFailed');
        _arrange();
        if (_rows.isEmpty) _zone = _Zone.rail;
      });
    }
  }

  // ---------- Rader ----------

  int _len(GmVodRow r) => !r.isLocal
      ? r.length
      : r.id == 'tv'
          ? _channels.length
          : _events.length;

  /// Kort som får plats i bredd.
  int _per(GmVodRow r) => r.isLocal
      ? (r.id == 'tv' ? GmChannelCard.perRow : 4)
      : switch (r.type) {
          'wide' => 5,
          'top10' => 6,
          'services' => 6,
          _ => 7,
        };

  double _height(GmVodRow r) => r.isLocal
      ? (r.id == 'tv' ? 266 : 322)
      : switch (r.type) {
          'wide' => 290,
          'top10' => 300,
          'services' => 290,
          _ => 360,
        };

  /// Raderna som har något att visa; markeringen behålls per rad.
  void _arrange() {
    // Utan hubben finns ändå appens egna rader på Hem.
    final all = _all.isEmpty && widget.home
        ? [
            GmVodRow('tv', gt('row.onTvNow'), const [], const [],
                type: 'local'),
            GmVodRow('sport', gt('row.sportTonight'), const [], const [],
                type: 'local'),
          ]
        : _all;
    final here = _rows.isEmpty || _sec >= _rows.length ? null : _rows[_sec].id;
    _rows = [
      for (final r in all)
        if (_len(r) > 0) r
    ];
    final at = _rows.indexWhere((r) => r.id == here);
    if (at >= 0) _sec = at;
    if (_sec >= _rows.length) _sec = _rows.isEmpty ? 0 : _rows.length - 1;
    for (final r in _rows) {
      final i = (_index[r.id] ?? 0).clamp(0, _len(r) - 1);
      _index[r.id] = i;
      _show(r, i);
    }
  }

  void _show(GmVodRow r, int i) {
    var first = _first[r.id] ?? 0;
    if (i < first) first = i;
    if (i > first + _per(r) - 1) first = i - _per(r) + 1;
    _first[r.id] = first < 0 ? 0 : first;
  }

  GmVodRow? get _row => _rows.isEmpty ? null : _rows[_sec];
  int get _at => _row == null ? 0 : _index[_row!.id] ?? 0;

  GmVodCard? get _card {
    final r = _row;
    return r == null || r.isLocal || r.isServices ? null : r.cards[_at];
  }

  GmVodService? get _svc {
    final r = _row;
    return r != null && r.isServices ? r.services[_at] : null;
  }

  Channel? get _channel {
    final r = _row;
    return r != null && r.isLocal && r.id == 'tv' ? _channels[_at] : null;
  }

  GmSportEvent? get _event {
    final r = _row;
    return r != null && r.isLocal && r.id == 'sport' ? _events[_at] : null;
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
    switch (_zone) {
      case _Zone.rail:
        _railIndex = (_railIndex + dy).clamp(0, gmRailItems.length - 1);
        if (dx > 0) {
          if (_rows.isNotEmpty) {
            _zone = _Zone.rows;
          } else if (_pills.isNotEmpty) {
            _zone = _Zone.pills;
          }
        }
        if (ok) _railOk();
      case _Zone.pills:
        if (dx < 0 && _pill == 0) {
          _zone = _Zone.rail;
        } else if (dx != 0) {
          _pill = (_pill + dx).clamp(0, _pills.length - 1);
          if (_pill < _pillFirst) _pillFirst = _pill;
          if (_pill > _pillFirst + 8) _pillFirst = _pill - 8;
        }
        if (dy > 0 && _rows.isNotEmpty) {
          _zone = _card != null ? _Zone.hero : _Zone.rows;
        }
        if (ok) _pickService(_pills[_pill].id);
      case _Zone.hero:
        if (dx < 0 && _btn == 0) {
          _zone = _Zone.rail;
        } else if (dx != 0) {
          _btn = (_btn + dx).clamp(0, 1);
        }
        if (dy < 0 && _pills.isNotEmpty) _zone = _Zone.pills;
        if (dy > 0) _zone = _Zone.rows;
        if (ok) _heroOk();
      case _Zone.rows:
        final r = _row;
        if (r == null) {
          _zone = _Zone.rail;
          break;
        }
        final i = _at;
        if (dx < 0 && i == 0) {
          _zone = _Zone.rail;
        } else if (dx != 0) {
          final j = (i + dx).clamp(0, _len(r) - 1);
          _index[r.id] = j;
          _show(r, j);
        }
        if (dy < 0 && _sec == 0) {
          // Från översta raden: upp till knapparna, sedan till tjänsterna.
          if (_card != null) {
            _zone = _Zone.hero;
            _btn = 0;
          } else if (_pills.isNotEmpty) {
            _zone = _Zone.pills;
          }
        } else if (dy != 0) {
          _sec = (_sec + dy).clamp(0, _rows.length - 1);
        }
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

  void _pickService(String id) {
    final want = id.isEmpty ? null : id;
    if (want == _service) return;
    _service = want;
    _sec = 0;
    _index.clear();
    _first.clear();
    unawaited(_load());
  }

  void _heroOk() {
    final card = _card;
    if (card == null) return;
    if (_btn == 0) {
      _openCard(card, play: true);
    } else {
      final on = !card.inList;
      card.inList = on;
      GmVod.setMyList(card.id, on).then((ok) {
        if (!mounted) return;
        if (!ok) {
          card.inList = !on;
          _say(gt('list.failed'));
        } else {
          _say(on
              ? gt('list.addedTitle', {'title': card.title})
              : gt('list.removedTitle', {'title': card.title}));
          unawaited(_load());
        }
      });
    }
  }

  void _open(GmVodRow r, int i) {
    if (r.isServices) {
      // Tjänsten filtrerar hela sidan (samma som pillret överst).
      final id = r.services[i].id;
      final at = _pills.indexWhere((p) => p.id == id);
      if (at >= 0) _pill = at;
      if (_pill > _pillFirst + 8) _pillFirst = _pill - 8;
      _zone = _Zone.pills;
      _pickService(id);
    } else if (!r.isLocal) {
      _openCard(r.cards[i]);
    } else if (r.id == 'tv') {
      _playChannel(_channels[i], _channels);
    } else {
      _playEvent(_events[i]);
    }
  }

  Future<void> _openCard(GmVodCard card, {bool play = false}) async {
    if (_opening) return;
    _opening = true;
    final nav = Navigator.of(context);
    try {
      final picked = await nav.push(MaterialPageRoute<Object?>(
          builder: (_) => GmVodDetail(card: card, autoPlay: play)));
      if (!mounted) return;
      // Ett menyval gjort längre in skickas vidare till Live-start.
      if (picked is String) return nav.pop(picked);
      _focus.requestFocus();
      unawaited(_load());
    } finally {
      _opening = false;
    }
  }

  Future<void> _playChannel(Channel c, List<Channel> list) async {
    if (_opening) return;
    _opening = true;
    try {
      await gmPlayLive(context, c, list);
    } finally {
      _opening = false;
      if (mounted) {
        _focus.requestFocus();
        _local();
      }
    }
  }

  void _playEvent(GmSportEvent e) {
    final now = DateTime.now();
    final all = _manager.visibleChannels(category: 'tv');
    final found = <Channel>[
      for (final ref in e.channels)
        if (ref.healthy != false)
          if (GmHub.find(ref, all) case final Channel c) c
    ];
    if (found.isEmpty) {
      _say(gt('sport.noWorking', {'title': e.title}));
      return;
    }
    if (e.stateAt(now) == GmEventState.upcoming &&
        e.start.difference(now) > const Duration(minutes: 15)) {
      _say(gmStartsText(e.title, e.start, now, found.first.name));
      return;
    }
    _playChannel(found.first, found);
  }

  void _back() {
    if (_zone != _Zone.rail) {
      setState(() => _zone = _Zone.rail);
    } else if (widget.home) {
      // Hem är appens startsida: Bakåt i menyn lämnar appen.
      unawaited(AppExit.warm());
    } else {
      Navigator.of(context).pop();
    }
  }

  // ---------- Utseende ----------

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final card = _card;
    final svc = _svc;
    final channel = _channel;
    final event = _event;
    final program =
        channel == null ? null : _epg.getCurrentProgram(channel.epgId);
    final backdrop = card?.backdrop ??
        svc?.heroBackdrop ??
        program?.extra?.image ??
        event?.image ??
        '';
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
            if (backdrop.isNotEmpty)
              Positioned(
                top: 0,
                right: 0,
                width: 1400,
                height: 640,
                child: GmImage(backdrop,
                    key: ValueKey(backdrop),
                    cacheWidth: 1280,
                    alignment: Alignment.topCenter),
              ),
            const Positioned.fill(child: GmVodShade()),
            if (_pills.isNotEmpty)
              Positioned(left: _left, top: 48, right: 0, child: _pillRow())
            else if (widget.home)
              Positioned(
                  left: _left,
                  top: 50,
                  child: Text(gt('nav.hem'),
                      style: gmStyle(30,
                          weight: FontWeight.w600, color: gmMuted))),
            if (card != null)
              Positioned(
                  left: _left,
                  top: 124,
                  width: 1000,
                  child: GmVodHero(
                      card: card,
                      buttons: true,
                      focusedButton: _zone == _Zone.hero ? _btn : null)),
            if (svc != null)
              Positioned(
                  left: _left,
                  top: 140,
                  width: 1000,
                  child: _textHero(
                      svc.heroTitle.isEmpty ? svc.name : svc.heroTitle,
                      '${svc.name} · ${svc.count} $_noun',
                      gt('vod.okOnly', {'service': svc.name}))),
            if (channel != null)
              Positioned(
                  left: _left,
                  top: 140,
                  width: 1000,
                  child: _textHero(
                      program?.title ?? channel.name,
                      program == null
                          ? channel.name
                          : '${gmClock(program.start)} – ${gmClock(program.stop)} · ${channel.name}',
                      program?.description ?? '',
                      live: program != null)),
            if (event != null)
              Positioned(
                  left: _left,
                  top: 140,
                  width: 1000,
                  child: _textHero(
                      event.title,
                      [
                        if (event.league.isNotEmpty) event.league,
                        '${gmClock(event.start)} – ${gmClock(event.stop)}',
                        event.channels.first.name,
                      ].join(' · '),
                      event.desc,
                      live: event.stateAt(now) == GmEventState.live)),
            if (_rows.isEmpty)
              Positioned(
                left: _left,
                top: 150,
                child: Text(
                    _loading
                        ? gt(widget.home
                            ? 'vod.loadingHome'
                            : widget.series
                                ? 'vod.loadingSeries'
                                : 'vod.loadingMovies')
                        : _error ?? gt('vod.nothing'),
                    style: gmStyle(28, color: gmSoft)),
              ),
            ..._rowWidgets(now),
            Positioned(
              left: 0,
              top: 0,
              bottom: 0,
              child: GmRail(
                selected: _railId,
                focused: _zone == _Zone.rail ? _railIndex : null,
                onTap: (i) {
                  _railIndex = i;
                  _railOk();
                },
              ),
            ),
            if (_notice != null)
              Positioned(
                  left: 0, right: 0, bottom: 36, child: GmNotice(_notice!)),
          ]),
        ),
      ),
    );
  }

  Widget _textHero(String title, String meta, String text,
          {bool live = false}) =>
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: gmStyle(60, weight: FontWeight.w700, color: gmAccent)),
        const SizedBox(height: 10),
        Text(meta,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: gmStyle(23, color: gmMuted)),
        const SizedBox(height: 12),
        if (live) ...[const GmTag.live(), const SizedBox(height: 12)],
        SizedBox(
          width: 860,
          child: Text(text,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
              style: gmStyle(22, color: gmSoft, height: 1.45)),
        ),
      ]);

  Widget _pillRow() => SizedBox(
        height: 48,
        child: ClipRect(
          child: OverflowBox(
            alignment: Alignment.centerLeft,
            maxWidth: 6000,
            child: Row(children: [
              for (var i = _pillFirst; i < _pills.length; i++)
                Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: _ServicePill(
                      _pills[i].id.isEmpty ? gt('common.all') : _pills[i].name,
                      selected: (_service ?? '') == _pills[i].id,
                      focused: _zone == _Zone.pills && i == _pill),
                ),
            ]),
          ),
        ),
      );

  List<Widget> _rowWidgets(DateTime now) {
    final out = <Widget>[];
    var top = _rowsTop;
    for (var r = _sec; r < _rows.length && top < 1060; r++) {
      final row = _rows[r];
      out.add(Positioned(
        left: _left - 20,
        right: 0,
        top: top,
        height: _height(row),
        child: _rowWidget(row, r == _sec, now),
      ));
      top += _height(row);
    }
    return out;
  }

  Widget _rowWidget(GmVodRow r, bool here, DateTime now) {
    final first = _first[r.id] ?? 0;
    final focused = here && _zone == _Zone.rows ? _index[r.id] ?? 0 : -1;
    final n = _len(r);
    Widget item(int i) {
      if (r.isServices) {
        return GmVodServiceTile(r.services[i], focused: i == focused);
      }
      if (r.isLocal && r.id == 'tv') {
        final c = _channels[i];
        return GmChannelCard(
            channel: c,
            program: _epg.getCurrentProgram(c.epgId),
            next: _epg.getNextProgram(c.epgId),
            now: now,
            focused: i == focused);
      }
      if (r.isLocal) {
        return GmEventCard(_events[i],
            now: now, focused: i == focused, replay: false);
      }
      return switch (r.type) {
        'wide' => GmVodWideCard(r.cards[i], focused: i == focused),
        'top10' => GmVodTopCard(r.cards[i], i + 1, focused: i == focused),
        _ => GmVodPoster(r.cards[i], focused: i == focused),
      };
    }

    final gap = r.isServices
        ? 30.0
        : r.isLocal
            ? (r.id == 'tv' ? GmChannelCard.gap : 30.0)
            : switch (r.type) { 'wide' => 24.0, 'top10' => 20.0, _ => 26.0 };
    return Opacity(
      opacity: here ? 1 : .55,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Text(r.title,
              style: gmStyle(30, weight: FontWeight.w600, color: gmMuted)),
        ),
        const SizedBox(height: 14),
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: SizedBox(
            height: _height(r) - 56,
            child: ClipRect(
              child: OverflowBox(
                alignment: Alignment.topLeft,
                maxWidth: 2800,
                maxHeight: 400,
                child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = first; i < n && i < first + _per(r) + 2; i++)
                        Padding(
                          padding: EdgeInsets.only(right: gap, top: 4, left: 2),
                          child: item(i),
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

/// Tjänstpiller: vald är turkos, markerad gul.
class _ServicePill extends StatelessWidget {
  const _ServicePill(this.text,
      {required this.selected, required this.focused});
  final String text;
  final bool selected;
  final bool focused;

  @override
  Widget build(BuildContext context) => Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 18),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: focused
              ? gmFocusYellow
              : selected
                  ? gmAccent
                  : const Color(0x9906101A),
          borderRadius: BorderRadius.circular(22),
          border: Border.all(
              color: focused || selected
                  ? Colors.transparent
                  : const Color(0x59B9C9D6),
              width: 2),
        ),
        child: Text(text,
            style: gmStyle(19,
                weight: FontWeight.w600,
                color: focused || selected ? const Color(0xFF06101A) : gmSoft)),
      );
}

/// Kort i Fortsätt titta: bild 320×180 med förloppsstapel, namn och tid kvar.
class GmVodWideCard extends StatelessWidget {
  const GmVodWideCard(this.card, {super.key, required this.focused});
  final GmVodCard card;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final resume = card.resume;
    final pos = (resume?['pos'] as num?)?.toDouble() ?? 0;
    final dur = (resume?['dur'] as num?)?.toDouble() ?? 0;
    final label = card.isSeries && resume?['label'] != null
        ? '${card.title} ${gmEpisodeLabel(resume!['label'])}'
        : card.title;
    return SizedBox(
      width: 320,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          height: 180,
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
                color: focused ? gmText : Colors.transparent, width: 4),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Stack(fit: StackFit.expand, children: [
              GmImage(card.backdrop.isEmpty ? card.poster : card.backdrop,
                  cacheWidth: 320, fallback: GmPlate(card.title)),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: GmProgress(dur > 0 ? (pos / dur).clamp(0, 1) : 0,
                    radius: 0, track: const Color(0x33FFFFFF)),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 8),
        Row(children: [
          Expanded(
            child: Text(label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(20,
                    weight: FontWeight.w600,
                    color: focused ? gmAccent : gmText)),
          ),
          const SizedBox(width: 12),
          Text(card.left, style: gmStyle(20, color: const Color(0xFF9FB3C3))),
        ]),
      ]),
    );
  }
}

/// Kort i Topp 10: stor konturerad siffra och affisch 140×210.
class GmVodTopCard extends StatelessWidget {
  const GmVodTopCard(this.card, this.rank, {super.key, required this.focused});
  final GmVodCard card;
  final int rank;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..color = focused ? gmAccent : const Color(0xFF5F7A90);
    return SizedBox(
      height: 214,
      child: Row(crossAxisAlignment: CrossAxisAlignment.end, children: [
        Transform.translate(
          offset: const Offset(14, 18),
          child: Text('$rank',
              style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 150,
                  height: 1,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -6,
                  decoration: TextDecoration.none,
                  foreground: stroke)),
        ),
        Container(
          width: 140,
          height: 210,
          foregroundDecoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
                color: focused ? gmText : Colors.transparent, width: 4),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: Stack(fit: StackFit.expand, children: [
              GmImage(card.poster,
                  cacheWidth: 190, fallback: GmPlate(card.title)),
              if (card.quality.startsWith('4K') || card.quality == '8K')
                Positioned(
                    top: 8,
                    left: 8,
                    child: GmTag(card.quality,
                        size: 15, color: const Color(0xD906101A), bold: true)),
            ]),
          ),
        ),
      ]),
    );
  }
}

/// Vald titel: namn, år, längd, betyg, genre och handling.
class GmVodHero extends StatelessWidget {
  const GmVodHero(
      {super.key,
      required this.card,
      this.plotLines = 3,
      this.buttons = false,
      this.focusedButton,
      this.kicker = ''});
  final GmVodCard card;
  final int plotLines;

  /// Knapparna Fortsätt/Spela och Min lista under handlingen.
  final bool buttons;
  final int? focusedButton;

  /// Rad över titeln, t.ex. "SERIE · HBO MAX".
  final String kicker;

  /// "Fortsätt från 47 min", "Fortsätt S2 A5 · 18 min kvar" eller "Spela".
  static String playLabel(GmVodCard card) {
    final r = card.resume;
    if (r == null) return gt('play.play');
    if (card.isSeries) {
      final left = card.left;
      return gt('play.resumeWhat', {
        'what': '${gmEpisodeLabel(r['label'])}${left.isEmpty ? '' : ' · $left'}'
      });
    }
    return gt(
        'play.resumeFrom', {'time': gmVodDuration((r['pos'] as num?) ?? 0)});
  }

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (kicker.isNotEmpty) ...[
        Text(kicker.toUpperCase(),
            style: gmStyle(20,
                    weight: FontWeight.w700, color: const Color(0xFF9FB3C3))
                .copyWith(letterSpacing: 1.6)),
        const SizedBox(height: 6),
      ],
      Text(card.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: gmStyle(60, weight: FontWeight.w700, color: gmAccent)),
      const SizedBox(height: 8),
      Text(card.meta,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: gmStyle(23, color: gmMuted)),
      const SizedBox(height: 12),
      Row(children: [
        if (card.quality.isNotEmpty && card.quality != 'HD') ...[
          GmTag(gmVodQuality(card.quality), bold: true, size: 18),
          const SizedBox(width: 10),
        ],
        GmTag(gt(card.isSeries ? 'common.series' : 'common.movie'), size: 18),
      ]),
      const SizedBox(height: 12),
      SizedBox(
        width: 860,
        child: Text(card.plot,
            maxLines: plotLines,
            overflow: TextOverflow.ellipsis,
            style: gmStyle(22, color: gmSoft, height: 1.45)),
      ),
      if (buttons) ...[
        const SizedBox(height: 18),
        Row(children: [
          GmVodButton(playLabel(card),
              icon: Icons.play_arrow,
              primary: true,
              focused: focusedButton == 0),
          const SizedBox(width: 16),
          GmVodButton(card.inList ? gt('list.inList') : gt('list.name'),
              icon: card.inList ? Icons.check : Icons.add,
              focused: focusedButton == 1),
        ]),
      ],
    ]);
  }
}

/// Knapp 60 hög: vit (primär) eller blå; markerad är gul.
class GmVodButton extends StatelessWidget {
  const GmVodButton(this.text,
      {super.key, this.icon, this.primary = false, required this.focused});
  final String text;
  final IconData? icon;
  final bool primary;
  final bool focused;

  @override
  Widget build(BuildContext context) {
    final dark = focused || primary;
    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 28),
      decoration: BoxDecoration(
        color: focused
            ? gmFocusYellow
            : primary
                ? gmText
                : gmChip,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        if (icon != null) ...[
          Icon(icon, size: 26, color: dark ? const Color(0xFF06101A) : gmText),
          const SizedBox(width: 10),
        ],
        Text(text,
            style: gmStyle(22,
                weight: primary ? FontWeight.w700 : FontWeight.w600,
                color: dark ? const Color(0xFF06101A) : gmText)),
      ]),
    );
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
                    child: GmTag(card.quality,
                        size: 15, color: const Color(0xD906101A), bold: true)),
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
                ? '${gmEpisodeLabel(resume['label'])} · ${card.title}'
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
