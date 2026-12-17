// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: ljud- och undertextspår. Profilens standardspråk (sparas i
// hubben), valet av spår vid start och märkena om vad som faktiskt spelas.
// Bara räkning här, inga anrop: spelaren (gm_vod_player.dart) gör jobbet.
import 'package:flutter/material.dart';

import '../l10n/gm/gm_l10n.dart';
import '../services/subtitle_tracks.dart';
import '../widgets/data_pool_card.dart';
import 'gm_ui.dart';
import 'gm_vod.dart';

const _langNames = {
  ...{'sv', 'en', 'no', 'da', 'fi', 'de', 'fr', 'es'},
  ...{'it', 'nl', 'pl', 'pt', 'ja', 'ko', 'is'},
};

const _lang3 = {
  'swe': 'sv',
  'eng': 'en',
  'nor': 'no',
  'nob': 'no',
  'nno': 'no',
  'nb': 'no',
  'nn': 'no',
  'dan': 'da',
  'fin': 'fi',
  'ger': 'de',
  'deu': 'de',
  'fre': 'fr',
  'fra': 'fr',
  'spa': 'es',
  'ita': 'it',
  'dut': 'nl',
  'nld': 'nl',
  'pol': 'pl',
  'por': 'pt',
  'jpn': 'ja',
  'kor': 'ko',
  'ice': 'is',
  'isl': 'is',
};

/// "swe", "sv-SE" och "SV" blir "sv"; okänt språk blir ''.
String gmLangCode(String? code) {
  final c = (code ?? '').toLowerCase().split(RegExp('[-_]')).first;
  if (const {'', 'und', 'mis', 'mul', 'zxx', 'qaa'}.contains(c)) return '';
  return _lang3[c] ?? c;
}

String gmLangName(String? code) {
  final c = gmLangCode(code);
  return c.isEmpty
      ? gt('lang.unknown')
      : _langNames.contains(c)
          ? gt('lang.$c')
          : c.toUpperCase();
}

/// Profilens språk: menyerna ([ui]) och standard för ljud och undertext.
/// '' = filens standard.
class GmLang {
  const GmLang(
      {this.ui = 'sv',
      this.audio = 'sv',
      this.audio2 = 'en',
      this.sub = 'off',
      this.sub2 = 'en'});

  /// Det som gäller tills man väljer något annat: ljud och text på [ui].
  /// Samma tabell finns i hubben (vodspar.py).
  factory GmLang.forLanguage(String ui) => switch (ui) {
        'en' => const GmLang(ui: 'en', audio: 'en', audio2: '', sub2: ''),
        'es' => const GmLang(ui: 'es', audio: 'es'),
        _ => const GmLang(),
      };

  /// Menyernas språk: sv, en eller es.
  final String ui;
  final String audio;
  final String audio2;

  /// off, sv, en, es eller auto ([ui] när ljudet är på ett annat språk).
  final String sub;
  final String sub2;

  factory GmLang.fromJson(Object? j) {
    final m = j is Map ? j : const {};
    String v(String k, String d) => m[k] is String ? m[k] as String : d;
    final d = GmLang.forLanguage(gmLanguageOr(m['ui']));
    return GmLang(
        ui: d.ui,
        audio: v('audio', d.audio),
        audio2: v('audio2', d.audio2),
        sub: v('sub', d.sub),
        sub2: v('sub2', d.sub2));
  }

  Map<String, String> toJson() =>
      {'ui': ui, 'audio': audio, 'audio2': audio2, 'sub': sub, 'sub2': sub2};

  /// Det som skickas till hubben: bara egna val, för ett fält som sparas
  /// slutar följa språket. [before] är det som gällde, null = ny profil.
  Map<String, String> toSave(GmLang? before) {
    final all = toJson();
    if (before != null && before.ui != ui) return all;
    final was = (before ?? GmLang.forLanguage(ui)).toJson();
    return {
      'ui': ui,
      for (final e in all.entries)
        if (e.value != was[e.key]) e.key: e.value
    };
  }

  /// Raderna i inställningen: (fält, värdena i ordning).
  static const rows = [
    ('ui', gmLanguages),
    ('audio', ['sv', 'en', 'es', '']),
    ('audio2', ['sv', 'en', 'es', '']),
    ('sub', ['off', 'sv', 'en', 'es', 'auto']),
    ('sub2', ['sv', 'en', 'es', '']),
  ];

  /// Nästa värde i raden [i] ([step] 1 eller -1).
  GmLang cycle(int i, int step) {
    final (key, values) = rows[i];
    final at = values.indexOf(toJson()[key]!);
    final to = values[(at + step) % values.length];
    if (key != 'ui') return GmLang.fromJson({...toJson(), key: to});
    // Ljud och text följer med språket, utom det man själv har valt.
    final before = GmLang.forLanguage(ui).toJson();
    return GmLang.fromJson({
      'ui': to,
      for (final e in toJson().entries)
        if (e.key != 'ui' && e.value != before[e.key]) e.key: e.value
    });
  }

  String label(int i) {
    final key = rows[i].$1;
    final value = toJson()[key]!;
    return switch ((key, value)) {
      // Språkets eget namn, så att man hittar tillbaka.
      ('ui', _) => const {
          'sv': 'Svenska',
          'en': 'English',
          'es': 'Español'
        }[value]!,
      (_, 'off') => gt('lang.off'),
      (_, 'auto') => gt('lang.auto.$ui'),
      ('sub2', '') => gt('lang.none'),
      (_, '') => gt('lang.file'),
      _ => gt('lang.$value'),
    };
  }
}

/// Ett spår, bara det som valet behöver.
typedef GmTrackInfo = ({String lang, bool forced, bool isDefault});

/// Index för ljudspåret som ska väljas, eller -1 (filens standard).
/// [remembered] = språket man bytt till för hand i serien.
int gmPickAudio(List<String> langs, GmLang want, {String? remembered}) {
  for (final w in [
    if (remembered != null) remembered,
    want.audio,
    // "Filens standard" i första hand: andra hand spelar ingen roll.
    if (want.audio.isNotEmpty) want.audio2,
  ]) {
    if (w.isEmpty) return -1;
    final i = langs.indexWhere((l) => gmLangCode(l) == w);
    if (i >= 0) return i;
  }
  return -1;
}

/// Index för undertexten som ska visas, eller -1 (av). [audio] = språket
/// på ljudet som spelas.
int gmPickSub(List<GmTrackInfo> subs, GmLang want, String audio,
    {String? remembered}) {
  final own = gmLangCode(audio) == want.ui;
  int find(String lang, {bool onlyForced = false}) {
    // Ljud på profilens språk: den tvingade (skyltar, främmande repliker) först.
    for (final forced in own ? [true, false] : [false, true]) {
      if (onlyForced && !forced) continue;
      final i = subs
          .indexWhere((s) => gmLangCode(s.lang) == lang && s.forced == forced);
      if (i >= 0) return i;
    }
    return -1;
  }

  if (remembered == 'off') return -1;
  if (remembered != null) {
    final i = find(remembered);
    if (i >= 0) return i;
  }
  switch (want.sub) {
    case 'off':
      return -1;
    case 'auto' when own:
      return find(want.ui, onlyForced: true);
  }
  for (final w in [want.sub == 'auto' ? want.ui : want.sub, want.sub2]) {
    if (w.isEmpty) continue;
    final i = find(w);
    if (i >= 0) return i;
  }
  return subs.indexWhere((s) => s.isDefault);
}

/// Språken att be hubben om, i profilens ordning: de som går före det bästa
/// spåret i filen. Tomt när texten är av eller finns i filen. En tvingad text
/// (bara skyltar) räcker bara när ljudet är på profilens språk.
List<String> gmMissingSubs(List<GmTrackInfo> subs, GmLang want, String audio,
    {String? remembered}) {
  final own = gmLangCode(audio) == want.ui;
  if (remembered == 'off') return const [];
  final order = [
    if (remembered != null) remembered,
    if (want.sub != 'off' && !(want.sub == 'auto' && own)) ...[
      want.sub == 'auto' ? want.ui : want.sub,
      want.sub2,
    ],
  ];
  final out = <String>{};
  for (final l in order) {
    if (subs.any((s) => gmLangCode(s.lang) == l && (own || !s.forced))) break;
    if (gmLanguages.contains(l)) out.add(l);
  }
  return out.toList();
}

/// En text som hubben hämtat ligger sist bland filens spår, med en egen grupp
/// som spelaren aldrig använder.
const _fetchedGroup = -100;

SubtitleTrack gmFetchedSub(String lang) =>
    SubtitleTrack(group: _fetchedGroup, track: 0, language: lang);

bool gmIsFetched(SubtitleTrack t) => t.group == _fetchedGroup;

/// Spårets namn i menyn och märkena: "Svenska", "Svenska (hämtad)".
String gmSubName(SubtitleTrack t, {bool long = false}) => [
      gmIsFetched(t)
          ? gt('player.fetched', {'lang': gmLangName(t.language)})
          : gmLangName(t.language),
      if (t.forced) gt('player.forced'),
      if (long && (t.label ?? '').isNotEmpty && t.label!.length < 40) t.label!,
      if (long && t.image) gt('player.image'),
    ].join(' · ');

// ---------- Förvald version ----------

/// Versionerna som boxen kan spela, den som ska förväljas först, och varför:
///   1. profilens språk: ljudet i första eller andra hand, sedan undertexten
///      om profilen vill ha text
///   2. 4K, sedan 1080p, sedan resten
///   3. bästa ljudet som når tv:n ([GmVodCaps.sound])
///   4. snabbast start: färre undertextspår (indexet läses före bilden), sedan
///      lägre bithastighet
/// En version som hubben inte läst kan inte bedömas på språk och ljud och
/// hamnar efter de lästa. Vid helt lika gäller hubbens ordning.
List<({Map<String, dynamic> version, String why})> gmRankVersions(
    List<Map<String, dynamic>> versions, GmVodCaps caps, GmLang want) {
  final out = <({Map<String, dynamic> version, List<int> key, String why})>[];
  for (final v in versions) {
    if (!caps.plays(v)) continue;
    int n(Object? x) => (x as num?)?.toInt() ?? 0;
    final audios = [for (final a in v['audios'] as List? ?? const []) a as Map];
    final subs = [for (final s in v['subs'] as List? ?? const []) s as Map];
    final video = v['video'] as Map?;
    // Samma spår som spelaren väljer vid start.
    final i = gmPickAudio([for (final a in audios) '${a['lang'] ?? ''}'], want);
    final track = i >= 0
        ? audios[i]
        : audios.where((a) => a['default'] == true).firstOrNull ??
            audios.firstOrNull;
    final lang = gmLangCode(track?['lang'] as String?);
    final audio = want.audio.isEmpty || lang == want.audio
        ? 3
        : want.audio2.isEmpty || lang == want.audio2
            ? 2
            : lang.isEmpty
                ? 1
                : 0;
    var text = 2;
    if (want.sub != 'off' && !(want.sub == 'auto' && lang == want.ui)) {
      final has = {for (final s in subs) gmLangCode(s['lang'] as String?)};
      text = has.contains(want.sub == 'auto' ? want.ui : want.sub)
          ? 2
          : want.sub2.isNotEmpty && has.contains(want.sub2)
              ? 1
              : 0;
    }
    final q = '${v['quality'] ?? ''}';
    final res = video == null
        ? (q.startsWith('4K') || q == '8K' ? '4K' : '1080p')
        : gmResolution(n(video['width']), n(video['height']));
    final s = caps.sound('${track?['codec'] ?? ''}', n(track?['channels']),
        track?['atmos'] == true);
    out.add((
      version: v,
      key: [
        video == null ? 0 : 1,
        audio,
        text,
        res == '4K' || res == '8K' ? 2 : (res == '1080p' ? 1 : 0),
        s.channels * 2 + (s.atmos ? 1 : 0),
        -subs.length,
        -n(v['kbps']),
      ],
      why: video == null
          ? '$res, inte läst'
          : '$res, ljud ${lang.isEmpty ? '?' : lang} '
              '${s.atmos ? 'Atmos' : gmChannels(s.channels)} ut, text '
              '${const ['saknas', 'andra hand', 'ok'][text]}, '
              '${subs.length} textspår, ${n(v['kbps'])} kbit/s'
    ));
  }
  final order = [for (var i = 0; i < out.length; i++) i]..sort((a, b) {
      for (var k = 0; k < out[a].key.length; k++) {
        final d = out[b].key[k] - out[a].key[k];
        if (d != 0) return d;
      }
      return a - b;
    });
  return [for (final i in order) (version: out[i].version, why: out[i].why)];
}

// ---------- Märken ----------

/// Upplösning efter bredden: en film i 2,40:1 är 3840×1600 men ändå 4K.
String gmResolution(int width, int height) {
  if (width <= 0 && height <= 0) return '';
  if (width > 4100 || height > 2200) return '8K';
  if (width > 2600 || height > 1500) return '4K';
  if (width > 1300 || height > 800) return '1080p';
  if (width > 1000 || height > 600) return '720p';
  return 'SD';
}

String gmVideoCodec(String? mime) {
  final m = (mime ?? '').toLowerCase();
  if (m.contains('hevc') || m.contains('h265') || m.contains('dolby-vision')) {
    return 'HEVC';
  }
  if (m.contains('av01') || m.contains('av1')) return 'AV1';
  if (m.contains('avc') || m.contains('h264')) return 'H.264';
  if (m.contains('mpeg2')) return 'MPEG-2';
  return m.isEmpty ? '' : m.split('/').last.toUpperCase();
}

String gmAudioCodec(String? codec) {
  final c = (codec ?? '').toLowerCase();
  if (c.contains('eac3') || c.startsWith('ec-3') || c.startsWith('ec+3')) {
    return 'E-AC3';
  }
  if (c.contains('ac3') || c.startsWith('ac-3')) return 'AC3';
  if (c.contains('truehd')) return 'TrueHD';
  if (c.contains('dts') || c == 'dca') return 'DTS';
  if (c.contains('mp4a') || c.contains('aac')) return 'AAC';
  if (c.contains('opus')) return 'Opus';
  if (c.contains('flac')) return 'FLAC';
  if (c.contains('mpeg') || c.startsWith('mp')) return 'MP2';
  return c.isEmpty ? '' : c.split('/').last.toUpperCase();
}

String gmChannels(int? n) => switch (n ?? 0) {
      0 => '',
      1 => 'Mono',
      2 => 'Stereo',
      6 => '5.1',
      8 => '7.1',
      final n => gt('info.channels', {'n': n})
    };

String gmRate(num kbps) => kbps >= 1000
    ? '${gmDecimal(kbps / 1000, 1)} Mbit/s'
    : '${kbps.round()} kbit/s';

String gmSize(num bytes) => '${gmDecimal(bytes / 1e9, 1)} GB';

String _hdrName(String k) => switch (k) {
      'dolby_vision' || 'dv' => 'Dolby Vision',
      'hdr10' => 'HDR10',
      'hlg' => 'HLG',
      _ => 'SDR'
    };

/// HDR-märket: det som visas, med en not när filen har mer än boxen eller
/// tv:n klarar ("DV → SDR"). [dvBase] = grundlagret i en Dolby Vision-fil.
String gmHdr(String kind, GmVodCaps caps, {String dvBase = ''}) {
  final name = _hdrName(kind);
  if (name == 'SDR' || !caps.known) return name;
  bool shows(String k) => switch (k) {
        'Dolby Vision' => caps.dolbyVision && caps.displayDv,
        'HDR10' => caps.hdr10,
        _ => caps.hlg
      };
  if (shows(name)) return name;
  if (name == 'Dolby Vision') {
    final base = _hdrName(dvBase);
    return base != 'SDR' && shows(base) ? 'DV → $base' : 'DV → SDR';
  }
  return '$name → SDR';
}

/// Märkena för det som spelas, ur spelarens egna uppgifter ([stats] =
/// vespertv/stats). [service] = tjänsten eller källan.
List<String> gmPlayingBadges(Map<Object?, Object?> stats, GmVodCaps caps,
    {String? audioLang, String? audioCodec, String? sub, String service = ''}) {
  int n(String k) => (stats[k] as num?)?.toInt() ?? 0;
  String s(String k) => stats[k] as String? ?? '';
  final file = gmResolution(n('width'), n('height'));
  final shown = caps.known && caps.displayWidth > 0
      ? gmResolution(caps.displayWidth, 0)
      : file;
  const order = ['SD', '720p', '1080p', '4K', '8K'];
  final res = order.contains(shown) &&
          order.indexOf(file) > order.indexOf(shown) &&
          order.indexOf(shown) >= 2
      ? '$file → $shown'
      : file;
  final codec = audioCodec ?? s('audioCodecs');
  final name = gmAudioCodec(codec.isNotEmpty && gmAudioCodec(codec) != 'MP2'
      ? codec
      : s('audioMime'));
  return [
    res,
    if (file.isNotEmpty) gmHdr(s('hdr'), caps, dvBase: s('dvBase')),
    gmVideoCodec(s('mime')),
    gmSoundOut(stats, caps, audioCodec: audioCodec),
    name,
    if (gmLangCode(audioLang).isNotEmpty)
      gt('player.audioIs', {'lang': gmLangName(audioLang)}),
    if (sub != null) gt('info.textIs', {'lang': sub}),
    service,
  ].where((x) => x.isNotEmpty).toList();
}

/// Ljudet i filen och vad som faktiskt går ut, och vart:
/// "5.1 → stereo, Bluetooth". [stats] 'route' = [GmVod.route].
String gmSoundOut(Map<Object?, Object?> stats, GmVodCaps caps,
    {String? audioCodec}) {
  int n(String k) => (stats[k] as num?)?.toInt() ?? 0;
  final atmos =
      DataPoolCard.isAtmos(audioCodec ?? stats['audioCodecs'] as String?) ||
          DataPoolCard.isAtmos(stats['audioMime'] as String?);
  final route = stats['route'] as String? ?? '';
  final bt = route == 'Bluetooth';
  final raw = stats['outPcm'] == false && !bt;
  final file = n('audioChannels');
  final played = n('outChannels') > 0 ? n('outChannels') : file;
  // Avkodat ljud mixas ner: Bluetooth tar stereo, HDMI det skärmen anger.
  final most = raw
      ? 0
      : bt
          ? 2
          : caps.pcmChannels;
  final out = most > 0 && played > most ? most : played;
  final from = atmos ? 'Atmos' : gmChannels(file);
  // Atmos finns bara kvar när ljudet skickas orört till en förstärkare.
  final kept = atmos ? raw && caps.j['hdmiAtmos'] != false : out >= file;
  final to = gmChannels(out).toLowerCase();
  final sound = kept || to.isEmpty ? from : '$from → $to';
  return [sound, if (sound.isNotEmpty) route]
      .where((x) => x.isNotEmpty)
      .join(', ');
}

/// Tv-bannerns enda märke: "FHD · Stereo · BT".
String gmShortBadge(
        String quality, Map<Object?, Object?> stats, GmVodCaps caps) =>
    [
      quality,
      ...gmSoundOut(stats, caps).replaceAll('Bluetooth', 'BT').split(', ')
    ].where((x) => x.isNotEmpty).join(' · ');

/// "5.1" eller "5.1 → stereo", för en fil som inte startats.
String _versionSound(Map<Object?, Object?> audio, GmVodCaps caps) {
  final ch = (audio['channels'] as num?)?.toInt() ?? 0;
  final atmos = audio['atmos'] == true;
  final from = atmos ? 'Atmos' : gmChannels(ch);
  if (caps.pcmChannels == 0 || ch == 0) return from;
  final out = caps.sound('${audio['codec']}', ch, atmos);
  return (atmos ? out.atmos : out.channels >= ch)
      ? from
      : '$from → ${gmChannels(out.channels).toLowerCase()}';
}

/// Märkena för en version innan den startas, ur filhuvudet som hubben läst.
List<String> gmVersionBadges(Map<String, dynamic> v, GmVodCaps caps) {
  final video = v['video'];
  final audio = v['audio'];
  if (video is! Map) return const [];
  int n(Object? x) => (x as num?)?.toInt() ?? 0;
  final audios = [for (final a in v['audios'] as List? ?? const []) a as Map];
  final subs = [for (final a in v['subs'] as List? ?? const []) a as Map];
  Set<String> langs(List<Map> l) =>
      {for (final x in l) gmLangCode(x['lang'] as String?)}..remove('');
  // Profilens språk och engelska nämns, resten räknas.
  String list(Set<String> s) {
    final named = [
      for (final l in {gmLanguage, 'en'})
        if (s.contains(l)) gmLangName(l)
    ];
    final rest = s.length - named.length;
    if (named.isEmpty && rest == 1) return gmLangName(s.first);
    if (named.isEmpty) return gt('info.languages', {'n': rest});
    return '${named.join(', ')}${rest > 0 ? ' +$rest' : ''}';
  }

  final al = langs(audios), sl = langs(subs);
  return [
    gmResolution(n(video['width']), n(video['height'])),
    gmHdr('${video['hdr'] ?? ''}', caps, dvBase: 'hdr10'),
    gmVideoCodec('${video['codec']}'),
    if (audio is Map)
      '${_versionSound(audio, caps)} ${gmAudioCodec('${audio['codec']}')}'
          .trim(),
    if (al.isNotEmpty) gt('player.audioIs', {'lang': list(al)}),
    subs.isEmpty
        ? gt('info.noText')
        : gt('info.textIs', {
            'lang':
                sl.isEmpty ? gt('info.tracks', {'n': subs.length}) : list(sl)
          }),
    if (v['kbps'] is num) gmRate(v['kbps'] as num),
    if (v['size'] is num) gmSize(v['size'] as num),
  ].where((x) => x.isNotEmpty).toList();
}

/// Raden med märken i överläggen.
class GmBadges extends StatelessWidget {
  const GmBadges(this.items, {super.key, this.size = 17, this.ink = false});
  final List<String> items;
  final double size;

  /// Mörk text, på en gul (markerad) rad.
  final bool ink;

  @override
  Widget build(BuildContext context) =>
      Wrap(spacing: 8, runSpacing: 8, children: [
        for (final t in items)
          GmTag(t,
              size: size,
              color: ink ? const Color(0x26000000) : gmChip,
              textColor: ink ? gmInk : gmText),
      ]);
}

/// Detaljrutan (knappen Info): rader med rubrik och värde.
class GmInfoPanel extends StatelessWidget {
  const GmInfoPanel(this.rows, {super.key});
  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) => Container(
        width: 720,
        padding: const EdgeInsets.fromLTRB(24, 18, 24, 20),
        decoration: BoxDecoration(
          color: gmPanel,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: gmChipSolid, width: 2),
        ),
        child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(gt('info.title'),
                  style: gmStyle(24, weight: FontWeight.w600, color: gmMuted)),
              const SizedBox(height: 6),
              for (final (k, v) in rows)
                if (v.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                              width: 190,
                              child:
                                  Text(k, style: gmStyle(21, color: gmMuted))),
                          Expanded(
                              child: Text(v,
                                  style: gmStyle(21, weight: FontWeight.w600))),
                        ]),
                  ),
            ]),
      );
}

/// Mäter hämtningen mellan två avläsningar av spelarens räknare.
class GmRateMeter {
  num? _bytes;
  num? _ms;

  /// kbit/s sedan förra avläsningen, eller null.
  double? add(Map<Object?, Object?> stats) {
    final b = stats['bytes'] as num?, t = stats['nowMs'] as num?;
    final b0 = _bytes, t0 = _ms;
    _bytes = b;
    _ms = t;
    if (b == null || t == null || b0 == null || t0 == null) return null;
    if (t <= t0 || b < b0) return null;
    return (b - b0) * 8 / (t - t0);
  }
}

/// Raderna som är lika för film och live: ström, buffert och bildrutor.
List<(String, String)> gmInfoRows(
    Map<Object?, Object?> stats, double? kbps, GmVodCaps caps) {
  num n(String k) => stats[k] as num? ?? 0;
  final fps = n('frameRate') > 0 ? n('frameRate') : n('ptsFps');
  return [
    (
      gt('info.picture'),
      [
        if (n('width') > 0) '${n('width')}×${n('height')}',
        if (fps > 0)
          gt('info.fps', {'n': gmDecimal(fps, fps % 1 < .01 ? 0 : 2)}),
        gmVideoCodec(stats['mime'] as String?),
        if (n('width') > 0)
          gmHdr(stats['hdr'] as String? ?? '', caps,
              dvBase: stats['dvBase'] as String? ?? ''),
      ].where((x) => x.isNotEmpty).join(' · ')
    ),
    (
      gt('info.download'),
      kbps == null
          ? '…'
          : kbps < 50
              ? gt('info.bufferFull')
              : gmRate(kbps)
    ),
    if (gmSoundOut(stats, caps) case final out when out.isNotEmpty)
      (gt('info.soundOut'), out),
    (gt('info.buffer'), '${(n('bufferedMs') / 1000).round()} s'),
    (
      gt('info.dropped'),
      gt('info.of', {
        'n': n('dropped').toInt(),
        'total': (n('rendered') + n('dropped')).toInt()
      })
    ),
    if (n('rebuffers') > 0)
      (
        gt('info.stalls'),
        gt('info.stallsValue',
            {'n': n('rebuffers'), 's': (n('rebufferMs') / 1000).round()})
      ),
  ];
}

/// "Slutar 22:35" för det som har [left] kvar från och med nu.
String gmEnds(Duration left, {DateTime? now}) =>
    gmClock((now ?? DateTime.now()).add(left));
