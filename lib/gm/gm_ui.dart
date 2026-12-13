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
const gmChanCard = Color(0xE01E4868);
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
  const GmCanvas({super.key, required this.child, this.color = gmBg});
  final Widget child;
  final Color color;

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
            child: DefaultTextStyle(style: gmStyle(22), child: child),
          ),
        ),
      ),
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
      padding: EdgeInsets.symmetric(horizontal: size * .63, vertical: 5),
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

/// Hubbens grupper som ikoner, som i designen.
const gmRailItems = [
  GmRailItem('sok', 'Sök', Icons.search),
  GmRailItem('hem', 'Hem', Icons.home_outlined),
  GmRailItem('tabla', 'Tablå', Icons.menu),
  GmRailItem('sverige', 'Sverige', Icons.tv),
  GmRailItem('film', 'Film', Icons.movie_outlined),
  GmRailItem('barn', 'Barn', Icons.child_care),
  GmRailItem('sport', 'Sport', Icons.sports_soccer),
  GmRailItem('ppv', 'PPV', Icons.receipt_long_outlined),
  GmRailItem('installningar', 'Inställningar', Icons.settings_outlined),
];

/// Menyraden: 112 bred, ikoner 64×56. [selected] = sidan man är på,
/// [focused] = var fjärrkontrollen står (null = inte i menyn).
class GmRail extends StatelessWidget {
  const GmRail(
      {super.key,
      required this.selected,
      required this.focused,
      required this.onTap,
      this.showMark = true});
  final String selected;
  final int? focused;
  final void Function(int index) onTap;
  final bool showMark;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 112,
      child: Padding(
        padding: const EdgeInsets.only(top: 150),
        child: Column(
          children: [
            if (showMark) ...[
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: const BoxDecoration(
                    color: Color(0xFF8E3A8C), shape: BoxShape.circle),
                child: Text('V', style: gmStyle(24, weight: FontWeight.w700)),
              ),
              const SizedBox(height: 22),
            ],
            for (var i = 0; i < gmRailItems.length; i++) ...[
              _RailButton(
                item: gmRailItems[i],
                active: gmRailItems[i].id == selected,
                focused: focused == i,
                onTap: () => onTap(i),
              ),
              const SizedBox(height: 22),
            ],
          ],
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
      required this.onTap});
  final GmRailItem item;
  final bool active;
  final bool focused;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            width: 64,
            height: 56,
            decoration: BoxDecoration(
              color: active ? const Color(0x294FD1C5) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  color: focused ? gmText : Colors.transparent, width: 3),
            ),
            child: Icon(item.icon, size: 34, color: active ? gmAccent : gmSoft),
          ),
          if (active)
            Positioned(
              left: 0,
              top: 8,
              bottom: 8,
              child: Container(
                width: 4,
                decoration: BoxDecoration(
                    color: gmAccent, borderRadius: BorderRadius.circular(2)),
              ),
            ),
          // Namnet visas bredvid ikonen när fjärrkontrollen står på den.
          if (focused)
            Positioned(
              left: 76,
              top: 8,
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                decoration: BoxDecoration(
                    color: gmPanel,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: gmChipSolid, width: 2)),
                child: Text(item.label,
                    softWrap: false,
                    style: gmStyle(21, weight: FontWeight.w600)),
              ),
            ),
        ],
      ),
    );
  }
}

/// Kanalkortet i raden: logga, nummer, nu, förlopp, nästa. 250×168.
class GmChannelCard extends StatelessWidget {
  const GmChannelCard(
      {super.key,
      required this.name,
      required this.logoUrl,
      required this.number,
      required this.now,
      required this.next,
      required this.progress,
      required this.focused,
      this.onTap});
  final String name;
  final String? logoUrl;
  final String number;
  final String now;
  final String next;
  final double? progress;
  final bool focused;
  final VoidCallback? onTap;

  static const width = 250.0;
  static const height = 168.0;

  @override
  Widget build(BuildContext context) {
    final nameText = Text(name,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: TextAlign.center,
        style: gmStyle(30, weight: FontWeight.w800));
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: width,
        height: height,
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: BoxDecoration(
          color: gmChanCard,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
              color: focused ? gmText : Colors.transparent, width: 4),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              height: 50,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4, left: 18),
                      child: GmImage(logoUrl,
                          fit: BoxFit.contain,
                          cacheWidth: 240,
                          fallback: Center(child: nameText)),
                    ),
                  ),
                  SizedBox(
                    width: 36,
                    child: Text(number,
                        textAlign: TextAlign.right,
                        style:
                            gmStyle(18, weight: FontWeight.w600, color: gmDim)),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Text(now,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(19, weight: FontWeight.w600)),
            const SizedBox(height: 8),
            GmProgress(progress ?? 0),
            const SizedBox(height: 8),
            Text(next,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: gmStyle(18, color: gmDim)),
          ],
        ),
      ),
    );
  }
}

String gmTwo(int v) => v.toString().padLeft(2, '0');

/// 19:30
String gmClock(DateTime t) => '${gmTwo(t.hour)}:${gmTwo(t.minute)}';

/// "26 min kvar" / "1 h 40 min kvar"
String gmLeft(DateTime stop, DateTime now) {
  final m = stop.difference(now).inMinutes;
  if (m <= 0) return 'slutar nu';
  if (m < 60) return '$m min kvar';
  final h = m ~/ 60, r = m % 60;
  return r == 0 ? '$h h kvar' : '$h h $r min kvar';
}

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
