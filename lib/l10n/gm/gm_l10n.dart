// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: texterna i GM-skärmarna på profilens språk.
//
//   gt('nav.sok')            en text ur sv.dart, en.dart eller es.dart
//   gtn('account.ends', 3)   ental eller flertal (.one och .other)
//   gtData('Fotboll')        ett ord från hubben eller guiden, vid visning
//   gmDayLabel, gmClock ...  (gm_ui.dart) datum och tider
//
// Språket är appens eget (L10n.code), som profilen sätter när den väljs, så
// att Vespers egna menyer byter samtidigt.
import '../l10n.dart';
import 'en.dart';
import 'es.dart';
import 'sv.dart';

const gmLanguages = ['sv', 'en', 'es'];

const _texts = {'sv': kGmSv, 'en': kGmEn, 'es': kGmEs};
const _data = {'sv': kGmDataSv, 'en': kGmDataEn, 'es': kGmDataEs};

/// Den valda profilens menyspråk (GmProfiles). Det styr alltid GM-skärmarna,
/// vad Vespers egna inställningar och boxens systemspråk än säger. Null
/// innan en profil är vald.
String? gmProfileLanguage;

/// Kontots språk (hubbens `sprak`): gäller när ingen profil är vald och appens
/// eget språk inte finns här. Engelska väljs aldrig av sig självt.
String gmFallbackLanguage = 'sv';

/// Språket som GM-skärmarna visas på: profilens, annars appens eget om det
/// finns här, annars kontots.
String get gmLanguage =>
    gmProfileLanguage ??
    (gmLanguages.contains(L10n.code) ? L10n.code : gmFallbackLanguage);

/// Okänt eller saknat språk blir svenska.
String gmLanguageOr(Object? code) =>
    gmLanguages.contains(code) ? code! as String : 'sv';

String gt(String key, [Map<String, Object?> args = const {}]) {
  final text = _texts[gmLanguage]![key] ?? kGmSv[key];
  assert(text != null, 'GM-texten $key saknas');
  // I ett svep: en titel som själv innehåller {time} lämnas i fred.
  return (text ?? key)
      .replaceAllMapped(RegExp(r'\{(\w+)\}'), (m) => '${args[m[1]] ?? m[0]}');
}

String gtn(String key, int n, [Map<String, Object?> args = const {}]) =>
    gt('$key.${n == 1 ? 'one' : 'other'}', {'n': n, ...args});

final _season = RegExp(r'^(?:Säsong|Season) (\d+)$');
final _episode = RegExp(r'^(?:Avsnitt|Episode) (\d+)$');

/// Ett ord som hubben eller guiden skickar. Okända ord visas som de är.
String gtData(String word) {
  final known = _data[gmLanguage]![word];
  if (known != null) return known;
  if (_season.firstMatch(word) case final m?) {
    return gt('tag.season', {'n': m[1]});
  }
  if (_episode.firstMatch(word) case final m?) {
    return gt('tag.episode', {'n': m[1]});
  }
  return word.contains(' / ')
      ? word.split(' / ').map(gtData).join(' / ')
      : word;
}

/// Hubbens "S2 A5" på profilens språk.
String gmEpisodeLabel(Object? label) => '${label ?? ''}'.replaceFirstMapped(
    RegExp(r'^S(\d+) A(\d+)'),
    (m) => gt('tag.epShort', {'s': m[1], 'e': m[2]}));

/// Texten för profilens språk ur hubbens `{sv, en, es}`, annars [fallback].
String gmPick(Object? texts, String fallback) {
  final t = texts is Map ? texts[gmLanguage] : null;
  return t is String && t.isNotEmpty ? t : fallback;
}

/// Decimaltecken efter språket: 7,4 på svenska och spanska, 7.4 på engelska.
String gmDecimal(num v, int digits) {
  final s = v.toStringAsFixed(digits);
  return gmLanguage == 'en' ? s : s.replaceAll('.', ',');
}

/// "27 min", "2 tim", "1 tim 5 min".
String gmMinutes(int m) => m < 60
    ? gt('time.min', {'m': m})
    : gt(m % 60 == 0 ? 'time.hour' : 'time.hourMin',
        {'h': m ~/ 60, 'm': m % 60});
