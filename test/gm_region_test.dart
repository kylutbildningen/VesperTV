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
  setUp(() => L10n.code = 'sv');

  tearDown(() {
    GmRegion.account = const ['SE'];
    GmProfiles.active = null;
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

  test('Båda ger flikar och märken, Sverige ger ingenting nytt', () {
    use('ALLA');
    expect(GmRegion.tabs, ['SE', 'ES']);
    expect(GmRegion.current, 'SE');
    GmRegion.pickTab('ES');
    expect(GmRegion.current, 'ES');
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
