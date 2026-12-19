// Copyright (C) 2026 VesperTV contributors
// SPDX-License-Identifier: GPL-3.0-only
//
// Uppdatering av Vesper GM från hubben.
//
//   Hubben svarar på /enhet/version (bakom enhetens inloggning) med senaste
//   bygget bakom /v: versionskod, namn, sha256, storlek och nyheter på tre
//   språk. Appen frågar vid start och sedan en gång per dygn.
//
//   Finns en nyare version visas en ruta på hemskärmen, aldrig under
//   uppspelning. "Senare" döljer den i ett dygn. "Uppdatera nu" laddar ner
//   APK:n, kontrollerar storlek och sha256 och lämnar den till Androids
//   installation (Vespers egen kanal, MainActivity.kt). Saknas behörigheten
//   att installera appar förklaras det först, och rätt inställningssida öppnas.
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/gm/gm_l10n.dart';
import '../services/app_update_service.dart';
import 'gm_auth.dart';
import 'gm_hub.dart';
import 'gm_ui.dart';
import 'gm_vod.dart';

/// Senaste bygget enligt hubben.
class GmUpdateInfo {
  const GmUpdateInfo({
    required this.code,
    required this.name,
    required this.sha256,
    required this.size,
    required this.url,
    this.news = const {},
  });

  final int code;
  final String name;
  final String sha256;
  final int size;

  /// Sökvägen på hubben ("/ladda/vesper.apk").
  final String url;
  final Map<String, List<String>> news;

  /// Hubbens svar. null när något saknas eller ser fel ut: då annonseras
  /// ingenting.
  static GmUpdateInfo? parse(Object? json) {
    if (json is! Map) return null;
    final code = json['code'], size = json['size'];
    final sum = '${json['sha256'] ?? ''}'.toLowerCase();
    final url = '${json['url'] ?? ''}';
    if (code is! int || code <= 0 || size is! int || size <= 0) return null;
    if (!RegExp(r'^[0-9a-f]{64}$').hasMatch(sum)) return null;
    if (!RegExp(r'^/ladda/[a-z0-9-]+\.apk$').hasMatch(url)) return null;
    final news = <String, List<String>>{};
    if (json['news'] case final Map m) {
      for (final e in m.entries) {
        if (e.value is List) {
          news['${e.key}'] = [
            for (final x in e.value as List)
              if ('$x'.trim().isNotEmpty) '$x'.trim(),
          ];
        }
      }
    }
    return GmUpdateInfo(
      code: code,
      name: '${json['name'] ?? ''}',
      sha256: sum,
      size: size,
      url: url,
      news: news,
    );
  }

  /// Nyheterna på [lang], annars engelska, sist svenska.
  List<String> newsFor(String lang) =>
      [news[lang], news['en'], news['sv']]
          .where((x) => x != null && x.isNotEmpty)
          .firstOrNull ??
      const [];
}

/// "1.0.76 (2026-12-19 21:30)": versionskoden är byggets klockslag i minuter
/// sedan 1970. En äldre kod (löpnummer) visas som den är.
String gmVersionLabel(String name, int code) {
  if (code <= 0) return name;
  if (code < 20000000) return '$name ($code)';
  final t = DateTime.fromMillisecondsSinceEpoch(code * 60000);
  return '$name (${t.year}-${gmTwo(t.month)}-${gmTwo(t.day)} '
      '${gmTwo(t.hour)}:${gmTwo(t.minute)})';
}

/// Därför gick uppdateringen inte att hämta.
enum GmUpdateFailure { download, badFile }

class GmUpdateError implements Exception {
  const GmUpdateError(this.why);
  final GmUpdateFailure why;
  @override
  String toString() => 'GmUpdateError(${why.name})';
}

class GmUpdate {
  GmUpdate._();

  static const _laterKey = 'gm_update_later';
  static const every = Duration(hours: 24);

  /// Den nyare versionen, null när appen är aktuell (eller inget är känt).
  static final available = ValueNotifier<GmUpdateInfo?>(null);

  static DateTime? _checked;
  static Timer? _timer;
  static var _showing = false;

  @visibleForTesting
  static http.Client? debugClient;
  @visibleForTesting
  static int? debugInstalled;
  @visibleForTesting
  static Directory? debugDir;
  @visibleForTesting
  static AppUpdateService? debugService;

  @visibleForTesting
  static void reset() {
    available.value = null;
    _checked = null;
    _timer?.cancel();
    _timer = null;
    _showing = false;
    debugClient = null;
    debugInstalled = null;
    debugDir = null;
    debugService = null;
  }

  static http.Client get _http => debugClient ?? gmHttp;

  /// Raden under Inställningar (settings_catalog.dart).
  static String get settingsTitle => gt('update.search');
  static String get settingsSubtitle => gt('update.settingsSub');

  /// Den installerade versionens kod och namn.
  static Future<(int, String)> installed() async {
    if (debugInstalled != null) return (debugInstalled!, 'test');
    final info = await PackageInfo.fromPlatform();
    return (int.tryParse(info.buildNumber) ?? 0, info.version);
  }

  /// Frågar vid start och sedan en gång per dygn (appen kan stå på länge).
  static void start() {
    if (!GmHub.enabled) return;
    _timer ??= Timer.periodic(const Duration(hours: 1), (_) => check());
    // Också vid ett senare anrop: första frågan kan ha kommit före
    // inloggningen. Ett lyckat svar gäller i ett dygn.
    unawaited(check());
  }

  /// Frågar hubben om senaste versionen, högst en gång per dygn om inte
  /// [force] är satt. Svaret hamnar i [available]. Kastar bara med [force]
  /// (Inställningar visar då att det inte gick).
  static Future<GmUpdateInfo?> check({bool force = false, DateTime? now}) async {
    final at = now ?? DateTime.now();
    if (!force && _checked != null && at.difference(_checked!) < every) {
      return available.value;
    }
    try {
      final res = await _http
          .get(Uri.parse('${await GmHub.base()}/enhet/version'))
          .timeout(const Duration(seconds: 15));
      if (!GmAuth.check(res) || res.statusCode != 200) {
        throw Exception('Hubben svarade ${res.statusCode}');
      }
      final info = GmUpdateInfo.parse(jsonDecode(utf8.decode(res.bodyBytes)));
      final (code, _) = await installed();
      _checked = at;
      available.value = info != null && info.code > code ? info : null;
    } catch (e) {
      debugPrint('GM uppdatering: gick inte att fråga (${e.runtimeType})');
      if (force) rethrow;
    }
    return available.value;
  }

  /// Har man tryckt "Senare" det senaste dygnet?
  static Future<bool> snoozed({DateTime? now}) async {
    final at = (await SharedPreferences.getInstance()).getInt(_laterKey);
    if (at == null) return false;
    final since = (now ?? DateTime.now())
        .difference(DateTime.fromMillisecondsSinceEpoch(at));
    return !since.isNegative && since < every;
  }

  /// "Senare": rutan visas inte igen på ett dygn.
  static Future<void> later({DateTime? now}) async =>
      (await SharedPreferences.getInstance()).setInt(
        _laterKey,
        (now ?? DateTime.now()).millisecondsSinceEpoch,
      );

  /// Visar rutan över hemskärmen [context] när en nyare version finns, om
  /// den inte är uppskjuten. Aldrig under uppspelning och aldrig över en
  /// annan sida. [always]: från Inställningar, också när den är uppskjuten.
  static Future<void> offer(BuildContext context, {bool always = false}) async {
    final info = available.value;
    if (info == null || _showing) return;
    if (!always && await snoozed()) return;
    if (!context.mounted || available.value != info || _showing) return;
    if (GmVod.session != null) return;
    if (ModalRoute.of(context)?.isCurrent != true) return;
    _showing = true;
    try {
      await Navigator.of(context).push(
        PageRouteBuilder<void>(
          opaque: false,
          barrierColor: const Color(0xB3000000),
          pageBuilder: (_, __, ___) => GmUpdateDialog(info: info),
        ),
      );
    } finally {
      _showing = false;
    }
  }

  /// Laddar ner APK:n för [info] till appens tillfälliga mapp och kontrollerar
  /// storlek och sha256. En fil som inte stämmer tas bort. [progress] går
  /// från 0 till 1.
  static Future<File> download(
    GmUpdateInfo info, {
    void Function(double done)? progress,
    bool Function()? cancelled,
  }) async {
    final dir = debugDir ?? await getTemporaryDirectory();
    final file = File('${dir.path}/vesper-gm-${info.code}.apk');
    // Äldre nedladdningar städas bort, en hel och rätt fil används igen.
    await for (final f in dir.list()) {
      final name = f.uri.pathSegments.last;
      if (f is File &&
          name.startsWith('vesper-gm-') &&
          name.endsWith('.apk') &&
          f.path != file.path) {
        await f.delete().catchError((_) => f);
      }
    }
    if (await file.exists() && await _matches(file, info)) {
      progress?.call(1);
      return file;
    }
    final client = debugClient ?? http.Client();
    try {
      final res = await client
          .send(http.Request('GET', Uri.parse('${await GmHub.origin()}${info.url}')))
          .timeout(const Duration(seconds: 20));
      if (res.statusCode != 200) {
        throw const GmUpdateError(GmUpdateFailure.download);
      }
      final out = file.openWrite();
      var got = 0;
      try {
        await for (final part
            in res.stream.timeout(const Duration(seconds: 30))) {
          if (cancelled?.call() ?? false) {
            throw const GmUpdateError(GmUpdateFailure.download);
          }
          out.add(part);
          got += part.length;
          if (got > info.size) break; // större än utlovat: fel fil
          progress?.call(got / info.size);
        }
      } finally {
        await out.close();
      }
    } on GmUpdateError {
      await file.delete().catchError((_) => file);
      rethrow;
    } catch (e) {
      debugPrint('GM uppdatering: nedladdningen bröts (${e.runtimeType})');
      await file.delete().catchError((_) => file);
      throw const GmUpdateError(GmUpdateFailure.download);
    } finally {
      if (debugClient == null) client.close();
    }
    if (!await _matches(file, info)) {
      await file.delete().catchError((_) => file);
      throw const GmUpdateError(GmUpdateFailure.badFile);
    }
    return file;
  }

  static Future<bool> _matches(File file, GmUpdateInfo info) async {
    if (await file.length() != info.size) return false;
    return (await sha256.bind(file.openRead()).first).toString() ==
        info.sha256;
  }
}

enum _Stage { offer, downloading, permission, failed }

/// Rutan "Ny version finns" med nyheterna och knapparna Uppdatera nu och
/// Senare. Sköter också nedladdningen, behörigheten och installationen.
class GmUpdateDialog extends StatefulWidget {
  const GmUpdateDialog({super.key, required this.info, this.service});
  final GmUpdateInfo info;

  /// Androids del (behörighet och installation). Byts ut i testerna.
  final AppUpdateService? service;

  @override
  State<GmUpdateDialog> createState() => _GmUpdateDialogState();
}

class _GmUpdateDialogState extends State<GmUpdateDialog>
    with WidgetsBindingObserver {
  late final _svc =
      widget.service ?? GmUpdate.debugService ?? AppUpdateService();
  var _stage = _Stage.offer;
  var _btn = 0;
  var _done = 0.0;
  var _cancel = false;
  var _closed = false;
  File? _file;
  GmUpdateFailure? _why;

  /// Inställningssidan för behörigheten är öppnad: när man kommer tillbaka
  /// fortsätter installationen.
  var _asked = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    _cancel = true;
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && _asked) {
      _asked = false;
      unawaited(_install(ask: false));
    }
  }

  Future<void> _later() async {
    await GmUpdate.later();
    // pop, inte maybePop: PopScope nedan gör Back till Senare, och skulle
    // annars skicka hit igen.
    if (mounted && !_closed) {
      _closed = true;
      Navigator.of(context).pop();
    }
  }

  Future<void> _update() async {
    setState(() {
      _stage = _Stage.downloading;
      _done = 0;
      _cancel = false;
    });
    try {
      final file = await GmUpdate.download(
        widget.info,
        cancelled: () => _cancel,
        progress: (d) {
          // En ruta per procent räcker.
          if (mounted && (d - _done >= 0.01 || d >= 1)) {
            setState(() => _done = d);
          }
        },
      );
      if (!mounted || _cancel) return;
      _file = file;
      await _install(ask: true);
    } on GmUpdateError catch (e) {
      if (!mounted || _cancel) return;
      setState(() {
        _stage = _Stage.failed;
        _why = e.why;
        _btn = 0;
      });
    }
  }

  /// Lämnar filen till Androids installation. Saknas behörigheten visas
  /// förklaringen ([ask]), annars står man kvar på den.
  Future<void> _install({required bool ask}) async {
    final file = _file;
    if (file == null) return;
    try {
      if (!await _svc.canRequestInstalls()) {
        if (mounted) {
          setState(() {
            _stage = _Stage.permission;
            if (ask) _btn = 0;
          });
        }
        return;
      }
      if (mounted) {
        setState(() {
          _stage = _Stage.offer;
          _btn = 0;
        });
      }
      await _svc.installApk(file.path);
    } catch (e) {
      debugPrint('GM uppdatering: installationen öppnades inte '
          '(${e.runtimeType})');
      if (mounted) {
        setState(() {
          _stage = _Stage.failed;
          _why = GmUpdateFailure.download;
          _btn = 0;
        });
      }
    }
  }

  Future<void> _openSettings() async {
    _asked = true;
    try {
      await _svc.requestInstallPermission();
    } catch (_) {
      _asked = false;
    }
  }

  List<String> get _buttons => switch (_stage) {
        _Stage.offer => [gt('update.now'), gt('update.later')],
        _Stage.downloading => [gt('update.cancel')],
        _Stage.permission => [gt('update.permOpen'), gt('update.later')],
        _Stage.failed => [gt('update.retry'), gt('update.later')],
      };

  /// Knapp [i] i det läge rutan står i.
  @visibleForTesting
  void press(int i) {
    switch (_stage) {
      case _Stage.offer || _Stage.failed:
        i == 0 ? unawaited(_update()) : unawaited(_later());
      case _Stage.downloading:
        _cancel = true;
        setState(() {
          _stage = _Stage.offer;
          _btn = 0;
        });
      case _Stage.permission:
        i == 0 ? unawaited(_openSettings()) : unawaited(_later());
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.handled;
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.arrowLeft ||
        k == LogicalKeyboardKey.arrowRight) {
      setState(() {
        _btn = (_btn + (k == LogicalKeyboardKey.arrowRight ? 1 : -1))
            .clamp(0, _buttons.length - 1);
      });
    } else if (gmIsSelectKey(k)) {
      press(_btn);
    }
    return KeyEventResult.handled;
  }

  /// Back: under nedladdningen avbryts den, annars räknas det som Senare.
  void _back() {
    if (_stage == _Stage.downloading) return press(0);
    unawaited(_later());
  }

  @override
  Widget build(BuildContext context) {
    final info = widget.info;
    final news = info.newsFor(gmLanguage);
    final percent = (_done * 100).floor().clamp(0, 100);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) _back();
      },
      child: Focus(
        autofocus: true,
        onKeyEvent: _onKey,
        child: GmCanvas(
          color: Colors.transparent,
          banner: false,
          child: Center(
            child: Container(
              width: 980,
              padding: const EdgeInsets.fromLTRB(56, 46, 56, 46),
              decoration: BoxDecoration(
                color: gmPanel,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: gmChipSolid, width: 2),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _stage == _Stage.permission
                        ? gt('update.permTitle')
                        : gt('update.title'),
                    style: gmStyle(52, weight: FontWeight.w700),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    gt('update.version', {
                      'version': gmVersionLabel(info.name, info.code),
                    }),
                    style: gmStyle(26, color: gmMuted),
                  ),
                  const SizedBox(height: 30),
                  ...switch (_stage) {
                    _Stage.offer => [
                        for (final row in news.take(6))
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('•  ',
                                    style: gmStyle(30, color: gmAccent)),
                                Expanded(
                                  child: Text(row,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: gmStyle(30, height: 1.25)),
                                ),
                              ],
                            ),
                          ),
                      ],
                    _Stage.downloading => [
                        Text(
                          percent >= 100
                              ? gt('update.verifying')
                              : gt('update.downloading',
                                  {'percent': percent}),
                          style: gmStyle(30),
                        ),
                        const SizedBox(height: 20),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: SizedBox(
                            height: 16,
                            child: LinearProgressIndicator(
                              value: _done.clamp(0, 1),
                              backgroundColor: gmChipSolid,
                              valueColor:
                                  const AlwaysStoppedAnimation(gmAccent),
                            ),
                          ),
                        ),
                      ],
                    _Stage.permission => [
                        Text(gt('update.permText'),
                            style: gmStyle(30, height: 1.3)),
                      ],
                    _Stage.failed => [
                        Text(
                          _why == GmUpdateFailure.badFile
                              ? gt('update.badFile')
                              : gt('update.failed'),
                          style: gmStyle(30, height: 1.3),
                        ),
                      ],
                  },
                  const SizedBox(height: 36),
                  Wrap(spacing: 18, runSpacing: 12, children: [
                    for (final (i, label) in _buttons.indexed)
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 34, vertical: 16),
                        decoration: BoxDecoration(
                          color: _btn == i ? gmFocusYellow : gmChip,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          label,
                          style: gmStyle(30,
                              weight: FontWeight.w700,
                              color: _btn == i ? gmInk : gmText),
                        ),
                      ),
                  ]),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Inställningar > Sök efter uppdatering: installerad version, och en nyare
/// om hubben har en.
class GmUpdateScreen extends StatefulWidget {
  const GmUpdateScreen({super.key});

  @override
  State<GmUpdateScreen> createState() => _GmUpdateScreenState();
}

class _GmUpdateScreenState extends State<GmUpdateScreen> {
  var _btn = 0;
  var _busy = false;
  String _installed = '–';
  String? _result;

  @override
  void initState() {
    super.initState();
    unawaited(GmUpdate.installed().then((v) {
      if (mounted) setState(() => _installed = gmVersionLabel(v.$2, v.$1));
    }).catchError((_) {}));
    unawaited(_search());
  }

  Future<void> _search() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _result = gt('update.searching');
    });
    try {
      final info = await GmUpdate.check(force: true);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _result = info == null
            ? gt('update.latest')
            : gt('update.found', {
                'version': gmVersionLabel(info.name, info.code),
              });
      });
      if (info != null) await GmUpdate.offer(context, always: true);
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _result = gt('update.checkFailed');
        });
      }
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.arrowLeft ||
        k == LogicalKeyboardKey.arrowRight) {
      setState(() => _btn = k == LogicalKeyboardKey.arrowRight ? 1 : 0);
      return KeyEventResult.handled;
    }
    if (gmIsSelectKey(k)) {
      _btn == 0 ? unawaited(_search()) : Navigator.of(context).maybePop();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final labels = [gt('update.search'), gt('common.back')];
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: GmCanvas(
        child: Center(
          child: SizedBox(
            width: 1100,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(gt('update.search'),
                    style: gmStyle(64, weight: FontWeight.w700)),
                const SizedBox(height: 36),
                Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 40, vertical: 34),
                  decoration: BoxDecoration(
                    color: gmPanel,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    gt('update.installed', {'version': _installed}),
                    style: gmStyle(34, weight: FontWeight.w600),
                  ),
                ),
                const SizedBox(height: 22),
                Text(_result ?? '', style: gmStyle(26, color: gmMuted)),
                const SizedBox(height: 44),
                Wrap(spacing: 18, runSpacing: 12, children: [
                  for (final (i, label) in labels.indexed)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 34, vertical: 16),
                      decoration: BoxDecoration(
                        color: _btn == i ? gmFocusYellow : gmChip,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Text(
                        label,
                        style: gmStyle(30,
                            weight: FontWeight.w700,
                            color: _btn == i ? gmInk : gmText),
                      ),
                    ),
                ]),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
