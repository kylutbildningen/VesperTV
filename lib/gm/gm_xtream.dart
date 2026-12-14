// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: kontots Xtream-lista läggs in av sig själv.
//
//   Efter inloggningen hämtas kontots Xtream-uppgifter från hubben med
//   enhetens token (/enhet/xtream) och listan läggs till. Användarnamn och
//   lösenord finns bara i flutter_secure_storage: listan sparas utan dem i
//   inställningarna (strip) och får dem tillbaka när den läses (fill).
//   Vid utloggning tas listan och uppgifterna bort.
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;

import '../models/playlist_profile.dart';
import '../services/playlist_manager.dart';
import '../services/storage_service.dart';
import 'gm_auth.dart';
import 'gm_hub.dart';

class GmXtream {
  GmXtream._();

  static const _key = 'gm_xtream';
  static const _newId = 'gm_hubb';
  static const _storage = FlutterSecureStorage();

  /// server, username, password, playlist (listans id).
  static Map<String, String>? _creds;
  static var _busy = false;

  /// Läses innan appen läser sina listor (lib/main.dart).
  static Future<void> load() async {
    try {
      final raw = await _storage.read(key: _key);
      if (raw == null) return;
      _creds = (jsonDecode(raw) as Map).cast<String, String>();
    } catch (e) {
      debugPrint('GM: listans uppgifter gick inte att läsa (${e.runtimeType})');
    }
  }

  static Future<void> _save() =>
      _storage.write(key: _key, value: jsonEncode(_creds));

  /// Inställningarna får listan utan inloggning.
  static Map<String, dynamic> strip(Map<String, dynamic> json) {
    final c = _creds;
    if (c == null || json['id'] != c['playlist']) return json;
    return {...json, 'xtreamUsername': null, 'xtreamPassword': null};
  }

  /// Listan får sin inloggning tillbaka när den läses.
  static Map<String, dynamic> fill(Map<String, dynamic> json) {
    final c = _creds;
    if (c == null || json['id'] != c['playlist']) return json;
    return {
      ...json,
      'xtreamUsername': c['username'],
      'xtreamPassword': c['password'],
    };
  }

  /// Efter inloggning: hämta uppgifterna och lägg till listan om den saknas.
  static Future<void> ensure(
      PlaylistManager manager, StorageService storage) async {
    if (_busy || !GmAuth.signedIn) return;
    _busy = true;
    try {
      var c = _creds;
      if (c == null) {
        final res = await http
            .get(Uri.parse('${await GmHub.base()}/enhet/xtream'))
            .timeout(const Duration(seconds: 10));
        if (!GmAuth.check(res) || res.statusCode != 200) return;
        final j = jsonDecode(utf8.decode(res.bodyBytes)) as Map;
        final user = j['username'] as String?;
        final pass = j['password'] as String?;
        final server = j['server'] as String?;
        if (user == null || pass == null || server == null) return;
        c = {'server': server, 'username': user, 'password': pass};
      }
      final all = storage.getPlaylists();
      if (c['playlist'] != null && all.any((p) => p.id == c!['playlist'])) {
        _creds = c;
        return;
      }
      // En lista som redan är inlagd för hand med samma inloggning tas över.
      final mine = all
          .where(
              (p) => p.mode == 'xtream' && p.xtreamUsername == c!['username'])
          .firstOrNull;
      if (mine != null) {
        _creds = {...c, 'playlist': mine.id};
        await _save();
        await storage.setPlaylists(all); // sparas om utan inloggning
        return;
      }
      _creds = {...c, 'playlist': _newId};
      await _save();
      await manager.addPlaylist(PlaylistProfile(
        id: _newId,
        name: GmAuth.list.isEmpty ? 'Golden Monkey TV' : GmAuth.list,
        mode: 'xtream',
        xtreamServer: c['server'],
        xtreamUsername: c['username'],
        xtreamPassword: c['password'],
        sortOrder: all.length,
        createdAt: DateTime.now(),
      ));
      await manager.loadPlaylist(_newId);
    } catch (e) {
      debugPrint('GM: listan gick inte att lägga till (${e.runtimeType})');
    } finally {
      _busy = false;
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
