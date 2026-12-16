// SPDX-License-Identifier: GPL-3.0-only
//
// Vesper GM: starta live och catch-up genom Vespers egen uppspelning, i samma
// ordning som Vespers startsida (zapplista, start, därefter spelaren).
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/channel.dart';
import '../screens/player_screen.dart';
import '../services/external_player.dart';
import '../services/playback_service.dart';

Future<void> gmPlayLive(
    BuildContext context, Channel channel, List<Channel> list,
    {VoidCallback? onOpen}) async {
  final playback = context.read<PlaybackService>();
  final nav = Navigator.of(context);
  playback.zapList = list;
  if (await ExternalPlayer.instance.handOff(channel)) return;
  await playback.play(channel);
  onOpen?.call();
  await nav.push(
      PlayerPageRoute<void>(builder: (_) => PlayerScreen(channel: channel)));
}

/// Spelar [channel] ur arkivet från [at].
Future<void> gmPlayCatchup(BuildContext context, Channel channel, DateTime at,
    List<Channel> list) async {
  final playback = context.read<PlaybackService>();
  final nav = Navigator.of(context);
  playback.zapList = list;
  await playback.playCatchup(channel, at);
  final playing = playback.currentChannel;
  if (playing == null) return;
  await nav.push(
      PlayerPageRoute<void>(builder: (_) => PlayerScreen(channel: playing)));
}
