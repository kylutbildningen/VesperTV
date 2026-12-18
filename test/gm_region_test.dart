import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/l10n/l10n.dart';
import 'package:nox_iptv/gm/gm_hub.dart';
import 'package:nox_iptv/gm/gm_profiles.dart';
import 'package:nox_iptv/gm/gm_region.dart';

GmSportEvent event(String league, String sport, List<String> lands) =>
    GmSportEvent.fromJson({
      'title': 'A – B',
      'league': league,
      'sport': sport,
      'start': '2026-12-16T20:00:00Z',
      'stop': '2026-12-16T22:00:00Z',
      'channels': [
        for (final l in lands)
          {'name': 'K', 'token': 'k', if (l != 'SE') 'country': l}
      ],
    });

void use(String region,
    {bool kids = false, List<String> account = const ['SE', 'ES']}) {
  GmRegion.account = account;
  GmProfiles.active = GmProfile(1, 'A', Colors.red, kids, region: region);
}

void main() {
  final saved = <(int, String)>[];
  var hubUp = true;

  setUp(() {
    L10n.code = 'sv';
    saved.clear();
    hubUp = true;
    GmRegion.saver = (id, list) async {
      if (!hubUp) throw Exception('hubben svarar inte');
      saved.add((id, list));
    };
  });

  tearDown(() {
    GmRegion.account = const ['SE'];
    GmProfiles.active = null;
    GmProfiles.all = const [];
    GmRegion.reset();
  });

  test('profilens val, barnprofil och konto utan Spanien', () {
    use('ES');
    expect(GmRegion.choice, 'ES');
    use('ES', kids: true);
    expect(GmRegion.choice, 'SE');
    use('ALLA', account: ['SE']);
    expect((GmRegion.choice, GmRegion.mixed, GmRegion.tabs.length),
        ('SE', false, 0));
  });

  test('utan eget val gäller kontots första lista, inte Sverige', () {
    use('', account: ['ES', 'SE']);
    expect(GmRegion.choice, 'ES');
    use('FR', account: ['ES', 'SE']);
    expect(GmRegion.choice, 'ES');
  });

  test('listväljaren: Sverige, Spanien och Alla', () async {
    use('SE');
    expect(GmRegion.tabs, ['SE', 'ES', 'ALLA']);
    expect(GmRegion.current, 'SE');
    var told = 0;
    void heard() => told++;
    GmRegion.changed.addListener(heard);
    addTearDown(() => GmRegion.changed.removeListener(heard));
    GmRegion.pickTab('ES');
    expect((GmRegion.current, GmRegion.mixed, told), ('ES', false, 1));
    GmRegion.pickTab('ES');
    expect(told, 1, reason: 'samma lista igen');
    GmRegion.pickTab('ALLA');
    expect((GmRegion.current, GmRegion.mixed), ('ALLA', true));
    GmRegion.pickTab('FR');
    expect(GmRegion.current, 'ALLA', reason: 'listan finns inte på kontot');
    await pumpEventQueue();
    expect(saved, [(1, 'ES'), (1, 'ALLA')], reason: 'sparas på profilen');
  });

  test('listvalet gäller en profil, och barnprofilen har ingen väljare', () {
    use('SE');
    GmRegion.pickTab('ES');
    GmProfiles.active = const GmProfile(2, 'B', Colors.red, false);
    expect(GmRegion.current, 'SE');
    use('ES', kids: true);
    expect(GmRegion.tabs, isEmpty);
    expect(GmRegion.current, 'SE');
    GmRegion.pickTab('ES');
    expect(GmRegion.current, 'SE');
    use('SE', account: ['SE']);
    expect(GmRegion.tabs, isEmpty);
  });

  test('hubben svarar inte: valet gäller på enheten och sparas senare',
      () async {
    use('SE');
    hubUp = false;
    GmRegion.pickTab('ES');
    await pumpEventQueue();
    expect(GmRegion.current, 'ES');
    expect(saved, isEmpty);
    // Profilerna läses om från hubben, som fortfarande säger Sverige.
    hubUp = true;
    GmProfiles.all = [GmProfiles.active!];
    GmRegion.synced();
    await pumpEventQueue();
    expect(GmRegion.current, 'ES');
    expect(saved, [(1, 'ES')]);
    // Hubben har sparat: profilens lista gäller, också när en annan enhet
    // byter den.
    use('ES');
    GmProfiles.all = [GmProfiles.active!];
    GmRegion.synced();
    use('ALLA');
    expect(GmRegion.current, 'ALLA');
  });

  test('Alla ger märken, Sverige ger ingenting nytt', () {
    use('ALLA');
    expect(GmRegion.current, 'ALLA');
    expect(GmRegion.badge(event('', 'Fotboll', ['ES'])), 'ES');
    expect(GmRegion.badge(event('', 'Fotboll', ['ES', 'SE'])), 'SE · ES');
    expect(GmRegion.badge(event('', 'Fotboll', ['SE'])), null);
    use('SE');
    expect(GmRegion.leagues, isEmpty);
    expect(GmRegion.current, 'SE');
  });

  test('spanska ligor', () {
    use('ES');
    List<String> of(String league, [String sport = 'Fotboll']) => [
          for (final l in GmRegion.leagues)
            if (l.has(event(league, sport, ['ES']))) l.name
        ];
    expect(of('LaLiga EA Sports'), ['LaLiga']);
    expect(of('Copa del Rey Mapfre'), ['Copa del Rey']);
    expect(of('Liga de Campeones'), ['Liga de Campeones']);
    expect(of('Liga Endesa', 'Basket'), ['ACB']);
    expect(of('Copa del Rey', 'Basket'), isEmpty);
    expect(of('UEFA Conference League'), isEmpty);
  });
}
