# Prayers: content for review

Every prayer the app would explain: when, how many rakahs, how, and what is said. **No scholar has reviewed any of this.**

How to read it:

- **Reference** numbers are sunnah.com numbers. Every hadith was looked up in a full copy of the text and read before it was written here.
- **"Schools differ"** marks a point for the reviewer. The app must not show a school's ruling before a named scholar signs it (rule in `CLAUDE.md`).
- Arabic was cut by script. Use `duas.json`, never this page.

---

## 1. The five daily prayers

| Prayer | Fard | Begins | Ends | Recitation |
|---|---|---|---|---|
| Fajr | 2 | True dawn | Sunrise | Aloud |
| Dhuhr | 4 | Sun passes its highest point | Asr begins | Quiet |
| Asr | 4 | Shadow reaches its length (schools differ: once or twice) | Before the sun turns yellow. Still caught until sunset | Quiet |
| Maghrib | 3 | Sunset | Twilight disappears, when Isha begins | Aloud in the first 2 |
| Isha | 4 | Twilight disappears | Half the night in the hadith. Schools differ on whether it runs to Fajr | Aloud in the first 2 |

**References**

- Times: Muslim 612, shown over two days in Muslim 613 and 614. Asr caught with one rakah before sunset, and Fajr with one before sunrise: Bukhari 579.
- Rakahs: four for a resident and two for a traveller (Muslim 687, Bukhari 350). Maghrib is three (Bukhari 1092). Surah in the first two rakahs and only al-Fatiha after: Bukhari 776.
- Quiet in Dhuhr and Asr: Bukhari 760. Aloud in Maghrib, Isha and Fajr: Bukhari 765, 766, 773.

**What the app can calculate now:** every start and end, from `PrayerRepository`, including the Asr choice. The middle of the night is halfway from Maghrib to Fajr.

**Schools differ**

- Asr start: one shadow length, or two in the Hanafi school. The app already has this setting.
- Isha end: islamqa.info says midnight. SeekersGuidance (Shafi'i) says true dawn, with the preferred time ending after a third of the night.
- Maghrib and Isha: which twilight ends Maghrib, red or white (general knowledge, no page checked).

### Sunnah prayers around them (rawatib)

| | Before | After | Source |
|---|---|---|---|
| Fajr | 2 | none | Bukhari 1163, Muslim 725 |
| Dhuhr | 4 (or 2) | 2 | Tirmidhi 415 has 4. Bukhari 1180 has 2 |
| Asr | none fixed. 4 is recommended | none | Tirmidhi 430 |
| Maghrib | none fixed | 2 | Tirmidhi 415 |
| Isha | none fixed | 2 | Tirmidhi 415 |

Together 12 a day, with a house in Paradise (Muslim 728, detail in Tirmidhi 415).

**Schools differ:** the Hanafi count is 12, with 4 before Dhuhr. The Shafi'i count is 10, with 2 before Dhuhr. Both rest on the hadiths above. The app should show "4, or 2" and not choose.

---

## 2. How to pray, step by step

**The frame:** one hadith teaches the whole order. Wudu, face the qibla, takbir, recite, bow until calm, rise until straight, prostrate until calm, sit until calm, prostrate again, and do this in the whole prayer (Bukhari 6251, also 757). "Pray as you have seen me pray" (Bukhari 631).

### Before you start

1. **Wudu.** Hands three times, mouth and nose, face three times, arms to the elbows three times, wipe the head, feet to the ankles three times (Bukhari 159, Quran 5:6).
2. **The time has begun**, and you face the qibla (Bukhari 6251).
3. **Intention** in the heart (Bukhari 1).

### One rakah

| # | Do | Say | Source |
|---|---|---|---|
| 1 | Stand. Raise both hands to the shoulders or ears | Allahu akbar | Bukhari 735, Muslim 401 |
| 2 | Right hand over left | Opening dua (below), quietly | Bukhari 740, 744 |
| 3 | Stay standing | Al-Fatiha, then Amin. In the first two rakahs, another surah | Bukhari 756, 780, 776 |
| 4 | Bow, hands on knees, back straight, until calm | Allahu akbar going down, then the bowing words | Bukhari 828, Muslim 772 |
| 5 | Stand up straight | Sami'allahu liman hamidah, then Rabbana wa lakal-hamd | Bukhari 795 |
| 6 | Prostrate on seven parts: forehead with nose, both hands, both knees, toes of both feet. Forearms off the ground | Allahu akbar going down, then the prostration words. Dua is close here | Bukhari 812, 828, Muslim 482 |
| 7 | Sit up until calm | Rabbighfir li | Ibn Majah 897 |
| 8 | Prostrate again | The same words | Bukhari 6251 |

### After the second rakah, and at the end

| # | Do | Say | Source |
|---|---|---|---|
| 9 | After two rakahs, sit | Tashahhud | Bukhari 1202 |
| 10 | In a prayer of 3 or 4, stand up and go on with al-Fatiha only | | Bukhari 776 |
| 11 | In the last sitting | Tashahhud, salawat, then seek refuge from four things | Bukhari 3370, Muslim 588 |
| 12 | Turn right, then left | As-salamu alaykum wa rahmatullah, each side | Abu Dawud 996, Muslim 582 |

After it comes the **After prayer** set, which the app already has.

### The words

**Opening dua**

<div dir="rtl" lang="ar">سُبْحَانَكَ اللَّهُمَّ وَبِحَمْدِكَ وَتَبَارَكَ اسْمُكَ وَتَعَالَى جَدُّكَ وَلاَ إِلَهَ غَيْرُكَ</div>

*Tirmidhi 242. Al-Albani: Sahih; Zubair Ali Zai: Isnaad Hasan*

*Another wording:*

<div dir="rtl" lang="ar">اللَّهُمَّ بَاعِدْ بَيْنِي وَبَيْنَ خَطَايَاىَ كَمَا بَاعَدْتَ بَيْنَ الْمَشْرِقِ وَالْمَغْرِبِ، اللَّهُمَّ نَقِّنِي مِنَ الْخَطَايَا كَمَا يُنَقَّى الثَّوْبُ الأَبْيَضُ مِنَ الدَّنَسِ، اللَّهُمَّ اغْسِلْ خَطَايَاىَ بِالْمَاءِ وَالثَّلْجِ وَالْبَرَدِ</div>

*Bukhari 744*

**Al-Fatiha**

<div dir="rtl" lang="ar">بِسۡمِ ٱللَّهِ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ ٱلۡحَمۡدُ لِلَّهِ رَبِّ ٱلۡعَٰلَمِينَ ٱلرَّحۡمَٰنِ ٱلرَّحِيمِ مَٰلِكِ يَوۡمِ ٱلدِّينِ إِيَّاكَ نَعۡبُدُ وَإِيَّاكَ نَسۡتَعِينُ ٱهۡدِنَا ٱلصِّرَٰطَ ٱلۡمُسۡتَقِيمَ صِرَٰطَ ٱلَّذِينَ أَنۡعَمۡتَ عَلَيۡهِمۡ غَيۡرِ ٱلۡمَغۡضُوبِ عَلَيۡهِمۡ وَلَا ٱلضَّآلِّينَ</div>

*Quran 1:1-7*

**Bowing** (three times is customary: for the reviewer)

<div dir="rtl" lang="ar">سُبْحَانَ رَبِّيَ الْعَظِيمِ</div>

*Muslim 772*

<div dir="rtl" lang="ar">سُبْحَانَكَ اللَّهُمَّ رَبَّنَا وَبِحَمْدِكَ، اللَّهُمَّ اغْفِرْ لِي</div>

*Bukhari 794*

**Rising**

<div dir="rtl" lang="ar">سَمِعَ اللَّهُ لِمَنْ حَمِدَهُ</div>

*Bukhari 795*

<div dir="rtl" lang="ar">رَبَّنَا وَلَكَ الْحَمْدُ</div>

*Bukhari 795*

<div dir="rtl" lang="ar">رَبَّنَا وَلَكَ الْحَمْدُ، حَمْدًا كَثِيرًا طَيِّبًا مُبَارَكًا فِيهِ</div>

*Bukhari 799*

**Prostration**

<div dir="rtl" lang="ar">سُبْحَانَ رَبِّيَ الأَعْلَى</div>

*Muslim 772*

<div dir="rtl" lang="ar">اللَّهُمَّ اغْفِرْ لِي ذَنْبِي كُلَّهُ دِقَّهُ وَجِلَّهُ وَأَوَّلَهُ وَآخِرَهُ وَعَلاَنِيَتَهُ وَسِرَّهُ</div>

*Muslim 483*

**Between the two prostrations**

<div dir="rtl" lang="ar">رَبِّ اغْفِرْ لِي</div>

*Ibn Majah 897. Al-Albani: Sahih; Shuaib Al Arnaut: Sahih; Zubair Ali Zai: Sahih Muslim*

<div dir="rtl" lang="ar">اللَّهُمَّ اغْفِرْ لِي وَارْحَمْنِي وَعَافِنِي وَاهْدِنِي وَارْزُقْنِي</div>

*Abu Dawud 850. Al-Albani: Hasan; Shuaib Al Arnaut: Hasan; Zubair Ali Zai: Daif*

**Tashahhud**

<div dir="rtl" lang="ar">التَّحِيَّاتُ لِلَّهِ وَالصَّلَوَاتُ وَالطَّيِّبَاتُ، السَّلاَمُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ، السَّلاَمُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ، أَشْهَدُ أَنْ لاَ إِلَهَ إِلاَّ اللَّهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا عَبْدُهُ وَرَسُولُهُ</div>

*Bukhari 1202*

<div dir="rtl" lang="ar">التَّحِيَّاتُ الْمُبَارَكَاتُ الصَّلَوَاتُ الطَّيِّبَاتُ لِلَّهِ السَّلاَمُ عَلَيْكَ أَيُّهَا النَّبِيُّ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ السَّلاَمُ عَلَيْنَا وَعَلَى عِبَادِ اللَّهِ الصَّالِحِينَ أَشْهَدُ أَنْ لاَ إِلَهَ إِلاَّ اللَّهُ وَأَشْهَدُ أَنَّ مُحَمَّدًا رَسُولُ اللَّهِ</div>

*Muslim 403*

**Salawat**

<div dir="rtl" lang="ar">اللَّهُمَّ صَلِّ عَلَى مُحَمَّدٍ، وَعَلَى آلِ مُحَمَّدٍ، كَمَا صَلَّيْتَ عَلَى إِبْرَاهِيمَ وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ، اللَّهُمَّ بَارِكْ عَلَى مُحَمَّدٍ، وَعَلَى آلِ مُحَمَّدٍ، كَمَا بَارَكْتَ عَلَى إِبْرَاهِيمَ، وَعَلَى آلِ إِبْرَاهِيمَ، إِنَّكَ حَمِيدٌ مَجِيدٌ</div>

*Bukhari 3370*

**Before the salam**

<div dir="rtl" lang="ar">اللَّهُمَّ إِنِّي أَعُوذُ بِكَ مِنْ عَذَابِ جَهَنَّمَ وَمِنْ عَذَابِ الْقَبْرِ وَمِنْ فِتْنَةِ الْمَحْيَا وَالْمَمَاتِ وَمِنْ شَرِّ فِتْنَةِ الْمَسِيحِ الدَّجَّالِ</div>

*Muslim 588*

<div dir="rtl" lang="ar">اللَّهُمَّ إِنِّي ظَلَمْتُ نَفْسِي ظُلْمًا كَثِيرًا، وَلاَ يَغْفِرُ الذُّنُوبَ إِلاَّ أَنْتَ، فَاغْفِرْ لِي مَغْفِرَةً مِنْ عِنْدِكَ، وَارْحَمْنِي، إِنَّكَ أَنْتَ الْغَفُورُ الرَّحِيمُ</div>

*Bukhari 6326*

**Salam**

<div dir="rtl" lang="ar">السَّلاَمُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ</div>

*Abu Dawud 996. Al-Albani: Sahih; Zubair Ali Zai: Sahih*

### Schools differ, for the reviewer

| Point | The texts |
|---|---|
| Raising the hands at bowing and rising | Yes: Bukhari 735. Only at the start: Tirmidhi 257 (al-Albani sahih, Zubair Ali Zai daif; Abu Dawud himself doubted the wording in 748). Shafi'i and Hanbali raise. Hanafi do not. Sources disagree about the Maliki view |
| Where the hands rest | On the chest: Abu Dawud 759. Below the navel: Abu Dawud 756, graded weak |
| Amin aloud or quiet | Aloud: Abu Dawud 932. Not checked for each school |
| Bismillah aloud or quiet | Not heard aloud: Muslim 399 |
| Al-Fatiha behind an imam | Bukhari 756 is general. The schools differ |
| Which tashahhud | Ibn Mas'ud (Bukhari 1202) or Ibn Abbas (Muslim 403). Both are sound |
| How to sit | Bukhari 828 describes two ways of sitting |
| Women's posture | Not researched. Do not show a difference without a reviewer |

### When something goes wrong

| Case | What to do | Source |
|---|---|---|
| Not sure if you prayed 3 or 4 | Go with what you are sure of, then two prostrations before the salam | Muslim 571 |
| Forgot the first sitting | Do not go back once you stand straight. Two prostrations at the end | Bukhari 1224, Abu Dawud 1036 |
| Missed a prayer by sleep or forgetting | Pray it as soon as you remember | Bukhari 597 |
| Cannot stand | Sit. If not, lie on your side | Bukhari 1117 |
| Period | No prayer, and none to make up | Bukhari 321 |

---

## 3. Jumuah

- **When:** Friday, in the time of Dhuhr and in its place. **Rakahs:** 2, after the khutbah (Nasa'i 1420, Quran 62:9).
- **How:** bathe (Bukhari 877), come early (Bukhari 929), pray what you can, then stay silent for the khutbah (Muslim 857).
- **After it:** 4 rakahs (Muslim 881), or 2 at home (Bukhari 937, Muslim 882).
- **In the app:** on Friday the Dhuhr row says Jumuah. The time is still Dhuhr, because each mosque sets its own.
- **Schools differ:** who must attend, and the least number of people.

## 4. Voluntary prayers

| Prayer | When, as the app works it out | Rakahs | How | Source |
|---|---|---|---|---|
| **Witr** | Isha to Fajr | 1, 3, 5 or more, odd | The last prayer of the night. With three: al-A'la, al-Kafirun, al-Ikhlas | Bukhari 998, Muslim 752, Abu Dawud 1422, Nasa'i 1699 |
| **Tahajjud** | After Isha until Fajr. Best in the last third | In pairs. The Prophet ﷺ prayed 11 with witr | Start with two short rakahs | Muslim 1163, Bukhari 1145, 1147, Muslim 768 |
| **Tarawih** | Ramadan nights after Isha | In pairs. The number differs | With others or alone | Bukhari 37, 2009, 2012 |
| **Duha** | 20 minutes after sunrise until 10 before Dhuhr | 2, 4 or more | In pairs. Best when the heat has risen (Muslim 748) | Muslim 720, 719 |
| **After sunrise (ishraq)** | About 20 minutes after sunrise | 2 | Fajr in congregation, stay in dhikr until sunrise, then pray | Tirmidhi 586 (al-Albani hasan, Zubair Ali Zai daif) |
| **Entering the mosque** | Any time you enter | 2 | Before sitting | Bukhari 444 |
| **After wudu** | After wudu | 2 | | Bukhari 1149, Muslim 234 |
| **Between adhan and iqamah** | Before each prayer | 2 | For whoever wishes | Bukhari 624 |

**Qunut in witr**

<div dir="rtl" lang="ar">اللَّهُمَّ اهْدِنِي فِيمَنْ هَدَيْتَ وَعَافِنِي فِيمَنْ عَافَيْتَ وَتَوَلَّنِي فِيمَنْ تَوَلَّيْتَ وَبَارِكْ لِي فِيمَا أَعْطَيْتَ وَقِنِي شَرَّ مَا قَضَيْتَ إِنَّكَ تَقْضِي وَلاَ يُقْضَى عَلَيْكَ وَإِنَّهُ لاَ يَذِلُّ مَنْ وَالَيْتَ وَلاَ يَعِزُّ مَنْ عَادَيْتَ تَبَارَكْتَ رَبَّنَا وَتَعَالَيْتَ</div>

*Abu Dawud 1425. Al-Albani: Sahih; Zubair Ali Zai: Sahih*

**After witr**

<div dir="rtl" lang="ar">سُبْحَانَ الْمَلِكِ الْقُدُّوسِ</div>

*Nasa’i 1699. Al-Albani: Sahih; Zubair Ali Zai: Sahih*

**Schools differ on witr:** required (wajib) for Hanafis, a stressed sunnah for the others. Three joined, or two and one. Qunut before or after bowing, and all year or not. Hanafis also commonly use another qunut wording, which was not looked up.

## 5. Prayers for an occasion

### Eid

- **When:** the morning of 1 Shawwal and 10 Dhul Hijjah. The app can show "from about 20 minutes after sunrise, before Dhuhr". The mosque gives the real time.
- **How:** 2 rakahs, no adhan and no iqamah, prayer first and khutbah after (Bukhari 956, 963, Muslim 885). Extra takbirs. Surah Qaf and al-Qamar (Muslim 891), or al-A'la and al-Ghashiyah (Muslim 878).
- **Also:** women and girls come out (Bukhari 974). Go one way, return another (Bukhari 986).
- **Schools differ:** extra takbirs are 7 and 5 (Abu Dawud 1149), or 3 and 3 in the Hanafi school (Abu Dawud 1153, al-Albani hasan sahih, Zubair Ali Zai daif).

### Janazah

- **When:** before burial. Standing only: no bowing, no prostration.
- **How:** four takbirs (Bukhari 1333).
  1. After the first: al-Fatiha, quietly (Bukhari 1335, Nasa'i 1989).
  2. After the second: salawat.
  3. After the third: dua for the person.
  4. After the fourth: salam (Nasa'i 1989).

<div dir="rtl" lang="ar">اللَّهُمَّ اغْفِرْ لَهُ وَارْحَمْهُ وَعَافِهِ وَاعْفُ عَنْهُ وَأَكْرِمْ نُزُلَهُ وَوَسِّعْ مُدْخَلَهُ وَاغْسِلْهُ بِالْمَاءِ وَالثَّلْجِ وَالْبَرَدِ وَنَقِّهِ مِنَ الْخَطَايَا كَمَا نَقَّيْتَ الثَّوْبَ الأَبْيَضَ مِنَ الدَّنَسِ وَأَبْدِلْهُ دَارًا خَيْرًا مِنْ دَارِهِ وَأَهْلاً خَيْرًا مِنْ أَهْلِهِ وَزَوْجًا خَيْرًا مِنْ زَوْجِهِ وَأَدْخِلْهُ الْجَنَّةَ وَأَعِذْهُ مِنْ عَذَابِ الْقَبْرِ أَوْ مِنْ عَذَابِ النَّارِ</div>

*Muslim 963*

<div dir="rtl" lang="ar">اللَّهُمَّ اغْفِرْ لِحَيِّنَا وَمَيِّتِنَا وَصَغِيرِنَا وَكَبِيرِنَا وَذَكَرِنَا وَأُنْثَانَا وَشَاهِدِنَا وَغَائِبِنَا اللَّهُمَّ مَنْ أَحْيَيْتَهُ مِنَّا فَأَحْيِهِ عَلَى الإِيمَانِ وَمَنْ تَوَفَّيْتَهُ مِنَّا فَتَوَفَّهُ عَلَى الإِسْلاَمِ اللَّهُمَّ لاَ تَحْرِمْنَا أَجْرَهُ وَلاَ تُضِلَّنَا بَعْدَهُ</div>

*Abu Dawud 3201. Al-Albani: Sahih; Shuaib Al Arnaut: Hasan Sahih; Zubair Ali Zai: Isnaad Hasan*

- **For the reviewer:** in the first text the last line reads "the punishment of the grave **or** the punishment of the Fire", because a narrator was unsure. For a woman the endings change: a reviewer must supply that form.
- **Schools differ:** Hanafis say the opening praise in place of al-Fatiha. Raising the hands after the first takbir. One salam or two.

### Istikhara

- **When:** before any decision, outside the three times when prayer waits. **How:** 2 voluntary rakahs, then this dua, naming the matter (Bukhari 1166, 6382).

<div dir="rtl" lang="ar">اللَّهُمَّ إِنِّي أَسْتَخِيرُكَ بِعِلْمِكَ وَأَسْتَقْدِرُكَ بِقُدْرَتِكَ، وَأَسْأَلُكَ مِنْ فَضْلِكَ الْعَظِيمِ، فَإِنَّكَ تَقْدِرُ وَلاَ أَقْدِرُ وَتَعْلَمُ وَلاَ أَعْلَمُ وَأَنْتَ عَلاَّمُ الْغُيُوبِ، اللَّهُمَّ إِنْ كُنْتَ تَعْلَمُ أَنَّ هَذَا الأَمْرَ خَيْرٌ لِي فِي دِينِي وَمَعَاشِي وَعَاقِبَةِ أَمْرِي ـ أَوْ قَالَ عَاجِلِ أَمْرِي وَآجِلِهِ ـ فَاقْدُرْهُ لِي وَيَسِّرْهُ لِي ثُمَّ بَارِكْ لِي فِيهِ، وَإِنْ كُنْتَ تَعْلَمُ أَنَّ هَذَا الأَمْرَ شَرٌّ لِي فِي دِينِي وَمَعَاشِي وَعَاقِبَةِ أَمْرِي ـ أَوْ قَالَ فِي عَاجِلِ أَمْرِي وَآجِلِهِ ـ فَاصْرِفْهُ عَنِّي وَاصْرِفْنِي عَنْهُ، وَاقْدُرْ لِي الْخَيْرَ حَيْثُ كَانَ ثُمَّ أَرْضِنِي بِهِ</div>

*Bukhari 1166*

- **For the reviewer:** the text keeps a narrator's "or he said". The app should show one wording and offer the other. The dream many people wait for is not in this hadith.

### Others

| Prayer | When | How | Source |
|---|---|---|---|
| **Repentance** | After a sin | Wudu, 2 rakahs, ask forgiveness | Tirmidhi 406 (hasan) |
| **Eclipse** | While the sun or moon is eclipsed | 2 long rakahs, two bowings in each | Bukhari 1046, 1051, Muslim 901 |
| **Rain** | In drought | 2 rakahs aloud, dua facing the qibla, cloak turned | Bukhari 1024, 1012, Abu Dawud 1165 |
| **Traveller** | On a journey | Dhuhr, Asr and Isha become 2. Maghrib stays 3, Fajr stays 2 | Bukhari 1090, Muslim 686 |
| **Joining two** | On a journey | Dhuhr with Asr, Maghrib with Isha | Bukhari 1111, 1092 |
| **Sajdah of recitation** | After a verse of sajdah | One prostration | Bukhari 1075 |
| **Sajdah of thanks** | Good news | One prostration | Abu Dawud 2774 |

**Schools differ:** Hanafis hold shortening to be required and generally do not join prayers on a journey. The distance, and the days of stay that end a journey (15 or 4), also differ. Eclipse with one bowing or two. This is why the app should not have a travel button yet.

## 6. When prayer waits

Three moments: while the sun rises, at its highest point, and while it sets (Muslim 831). Also after Fajr until sunrise, and after Asr until sunset, for voluntary prayer (Bukhari 581). The app already shows the first three on Prayer times. **Schools differ** on prayers with a cause, such as entering the mosque.

## 7. Left out

| Prayer | Why |
|---|---|
| Salat al-hajah | Tirmidhi 479 is graded very weak |
| Salat at-tasbih | Abu Dawud 1297. Two graders accept it, and scholars have long disagreed. A reviewer decides |
| Awwabin after Maghrib | Muslim 748 uses "the prayer of those who return" for Duha. The six rakahs after Maghrib were not looked up |
| Prayer in fear | Not daily use |

## Pages used for the differences

These are answers on websites, not reviewed rulings. They only show where to ask the reviewer.

- [Hanafi: witr and the sunnah prayers, SeekersGuidance](https://seekersguidance.org/answers/hanafi-fiqh/details-regarding-witr-confirmed-sunna-and-non-confirmed-sunna-prayers/)
- [Shafi'i: the ten rawatib, islamqa.org](https://islamqa.org/shafii/seekersguidance-shafii/31539/order-of-sunnah-prayers-in-shafii-school/)
- [Shafi'i: when Isha ends, SeekersGuidance](https://seekersguidance.org/answers/prayer-shafii-fiqh/when-does-the-time-for-isha-end/)
- [Times of the five prayers, islamqa.info](https://islamqa.info/en/answers/9940/what-are-the-times-of-the-five-daily-prayers)
- [Asr and the shadow, Islamweb](https://islamweb.net/en/fatwa/88333/timings-of-the-prayers)
- [Raising the hands, SeekersGuidance](https://seekersguidance.org/answers/general-answers-feeds/should-i-raise-my-hands-during-the-prayer/)
- [Eid takbirs, islamqa.info](https://islamqa.info/en/answers/224032)
- [Janazah, Darul Uloom Deoband](https://islamqa.org/hanafi/darulifta-deoband/78879/what-is-the-correct-way-to-perform-janazah-prayer-and-what-should-be-recited-in-the-first-takbeer/)
- [Prayer of the traveller, SeekersGuidance](https://seekersguidance.org/answers/hanafi-fiqh/questions-regarding-prayer-while-traveling/)
