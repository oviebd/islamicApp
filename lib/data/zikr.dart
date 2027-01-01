// The Arabic is copied letter by letter from the source files. Do not edit it
// by hand: a test compares it with test/fixtures/zikr.json.

import 'quran.dart';

/// One dua of a set.
class Dua {
  const Dua(
    this.arabic,
    this.said,
    this.meaning,
    this.source,
    this.times, {
    this.ayat = const [],
  });

  final String arabic, said, meaning, source;
  final int times;

  /// Where the ayat end, for words of the Quran.
  final List<Sura> ayat;
}

class ZikrSet {
  const ZikrSet(this.id, this.name, this.when, this.duas);

  final String id, name, when;
  final List<Dua> duas;
}

const zikrSets = [
  ZikrSet('after', 'After prayer', 'Any prayer', [
    Dua(
      'أَسْتَغْفِرُ اللَّهَ',
      'Astaghfirullah',
      'I ask Allah to forgive me.',
      'Muslim 591',
      3,
    ),
    Dua(
      'اللَّهُمَّ أَنْتَ السَّلاَمُ وَمِنْكَ السَّلاَمُ تَبَارَكْتَ ذَا الْجَلاَلِ وَالإِكْرَامِ',
      'Allahumma antas-salam',
      'O Allah, You are Peace and peace comes from You. Blessed are You, Lord of majesty and honour.',
      'Muslim 591',
      1,
    ),
    Dua(
      'سُبْحَانَ اللَّهِ',
      'Subhan Allah',
      'Glory be to Allah.',
      'Muslim 597',
      33,
    ),
    Dua(
      'الْحَمْدُ لِلَّهِ',
      'Alhamdu lillah',
      'Praise be to Allah.',
      'Muslim 597',
      33,
    ),
    Dua(
      'اللَّهُ أَكْبَرُ',
      'Allahu akbar',
      'Allah is the greatest.',
      'Muslim 597',
      33,
    ),
    Dua(
      'لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَىْءٍ قَدِيرٌ',
      'La ilaha illallahu wahdahu',
      'There is no god but Allah, alone, without partner. His is the kingdom and His is the praise, and He has power over all things.',
      'Muslim 597',
      1,
    ),
  ]),
  ZikrSet('morning', 'Morning dhikr', 'After Fajr', [
    Dua(
      'أَصْبَحْنَا وَأَصْبَحَ الْمُلْكُ لِلَّهِ',
      'Asbahna wa asbahal-mulku lillah',
      'We have reached the morning, and the kingdom belongs to Allah.',
      'Muslim 2723',
      1,
    ),
    Dua(
      'اللَّهُمَّ أَنْتَ رَبِّي، لاَ إِلَهَ إِلاَّ أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَىَّ وَأَبُوءُ لَكَ بِذَنْبِي، فَاغْفِرْ لِي، فَإِنَّهُ لاَ يَغْفِرُ الذُّنُوبَ إِلاَّ أَنْتَ',
      'Sayyid al-Istighfar',
      'O Allah, You are my Lord. There is no god but You. You created me and I am Your servant, and I keep my covenant and my promise to You as well as I can. I seek refuge in You from the evil of what I have done. I admit Your favour to me, and I admit my sin, so forgive me, for no one forgives sins but You.',
      'Bukhari 6306',
      1,
    ),
    Dua(
      'قُلْ هُوَ اللّٰهُ اَحَدٌۚ اَللّٰهُ الصَّمَدُۚ لَمْ يَلِدْ࣢ۙ وَلَمْ يُوْلَدْۙ وَلَمْ يَكُنْ لَّهٗ كُفُوًا اَحَدٌ',
      'Al-Ikhlas',
      'Say, “He is Allah, the One; Allah, the Eternal Refuge. He neither begets nor is He begotten, and there is none comparable to Him.”',
      'Quran 112, Abu Dawud 5082',
      3,
      ayat: ikhlasOnly,
    ),
    Dua(
      'قُلْ اَعُوْذُ بِرَبِّ الْفَلَقِۙ مِنْ شَرِّ مَا خَلَقَۙ وَمِنْ شَرِّ غَاسِقٍ اِذَا وَقَبَۙ وَمِنْ شَرِّ النَّفّٰثٰتِ فِي الْعُقَدِۙ وَمِنْ شَرِّ حَاسِدٍ اِذَا حَسَدَ',
      'Al-Falaq',
      'Say, “I seek refuge with the Lord of the daybreak, from the harm of all that He has created; from the harm of darkening [night] when it spreads around, from the harm of the sorceresses who blow on knots, and from the harm of the envier when he envies.”',
      'Quran 113, Abu Dawud 5082',
      3,
      ayat: falaqOnly,
    ),
    Dua(
      'قُلْ اَعُوْذُ بِرَبِّ النَّاسِۙ مَلِكِ النَّاسِۙ اِلٰهِ النَّاسِۙ مِنْ شَرِّ الْوَسْوَاسِ࣢ۙ الْخَنَّاسِࣕۙ الَّذِيْ يُوَسْوِسُ فِيْ صُدُوْرِ النَّاسِۙ مِنَ الْجِنَّةِ وَالنَّاسِ',
      'An-Nas',
      'Say, “I seek refuge with the Lord of mankind, the Sovereign of mankind, the God of mankind, from the harm of the retreating whisperer, who whispers into the hearts of mankind, from among jinn and mankind.”',
      'Quran 114, Abu Dawud 5082',
      3,
      ayat: nasOnly,
    ),
    Dua(
      'بِسْمِ اللَّهِ الَّذِي لاَ يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الأَرْضِ وَلاَ فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      'Bismillahilladhi la yadurru',
      'In the name of Allah, with whose name nothing on earth or in heaven can cause harm, and He is the All-Hearing, the All-Knowing.',
      'Tirmidhi 3388',
      3,
    ),
    Dua(
      'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      'Subhan Allahi wa bihamdihi',
      'Glory be to Allah, and praise be to Him.',
      'Muslim 2692',
      100,
    ),
  ]),
  ZikrSet('evening', 'Evening dhikr', 'After Asr', [
    Dua(
      'أَمْسَيْنَا وَأَمْسَى الْمُلْكُ لِلَّهِ وَالْحَمْدُ لِلَّهِ لاَ إِلَهَ إِلاَّ اللَّهُ وَحْدَهُ لاَ شَرِيكَ لَهُ لَهُ الْمُلْكُ وَلَهُ الْحَمْدُ وَهُوَ عَلَى كُلِّ شَىْءٍ قَدِيرٌ رَبِّ أَسْأَلُكَ خَيْرَ مَا فِي هَذِهِ اللَّيْلَةِ وَخَيْرَ مَا بَعْدَهَا وَأَعُوذُ بِكَ مِنْ شَرِّ مَا فِي هَذِهِ اللَّيْلَةِ وَشَرِّ مَا بَعْدَهَا رَبِّ أَعُوذُ بِكَ مِنَ الْكَسَلِ وَسُوءِ الْكِبَرِ رَبِّ أَعُوذُ بِكَ مِنْ عَذَابٍ فِي النَّارِ وَعَذَابٍ فِي الْقَبْرِ',
      'Amsayna wa amsal-mulku lillah',
      'We have reached the evening, and the kingdom belongs to Allah. Praise be to Allah. There is no god but Allah, alone, without partner. His is the kingdom and His is the praise, and He has power over all things. My Lord, I ask You for the good of this night and the good of what comes after it, and I seek refuge in You from the evil of this night and the evil of what comes after it. My Lord, I seek refuge in You from laziness and from the hardship of old age. My Lord, I seek refuge in You from punishment in the Fire and punishment in the grave.',
      'Muslim 2723',
      1,
    ),
    Dua(
      'اللَّهُمَّ أَنْتَ رَبِّي، لاَ إِلَهَ إِلاَّ أَنْتَ، خَلَقْتَنِي وَأَنَا عَبْدُكَ، وَأَنَا عَلَى عَهْدِكَ وَوَعْدِكَ مَا اسْتَطَعْتُ، أَعُوذُ بِكَ مِنْ شَرِّ مَا صَنَعْتُ، أَبُوءُ لَكَ بِنِعْمَتِكَ عَلَىَّ وَأَبُوءُ لَكَ بِذَنْبِي، فَاغْفِرْ لِي، فَإِنَّهُ لاَ يَغْفِرُ الذُّنُوبَ إِلاَّ أَنْتَ',
      'Sayyid al-Istighfar',
      'O Allah, You are my Lord. There is no god but You. You created me and I am Your servant, and I keep my covenant and my promise to You as well as I can. I seek refuge in You from the evil of what I have done. I admit Your favour to me, and I admit my sin, so forgive me, for no one forgives sins but You.',
      'Bukhari 6306',
      1,
    ),
    Dua(
      'قُلْ هُوَ اللّٰهُ اَحَدٌۚ اَللّٰهُ الصَّمَدُۚ لَمْ يَلِدْ࣢ۙ وَلَمْ يُوْلَدْۙ وَلَمْ يَكُنْ لَّهٗ كُفُوًا اَحَدٌ',
      'Al-Ikhlas',
      'Say, “He is Allah, the One; Allah, the Eternal Refuge. He neither begets nor is He begotten, and there is none comparable to Him.”',
      'Quran 112, Abu Dawud 5082',
      3,
      ayat: ikhlasOnly,
    ),
    Dua(
      'قُلْ اَعُوْذُ بِرَبِّ الْفَلَقِۙ مِنْ شَرِّ مَا خَلَقَۙ وَمِنْ شَرِّ غَاسِقٍ اِذَا وَقَبَۙ وَمِنْ شَرِّ النَّفّٰثٰتِ فِي الْعُقَدِۙ وَمِنْ شَرِّ حَاسِدٍ اِذَا حَسَدَ',
      'Al-Falaq',
      'Say, “I seek refuge with the Lord of the daybreak, from the harm of all that He has created; from the harm of darkening [night] when it spreads around, from the harm of the sorceresses who blow on knots, and from the harm of the envier when he envies.”',
      'Quran 113, Abu Dawud 5082',
      3,
      ayat: falaqOnly,
    ),
    Dua(
      'قُلْ اَعُوْذُ بِرَبِّ النَّاسِۙ مَلِكِ النَّاسِۙ اِلٰهِ النَّاسِۙ مِنْ شَرِّ الْوَسْوَاسِ࣢ۙ الْخَنَّاسِࣕۙ الَّذِيْ يُوَسْوِسُ فِيْ صُدُوْرِ النَّاسِۙ مِنَ الْجِنَّةِ وَالنَّاسِ',
      'An-Nas',
      'Say, “I seek refuge with the Lord of mankind, the Sovereign of mankind, the God of mankind, from the harm of the retreating whisperer, who whispers into the hearts of mankind, from among jinn and mankind.”',
      'Quran 114, Abu Dawud 5082',
      3,
      ayat: nasOnly,
    ),
    Dua(
      'بِسْمِ اللَّهِ الَّذِي لاَ يَضُرُّ مَعَ اسْمِهِ شَيْءٌ فِي الأَرْضِ وَلاَ فِي السَّمَاءِ وَهُوَ السَّمِيعُ الْعَلِيمُ',
      'Bismillahilladhi la yadurru',
      'In the name of Allah, with whose name nothing on earth or in heaven can cause harm, and He is the All-Hearing, the All-Knowing.',
      'Tirmidhi 3388',
      3,
    ),
    Dua(
      'أَعُوذُ بِكَلِمَاتِ اللَّهِ التَّامَّاتِ مِنْ شَرِّ مَا خَلَقَ',
      'A’udhu bi kalimatillahit-tammat',
      'I seek refuge in the perfect words of Allah from the evil of what He created.',
      'Muslim 2709',
      1,
    ),
    Dua(
      'سُبْحَانَ اللَّهِ وَبِحَمْدِهِ',
      'Subhan Allahi wa bihamdihi',
      'Glory be to Allah, and praise be to Him.',
      'Muslim 2692',
      100,
    ),
  ]),
  ZikrSet('sleep', 'Sleep dhikr', 'After Isha', [
    Dua(
      'اَللّٰهُ لَا͏ٓ اِلٰهَ اِلَّا هُوَۚ اَلْحَيُّ الْقَيُّوْمُ࣢ۚ لَا تَاْخُذُهٗ سِنَةٌ وَّلَا نَوْمٌؕ لَهٗ مَا فِي السَّمٰوٰتِ وَمَا فِي الْاَرْضِؕ مَنْ ذَا الَّذِيْ يَشْفَعُ عِنْدَهٗٓ اِلَّا بِاِذْنِهٖؕ يَعْلَمُ مَا بَيْنَ اَيْدِيْهِمْ وَمَا خَلْفَهُمْۚ وَلَا يُحِيْطُوْنَ بِشَيْءٍ مِّنْ عِلْمِهٖٓ اِلَّا بِمَا شَا࢜ءَۚ وَسِعَ كُرْسِيُّهُ السَّمٰوٰتِ وَالْاَرْضَۚ وَلَا يَـٔ͏ُوْدُهٗ حِفْظُهُمَاۚ وَهُوَ الْعَلِيُّ الْعَظِيْمُ',
      'Ayat al-Kursi',
      'Allah: none has the right to be worshiped except Him, the Ever-Living, All-Sustaining. Neither drowsiness nor sleep overtakes Him. To Him belongs all that is in the heavens and all that is on earth. Who is there that can intercede with Him except with His permission? He knows what was before them and what will be after them, while they encompass nothing of His knowledge, except what He wills. His Kursī [i.e., footstool] extends over the heavens and earth, and the safeguarding of both does not weary Him, for He is the Most High, the Most Great. (Rowwad Translation Center)',
      'Quran 2:255, Bukhari 2311',
      1,
      ayat: kursi,
    ),
    Dua(
      'اٰمَنَ الرَّسُوْلُ بِمَا͏ٓ اُنْزِلَ اِلَيْهِ مِنْ رَّبِّهٖ وَالْمُو͏ٔ͏ْمِنُوْنَؕ كُلٌّ اٰمَنَ بِاللّٰهِ وَمَلٰ࢜ىِٕكَتِهٖ وَكُتُبِهٖ وَرُسُلِهٖࣞ لَا نُفَرِّقُ بَيْنَ اَحَدٍ مِّنْ رُّسُلِهٖࣞ وَقَالُوْا سَمِعْنَا وَاَطَعْنَاࣗؗ غُفْرَانَكَ رَبَّنَا وَاِلَيْكَ الْمَصِيْرُ لَا يُكَلِّفُ اللّٰهُ نَفْسًا اِلَّا وُسْعَهَاؕ لَهَا مَا كَسَبَتْ وَعَلَيْهَا مَا اكْتَسَبَتْؕ رَبَّنَا لَا تُو͏ٔ͏َاخِذْنَا͏ٓ اِنْ نَّسِيْنَا͏ٓ اَوْ اَخْطَاْنَاۚ رَبَّنَا وَلَا تَحْمِلْ عَلَيْنَا͏ٓ اِصْرًا كَمَا حَمَلْتَهٗ عَلَي الَّذِيْنَ مِنْ قَبْلِنَاۚ رَبَّنَا وَلَا تُحَمِّلْنَا مَا لَا طَاقَةَ لَنَا بِهٖۚ وَاعْفُ عَنَّاࣟ وَاغْفِرْ لَنَاࣟ وَارْحَمْنَاࣟ اَنْتَ مَوْلٰىنَا فَانْصُرْنَا عَلَي الْقَوْمِ الْكٰفِرِيْنَ',
      'The last two verses of al-Baqarah',
      'The Messenger believes in what has been sent down to him from his Lord, as do the believers. All of them believe in Allah, His angels, His Books, and His messengers, [saying], “We make no distinction between any of His messengers.” And they say, “We hear and obey. Grant us Your forgiveness, our Lord, and to You is the [final] destination.” Allah does not burden any soul beyond its capacity. In its favor is what it has earned, and against it is what it has incurred. “Our Lord, do not hold us accountable if we forget or fall into error. Our Lord, do not place on us a burden like the one You placed on those before us. Our Lord, do not burden us with that which we cannot bear. Pardon us, forgive us, and have mercy on us. You are our Protector, so give us victory over the disbelieving people.”',
      'Quran 2:285-286, Bukhari 5009',
      1,
      ayat: endOfBaqarah,
    ),
    Dua(
      'قُلْ هُوَ اللّٰهُ اَحَدٌۚ اَللّٰهُ الصَّمَدُۚ لَمْ يَلِدْ࣢ۙ وَلَمْ يُوْلَدْۙ وَلَمْ يَكُنْ لَّهٗ كُفُوًا اَحَدٌ\nقُلْ اَعُوْذُ بِرَبِّ الْفَلَقِۙ مِنْ شَرِّ مَا خَلَقَۙ وَمِنْ شَرِّ غَاسِقٍ اِذَا وَقَبَۙ وَمِنْ شَرِّ النَّفّٰثٰتِ فِي الْعُقَدِۙ وَمِنْ شَرِّ حَاسِدٍ اِذَا حَسَدَ\nقُلْ اَعُوْذُ بِرَبِّ النَّاسِۙ مَلِكِ النَّاسِۙ اِلٰهِ النَّاسِۙ مِنْ شَرِّ الْوَسْوَاسِ࣢ۙ الْخَنَّاسِࣕۙ الَّذِيْ يُوَسْوِسُ فِيْ صُدُوْرِ النَّاسِۙ مِنَ الْجِنَّةِ وَالنَّاسِ',
      'Al-Ikhlas, al-Falaq and an-Nas',
      'Read all three surahs, then tap once.',
      'Quran 112, 113, 114, Bukhari 5017',
      3,
      ayat: quls,
    ),
    Dua(
      'سُبْحَانَ اللَّهِ',
      'Subhan Allah',
      'Glory be to Allah.',
      'Bukhari 5362',
      33,
    ),
    Dua(
      'الْحَمْدُ لِلَّهِ',
      'Alhamdu lillah',
      'Praise be to Allah.',
      'Bukhari 5362',
      33,
    ),
    Dua(
      'اللَّهُ أَكْبَرُ',
      'Allahu akbar',
      'Allah is the greatest.',
      'Bukhari 5362',
      34,
    ),
    Dua(
      'بِاسْمِكَ اللَّهُمَّ أَمُوتُ وَأَحْيَا',
      'Bismika Allahumma amutu wa ahya',
      'In Your name, O Allah, I die and I live.',
      'Bukhari 6324',
      1,
    ),
  ]),
];

ZikrSet zikrSet(String id) => zikrSets.firstWhere((s) => s.id == id);

/// Phrases of the free counter: name, Arabic and where it is written.
const freePhrases = [
  ('Subhan Allah', 'سُبْحَانَ اللَّهِ', 'Muslim 597, Bukhari 5362'),
  ('Alhamdu lillah', 'الْحَمْدُ لِلَّهِ', 'Muslim 597, Bukhari 5362'),
  ('Allahu akbar', 'اللَّهُ أَكْبَرُ', 'Muslim 597, Bukhari 5362'),
  ('Astaghfirullah', 'أَسْتَغْفِرُ اللَّهَ', 'Muslim 591'),
  ('Salawat', 'اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ', 'Bukhari 3370'),
];
