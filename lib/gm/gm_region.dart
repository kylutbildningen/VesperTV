// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: regioner (Sverige, Spanien).
//
//   Kontots regioner kommer från hubben (/enhet/me) och profilens val sparas
//   där. Hubbens lista har alla kontots kanaler: första regionens grupper
//   heter som förut, övriga har landet framför ("ES · Deportes"). Med "Båda"
//   väljer flikraden överst på Live-start och Tablå vilket land som visas;
//   sporten blandas.
//
//   GmListSignal väntar på hubbens besked (/enhet/signal) om att kontots listor
//   eller profiler har ändrats, till exempel i Moonfin GM. Live-start hämtar då
//   om kanallistan, och profilen läses om. Hubbens list_rev är kontots del och
//   ett versionsnummer per lista ("5d1575a77d4f-12.3"): numret ökar när kanaler,
//   logotyper eller kategorier ändras.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/gm/gm_l10n.dart';
import '../models/channel.dart';
import '../services/playlist_manager.dart';
import 'gm_auth.dart';
import 'gm_hub.dart';
import 'gm_profiles.dart';
import 'gm_ui.dart';

class GmLeague {
  const GmLeague(this.name, this.sport, this._match);
  final String name;
  final String sport;
  final String _match;

  bool has(GmSportEvent e) =>
      e.sport == sport &&
      RegExp(_match, caseSensitive: false).hasMatch(e.league);
}

class GmRegion {
  GmRegion._();

  static const both = 'ALLA';
  static const _key = 'gm_regions';

  /// Kontots regioner, den första först. Räknas upp när de ändras.
  static List<String> account = const ['SE'];
  static final changed = ValueNotifier<int>(0);

  /// Listväljarens val som hubben inte har bekräftat än: (profil, lista).
  /// Gäller på enheten tills hubben svarar med samma lista.
  static (int, String)? _picked;

  static String name(String code) =>
      const {'SE', 'ES', both}.contains(code) ? gt('region.$code') : code;

  static Future<void> load() async {
    final saved = (await SharedPreferences.getInstance()).getStringList(_key);
    if (saved != null && saved.isNotEmpty) account = saved;
  }

  static void setAccount(List<String> regions) {
    if (regions.isEmpty || regions.join() == account.join()) return;
    account = regions;
    changed.value++;
    unawaited(SharedPreferences.getInstance()
        .then((p) => p.setStringList(_key, regions)));
  }

  /// Valen i profilen och listväljaren: kontots listor och Alla.
  static List<String> get choices =>
      account.length > 1 ? [...account, both] : account;

  /// Listan profilen visar: den senast valda (hubben minns den per profil),
  /// första gången profilens standardlista. Barnprofilen: Sverige.
  static String get choice {
    final home = account.contains('SE') ? 'SE' : account.first;
    final p = GmProfiles.active;
    if (p == null || p.kids) return home;
    final picked = _picked;
    final want = picked != null && picked.$1 == p.id ? picked.$2 : p.region;
    return choices.contains(want) ? want : account.first;
  }

  /// Alla listor samtidigt: de andra listornas grupper har landet framför.
  static bool get mixed => choice == both;

  /// Listväljaren överst på Live-start och Tablå: kontots listor och Alla.
  /// Tom när kontot har en lista, och för barnprofilen.
  static List<String> get tabs {
    final p = GmProfiles.active;
    return p == null || p.kids || account.length < 2 ? const [] : choices;
  }

  /// Listan som Live-start, Tablå och kanalremsan visar: ett land eller Alla.
  static String get current => choice;

  /// Byter lista med listväljaren. Gäller direkt och sparas på profilen i
  /// hubben, så att valet följer med till andra enheter.
  static void pickTab(String code) {
    final p = GmProfiles.active;
    if (p == null || code == choice || !tabs.contains(code)) return;
    _picked = (p.id, code);
    changed.value++;
    unawaited(_save());
  }

  /// Sparar listvalet i hubben. Byts i testerna.
  @visibleForTesting
  static Future<void> Function(int profile, String list) saver =
      GmProfiles.saveList;

  static Future<void> _save() async {
    final picked = _picked;
    if (picked == null) return;
    try {
      await saver(picked.$1, picked.$2);
    } catch (e) {
      debugPrint('GM: listvalet gick inte att spara (${e.runtimeType})');
    }
  }

  /// Profilerna är lästa från hubben: valet är sparat när hubben nämner samma
  /// lista. Svarade hubben inte förut, sparas det nu.
  static void synced() {
    final picked = _picked;
    if (picked == null) return;
    final p = GmProfiles.all.where((p) => p.id == picked.$1).firstOrNull;
    if (p == null || p.region == picked.$2) {
      _picked = null;
    } else if (!_retrying) {
      _retrying = true;
      unawaited(_save().whenComplete(() => _retrying = false));
    }
  }

  static var _retrying = false;

  @visibleForTesting
  static void reset() {
    _picked = null;
    _retrying = false;
  }

  static final _prefix = RegExp(r'^([A-Z]{2}) · ');

  static String of(Channel c) =>
      _prefix.firstMatch(c.group)?.group(1) ?? account.first;

  /// Gruppens namn utan landet framför.
  static String groupName(String group) => group.replaceFirst(_prefix, '');

  /// Kanaler i [region], annars i landet som visas.
  static List<Channel> channels(PlaylistManager m, {String? region}) {
    final want = region ?? current;
    return [
      for (final c in m.visibleChannels(category: 'tv'))
        if (want == both || of(c) == want) c
    ];
  }

  /// Hör kanalen till profilens val (sökningen)?
  static bool allows(Channel c) => mixed || of(c) == choice;

  /// Spanska ligor i sportmenyn när Spanien är valt.
  static List<GmLeague> get leagues =>
      choice == 'ES' || (mixed && account.contains('ES'))
          ? const [
              GmLeague('LaLiga', 'Fotboll', r'\bla ?liga\b'),
              GmLeague('Liga de Campeones', 'Fotboll',
                  r'liga de campeones|champions league'),
              GmLeague('Copa del Rey', 'Fotboll', r'copa del rey'),
              GmLeague('ACB', 'Basket', r'\bacb\b|endesa'),
            ]
          : const [];

  /// Märket på ett sportkort när länderna blandas: "ES" eller "SE · ES".
  static String? badge(GmSportEvent e) {
    if (!mixed) return null;
    final lands = {for (final c in e.channels) c.country}.toList()
      ..sort((a, b) => account.indexOf(a).compareTo(account.indexOf(b)));
    return lands.any((l) => l != account.first) ? lands.join(' · ') : null;
  }
}

/// Listväljaren "Lista: Sverige · España · Alla".
class GmRegionTabs extends StatelessWidget {
  const GmRegionTabs({super.key, required this.focused, required this.onTap});
  final bool focused;
  final void Function(String code) onTap;

  @override
  Widget build(BuildContext context) =>
      Row(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: Text(gt('region.list'),
              style: gmStyle(22, weight: FontWeight.w600, color: gmText)),
        ),
        for (final code in GmRegion.tabs)
          GestureDetector(
            onTap: () => onTap(code),
            child: Container(
              margin: const EdgeInsets.only(right: 14),
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 10),
              decoration: BoxDecoration(
                color: code != GmRegion.current
                    ? gmChip
                    : focused
                        ? gmFocusYellow
                        : gmAccent,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Text(GmRegion.name(code),
                  style: gmStyle(22,
                      weight: FontWeight.w600,
                      color: code == GmRegion.current ? gmInk : gmText)),
            ),
          ),
      ]);
}

/// Väntar på hubbens besked om ändrade listor och profiler medan appen visas.
/// Profilen läses också om varje gång appen kommer tillbaka i förgrunden.
class GmListSignal {
  GmListSignal(this.onChange, {required this.busy});

  /// Hämtar om kanallistan. false = gick inte nu, försök igen.
  final Future<bool> Function() onChange;

  /// Något spelas: listan får vänta tills [wake] anropas.
  final bool Function() busy;

  static const _key = 'gm_list_rev';
  var _stopped = false;
  var _profileRev = '';

  /// Hubbens nya version, som listan inte är hämtad för än.
  String? _pending;
  var _woken = Completer<void>();
  AppLifecycleListener? _life;

  bool get pending => _pending != null;

  void stop() {
    _stopped = true;
    _life?.dispose();
    wake();
  }

  /// Avbryter väntan och frågar hubben direkt.
  void wake() {
    if (!_woken.isCompleted) _woken.complete();
  }

  void _resumed() {
    if (GmHub.enabled && GmAuth.signedIn) unawaited(GmProfiles.reload());
    wake();
  }

  static String _accountPart(String rev) => rev.split('-').first;

  Future<void> run() async {
    _life = AppLifecycleListener(onResume: _resumed);
    final prefs = await SharedPreferences.getInstance();
    while (!_stopped) {
      if (_woken.isCompleted) _woken = Completer<void>();
      final woken = _woken.future;
      final life = WidgetsBinding.instance.lifecycleState;
      var wait = const Duration(seconds: 20);
      if (GmHub.enabled &&
          GmAuth.signedIn &&
          (life == null || life == AppLifecycleState.resumed)) {
        try {
          wait = await _round(prefs, woken);
        } catch (_) {
          // Hubben svarar inte: försök igen om en stund.
        }
      }
      if (_stopped) return;
      await woken.timeout(wait, onTimeout: () {});
    }
  }

  /// Ett varv: hämta listan om den väntar, fråga sedan hubben efter nytt.
  /// Svarar med pausen till nästa varv.
  Future<Duration> _round(SharedPreferences prefs, Future<void> woken) async {
    final want = _pending;
    if (want != null && !busy()) {
      if (!await onChange()) return const Duration(seconds: 10);
      await prefs.setString(_key, want);
      _pending = null;
      debugPrint('GM: kanallistan är version $want');
    }
    final have = _pending ?? prefs.getString(_key) ?? '';
    // En väntan som legat i bakgrunden kan vara död: wake() överger den.
    final res = await Future.any<http.Response?>([
      gmHttp
          .get(Uri.parse('${await GmHub.base()}/enhet/signal'
              '?rev=$have&profil=$_profileRev'))
          .timeout(const Duration(seconds: 70)),
      woken.then((_) => null),
    ]);
    if (res == null || _stopped) return Duration.zero;
    if (!GmAuth.check(res) || res.statusCode != 200) {
      return const Duration(seconds: 20);
    }
    final j = jsonDecode(res.body) as Map;
    final rev = j['list_rev'] as String? ?? '';
    if (rev.isNotEmpty && rev != have) {
      if (_accountPart(rev) != _accountPart(have)) {
        await GmAuth.refresh();
        await GmProfiles.load();
        GmRegion.changed.value++;
      }
      _pending = rev;
    }
    final profile = j['profile_rev'] as String? ?? '';
    if (profile != _profileRev) {
      if (!await GmProfiles.reload()) return const Duration(seconds: 5);
      _profileRev = profile;
      GmProfiles.changed.value++;
      debugPrint('GM: profilerna lästa, region ${GmRegion.choice}');
    }
    return _pending != null && !busy()
        ? Duration.zero
        : const Duration(seconds: 1);
  }
}
