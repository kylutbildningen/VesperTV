// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: kontots Xtream-lista läggs in av sig själv, utan att
// inloggningen sparas någon annanstans än i flutter_secure_storage.
//
//   Vesper skriver strömadresser (med användarnamn och lösenord) i sin
//   kanalcache, katalogdatabas och "senast spelade". Därför får listan aldrig
//   den riktiga inloggningen: den pekar på en mellanhand i appen
//   (http://127.0.0.1:<port>) med ett lokalt påhittat lösenord som bara
//   gäller på den här enheten. Mellanhanden byter ut det mot kontots riktiga
//   uppgifter, som hämtas från hubben med enhetens token (/enhet/xtream) och
//   bara finns i säker lagring, och skickar anropet vidare till hubben.
//   Vid utloggning tas listan och uppgifterna bort.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../models/playlist_profile.dart';
import '../services/playlist_manager.dart';
import '../services/storage_service.dart';
import '../utils/xtream.dart';
import 'gm_auth.dart';
import 'gm_hub.dart';

class GmXtream {
  GmXtream._();

  static const _key = 'gm_xtream';
  static const _newId = 'gm_hubb';
  static const _localUser = 'gm';
  static const _ports = [48733, 48734, 48735, 48736, 0];
  static const _storage = FlutterSecureStorage();

  /// username, password (kontots riktiga), local (enhetens påhittade
  /// lösenord), playlist (listans id).
  static Map<String, String>? _creds;
  static HttpServer? _server;
  static HttpClient? _client;
  static var _busy = false;

  /// Läses innan appen läser sina listor (lib/main.dart): mellanhanden ska
  /// svara när listan laddas.
  static Future<void> load() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw != null) _creds = (jsonDecode(raw) as Map).cast<String, String>();
    } catch (e) {
      debugPrint('GM: listans uppgifter gick inte att läsa (${e.runtimeType})');
    }
    await _start();
  }

  static Future<void> _save() =>
      _storage.write(key: _key, value: jsonEncode(_creds));

  static String get _address => 'http://127.0.0.1:${_server?.port ?? 0}';

  /// Listans tablå: kontots xmltv.php genom mellanhanden. Vesper härleder
  /// bara den adressen i "Lägg till lista", så en lista som appen lägger in
  /// själv stod utan guide (ny installation, 2026-12-18).
  static String _guide(String local) => XtreamHelper.buildEpgUrl(
      server: _address, username: _localUser, password: local);

  /// Ska listans tablåadress bytas mot mellanhandens? Ja när den saknas,
  /// pekar på en mellanhand (porten kan ha ändrats) eller direkt på hubben
  /// med kontots inloggning i adressen. En guide användaren själv har lagt
  /// in från annat håll får stå kvar.
  @visibleForTesting
  static bool replacesGuide(String? current, String want,
      {bool Function(String?)? hub}) {
    if (current == null || current.isEmpty) return true;
    if (current == want) return false;
    final host = Uri.tryParse(current)?.host ?? '';
    return host == '127.0.0.1' || (hub ?? GmHub.isHub)(current);
  }

  /// Hämtar listans tablå direkt, i stället för vid nästa schemalagda
  /// uppdatering (som kan ligga tolv timmar bort).
  static void _loadGuide(PlaylistManager manager, String id, String url) {
    manager.onGuidesFound
        ?.call([(url: url, knownChannelIds: manager.knownChannelIdsFor(id))]);
  }

  // ---------- Mellanhanden ----------
  static Future<void> _start() async {
    if (_server != null) return;
    for (final port in _ports) {
      try {
        final server =
            await HttpServer.bind(InternetAddress.loopbackIPv4, port);
        server.idleTimeout = null;
        _client = HttpClient()
          ..autoUncompress = false
          ..connectionTimeout = const Duration(seconds: 10)
          ..idleTimeout = const Duration(seconds: 30);
        _server = server;
        server.listen((r) => unawaited(_handle(r)), onError: (_) {});
        return;
      } catch (_) {}
    }
    debugPrint('GM: mellanhanden för listan kunde inte startas');
  }

  /// Byter det lokala lösenordet mot kontots uppgifter, eller null om anropet
  /// inte är listans.
  static Uri? _upstream(Uri uri, String origin, Map<String, String> c) {
    final local = c['local']!;
    final seg = uri.pathSegments;
    const streams = {'live', 'movie', 'series', 'timeshift'};
    if (seg.length >= 4 && streams.contains(seg[0])) {
      if (seg[1] != _localUser || seg[2] != local) return null;
      final path = [seg[0], c['username']!, c['password']!, ...seg.skip(3)]
          .map(Uri.encodeComponent)
          .join('/');
      return Uri.parse('$origin/$path')
          .replace(query: uri.hasQuery ? uri.query : null);
    }
    const apis = {
      '/player_api.php',
      '/get.php',
      '/xmltv.php',
      '/streaming/timeshift.php'
    };
    if (!apis.contains(uri.path)) return null;
    final q = Map<String, String>.from(uri.queryParameters);
    if (q['username'] != _localUser || q['password'] != local) return null;
    q['username'] = c['username']!;
    q['password'] = c['password']!;
    return Uri.parse('$origin${uri.path}').replace(queryParameters: q);
  }

  static var _lastDenied = DateTime(0);

  /// Hubben nekade en ström (utgånget eller spärrat konto, borttagen enhet):
  /// fråga om läget direkt så att rätt skärm visas, högst var 20:e sekund.
  static void _denied() {
    final now = DateTime.now();
    if (now.difference(_lastDenied) < const Duration(seconds: 20)) return;
    _lastDenied = now;
    unawaited(GmAuth.refresh());
  }

  static Future<void> _handle(HttpRequest req) async {
    final out = req.response;
    try {
      final c = _creds;
      final up = c == null || c['local'] == null
          ? null
          : _upstream(req.uri, await GmHub.origin(), c);
      if (up == null || (req.method != 'GET' && req.method != 'HEAD')) {
        out.statusCode = HttpStatus.forbidden;
        await out.close();
        return;
      }
      final call = await _client!.openUrl(req.method, up);
      call.headers.set(HttpHeaders.acceptEncodingHeader, 'identity');
      for (final h in const ['range', 'user-agent', 'accept']) {
        final v = req.headers.value(h);
        if (v != null) call.headers.set(h, v);
      }
      final res = await call.close();
      if (res.statusCode == 401 || res.statusCode == 403) _denied();
      out.statusCode = res.statusCode;
      out.bufferOutput = false;
      for (final h in const [
        'content-type',
        'content-range',
        'accept-ranges',
        'cache-control',
        'last-modified',
        'etag',
      ]) {
        final v = res.headers.value(h);
        if (v != null) out.headers.set(h, v);
      }
      if (req.uri.path == '/player_api.php' && req.method == 'GET') {
        // Svaret nämner kontots inloggning: byt tillbaka innan appen sparar det.
        final body = await utf8.decodeStream(res);
        final bytes = utf8.encode(body
            .replaceAll(jsonEncode(c!['password']), jsonEncode(c['local']))
            .replaceAll(jsonEncode(c['username']), jsonEncode(_localUser))
            .replaceAll(c['password']!, c['local']!));
        out.contentLength = bytes.length;
        out.add(bytes);
        await out.close();
        return;
      }
      if (res.contentLength >= 0) out.contentLength = res.contentLength;
      await out.addStream(res);
      await out.close();
    } catch (_) {
      // Spelaren stängde, eller hubben svarade inte: avsluta tyst.
      try {
        out.statusCode = HttpStatus.badGateway;
      } catch (_) {}
      try {
        await out.close();
      } catch (_) {}
    }
  }

  // ---------- Listan ----------
  static String _secret() {
    final r = Random.secure();
    return base64Url
        .encode(List<int>.generate(18, (_) => r.nextInt(256)))
        .replaceAll('=', '');
  }

  /// Efter inloggning: hämta uppgifterna och se till att listan finns och
  /// pekar på mellanhanden.
  static Future<void> ensure(
      PlaylistManager manager, StorageService storage) async {
    if (_busy || !GmAuth.signedIn) return;
    _busy = true;
    try {
      await _start();
      if (_server == null) return;
      var c = _creds;
      if (c == null) {
        final res = await gmHttp
            .get(Uri.parse('${await GmHub.base()}/enhet/xtream'))
            .timeout(const Duration(seconds: 10));
        if (!GmAuth.check(res) || res.statusCode != 200) return;
        final j = jsonDecode(utf8.decode(res.bodyBytes)) as Map;
        final user = j['username'] as String?;
        final pass = j['password'] as String?;
        if (user == null || pass == null) return;
        c = {'username': user, 'password': pass, 'local': _secret()};
        _creds = c;
        await _save();
      }
      final all = storage.getPlaylists();
      // Listan som redan är vår, eller en som lagts in för hand med kontots
      // inloggning: den tas över och sparas om utan inloggningen.
      final mine = all.where((p) => p.id == c!['playlist']).firstOrNull ??
          all
              .where((p) =>
                  p.mode == 'xtream' && p.xtreamUsername == c!['username'])
              .firstOrNull;
      if (mine != null) {
        if (c['playlist'] != mine.id) {
          _creds = c = {...c, 'playlist': mine.id};
          await _save();
        }
        final want = _guide(c['local']!);
        final guide = replacesGuide(mine.epgUrl, want);
        if (mine.xtreamServer != _address ||
            mine.xtreamUsername != _localUser ||
            mine.xtreamPassword != c['local'] ||
            guide) {
          await manager.updatePlaylist(mine.copyWith(
              xtreamServer: _address,
              xtreamUsername: _localUser,
              xtreamPassword: c['local'],
              epgUrl: guide ? want : mine.epgUrl));
          await manager.loadPlaylist(mine.id);
          if (guide) _loadGuide(manager, mine.id, want);
        }
        if (!mine.enabled) await manager.setPlaylistEnabled(mine.id, true);
        await _foreignOff(manager, all, mine.id);
        return;
      }
      _creds = c = {...c, 'playlist': _newId};
      await _save();
      await manager.addPlaylist(PlaylistProfile(
        id: _newId,
        name: GmAuth.list.isEmpty ? 'Golden Monkey TV' : GmAuth.list,
        mode: 'xtream',
        xtreamServer: _address,
        xtreamUsername: _localUser,
        xtreamPassword: c['local'],
        epgUrl: _guide(c['local']!),
        sortOrder: all.length,
        createdAt: DateTime.now(),
      ));
      await manager.loadPlaylist(_newId);
      _loadGuide(manager, _newId, _guide(c['local']!));
      await _foreignOff(manager, all, _newId);
    } catch (e) {
      debugPrint('GM: listan gick inte att lägga till (${e.runtimeType})');
    } finally {
      _busy = false;
    }
  }

  /// Andra listor som pekar på hubben med en annan inloggning stängs av, så
  /// att tv bara går på det inloggade kontot. De tas över (och sparas om utan
  /// inloggning) när deras eget konto loggar in.
  static Future<void> _foreignOff(
      PlaylistManager manager, List<PlaylistProfile> all, String keep) async {
    for (final p in all) {
      if (p.id == keep || !p.enabled || p.mode != 'xtream') continue;
      if (!GmHub.isHub(p.xtreamServer)) continue;
      await manager.setPlaylistEnabled(p.id, false);
    }
  }

  /// Vid utloggning: listan och uppgifterna tas bort.
  static Future<void> remove(PlaylistManager manager) async {
    final id = _creds?['playlist'];
    try {
      if (id != null) await manager.removePlaylist(id);
    } catch (e) {
      debugPrint('GM: listan gick inte att ta bort (${e.runtimeType})');
    }
    _creds = null;
    try {
      await _storage.delete(key: _key);
    } catch (_) {}
  }
}
