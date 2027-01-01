import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/ayah_meanings.dart';
import 'package:sunnah/data/duas.dart';
import 'package:sunnah/data/pronounce.dart';
import 'package:sunnah/data/quran.dart';
import 'package:sunnah/data/zikr.dart';
import 'package:sunnah/l10n/content_bn.dart';

void main() {
  test('the ayat joined are the meaning the app already shows', () {
    const texts = {
      'kursi': ['2:255'],
      'baqarah-end': ['2:285', '2:286'],
      'ikhlas': ['112:1', '112:2', '112:3', '112:4'],
      'falaq': ['113:1', '113:2', '113:3', '113:4', '113:5'],
      'nas': ['114:1', '114:2', '114:3', '114:4', '114:5', '114:6'],
    };
    for (final MapEntry(key: id, value: refs) in texts.entries) {
      final whole = findDua(id)!.meaning;
      final en = [for (final r in refs) ayahMeanings[r]!];
      final bn = [for (final e in en) contentBn[e]!];
      // Ayat al-Kursi names its translator after the meaning.
      expect(whole, startsWith(en.join(' ')), reason: id);
      expect(contentBn[whole], startsWith(bn.join(' ')), reason: id);
      if (id != 'kursi') expect(whole, en.join(' '), reason: id);
    }
  });

  test('every ayah of the dhikr has its meaning and its sound', () {
    for (final d in [for (final s in zikrSets) ...s.duas]) {
      if (d.ayat.isEmpty) continue;
      final sounds = <String>[];
      for (final p in passages(d.arabic, d.ayat)) {
        if (p.opening case final o?) sounds.add(pronounce(o.$1));
        for (final a in p.ayat) {
          expect(ayahMeanings, contains('${p.sura!.number}:${a.$2}'));
          sounds.add(pronounce(a.$1));
        }
      }
      // Ayah by ayah it sounds as it does all together.
      expect(sounds.join('\n'), soundOf(d.arabic, d.ayat));
    }
  });
}
