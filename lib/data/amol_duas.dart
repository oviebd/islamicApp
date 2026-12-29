import 'duas.dart';

/// Words that belong to an amol, and how often its hadith says to say them.
class AmolDua {
  const AmolDua(this.id, [this.times = 1]);

  final String id;
  final int times;

  DailyDua get dua => findDua(id)!;
}

const _iftar = [AmolDua('iftar')];
const _quls = [AmolDua('ikhlas', 3), AmolDua('falaq', 3), AmolDua('nas', 3)];
const _salawat = [
  AmolDua('p-salawat'),
  AmolDua('salawat-2'),
  AmolDua('salawat-short'),
];

/// What to say for an amol, by its id: at most four. The four counted sets are
/// not here, because their words are in the counter. Whole long surahs are not
/// here either.
const amolDuas = <String, List<AmolDua>>{
  // Daily prayer
  'tahajjud': [
    AmolDua('night-wake'),
    AmolDua('tahajjud'),
    AmolDua('tahajjud-2'),
  ],
  'witr': [AmolDua('p-qunut'), AmolDua('witr-end'), AmolDua('p-witr-after')],
  'a004': [AmolDua('kafirun'), AmolDua('ikhlas')],
  'a008': [AmolDua('after-fajr'), AmolDua('adada', 3)],
  'a010': [AmolDua('good-both'), AmolDua('set-right'), AmolDua('guide')],
  'a011': [
    AmolDua('hawqala'),
    AmolDua('adhan-2'),
    AmolDua('p-salawat'),
    AmolDua('adhan'),
  ],
  'a014': [AmolDua('mosque-in'), AmolDua('mosque-in-2')],
  'a015': [AmolDua('after-wudu'), AmolDua('after-wudu-2')],
  'a016': [AmolDua('after-wudu'), AmolDua('after-wudu-2')],
  'a018': [AmolDua('p-sujud-2'), AmolDua('p-ruku-2'), AmolDua('sujud-night')],
  // After each prayer
  'a019': [AmolDua('astaghfir', 3), AmolDua('antas-salam')],
  'a020': [
    AmolDua('subhan', 33),
    AmolDua('hamd', 33),
    AmolDua('akbar', 33),
    AmolDua('tahlil'),
  ],
  'a021': [AmolDua('falaq'), AmolDua('nas')],
  // Morning and evening
  'a022': [AmolDua('sayyid')],
  'a023': _quls,
  'a024': [AmolDua('bihamdihi', 100)],
  'a025': [AmolDua('la-yadurru', 3)],
  'a026': [
    AmolDua('evening-open'),
    AmolDua('morning-open'),
    AmolDua('morning-bika'),
    AmolDua('evening-bika'),
  ],
  'a027': [AmolDua('radhitu')],
  'a028': [AmolDua('afini', 3)],
  'a029': [AmolDua('kalimat')],
  'a030': [AmolDua('adada', 3)],
  // Any time in the day
  'a031': [AmolDua('tahlil', 100)],
  'a032': [
    AmolDua('astaghfir'),
    AmolDua('rabbighfir'),
    AmolDua('istighfar-tawba'),
    AmolDua('sayyid'),
  ],
  'a033': _salawat,
  'a034': [AmolDua('two-phrases')],
  'a035': [AmolDua('hawqala')],
  // Before sleep and at night
  'a038': [AmolDua('sleep-last')],
  'a039': [AmolDua('kursi')],
  'a040': _quls,
  'a041': [AmolDua('subhan', 33), AmolDua('hamd', 33), AmolDua('akbar', 34)],
  'a042': [AmolDua('sleep'), AmolDua('sleep-guard', 3), AmolDua('wake')],
  'a043': [AmolDua('sleep-bed')],
  'a044': [AmolDua('kafirun')],
  'a045': [AmolDua('baqarah-end')],
  'a048': [AmolDua('night-wake')],
  // Weekly and monthly
  'fasting': _iftar,
  'salawat': _salawat,
  'hour': [AmolDua('good-both'), AmolDua('set-right'), AmolDua('heart')],
  'white-days': _iftar,
  'a058': _iftar,
  'a059': [AmolDua('crescent')],
  'a060': _iftar,
  // Yearly
  'a061': _iftar,
  'ashura': _iftar,
  'shaban': _iftar,
  'ramadan': _iftar,
  'a067': _iftar,
  'a068': _iftar,
  'a071': [AmolDua('talbiyah')],
  'ten': [AmolDua('qadr')],
  'qdua': [AmolDua('qadr')],
  'a077': [AmolDua('takbir')],
  'shawwal': _iftar,
  'dhul': [AmolDua('takbir')],
  'arafah': _iftar,
  'a081': [AmolDua('tahlil')],
  'a083': [AmolDua('udhiyah')],
  'a085': [AmolDua('takbir')],
  // On occasion
  'a087': [AmolDua('p-istikhara')],
  'a088': [AmolDua('sayyid'), AmolDua('p-last'), AmolDua('q-forgive')],
  'a090': [AmolDua('rain'), AmolDua('rain-after'), AmolDua('rain-much')],
  'a091': [AmolDua('travel'), AmolDua('travel-back'), AmolDua('stop')],
  'a092': [
    AmolDua('bismillah'),
    AmolDua('leave-home'),
    AmolDua('leave-home-2'),
  ],
  'a093': [AmolDua('mosque-in'), AmolDua('mosque-in-2'), AmolDua('mosque-out')],
  'a094': [
    AmolDua('bismillah'),
    AmolDua('eat-forgot'),
    AmolDua('eat-after'),
    AmolDua('eat-after-2'),
  ],
  'a095': [AmolDua('toilet-in'), AmolDua('toilet-out')],
  'a096': [AmolDua('gathering')],
  'a097': [AmolDua('sick'), AmolDua('sick-seven', 7), AmolDua('sick-heal')],
  'a098': [
    AmolDua('p-janazah'),
    AmolDua('p-janazah-2'),
    AmolDua('burial'),
    AmolDua('condole'),
  ],
  'a099': [AmolDua('graves'), AmolDua('graves-2')],
};

/// Amols whose own hadith only says to make dua. The page says that the words
/// under it are a suggestion.
const noFixedWords = {'a010', 'hour', 'a088'};
