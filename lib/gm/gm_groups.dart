// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: gruppraden (Favoriter, Senast sedda, profilens grupper) på
// Live-start, Tablå och kanalremsan, och "Visa grupper" för en profil.
//
//   Favoriterna och valda grupper ligger i hubben, per profil
//   (/vod/channels), och ändras också på kontosidan. Hubbens senaste svar
//   sparas på enheten, så att raden står rätt direkt. Senast vald grupp och
//   senast sedda kanaler sparas per profil på enheten.
//
//   En grupp heter som i hubben: "SE:Sport", "ES:Deportes". En kanal känns
//   igen på hubbens stream_id.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/gm/gm_l10n.dart';
import '../models/channel.dart';
import 'gm_auth.dart';
import 'gm_hub.dart';
import 'gm_profiles.dart';
import 'gm_region.dart';
import 'gm_ui.dart';

/// En grupp i raden eller i "Visa grupper".
class GmGroup {
  const GmGroup(this.id, {this.show = true});
  final String id;
  final bool show;

  String get region => id.split(':').first;
}

class GmChannels {
  GmChannels._();

  static const favorites = 'favorites', recent = 'recent', everything = 'all';
  static const _maxRecent = 20;
  static const _headers = {'Content-Type': 'application/json'};

  /// Räknas upp när favoriter, grupper eller vald grupp har ändrats.
  static final changed = ValueNotifier<int>(0);

  static SharedPreferences? _prefs;
  static int? _profile;
  static List<String> _favorites = const [];
  static List<GmGroup> _groups = const [];
  static List<String> _recent = const [];
  static String? _group;

  static String _key(String what, [int? id]) => 'gm_${what}_${id ?? _profile}';

  /// Barnprofilen har sina egna kanaler och ingen grupprad.
  static bool get enabled => !GmProfiles.kids;

  @visibleForTesting
  static void reset() {
    _prefs = null;
    _profile = null;
    _favorites = _recent = const [];
    _groups = const [];
    _group = null;
  }

  // ---------- Det som sparas ----------

  /// Läser den valda profilens val: först det som står på enheten, sedan
  /// hubbens ([fetch]).
  static Future<void> load({bool fetch = true}) async {
    final prefs = _prefs = await SharedPreferences.getInstance();
    final id = GmProfiles.active?.id;
    if (id != _profile) {
      _profile = id;
      _favorites = const [];
      _groups = const [];
      _recent = prefs.getStringList(_key('recent')) ?? const [];
      _group = prefs.getString(_key('group'));
      final saved = prefs.getString(_key('channels'));
      if (saved != null) _read(jsonDecode(saved) as Map<String, dynamic>);
      changed.value++;
    }
    if (!fetch || id == null || !GmHub.enabled) return;
    try {
      final j = await get(id);
      if (id == _profile) apply(j);
    } catch (e) {
      debugPrint('GM: kanalvalen gick inte att hämta (${e.runtimeType})');
    }
  }

  static void _read(Map<String, dynamic> j) {
    _favorites = [
      for (final f in j['favorites'] as List? ?? const [])
        '${(f as Map)['stream_id']}'
    ];
    _groups = groupsOf(j);
  }

  static List<GmGroup> groupsOf(Map<String, dynamic> j) => [
        for (final g in j['groups'] as List? ?? const [])
          GmGroup((g as Map)['id'] as String, show: g['show'] != false)
      ];

  /// Hubbens svar för den valda profilen.
  static void apply(Map<String, dynamic> j) {
    final text = jsonEncode(j);
    if (_prefs?.getString(_key('channels')) == text) return;
    _read(j);
    unawaited(_prefs?.setString(_key('channels'), text));
    changed.value++;
  }

  /// En borttagen profils val: numret kan komma tillbaka på en ny profil.
  static Future<void> forget(int id) async {
    final prefs = await SharedPreferences.getInstance();
    for (final what in ['recent', 'group', 'channels']) {
      await prefs.remove(_key(what, id));
    }
    if (id == _profile) _profile = null;
  }

  static Future<Map<String, dynamic>> _ask(
      Future<http.Response> Function(Uri uri) send,
      [String path = '']) async {
    final res = await send(Uri.parse('${await GmHub.base()}/vod/channels$path'))
        .timeout(const Duration(seconds: 10));
    if (!GmAuth.check(res) || res.statusCode != 200) {
      throw Exception('Hubben svarade ${res.statusCode}');
    }
    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  }

  static Future<Map<String, dynamic>> get(int profile) => _ask(
      (u) => gmHttp.get(u.replace(queryParameters: {'profile': '$profile'})));

  /// Sparar grupperna för en profil, kanske en annan än den valda.
  static Future<void> saveGroups(int profile, List<GmGroup> groups) async {
    final body = jsonEncode({
      'profile': profile,
      'groups': [
        for (final g in groups) {'id': g.id, 'show': g.show}
      ]
    });
    final j = await _ask(
        (u) => gmHttp.put(u, headers: _headers, body: body), '/groups');
    if (profile == _profile) apply(j);
  }

  static bool isFavorite(Channel c) =>
      c.streamId != null && _favorites.contains(c.streamId);

  /// Lägger till eller tar bort [c]. Svarar med texten som ska visas.
  static Future<String> toggle(Channel c) async {
    final id = _profile, on = !isFavorite(c);
    if (id == null || c.streamId == null) return gt('fav.failed');
    try {
      final body = jsonEncode({'profile': id, 'channel': c.streamId, 'on': on});
      final j = await _ask(
          (u) => gmHttp.post(u, headers: _headers, body: body), '/favorites');
      if (id == _profile) apply(j);
      return gt(on ? 'fav.added' : 'fav.removed');
    } catch (e) {
      debugPrint('GM: favoriten gick inte att spara (${e.runtimeType})');
      return gt('fav.failed');
    }
  }

  /// En kanal började spelas.
  static void note(Channel c) {
    final sid = c.streamId;
    if (!enabled || !c.isLive || sid == null || _profile == null) return;
    if (_recent.firstOrNull == sid) return;
    _recent =
        [sid, ..._recent.where((s) => s != sid)].take(_maxRecent).toList();
    unawaited(_prefs?.setStringList(_key('recent'), _recent));
    changed.value++;
  }

  // ---------- Raden ----------

  static String groupOf(Channel c) =>
      '${GmRegion.of(c)}:${GmRegion.groupName(c.group)}';

  static String label(String id) => switch (id) {
        favorites => gt('group.favorites'),
        recent => gt('group.recent'),
        everything => gt('group.all'),
        _ => _named(id),
      };

  /// Gruppens namn. Med Alla har de andra listornas grupper landet framför
  /// ("ES · Deportes"), som i hubbens lista.
  static String _named(String id) {
    final at = id.indexOf(':');
    final land = id.substring(0, at), name = gtData(id.substring(at + 1));
    return GmRegion.mixed && land != GmRegion.account.first
        ? '$land · $name'
        : name;
  }

  /// Gruppraden för landet som visas: grupper som har kanaler i [all].
  static List<GmGroup> row(List<Channel> all, {String? region}) {
    if (!enabled) return const [];
    final land = region ?? GmRegion.current;
    final has = {
      for (final c in all)
        if (c.group.trim().isNotEmpty &&
            (land == GmRegion.both || GmRegion.of(c) == land))
          groupOf(c)
    };
    final known = {for (final g in _groups) g.id};
    return [
      if (channelsIn(all, favorites).isNotEmpty) const GmGroup(favorites),
      const GmGroup(recent),
      for (final g in _groups)
        if (g.show && has.contains(g.id)) g,
      for (final id in has)
        if (!known.contains(id)) GmGroup(id),
    ];
  }

  /// Vald grupp: den senaste om den finns i [row], annars profilens första.
  static String group(List<GmGroup> row) {
    if (row.any((g) => g.id == _group)) return _group!;
    return (row.where((g) => g.id.contains(':')).firstOrNull ?? row.firstOrNull)
            ?.id ??
        recent;
  }

  /// Väljer en grupp. null = profilens första.
  static void select(String? id) {
    if (id == _group || id == everything) return;
    _group = id;
    if (_profile != null) {
      unawaited(id == null
          ? _prefs?.remove(_key('group'))
          : _prefs?.setString(_key('group'), id));
    }
    changed.value++;
  }

  /// Nästa eller förra gruppen i [row]. null = redan ytterst.
  static String? step(List<GmGroup> row, String from, int by) {
    final i = row.indexWhere((g) => g.id == from) + by;
    return i < 0 || i >= row.length ? null : row[i].id;
  }

  static List<Channel> channelsIn(List<Channel> all, String group) {
    if (group != favorites && group != recent) {
      return [
        for (final c in all)
          if (groupOf(c) == group) c
      ];
    }
    final by = {
      for (final c in all)
        if (GmRegion.allows(c)) c.streamId: c
    };
    return [
      for (final sid in group == favorites ? _favorites : _recent)
        if (by[sid] case final c?) c
    ];
  }
}

/// OK som antingen trycks kort eller hålls inne. Sidan anropar [down] när OK
/// trycks ned på en kanal och [up] för varje släppt tangent.
class GmHoldOk {
  Timer? _timer;
  VoidCallback? _tap;

  void down(VoidCallback tap, VoidCallback hold) {
    _timer?.cancel();
    _tap = tap;
    _timer = Timer(const Duration(milliseconds: 650), () {
      _tap = null;
      hold();
    });
  }

  void up(KeyEvent event) {
    if (event is! KeyUpEvent || !gmIsSelectKey(event.logicalKey)) return;
    final tap = _tap;
    cancel();
    tap?.call();
  }

  void cancel() {
    _timer?.cancel();
    _tap = null;
  }
}

/// Gruppraden. Rullar så att den valda gruppen alltid syns.
class GmGroupRow extends StatefulWidget {
  const GmGroupRow(
      {super.key,
      required this.row,
      required this.selected,
      required this.focused,
      required this.onTap});
  final List<GmGroup> row;
  final String selected;
  final bool focused;
  final void Function(String id) onTap;

  @override
  State<GmGroupRow> createState() => _GmGroupRowState();
}

class _GmGroupRowState extends State<GmGroupRow> {
  final _at = GlobalKey();

  void _show() => WidgetsBinding.instance.addPostFrameCallback((_) {
        final c = _at.currentContext;
        if (c != null && c.mounted) Scrollable.ensureVisible(c, alignment: .5);
      });

  @override
  void initState() {
    super.initState();
    _show();
  }

  @override
  void didUpdateWidget(GmGroupRow old) {
    super.didUpdateWidget(old);
    if (old.selected != widget.selected ||
        old.row.length != widget.row.length) {
      _show();
    }
  }

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 50,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(children: [
            for (final g in widget.row)
              GestureDetector(
                key: g.id == widget.selected ? _at : null,
                onTap: () => widget.onTap(g.id),
                child: Container(
                  margin: const EdgeInsets.only(right: 14),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
                  decoration: BoxDecoration(
                    color: g.id != widget.selected
                        ? gmChip
                        : widget.focused
                            ? gmFocusYellow
                            : gmAccent,
                    borderRadius: BorderRadius.circular(24),
                  ),
                  child: Text(GmChannels.label(g.id),
                      style: gmStyle(22,
                          weight: FontWeight.w600,
                          color: g.id == widget.selected ? gmInk : gmText)),
                ),
              ),
          ]),
        ),
      );
}

/// "Visa grupper" för en profil: OK kryssar i, vänster och höger flyttar
/// gruppen upp och ned. Sparas när sidan lämnas.
class GmGroupsScreen extends StatefulWidget {
  const GmGroupsScreen({super.key, required this.profile});
  final GmProfile profile;

  @override
  State<GmGroupsScreen> createState() => _GmGroupsScreenState();
}

class _GmGroupsScreenState extends State<GmGroupsScreen> {
  static const _rows = 11;
  final _focus = FocusNode(debugLabel: 'gm-groups');
  List<GmGroup>? _all;
  var _index = 0;
  var _top = 0;
  var _dirty = false;
  var _saving = false;
  String? _notice;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final j = await GmChannels.get(widget.profile.id);
      if (mounted) setState(() => _all = GmChannels.groupsOf(j));
    } catch (_) {
      if (mounted) setState(() => _notice = gt('profile.loadFailed'));
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final k = event.logicalKey;
    final all = _all;
    if (k == LogicalKeyboardKey.arrowUp) {
      if (_index > 0) _index--;
    } else if (k == LogicalKeyboardKey.arrowDown) {
      if (_index < (all?.length ?? 0) - 1) _index++;
    } else if (k == LogicalKeyboardKey.arrowLeft) {
      _move(-1);
    } else if (k == LogicalKeyboardKey.arrowRight) {
      _move(1);
    } else if (gmIsSelectKey(k)) {
      if (event is KeyDownEvent) _tick(_index);
    } else {
      return KeyEventResult.ignored;
    }
    if (_index < _top) _top = _index;
    if (_index >= _top + _rows) _top = _index - _rows + 1;
    setState(() {});
    return KeyEventResult.handled;
  }

  void _move(int by) {
    final all = _all, to = _index + by;
    if (_saving || all == null || to < 0 || to >= all.length) return;
    all.insert(to, all.removeAt(_index));
    _index = to;
    _dirty = true;
    _notice = null;
  }

  void _tick(int i) {
    final all = _all;
    if (_saving || all == null || i >= all.length) return;
    final g = all[i];
    if (g.show && all.where((x) => x.show).length == 1) {
      _notice = gt('groups.one');
      return;
    }
    all[i] = GmGroup(g.id, show: !g.show);
    _dirty = true;
    _notice = null;
  }

  Future<void> _leave() async {
    if (_saving) return;
    final nav = Navigator.of(context);
    if (_dirty) {
      setState(() => _saving = true);
      try {
        await GmChannels.saveGroups(widget.profile.id, _all!);
      } catch (_) {
        // Bakåt en gång till lämnar sidan utan att spara.
        if (mounted) {
          setState(() {
            _saving = _dirty = false;
            _notice = gt('profile.saveFailed');
          });
        }
        return;
      }
    }
    if (mounted) nav.pop();
  }

  Widget _line(GmGroup g, int i, bool regions) {
    final focused = i == _index;
    final color = focused ? gmInk : (g.show ? gmText : gmFaint);
    return GestureDetector(
      onTap: () => setState(() {
        _index = i;
        _tick(i);
      }),
      child: Container(
        height: 58,
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 22),
        decoration: BoxDecoration(
            color: focused ? gmFocusYellow : const Color(0xFF16293B),
            borderRadius: BorderRadius.circular(10)),
        child: Row(children: [
          Icon(g.show ? Icons.check_box_rounded : Icons.check_box_outline_blank,
              size: 32, color: color),
          const SizedBox(width: 20),
          Expanded(
              child: Text(
                  GmChannels.label(g.id) +
                      (regions ? ' · ${GmRegion.name(g.region)}' : ''),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: gmStyle(25, weight: FontWeight.w600, color: color))),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final all = _all ?? const <GmGroup>[];
    final regions = {for (final g in all) g.region}.length > 1;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) unawaited(_leave());
      },
      child: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _onKey,
        child: GmCanvas(
          child: Center(
            child: SizedBox(
              width: 900,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 60),
                    Text(gt('groups.title'),
                        style: gmStyle(48, weight: FontWeight.w700)),
                    const SizedBox(height: 6),
                    Text(widget.profile.name,
                        style: gmStyle(26, color: gmMuted)),
                    const SizedBox(height: 22),
                    for (var i = _top; i < all.length && i < _top + _rows; i++)
                      _line(all[i], i, regions),
                    const SizedBox(height: 20),
                    Text(
                        _notice ??
                            (_saving
                                ? gt('profile.saving')
                                : _all == null
                                    ? gt('common.loading')
                                    : gt('groups.keys')),
                        style: gmStyle(22,
                            color: _notice == null ? gmMuted : gmFocusYellow)),
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}
