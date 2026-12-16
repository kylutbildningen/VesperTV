// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: profiler ("Vem tittar?"). Profilerna ligger i hubben (namn, färg,
// barnprofil); position, sett-status, Min lista och historik hör till en
// profil. Vald profil sparas på enheten.
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import 'gm_auth.dart';
import 'gm_hub.dart';
import 'gm_region.dart';
import 'gm_tracks.dart';

class GmProfile {
  const GmProfile(this.id, this.name, this.color, this.kids,
      {this.lang = const GmLang(), this.region = 'SE'});
  final int id;
  final String name;
  final Color color;
  final bool kids;

  /// Standardspråk för ljud och undertext (film och serier).
  final GmLang lang;

  /// SE, ES eller ALLA (GmRegion).
  final String region;

  String get initial =>
      name.trim().isEmpty ? '?' : name.trim().substring(0, 1).toUpperCase();

  String get hex =>
      '#${(color.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0').toUpperCase()}';

  static Color parseColor(String? s) {
    final v = int.tryParse((s ?? '').replaceFirst('#', ''), radix: 16);
    return v == null ? const Color(0xFF8E3A8C) : Color(0xFF000000 | v);
  }

  factory GmProfile.fromJson(Map<String, dynamic> j) => GmProfile(
      (j['id'] as num).toInt(),
      j['name'] as String? ?? '',
      parseColor(j['color'] as String?),
      j['kids'] == true,
      lang: GmLang.fromJson(j['lang']),
      region: j['region'] as String? ?? 'SE');
}

class GmProfiles {
  GmProfiles._();

  static const _key = 'gm_profile_id';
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
      p == null ? null : '${p.id} ${p.name} ${p.hex} ${p.kids} ${p.region}';

  /// Säger till sidorna om den valda profilen inte är som [before].
  static void _tell(GmProfile? before) {
    final now = active;
    if (_look(before) != _look(now)) GmRegion.changed.value++;
    if ('${before?.lang.toJson()}' != '${now?.lang.toJson()}') changed.value++;
  }

  static void _set(Object? list) {
    final before = active;
    all = [
      for (final p in (list as List? ?? const []))
        GmProfile.fromJson(p as Map<String, dynamic>)
    ];
    final id = active?.id;
    if (id != null) {
      active = all.where((p) => p.id == id).firstOrNull;
      _tell(before);
    }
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
      final res = await gmHttp
          .get(Uri.parse('${await GmHub.base()}/vod/profiles'))
          .timeout(const Duration(seconds: 10));
      _set(_body(res)['profiles']);
      if (active == null) {
        final saved = (await SharedPreferences.getInstance()).getInt(_key);
        active = all.where((p) => p.id == saved).firstOrNull;
        _tell(null);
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
    _tell(before);
    await (await SharedPreferences.getInstance()).setInt(_key, p.id);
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
      'lang': lang.toJson(),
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
  }
}
