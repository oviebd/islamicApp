import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/arabic_text.dart';
import 'package:sunnah/data/duas.dart';
import 'package:sunnah/data/zikr.dart';

void main() {
  test('the Bismillah of al-Fatiha has its own line, letter by letter', () {
    final stored = findDua('q-fatiha')!.arabic;
    final shown = bismillahApart(stored);
    expect(shown.split('\n').length, 2);
    expect(shown.replaceAll('\n', ' '), stored);
  });

  test('nothing else is broken into lines', () {
    for (final a in [
      for (final g in duaGroups) ...g.duas.map((d) => d.arabic),
      for (final d in prayerWords)
        if (d.id != 'q-fatiha') d.arabic,
      for (final s in zikrSets) ...s.duas.map((d) => d.arabic),
    ]) {
      expect(bismillahApart(a), a);
    }
  });
}
