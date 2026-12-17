// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: Sök över kanaler, filmer och serier.
//
//   Bokstäverna väljs med fjärrkontrollen i rutnätet till vänster (ingen
//   skärmtangentbord från boxen). Resultatet visas i tre rader: Kanaler (ur
//   listan: namn eller det som sänds nu), Filmer och Serier (hubbens sök).
//   OK på en kanal spelar den; OK på en film eller serie öppnar titelns sida.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../l10n/gm/gm_l10n.dart';
import '../models/channel.dart';
import '../services/epg_service.dart';
import '../services/playlist_manager.dart';
import 'gm_data.dart';
import 'gm_region.dart';
import 'gm_play.dart';
import 'gm_ui.dart';
import 'gm_vod.dart';
import 'gm_vod_detail.dart';
import 'gm_vod_screen.dart';

enum _Zone { keys, rows }

class _Row {
  _Row(this.id, this.title, {this.channels = const [], this.cards = const []});
  final String id;
  final String title;
  final List<Channel> channels;
  final List<GmVodCard> cards;
  bool get isChannels => id == 'channels';
  int get length => isChannels ? channels.length : cards.length;
}

class GmSearchScreen extends StatefulWidget {
  const GmSearchScreen({super.key, this.query = ''});

  /// Sök direkt efter detta (AI-verktygen).
  final String query;

  @override
  State<GmSearchScreen> createState() => _GmSearchScreenState();
}

class _GmSearchScreenState extends State<GmSearchScreen> {
  static const _cols = 6;
  static List<String> get _keys => [
        ...['A', 'B', 'C', 'D', 'E', 'F'],
        ...['G', 'H', 'I', 'J', 'K', 'L'],
        ...['M', 'N', 'O', 'P', 'Q', 'R'],
        ...['S', 'T', 'U', 'V', 'W', 'X'],
        ...['Y', 'Z', ...gt('search.letters').split(''), '-'],
        ...['1', '2', '3', '4', '5', '6'],
        ...['7', '8', '9', '0', '␣', '⌫'],
        _clear,
      ];
  static const _clear = 'clear';
  static const _left = 620.0;

  final _focus = FocusNode(debugLabel: 'gm-search');
  late final PlaylistManager _manager;
  late final EpgService _epg;
  var _query = '';
  var _zone = _Zone.keys;
  var _key = 0;
  var _sec = 0;
  final _index = <String, int>{};
  final _first = <String, int>{};
  List<Channel> _channels = const [];
  List<GmVodCard> _movies = const [];
  List<GmVodCard> _series = const [];
  Timer? _debounce;
  var _searching = false;
  var _asked = 0;
  var _opening = false;

  @override
  void initState() {
    super.initState();
    _manager = context.read<PlaylistManager>();
    _epg = context.read<EpgService>();
    if (widget.query.isNotEmpty) {
      _query = widget.query;
      _typed();
    }
  }

  @override
  void dispose() {
    _debounce?.cancel();
    _focus.dispose();
    super.dispose();
  }

  List<_Row> get _rows => [
        if (_channels.isNotEmpty)
          _Row('channels', gt('row.channels'), channels: _channels),
        if (_movies.isNotEmpty) _Row('movies', gt('nav.film'), cards: _movies),
        if (_series.isNotEmpty)
          _Row('series', gt('nav.serier'), cards: _series),
      ];

  static String _fold(String s) => s
      .toLowerCase()
      .replaceAll(RegExp('[åäá]'), 'a')
      .replaceAll(RegExp('[öó]'), 'o')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll(RegExp('[úü]'), 'u')
      .replaceAll('ñ', 'n')
      .replaceAll(RegExp('[^a-z0-9]'), '');

  void _typed() {
    final q = _fold(_query);
    // Kanaler direkt ur listan: namnet först, sedan det som sänds just nu.
    final byName = <Channel>[];
    final byProgram = <Channel>[];
    if (q.length >= 2) {
      for (final c in _manager.visibleChannels(category: 'tv')) {
        if (gmIsRadio(c) || !GmRegion.allows(c)) continue;
        final name = _fold(c.name);
        if (name.contains(q)) {
          name.startsWith(q) ? byName.insert(0, c) : byName.add(c);
        } else if (_fold(_epg.getCurrentProgram(c.epgId)?.title ?? '')
            .contains(q)) {
          byProgram.add(c);
        }
      }
    }
    _channels = [...byName, ...byProgram].take(40).toList();
    _sec = 0;
    _index.clear();
    _first.clear();
    _debounce?.cancel();
    if (q.length < 2) {
      _movies = const [];
      _series = const [];
      _searching = false;
      return;
    }
    _searching = true;
    _debounce = Timer(const Duration(milliseconds: 450), _ask);
  }

  Future<void> _ask() async {
    final mine = ++_asked;
    final q = _query.trim();
    try {
      final hits = GmVod.enabled ? await GmVod.search(q) : <GmVodCard>[];
      if (!mounted || mine != _asked) return;
      setState(() {
        _movies = [
          for (final h in hits)
            if (!h.isSeries) h
        ];
        _series = [
          for (final h in hits)
            if (h.isSeries) h
        ];
        _searching = false;
      });
    } catch (_) {
      if (mounted && mine == _asked) setState(() => _searching = false);
    }
  }

  void _press(String k) {
    switch (k) {
      case '⌫':
        if (_query.isNotEmpty) {
          _query = _query.substring(0, _query.length - 1);
        }
      case '␣':
        if (_query.isNotEmpty && !_query.endsWith(' ')) _query += ' ';
      case _clear:
        _query = '';
      default:
        if (_query.length < 40) _query += k;
    }
    _typed();
  }

  int _per(_Row r) => r.isChannels ? 4 : 7;

  void _show(_Row r, int i) {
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
    if (dx == 0 && dy == 0 && !ok) {
      // Ett riktigt tangentbord (eller fjärrens sifferknappar) skriver direkt.
      final ch = event.character;
      if (ch != null && RegExp(r'^[\wåäöÅÄÖáéíóúüñÁÉÍÓÚÜÑ \-]$').hasMatch(ch)) {
        setState(() => _press(ch == ' ' ? '␣' : ch.toUpperCase()));
        return KeyEventResult.handled;
      }
      return KeyEventResult.ignored;
    }
    final rows = _rows;
    if (_zone == _Zone.keys) {
      final last = _keys.length - 1;
      if (ok) {
        _press(_keys[_key]);
      } else if (_key == last) {
        // "Rensa" ligger ensam under rutnätet.
        if (dy < 0) _key = last - _cols;
        if (dx > 0 && rows.isNotEmpty) _zone = _Zone.rows;
      } else if (dx > 0 && _key % _cols == _cols - 1) {
        if (rows.isNotEmpty) _zone = _Zone.rows;
      } else if (dx != 0) {
        if (!(dx < 0 && _key % _cols == 0)) _key += dx;
      } else if (dy != 0) {
        final to = _key + dy * _cols;
        _key = to < 0 ? _key : (to >= last ? last : to);
      }
    } else if (rows.isEmpty) {
      _zone = _Zone.keys;
    } else {
      if (_sec >= rows.length) _sec = rows.length - 1;
      final r = rows[_sec];
      final i = (_index[r.id] ?? 0).clamp(0, r.length - 1);
      if (dx < 0 && i == 0) {
        _zone = _Zone.keys;
      } else if (dx != 0) {
        final j = (i + dx).clamp(0, r.length - 1);
        _index[r.id] = j;
        _show(r, j);
      }
      if (dy != 0) _sec = (_sec + dy).clamp(0, rows.length - 1);
      if (ok) _open(r, i);
    }
    setState(() {});
    return KeyEventResult.handled;
  }

  Future<void> _open(_Row r, int i) async {
    if (_opening) return;
    _opening = true;
    final nav = Navigator.of(context);
    try {
      if (r.isChannels) {
        await gmPlayLive(context, r.channels[i], r.channels);
      } else {
        final picked = await nav.push(MaterialPageRoute<Object?>(
            builder: (_) => GmVodDetail(card: r.cards[i])));
        if (!mounted) return;
        if (picked is String) return nav.pop(picked);
      }
      if (mounted) _focus.requestFocus();
    } finally {
      _opening = false;
    }
  }

  void _back() {
    if (_zone == _Zone.rows) {
      setState(() => _zone = _Zone.keys);
    } else {
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final rows = _rows;
    final sec = rows.isEmpty ? 0 : _sec.clamp(0, rows.length - 1);
    final now = DateTime.now();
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
            Positioned(
                left: 110,
                top: 50,
                child: Text(gt('nav.sok'),
                    style:
                        gmStyle(30, weight: FontWeight.w600, color: gmMuted))),
            Positioned(
              left: 110,
              top: 104,
              width: 440,
              child: Container(
                height: 64,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                alignment: Alignment.centerLeft,
                decoration: BoxDecoration(
                  color: gmPanel,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: gmChipSolid, width: 2),
                ),
                child: Text(_query.isEmpty ? gt('search.hint') : '$_query▏',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: gmStyle(28,
                        weight: FontWeight.w600,
                        color: _query.isEmpty ? gmMuted : gmText)),
              ),
            ),
            Positioned(left: 110, top: 190, width: 440, child: _keyboard()),
            if (rows.isEmpty)
              Positioned(
                left: _left,
                top: 120,
                width: 1100,
                child: Text(
                    _query.trim().length < 2
                        ? gt('search.start')
                        : _searching
                            ? gt('search.searching')
                            : gt('search.none', {'query': _query.trim()}),
                    style: gmStyle(28, color: gmSoft, height: 1.4)),
              ),
            for (var r = 0; r < rows.length; r++)
              Positioned(
                left: _left - 20,
                right: 0,
                top: 50.0 + _topOf(rows, r),
                height: rows[r].isChannels ? 250 : 340,
                child: _row(
                    rows[r], r == sec && _zone == _Zone.rows, r == sec, now),
              ),
          ]),
        ),
      ),
    );
  }

  double _topOf(List<_Row> rows, int r) {
    var y = 0.0;
    for (var i = 0; i < r; i++) {
      y += rows[i].isChannels ? 258 : 348;
    }
    return y;
  }

  Widget _keyboard() {
    Widget key(int i, {double width = 64}) {
      final on = _zone == _Zone.keys && i == _key;
      return Container(
        width: width,
        height: 64,
        margin: const EdgeInsets.only(right: 10, bottom: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? gmFocusYellow : const Color(0x99203A52),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(_keys[i] == _clear ? gt('search.clear') : _keys[i],
            style: gmStyle(26,
                weight: FontWeight.w600, color: on ? gmInk : gmText)),
      );
    }

    final last = _keys.length - 1;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      for (var r = 0; r * _cols < last; r++)
        Row(children: [
          for (var c = 0; c < _cols && r * _cols + c < last; c++)
            key(r * _cols + c)
        ]),
      key(last, width: 212),
      const SizedBox(height: 8),
      Text(gt('search.keys'), style: gmStyle(19, color: gmMuted)),
    ]);
  }

  Widget _row(_Row r, bool focusedRow, bool here, DateTime now) {
    final first = _first[r.id] ?? 0;
    final focused = focusedRow ? (_index[r.id] ?? 0) : -1;
    return Opacity(
      opacity: here || _zone == _Zone.keys ? 1 : .55,
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Text('${r.title} · ${r.length}',
              style: gmStyle(28, weight: FontWeight.w500, color: gmMuted)),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: SizedBox(
            height: r.isChannels ? 200 : 290,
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
                              right: r.isChannels ? GmChannelCard.gap : 22,
                              top: 4,
                              left: 2),
                          child: r.isChannels
                              ? _channel(r.channels[i], i == focused, now)
                              : SizedBox(
                                  height: 280,
                                  child: FittedBox(
                                      alignment: Alignment.topLeft,
                                      child: GmVodPoster(r.cards[i],
                                          focused: i == focused))),
                        ),
                    ]),
              ),
            ),
          ),
        ),
      ]),
    );
  }

  Widget _channel(Channel c, bool focused, DateTime now) {
    return GmChannelCard(
        channel: c,
        program: _epg.getCurrentProgram(c.epgId),
        next: _epg.getNextProgram(c.epgId),
        now: now,
        focused: focused);
  }
}
