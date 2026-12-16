import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/l10n/sv.dart';
import 'package:nox_iptv/l10n/fr.dart';
import 'package:intl/intl.dart';
import 'package:nox_iptv/l10n/l10n.dart';
import 'package:nox_iptv/utils/time_format.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('Swedish covers every French key', () {
    expect(kFr.keys.where((k) => !kSv.containsKey(k)), isEmpty);
  });

  test('Swedish keeps every {placeholder} of its English key', () {
    final re = RegExp(r'\{[a-zA-Z0-9_]+\}');
    for (final e in kSv.entries) {
      // Den engelska pluraländelsen {s} används inte på svenska.
      final want = re
          .allMatches(e.key)
          .map((m) => m[0])
          .where((m) => m != '{s}' || !e.key.contains(RegExp(r'\w\{s\}')))
          .toList()
        ..sort();
      final got = re.allMatches(e.value).map((m) => m[0]).toList()..sort();
      expect(got, want, reason: e.key);
    }
  });

  test('Swedish has the streams map too', () {
    expect(kFrStreams.keys.where((k) => !kSvStreams.containsKey(k)), isEmpty);
  });

  test('picking Swedish translates the UI and score statuses', () async {
    await L10n.apply('sv');
    expect(L10n.code, 'sv');
    expect(tr('Settings'), 'Inställningar');
    expect(tr('Season {season}', {'season': 2}), 'Säsong 2');
    expect(trSports('Final'), 'Slut');
    expect(trSports('2OT'), '2:a förl.');
    final d = DateTime(2026, 12, 16, 18, 5);
    expect(DateFormat('EEE d MMM').format(d), 'ons 16 dec');
    expect(DateFormat.yMMMd().format(d), '16 dec 2026');
    expect(DateFormat.MMMEd().format(d), 'ons 16 dec');
    expect(TimeFormat.hm.format(d), '18:05');
    expect(trSports('End of 2nd'), 'Slut på 2:a');
    expect(trSports('11th in Pacific Division'), '11:e – Pacific Division');
    await L10n.apply('en');
  });
}
