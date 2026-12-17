// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: programbild, kategori, säsong/avsnitt och undertitel ur XMLTV.
//
// Vespers guide sparar bara titel och beskrivning. För att slippa ändra
// databasens rader (EpgRow används på många ställen) packas det extra in sist
// i beskrivningen, efter ett skiljetecken som aldrig finns i vanlig text:
//
//   beskrivning \u001F bild \u001F kategori|kategori \u001F avsnitt \u001F undertitel \u001F år
//
// Året står bara med när guiden har det.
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
    this.year,
  });

  /// Programbildens adress.
  final String? image;

  /// Kategorier som guiden anger dem (t.ex. "News", "Sports", "Barn").
  final List<String> categories;

  /// `system:värde` ur `<episode-num>`, t.ex. `onscreen:S2 E5` eller
  /// `xmltv_ns:1.4.`.
  final String? episodeRaw;

  final String? subtitle;

  /// Produktionsår.
  final int? year;

  bool get isEmpty =>
      image == null &&
      categories.isEmpty &&
      episodeRaw == null &&
      subtitle == null &&
      year == null;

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

  /// Typ av program: Sport, Film eller Serie; null när guiden inte säger det.
  String? get kind {
    final c = [for (final x in categories) x.toLowerCase()];
    if (c.any((x) => gmCategoryOf(x) == 'Sport')) return 'Sport';
    if (c.any((x) => x == 'movie' || x == 'film' || x == 'movies')) {
      return 'Film';
    }
    return c.any((x) => x == 'series' || x == 'serie') ? 'Serie' : null;
  }

  /// Den mest talande genren på svenska, annan än [kind].
  String? get genre {
    String? broad;
    for (final c in categories) {
      final g = _genres[c.trim().toLowerCase()];
      if (g != null && g != kind) return g;
      broad ??= gmCategoryOf(c);
    }
    if (broad == 'Serier' || broad == kind) return null;
    return broad;
  }
}

/// Guidens genrer på svenska. De breda (Kids, Entertainment, Special) står
/// inte här: de används bara när inget mer talande finns.
const _genres = {
  'soccer': 'Fotboll',
  'football': 'Fotboll',
  'hockey': 'Ishockey',
  'ice hockey': 'Ishockey',
  'handball': 'Handboll',
  'basketball': 'Basket',
  'tennis': 'Tennis',
  'golf': 'Golf',
  'motorsports': 'Motorsport',
  'motor sports': 'Motorsport',
  'auto racing': 'Motorsport',
  'equestrian': 'Ridsport',
  'skiing': 'Skidor',
  'biathlon': 'Skidskytte',
  'boxing': 'Boxning',
  'sports talk': 'Sportprat',
  'news': 'Nyheter',
  'newsmagazine': 'Nyheter',
  'weather': 'Väder',
  'public affairs': 'Samhälle',
  'bus./financial': 'Ekonomi',
  'documentary': 'Dokumentär',
  'nature': 'Natur',
  'animals': 'Djur',
  'history': 'Historia',
  'science': 'Vetenskap',
  'travel': 'Resor',
  'animated': 'Animerat',
  'comedy': 'Komedi',
  'sitcom': 'Komedi',
  'drama': 'Drama',
  'crime': 'Krim',
  'crime drama': 'Krim',
  'mystery': 'Mysterium',
  'thriller': 'Thriller',
  'action': 'Action',
  'adventure': 'Äventyr',
  'fantasy': 'Fantasy',
  'science fiction': 'Science fiction',
  'horror': 'Skräck',
  'romance': 'Romantik',
  'western': 'Western',
  'soap': 'Såpa',
  'reality': 'Reality',
  'talk': 'Pratshow',
  'interview': 'Intervju',
  'game show': 'Frågesport',
  'music': 'Musik',
  'cooking': 'Mat',
  'matlagning': 'Mat',
  'fashion': 'Mode',
  'house/garden': 'Hem och trädgård',
  'how-to': 'Gör det själv',
  'exercise': 'Träning',
  'religious': 'Livsåskådning',
};

final _livePrefix = RegExp(
    r'^\s*(?:live|direkt|direktsänt|direktsändning|en directo|directo|en vivo)'
    r'\s*(?::|\||[-–—](?=\s))\s*',
    caseSensitive: false);

/// Titeln utan "Live:", "LIVE -", "Direkt:" först, och om den hade det.
/// "Live at the Apollo" är en titel och lämnas.
(String, bool) gmSplitLive(String title) {
  final m = _livePrefix.firstMatch(title);
  if (m == null || m.end >= title.length) return (title, false);
  return (title.substring(m.end), true);
}

final _offAir = RegExp(
    r'^\s*(?:sändningsuppehåll|programuppehåll|uppehåll|ingen sändning|'
    r'inget program|sändningen är slut|sin emisión|sin programación|'
    r'fin de emisión|cierre(?: de emisión)?|no programmes?|off air)\s*[.!]?\s*$',
    caseSensitive: false);

/// Guidens platshållare när kanalen inte sänder något.
bool gmIsOffAir(String title) => _offAir.hasMatch(title);

/// Bilderna till heron i den ordning de ska provas: bred och utan text först.
///
/// Guidens bilder från Gracenote har oftast titeln inbränd
/// (p123_b_h10_ab.jpg); samma program har nästan alltid en bild utan text
/// (p123_i_h9_aa.jpg). En källa med bara smala affischer ger ingen bild.
List<String> gmHeroImages(String? image) {
  if (image == null || image.contains('emisiondof6.com')) return const [];
  final m =
      RegExp(r'^(https?://[a-z]+\.tmsimg\.com/assets/p\d+)_([a-z]+)_h\d+_')
          .firstMatch(image);
  if (m == null || m[2] == 'i') return [image];
  return [
    // Den första finns för 94 % av programmen, alla tre täcker 98 %.
    for (final v in const ['h9_aa', 'h9_ab', 'h11_aa'])
      '${m[1]}_i_$v.jpg?w=1440&h=1080',
    image
  ];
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
  String? date,
}) {
  final img = image == null ? '' : _clean(image);
  final cats = categories.map(_clean).where((c) => c.isNotEmpty).take(4);
  final ep = episodeRaw == null ? '' : _clean(episodeRaw);
  final sub = subtitle == null ? '' : _clean(subtitle);
  final year = RegExp(r'^\s*((?:19|20)\d\d)').firstMatch(date ?? '')?[1];
  if (img.isEmpty &&
      cats.isEmpty &&
      ep.isEmpty &&
      sub.isEmpty &&
      year == null) {
    return description;
  }
  return [
    description == null ? '' : _clean(description),
    img,
    cats.join('|'),
    ep,
    sub,
    if (year != null) year,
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
    year: int.tryParse(field(5) ?? ''),
  );
  return (field(0), extra.isEmpty ? null : extra);
}
