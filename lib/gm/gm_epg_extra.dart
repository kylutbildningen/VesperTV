// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: programbild, kategori, säsong/avsnitt och undertitel ur XMLTV.
//
// Vespers guide sparar bara titel och beskrivning. För att slippa ändra
// databasens rader (EpgRow används på många ställen) packas det extra in sist
// i beskrivningen, efter ett skiljetecken som aldrig finns i vanlig text:
//
//   beskrivning \u001F bild \u001F kategori|kategori \u001F avsnitt \u001F undertitel
//
// `_toProgram` i epg_service.dart packar upp det igen, så resten av appen ser
// en vanlig beskrivning och GM-skärmarna läser [EpgProgram.extra].

/// Skiljetecken mellan beskrivningen och de extra fälten (ASCII Unit Separator).
const String kEpgExtraSep = '\u001F';

/// Det extra som hubbens guide har om ett program.
class EpgExtra {
  const EpgExtra({
    this.image,
    this.categories = const [],
    this.episodeRaw,
    this.subtitle,
  });

  /// Programbildens adress.
  final String? image;

  /// Kategorier som guiden anger dem (t.ex. "News", "Sports", "Barn").
  final List<String> categories;

  /// `system:värde` ur `<episode-num>`, t.ex. `onscreen:S2 E5` eller
  /// `xmltv_ns:1.4.`.
  final String? episodeRaw;

  final String? subtitle;

  bool get isEmpty =>
      image == null &&
      categories.isEmpty &&
      episodeRaw == null &&
      subtitle == null;

  /// (säsong, avsnitt), ettbaserat; null där guiden inte anger det.
  (int?, int?) get seasonEpisode {
    final raw = episodeRaw;
    if (raw == null) return (null, null);
    final i = raw.indexOf(':');
    final system = i < 0 ? '' : raw.substring(0, i);
    final value = i < 0 ? raw : raw.substring(i + 1);
    if (system == 'xmltv_ns') {
      // "säsong.avsnitt.del", nollbaserat, ev. "3/12" för avsnitt av totalt.
      final parts = value.split('.');
      int? n(int at) {
        if (parts.length <= at) return null;
        final v = int.tryParse(parts[at].split('/').first.trim());
        return v == null ? null : v + 1;
      }

      return (n(0), n(1));
    }
    final s = RegExp(r'(?:S|Säsong|Season)\s*\.?\s*(\d+)', caseSensitive: false)
        .firstMatch(value);
    final e = RegExp(r'(?:E|Ep|Avsnitt|Episode|Del)\s*\.?\s*(\d+)',
            caseSensitive: false)
        .firstMatch(value);
    return (
      s == null ? null : int.tryParse(s.group(1)!),
      e == null ? null : int.tryParse(e.group(1)!)
    );
  }

  /// Designens sju kategorier (Sport, Nyheter, Film, Serier, Barn,
  /// Dokumentär, Underhållning), eller null när guiden inte säger något.
  ///
  /// Guiden anger ofta flera ("Series", "Children", "Animated"): den mest
  /// talande vinner, i ordningen [gmCategoryRank]. "Series" ensam blir Serier.
  String? get gmCategory {
    String? best;
    var bestRank = gmCategoryRank.length;
    for (final c in categories) {
      final hit = gmCategoryOf(c);
      if (hit == null) continue;
      final rank = gmCategoryRank.indexOf(hit);
      if (rank < bestRank) {
        best = hit;
        bestRank = rank;
      }
    }
    return best;
  }
}

/// Vilken kategori som vinner när ett program har flera.
const gmCategoryRank = [
  'Sport',
  'Barn',
  'Nyheter',
  'Film',
  'Dokumentär',
  'Underhållning',
  'Serier',
];

/// En kategori ur guiden (svenska eller engelska) som en av designens sju.
String? gmCategoryOf(String raw) {
  final c = raw.toLowerCase();
  bool has(List<String> words) => words.any(c.contains);
  if (has([
    'sport',
    'fotboll',
    'football',
    'soccer',
    'hockey',
    'golf',
    'tennis',
    'motor',
    'handboll',
    'handball',
    'basket',
    'racing',
    'boxing',
    'boxning',
    'skiing',
    'skid',
    'biathlon',
    'cycling',
    'horse',
    'luge',
    'fencing',
    'athletics',
    'friidrott',
    'rugby',
    'darts',
    'snooker'
  ])) {
    return 'Sport';
  }
  if (has(['child', 'kids', 'barn'])) return 'Barn';
  if (has([
    'news',
    'nyhet',
    'väder',
    'weather',
    'current affairs',
    'aktualitet',
    'financ',
    'politic'
  ])) {
    return 'Nyheter';
  }
  if (has(['movie', 'film', 'feature'])) return 'Film';
  if (has([
    'docu',
    'dokument',
    'nature',
    'natur',
    'history',
    'histori',
    'science',
    'vetenskap',
    'fakta',
    'educat',
    'travel',
    'resor',
    'animals',
    'djur'
  ])) {
    return 'Dokumentär';
  }
  if (has([
    'entertain',
    'underhåll',
    'reality',
    'game',
    'quiz',
    'frågesport',
    'talk',
    'music',
    'musik',
    'lifestyle',
    'livsstil',
    'cook',
    'mat',
    'show',
    'nöje',
    'variety',
    'special',
    'opera',
    'interview',
    'how-to',
    'arts',
    'home',
    'fashion'
  ])) {
    return 'Underhållning';
  }
  if (has([
    'series',
    'serie',
    'drama',
    'sitcom',
    'comedy',
    'komedi',
    'crime',
    'kriminal',
    'thriller',
    'soap',
    'såpa',
    'action',
    'sci-fi',
    'fantasy',
    'animat',
    'adventure',
    'mystery',
    'western',
    'romance',
    'horror'
  ])) {
    return 'Serier';
  }
  return null;
}

String _clean(String s) => s.replaceAll(kEpgExtraSep, ' ').trim();

/// Beskrivningen med de extra fälten sist; oförändrad när inget extra finns.
String? packEpgExtra(
  String? description, {
  String? image,
  List<String> categories = const [],
  String? episodeRaw,
  String? subtitle,
}) {
  final img = image == null ? '' : _clean(image);
  final cats = categories.map(_clean).where((c) => c.isNotEmpty).take(4);
  final ep = episodeRaw == null ? '' : _clean(episodeRaw);
  final sub = subtitle == null ? '' : _clean(subtitle);
  if (img.isEmpty && cats.isEmpty && ep.isEmpty && sub.isEmpty) {
    return description;
  }
  return [
    description == null ? '' : _clean(description),
    img,
    cats.join('|'),
    ep,
    sub
  ].join(kEpgExtraSep);
}

/// Delar en sparad beskrivning i (beskrivning, extra). Tål avkortad text
/// (sportutsnittet sparar bara de första 300 tecknen).
(String?, EpgExtra?) unpackEpgExtra(String? stored) {
  if (stored == null) return (null, null);
  final at = stored.indexOf(kEpgExtraSep);
  if (at < 0) return (stored, null);
  final parts = stored.split(kEpgExtraSep);
  String? field(int i) =>
      parts.length > i && parts[i].isNotEmpty ? parts[i] : null;
  final image = field(1);
  final extra = EpgExtra(
    image: image != null && image.startsWith('http') ? image : null,
    categories: field(2)?.split('|') ?? const [],
    episodeRaw: field(3),
    subtitle: field(4),
  );
  return (field(0), extra.isEmpty ? null : extra);
}
