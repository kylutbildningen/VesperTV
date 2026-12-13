// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: Live-start (designens "1. Hem / Live TV").
//
//   Menyrad till vänster (hubbens grupper som ikoner), valt program uppe till
//   vänster med programbilden bakom, kanalkort i rad och "Populärt på TV just
//   nu" underst. Kanaler och program kommer ur Vespers egna listor och guide.
//
// Fjärrkontroll: en enda fokusnod tar tangenterna och skärmen håller själv
// reda på var markeringen står (menyrad, kanalrad, populärt). Pekskärm: tryck
// på ett kort eller en ikon.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../models/channel.dart';
import '../models/epg_program.dart';
import '../screens/player_screen.dart';
import '../screens/search_screen.dart';
import '../screens/settings/settings_menu_screen.dart';
import '../services/app_exit.dart';
import '../services/epg_service.dart';
import '../services/external_player.dart';
import '../services/playback_service.dart';
import '../services/playlist_manager.dart';
import 'gm_data.dart';
import 'gm_ui.dart';

enum _Zone { rail, channels, popular }

class GmLiveHome extends StatefulWidget {
  const GmLiveHome({super.key});

  @override
  State<GmLiveHome> createState() => _GmLiveHomeState();
}

class _GmLiveHomeState extends State<GmLiveHome> {
  final _focus = FocusNode(debugLabel: 'gm-home');
  final _chanScroll = ScrollController();
  final _popScroll = ScrollController();

  late PlaylistManager _manager;
  late EpgService _epg;

  var _zone = _Zone.channels;
  var _railIndex = 1;
  var _section = GmSection.hem;
  var _chanIndex = 0;
  var _popIndex = 0;

  List<Channel> _channels = const [];
  List<Channel> _popular = const [];
  var _hasPlaylists = true;

  /// Programbilden bakom byts först när markeringen har stått still en stund.
  String? _heroImage;
  Timer? _heroTimer;
  Timer? _refresh;
  Timer? _minute;
  String? _notice;
  Timer? _noticeTimer;
  var _opening = false;

  static const _chanPitch = GmChannelCard.width + 20;
  static const _popPitch = 340.0 + 32;

  @override
  void initState() {
    super.initState();
    _manager = context.read<PlaylistManager>();
    _epg = context.read<EpgService>();
    _manager.addListener(_changed);
    _epg.addListener(_changed);
    _epg.guideRowsLoaded.addListener(_changed);
    _minute = Timer.periodic(const Duration(seconds: 30), (_) => _recompute());
    unawaited(GmPopular.instance.load().then((_) => _recompute()));
    unawaited(_manager.ensureLiveChannelsLoaded().then((_) => _recompute()));
    _recompute(notify: false);
  }

  @override
  void dispose() {
    _manager.removeListener(_changed);
    _epg.removeListener(_changed);
    _epg.guideRowsLoaded.removeListener(_changed);
    _heroTimer?.cancel();
    _refresh?.cancel();
    _minute?.cancel();
    _noticeTimer?.cancel();
    _chanScroll.dispose();
    _popScroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Listor och guide ändras ofta under en uppdatering: räkna om högst
  /// två gånger i sekunden.
  void _changed() {
    if (_refresh?.isActive ?? false) return;
    _refresh = Timer(const Duration(milliseconds: 500), _recompute);
  }

  void _recompute({bool notify = true}) {
    if (!mounted) return;
    final channels = gmChannelsFor(_manager, _epg, _section);
    final all = _manager.visibleChannels(category: 'tv');
    final popular = GmPopular.instance.top(
        _epg, all.where((c) => !gmIsRadio(c)).toList(),
        fill: gmChannelsFor(_manager, _epg, GmSection.hem));
    _channels = channels;
    _popular = popular;
    _hasPlaylists = _manager.profiles.isNotEmpty;
    if (_chanIndex >= channels.length) {
      _chanIndex = channels.isEmpty ? 0 : channels.length - 1;
    }
    if (_popIndex >= popular.length) {
      _popIndex = popular.isEmpty ? 0 : popular.length - 1;
    }
    if (_zone == _Zone.channels && channels.isEmpty) {
      _zone = popular.isEmpty ? _Zone.rail : _Zone.popular;
    } else if (_zone == _Zone.popular && popular.isEmpty) {
      _zone = channels.isEmpty ? _Zone.rail : _Zone.channels;
    }
    _heroImage ??= _focusedProgram?.extra?.image;
    if (notify) setState(() {});
  }

  Channel? get _focusedChannel {
    if (_zone == _Zone.popular && _popular.isNotEmpty) {
      return _popular[_popIndex];
    }
    if (_channels.isNotEmpty) return _channels[_chanIndex];
    return _popular.isEmpty ? null : _popular[_popIndex];
  }

  EpgProgram? get _focusedProgram {
    final c = _focusedChannel;
    return c == null ? null : _epg.getCurrentProgram(c.epgId);
  }

  void _moved() {
    _jump(_chanScroll, _chanIndex * _chanPitch);
    _jump(_popScroll, _popIndex * _popPitch);
    _heroTimer?.cancel();
    _heroTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      final image = _focusedProgram?.extra?.image;
      if (image != _heroImage) setState(() => _heroImage = image);
    });
    setState(() {});
  }

  void _jump(ScrollController c, double to) {
    if (!c.hasClients) return;
    final max = c.position.maxScrollExtent;
    c.jumpTo(to.clamp(0.0, max));
  }

  void _say(String text) {
    _noticeTimer?.cancel();
    setState(() => _notice = text);
    _noticeTimer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _notice = null);
    });
  }

  // ---------- Fjärrkontroll ----------

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.arrowLeft) return _left();
    if (k == LogicalKeyboardKey.arrowRight) return _right();
    if (k == LogicalKeyboardKey.arrowUp) return _vertical(-1);
    if (k == LogicalKeyboardKey.arrowDown) return _vertical(1);
    if (gmIsSelectKey(k)) {
      if (event is KeyRepeatEvent) return KeyEventResult.handled;
      _activate();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _left() {
    switch (_zone) {
      case _Zone.rail:
        break;
      case _Zone.channels:
        if (_chanIndex > 0) {
          _chanIndex--;
        } else {
          _zone = _Zone.rail;
        }
      case _Zone.popular:
        if (_popIndex > 0) {
          _popIndex--;
        } else {
          _zone = _Zone.rail;
        }
    }
    _moved();
    return KeyEventResult.handled;
  }

  KeyEventResult _right() {
    switch (_zone) {
      case _Zone.rail:
        if (_channels.isNotEmpty) {
          _zone = _Zone.channels;
        } else if (_popular.isNotEmpty) {
          _zone = _Zone.popular;
        }
      case _Zone.channels:
        if (_chanIndex < _channels.length - 1) _chanIndex++;
      case _Zone.popular:
        if (_popIndex < _popular.length - 1) _popIndex++;
    }
    _moved();
    return KeyEventResult.handled;
  }

  KeyEventResult _vertical(int step) {
    switch (_zone) {
      case _Zone.rail:
        _railIndex = (_railIndex + step).clamp(0, gmRailItems.length - 1);
      case _Zone.channels:
        if (step > 0 && _popular.isNotEmpty) _zone = _Zone.popular;
      case _Zone.popular:
        if (step < 0 && _channels.isNotEmpty) _zone = _Zone.channels;
    }
    _moved();
    return KeyEventResult.handled;
  }

  void _activate() {
    switch (_zone) {
      case _Zone.rail:
        _openRail(_railIndex);
      case _Zone.channels:
        if (_channels.isNotEmpty) _play(_channels[_chanIndex], _channels);
      case _Zone.popular:
        if (_popular.isNotEmpty) _play(_popular[_popIndex], _popular);
    }
  }

  void _openRail(int index) {
    _railIndex = index;
    final id = gmRailItems[index].id;
    switch (id) {
      case 'sok':
        _push(const SearchScreen(initialScope: 'TV'));
      case 'installningar':
        _push(const SettingsMenuScreen());
      case 'tabla':
        _say('Tablån kommer i ett senare steg.');
      default:
        final section = GmSection.values.byName(id);
        _section = section;
        _chanIndex = 0;
        _recompute(notify: false);
        _zone = _channels.isNotEmpty ? _Zone.channels : _Zone.rail;
        if (_channels.isEmpty) {
          _say('Inga kanaler i ${gmRailItems[index].label} just nu.');
        }
        _moved();
    }
  }

  void _push(Widget page) {
    Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => page))
        .then((_) {
      if (!mounted) return;
      _focus.requestFocus();
      _recompute();
    });
  }

  /// Samma ordning som Vespers egen startsida: zapplistan sätts, kanalen
  /// startas och först därefter öppnas spelaren.
  Future<void> _play(Channel channel, List<Channel> list) async {
    if (_opening) return;
    _opening = true;
    try {
      final playback = context.read<PlaybackService>();
      playback.zapList = list;
      if (await ExternalPlayer.instance.handOff(channel)) return;
      if (!mounted) return;
      await playback.play(channel);
      if (!mounted) return;
      await Navigator.of(context).push(PlayerPageRoute<void>(
          builder: (_) => PlayerScreen(channel: channel)));
      if (!mounted) return;
      _focus.requestFocus();
      _recompute();
    } finally {
      _opening = false;
    }
  }

  void _back() {
    if (_zone != _Zone.rail) {
      _zone = _Zone.rail;
      _moved();
      return;
    }
    unawaited(AppExit.warm());
  }

  // ---------- Utseende ----------

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final channel = _focusedChannel;
    final program = _focusedProgram;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _back();
      },
      child: Focus(
        focusNode: _focus,
        autofocus: true,
        onKeyEvent: _onKey,
        child: GmCanvas(
          child: Stack(
            children: [
              // Programbilden uppe till höger, tonad mot bakgrunden.
              Positioned(
                top: 0,
                right: 0,
                width: 1500,
                height: 760,
                child: RepaintBoundary(
                  child: GmImage(_heroImage,
                      cacheWidth: 1500,
                      alignment: Alignment.topCenter,
                      fallback: const _HeroPlate()),
                ),
              ),
              const Positioned.fill(
                  child: RepaintBoundary(child: _HeroShade())),
              Positioned(
                left: 160,
                top: 170,
                width: 900,
                child: _hero(channel, program, now),
              ),
              Positioned(
                left: 160,
                right: 0,
                top: 478,
                height: 192,
                child: _channelRow(now),
              ),
              Positioned(
                left: 160,
                right: 0,
                top: 720,
                child: _popularRow(now),
              ),
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                child: GmRail(
                  selected: _section.name,
                  focused: _zone == _Zone.rail ? _railIndex : null,
                  onTap: (i) {
                    _zone = _Zone.rail;
                    _openRail(i);
                  },
                ),
              ),
              if (_notice != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 36,
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 26, vertical: 14),
                      decoration: BoxDecoration(
                          color: gmPanel,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: gmChipSolid, width: 2)),
                      child: Text(_notice!,
                          style: gmStyle(22, weight: FontWeight.w600)),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hero(Channel? channel, EpgProgram? p, DateTime now) {
    if (channel == null) {
      final text = !_hasPlaylists
          ? 'Ingen lista är inlagd. Öppna Inställningar i menyn till vänster '
              'och lägg till din lista.'
          : _manager.isLoading
              ? 'Laddar kanaler…'
              : 'Inga kanaler att visa.';
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Live TV',
              style: gmStyle(56, weight: FontWeight.w700, color: gmAccent)),
          const SizedBox(height: 14),
          Text(text, style: gmStyle(23, color: gmSoft, height: 1.45)),
        ],
      );
    }
    final catchup = gmCatchupLabel(channel);
    final sub = p?.extra?.subtitle;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(p?.title ?? channel.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: gmStyle(56, weight: FontWeight.w700, color: gmAccent)),
        const SizedBox(height: 14),
        Text(
            p == null
                ? channel.name
                : '${gmClock(p.start)} – ${gmClock(p.stop)} · ${channel.name}'
                    '${sub == null ? '' : ' · $sub'}',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: gmStyle(24, color: gmMuted)),
        const SizedBox(height: 14),
        Wrap(
          spacing: 10,
          runSpacing: 8,
          children: [
            if (p != null) const GmTag.live(),
            for (final t in gmProgramTags(p)) GmTag(t),
            if (catchup != null) GmTag(catchup),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: 820,
          child: Text(
              p?.description ??
                  (p == null ? 'Ingen programinformation för kanalen.' : ''),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: gmStyle(23, color: gmSoft, height: 1.45)),
        ),
      ],
    );
  }

  Widget _channelRow(DateTime now) {
    if (_channels.isEmpty) return const SizedBox.shrink();
    final focusedHere = _zone == _Zone.channels;
    return ListView.builder(
      controller: _chanScroll,
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      padding: const EdgeInsets.only(right: 1700),
      itemCount: _channels.length,
      itemExtent: _chanPitch,
      itemBuilder: (context, i) {
        final c = _channels[i];
        final p = _epg.getCurrentProgram(c.epgId);
        final n = _epg.getNextProgram(c.epgId);
        final focused = focusedHere && i == _chanIndex;
        final card = GmChannelCard(
          name: c.name,
          logoUrl: c.logoUrl,
          number: c.number?.toString() ?? '',
          now: p == null ? c.name : '${gmClock(p.start)} ${p.title}',
          next: n == null ? '' : '${gmClock(n.start)} ${n.title}',
          progress: p == null ? null : gmProgressOf(p.start, p.stop, now),
          focused: focused,
          onTap: () {
            _zone = _Zone.channels;
            _chanIndex = i;
            _moved();
            _play(c, _channels);
          },
        );
        return Align(
          alignment: Alignment.centerLeft,
          child: Transform.scale(
            scale: focused ? 1.08 : 1,
            alignment: Alignment.centerLeft,
            // Kortet efter det markerade flyttas åt sidan av förstoringen.
            child: Transform.translate(
              offset: Offset(focusedHere && i > _chanIndex ? 20 : 0, 0),
              child: card,
            ),
          ),
        );
      },
    );
  }

  Widget _popularRow(DateTime now) {
    if (_popular.isEmpty) return const SizedBox.shrink();
    final focusedHere = _zone == _Zone.popular;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Populärt på TV just nu',
            style: gmStyle(36, weight: FontWeight.w500, color: gmMuted)),
        const SizedBox(height: 22),
        SizedBox(
          height: 275,
          child: ListView.builder(
            controller: _popScroll,
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            padding: const EdgeInsets.only(right: 1700),
            itemCount: _popular.length,
            itemExtent: _popPitch,
            itemBuilder: (context, i) {
              final c = _popular[i];
              final p = _epg.getCurrentProgram(c.epgId);
              return Align(
                alignment: Alignment.topLeft,
                child: _PopularCard(
                  channel: c,
                  program: p,
                  now: now,
                  focused: focusedHere && i == _popIndex,
                  onTap: () {
                    _zone = _Zone.popular;
                    _popIndex = i;
                    _moved();
                    _play(c, _popular);
                  },
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _HeroPlate extends StatelessWidget {
  const _HeroPlate();

  @override
  Widget build(BuildContext context) {
    return const DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment(-0.6, -1),
          end: Alignment(0.6, 1),
          colors: [Color(0xFF2C5272), Color(0xFF13283C), Color(0xFF0A1826)],
          stops: [0, .55, 1],
        ),
      ),
    );
  }
}

/// Designens två toningar över programbilden: från vänster och nedifrån.
class _HeroShade extends StatelessWidget {
  const _HeroShade();

  @override
  Widget build(BuildContext context) {
    return const Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [gmBg, Color(0x5906101A), Color(0x0006101A)],
              stops: [.18, .55, 1],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [gmBg, Color(0x0006101A)],
              stops: [.32, .62],
            ),
          ),
        ),
      ],
    );
  }
}

/// Kort i "Populärt på TV just nu": programbild 340×191, titel, tid, kanal.
class _PopularCard extends StatelessWidget {
  const _PopularCard(
      {required this.channel,
      required this.program,
      required this.now,
      required this.focused,
      required this.onTap});
  final Channel channel;
  final EpgProgram? program;
  final DateTime now;
  final bool focused;
  final VoidCallback onTap;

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
                      const Positioned(
                          top: 12, left: 12, child: GmTag.live(size: 16)),
                    if (p != null)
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
                          : '${gmClock(p.start)}–${gmClock(p.stop)} · '
                              '${gmLeft(p.stop, now)}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: gmStyle(19, color: gmMuted)),
                ),
                const SizedBox(width: 10),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 130),
                  child: Text(channel.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: gmStyle(19, weight: FontWeight.w700)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
