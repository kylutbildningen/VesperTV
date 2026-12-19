// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: kvalitet på film och serier.
//
//   Upplösningen per version kommer från hubben (res: 4K, 1080p, 720p, SD,
//   eller HD när filen inte är läst än). Enheten har en gräns, "Högsta
//   kvalitet": Auto, 4K, 1080p eller 720p. Den sparas på enheten i hubben
//   (/enhet/kvalitet), så att den går att sätta utifrån, och beror på boxen och
//   nätet, inte på profilen.
//
//   Auto: 4K om boxen avkodar 4K, annars 1080p. Buffrar en 4K-film mer än en
//   gång sänks Auto till 1080p på enheten (GmQuality.lower), tills man väljer
//   Auto på nytt under Konto.
//
//   Spela tar bästa versionen inom gränsen (gmRankVersions). För en serie
//   gäller versionen man valt ("1080p|netflix") alla avsnitt, per profil.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/gm/gm_l10n.dart';
import 'gm_auth.dart';
import 'gm_hub.dart';
import 'gm_tracks.dart';
import 'gm_vod.dart';

/// Versionens upplösning: hubbens [res], annars ur filen eller kategorin.
String gmVersionRes(Map<String, dynamic> v) {
  final r = v['res'];
  if (r is String && r.isNotEmpty) return r;
  final video = v['video'];
  if (video is Map) {
    final x = gmResolution((video['width'] as num?)?.toInt() ?? 0,
        (video['height'] as num?)?.toInt() ?? 0);
    if (x.isNotEmpty) return x == '8K' ? '4K' : x;
  }
  final q = '${v['quality'] ?? ''}';
  return q.startsWith('4K') || q == '8K' ? '4K' : 'HD';
}

/// 4K över 1080p över 720p över SD. "HD" (inte läst) räknas som 1080p.
int gmResRank(String res) => switch (res) {
      '8K' || '4K' => 4,
      '1080p' || 'HD' => 3,
      '720p' => 2,
      'SD' => 1,
      _ => 3,
    };

/// Versionerna inom gränsen [limit]. Finns ingen: de lägsta som finns, så
/// att titeln ändå går att spela.
List<Map<String, dynamic>> gmWithin(
    List<Map<String, dynamic>> versions, String limit) {
  final top = gmResRank(limit);
  final ok = [
    for (final v in versions)
      if (gmResRank(gmVersionRes(v)) <= top) v
  ];
  if (ok.isNotEmpty || versions.isEmpty) return ok;
  final least = versions
      .map((v) => gmResRank(gmVersionRes(v)))
      .reduce((a, b) => a < b ? a : b);
  return [
    for (final v in versions)
      if (gmResRank(gmVersionRes(v)) == least) v
  ];
}

/// Valet för en serie: upplösning och tjänst ("1080p|netflix"), samma för alla
/// avsnitt fast varje avsnitt har egna filer.
String gmVersionKey(Map<String, dynamic> v) {
  final svc =
      '${v['service'] ?? ''}'.replaceAll(RegExp(r'[^\w .+&-]'), '').trim();
  return '${gmVersionRes(v)}|${svc.length > 40 ? svc.substring(0, 40) : svc}';
}

/// Versionen i [pool] (bäst först) som svarar mot seriens val [key]: samma
/// upplösning och tjänst, annars samma upplösning. null = inget som passar.
Map<String, dynamic>? gmChosen(List<Map<String, dynamic>> pool, String? key) {
  if (key == null || key.isEmpty) return null;
  final res = key.split('|').first;
  return pool.where((v) => gmVersionKey(v) == key).firstOrNull ??
      pool.where((v) => gmVersionRes(v) == res).firstOrNull;
}

String _lower(String name) => gmLanguage == 'en' ? name : name.toLowerCase();

/// "4K · engelska", "1080p · svensk text": upplösningen, ljudets språk och
/// text på profilens språk när ljudet är på ett annat.
String gmQualityName(Map<String, dynamic> v, {bool service = false}) {
  final video = v['video'];
  final hdr = video is Map ? '${video['hdr'] ?? ''}' : '';
  final dv = hdr == 'dv' || (video is! Map && v['quality'] == '4K DV');
  final langs = v['langs'];
  List<String> of(String k) => [
        for (final x in (langs is Map ? langs[k] as List? : null) ?? const [])
          gmLangCode('$x')
      ]..removeWhere((x) => x.isEmpty);
  final audio = of('audio'), sub = of('sub');
  final ui = gmLanguage;
  // Profilens språk först, sedan engelska, högst två.
  final named = [
    for (final l in {ui, 'en', ...audio})
      if (audio.contains(l)) l
  ].take(2);
  final name = gtData('${v['service_name'] ?? ''}');
  return [
    '${gmVersionRes(v)}${dv ? ' Dolby Vision' : hdr.isNotEmpty && hdr != 'sdr' ? ' HDR' : ''}',
    if (named.isNotEmpty) named.map((l) => _lower(gmLangName(l))).join(', '),
    if (sub.contains(ui) && !audio.contains(ui))
      switch (ui) {
        'en' => gt('quality.text.en'),
        'es' => gt('quality.text.es'),
        _ => gt('quality.text.sv'),
      },
    // GM står alltid utsatt: "4K · GM".
    if ((service || v['gm'] == true) && name.isNotEmpty) name,
  ].join(' · ');
}

/// Namnen för en lista av versioner: tjänsten sätts ut där två annars skulle
/// heta lika.
List<String> gmQualityNames(List<Map<String, dynamic>> versions) {
  final plain = [for (final v in versions) gmQualityName(v)];
  return [
    for (var i = 0; i < versions.length; i++)
      plain.where((n) => n == plain[i]).length > 1
          ? gmQualityName(versions[i], service: true)
          : plain[i]
  ];
}

class GmQuality {
  GmQuality._();

  static const auto = 'auto';
  static const choices = [auto, '4K', '1080p', '720p'];
  static const _key = 'gm_max_quality';
  static const _lowKey = 'gm_auto_lowered';

  /// Enhetens val: auto, 4K, 1080p eller 720p.
  static String setting = auto;

  /// Auto är sänkt till 1080p efter buffring i 4K.
  static bool lowered = false;

  /// Räknas upp när gränsen ändras: titelsidan räknar om sitt förval.
  static final changed = ValueNotifier<int>(0);

  /// Senast kända val på enheten, för start utan hubb.
  static Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final s = p.getString(_key);
    if (choices.contains(s)) setting = s!;
    lowered = p.getBool(_lowKey) ?? false;
  }

  /// Hubbens värde för enheten (/enhet/me) gäller: det kan vara satt utifrån.
  static void fromHub(Object? value) {
    if (!choices.contains(value) || value == setting) return;
    setting = value! as String;
    changed.value++;
    unawaited(SharedPreferences.getInstance()
        .then((p) => p.setString(_key, setting)));
  }

  /// Gränsen som gäller på den här enheten just nu.
  static String limit(GmVodCaps caps) => setting != auto
      ? setting
      : caps.known && caps.hevc4k && !lowered
          ? '4K'
          : '1080p';

  /// "Auto (1080p)" eller "1080p".
  static String label(GmVodCaps caps) =>
      setting == auto ? gt('quality.autoIs', {'res': limit(caps)}) : setting;

  /// Sparar valet för enheten i hubben. false = hubben svarade inte, det
  /// gamla gäller. Att välja Auto tar också bort sänkningen efter buffring.
  static Future<bool> set(String value) async {
    if (!choices.contains(value)) return false;
    try {
      final res = await gmHttp
          .put(Uri.parse('${await GmHub.base()}/enhet/kvalitet'),
              headers: const {'Content-Type': 'application/json'},
              body: jsonEncode({'max': value}))
          .timeout(const Duration(seconds: 10));
      if (!GmAuth.check(res) || res.statusCode != 200) return false;
    } catch (e) {
      debugPrint('GM: gränsen gick inte att spara (${e.runtimeType})');
      return false;
    }
    setting = value;
    if (value == auto) lowered = false;
    changed.value++;
    final p = await SharedPreferences.getInstance();
    await p.setString(_key, value);
    await p.setBool(_lowKey, lowered);
    return true;
  }

  /// 4K buffrade mer än en gång: Auto ger 1080p på enheten från och med nu.
  /// true = gränsen sänktes nu (Auto var valt och inte redan sänkt).
  static Future<bool> lower() async {
    if (setting != auto || lowered) return false;
    lowered = true;
    changed.value++;
    await (await SharedPreferences.getInstance()).setBool(_lowKey, true);
    debugPrint('GM: Auto sänkt till 1080p efter buffring');
    return true;
  }

  @visibleForTesting
  static void reset() {
    setting = auto;
    lowered = false;
  }
}

/// Följer en uppspelning med spelarens egna uppgifter och säger när den går
/// för trögt: mer än ett avbrott, eller ett avbrott efter en start där de
/// första sekunderna laddades långsammare än filen spelas.
class GmStallWatch {
  GmStallWatch({this.needKbps = 0});

  /// Filens bithastighet (kbit/s), 0 = okänd.
  final double needKbps;

  /// Avbrott för buffring. Avbrott direkt efter en spolning räknas inte.
  var stalls = 0;

  /// De första sekunderna laddades långsammare än 1,2 gånger bithastigheten
  /// utan att bufferten var fylld.
  var slowStart = false;

  num? _rebuffers, _t0, _b0, _lastT, _lastPos;
  num _quietUntil = 0;
  var _measured = false;

  static const _window = 8000;

  void add(
      {required num nowMs,
      required num bytes,
      required num bufferedMs,
      required num rebuffers,
      required num positionMs}) {
    final lt = _lastT, lp = _lastPos;
    if (lt != null && lp != null) {
      final moved = positionMs - lp;
      // Läget hoppade mer än klockan gick: en spolning.
      if (moved.abs() > 5000 && (moved - (nowMs - lt)).abs() > 5000) {
        _quietUntil = nowMs + 10000;
      }
    }
    final was = _rebuffers;
    if (was != null && rebuffers > was && nowMs >= _quietUntil) {
      stalls += (rebuffers - was).toInt();
    }
    _rebuffers = rebuffers;
    final t0 = _t0 ??= nowMs, b0 = _b0 ??= bytes;
    if (!_measured && nowMs - t0 >= _window) {
      _measured = true;
      final kbps = (bytes - b0) * 8 / (nowMs - t0);
      slowStart = needKbps > 0 && bufferedMs < 20000 && kbps < needKbps * 1.2;
    }
    _lastT = nowMs;
    _lastPos = positionMs;
  }

  bool get troubled => stalls >= 2 || (slowStart && stalls >= 1);
}
