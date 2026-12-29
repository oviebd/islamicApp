import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/duas.dart';
import 'package:sunnah/data/quran.dart';
import 'package:sunnah/data/zikr.dart';

void main() {
  final quran = [
    for (final d in [for (final g in duaGroups) ...g.duas, ...prayerWords])
      if (d.source.startsWith('Quran')) (d.arabic, d.ayat),
    for (final s in zikrSets)
      for (final d in s.duas)
        if (d.ayat.isNotEmpty) (d.arabic, d.ayat),
  ];

  test('every Quran dua says where its ayat end', () {
    final ids = [
      for (final d in [for (final g in duaGroups) ...g.duas, ...prayerWords])
        if (d.source.startsWith('Quran')) d.id,
    ];
    expect(ids.toSet(), duaAyat.keys.toSet());
  });

  test('cutting into ayat changes no letter and loses no word', () {
    expect(quran, isNotEmpty);
    for (final (arabic, suras) in quran) {
      final lines = arabic.split('\n');
      expect(suras.length, lines.length);
      for (final (i, s) in suras.indexed) {
        expect(s.words.reduce((a, b) => a + b), lines[i].split(' ').length);
      }
      expect(
        [
          for (final p in passages(arabic, suras)) ...[
            if (p.sura?.bismillah == Bismillah.first) p.opening!.$1,
            ...p.ayat.map((a) => a.$1),
          ],
        ].join(' '),
        lines.join(' '),
      );
    }
  });

  test('every Quran part of a dhikr is marked', () {
    for (final s in zikrSets) {
      for (final d in s.duas) {
        final isQuran =
            d.source.startsWith('Quran') || d.arabic.split('\n').length > 1;
        expect(d.ayat.isNotEmpty, isQuran, reason: d.source);
      }
    }
  });

  test('a mark holds the number in Arabic digits', () {
    expect(ayahMark(255), '\u06DD\u0662\u0665\u0665');
  });

  test('the shared text has the numbers', () {
    final d = findDua('q-prayer')!;
    expect(d.asText, contains(ayahMark(40)));
    expect(d.asText, contains(ayahMark(41)));
  });
}
