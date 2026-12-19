// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: profilval ("Vem tittar?", designens Profiles).
//
//   Profilkort 220 px med initial och färg; markerad profil har vit ram och är
//   något större. OK väljer profilen, håll OK öppnar redigeringen (namn, färg,
//   barnprofil, språk för ljud och undertext). Sista kortet lägger till en ny profil.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/gm/gm_l10n.dart';
import 'gm_groups.dart';
import 'gm_profiles.dart';
import 'gm_region.dart';
import 'gm_tracks.dart';
import 'gm_ui.dart';

class GmProfileScreen extends StatefulWidget {
  const GmProfileScreen({super.key});

  @override
  State<GmProfileScreen> createState() => _GmProfileScreenState();
}

class _Edit {
  _Edit(this.id, this.name, this.color, this.kids, this.lang, this.region);
  final int? id;
  String name;
  Color color;
  bool kids;
  GmLang lang;

  /// Barnprofilen: alltid Sverige.
  String region;
}

class _GmProfileScreenState extends State<GmProfileScreen> {
  static List<String> get _keys =>
      ['ABCDEFGHIJ', 'KLMNOPQRST', 'UVWXYZ${gt('search.letters')}-'];

  final _focus = FocusNode(debugLabel: 'gm-profiles');
  var _index = 0;
  var _loading = true;
  String? _notice;
  Timer? _hold;
  var _held = false;
  var _down = false;

  // Redigering: rad och kolumn i panelen.
  _Edit? _edit;
  var _row = 0;
  var _col = 0;
  var _saving = false;

  List<GmProfile> get _all => GmProfiles.all;
  bool get _canAdd => _all.length < 8;
  int get _count => _all.length + (_canAdd ? 1 : 0);

  @override
  void initState() {
    super.initState();
    final at = _all.indexWhere((p) => p.id == GmProfiles.active?.id);
    if (at >= 0) _index = at;
    unawaited(_load());
  }

  @override
  void dispose() {
    _hold?.cancel();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    await GmProfiles.load();
    if (!mounted) return;
    setState(() {
      _loading = false;
      final at = _all.indexWhere((p) => p.id == GmProfiles.active?.id);
      if (at >= 0) _index = at;
      if (_index >= _count) _index = 0;
      if (_all.isEmpty) _notice = gt('profile.loadFailed');
    });
  }

  // ---------- Fjärrkontroll ----------

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final k = event.logicalKey;
    final ok = gmIsSelectKey(k);
    if (_edit != null) {
      if (event is KeyUpEvent) return KeyEventResult.ignored;
      if (ok && event is KeyRepeatEvent) return KeyEventResult.handled;
      return _editKey(k, ok);
    }
    if (ok) {
      // Kort tryck väljer, håll öppnar redigeringen.
      if (event is KeyDownEvent) {
        _down = true;
        _held = false;
        _hold?.cancel();
        _hold = Timer(const Duration(milliseconds: 650), () {
          _held = true;
          if (mounted && _index < _all.length) _open(_all[_index]);
        });
      } else if (event is KeyUpEvent && _down) {
        _down = false;
        _hold?.cancel();
        if (!_held) _pick();
      }
      return KeyEventResult.handled;
    }
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    if (k == LogicalKeyboardKey.arrowLeft && _index > 0) {
      setState(() => _index--);
    } else if (k == LogicalKeyboardKey.arrowRight && _index < _count - 1) {
      setState(() => _index++);
    } else if (k != LogicalKeyboardKey.arrowLeft &&
        k != LogicalKeyboardKey.arrowRight &&
        k != LogicalKeyboardKey.arrowUp &&
        k != LogicalKeyboardKey.arrowDown) {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  Future<void> _pick() async {
    if (_all.isEmpty) {
      // Hubben svarar inte: gå vidare utan profil.
      if (!_loading) Navigator.of(context).pop(false);
      return;
    }
    if (_index >= _all.length) {
      if (_canAdd) _open(null);
      return;
    }
    final nav = Navigator.of(context);
    await GmProfiles.select(_all[_index]);
    if (mounted) nav.pop(true);
  }

  void _open(GmProfile? p) {
    setState(() {
      _edit = p == null
          ? _Edit(
              null,
              '',
              GmProfiles.colors[_all.length % 8],
              false,
              GmLang.forLanguage(GmProfiles.accountLanguage),
              GmRegion.account.first)
          : _Edit(p.id, p.name, p.color, p.kids, p.lang, p.standard);
      _row = 0;
      _col = 0;
      _notice = null;
    });
  }

  /// Panelens rader: tre rader bokstäver, mellanslag/radera, färger,
  /// barnprofil, språkvalen, knappar.
  int _len(int row) => switch (row) {
        0 || 1 || 2 => 10,
        3 => 2,
        4 => GmProfiles.colors.length,
        5 => _options.length,
        _ => row < _last ? 1 : _buttons.length,
      };

  /// Raden med barnprofil, region och "Visa grupper".
  List<String> get _options => [
        'kids',
        if (GmRegion.choices.length > 1) 'region',
        if (_edit?.id != null && !_edit!.kids) 'groups',
      ];

  /// Grupperna hör till regionen som är sparad.
  Future<void> _openGroups(_Edit e) async {
    final p = _all.where((p) => p.id == e.id).firstOrNull;
    if (p == null || p.standard != e.region || p.kids != e.kids) {
      setState(() => _notice = gt('profile.saveFirst'));
      return;
    }
    await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => GmGroupsScreen(profile: p)));
    if (mounted) _focus.requestFocus();
  }

  static final _last = 6 + GmLang.rows.length;

  List<String> get _buttons =>
      ['save', if (_edit?.id != null && _all.length > 1) 'delete', 'cancel'];

  KeyEventResult _editKey(LogicalKeyboardKey k, bool ok) {
    final e = _edit!;
    if (_saving) return KeyEventResult.handled;
    if (k == LogicalKeyboardKey.arrowUp && _row > 0) {
      _row--;
    } else if (k == LogicalKeyboardKey.arrowDown && _row < _last) {
      _row++;
    } else if (_row > 5 &&
        _row < _last &&
        (ok ||
            k == LogicalKeyboardKey.arrowLeft ||
            k == LogicalKeyboardKey.arrowRight)) {
      // Språkraderna: vänster/höger eller OK byter värde.
      e.lang =
          e.lang.cycle(_row - 6, k == LogicalKeyboardKey.arrowLeft ? -1 : 1);
      // En profil som finns: valet gäller och sparas direkt, utan "Spara".
      if (e.id != null) unawaited(_saveLang(e));
    } else if (k == LogicalKeyboardKey.arrowLeft && _col > 0) {
      _col--;
    } else if (k == LogicalKeyboardKey.arrowRight && _col < _len(_row) - 1) {
      _col++;
    } else if (ok) {
      switch (_row) {
        case 0 || 1 || 2:
          if (e.name.length < 24) {
            final ch = _keys[_row][_col];
            // Stor bokstav först i varje ord, sedan små.
            final first = e.name.isEmpty || e.name.endsWith(' ');
            e.name += first ? ch : ch.toLowerCase();
          }
        case 3:
          if (_col == 0) {
            if (e.name.isNotEmpty && !e.name.endsWith(' ')) e.name += ' ';
          } else if (e.name.isNotEmpty) {
            e.name = e.name.substring(0, e.name.length - 1);
          }
        case 4:
          e.color = GmProfiles.colors[_col];
        case 5:
          switch (_options[_col]) {
            case 'kids':
              e.kids = !e.kids;
              if (e.kids) e.region = GmRegion.account.first;
            case 'region' when !e.kids:
              final all = GmRegion.choices;
              e.region = all[(all.indexOf(e.region) + 1) % all.length];
            case 'groups':
              unawaited(_openGroups(e));
          }
        default:
          final b = _buttons[_col];
          if (b == 'cancel') {
            _edit = null;
          } else {
            unawaited(_save(delete: b == 'delete'));
          }
      }
    } else if (k != LogicalKeyboardKey.arrowUp &&
        k != LogicalKeyboardKey.arrowDown &&
        k != LogicalKeyboardKey.arrowLeft &&
        k != LogicalKeyboardKey.arrowRight) {
      return KeyEventResult.ignored;
    }
    if (_edit != null) _col = _col.clamp(0, _len(_row) - 1);
    setState(() {});
    return KeyEventResult.handled;
  }

  Future<void> _save({required bool delete}) async {
    final e = _edit!;
    final name = e.name.trim();
    if (!delete && name.isEmpty) {
      setState(() => _notice = gt('profile.needName'));
      return;
    }
    setState(() => _saving = true);
    try {
      if (delete) {
        await GmProfiles.delete(e.id!);
      } else {
        await GmProfiles.save(e.id,
            name: name,
            color: e.color,
            kids: e.kids,
            lang: e.lang,
            region: e.region);
      }
      if (!mounted) return;
      setState(() {
        _edit = null;
        _notice = null;
        if (e.id == null) _index = _all.length - 1;
        if (_index >= _count) _index = _count - 1;
      });
    } catch (_) {
      if (mounted) setState(() => _notice = gt('profile.saveFailed'));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _saveLang(_Edit e) async {
    final lang = e.lang;
    try {
      await GmProfiles.saveLang(e.id!, lang);
      if (mounted) setState(() => _notice = null);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        // Hubben sa nej eller svarade inte: visa det som gäller.
        final now = _all.where((p) => p.id == e.id).firstOrNull;
        if (now != null && e.lang == lang) e.lang = now.lang;
        _notice = gt('profile.saveFailed');
      });
    }
  }

  void _back() {
    if (_edit != null) {
      setState(() => _edit = null);
    } else if (GmProfiles.active != null || _all.isEmpty) {
      Navigator.of(context).pop(false);
    }
  }

  // ---------- Utseende ----------

  @override
  Widget build(BuildContext context) {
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
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0, -.3),
                radius: .9,
                colors: [Color(0xFF12304A), gmBg],
                stops: [0, .7],
              ),
            ),
            child: Stack(children: [
              Center(
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text(gt('profile.who'),
                      style: gmStyle(64, weight: FontWeight.w700)),
                  const SizedBox(height: 72),
                  Row(mainAxisSize: MainAxisSize.min, children: [
                    for (var i = 0; i < _count; i++)
                      Padding(
                        padding: EdgeInsets.only(left: i == 0 ? 0 : 64),
                        child: i < _all.length
                            ? _card(_all[i], i == _index && _edit == null)
                            : _addCard(i == _index && _edit == null),
                      ),
                  ]),
                  const SizedBox(height: 72),
                  Text(
                      _notice != null && _edit == null
                          ? _notice!
                          : _loading && _all.isEmpty
                              ? gt('profile.loading')
                              : gt('profile.keys'),
                      style: gmStyle(22, color: const Color(0xFF9FB3C3))),
                ]),
              ),
              if (_edit != null) ...[
                const Positioned.fill(
                    child: ColoredBox(color: Color(0xCC040B12))),
                Center(child: _panel(_edit!)),
              ],
            ]),
          ),
        ),
      ),
    );
  }

  Widget _avatar(String initial, Color color, bool focused,
          {bool dashed = false}) =>
      Transform.scale(
        scale: focused ? 1.06 : 1,
        child: Container(
          width: 232,
          height: 232,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(34),
            border: Border.all(
                color: focused ? gmText : Colors.transparent, width: 6),
          ),
          child: Container(
            width: 208,
            height: 208,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(28),
              border: dashed
                  ? Border.all(color: const Color(0xFF5F7A90), width: 3)
                  : null,
            ),
            child: Text(initial,
                style: gmStyle(96,
                    weight: FontWeight.w800,
                    color: dashed ? const Color(0xFF9FB3C3) : gmText)),
          ),
        ),
      );

  Widget _card(GmProfile p, bool focused) => SizedBox(
        width: 240,
        child: Column(children: [
          _avatar(p.initial, p.color, focused),
          const SizedBox(height: 16),
          Text(p.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: gmStyle(30,
                  weight: FontWeight.w600, color: focused ? gmAccent : gmText)),
          const SizedBox(height: 6),
          Text(
              p.kids
                  ? gt('profile.kidsOnly')
                  : p.id == GmProfiles.active?.id
                      ? gt('profile.last')
                      : gt('profile.ownList'),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: gmStyle(20, color: const Color(0xFF9FB3C3))),
        ]),
      );

  Widget _addCard(bool focused) => SizedBox(
        width: 240,
        child: Column(children: [
          _avatar('+', const Color(0xFF1E3448), focused, dashed: true),
          const SizedBox(height: 16),
          Text(gt('profile.new'),
              style: gmStyle(30,
                  weight: FontWeight.w600, color: focused ? gmAccent : gmText)),
          const SizedBox(height: 6),
          Text('', style: gmStyle(20)),
        ]),
      );

  Widget _key(String label, bool focused, {double width = 64}) => Container(
        width: width,
        height: 58,
        margin: const EdgeInsets.all(4),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: focused ? gmFocusYellow : const Color(0xFF16293B),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(label,
            style: gmStyle(24,
                weight: FontWeight.w600, color: focused ? gmInk : gmText)),
      );

  Widget _choice(String name, String value, bool focused) => Container(
        width: 832,
        height: 46,
        margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 3),
        padding: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: focused ? gmFocusYellow : const Color(0xFF16293B),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Row(children: [
          Expanded(
              child: Text(name,
                  style: gmStyle(21, color: focused ? gmInk : gmMuted))),
          Text(focused ? '◀  $value  ▶' : value,
              style: gmStyle(21,
                  weight: FontWeight.w600, color: focused ? gmInk : gmText)),
        ]),
      );

  Widget _panel(_Edit e) {
    bool at(int row, int col) => _row == row && _col == col;
    return Container(
      width: 900,
      padding: const EdgeInsets.all(34),
      decoration: BoxDecoration(
        color: gmPanel,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: gmChipSolid, width: 2),
      ),
      child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(children: [
              Container(
                width: 84,
                height: 84,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                    color: e.color, borderRadius: BorderRadius.circular(18)),
                child: Text(
                    e.name.trim().isEmpty
                        ? '?'
                        : e.name.trim().substring(0, 1).toUpperCase(),
                    style: gmStyle(44, weight: FontWeight.w800)),
              ),
              const SizedBox(width: 24),
              Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                          e.id == null ? gt('profile.new') : gt('profile.edit'),
                          style: gmStyle(22, color: gmMuted)),
                      const SizedBox(height: 4),
                      Text('${e.name}▏',
                          maxLines: 1,
                          style: gmStyle(40, weight: FontWeight.w700)),
                    ]),
              ),
            ]),
            const SizedBox(height: 22),
            for (var r = 0; r < 3; r++)
              Row(children: [
                for (var c = 0; c < 10; c++) _key(_keys[r][c], at(r, c)),
              ]),
            Row(children: [
              _key(gt('profile.space'), at(3, 0), width: 280),
              _key(gt('profile.backspace'), at(3, 1), width: 208),
            ]),
            const SizedBox(height: 18),
            Text(gt('profile.colour'), style: gmStyle(22, color: gmMuted)),
            const SizedBox(height: 8),
            Row(children: [
              for (var c = 0; c < GmProfiles.colors.length; c++)
                Container(
                  width: 68,
                  height: 68,
                  margin: const EdgeInsets.only(right: 14),
                  decoration: BoxDecoration(
                    color: GmProfiles.colors[c],
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                        color: at(4, c)
                            ? gmText
                            : GmProfiles.colors[c] == e.color
                                ? gmAccent
                                : Colors.transparent,
                        width: 5),
                  ),
                ),
            ]),
            const SizedBox(height: 18),
            Row(children: [
              for (final (i, o) in _options.indexed)
                _key(
                    switch (o) {
                      'kids' =>
                        gt(e.kids ? 'profile.kidsYes' : 'profile.kidsNo'),
                      'region' => gt('profile.region',
                          {'region': GmRegion.name(e.region)}),
                      _ => gt('groups.title'),
                    },
                    at(5, i),
                    width: e.kids
                        ? (i == 0 ? 440 : 376)
                        : (824 - 8 * (_options.length - 1)) / _options.length),
            ]),
            const SizedBox(height: 14),
            for (var i = 0; i < GmLang.rows.length; i++)
              _choice(gt('lang.row.${GmLang.rows[i].$1}'), e.lang.label(i),
                  at(6 + i, 0)),
            const SizedBox(height: 14),
            Row(children: [
              for (var c = 0; c < _buttons.length; c++)
                _key(gt('common.${_buttons[c]}'), at(_last, c), width: 200),
              const SizedBox(width: 16),
              if (_saving)
                Text(gt('profile.saving'), style: gmStyle(22, color: gmMuted))
              else if (_notice != null)
                Text(_notice!, style: gmStyle(22, color: gmFocusYellow)),
            ]),
          ]),
    );
  }
}
