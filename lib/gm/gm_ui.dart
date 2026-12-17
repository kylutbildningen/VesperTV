// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: gemensamma byggstenar för GM-skärmarna. Färger, typsnitt och
// mått följer designen (design/vesper-design, ritad i 1920×1080).
//
// Alla GM-skärmar ritas i [GmCanvas]: en yta på 1920×1080 som skalas till
// skärmen, så designens mått kan användas som de står (Android TV ritar
// annars i 960×540).
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/channel.dart';
import '../models/epg_program.dart';
import 'gm_auth.dart';
import 'gm_epg_extra.dart';
import 'gm_profiles.dart';

const gmBg = Color(0xFF06101A);
const gmText = Color(0xFFEEF4F8);
const gmSoft = Color(0xFFDCE6EE);
const gmDim = Color(0xFFCFE0EC);
const gmMuted = Color(0xFFB9C9D6);
const gmFaint = Color(0xFF6F8BA3);
const gmAccent = Color(0xFF4FD1C5);
const gmLive = Color(0xFFD93A4A);
const gmChip = Color(0xD9285A7D);
const gmChipSolid = Color(0xFF285A7D);
const gmChanCard = Color(0xA6203448);
const gmPanel = Color(0xFF0E1C2B);

const gmCanvasSize = Size(1920, 1080);

TextStyle gmStyle(double size,
        {FontWeight weight = FontWeight.w400,
        Color color = gmText,
        double? height}) =>
    TextStyle(
      fontFamily: 'Inter',
      fontSize: size,
      fontWeight: weight,
      color: color,
      height: height,
      decoration: TextDecoration.none,
      letterSpacing: 0,
    );

/// Ritytan 1920×1080, skalad till skärmen.
class GmCanvas extends StatelessWidget {
  const GmCanvas(
      {super.key, required this.child, this.color = gmBg, this.banner = true});
  final Widget child;
  final Color color;

  /// Visar "Kontot går ut om X dagar" överst de sista sju dagarna.
  final bool banner;

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: color,
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox.fromSize(
          size: gmCanvasSize,
          child: MediaQuery(
            data: MediaQuery.of(context)
                .copyWith(size: gmCanvasSize, textScaler: TextScaler.noScaling),
            child: DefaultTextStyle(
              style: gmStyle(22),
              child: banner
                  ? Stack(children: [
                      Positioned.fill(child: child),
                      const Positioned(
                          top: 22, left: 0, right: 0, child: _GmExpiryBanner()),
                    ])
                  : child,
            ),
          ),
        ),
      ),
    );
  }
}

class _GmExpiryBanner extends StatelessWidget {
  const _GmExpiryBanner();

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: GmAuth.info,
      builder: (context, _, __) {
        final text = GmAuth.expiryBanner;
        if (text == null) return const SizedBox.shrink();
        return IgnorePointer(
          child: Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
              decoration: BoxDecoration(
                  color: const Color(0xF03D3220),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE0A63B), width: 2)),
              child: Text(text,
                  style: gmStyle(22,
                      weight: FontWeight.w600, color: const Color(0xFFF2C66B))),
            ),
          ),
        );
      },
    );
  }
}

/// OK på fjärrkontrollen eller tangentbordet.
bool gmIsSelectKey(LogicalKeyboardKey k) =>
    k == LogicalKeyboardKey.select ||
    k == LogicalKeyboardKey.enter ||
    k == LogicalKeyboardKey.numpadEnter ||
    k == LogicalKeyboardKey.gameButtonA;

/// Liten märkesruta: ● LIVE, kategori, säsong, catch-up.
class GmTag extends StatelessWidget {
  const GmTag(this.text,
      {super.key,
      this.color = gmChip,
      this.textColor = gmText,
      this.size = 19,
      this.bold = false});
  const GmTag.live({super.key, this.size = 19})
      : text = '● LIVE',
        color = gmLive,
        textColor = gmText,
        bold = true;

  final String text;
  final Color color;
  final Color textColor;
  final double size;
  final bool bold;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: size * .63, vertical: size < 14 ? 2 : 5),
      decoration:
          BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
      child: Text(text,
          style: gmStyle(size,
              weight: bold ? FontWeight.w700 : FontWeight.w600,
              color: textColor)),
    );
  }
}

/// Förloppsrad (pågående program).
class GmProgress extends StatelessWidget {
  const GmProgress(this.value,
      {super.key,
      this.height = 6,
      this.track = const Color(0x2EFFFFFF),
      this.color = gmAccent,
      this.radius = 3});
  final double value;
  final double height;
  final Color track;
  final Color color;
  final double radius;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        child: ColoredBox(
          color: track,
          child: FractionallySizedBox(
            alignment: Alignment.centerLeft,
            widthFactor: value.clamp(0.0, 1.0),
            child: ColoredBox(color: color),
          ),
        ),
      ),
    );
  }
}

/// Färgad platta när ett program saknar bild: en ton per titel.
Color gmPlateColor(String seed) {
  const tones = [
    Color(0xFF3B2A6B),
    Color(0xFF1F4F7A),
    Color(0xFF8C1E2A),
    Color(0xFF2A3340),
    Color(0xFF7A5A1E),
    Color(0xFF2E5E4E),
    Color(0xFF5A2E5E),
    Color(0xFF7A3B1E),
  ];
  var h = 0;
  for (final c in seed.codeUnits) {
    h = (h * 31 + c) & 0x7fffffff;
  }
  return tones[h % tones.length];
}

/// Programbild eller kanallogga ur nätet; faller tillbaka på [fallback].
class GmImage extends StatelessWidget {
  const GmImage(this.url,
      {super.key,
      this.fit = BoxFit.cover,
      this.cacheWidth,
      this.fallback,
      this.alignment = Alignment.center});
  final String? url;
  final BoxFit fit;

  /// Bredd i ritytans punkter; bilden avkodas i ungefär den storleken.
  final int? cacheWidth;
  final Widget? fallback;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    final u = url;
    final empty = fallback ?? const SizedBox.shrink();
    if (u == null || u.isEmpty || !u.startsWith('http')) return empty;
    return CachedNetworkImage(
      imageUrl: u,
      fit: fit,
      alignment: alignment,
      memCacheWidth: cacheWidth,
      fadeInDuration: const Duration(milliseconds: 120),
      fadeOutDuration: Duration.zero,
      placeholder: (_, __) => empty,
      errorWidget: (_, __, ___) => empty,
    );
  }
}

/// Programbilden bakom heron: bred och utan inbränd titel när den finns
/// ([gmHeroImages]), annars guidens egen.
class GmHeroImage extends StatelessWidget {
  const GmHeroImage(this.url, {super.key, required this.fallback});
  final String? url;
  final Widget fallback;

  @override
  Widget build(BuildContext context) {
    Widget at(List<String> urls) => urls.isEmpty
        ? fallback
        : CachedNetworkImage(
            imageUrl: urls.first,
            fit: BoxFit.cover,
            alignment: Alignment.topCenter,
            memCacheWidth: 1500,
            fadeInDuration: const Duration(milliseconds: 120),
            fadeOutDuration: Duration.zero,
            placeholder: (_, __) => fallback,
            errorWidget: (_, __, ___) => at(urls.sublist(1)),
          );
    final urls = gmHeroImages(url);
    return KeyedSubtree(key: ValueKey(urls.firstOrNull), child: at(urls));
  }
}

/// Platta med toning, som designens bildplatser.
class GmPlate extends StatelessWidget {
  const GmPlate(this.seed, {super.key});
  final String seed;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [gmPlateColor(seed), const Color(0xFF0A1826)],
        ),
      ),
    );
  }
}

/// En post i menyraden till vänster.
class GmRailItem {
  const GmRailItem(this.id, this.label, this.icon);
  final String id;
  final String label;
  final IconData icon;
}

/// Menyvalen. Överst profilen (OK byter profil). "hem" är den blandade
/// startsidan och "sverige" Live-start med kanalerna (TV-ikonen).
const _gmRailAll = [
  GmRailItem('profil', 'Byt profil', Icons.person_outline),
  GmRailItem('sok', 'Sök', Icons.search),
  GmRailItem('hem', 'Hem', Icons.home_outlined),
  GmRailItem('tabla', 'Tablå', Icons.menu),
  GmRailItem('sverige', 'TV', Icons.tv),
  GmRailItem('film', 'Filmer', Icons.movie_outlined),
  GmRailItem('serier', 'Serier', Icons.video_library_outlined),
  GmRailItem('barn', 'Barn', Icons.child_care),
  GmRailItem('sport', 'Sport', Icons.sports_soccer),
  GmRailItem('ppv', 'PPV', Icons.receipt_long_outlined),
  GmRailItem('konto', 'Konto', Icons.account_circle_outlined),
  GmRailItem('installningar', 'Inställningar', Icons.settings_outlined),
];

/// En barnprofil ser bara Barnsidan (och kan byta profil).
const _gmRailKids = [
  GmRailItem('profil', 'Byt profil', Icons.person_outline),
  GmRailItem('barn', 'Barn', Icons.child_care),
];

List<GmRailItem> get gmRailItems => GmProfiles.kids ? _gmRailKids : _gmRailAll;

int gmRailIndexOf(String id) {
  final items = gmRailItems;
  final i = items.indexWhere((e) => e.id == id);
  if (i >= 0) return i;
  final home = items.indexWhere((e) => e.id == 'hem');
  return home < 0 ? items.length - 1 : home;
}

/// Sidomenyn. I vila en smal rad med ikoner (112 bred); när fjärrkontrollen
/// står i den ([focused] != null) fälls den ut över innehållet med ikon och
/// text på mörk, halvgenomskinlig botten som tonar ut åt höger.
/// [selected] = sidan man är på (turkos list).
class GmRail extends StatelessWidget {
  const GmRail(
      {super.key,
      required this.selected,
      required this.focused,
      required this.onTap,
      this.profile = ''});
  final String selected;
  final int? focused;
  final void Function(int index) onTap;
  final String profile;

  static const _open = 580.0;

  @override
  Widget build(BuildContext context) {
    final open = focused != null;
    const time = Duration(milliseconds: 150);
    final who = GmProfiles.active;
    final name = who?.name ?? 'Vesper GM';
    final items = gmRailItems;
    Widget label(String text, {bool strong = false, Color color = gmText}) =>
        AnimatedOpacity(
          opacity: open ? 1 : 0,
          duration: time,
          child: Text(text,
              softWrap: false,
              style: gmStyle(24,
                  weight: strong ? FontWeight.w700 : FontWeight.w500,
                  color: color)),
        );
    return AnimatedContainer(
      duration: time,
      curve: Curves.easeOut,
      width: open ? _open : 112,
      clipBehavior: Clip.hardEdge,
      decoration: BoxDecoration(
        gradient: LinearGradient(colors: [
          Color.fromRGBO(4, 11, 18, open ? .98 : 0),
          Color.fromRGBO(4, 11, 18, open ? .96 : 0),
          const Color(0x00040B12),
        ], stops: const [
          0,
          .66,
          1
        ]),
      ),
      child: OverflowBox(
        alignment: Alignment.topLeft,
        minWidth: _open,
        maxWidth: _open,
        child: Padding(
          padding: const EdgeInsets.only(top: 96, left: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (var i = 0; i < items.length; i++)
                if (items[i].id == 'profil')
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => onTap(i),
                    child: Container(
                      width: 330,
                      height: 72,
                      margin: const EdgeInsets.only(bottom: 22),
                      decoration: BoxDecoration(
                        color: focused == i
                            ? const Color(0x33FFFFFF)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                            color: focused == i ? gmText : Colors.transparent,
                            width: 3),
                      ),
                      child: Row(children: [
                        Container(
                          width: 52,
                          height: 52,
                          margin: const EdgeInsets.only(left: 3, right: 22),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                              color: who?.color ?? const Color(0xFF8E3A8C),
                              borderRadius: BorderRadius.circular(14)),
                          child: Text(
                              who?.initial ??
                                  name.substring(0, 1).toUpperCase(),
                              style: gmStyle(24, weight: FontWeight.w700)),
                        ),
                        label(focused == i ? '$name · byt profil' : name,
                            strong: true),
                      ]),
                    ),
                  )
                else
                  _RailButton(
                    item: items[i],
                    active: items[i].id == selected,
                    focused: focused == i,
                    label: label(items[i].label,
                        strong: items[i].id == selected,
                        color: items[i].id == selected ? gmAccent : gmText),
                    onTap: () => onTap(i),
                  ),
            ],
          ),
        ),
      ),
    );
  }
}

class _RailButton extends StatelessWidget {
  const _RailButton(
      {required this.item,
      required this.active,
      required this.focused,
      required this.label,
      required this.onTap});
  final GmRailItem item;
  final bool active;
  final bool focused;
  final Widget label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Container(
        width: 330,
        height: 60,
        margin: const EdgeInsets.only(bottom: 18),
        decoration: BoxDecoration(
          color: focused ? const Color(0x33FFFFFF) : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: focused ? gmText : Colors.transparent, width: 3),
        ),
        child: Row(children: [
          Container(
            width: 4,
            height: 38,
            margin: const EdgeInsets.only(right: 11),
            decoration: BoxDecoration(
                color: active ? gmAccent : Colors.transparent,
                borderRadius: BorderRadius.circular(2)),
          ),
          SizedBox(
              width: 40,
              child:
                  Icon(item.icon, size: 34, color: active ? gmAccent : gmSoft)),
          const SizedBox(width: 26),
          label,
        ]),
      ),
    );
  }
}

/// Kanalkortet i raderna, ungefär 2:1 så att sju får plats i bredd: loggan
/// direkt på kortet, programmet nu, förlopp med tid kvar, nästa program.
class GmChannelCard extends StatelessWidget {
  const GmChannelCard(
      {super.key,
      required this.channel,
      required this.program,
      required this.next,
      required this.now,
      required this.focused,
      this.playing = false,
      this.onTap});
  final Channel channel;
  final EpgProgram? program;
  final EpgProgram? next;
  final DateTime now;
  final bool focused;

  /// Kanalen som visas just nu (spelarens kanalremsa).
  final bool playing;
  final VoidCallback? onTap;

  static const width = 228.0;
  static const height = 116.0;
  static const gap = 14.0;
  static const pitch = width + gap;

  /// Hela kort i en rad över skärmen.
  static const perRow = 7;

  static String _line(EpgProgram p) => '${gmClock(p.start)} ${p.title}';

  @override
  Widget build(BuildContext context) {
    final p = program;
    final n = next;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        padding: const EdgeInsets.fromLTRB(9, 3, 9, 4),
        decoration: BoxDecoration(
          color: gmChanCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
              color: focused ? gmText : Colors.transparent, width: 3),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: Stack(children: [
                // Loggans duk har 4 % marginal: 48 ger 40 % av kortet.
                Positioned.fill(
                    child: GmLogo(channel.logoUrl,
                        name: channel.name, height: 48, size: 22)),
                Positioned(
                  right: 0,
                  top: 1,
                  child: Text(channel.number?.toString() ?? '',
                      style: gmStyle(14, color: gmDim, height: 1.1)),
                ),
                if (playing)
                  const Positioned(
                      left: 0, top: 2, child: GmTag('VISAS', size: 11))
                else if (p != null && p.live)
                  const Positioned(
                      left: 0, top: 2, child: GmTag.live(size: 11)),
              ]),
            ),
            Text(p == null ? channel.name : _line(p),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(16, height: 1.2)),
            SizedBox(
              height: 15,
              child: Row(children: [
                Expanded(
                    child: GmProgress(
                        p == null ? 0 : gmProgressOf(p.start, p.stop, now),
                        height: 3,
                        radius: 1.5)),
                if (p != null) ...[
                  const SizedBox(width: 8),
                  Text(gmShort(p.stop, now),
                      style: gmStyle(13, color: gmDim, height: 1.1)),
                ],
              ]),
            ),
            Text(n == null ? '' : _line(n),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(15, color: gmDim, height: 1.2)),
          ],
        ),
      ),
    );
  }
}

/// Kanal- eller ligalogga direkt på underlaget: centrerad, bibehållna
/// proportioner, ingen ruta. Saknas loggan visas namnet.
class GmLogo extends StatelessWidget {
  const GmLogo(this.url,
      {super.key, required this.name, required this.height, this.size = 26});
  final String? url;
  final String name;
  final double height;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        height: height,
        child: GmImage(url,
            fit: BoxFit.contain,
            cacheWidth: (height * 4).round(),
            fallback: Center(
                child: Text(name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: gmStyle(size, weight: FontWeight.w800)))),
      ),
    );
  }
}

String gmTwo(int v) => v.toString().padLeft(2, '0');

/// 19:30
String gmClock(DateTime t) => '${gmTwo(t.hour)}:${gmTwo(t.minute)}';

/// Tid kvar, kort: "<1 min", "27 min", "1 tim 5 min".
String gmShort(DateTime stop, DateTime now) {
  final secs = stop.difference(now).inSeconds;
  final m = (secs / 60).ceil();
  if (secs <= 60) return '<1 min';
  if (m < 60) return '$m min';
  return '${m ~/ 60} tim${m % 60 > 0 ? ' ${m % 60} min' : ''}';
}

/// "27 min kvar" / "1 tim 5 min kvar"
String gmLeft(DateTime stop, DateTime now) => '${gmShort(stop, now)} kvar';

/// Nedräkning till en start: "om 12 min", "om 2 tim 5 min".
String gmIn(DateTime start, DateTime now) => 'om ${gmShort(start, now)}';

/// Andel av programmet som har gått.
double gmProgressOf(DateTime start, DateTime stop, DateTime now) {
  final total = stop.difference(start).inSeconds;
  if (total <= 0) return 0;
  return (now.difference(start).inSeconds / total).clamp(0.0, 1.0);
}

const gmFocusYellow = Color(0xFFE8E27A);
const gmPast = Color(0xFF39C6C0);
const gmNowBlue = Color(0xFF1E6BC0);
const gmFuture = Color(0xFF174E8C);
const gmInk = Color(0xFF0A1420);

/// Var markeringen hör hemma när en rad har lästs om: på samma kort som förut,
/// annars på närmaste kort som finns kvar. [shift] är hur långt kortet flyttat.
({int at, int shift}) gmKeep(List<Object> before, int at, List<Object> after) {
  final last = after.isEmpty ? 0 : after.length - 1;
  if (at < 0 || at >= before.length || after.isEmpty) {
    return (at: at.clamp(0, last), shift: 0);
  }
  final where = {for (final (i, k) in after.indexed) k: i};
  for (var i = at; i < before.length; i++) {
    final to = where[before[i]];
    if (to != null) return (at: to, shift: to - at);
  }
  for (var i = at - 1; i >= 0; i--) {
    final to = where[before[i]];
    if (to != null) return (at: to, shift: to - at);
  }
  return (at: at.clamp(0, last), shift: 0);
}

/// En vågrät rad som rullar så lite som möjligt: markeringen flyttas kort för
/// kort och raden rullar först när markeringen når kanten. Kontrollen och
/// läget behålls när data uppdateras.
class GmRowWindow {
  GmRowWindow(this.pitch, this.full);

  /// Kortbredd plus mellanrum.
  final double pitch;

  /// Antal hela kort som får plats.
  final int full;
  final controller = ScrollController();
  int first = 0;

  void show(int index) {
    if (index < first) first = index;
    if (index > first + full - 1) first = index - full + 1;
    if (first < 0) first = 0;
    _apply();
    WidgetsBinding.instance.addPostFrameCallback((_) => _apply());
  }

  /// Raden har fått [shift] fler (eller färre) kort före det markerade: det
  /// står kvar på samma plats på skärmen.
  void follow(int index, int shift) {
    first += shift;
    show(index);
  }

  void _apply() {
    if (!controller.hasClients) return;
    final to = (first * pitch).clamp(0.0, controller.position.maxScrollExtent);
    if ((controller.offset - to).abs() > .5) controller.jumpTo(to);
  }

  void dispose() => controller.dispose();
}

/// Ruta med meddelande nederst på skärmen.
class GmNotice extends StatelessWidget {
  const GmNotice(this.text, {super.key});
  final String text;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 26, vertical: 14),
        decoration: BoxDecoration(
            color: gmPanel,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: gmChipSolid, width: 2)),
        child: Text(text, style: gmStyle(22, weight: FontWeight.w600)),
      ),
    );
  }
}

const _gmDays = ['mån', 'tis', 'ons', 'tors', 'fre', 'lör', 'sön'];

/// "Idag", "Igår", "Imorgon" eller "tors 17/12".
String gmDayLabel(DateTime day, DateTime now) {
  final a = DateTime(day.year, day.month, day.day);
  final b = DateTime(now.year, now.month, now.day);
  final d = a.difference(b).inHours / 24;
  final n = d.round();
  if (n == 0) return 'Idag';
  if (n == -1) return 'Igår';
  if (n == 1) return 'Imorgon';
  return '${_gmDays[a.weekday - 1]} ${a.day}/${a.month}';
}

/// Kort i "Populärt på TV just nu": programbild 340×191, titel, tid,
/// kanalens logga.
class GmProgramCard extends StatelessWidget {
  const GmProgramCard(
      {super.key,
      required this.channel,
      required this.program,
      required this.live,
      required this.now,
      required this.focused,
      this.onTap});
  final Channel channel;
  final EpgProgram? program;
  final bool live;
  final DateTime now;
  final bool focused;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final p = program;
    final title = p?.title ?? channel.name;
    return GestureDetector(
      onTap: onTap,
      child: SizedBox(
        width: 340,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 191,
              foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                    color: focused ? gmText : Colors.transparent, width: 4),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    GmImage(p?.extra?.image,
                        cacheWidth: 340, fallback: GmPlate(title)),
                    if (p != null)
                      Positioned(
                          top: 12,
                          left: 12,
                          child: live
                              ? const GmTag.live(size: 16)
                              // Inom tre timmar "SNART", senare starttiden.
                              : GmTag(
                                  p.start.difference(now) <
                                          const Duration(hours: 3)
                                      ? 'SNART'
                                      : gmClock(p.start),
                                  size: 16)),
                    if (p != null && live)
                      Positioned(
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: GmProgress(gmProgressOf(p.start, p.stop, now),
                            radius: 0, track: const Color(0x33FFFFFF)),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(26, weight: FontWeight.w600, color: gmAccent)),
            const SizedBox(height: 6),
            Row(
              children: [
                Expanded(
                  child: Text(
                      p == null
                          ? ''
                          : live
                              ? '${gmClock(p.start)}–${gmClock(p.stop)} · '
                                  '${gmLeft(p.stop, now)}'
                              : '${gmDayLabel(p.start, now)} ${gmClock(p.start)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: gmStyle(17, color: gmMuted)),
                ),
                const SizedBox(width: 8),
                SizedBox(
                  width: 72,
                  height: 30,
                  child: GmImage(channel.logoUrl,
                      fit: BoxFit.contain,
                      alignment: Alignment.centerRight,
                      cacheWidth: 144,
                      fallback: Align(
                        alignment: Alignment.centerRight,
                        child: Text(channel.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: gmStyle(16, weight: FontWeight.w600)),
                      )),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
