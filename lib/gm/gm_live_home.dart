// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: Live-start (designens "1. Hem / Live TV"), under TV-ikonen.
//
//   Appen börjar med profilvalet och öppnar sedan Hem (den blandade
//   startsidan), eller Barnsidan för en barnprofil. Live-start ligger kvar
//   underst och nås med TV-ikonen i menyn.
//
//   Menyrad till vänster (hubbens grupper som ikoner), valt program uppe till
//   vänster med programbilden bakom, gruppraden (Favoriter, Senast sedda,
//   profilens grupper) överst, kanalkort i rad och "Populärt på TV just nu"
//   underst. Kanaler och program kommer ur Vespers egna listor och guide.
//
// Fjärrkontroll: en enda fokusnod tar tangenterna och skärmen håller själv
// reda på var markeringen står (menyrad, grupprad, kanalrad, populärt). Håll
// inne OK på en kanal: favorit. Pekskärm: tryck på ett kort eller en ikon.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/gm/gm_l10n.dart';
import '../models/channel.dart';
import '../models/epg_program.dart';
import '../screens/settings/settings_menu_screen.dart';
import '../services/app_exit.dart';
import '../services/app_preferences.dart';
import '../services/epg_service.dart';
import '../services/guide_key.dart';
import '../services/playback_service.dart';
import '../services/playlist_manager.dart';
import '../services/vesper_ai/vesper_tools.dart' show VesperToolError;
import 'gm_ai.dart';
import 'gm_data.dart';
import 'gm_groups.dart';
import 'gm_guide_screen.dart';
import 'gm_hint.dart';
import 'gm_hub.dart';
import 'gm_kids_screen.dart';
import 'gm_login_screen.dart';
import 'gm_play.dart';
import 'gm_profile_screen.dart';
import 'gm_profiles.dart';
import 'gm_region.dart';
import 'gm_search_screen.dart';
import 'gm_sport_screen.dart';
import 'gm_ui.dart';
import 'gm_update.dart';
import 'gm_vod.dart';
import 'gm_vod_screen.dart';

enum _Zone { rail, regions, groups, channels, popular }

class GmLiveHome extends StatefulWidget {
  const GmLiveHome({super.key});

  @override
  State<GmLiveHome> createState() => _GmLiveHomeState();
}

class _GmLiveHomeState extends State<GmLiveHome>
    implements GmHome, GuideTarget {
  final _focus = FocusNode(debugLabel: 'gm-home');
  final _chanWin = GmRowWindow(GmChannelCard.pitch, GmChannelCard.perRow);
  final _popWin = GmRowWindow(_popPitch, 4);

  late PlaylistManager _manager;
  late EpgService _epg;

  var _zone = _Zone.channels;
  var _railIndex = gmRailIndexOf('sverige');
  var _section = GmSection.sverige;
  var _chanIndex = 0;
  var _popIndex = 0;

  List<Channel> _channels = const [];
  List<GmGroup> _groups = const [];
  var _group = GmChannels.recent;
  final _hold = GmHoldOk();

  /// Profilen och gruppen som kanalraden visar.
  String? _shown;
  List<GmNowItem> _popular = const [];
  var _hasPlaylists = true;

  /// Programbilden bakom byts först när markeringen har stått still en stund.
  String? _heroImage;
  Timer? _heroTimer;
  Timer? _refresh;
  Timer? _minute;
  String? _notice;
  Timer? _noticeTimer;
  var _opening = false;

  /// Tills fjärrkontrollen har använts står markeringen på första kanalen.
  var _touched = false;

  final _hint = GmDownHint();

  static const _popPitch = 340.0 + 32;

  @override
  void initState() {
    super.initState();
    unawaited(_hint.load().then((_) {
      if (mounted) setState(() {});
    }));
    GmHome.current = this;
    final prefs = context.read<AppPreferences>();
    GmProfiles.onLanguage = (code) async {
      await prefs.setLanguage(code);
      gmRebuildAll();
    };
    unawaited(GmProfiles.setAccountLanguage(GmProfiles.accountLanguage));
    GuideKey.register(this);
    _manager = context.read<PlaylistManager>();
    _epg = context.read<EpgService>();
    _playback = context.read<PlaybackService>();
    _playback.addListener(_playbackChanged);
    _manager.addListener(_changed);
    _epg.addListener(_changed);
    _epg.guideRowsLoaded.addListener(_changed);
    _minute = Timer.periodic(const Duration(seconds: 30), (_) {
      _recompute();
      _loadOffAir();
    });
    _loadOffAir();
    unawaited(GmPopular.instance.load().then((_) => _recompute()));
    unawaited(_manager.ensureLiveChannelsLoaded().then((_) => _recompute()));
    _recompute(notify: false);
    GmRegion.changed.addListener(_regionChanged);
    GmChannels.changed.addListener(_changed);
    unawaited(_signal.run());
    _listTimer =
        Timer.periodic(const Duration(minutes: 20), (_) => _refreshList());
    Timer(const Duration(seconds: 12), _refreshList);
    WidgetsBinding.instance.addPostFrameCallback((_) => _startup());
    GmUpdate.available.addListener(_offerUpdate);
    GmVod.closed.addListener(_offerUpdate);
    GmUpdate.start();
    WidgetsBinding.instance.addPostFrameCallback((_) => _offerUpdate());
  }

  /// Vilka kanaler som bara visar en platshållare, för Populärt.
  void _loadOffAir() => unawaited(GmHub.instance.loadOffAir().then((isNew) {
        if (isNew) _recompute();
      }));

  /// Profilvalet först, sedan Hem (eller Barn). Svarar inte hubben visas
  /// Live-start som förut.
  Future<void> _startup() async {
    if (!GmVod.enabled) return;
    await GmProfiles.load();
    if (!mounted || GmProfiles.all.isEmpty) return;
    await _pickProfile();
  }

  Future<void> _pickProfile() async {
    final jump = _jumps;
    await Navigator.of(context)
        .push(MaterialPageRoute<bool>(builder: (_) => const GmProfileScreen()));
    if (!mounted || jump != _jumps) return;
    _focus.requestFocus();
    _zone = _Zone.rail;
    _railIndex = gmRailIndexOf('sverige');
    setState(() {});
    if (GmProfiles.active == null) return;
    _openRail(gmRailIndexOf(GmProfiles.kids ? 'barn' : 'hem'));
  }

  Timer? _listTimer;
  var _listBusy = false;
  late final PlaybackService _playback;
  late final _signal = GmListSignal(_listsChanged, busy: () => _playing);

  bool get _playing => _playback.currentChannel != null;

  /// Listan kan ha väntat på att uppspelningen tar slut.
  void _playbackChanged() {
    if (_signal.pending && !_playing) _signal.wake();
  }

  Set<String> get _guideIds =>
      {for (final c in _manager.visibleChannels(category: 'tv')) c.epgId};

  /// Hubben säger att kanallistan har ändrats: livekanalerna hämtas om direkt
  /// (filmkatalogen rörs inte), guiden bara när det kommit nya kanaler.
  Future<bool> _listsChanged() async {
    await _manager.ensureLiveChannelsLoaded();
    if (!mounted) return false;
    final before = _guideIds;
    if (!await _refreshList(force: true)) return false;
    if (mounted && !before.containsAll(_guideIds)) {
      unawaited(_epg.refreshOnce(_manager.epgSources()));
    }
    return true;
  }

  /// Hämtar om livekanalerna, inte medan något spelas. Hubbens signal gör det
  /// när listan ändras ([force]); timern är reserv efter tre timmar.
  Future<bool> _refreshList({bool force = false}) async {
    if (!mounted || _listBusy) return false;
    if (_playing) return false;
    final prefs = await SharedPreferences.getInstance();
    final now = DateTime.now().millisecondsSinceEpoch;
    final last = prefs.getInt('gm_list_refreshed_v3') ?? 0;
    if (!force && now - last < 3 * 3600 * 1000) return false;
    _listBusy = true;
    try {
      final done = await _manager.gmRefreshLiveLists();
      if (done) await prefs.setInt('gm_list_refreshed_v3', now);
      debugPrint('GM: kanallistan hämtad om: $done');
      return done;
    } catch (e) {
      debugPrint('GM: kanallistan kunde inte hämtas om ($e)');
      return false;
    } finally {
      _listBusy = false;
      if (mounted) _recompute();
    }
  }

  /// Ny version bakom /v: rutan visas här på hemskärmen, aldrig under
  /// uppspelning (GmUpdate.offer kontrollerar det).
  void _offerUpdate() {
    if (mounted) unawaited(GmUpdate.offer(context));
  }

  @override
  void dispose() {
    GmUpdate.available.removeListener(_offerUpdate);
    GmVod.closed.removeListener(_offerUpdate);
    if (GmHome.current == this) GmHome.current = null;
    _signal.stop();
    _playback.removeListener(_playbackChanged);
    GmRegion.changed.removeListener(_regionChanged);
    GmChannels.changed.removeListener(_changed);
    _hold.cancel();
    GuideKey.unregister(this);
    _manager.removeListener(_changed);
    _epg.removeListener(_changed);
    _epg.guideRowsLoaded.removeListener(_changed);
    _heroTimer?.cancel();
    _refresh?.cancel();
    _minute?.cancel();
    _listTimer?.cancel();
    _noticeTimer?.cancel();
    _chanWin.dispose();
    _popWin.dispose();
    _focus.dispose();
    super.dispose();
  }

  /// Nästa omläsning gäller en annan lista: börja från första kortet.
  var _restart = false;
  var _region = GmRegion.current;

  /// Nytt land, kanske valt i den andra appen: börja om från första kanalen.
  /// Bakgrundsbilden hör annars kvar till det gamla landets program.
  void _regionChanged() {
    if (_region != GmRegion.current) {
      _region = GmRegion.current;
      _heroTimer?.cancel();
      _chanIndex = _popIndex = 0;
      _restart = true;
      _chanWin.show(0);
      _popWin.show(0);
      _heroImage = null;
    }
    _changed();
  }

  /// Listor och guide ändras ofta under en uppdatering: räkna om högst
  /// två gånger i sekunden.
  void _changed() {
    if (_refresh?.isActive ?? false) return;
    _refresh = Timer(const Duration(milliseconds: 500), _recompute);
  }

  void _recompute({bool notify = true}) {
    if (!mounted) return;
    final all = _manager.visibleChannels(category: 'tv');
    _groups = GmChannels.row(all);
    _group = GmChannels.group(_groups);
    final channels = GmChannels.enabled
        ? GmChannels.channelsIn(all, _group)
        : gmChannelsFor(_manager, _epg, _section);
    final shown = '${GmProfiles.active?.id} $_group';
    if (shown != _shown) {
      // En annan grupp eller profil: från första kortet.
      _shown = shown;
      _chanIndex = 0;
      _chanWin.show(0);
      _restart = true;
    }
    final popular = gmSpotlight(_manager, _epg, _section);
    final was = _focusedChannel?.id;
    if (_restart || !_touched) {
      _restart = false;
    } else {
      // Listan är omläst: markeringen följer kanalen, inte platsen i raden.
      if (_chanIndex > 0 || _zone == _Zone.channels) {
        final k = gmKeep([for (final c in _channels) c.id], _chanIndex,
            [for (final c in channels) c.id]);
        _chanIndex = k.at;
        if (k.shift != 0) _chanWin.follow(k.at, k.shift);
      }
      if (_popIndex > 0 || _zone == _Zone.popular) {
        final k = gmKeep([for (final p in _popular) p.key], _popIndex,
            [for (final p in popular) p.key]);
        _popIndex = k.at;
        if (k.shift != 0) _popWin.follow(k.at, k.shift);
      }
    }
    _channels = channels;
    _popular = popular;
    _hasPlaylists = _manager.profiles.isNotEmpty;
    if (_chanIndex >= channels.length) {
      _chanIndex = channels.isEmpty ? 0 : channels.length - 1;
    }
    if (_popIndex >= popular.length) {
      _popIndex = popular.isEmpty ? 0 : popular.length - 1;
    }
    if (_zone == _Zone.regions && GmRegion.tabs.isEmpty) {
      _zone = _Zone.channels;
    }
    if (!_touched && channels.isNotEmpty) _zone = _Zone.channels;
    if (_zone == _Zone.groups && _groups.isEmpty) _zone = _Zone.channels;
    if (_zone == _Zone.channels && channels.isEmpty) {
      _zone = _groups.isNotEmpty
          ? _Zone.groups
          : popular.isEmpty
              ? _Zone.rail
              : _Zone.popular;
    } else if (_zone == _Zone.popular && popular.isEmpty) {
      _zone = channels.isEmpty ? _Zone.rail : _Zone.channels;
    }
    if (was != null && was != _focusedChannel?.id) _heroImage = null;
    _heroImage ??= _focusedProgram?.extra?.image;
    if (notify) setState(() {});
  }

  bool get _onPopular => _zone == _Zone.popular && _popular.isNotEmpty;

  Channel? get _focusedChannel {
    if (_onPopular) return _popular[_popIndex].channel;
    if (_channels.isNotEmpty) return _channels[_chanIndex];
    return _popular.isEmpty ? null : _popular[_popIndex].channel;
  }

  EpgProgram? get _focusedProgram {
    if (_onPopular) return _popular[_popIndex].program;
    final c = _focusedChannel;
    return c == null ? null : _epg.getCurrentProgram(c.epgId);
  }

  bool get _focusedLive => !_onPopular || _popular[_popIndex].live;

  void _moved() {
    _chanWin.show(_chanIndex);
    _popWin.show(_popIndex);
    _heroTimer?.cancel();
    _heroTimer = Timer(const Duration(milliseconds: 350), () {
      if (!mounted) return;
      final image = _focusedProgram?.extra?.image;
      if (image != _heroImage) setState(() => _heroImage = image);
    });
    setState(() {});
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
    if (event is KeyUpEvent) {
      _hold.up(event);
      return KeyEventResult.ignored;
    }
    final k = event.logicalKey;
    _touched = true;
    if (!gmIsSelectKey(k)) _hold.cancel();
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
      case _Zone.regions:
        if (!_stepRegion(-1)) _zone = _Zone.rail;
      case _Zone.groups:
        if (!_stepGroup(-1)) _zone = _Zone.rail;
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
        } else if (_groups.isNotEmpty) {
          _zone = _Zone.groups;
        } else if (_popular.isNotEmpty) {
          _zone = _Zone.popular;
        } else if (GmRegion.tabs.isNotEmpty) {
          _zone = _Zone.regions;
        }
      case _Zone.regions:
        _stepRegion(1);
      case _Zone.groups:
        _stepGroup(1);
      case _Zone.channels:
        if (_chanIndex < _channels.length - 1) _chanIndex++;
      case _Zone.popular:
        if (_popIndex < _popular.length - 1) _popIndex++;
    }
    _moved();
    return KeyEventResult.handled;
  }

  /// Nästa eller förra landet i flikraden. false = redan ytterst.
  bool _stepRegion(int step) {
    final tabs = GmRegion.tabs;
    final i = tabs.indexOf(GmRegion.current) + step;
    if (i < 0 || i >= tabs.length) return false;
    _pickRegion(tabs[i]);
    return true;
  }

  /// Nästa eller förra gruppen. false = redan ytterst.
  bool _stepGroup(int step) {
    final to = GmChannels.step(_groups, _group, step);
    if (to == null) return false;
    _pickGroup(to);
    return true;
  }

  void _pickGroup(String id) {
    GmChannels.select(id);
    _recompute(notify: false);
  }

  /// Ett annat land börjar med sin första grupp.
  void _pickRegion(String code) {
    GmRegion.pickTab(code);
    GmChannels.select(null);
    _chanIndex = 0;
    _popIndex = 0;
    _chanWin.first = 0;
    _popWin.first = 0;
    _restart = true;
    _recompute(notify: false);
  }

  KeyEventResult _vertical(int step) {
    if (step > 0 && _zone != _Zone.rail) _hint.done();
    switch (_zone) {
      case _Zone.rail:
        _railIndex = (_railIndex + step).clamp(0, gmRailItems.length - 1);
      case _Zone.regions:
        if (step > 0) _zone = _groups.isEmpty ? _Zone.channels : _Zone.groups;
      case _Zone.groups:
        if (step < 0 && GmRegion.tabs.isNotEmpty) _zone = _Zone.regions;
        if (step > 0 && _channels.isNotEmpty) {
          _zone = _Zone.channels;
        } else if (step > 0 && _popular.isNotEmpty) {
          _zone = _Zone.popular;
        }
      case _Zone.channels:
        if (step > 0 && _popular.isNotEmpty) _zone = _Zone.popular;
        if (step < 0 && _groups.isNotEmpty) {
          _zone = _Zone.groups;
        } else if (step < 0 && GmRegion.tabs.isNotEmpty) {
          _zone = _Zone.regions;
        }
      case _Zone.popular:
        if (step < 0 && _channels.isNotEmpty) {
          _zone = _Zone.channels;
        } else if (step < 0 && _groups.isNotEmpty) {
          _zone = _Zone.groups;
        }
    }
    _moved();
    return KeyEventResult.handled;
  }

  void _activate() {
    switch (_zone) {
      case _Zone.rail:
        _openRail(_railIndex);
      case _Zone.regions:
      case _Zone.groups:
        if (_channels.isNotEmpty) _zone = _Zone.channels;
        _moved();
      case _Zone.channels:
        if (_channels.isEmpty) return;
        final c = _channels[_chanIndex], list = _channels;
        if (GmChannels.enabled) {
          _hold.down(() => _play(c, list), () => _favorite(c));
        } else {
          _play(c, list);
        }
      case _Zone.popular:
        if (_popular.isNotEmpty) _playItem(_popular[_popIndex]);
    }
  }

  /// Håll inne OK: lägg till eller ta bort favoriten.
  Future<void> _favorite(Channel c) async {
    final text = await GmChannels.toggle(c);
    if (mounted) _say(text);
  }

  void _playItem(GmNowItem item) {
    final p = item.program;
    if (!item.live && p != null) {
      _say(gmStartsText(p.title, p.start, DateTime.now(), item.channel.name));
      return;
    }
    _play(item.channel, [
      for (final i in _popular)
        if (i.live) i.channel
    ]);
  }

  void _openRail(int index) {
    _railIndex = index;
    final id = gmRailItems[index].id;
    switch (id) {
      case 'profil':
        unawaited(_pickProfile());
      case 'hem':
        _push(const GmVodScreen(home: true));
      case 'sok':
        _push(const GmSearchScreen());
      case 'konto':
        _push(const GmAccountScreen());
      case 'installningar':
        _push(const SettingsMenuScreen());
      case 'tabla':
        _push(GmGuideScreen(initialChannel: _focusedChannel));
      case 'sport':
        _push(const GmSportScreen());
      case 'ppv':
        _push(const GmSportScreen(ppvOnly: true));
      case 'barn':
        _push(const GmKidsScreen());
      case 'film':
        _push(const GmVodScreen(series: false));
      case 'serier':
        _push(const GmVodScreen(series: true));
      default:
        final section = GmSection.values.byName(id);
        _section = section;
        _chanIndex = 0;
        _popIndex = 0;
        _chanWin.first = 0;
        _popWin.first = 0;
        _restart = true;
        _recompute(notify: false);
        _zone = _channels.isNotEmpty ? _Zone.channels : _Zone.rail;
        if (_channels.isEmpty) {
          _say(gt('live.noneIn', {'section': gmRailItems[index].label}));
        }
        _moved();
    }
  }

  // ---------- Öppnat utifrån (AI-verktygen, fjärrens knappar) ----------

  /// Räknas upp när allt ovanför stängs utifrån: sidorna som då försvinner
  /// öppnar inget nytt härifrån.
  var _jumps = 0;

  @override
  BuildContext get homeContext => context;

  @override
  void showHome() {
    if (GmProfiles.active == null && GmProfiles.all.isNotEmpty) {
      throw VesperToolError('Nobody has picked a profile on the TV yet.');
    }
    _jumps++;
    _push(
        GmProfiles.kids ? const GmKidsScreen() : const GmVodScreen(home: true),
        clear: true);
  }

  @override
  void showPage(Widget page) => _push(page);

  @override
  ModalRoute<dynamic>? get guideRoute => ModalRoute.of(context);

  @override
  void openGuide() => openSection('guide');

  @override
  void showPlayingGroup() {}

  @override
  void guideLayoutBehindPlayer() {}

  /// Vespers sektioner på GM:s sidor ([GuideKey.openSection] har stängt allt
  /// ovanför).
  @override
  bool openSection(String section, {String? query}) {
    if (GmProfiles.active == null && GmProfiles.all.isNotEmpty) return false;
    _jumps++;
    if (GmProfiles.kids) {
      _openRail(gmRailIndexOf('barn'));
      return section == 'home';
    }
    final id = switch (section) {
      'tv' => 'sverige',
      'guide' => 'tabla',
      'movies' || 'hub' => 'film',
      'series' => 'serier',
      'home' => 'hem',
      'sports' => 'sport',
      'settings' => 'installningar',
      _ => null,
    };
    if (section == 'search') {
      _push(GmSearchScreen(query: query ?? ''));
    } else if (id != null) {
      _openRail(gmRailIndexOf(id));
    } else {
      _openRail(gmRailIndexOf('hem'));
      return false;
    }
    return true;
  }

  /// [clear]: stäng allt ovanför samtidigt.
  void _push(Widget page, {bool clear = false}) {
    final jump = _jumps;
    final nav = Navigator.of(context);
    final route = MaterialPageRoute<Object?>(builder: (_) => page);
    final here = ModalRoute.of(context);
    // En GM-sida kan lämnas med ett menyval: då öppnas det valet härifrån.
    (clear
            ? nav.pushAndRemoveUntil(route, (r) => r == here || r.isFirst)
            : nav.push(route))
        .then((picked) {
      if (!mounted || jump != _jumps) return;
      _focus.requestFocus();
      _recompute();
      _offerUpdate();
      if (picked is String) {
        _openRail(gmRailIndexOf(picked));
      } else if (GmProfiles.kids) {
        // En barnprofil ser aldrig Live-start.
        _openRail(gmRailIndexOf('barn'));
      } else {
        setState(() => _railIndex = gmRailIndexOf('sverige'));
      }
    });
  }

  /// Samma ordning som Vespers egen startsida: zapplistan sätts, kanalen
  /// startas och först därefter öppnas spelaren.
  Future<void> _play(Channel channel, List<Channel> list) async {
    if (_opening) return;
    _opening = true;
    try {
      final jump = _jumps;
      await gmPlayLive(context, channel, list);
      if (!mounted || jump != _jumps) return;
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
                  child: GmHeroImage(_heroImage, fallback: const _HeroPlate()),
                ),
              ),
              const Positioned.fill(
                  child: RepaintBoundary(child: _HeroShade())),
              if (GmRegion.tabs.isNotEmpty)
                Positioned(
                  left: 160,
                  top: 48,
                  child: GmRegionTabs(
                      focused: _zone == _Zone.regions,
                      onTap: (code) {
                        _pickRegion(code);
                        _moved();
                      }),
                ),
              if (_groups.isNotEmpty)
                Positioned(
                  left: 160,
                  right: 40,
                  top: GmRegion.tabs.isEmpty ? 48 : 108,
                  child: GmGroupRow(
                      row: _groups,
                      selected: _group,
                      focused: _zone == _Zone.groups,
                      onTap: (id) {
                        _pickGroup(id);
                        _moved();
                      }),
                ),
              Positioned(
                left: 160,
                top: 170,
                width: 900,
                child: _hero(channel, program, now),
              ),
              Positioned(
                left: 140,
                right: 0,
                top: 484,
                height: 196,
                child: _channelRow(now),
              ),
              Positioned(
                left: 140,
                right: 0,
                top: 698,
                child: _popularRow(now),
              ),
              if (_popular.isNotEmpty &&
                  _notice == null &&
                  _hint.show(GmProfiles.active?.id,
                      visible: ModalRoute.of(context)?.isCurrent ?? true))
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 10,
                  child: Text(gt('live.downHint'),
                      textAlign: TextAlign.center,
                      style: gmStyle(19, color: gmMuted)),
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
                    left: 0, right: 0, bottom: 36, child: GmNotice(_notice!)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _hero(Channel? channel, EpgProgram? p, DateTime now) {
    if (channel == null) {
      final text = !_hasPlaylists
          ? gt('live.noList')
          : _manager.isLoading
              ? gt('common.loadingChannels')
              : gt('common.noChannels');
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(gt('live.title'),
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
            if (p != null && _focusedLive) const GmTag.live(),
            if (p != null && !_focusedLive) GmTag(gt('tag.soon')),
            for (final t in gmProgramTags(p)) GmTag(t),
            if (catchup != null) GmTag(catchup),
          ],
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: 820,
          child: Text(
              p?.description ?? (p == null ? gt('epg.noInfoChannel') : ''),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: gmStyle(23, color: gmSoft, height: 1.45)),
        ),
      ],
    );
  }

  Widget _channelRow(DateTime now) {
    if (_channels.isEmpty) {
      return Padding(
        padding: const EdgeInsets.only(left: 20, top: 60),
        child: Text(
            _groups.isNotEmpty && _group == GmChannels.recent
                ? gt('group.recentNone')
                : '',
            style: gmStyle(26, color: gmSoft)),
      );
    }
    final focusedHere = _zone == _Zone.channels;
    return ListView.builder(
      controller: _chanWin.controller,
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(left: 20, right: 40),
      itemCount: _channels.length,
      itemExtent: GmChannelCard.pitch,
      itemBuilder: (context, i) {
        final c = _channels[i];
        final focused = focusedHere && i == _chanIndex;
        final card = GmChannelCard(
            channel: c,
            program: _epg.getCurrentProgram(c.epgId),
            next: _epg.getNextProgram(c.epgId),
            now: now,
            focused: focused,
            favorite: GmChannels.enabled && GmChannels.isFavorite(c),
            onHold: GmChannels.enabled ? () => _favorite(c) : null,
            onTap: () {
              _zone = _Zone.channels;
              _chanIndex = i;
              _moved();
              _play(c, _channels);
            });
        return Align(
          alignment: Alignment.centerLeft,
          child: Transform.scale(
            scale: focused ? 1.08 : 1,
            alignment: Alignment.centerLeft,
            // Kortet efter det markerade flyttas åt sidan av förstoringen.
            child: Transform.translate(
              offset: Offset(focusedHere && i > _chanIndex ? 18 : 0, 0),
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
        Padding(
          padding: const EdgeInsets.only(left: 20),
          child: Text(gmSpotlightTitle(_section),
              style: gmStyle(36, weight: FontWeight.w500, color: gmMuted)),
        ),
        const SizedBox(height: 22),
        SizedBox(
          height: 275,
          child: ListView.builder(
            controller: _popWin.controller,
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.only(left: 20, right: 40),
            itemCount: _popular.length,
            itemExtent: _popPitch,
            itemBuilder: (context, i) {
              final item = _popular[i];
              return Align(
                alignment: Alignment.topLeft,
                child: GmProgramCard(
                  channel: item.channel,
                  program: item.program,
                  live: item.live,
                  now: now,
                  focused: focusedHere && i == _popIndex,
                  onTap: () {
                    _zone = _Zone.popular;
                    _popIndex = i;
                    _moved();
                    _playItem(item);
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
              colors: [
                gmBg,
                Color(0xD906101A),
                Color(0x4006101A),
                Color(0x0006101A)
              ],
              stops: [.2, .42, .7, 1],
            ),
          ),
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.bottomCenter,
              end: Alignment.topCenter,
              colors: [gmBg, Color(0xE006101A), Color(0x0006101A)],
              stops: [.38, .55, .77],
            ),
          ),
        ),
      ],
    );
  }
}
