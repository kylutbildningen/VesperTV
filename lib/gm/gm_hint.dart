// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: hjälptexten "Tryck NED för mer innehåll" på Live-start. Varje
// profil ser den en gång: den står kvar tills NED används eller appen stängs,
// och kommer sedan aldrig tillbaka. Sparas på enheten.
import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';

class GmDownHint {
  static const key = 'gm_hint_down_seen';

  SharedPreferences? _prefs;

  /// Profilerna som sett texten under en tidigare start.
  Set<String> _seen = const {};

  /// Profilerna som får texten nu; false när NED har använts.
  final _now = <String, bool>{};

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _seen = {...?prefs.getStringList(key)};
    _prefs = prefs;
  }

  /// Ska texten visas för [profile]? Räknas som sedd först när den syns
  /// ([visible]), inte när sidan ligger bakom en annan.
  bool show(int? profile, {required bool visible}) {
    final prefs = _prefs;
    if (prefs == null || profile == null) return false;
    final id = '$profile';
    if (_now[id] case final bool on) return on;
    if (_seen.contains(id)) return false;
    if (!visible) return true;
    _now[id] = true;
    unawaited(prefs.setStringList(key, [..._seen, ..._now.keys]));
    return true;
  }

  /// NED har använts: texten försvinner.
  void done() => _now.updateAll((_, __) => false);
}
