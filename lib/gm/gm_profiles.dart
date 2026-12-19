// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: profiler ("Vem tittar?"). Profilerna ligger i hubben (namn, färg,
// barnprofil); position, sett-status, Min lista och historik hör till en
// profil. Vald profil sparas på enheten.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/gm/gm_l10n.dart';
import '../l10n/l10n.dart';
import '../utils/constants.dart';
import 'gm_auth.dart';
import 'gm_groups.dart';
import 'gm_hub.dart';
import 'gm_region.dart';
import 'gm_tracks.dart';

class GmProfile {
  const GmProfile(this.id, this.name, this.color, this.kids,
      {this.lang = const GmLang(), this.region = 'SE', String? standard})
      : standard = standard ?? region;
  final int id;
  final String name;
  final Color color;
  final bool kids;

  /// Menyernas språk och standard för ljud och undertext (film och serier).
  final GmLang lang;

  /// Listan som visas nu: SE, ES eller ALLA (GmRegion). Hubben minns den
  /// senast valda per profil, så den följer med mellan enheter.
  final String region;

  /// Profilens standardlista, vald i profilens inställningar: gäller tills
  /// man byter med listväljaren. En äldre hubb nämner bara [region].
  final String standard;

  String get initial =>
      name.trim().isEmpty ? '?' : name.trim().substring(0, 1).toUpperCase();

  String get hex =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  static Color parseColor(String? s) {
    final v = int.tryParse((s ?? '').replaceFirst('#', ''), radix: 16);
    return v == null ? const Color(0xFF8E3A8C) : Color(0xFF000000 | v);
  }

  GmProfile withLang(GmLang lang) => GmProfile(id, name, color, kids,
      lang: lang, region: region, standard: standard);

  factory GmProfile.fromJson(Map<String, dynamic> j) => GmProfile(
      (j['id'] as num).toInt(),
      j['name'] as String? ?? '',
      parseColor(j['color'] as String?),
      j['kids'] == true,
      lang: GmLang.fromJson(j['lang']),
      region: j['region'] as String? ?? 'SE',
      standard: j['standard'] as String?);
}

class GmProfiles {
  GmProfiles._();

  static const _key = 'gm_profile_id';
  static const _uiKey = 'gm_profile_ui';
  static const colors = [
    Color(0xFF8E3A8C),
    Color(0xFFD9693C),
    Color(0xFF2C6FA8),
    Color(0xFF2E7A6A),
    Color(0xFF7A2E3A),
    Color(0xFF5A6A2E),
    Color(0xFF7A5A2E),
    Color(0xFF4A3A6E),
  ];

  static List<GmProfile> all = const [];
  static GmProfile? active;

  /// Barnprofil: bara Barnsidan, barnkanaler och barnvänlig film och serier.
  static bool get kids => active?.kids ?? false;

  static GmLang get lang => active?.lang ?? const GmLang();

  /// Räknas upp när språket eller ett spårval kan ha ändrats, även i en annan
  /// app: en öppen titelsida räknar då om sitt förval.
  static final changed = ValueNotifier<int>(0);

  static String? _look(GmProfile? p) =>
      p == null
          ? null
          : '${p.id} ${p.name} ${p.hex} ${p.kids} ${p.region} ${p.standard}';

  /// Senast kända menyspråk för den valda profilen, sparat på enheten: gäller
  /// vid start tills hubben har svarat, och när den inte svarar alls.
  static Future<void> restore() async {
    final prefs = await SharedPreferences.getInstance();
    final ui = prefs.getString(_uiKey);
    if (prefs.getInt(_key) != null && gmLanguages.contains(ui)) {
      gmProfileLanguage ??= ui;
    }
  }

  /// GM-skärmarna följer den valda profilens menyspråk, och inget annat.
  static void _language() {
    final ui = active?.lang.ui;
    if (ui == gmProfileLanguage) return;
    gmProfileLanguage = ui;
    unawaited(SharedPreferences.getInstance().then(
        (p) => ui == null ? p.remove(_uiKey) : p.setString(_uiKey, ui)));
  }

  /// Säger till sidorna om den valda profilen inte är som [before].
  static void _tell(GmProfile? before) {
    final now = active;
    _language();
    if (_look(before) != _look(now)) GmRegion.changed.value++;
    if ('${before?.lang.toJson()}' != '${now?.lang.toJson()}') changed.value++;
  }

  /// Kontots standardspråk (hubbens `sprak`): förvalt för nya profiler.
  static String accountLanguage = 'sv';

  /// Byter appens språk. Live-start sätter den, för inställningen kräver
  /// en BuildContext.
  static Future<void> Function(String code)? onLanguage;

  /// Vespers egna skärmar följer också den valda profilens språk. Har någon
  /// bytt språk i Vespers inställningar sätts det tillbaka här: språket väljs
  /// i profilen och sparas i hubben.
  static Future<void> _speak() async {
    final want = active?.lang.ui;
    if (want == null || want == L10n.code) return;
    await onLanguage?.call(want);
    // Sidorna räknar om sina rader, så att rubrikerna byter språk.
    GmRegion.changed.value++;
  }

  /// Kontots språk gäller tills den första profilen har valts på enheten.
  static Future<void> setAccountLanguage(Object? code) async {
    accountLanguage = gmFallbackLanguage = gmLanguageOr(code);
    if (active != null || accountLanguage == L10n.code) return;
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey(AppConstants.keyLanguage)) return;
    await onLanguage?.call(accountLanguage);
  }

  /// Språkvalen som hubben senast svarade med, per profil: det som sparas
  /// jämförs mot dem och inte mot ett val som är på väg dit.
  static final _hubLang = <int, GmLang>{};

  /// Språkval på väg till hubben, per profil (det senaste gäller).
  static final _wanted = <int, GmLang>{};
  static Future<void>? _sending;

  /// Räknas upp vid varje språkval: ett svar på en läsning som började
  /// dessförinnan är gammalt och får inte ta tillbaka valet.
  static var _writes = 0;

  static List<GmProfile> _read(Object? list) {
    final read = [
      for (final p in (list as List? ?? const []))
        GmProfile.fromJson(p as Map<String, dynamic>)
    ];
    _hubLang
      ..clear()
      ..addAll({for (final p in read) p.id: p.lang});
    return read;
  }

  /// Byter språkvalen för profilen [id] på enheten. Menyerna byter direkt
  /// när det är den valda profilen.
  static void _show(int id, GmLang lang) {
    final before = active;
    all = [for (final p in all) p.id == id ? p.withLang(lang) : p];
    if (before?.id != id) return;
    active = all.where((p) => p.id == id).firstOrNull;
    _tell(before);
    unawaited(_speak());
  }

  /// Språkraderna i profilens inställningar: valet gäller direkt och sparas
  /// direkt i hubben, utan "Spara". Trycker man flera gånger i följd sparas
  /// det sista. Kastar om hubben säger nej eller inte svarar: då gäller det
  /// hubben senast sa.
  static Future<void> saveLang(int id, GmLang lang) async {
    if (!all.any((p) => p.id == id)) return;
    _writes++;
    _wanted[id] = lang;
    _show(id, lang);
    // Ett anrop i taget, så att hubben får valen i den ordning de gjordes.
    while (_sending != null) {
      try {
        await _sending;
      } catch (_) {}
    }
    final run = _putLang(id, lang);
    _sending = run;
    try {
      await run;
    } finally {
      if (identical(_sending, run)) _sending = null;
    }
  }

  static Future<void> _putLang(int id, GmLang lang) async {
    if (_wanted[id] != lang) return; // ett nyare val är på väg
    try {
      final res = await gmHttp
          .put(Uri.parse('${await GmHub.base()}/vod/profiles/$id'),
              headers: const {'Content-Type': 'application/json'},
              body: jsonEncode({'lang': lang.toSave(_hubLang[id])}))
          .timeout(const Duration(seconds: 10));
      final list = _body(res)['profiles'];
      _writes++;
      if (_wanted[id] == lang) {
        _wanted.remove(id);
        _set(list);
      } else {
        _read(list);
      }
    } catch (_) {
      if (_wanted[id] == lang) {
        _wanted.remove(id);
        final was = _hubLang[id];
        if (was != null) _show(id, was);
      }
      rethrow;
    }
  }

  @visibleForTesting
  static void reset() {
    all = const [];
    active = null;
    gmProfileLanguage = null;
    _hubLang.clear();
    _wanted.clear();
    _sending = null;
  }

  static void _set(Object? list) {
    final before = active;
    all = _read(list);
    final id = active?.id;
    if (id != null) {
      active = all.where((p) => p.id == id).firstOrNull;
      _tell(before);
      unawaited(_speak());
    }
    unawaited(GmChannels.load());
    GmRegion.synced();
  }

  /// Listväljaren: sparar listan som profilen visar. Kastar om hubben inte
  /// svarar (GmRegion behåller då valet på enheten och försöker igen).
  static Future<void> saveList(int id, String list) async {
    final res = await gmHttp
        .put(Uri.parse('${await GmHub.base()}/vod/profiles/$id'),
            headers: const {'Content-Type': 'application/json'},
            body: jsonEncode({'list': list}))
        .timeout(const Duration(seconds: 10));
    _set(_body(res)['profiles']);
  }

  static Map<String, dynamic> _body(http.Response res) {
    if (!GmAuth.check(res) || res.statusCode != 200) {
      throw Exception('Hubben svarade ${res.statusCode}');
    }
    return jsonDecode(utf8.decode(res.bodyBytes)) as Map<String, dynamic>;
  }

  /// Hämtar profilerna och den senast valda. Tom lista om hubben inte svarar.
  static Future<List<GmProfile>> load() async {
    await reload();
    return all;
  }

  /// Läser om profilerna. false = hubben svarade inte, det gamla gäller.
  static Future<bool> reload() async {
    if (!GmHub.enabled) return false;
    try {
      final writes = _writes;
      final res = await gmHttp
          .get(Uri.parse('${await GmHub.base()}/vod/profiles'))
          .timeout(const Duration(seconds: 10));
      final list = _body(res)['profiles'];
      // Ett språkval gjordes medan frågan var ute: svaret är äldre än valet.
      if (writes != _writes || _wanted.isNotEmpty) return true;
      _set(list);
      if (active == null) {
        final saved = (await SharedPreferences.getInstance()).getInt(_key);
        active = all.where((p) => p.id == saved).firstOrNull;
        _tell(null);
        unawaited(GmChannels.load());
        await _speak();
      }
      return true;
    } catch (e) {
      debugPrint('GM: profilerna gick inte att hämta (${e.runtimeType})');
      return false;
    }
  }

  static Future<void> select(GmProfile p) async {
    final before = active;
    active = p;
    await GmChannels.load(fetch: false);
    unawaited(GmChannels.load());
    _tell(before);
    await (await SharedPreferences.getInstance()).setInt(_key, p.id);
    await _speak();
  }

  /// Sparar en profil (id null = ny). Kastar om hubben säger nej.
  static Future<void> save(int? id,
      {required String name,
      required Color color,
      required bool kids,
      required GmLang lang,
      required String region}) async {
    final uri = Uri.parse(
        '${await GmHub.base()}/vod/profiles${id == null ? '' : '/$id'}');
    final body = jsonEncode({
      'name': name,
      'color': GmProfile(0, '', color, false).hex,
      'kids': kids,
      'lang': lang.toSave(_hubLang[id]),
      'region': region,
    });
    const headers = {'Content-Type': 'application/json'};
    final res = await (id == null
            ? gmHttp.post(uri, headers: headers, body: body)
            : gmHttp.put(uri, headers: headers, body: body))
        .timeout(const Duration(seconds: 10));
    _set(_body(res)['profiles']);
  }

  static Future<void> delete(int id) async {
    final res = await gmHttp
        .delete(Uri.parse('${await GmHub.base()}/vod/profiles/$id'))
        .timeout(const Duration(seconds: 10));
    _set(_body(res)['profiles']);
    await GmChannels.forget(id);
  }
}
