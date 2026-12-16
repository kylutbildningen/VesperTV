// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: ljud- och undertextspår. Profilens standardspråk (sparas i
// hubben), valet av spår vid start och märkena om vad som faktiskt spelas.
// Bara räkning här, inga anrop: spelaren (gm_vod_player.dart) gör jobbet.
import 'package:flutter/material.dart';

import '../widgets/data_pool_card.dart';
import 'gm_ui.dart';
import 'gm_vod.dart';

const _langNames = {
  'sv': 'Svenska',
  'en': 'Engelska',
  'no': 'Norska',
  'da': 'Danska',
  'fi': 'Finska',
  'de': 'Tyska',
  'fr': 'Franska',
  'es': 'Spanska',
  'it': 'Italienska',
  'nl': 'Nederländska',
  'pl': 'Polska',
  'pt': 'Portugisiska',
  'ja': 'Japanska',
  'ko': 'Koreanska',
  'is': 'Isländska',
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
  return c.isEmpty ? 'Okänt språk' : _langNames[c] ?? c.toUpperCase();
}

/// Profilens standardspråk. '' = filens standard.
class GmLang {
  const GmLang(
      {this.audio = 'sv',
      this.audio2 = 'en',
      this.sub = 'off',
      this.sub2 = 'en'});
  final String audio;
  final String audio2;

  /// off, sv, en eller auto (svenska när ljudet inte är svenska).
  final String sub;
  final String sub2;

  factory GmLang.fromJson(Object? j) {
    final m = j is Map ? j : const {};
    String v(String k, String d) => m[k] is String ? m[k] as String : d;
    return GmLang(
        audio: v('audio', 'sv'),
        audio2: v('audio2', 'en'),
        sub: v('sub', 'off'),
        sub2: v('sub2', 'en'));
  }

  Map<String, String> toJson() =>
      {'audio': audio, 'audio2': audio2, 'sub': sub, 'sub2': sub2};

  /// Raderna i inställningen: (fält, rubrik, värde -> text).
  static const rows = [
    ('audio', 'Ljud i första hand', _file),
    ('audio2', 'Ljud i andra hand', _file),
    (
      'sub',
      'Undertext',
      {
        'off': 'Av',
        'sv': 'Svenska',
        'en': 'Engelska',
        'auto': 'Svenska när ljudet inte är svenska',
      }
    ),
    (
      'sub2',
      'Undertext i andra hand',
      {'sv': 'Svenska', 'en': 'Engelska', '': 'Ingen'}
    ),
  ];
  static const _file = {
    'sv': 'Svenska',
    'en': 'Engelska',
    '': 'Filens standard'
  };

  /// Nästa värde i raden [i] ([step] 1 eller -1).
  GmLang cycle(int i, int step) {
    final (key, _, values) = rows[i];
    final keys = values.keys.toList();
    final at = keys.indexOf(toJson()[key]!);
    return GmLang.fromJson({...toJson(), key: keys[(at + step) % keys.length]});
  }

  String label(int i) => rows[i].$3[toJson()[rows[i].$1]] ?? '';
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
  final sv = gmLangCode(audio) == 'sv';
  int find(String lang, {bool onlyForced = false}) {
    // Svenskt ljud: den tvingade (skyltar, främmande repliker) först.
    for (final forced in sv ? [true, false] : [false, true]) {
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
    case 'auto' when sv:
      return find('sv', onlyForced: true);
  }
  for (final w in [want.sub == 'auto' ? 'sv' : want.sub, want.sub2]) {
    if (w.isEmpty) continue;
    final i = find(w);
    if (i >= 0) return i;
  }
  return subs.indexWhere((s) => s.isDefault);
}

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
    if (want.sub != 'off' && !(want.sub == 'auto' && lang == 'sv')) {
      final has = {for (final s in subs) gmLangCode(s['lang'] as String?)};
      text = has.contains(want.sub == 'auto' ? 'sv' : want.sub)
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
      final n => '$n kan.'
    };

String gmRate(num kbps) => kbps >= 1000
    ? '${(kbps / 1000).toStringAsFixed(1).replaceAll('.', ',')} Mbit/s'
    : '${kbps.round()} kbit/s';

String gmSize(num bytes) =>
    '${(bytes / 1e9).toStringAsFixed(1).replaceAll('.', ',')} GB';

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
    if (gmLangCode(audioLang).isNotEmpty) 'Ljud: ${gmLangName(audioLang)}',
    if (sub != null) 'Text: $sub',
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
  // Svenska och engelska nämns, resten räknas.
  String list(Set<String> s) {
    final named = [
      for (final l in ['sv', 'en'])
        if (s.contains(l)) _langNames[l]!
    ];
    final rest = s.length - named.length;
    if (named.isEmpty && rest == 1) return gmLangName(s.first);
    if (named.isEmpty) return '$rest språk';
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
    if (al.isNotEmpty) 'Ljud: ${list(al)}',
    subs.isEmpty
        ? 'Ingen text'
        : 'Text: ${sl.isEmpty ? '${subs.length} spår' : list(sl)}',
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
              Text('Info om det som spelas',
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
      'Bild',
      [
        if (n('width') > 0) '${n('width')}×${n('height')}',
        if (fps > 0)
          '${fps.toStringAsFixed(fps % 1 < .01 ? 0 : 2).replaceAll('.', ',')} b/s',
        gmVideoCodec(stats['mime'] as String?),
        if (n('width') > 0)
          gmHdr(stats['hdr'] as String? ?? '', caps,
              dvBase: stats['dvBase'] as String? ?? ''),
      ].where((x) => x.isNotEmpty).join(' · ')
    ),
    (
      'Hämtar nu',
      kbps == null
          ? '…'
          : kbps < 50
              ? 'bufferten är full'
              : gmRate(kbps)
    ),
    if (gmSoundOut(stats, caps) case final out when out.isNotEmpty)
      ('Ljud ut', out),
    ('Buffert', '${(n('bufferedMs') / 1000).round()} s'),
    (
      'Tappade bildrutor',
      '${n('dropped').toInt()} av ${(n('rendered') + n('dropped')).toInt()}'
    ),
    if (n('rebuffers') > 0)
      (
        'Avbrott',
        '${n('rebuffers')} st, ${(n('rebufferMs') / 1000).round()} s'
      ),
  ];
}

/// "Slutar 22:35" för det som har [left] kvar från och med nu.
String gmEnds(Duration left, {DateTime? now}) =>
    gmClock((now ?? DateTime.now()).add(left));
