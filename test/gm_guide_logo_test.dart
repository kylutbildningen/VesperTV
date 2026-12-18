// Vesper GM: listan som appen lägger in själv ska ha en tablåadress, och
// hubbens logotyper ska hämtas via appens väg oavsett vilken adress listan
// nämner (felsökt 2026-12-18: box utanför hemnätet utan tablå och loggor).
import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/gm/gm_hub.dart';
import 'package:nox_iptv/gm/gm_xtream.dart';

bool hub(String? u) => const {'192.168.1.194', 'epg.example'}
    .contains(Uri.tryParse(u ?? '')?.host);

void main() {
  group('tablåadressen', () {
    const want = 'http://127.0.0.1:48733/xmltv.php?username=gm&password=lokal';

    test('saknas: sätts', () {
      expect(GmXtream.replacesGuide(null, want, hub: hub), isTrue);
      expect(GmXtream.replacesGuide('', want, hub: hub), isTrue);
    });

    test('redan rätt: rörs inte', () {
      expect(GmXtream.replacesGuide(want, want, hub: hub), isFalse);
    });

    test('mellanhand på annan port eller hubben direkt: byts', () {
      expect(
          GmXtream.replacesGuide(
              'http://127.0.0.1:48734/xmltv.php?username=gm&password=lokal',
              want,
              hub: hub),
          isTrue);
      expect(
          GmXtream.replacesGuide(
              'https://epg.example/xmltv.php?username=a&password=b', want,
              hub: hub),
          isTrue);
    });

    test('egen guide från annat håll: får stå kvar', () {
      expect(
          GmXtream.replacesGuide('https://guide.example/epg.xml.gz', want,
              hub: hub),
          isFalse);
    });
  });

  group('hubbens logotyper', () {
    test('känns igen i alla tre former', () {
      for (final url in [
        'http://192.168.1.194:8091/logos/_SVT1HD_.SVT1.HD.se.8cd211f9.png',
        'https://epg.example/live/logo/35.abcDEF/_SVT1HD_.SVT1.HD.se.8cd211f9.png',
        'https://epg.example/app/logos/_SVT1HD_.SVT1.HD.se.8cd211f9.png',
      ]) {
        expect(GmHub.logoFile(url, hub: hub),
            '_SVT1HD_.SVT1.HD.se.8cd211f9.png',
            reason: url);
      }
    });

    test('andra bilder lämnas', () {
      for (final url in [
        'http://bilder.example/logos/a.png',
        'https://epg.example/vod/img/a.jpg',
        'https://epg.example/live/user/pass/7.ts',
        'https://epg.example/logos/a/b.png',
        '',
        null,
      ]) {
        expect(GmHub.logoFile(url, hub: hub), isNull, reason: '$url');
      }
    });

    test('utan inloggning skrivs inget om', () {
      expect(GmHub.logo('http://192.168.1.194:8091/logos/a.png'), isNull);
    });
  });
}
