// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: tablån (designens Guide-skärm, Moonfin GM:s gm_guide_screen som
// förlaga för beteendet).
//
//   Gult = markerat program, turkos = sänt (↺ när kanalen har catch-up),
//   blått = pågående och kommande, röd nu-linje. Överst dagväljare, "Hoppa
//   till Live", gruppraden (samma som på Live-start) och kategorier; nederst
//   information om programmet. Håll inne OK på en rad: favorit.
//   OK på ett sänt program med catch-up spelar det ur arkivet.
//
// Rutnätet ritas utan rullningslistor: bara de rader och program som syns
// byggs, och skärmen håller själv reda på markering, översta rad och
// tidsfönster.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/gm/gm_l10n.dart';
import '../models/channel.dart';
import '../models/epg_program.dart';
import '../services/epg_service.dart';
import '../services/playlist_manager.dart';
import '../services/viewer_profile_service.dart';
import 'gm_data.dart';
import 'gm_epg_extra.dart';
import 'gm_groups.dart';
import 'gm_play.dart';
import 'gm_region.dart';
import 'gm_ui.dart';

enum _Zone { rail, buttons, groups, pills, grid }

class GmGuideScreen extends StatefulWidget {
  const GmGuideScreen({super.key, this.initialChannel});
  final Channel? initialChannel;

  @override
  State<GmGuideScreen> createState() => _GmGuideScreenState();
}

class _GmGuideScreenState extends State<GmGuideScreen> {
  static const _rows = 8;
  static const _rowH = 66.0;
  static const _left = 140.0;
  static const _gridLeft = 400.0;
  static const _gridTop = 262.0;
  static const _gridW = 1480.0;
  static const _pxPerMin = 8.0; // 30 min = 240 px
  static const _span = Duration(minutes: 185); // _gridW / _pxPerMin
  static const _cats = ['Alla', ...gmCategoryRank];

  final _focus = FocusNode(debugLabel: 'gm-guide');
  late PlaylistManager _manager;
  late EpgService _epg;

  var _zone = _Zone.grid;

  /// Flikarna (Sverige, Spanien) ligger först i raden när de finns.
  int get _tabs => GmRegion.tabs.length;
  late var _button = _tabs + 1;
  var _railIndex = gmRailIndexOf('tabla');
  var _pill = 0;
  var _group = GmChannels.everything;
  List<GmGroup> _groups = const [];
  final _hold = GmHoldOk();
  List<Channel> _channels = const [];
  var _row = 0;
  var _top = 0;
  late DateTime _winStart;
  late DateTime _focusTime;

  // Vallista (dag eller grupp) ovanpå tablån.
  String? _menuTitle;
  List<String> _menuItems = const [];
  var _menuIndex = 0;
  void Function(int)? _menuPick;

  Timer? _tick;
  Timer? _refresh;
  String? _notice;
  Timer? _noticeTimer;
  var _opening = false;

  @override
  void initState() {
    super.initState();
    _manager = context.read<PlaylistManager>();
    _epg = context.read<EpgService>();
    _epg.addListener(_changed);
    _epg.guideRowsLoaded.addListener(_changed);
    _manager.addListener(_changed);
    GmRegion.changed.addListener(_changed);
    GmChannels.changed.addListener(_changed);
    _tick = Timer.periodic(const Duration(seconds: 30), (_) {
      if (mounted) setState(() {});
    });
    final now = DateTime.now();
    _focusTime = now;
    _winStart = _floor30(now.subtract(const Duration(minutes: 30)));
    final first = widget.initialChannel;
    // Den senast valda gruppen, om kanalen man kom från finns i den.
    _group = GmChannels.group(
        GmChannels.row(_manager.visibleChannels(category: 'tv')));
    _loadChannels();
    if (first != null && !_channels.any((c) => c.id == first.id)) {
      _group = GmChannels.groupOf(first);
      _loadChannels();
    }
    if (first != null) {
      final i = _channels.indexWhere((c) => c.id == first.id);
      if (i >= 0) _row = i;
    }
    _showRow();
  }

  @override
  void dispose() {
    _epg.removeListener(_changed);
    _epg.guideRowsLoaded.removeListener(_changed);
    _manager.removeListener(_changed);
    GmRegion.changed.removeListener(_changed);
    GmChannels.changed.removeListener(_changed);
    _hold.cancel();
    _tick?.cancel();
    _refresh?.cancel();
    _noticeTimer?.cancel();
    _focus.dispose();
    super.dispose();
  }

  void _changed() {
    if (_refresh?.isActive ?? false) return;
    _refresh = Timer(const Duration(milliseconds: 400), () {
      if (!mounted) return;
      final before = [for (final c in _channels) c.id];
      final row = _row;
      _loadChannels();
      final k = gmKeep(before, row, [for (final c in _channels) c.id]);
      _row = k.at;
      _top += k.shift;
      _showRow();
      setState(() {});
    });
  }

  static DateTime _floor30(DateTime t) =>
      DateTime(t.year, t.month, t.day, t.hour, t.minute < 30 ? 0 : 30);

  void _loadChannels() {
    final all = _manager.visibleChannels(category: 'tv');
    _groups = [
      ...GmChannels.row(all),
      const GmGroup(GmChannels.everything),
    ];
    if (!_groups.any((g) => g.id == _group)) _group = GmChannels.everything;
    var list = _group == GmChannels.everything
        ? GmRegion.channels(_manager).where((c) => !gmIsRadio(c)).toList()
        : GmChannels.channelsIn(all, _group);
    final cat = _pill == 0 ? null : _cats[_pill];
    if (cat != null) {
      list = list
          .where((c) =>
              _epg.getCurrentProgram(c.epgId)?.extra?.gmCategory == cat ||
              _epg.getNextProgram(c.epgId)?.extra?.gmCategory == cat)
          .toList();
    }
    _channels = list;
    if (_row >= list.length) _row = list.isEmpty ? 0 : list.length - 1;
  }

  Channel? get _channel => _channels.isEmpty ? null : _channels[_row];

  List<EpgProgram> _programs(Channel c) => _epg.getPrograms(c.epgId);

  /// Programmet på raden vid [_focusTime], annars det närmast efter eller
  /// före.
  EpgProgram? _focused(Channel c) {
    final list = _programs(c);
    if (list.isEmpty) return null;
    EpgProgram? before;
    for (final p in list) {
      if (p.stop.isAfter(_focusTime)) {
        return p;
      }
      before = p;
    }
    return before;
  }

  void _showRow() {
    if (_row < _top) _top = _row;
    if (_row > _top + _rows - 1) _top = _row - _rows + 1;
    if (_top < 0) _top = 0;
  }

  void _showTime() {
    final end = _winStart.add(_span);
    if (_focusTime.isBefore(_winStart) ||
        !_focusTime.isBefore(end.subtract(const Duration(minutes: 20)))) {
      _winStart = _floor30(_focusTime.subtract(const Duration(minutes: 30)));
    }
  }

  void _say(String text) {
    _noticeTimer?.cancel();
    setState(() => _notice = text);
    _noticeTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _notice = null);
    });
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
    if (ok && event is KeyRepeatEvent) return KeyEventResult.handled;
    if (_menuTitle != null) {
      if (k == LogicalKeyboardKey.arrowUp && _menuIndex > 0) _menuIndex--;
      if (k == LogicalKeyboardKey.arrowDown &&
          _menuIndex < _menuItems.length - 1) {
        _menuIndex++;
      }
      if (ok) {
        final pick = _menuPick;
        final i = _menuIndex;
        _menuTitle = null;
        pick?.call(i);
      }
      setState(() {});
      return KeyEventResult.handled;
    }
    final dx = k == LogicalKeyboardKey.arrowLeft
        ? -1
        : k == LogicalKeyboardKey.arrowRight
            ? 1
            : 0;
    final dy = k == LogicalKeyboardKey.arrowUp
        ? -1
        : k == LogicalKeyboardKey.arrowDown
            ? 1
            : k == LogicalKeyboardKey.pageUp ||
                    k == LogicalKeyboardKey.channelUp
                ? -_rows
                : k == LogicalKeyboardKey.pageDown ||
                        k == LogicalKeyboardKey.channelDown
                    ? _rows
                    : 0;
    if (dx == 0 && dy == 0 && !ok) return KeyEventResult.ignored;
    switch (_zone) {
      case _Zone.rail:
        _railIndex = (_railIndex + dy).clamp(0, gmRailItems.length - 1);
        if (dx > 0) _zone = _channels.isEmpty ? _Zone.buttons : _Zone.grid;
        if (ok) _railOk();
      case _Zone.buttons:
        if (dx < 0 && _button == 0) {
          _zone = _Zone.rail;
        } else if (dx != 0) {
          _button = (_button + dx).clamp(0, _tabs + 1);
          if (_button < _tabs) _pickTab(GmRegion.tabs[_button]);
        }
        if (dy > 0) _zone = _Zone.groups;
        if (ok) _pressButton();
      case _Zone.groups:
        if (dx != 0) {
          final to = GmChannels.step(_groups, _group, dx);
          if (to != null) {
            _pickGroup(to);
          } else if (dx < 0) {
            _zone = _Zone.rail;
          }
        }
        if (dy < 0) _zone = _Zone.buttons;
        if (dy > 0) _zone = _Zone.pills;
        if (ok && _channels.isNotEmpty) _zone = _Zone.grid;
      case _Zone.pills:
        final toRail = dx < 0 && _pill == 0;
        if (toRail) _zone = _Zone.rail;
        if (dx != 0) _pill = (_pill + dx).clamp(0, _cats.length - 1);
        if (dy < 0) _zone = _Zone.groups;
        if (dy > 0 && _channels.isNotEmpty) _zone = _Zone.grid;
        if (!toRail && (ok || dx != 0)) {
          _row = 0;
          _top = 0;
          _loadChannels();
        }
      case _Zone.grid:
        if (dy != 0) {
          if (_row == 0 && dy < 0) {
            _zone = _Zone.pills;
          } else {
            _row = (_row + dy).clamp(0, _channels.length - 1);
            _showRow();
          }
        }
        if (dx != 0) _step(dx);
        final c = _channel;
        if (ok && c != null && GmChannels.enabled) {
          _hold.down(_activate, () => _favorite(c));
        } else if (ok) {
          _activate();
        }
    }
    setState(() {});
    return KeyEventResult.handled;
  }

  void _step(int dx) {
    final c = _channel;
    if (c == null) return;
    final list = _programs(c);
    final cur = _focused(c);
    final now = DateTime.now();
    final lo = now.subtract(const Duration(days: 7));
    final hi = now.add(const Duration(days: 8));
    if (cur == null) {
      final t = _focusTime.add(Duration(minutes: 30 * dx));
      if (t.isAfter(lo) && t.isBefore(hi)) _focusTime = t;
    } else {
      final i = list.indexOf(cur) + dx;
      if (i < 0 || i >= list.length) return;
      _focusTime = list[i].start.add(const Duration(seconds: 1));
    }
    _showTime();
  }

  void _pickGroup(String id) {
    GmChannels.select(id);
    _group = id;
    _row = 0;
    _top = 0;
    _loadChannels();
  }

  /// Håll inne OK: lägg till eller ta bort favoriten.
  Future<void> _favorite(Channel c) async {
    final text = await GmChannels.toggle(c);
    if (mounted) _say(text);
  }

  /// Byter land. En vald grupp blir det nya landets första, "Alla" förblir.
  void _pickTab(String code) {
    if (code == GmRegion.current) return;
    GmRegion.pickTab(code);
    if (_group != GmChannels.everything) {
      GmChannels.select(null);
      _group = GmChannels.group(
          GmChannels.row(_manager.visibleChannels(category: 'tv')));
    }
    _row = 0;
    _top = 0;
    _loadChannels();
  }

  void _pressButton() {
    if (_button < _tabs) {
      _pickTab(GmRegion.tabs[_button]);
      if (_channels.isNotEmpty) _zone = _Zone.grid;
      return;
    }
    final now = DateTime.now();
    switch (_button - _tabs) {
      case 0:
        final days = [
          for (var d = -7; d <= 7; d++)
            DateTime(now.year, now.month, now.day + d)
        ];
        _openMenu(
            gt('guide.pickDay'),
            [for (final d in days) gmDayLabel(d, now)],
            7 +
                DateTime(_focusTime.year, _focusTime.month, _focusTime.day)
                        .difference(DateTime(now.year, now.month, now.day))
                        .inHours ~/
                    24, (i) {
          final d = days[i];
          _focusTime = i == 7
              ? now
              : DateTime(
                  d.year, d.month, d.day, _focusTime.hour, _focusTime.minute);
          _winStart =
              _floor30(_focusTime.subtract(const Duration(minutes: 30)));
          if (_channels.isNotEmpty) _zone = _Zone.grid;
        });
      case 1:
        _focusTime = now;
        _winStart = _floor30(now.subtract(const Duration(minutes: 30)));
        if (_channels.isNotEmpty) _zone = _Zone.grid;
    }
  }

  void _openMenu(
      String title, List<String> items, int index, void Function(int) pick) {
    _menuTitle = title;
    _menuItems = items;
    _menuIndex = index.clamp(0, items.length - 1);
    _menuPick = pick;
  }

  Future<void> _activate() async {
    final c = _channel;
    if (c == null || _opening) return;
    final p = _focused(c);
    final now = DateTime.now();
    if (p != null && p.start.isAfter(now)) {
      _say(gmStartsText(p.title, p.start, now));
      return;
    }
    final past = p != null && !p.stop.isAfter(now);
    if (past && !gmCanCatchup(c, p, now)) {
      _say(c.hasCatchup
          ? gtn('catchup.tooOld', c.catchupDays)
          : gt('catchup.noneFor', {'channel': c.name}));
      return;
    }
    _opening = true;
    try {
      if (past) {
        await gmPlayCatchup(context, c, p.start, _channels);
      } else {
        await gmPlayLive(context, c, _channels);
      }
    } finally {
      _opening = false;
      if (mounted) {
        _focus.requestFocus();
        setState(() {});
      }
    }
  }

  void _railOk() {
    final id = gmRailItems[_railIndex].id;
    if (id == 'tabla') {
      _zone = _channels.isEmpty ? _Zone.buttons : _Zone.grid;
    } else {
      Navigator.of(context).pop(id);
    }
  }

  void _back() {
    if (_menuTitle != null) {
      setState(() => _menuTitle = null);
    } else if (_zone != _Zone.rail) {
      setState(() => _zone = _Zone.rail);
    } else {
      Navigator.of(context).pop();
    }
  }

  // ---------- Utseende ----------

  double _x(DateTime t) => t.difference(_winStart).inSeconds / 60 * _pxPerMin;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final c = _channel;
    final p = c == null ? null : _focused(c);
    final nowX = _x(now);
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
          child: Stack(
            children: [
              Positioned(
                  left: _left,
                  top: 28,
                  child: Text(gt('nav.tabla'),
                      style: gmStyle(44,
                          weight: FontWeight.w700, color: gmAccent))),
              Positioned(
                  right: 80,
                  top: 42,
                  child: Text(
                      '${gmDayLabel(_focusTime, now)} · ${gmClock(now)}',
                      style: gmStyle(26, color: gmMuted))),
              Positioned(left: 360, top: 34, child: _buttons(now)),
              Positioned(
                  left: _left,
                  top: 94,
                  right: 40,
                  child: GmGroupRow(
                      row: _groups,
                      selected: _group,
                      focused: _zone == _Zone.groups,
                      onTap: (id) => setState(() => _pickGroup(id)))),
              Positioned(left: _left, top: 154, right: 80, child: _pills()),
              Positioned(
                  left: _gridLeft,
                  top: 212,
                  width: _gridW,
                  height: 40,
                  child: _timeHeader()),
              for (var i = 0; i < _rows && _top + i < _channels.length; i++)
                Positioned(
                  left: _left,
                  top: _gridTop + i * _rowH,
                  width: _gridLeft - _left + _gridW,
                  height: _rowH - 4,
                  child: _rowOf(_channels[_top + i], _top + i == _row, now),
                ),
              if (_channels.isEmpty)
                Positioned(
                    left: _left,
                    top: _gridTop + 40,
                    child: Text(
                        _manager.isLoading
                            ? gt('common.loadingChannels')
                            : gt('guide.noChannels'),
                        style: gmStyle(26, color: gmSoft))),
              if (nowX >= 0 && nowX <= _gridW)
                Positioned(
                  left: _gridLeft + nowX - 1.5,
                  top: 212,
                  width: 3,
                  height: _gridTop - 212 + _rows * _rowH,
                  child: const ColoredBox(color: gmLive),
                ),
              Positioned(
                  left: _left,
                  right: 80,
                  top: 806,
                  height: 250,
                  child: _detail(c, p, now)),
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: GmRail(
                  selected: 'tabla',
                  focused: _zone == _Zone.rail ? _railIndex : null,
                  profile: context.read<ViewerProfileService>().active.name,
                  onTap: (i) {
                    _railIndex = i;
                    _railOk();
                  },
                ),
              ),
              if (_menuTitle != null) Positioned.fill(child: _menu()),
              if (_notice != null)
                Positioned(
                    left: 0, right: 0, bottom: 30, child: GmNotice(_notice!)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _pillBox(String text, {required bool focused, bool selected = false}) {
    return Container(
      margin: const EdgeInsets.only(right: 14),
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
      decoration: BoxDecoration(
        color: focused
            ? gmFocusYellow
            : selected
                ? gmAccent
                : gmChip,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Text(text,
          style: gmStyle(22,
              weight: FontWeight.w600,
              color: focused || selected ? gmInk : gmText)),
    );
  }

  Widget _buttons(DateTime now) {
    final labels = [
      gt('guide.pickDayIs', {'day': gmDayLabel(_focusTime, now)}),
      gt('guide.toLive'),
    ];
    return Row(children: [
      if (_tabs > 0) ...[
        GmRegionTabs(
            focused: _zone == _Zone.buttons && _button < _tabs,
            onTap: (code) => setState(() => _pickTab(code))),
        const SizedBox(width: 16),
      ],
      for (var i = 0; i < labels.length; i++)
        _pillBox(labels[i],
            focused: _zone == _Zone.buttons && _button == _tabs + i)
    ]);
  }

  Widget _pills() => Row(children: [
        for (var i = 0; i < _cats.length; i++)
          _pillBox(gtData(_cats[i]),
              focused: _zone == _Zone.pills && _pill == i, selected: _pill == i)
      ]);

  Widget _timeHeader() {
    return Stack(clipBehavior: Clip.none, children: [
      for (var t = _winStart;
          t.isBefore(_winStart.add(_span));
          t = t.add(const Duration(minutes: 30)))
        Positioned(
            left: _x(t) + 6,
            top: 4,
            child: Text(gmClock(t),
                style: gmStyle(22, weight: FontWeight.w600, color: gmMuted))),
    ]);
  }

  Widget _rowOf(Channel c, bool rowFocused, DateTime now) {
    final end = _winStart.add(_span);
    final focused = rowFocused && _zone == _Zone.grid ? _focused(c) : null;
    final cat = _pill == 0 ? null : _cats[_pill];
    final cells = <Widget>[];
    var any = false;
    for (final p in _programs(c)) {
      if (!p.stop.isAfter(_winStart)) continue;
      if (!p.start.isBefore(end)) break;
      any = true;
      final left = _x(p.start).clamp(0.0, _gridW);
      final right = _x(p.stop).clamp(0.0, _gridW);
      if (right - left < 6) continue;
      final isFocused = identical(p, focused) ||
          (focused != null && p.start == focused.start);
      final past = !p.stop.isAfter(now);
      final live = !past && !p.start.isAfter(now);
      final replay = past && gmCanCatchup(c, p, now);
      final bg = isFocused
          ? gmFocusYellow
          : past
              ? gmPast
              : live
                  ? gmNowBlue
                  : gmFuture;
      final dim = (cat != null && p.extra?.gmCategory != cat) ||
          (past && !replay && !isFocused);
      cells.add(Positioned(
        left: left,
        width: right - left - 3,
        top: 0,
        bottom: 0,
        child: Opacity(
          opacity: dim ? .45 : 1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.centerLeft,
            decoration: BoxDecoration(
                color: bg, borderRadius: BorderRadius.circular(8)),
            child: Text('${replay ? '↺ ' : ''}${p.title}',
                maxLines: 1,
                overflow: TextOverflow.clip,
                softWrap: false,
                style: gmStyle(21,
                    weight: FontWeight.w600,
                    color: isFocused || past ? gmInk : gmText)),
          ),
        ),
      ));
    }
    if (!any) {
      final f = rowFocused && _zone == _Zone.grid;
      cells.add(Positioned.fill(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          alignment: Alignment.centerLeft,
          decoration: BoxDecoration(
              color: f ? gmFocusYellow : gmPanel,
              borderRadius: BorderRadius.circular(8)),
          child: Text(gt('epg.noInfo'),
              style: gmStyle(20, color: f ? gmInk : gmFaint)),
        ),
      ));
    }
    return Row(children: [
      Container(
        width: _gridLeft - _left - 6,
        margin: const EdgeInsets.only(right: 6),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
            color: rowFocused ? gmChipSolid : gmPanel,
            borderRadius: BorderRadius.circular(8)),
        child: Stack(clipBehavior: Clip.none, children: [
          GmGuideChannel(number: c.number, name: c.name, logoUrl: c.logoUrl),
          if (GmChannels.enabled && GmChannels.isFavorite(c))
            const Positioned(
              top: -6,
              right: -8,
              child: Icon(Icons.star_rounded, size: 18, color: gmFocusYellow),
            ),
        ]),
      ),
      Expanded(child: ClipRect(child: Stack(children: cells))),
    ]);
  }

  Widget _detail(Channel? c, EpgProgram? p, DateTime now) {
    if (c == null) return const SizedBox.shrink();
    final past = p != null && !p.stop.isAfter(now);
    final live = p != null && !past && !p.start.isAfter(now);
    final replay = p != null && past && gmCanCatchup(c, p, now);
    final hint = _zone != _Zone.grid
        ? ''
        : p == null || live
            ? gt('guide.okLive')
            : replay
                ? gt('guide.okCatchup')
                : past
                    ? gt('catchup.none')
                    : gt('time.starts', {'time': gmClock(p.start)});
    final catchup = gmCatchupLabel(c);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
          color: gmPanel, borderRadius: BorderRadius.circular(14)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: SizedBox(
              width: 380,
              height: 214,
              child: GmImage(p?.extra?.image,
                  cacheWidth: 380, fallback: GmPlate(p?.title ?? c.name))),
        ),
        const SizedBox(width: 26),
        Expanded(
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(p?.title ?? c.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(34, weight: FontWeight.w700, color: gmAccent)),
            const SizedBox(height: 6),
            Text(
                p == null
                    ? c.name
                    : '${gmDayLabel(p.start, now)} ${gmClock(p.start)} – '
                        '${gmClock(p.stop)} · ${c.name}'
                        '${p.extra?.subtitle == null ? '' : ' · ${p.extra!.subtitle}'}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(22, color: gmMuted)),
            const SizedBox(height: 10),
            Wrap(spacing: 10, children: [
              if (live) const GmTag.live(size: 17),
              if (replay)
                const GmTag('↺ CATCH-UP',
                    size: 17, color: gmPast, textColor: gmInk, bold: true),
              for (final t in gmProgramTags(p)) GmTag(t, size: 17),
              if (catchup != null) GmTag(catchup, size: 17),
            ]),
            const SizedBox(height: 10),
            Text(p?.description ?? '',
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(21, color: gmSoft, height: 1.4)),
          ]),
        ),
        const SizedBox(width: 20),
        Text(hint, style: gmStyle(21, weight: FontWeight.w600, color: gmDim)),
      ]),
    );
  }

  Widget _menu() {
    const visible = 9;
    final start = (_menuIndex - visible ~/ 2)
        .clamp(0, (_menuItems.length - visible).clamp(0, 9999));
    return ColoredBox(
      color: const Color(0xB306101A),
      child: Center(
        child: Container(
          width: 520,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
              color: gmPanel,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: gmChipSolid, width: 2)),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text(_menuTitle!,
                style: gmStyle(30, weight: FontWeight.w700, color: gmAccent)),
            const SizedBox(height: 14),
            for (var i = start;
                i < _menuItems.length && i < start + visible;
                i++)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.symmetric(vertical: 3),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                decoration: BoxDecoration(
                    color: i == _menuIndex ? gmFocusYellow : gmChip,
                    borderRadius: BorderRadius.circular(10)),
                child: Text(_menuItems[i],
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: gmStyle(24,
                        weight: FontWeight.w600,
                        color: i == _menuIndex ? gmInk : gmText)),
              ),
          ]),
        ),
      ),
    );
  }
}

/// Kanalen längst till vänster i tablåraden: nummer, logga (annars namnet som
/// textlogga) och namn.
class GmGuideChannel extends StatelessWidget {
  const GmGuideChannel(
      {super.key,
      required this.number,
      required this.name,
      required this.logoUrl});
  final int? number;
  final String name;
  final String? logoUrl;

  @override
  Widget build(BuildContext context) => Row(children: [
        SizedBox(
            width: 44,
            child: Text(number?.toString() ?? '',
                style: gmStyle(18, color: gmDim))),
        SizedBox(
            width: 96,
            height: 40,
            child: GmImage(logoUrl,
                fit: BoxFit.contain,
                cacheWidth: 192,
                fallback: GmTextLogo(name))),
        const SizedBox(width: 10),
        Expanded(
            child: Text(name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(19, weight: FontWeight.w600))),
      ]);
}
