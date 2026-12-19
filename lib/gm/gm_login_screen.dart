// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: inloggningen runt appen.
//
//   GmGate ligger runt Live-start. Utan token visas inloggningsskärmen med
//   en stor kod, adressen och en QR-kod; koden räknar ner och byts av sig
//   själv. Ett konto som gått ut eller spärrats får en egen skärm. Kontosidan
//   (menyn > Konto) visar enhetens namn, konto, giltig till och Logga ut.
import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../l10n/gm/gm_l10n.dart';
import '../services/app_preferences.dart';
import '../services/playback_service.dart';
import '../services/playlist_manager.dart';
import '../services/storage_service.dart';
import 'gm_auth.dart';
import 'gm_profiles.dart';
import 'gm_ui.dart';
import 'gm_vod.dart';
import 'gm_quality.dart';
import 'gm_xtream.dart';

const _bg = BoxDecoration(
  gradient: RadialGradient(
    center: Alignment(0, -.3),
    radius: .9,
    colors: [Color(0xFF12304A), gmBg],
    stops: [0, .7],
  ),
);
const _hint = Color(0xFF9FB3C3);

/// Visar [child] när enheten är inloggad och kontot får användas.
class GmGate extends StatefulWidget {
  const GmGate({super.key, required this.child});
  final Widget child;

  @override
  State<GmGate> createState() => _GmGateState();
}

class _GmGateState extends State<GmGate> with WidgetsBindingObserver {
  Timer? _timer;
  var _last = GmAuthState.unknown;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    GmAuth.state.addListener(_changed);
    unawaited(GmAuth.init());
    _timer = Timer.periodic(
        const Duration(minutes: 15), (_) => unawaited(GmAuth.refresh()));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    GmAuth.state.removeListener(_changed);
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) unawaited(GmAuth.refresh());
  }

  void _changed() {
    final now = GmAuth.state.value;
    final was = _last;
    _last = now;
    if (!mounted) return;
    final manager = context.read<PlaylistManager>();
    if (now == GmAuthState.signedIn && was != GmAuthState.signedIn) {
      unawaited(GmXtream.ensure(manager, context.read<StorageService>()));
    } else if (now == GmAuthState.signedOut && was != GmAuthState.unknown) {
      unawaited(GmXtream.remove(manager));
    }
    if (was == GmAuthState.signedIn && now != GmAuthState.signedIn) {
      // Utloggad eller utgånget mitt i något: stäng allt som ligger ovanpå och
      // stoppa det som spelas.
      GmProfiles.active = null;
      GmProfiles.all = const [];
      try {
        unawaited(context.read<PlaybackService>().stop());
      } catch (_) {}
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Navigator.of(context).popUntil((r) => r.isFirst);
      });
    }
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return switch (GmAuth.state.value) {
      GmAuthState.unknown =>
        const GmCanvas(banner: false, child: DecoratedBox(decoration: _bg)),
      GmAuthState.signedOut => const GmLoginScreen(),
      GmAuthState.expired => const GmBlockedScreen(expired: true),
      GmAuthState.disabled => const GmBlockedScreen(expired: false),
      GmAuthState.signedIn => widget.child,
    };
  }
}

/// Inloggning med enhetskod.
class GmLoginScreen extends StatefulWidget {
  const GmLoginScreen({super.key});

  @override
  State<GmLoginScreen> createState() => _GmLoginScreenState();
}

class _GmLoginScreenState extends State<GmLoginScreen> {
  final _focus = FocusNode(debugLabel: 'gm-login');
  GmDeviceCode? _code;
  Timer? _tick;
  Timer? _pollTimer;
  String? _notice;
  var _loading = false;
  var _closed = false;

  @override
  void initState() {
    super.initState();
    _tick = Timer.periodic(const Duration(seconds: 1), (_) => _second());
    unawaited(_newCode());
  }

  @override
  void dispose() {
    _closed = true;
    _tick?.cancel();
    _pollTimer?.cancel();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _newCode() async {
    if (_loading || _closed) return;
    _loading = true;
    _pollTimer?.cancel();
    final code = await GmAuth.requestCode(
        tv: context.read<AppPreferences>().isTelevision);
    _loading = false;
    if (_closed || !mounted) return;
    setState(() {
      _code = code;
      if (code == null) {
        _notice = gt('login.hubDown');
      } else if (_notice == gt('login.hubDown')) {
        _notice = null;
      }
    });
    if (code == null) {
      _pollTimer = Timer(const Duration(seconds: 15), _newCode);
    } else {
      _schedule(code, code.interval);
    }
  }

  void _schedule(GmDeviceCode code, Duration wait) {
    _pollTimer?.cancel();
    _pollTimer = Timer(wait, () => _poll(code, wait));
  }

  Future<void> _poll(GmDeviceCode code, Duration wait) async {
    if (_closed || _code != code) return;
    final res = await GmAuth.poll(code);
    if (_closed || !mounted || _code != code) return;
    switch (res) {
      case GmPoll.done:
        return; // GmGate byter skärm
      case GmPoll.pending:
      case GmPoll.offline:
        _schedule(code, wait);
      case GmPoll.slowDown:
        _schedule(code, wait + const Duration(seconds: 5));
      case GmPoll.denied:
        setState(() => _notice = gt('login.denied'));
        unawaited(_newCode());
      case GmPoll.expired:
        unawaited(_newCode());
    }
  }

  void _second() {
    final code = _code;
    if (code == null || !mounted) return;
    if (DateTime.now().isAfter(code.expires)) {
      unawaited(_newCode());
    } else {
      setState(() {});
    }
  }

  String get _left {
    final code = _code;
    if (code == null) return '';
    final s = code.expires.difference(DateTime.now()).inSeconds.clamp(0, 5999);
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyDownEvent && gmIsSelectKey(event.logicalKey)) {
      unawaited(_newCode());
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final code = _code;
    final address = (code?.uri ?? 'epg.goldenmonkey.tv/aktivera')
        .replaceFirst(RegExp(r'^https?://'), '');
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: GmCanvas(
        banner: false,
        child: DecoratedBox(
          decoration: _bg,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 150, vertical: 110),
            child:
                Row(crossAxisAlignment: CrossAxisAlignment.center, children: [
              Expanded(
                child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(gt('login.title'),
                          style: gmStyle(64, weight: FontWeight.w700)),
                      const SizedBox(height: 28),
                      Text(gt('login.step1'),
                          style: gmStyle(30, color: gmSoft)),
                      const SizedBox(height: 10),
                      Text(address,
                          style: gmStyle(46,
                              weight: FontWeight.w700, color: gmAccent)),
                      const SizedBox(height: 26),
                      Text(gt('login.step2'),
                          style: gmStyle(30, color: gmSoft)),
                      const SizedBox(height: 22),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 44, vertical: 18),
                        decoration: BoxDecoration(
                            color: gmPanel,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: gmChipSolid, width: 3)),
                        child: Text(code?.userCode ?? '···· ····',
                            style: gmStyle(132, weight: FontWeight.w800)
                                .copyWith(
                                    letterSpacing: 10,
                                    fontFeatures: const [
                                  FontFeature.tabularFigures()
                                ])),
                      ),
                      const SizedBox(height: 26),
                      Text(
                          code == null
                              ? gt('login.loading')
                              : gt('login.valid', {'time': _left}),
                          style: gmStyle(26, color: _hint)),
                      const SizedBox(height: 14),
                      SizedBox(
                        height: 34,
                        child: Text(_notice ?? '',
                            style: gmStyle(26,
                                weight: FontWeight.w600, color: gmFocusYellow)),
                      ),
                    ]),
              ),
              const SizedBox(width: 80),
              Column(mainAxisSize: MainAxisSize.min, children: [
                Container(
                  width: 440,
                  height: 440,
                  padding: const EdgeInsets.all(22),
                  decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(28)),
                  child: code == null
                      ? null
                      : QrImageView(
                          data: code.uriComplete,
                          padding: EdgeInsets.zero,
                          backgroundColor: Colors.white),
                ),
                const SizedBox(height: 22),
                Text(gt('login.scan'), style: gmStyle(26, color: _hint)),
              ]),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Två knappar sida vid sida som styrs med vänster/höger och OK.
class _Buttons extends StatelessWidget {
  const _Buttons(this.labels, this.index, this.onTap);
  final List<String> labels;
  final int index;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      for (var i = 0; i < labels.length; i++)
        GestureDetector(
          onTap: () => onTap(i),
          child: Container(
            margin: EdgeInsets.only(left: i == 0 ? 0 : 28),
            padding: const EdgeInsets.symmetric(horizontal: 44, vertical: 18),
            decoration: BoxDecoration(
                color: i == index ? gmText : gmChipSolid,
                borderRadius: BorderRadius.circular(14)),
            child: Text(labels[i],
                style: gmStyle(30,
                    weight: FontWeight.w700,
                    color: i == index ? gmInk : gmText)),
          ),
        ),
    ]);
  }
}

/// Kontot har gått ut eller spärrats.
class GmBlockedScreen extends StatefulWidget {
  const GmBlockedScreen({super.key, required this.expired});
  final bool expired;

  @override
  State<GmBlockedScreen> createState() => _GmBlockedScreenState();
}

class _GmBlockedScreenState extends State<GmBlockedScreen> {
  var _index = 0;
  var _busy = false;
  String? _notice;

  Future<void> _retry() async {
    setState(() {
      _busy = true;
      _notice = null;
    });
    await GmAuth.refresh();
    if (!mounted) return;
    setState(() {
      _busy = false;
      _notice = gt('account.stillOff');
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.arrowLeft ||
        k == LogicalKeyboardKey.arrowRight) {
      setState(() => _index = 1 - _index);
      return KeyEventResult.handled;
    }
    if (gmIsSelectKey(k)) {
      _act(_index);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _act(int i) {
    if (_busy) return;
    setState(() => _index = i);
    unawaited(i == 0 ? _retry() : GmAuth.signOut());
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: GmCanvas(
        banner: false,
        child: DecoratedBox(
          decoration: _bg,
          child: Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Icon(widget.expired ? Icons.event_busy : Icons.lock_outline,
                  size: 120, color: gmFocusYellow),
              const SizedBox(height: 36),
              Text(
                  widget.expired
                      ? gt('account.expired')
                      : gt('account.blocked'),
                  style: gmStyle(64, weight: FontWeight.w700)),
              const SizedBox(height: 20),
              Text(gt('account.contact'), style: gmStyle(34, color: gmSoft)),
              if (GmAuth.account.isNotEmpty) ...[
                const SizedBox(height: 14),
                Text(gt('account.is', {'name': GmAuth.account}),
                    style: gmStyle(26, color: _hint)),
              ],
              const SizedBox(height: 56),
              _Buttons(
                  [gt('account.retry'), gt('account.signOut')], _index, _act),
              const SizedBox(height: 28),
              SizedBox(
                height: 34,
                child: Text(_busy ? gt('account.checking') : (_notice ?? ''),
                    style: gmStyle(26, color: _hint)),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Menyn > Konto: enhetens namn, konto, giltig till och Logga ut.
class GmAccountScreen extends StatefulWidget {
  const GmAccountScreen({super.key});

  @override
  State<GmAccountScreen> createState() => _GmAccountScreenState();
}

class _GmAccountScreenState extends State<GmAccountScreen> {
  var _index = 0;
  var _sure = false;
  GmVodCaps _caps = const GmVodCaps({});
  String? _notice;

  @override
  void initState() {
    super.initState();
    GmAuth.info.addListener(_changed);
    GmQuality.changed.addListener(_changed);
    unawaited(GmAuth.refresh());
    GmVod.caps().then((c) {
      if (mounted) setState(() => _caps = c);
    }).catchError((_) {});
  }

  @override
  void dispose() {
    GmAuth.info.removeListener(_changed);
    GmQuality.changed.removeListener(_changed);
    super.dispose();
  }

  /// Högsta kvalitet: OK går till nästa val, sparat på enheten i hubben.
  Future<void> _nextQuality() async {
    const all = GmQuality.choices;
    final next = all[(all.indexOf(GmQuality.setting) + 1) % all.length];
    final ok = await GmQuality.set(next);
    if (mounted) {
      setState(() => _notice = ok ? null : gt('quality.saveFailed'));
    }
  }

  void _changed() {
    if (mounted) setState(() {});
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final k = event.logicalKey;
    if (k == LogicalKeyboardKey.arrowLeft ||
        k == LogicalKeyboardKey.arrowRight) {
      setState(() {
        _index = (_index + (k == LogicalKeyboardKey.arrowRight ? 1 : -1))
            .clamp(0, 2);
        _sure = false;
      });
      return KeyEventResult.handled;
    }
    if (gmIsSelectKey(k)) {
      _act(_index);
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _act(int i) {
    if (i == 0) {
      Navigator.of(context).maybePop();
    } else if (i == 1) {
      setState(() => _index = i);
      unawaited(_nextQuality());
    } else if (!_sure || _index != i) {
      setState(() {
        _index = i;
        _sure = true;
      });
    } else {
      unawaited(GmAuth.signOut());
    }
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(children: [
          SizedBox(
              width: 300, child: Text(label, style: gmStyle(30, color: _hint))),
          Expanded(
              child: Text(value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: gmStyle(34, weight: FontWeight.w600))),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final e = GmAuth.expires;
    final d = GmAuth.daysLeft;
    final until = e == null
        ? gt('account.forever')
        : d == null
            ? gmFullDate(e)
            : d <= 0
                ? gt('account.untilToday', {'date': gmFullDate(e)})
                : gtn('account.until', d, {'date': gmFullDate(e)});
    return Focus(
      autofocus: true,
      onKeyEvent: _onKey,
      child: GmCanvas(
        child: DecoratedBox(
          decoration: _bg,
          child: Center(
            child: SizedBox(
              width: 1100,
              child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(gt('account.title'),
                        style: gmStyle(64, weight: FontWeight.w700)),
                    const SizedBox(height: 36),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 40, vertical: 22),
                      decoration: BoxDecoration(
                          color: gmPanel,
                          borderRadius: BorderRadius.circular(20)),
                      child: Column(children: [
                        _row(
                            gt('account.device'),
                            GmAuth.deviceName.isEmpty
                                ? '–'
                                : GmAuth.deviceName),
                        _row(gt('account.title'),
                            GmAuth.account.isEmpty ? '–' : GmAuth.account),
                        if (GmAuth.list.isNotEmpty)
                          _row(gt('account.list'), GmAuth.list),
                        _row(gt('account.validTo'), until),
                        _row(gt('quality.max'), GmQuality.label(_caps)),
                      ]),
                    ),
                    const SizedBox(height: 22),
                    Text(
                        _notice ??
                            (_index == 1
                                ? gt('quality.maxHint')
                                : gt('account.manage')),
                        style: gmStyle(26, color: _hint)),
                    const SizedBox(height: 44),
                    _Buttons([
                      gt('common.back'),
                      gt('quality.max'),
                      _sure ? gt('account.signOutSure') : gt('account.signOut')
                    ], _index, _act),
                  ]),
            ),
          ),
        ),
      ),
    );
  }
}
