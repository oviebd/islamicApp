import 'package:flutter_test/flutter_test.dart';
import 'package:sunnah/data/duas.dart';
import 'package:sunnah/data/pronounce.dart';
import 'package:sunnah/data/zikr.dart';

void main() {
  String of(String id) {
    final d = findDua(id)!;
    return soundOf(d.arabic, d.ayat);
  }

  test('the article joins the word before it', () {
    expect(of('q-fatiha'), startsWith('bismil-laahir-raḥmaanir-raḥeem\n'));
    expect(of('q-fatiha'), contains('alḥamdu lillaahi rabbil-‘aalameen'));
    expect(of('q-fatiha'), endsWith('walaḍ-ḍaalleen'));
    expect(of('after-wudu'), contains('laa ilaaha illal-laahu'));
  });

  test('the last short vowel falls away at a pause', () {
    expect(of('ikhlas'), contains('qul huwal-laahu aḥad\nallaahuṣ-ṣamad'));
    expect(
      pronounce(findDua('wake')!.arabic, bangla: true),
      startsWith('আলহামদু লিল্লা-হিল-লাযী'),
    );
  });

  test('a soft letter, a hamza and a full stop', () {
    expect(of('night-wake'), contains('kulli shay’in qadeer. alḥamdu'));
    expect(
      pronounce(findDua('night-wake')!.arabic, bangla: true),
      contains('শাই’ইন'),
    );
  });

  test('a stopped hamza, the heavens and a ya after an i', () {
    expect(pronounce('أْجُرْنِي'), '’jurnee');
    expect(pronounce('أْجُرْنِي', bangla: true), '’জুরনী');
    expect(pronounce('السَّمَوَاتِ وَ'), startsWith('assamaawaat'));
    expect(pronounce('أَوْدِيَةِ وَ', bangla: true), startsWith('আওদিয়া'));
  });

  test('the article joins over a stop that may be passed', () {
    final said = zikrSet('sleep').duas.first;
    expect(
      soundOf(said.arabic, said.ayat),
      contains('illaa huwal-ḥayyul-qayyoomu'),
    );
    expect(pronounce('هُوَۚ اَلْحَيُّ', bangla: true), 'হুওয়াল-হাইয়্য');
    // After a comma the reader takes breath, and says it.
    expect(pronounce('هُوَ، اَلْحَيُّ'), 'huwa, alḥayy');
  });

  test('every text comes out without Arabic letters left over', () {
    final texts = [
      for (final g in duaGroups) ...g.duas.map((d) => (d.arabic, d.ayat)),
      ...prayerWords.map((d) => (d.arabic, d.ayat)),
      for (final s in zikrSets) ...s.duas.map((d) => (d.arabic, d.ayat)),
    ];
    for (final (arabic, ayat) in texts) {
      for (final bangla in [false, true]) {
        final said = soundOf(arabic, ayat, bangla: bangla);
        expect(said.trim(), isNotEmpty, reason: arabic);
        expect(
          said,
          isNot(matches(RegExp('[\u0600-\u060B\u060D-\u06FF]'))),
          reason: arabic,
        );
      }
    }
  });
}
