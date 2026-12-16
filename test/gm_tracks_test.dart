// SPDX-License-Identifier: GPL-3.0-only
// Vesper GM: språkval för ljud och undertext, sluttid och märken.
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/gm/gm_tracks.dart';
import 'package:nox_iptv/gm/gm_vod.dart';

GmTrackInfo sub(String l, {bool forced = false, bool def = false}) =>
    (lang: l, forced: forced, isDefault: def);

void main() {
  const auto = GmLang(sub: 'auto');

  test('ljud: första hand, andra hand, filens standard, serieval', () {
    expect(gmPickAudio(['eng', 'swe'], auto), 1);
    expect(gmPickAudio(['ger', 'en-US'], auto), 1);
    expect(gmPickAudio(['ger', 'fre'], auto), -1);
    expect(gmPickAudio(['', 'und'], auto), -1);
    expect(gmPickAudio(['swe', 'eng'], auto, remembered: 'en'), 1);
    expect(gmPickAudio(['swe', 'eng'], auto, remembered: 'de'), 0);
    expect(gmPickAudio(['swe', 'eng'], const GmLang(audio: '')), -1);
  });

  test('undertext: svenska när ljudet inte är svenska', () {
    final s = [sub('eng'), sub('swe', forced: true), sub('swe')];
    expect(gmPickSub(s, auto, 'eng'), 2);
    expect(gmPickSub(s, auto, 'swe'), 1, reason: 'bara den tvingade');
    expect(gmPickSub([sub('swe')], auto, 'swe'), -1);
    expect(gmPickSub([sub('eng')], auto, 'eng'), 0, reason: 'andra hand');
    expect(gmPickSub([sub('ger'), sub('fre', def: true)], auto, 'eng'), 1);
    expect(gmPickSub([sub('ger')], auto, 'eng'), -1);
  });

  test('undertext: av, fast språk och serieval', () {
    final s = [sub('eng'), sub('swe', forced: true), sub('swe')];
    expect(gmPickSub(s, const GmLang(), 'eng'), -1);
    expect(gmPickSub(s, const GmLang(sub: 'sv'), 'swe'), 1);
    expect(gmPickSub(s, const GmLang(sub: 'sv'), 'eng'), 2);
    expect(gmPickSub(s, auto, 'eng', remembered: 'off'), -1);
    expect(gmPickSub(s, const GmLang(), 'swe', remembered: 'en'), 0);
  });

  test('språkraderna går runt', () {
    var l = const GmLang();
    l = l.cycle(2, -1);
    expect(l.sub, 'auto');
    expect(l.label(2), 'Svenska när ljudet inte är svenska');
    expect(GmLang.fromJson(l.toJson()).sub, 'auto');
  });

  test('sluttid', () {
    expect(
        gmEnds(const Duration(hours: 2, minutes: 10),
            now: DateTime(2026, 12, 16, 20, 25)),
        '22:35');
    expect(
        gmEnds(const Duration(minutes: 90), now: DateTime(2026, 12, 16, 23, 0)),
        '00:30');
  });

  test('märken: det som faktiskt visas', () {
    const sdr = GmVodCaps({'hevc4k': true, 'displayWidth': 3840});
    const hdr = GmVodCaps({
      'dolbyVision': true, 'hdr10': true, 'displayWidth': 3840 //
    });
    const stats = {
      'width': 3832,
      'height': 1600,
      'hdr': 'dolby_vision',
      'dvBase': 'hdr10',
      'mime': 'video/hevc',
      'audioMime': 'audio/eac3-joc',
      'audioChannels': 6,
      'outPcm': true,
      'outChannels': 6,
    };
    expect(
        gmPlayingBadges(stats, sdr,
            audioLang: 'eng', sub: 'Svenska', service: 'Netflix'),
        [
          '4K', 'DV → SDR', 'HEVC', 'Atmos → 5.1 E-AC3', 'Ljud: Engelska', //
          'Text: Svenska', 'Netflix'
        ]);
    expect(gmPlayingBadges(stats, hdr)[1], 'DV → HDR10');
    expect(gmPlayingBadges({...stats, 'outPcm': false}, hdr)[3], 'Atmos E-AC3');
    expect(gmPlayingBadges(stats, const GmVodCaps({'displayWidth': 1920}))[0],
        '4K → 1080p');
  });

  test('märken per version ur hubbens uppgifter', () {
    final v = {
      'video': {'codec': 'h264', 'width': 1920, 'height': 800, 'hdr': ''},
      'audio': {'codec': 'aac', 'channels': 6, 'atmos': false},
      'audios': [
        {'lang': 'eng'},
        {'lang': 'ger'}
      ],
      'subs': [
        {'lang': 'swe'},
        {'lang': 'dan'}
      ],
      'kbps': 4198,
      'size': 4565913263,
    };
    expect(gmVersionBadges(v, const GmVodCaps({})), [
      '1080p', 'SDR', 'H.264', '5.1 AAC', 'Ljud: Engelska +1', //
      'Text: Svenska +1', '4,2 Mbit/s', '4,6 GB'
    ]);
    expect(gmVersionBadges({'quality': 'HD'}, const GmVodCaps({})), isEmpty);
  });
}
