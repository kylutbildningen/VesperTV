// SPDX-License-Identifier: GPL-3.0-only
// Vesper GM: gruppraden, favoriterna och "håll inne OK".
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/gm/gm_groups.dart';
import 'package:nox_iptv/gm/gm_profiles.dart';
import 'package:nox_iptv/gm/gm_region.dart';
import 'package:nox_iptv/l10n/l10n.dart';
import 'package:nox_iptv/models/channel.dart';
import 'package:shared_preferences/shared_preferences.dart';

Channel ch(int sid, String name, String group) => Channel(
    id: 'p::$name',
    rawId: name,
    playlistId: 'p',
    name: name,
    group: group,
    url: 'http://x/$sid.ts',
    streamId: '$sid');

final all = [
  ch(1, 'SVT 1', 'Sverige'),
  ch(2, 'TV4', 'Sverige'),
  ch(3, 'TV4 Sport', 'Sport'),
  ch(4, 'SVT Barn', 'Barn'),
  ch(5, 'La 1', 'ES · Nacionales'),
  ch(6, 'Teledeporte', 'ES · Deportes'),
];

Map<String, dynamic> hub(
        {List<int> favorites = const [],
        List<(String, bool)> groups = const []}) =>
    {
      'favorites': [
        for (final s in favorites) {'token': 't$s', 'stream_id': s}
      ],
      'groups': [
        for (final (id, show) in groups)
          {
            'id': id,
            'name': id.substring(3),
            'region': id.substring(0, 2),
            'show': show
          }
      ],
    };

Future<void> use(int id, String region, {bool kids = false}) async {
  GmRegion.account = const ['SE', 'ES'];
  GmProfiles.active = GmProfile(id, 'A', Colors.red, kids, region: region);
  await GmChannels.load(fetch: false);
}

List<String> ids({String? region}) =>
    [for (final g in GmChannels.row(all, region: region)) g.id];

List<String> names(String group) =>
    [for (final c in GmChannels.channelsIn(all, group)) c.name];

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    GmChannels.reset();
    L10n.code = 'sv';
  });
  tearDown(() {
    GmRegion.account = const ['SE'];
    GmProfiles.active = null;
  });

  test('utan svar från hubben: senast sedda och listans alla grupper',
      () async {
    await use(1, 'SE');
    expect(ids(), ['recent', 'SE:Sverige', 'SE:Sport', 'SE:Barn']);
    expect(GmChannels.group(GmChannels.row(all)), 'SE:Sverige');
  });

  test('favoriterna först, sedan bara valda grupper i vald ordning', () async {
    await use(1, 'SE');
    GmChannels.apply(hub(favorites: [
      3,
      1,
      99
    ], groups: [
      ('SE:Barn', true),
      ('SE:Sport', false),
      ('SE:Sverige', true),
      ('SE:Film', true), // inga kanaler just nu
    ]));
    expect(ids(), ['favorites', 'recent', 'SE:Barn', 'SE:Sverige']);
    expect(names('favorites'), ['TV4 Sport', 'SVT 1']);
    expect(names('SE:Sverige'), ['SVT 1', 'TV4']);
    expect(GmChannels.isFavorite(all[0]), isTrue);
    expect(GmChannels.isFavorite(all[1]), isFalse);
  });

  test('en favorit som inte finns i listan ger ingen tom grupp', () async {
    await use(1, 'SE');
    GmChannels.apply(hub(favorites: [99]));
    expect(ids().first, 'recent');
  });

  test('en grupp hubben inte räknar upp visas sist', () async {
    await use(1, 'SE');
    GmChannels.apply(hub(groups: [('SE:Sport', true), ('SE:Sverige', true)]));
    expect(ids(), ['recent', 'SE:Sport', 'SE:Sverige', 'SE:Barn']);
  });

  test('Spanien och Båda', () async {
    await use(1, 'ES');
    expect(ids(), ['recent', 'ES:Nacionales', 'ES:Deportes']);
    expect(names('ES:Deportes'), ['Teledeporte']);
    expect(GmChannels.label('ES:Deportes'), 'Deportes');
    await use(1, 'ALLA');
    GmChannels.apply(hub(favorites: [6, 1]));
    expect(ids(), [
      'favorites',
      'recent',
      'SE:Sverige',
      'SE:Sport',
      'SE:Barn',
      'ES:Nacionales',
      'ES:Deportes'
    ]);
    expect(names('favorites'), ['Teledeporte', 'SVT 1']);
    expect(GmChannels.label('ES:Deportes'), 'ES · Deportes');
    expect(GmChannels.label('SE:Sport'), 'Sport');
    expect(ids(region: 'ES').last, 'ES:Deportes');
  });

  test('en favorit i ett annat land visas inte', () async {
    await use(1, 'SE');
    GmChannels.apply(hub(favorites: [6, 1]));
    expect(names('favorites'), ['SVT 1']);
  });

  test('senast vald grupp och senast sedda minns per profil', () async {
    await use(1, 'SE');
    GmChannels.select('SE:Sport');
    GmChannels.note(all[0]);
    GmChannels.note(all[2]);
    GmChannels.note(all[0]);
    expect(names('recent'), ['SVT 1', 'TV4 Sport']);

    await use(2, 'SE');
    expect(GmChannels.group(GmChannels.row(all)), 'SE:Sverige');
    expect(names('recent'), isEmpty);

    GmChannels.reset(); // omstart
    await use(1, 'SE');
    expect(GmChannels.group(GmChannels.row(all)), 'SE:Sport');
    expect(names('recent'), ['SVT 1', 'TV4 Sport']);
  });

  test('med Alla byter en vald grupp inte lista', () async {
    await use(1, 'ALLA');
    GmChannels.select('ES:Deportes');
    expect(GmRegion.current, 'ALLA');
    expect(GmChannels.group(GmChannels.row(all)), 'ES:Deportes');
  });

  test('gruppen finns inte kvar: profilens första', () async {
    await use(1, 'SE');
    GmChannels.select('SE:Sport');
    GmChannels.apply(hub(groups: [
      ('SE:Sport', false),
      ('SE:Barn', true),
      ('SE:Sverige', true)
    ]));
    expect(GmChannels.group(GmChannels.row(all)), 'SE:Barn');
  });

  test('hubbens senaste svar gäller tills nästa kommer', () async {
    await use(1, 'SE');
    GmChannels.apply(hub(favorites: [2]));
    GmChannels.reset();
    await use(1, 'SE');
    expect(names('favorites'), ['TV4']);
  });

  test('barnprofilen har ingen grupprad', () async {
    await use(1, 'SE', kids: true);
    expect(GmChannels.enabled, isFalse);
    expect(GmChannels.row(all), isEmpty);
  });

  testWidgets('kort tryck på OK eller håll inne', (tester) async {
    final hold = GmHoldOk();
    final log = <String>[];
    KeyEvent down() => const KeyDownEvent(
        physicalKey: PhysicalKeyboardKey.select,
        logicalKey: LogicalKeyboardKey.select,
        timeStamp: Duration.zero);
    KeyEvent up() => const KeyUpEvent(
        physicalKey: PhysicalKeyboardKey.select,
        logicalKey: LogicalKeyboardKey.select,
        timeStamp: Duration.zero);
    void press() => hold.down(() => log.add('tryck'), () => log.add('håll'));

    hold.up(down()); // inte en släppt tangent
    hold.up(up()); // trycket gjordes på sidan innan
    press();
    expect(log, isEmpty);
    hold.up(up());
    expect(log, ['tryck']);
    await tester.pump(const Duration(seconds: 1));
    expect(log, ['tryck']);

    press();
    await tester.pump(const Duration(milliseconds: 700));
    expect(log, ['tryck', 'håll']);
    hold.up(up());
    expect(log, ['tryck', 'håll']);

    press();
    hold.cancel();
    hold.up(up());
    await tester.pump(const Duration(seconds: 1));
    expect(log, ['tryck', 'håll']);
  });
}
