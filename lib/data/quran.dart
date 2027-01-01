// Where the ayat of the Quran texts end, as counts of words, so the Arabic is
// never retyped. The text is the Indo-Pak one of DigitalKhatt, and the counts
// are the ones tool/indopak.py printed on 1 January 2027.

import 'duas.dart';

/// The part of one sura that a text holds.
class Sura {
  const Sura(
    this.ayah,
    this.words, {
    this.name = '',
    this.number = 0,
    this.bismillah = Bismillah.none,
  });

  /// The number of the first ayah.
  final int ayah;

  /// How many words each ayah has.
  final List<int> words;

  /// Said above the words, where several suras stand together.
  final String name;
  final int number;

  final Bismillah bismillah;
}

enum Bismillah {
  none,

  /// Read before the sura, and not one of its ayat.
  above,

  /// Read first and given no number, as this text prints al-Fatiha.
  first,
}

const _ikhlas = Sura(
  1,
  [4, 2, 4, 5],
  name: 'Al-Ikhlas',
  number: 112,
  bismillah: Bismillah.above,
);
const _falaq = Sura(
  1,
  [4, 4, 5, 5, 5],
  name: 'Al-Falaq',
  number: 113,
  bismillah: Bismillah.above,
);
const _nas = Sura(
  1,
  [4, 2, 2, 4, 5, 3],
  name: 'An-Nas',
  number: 114,
  bismillah: Bismillah.above,
);

const _quls = [_ikhlas, _falaq, _nas];

/// The three suras said together.
const quls = _quls;

/// Each of them where it is said by itself, under its name.
const ikhlasOnly = [_ikhlas];
const falaqOnly = [_falaq];
const nasOnly = [_nas];

const kursi = [
  Sura(255, [50], number: 2),
];

const endOfBaqarah = [
  Sura(285, [27, 49], number: 2),
];

/// The duas that are words of the Quran, by their id.
const duaAyat = {
  'kursi': kursi,
  'baqarah-end': endOfBaqarah,
  'kafirun': [
    Sura(1, [3, 4, 5, 5, 5, 4], bismillah: Bismillah.above),
  ],
  'ikhlas': [
    Sura(1, [4, 2, 4, 5], bismillah: Bismillah.above),
  ],
  'falaq': [
    Sura(1, [4, 4, 5, 5, 5], bismillah: Bismillah.above),
  ],
  'nas': [
    Sura(1, [4, 2, 2, 4, 5, 3], bismillah: Bismillah.above),
  ],
  'q-fatiha': [
    Sura(1, [4, 4, 2, 3, 4, 3, 4, 5], bismillah: Bismillah.first),
  ],
  'q-good': [
    Sura(201, [11]),
  ],
  'q-firm': [
    Sura(8, [15]),
  ],
  'q-forgive': [
    Sura(23, [11]),
  ],
  'q-prayer': [
    Sura(40, [9, 8]),
  ],
  'q-parents': [
    Sura(24, [5]),
  ],
  'q-ease': [
    Sura(25, [4, 3, 4, 2]),
  ],
  'q-knowledge': [
    Sura(114, [3]),
  ],
  'q-family': [
    Sura(74, [11]),
  ],
  'q-suffice': [
    Sura(173, [4]),
  ],
};

/// The first four words of al-Fatiha, taken from the stored text.
String get bismillah =>
    findDua('q-fatiha')!.arabic.split(' ').take(4).join(' ');

/// The end of an ayah with its number, as a mushaf marks it.
String ayahMark(int n) =>
    '\u06DD${[for (final d in '$n'.codeUnits) String.fromCharCode(0x660 + d - 0x30)].join()}';

/// One stretch of a text to show: a sura, or all of a text that is not Quran.
class Passage {
  const Passage({this.sura, this.opening, required this.ayat});

  final Sura? sura;

  /// The Bismillah on its own line, with its number where it is an ayah.
  final (String, int?)? opening;

  /// The words and the number of each ayah. No number outside the Quran.
  final List<(String, int?)> ayat;
}

/// [arabic] cut where its ayat end. A new line separates its suras.
List<Passage> passages(String arabic, List<Sura> suras) {
  if (suras.isEmpty) {
    return [
      Passage(ayat: [(arabic, null)]),
    ];
  }
  final lines = arabic.split('\n');
  return [for (final (i, s) in suras.indexed) _passage(lines[i], s)];
}

Passage _passage(String line, Sura s) {
  final words = line.split(' ');
  var at = 0;
  final ayat = <(String, int?)>[
    for (final (i, n) in s.words.indexed)
      (
        words.sublist(at, at += n).join(' '),
        // The Bismillah of al-Fatiha stands before its first ayah.
        s.bismillah == Bismillah.first ? s.ayah + i - 1 : s.ayah + i,
      ),
  ];
  assert(at == words.length);
  return Passage(
    sura: s,
    opening: switch (s.bismillah) {
      Bismillah.none => null,
      Bismillah.above => (bismillah, null),
      Bismillah.first => (ayat.removeAt(0).$1, null),
    },
    ayat: ayat,
  );
}

/// The text with its Bismillah and ayah numbers, to send to a friend.
String markedArabic(String arabic, List<Sura> suras) {
  String marked((String, int?) a) =>
      a.$2 == null ? a.$1 : '${a.$1}\u00a0${ayahMark(a.$2!)}';
  return [
    for (final p in passages(arabic, suras)) ...[
      if (p.opening case final o?) marked(o),
      p.ayat.map(marked).join(' '),
    ],
  ].join('\n');
}
