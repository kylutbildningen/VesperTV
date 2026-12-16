import 'package:flutter_test/flutter_test.dart';
import 'package:nox_iptv/gm/gm_ui.dart';

void main() {
  test('markeringen följer kortet när raden läses om', () {
    expect(gmKeep(['a', 'b', 'c', 'd'], 2, ['c', 'd']), (at: 0, shift: -2));
    expect(gmKeep(['a', 'b'], 1, ['x', 'y', 'a', 'b']), (at: 3, shift: 2));
    expect(gmKeep(['a', 'b'], 1, ['a', 'b', 'x']), (at: 1, shift: 0));
  });

  test('borttaget kort: nästa som finns kvar, annars det före', () {
    expect(gmKeep(['a', 'b', 'c'], 1, ['a', 'c']), (at: 1, shift: 0));
    expect(gmKeep(['a', 'b', 'c'], 2, ['a', 'b']), (at: 1, shift: -1));
    expect(gmKeep(['a', 'b', 'c'], 2, ['x']), (at: 0, shift: 0));
    expect(gmKeep(['a'], 0, const []), (at: 0, shift: 0));
    expect(gmKeep(const [], 0, ['a']), (at: 0, shift: 0));
  });
}
