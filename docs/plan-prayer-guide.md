# Plan: every prayer step by step, with moving poses

27 December 2026, section 5 added on 28 December. **Built: phase 1 (the central form), 2 (the occasional prayers), 3a (the draft page), 3b (the poses in the app) and 4 (every other prayer, three new pages, the list with search). The document for phase 5, the review, is made (`content/prayer-review.pdf`). A scholar still has to read and sign it. No scholar has reviewed any of it.**

Goes with [content/prayers.md](content/prayers.md) (the content so far) and [content/poses-draft.html](content/poses-draft.html) (a moving test of the poses; open it in a browser).

## 1. What was there before phase 1

`lib/data/prayers.dart` holds 25 guides: 22 prayers and prostrations, and 3 pages under Learn.

| | Count | Which |
|---|---|---|
| Have a step-by-step walk | 6 | Fajr, Dhuhr, Asr, Maghrib, Isha, Jumuah |
| Only a list of facts | 16 | Eid, janazah, istikhara, repentance, eclipse, rain, journey, single prostrations, witr, tahajjud, tarawih, duha, after sunrise, mosque, after wudu, between adhan and iqamah |

- One shared list, `prayerSteps(rakahs)`, already makes the walk. It only knows the number of rakahs, so it cannot make Eid (more takbirs), eclipse (two bowings) or janazah (no bowing).
- The second rakah is one line: "do the same again". Too little for a beginner.
- The last step always leads to "Adhkar after it". That is wrong for janazah or a single prostration.
- There are no pictures. The first plan left them out, because a wrong picture teaches a wrong prayer. Section 4 deals with that.

## 2. One central solution

A prayer is a **form**: a short description that one builder turns into steps. Every movement is written, sourced and drawn once.

```
Moves       each movement once: name, what to do, words, source     (the pose comes in 3b)
PrayerForm  before, rakahs (a list of moves for each), after
.steps      the walk: List<PrayerStep>
```

| Prayer | Its form |
|---|---|
| Fajr, Jumuah, istikhara, repentance, tahajjud, duha, mosque, after wudu, after sunrise, tarawih | 2 normal rakahs. Some add a step before or after |
| Dhuhr, Asr, Isha / Maghrib | 4 / 3 normal rakahs |
| On a journey | 2 normal rakahs, and Maghrib 3 |
| Eid | 2 rakahs, with extra takbirs in each |
| Rain | Dua with raised hands and the cloak turned, then 2 rakahs |
| Eclipse | 2 rakahs, with 2 bowings in each |
| Witr | The last rakah, with qunut |
| Janazah | Its own form: 4 takbirs, standing |
| Single prostration | Its own form: one prostration |

A correction by the reviewer to "Bowing" then reaches every prayer at once.

**What the person sees**

- Each step: the moving pose on top, then what to do, the words, the source.
- Steps that belong to this prayer alone carry a gold label, **"Only in this prayer"**. In Eid these are the takbirs.
- On the prayer's page, a short card **"What is different"** comes first: "Like any two rakahs, but with extra takbirs." Whoever knows the normal prayer can stop there.
- Above the step: "Rakah 2 of 2". A second rakah that is the same stays one step, "Second rakah", so there is nothing to skip. In Eid its own takbirs and recitation are steps, and the rest is one.
- The last button fits the prayer: Adhkar after the obligatory prayers, Done elsewhere. The dua of istikhara is the last step itself.

## 3. The steps of each occasional prayer

Every number below was opened and read in the full copy of the texts, except where it says otherwise. "Normal rakah" is the walk that exists.

### Eid

| # | Step | Source |
|---|---|---|
| 1 | No adhan, no iqamah. The prayer comes before the khutbah | Muslim 885, Bukhari 963 |
| 2 | Takbir, and the opening dua | as usual |
| 3 | **Extra takbirs before reciting.** One hadith has seven here; the app says so and adds "with your imam" | Abu Dawud 1149, Tirmidhi 536 |
| 4 | Al-Fatiha and a surah: Qaf or al-A'la | Muslim 891, 878 |
| 5 | Bow, prostrate, stand | as usual |
| 6 | **Extra takbirs.** Five in the second rakah, before reciting | Abu Dawud 1149, 1150, Tirmidhi 536 |
| 7 | Al-Fatiha and a surah: al-Qamar or al-Ghashiyah | Muslim 891, 878 |
| 8 | Finish as usual, then listen to the khutbah | Bukhari 963 |

**Schools differ:** the number, and whether those of the second rakah come before or after the recitation. Another hadith has four (Abu Dawud 1153, graders differ). The step says "Follow your imam".

### Janazah

| # | Step | Source |
|---|---|---|
| 1 | Stand in rows. The imam stands by the head of a man, by the middle of a woman | Bukhari 1318, Tirmidhi 1034 |
| 2 | **First takbir**, hands raised, right over left. Al-Fatiha quietly | Tirmidhi 1077 (graders differ), Nasa'i 1989, Bukhari 1335 |
| 3 | **Three more takbirs**, with salawat and sincere dua for the person | Nasa'i 1989, Abu Dawud 3199, Muslim 963 |
| 4 | A short pause after the fourth | Ibn Majah 1503 (graders differ) |
| 5 | Salam | Nasa'i 1989 |

- Salawat: al-Bayhaqi, Sunan al-Kubra 6962, from Abu Umamah. Read on one website only, and the number differs between editions. It does not say "after the **second** takbir".
- The order most people learn (Fatiha, salawat, dua, salam) is on islamqa.info and, with the opening praise in place of al-Fatiha, at Darul Uloom Deoband. No hadith read here gives it in full. **The app keeps salawat and dua in one step until the reviewer signs the order.**
- **Schools differ:** al-Fatiha or the opening praise, raising the hands after the first takbir, one salam or two.
- Needed from the reviewer: the dua for a woman, and for a child.

### Eclipse

| # | Step | Source |
|---|---|---|
| 1 | Pray together, with the call "Prayer in congregation" | Bukhari 1065 |
| 2 | Takbir, then a long recitation | Bukhari 1046, 1052 |
| 3 | A long bowing | same |
| 4 | **Stand up and recite again**, shorter than before | same |
| 5 | **Bow a second time**, shorter than before | same |
| 6 | Stand, then two prostrations | same |
| 7 | The second rakah the same way, each part shorter | Bukhari 1052, Muslim 901 |
| 8 | After it: remember Allah, make dua, ask forgiveness | Bukhari 1059 |

**Schools differ:** one bowing or two. Other reports have three (Muslim 904) and four (Muslim 908). Also reciting aloud (Bukhari 1065 has it aloud), and the khutbah.

### Rain

| # | Step | Source |
|---|---|---|
| 1 | Go out humbly, in simple clothes | Abu Dawud 1165, Tirmidhi 558 |
| 2 | **Face the qibla and raise the hands high in dua** | Bukhari 1024, 1031, Muslim 895 |
| 3 | **Turn the cloak**, right side to the left | Bukhari 1024, 1027 |
| 4 | Two rakahs aloud, without adhan and iqamah | Bukhari 1024, 1022 |

**Schools differ:** dua before the prayer (Bukhari 1024, 1025) or after it (Ibn Majah 1268, graded weak), extra takbirs as in Eid (Tirmidhi 558 says "as he would pray for Eid"), the khutbah, and whether there is a prayer in congregation at all. A dua for rain is in Abu Dawud 1169.

### Istikhara, repentance

- **Istikhara:** 2 normal voluntary rakahs, then the dua, naming the matter. Bukhari 1166, 6382.
- **Repentance:** wudu, 2 normal rakahs, then ask forgiveness. Abu Dawud 1521 says two rakahs; Tirmidhi 406 does not give the number, so the app's source changes.

### Single prostration

- **Of recitation:** prostrate once after the verse, Bukhari 1075. Words: Abu Dawud 1414 (graders differ) or Tirmidhi 579.
- **Of thanks:** prostrate at good news, Abu Dawud 2774, Ibn Majah 1394.
- **Schools differ:** wudu, takbir and salam for it, and whether the first is required.

### On a journey

2 normal rakahs for Dhuhr, Asr and Isha; Maghrib 3. Joining: Dhuhr with Asr, Maghrib with Isha (Tirmidhi 553, Bukhari 1111). **The schools differ much here**, so the walk shows how, and the page says to ask before travelling.

### Witr

| # | Step | Source |
|---|---|---|
| 1 | One, three or five rakahs. With three: al-A'la, al-Kafirun, al-Ikhlas | Abu Dawud 1422, Nasa'i 1699 |
| 2 | **Qunut** in the last rakah | Abu Dawud 1425, Ibn Majah 1182 (before bowing) |
| 3 | Salam, then Subhanal-Malikil-Quddus three times | Nasa'i 1701 (graders differ on the chain), 1699 |

**Schools differ:** two and then one, or three together, and the place of the qunut (Nasa'i 1699 has it before bowing). The walk shows the last rakah only.

### New pages to add

| Page | Why | Source |
|---|---|---|
| Janazah for someone absent | Asked often. Same steps | Bukhari 1318. Schools differ |
| Praying when ill | Sitting and lying down, as a walk with poses | Bukhari 1117 |
| Forgetting (sujud as-sahw) | Now one line under "When something goes wrong" | Muslim 571, Bukhari 1224 |

**Still left out:** prayer in fear (Muslim 839, 840, 842; several forms, for war), salat al-hajah (Tirmidhi 479, very weak), and salat at-tasbih (Abu Dawud 1297; scholars disagree, the reviewer decides).

## 4. The moving poses

**Possible, with no new package.** The draft proves it: one figure is a list of joints, and moving from one pose to the next is a blend of two lists. In Flutter this is one `CustomPainter`.

| Way | Good | Bad |
|---|---|---|
| **Joints in code (proposed)** | Tiny, sharp at every size, follows day and night colours, moves between any two poses, a correction is one number | Simple look |
| Rive or Lottie | Richer drawing | Needs an artist, a new package, and each correction goes back to the artist |
| Video or photos | Most real | Large files, one person's posture, hard to correct |

**Poses:** standing, hands raised, bowing, standing straight, prostration, sitting, pointing finger, head right and left, hands raised in dua, lying on the side. The turning of the cloak stays text.

**What each pose must show**

| Pose | From | Source |
|---|---|---|
| Hands raised | To the shoulders, or the ears | Bukhari 735, Muslim 391 |
| Standing | Right hand over the left | Bukhari 740, Muslim 401 |
| Bowing | Hands on knees, back straight, head neither up nor down | Bukhari 828, Muslim 498 |
| Prostration | Seven parts down, elbows up and away from the sides | Bukhari 812, 822, Muslim 494, 497 |
| Sitting | On the left foot, or on the left hip: section 5 | Bukhari 827, 828 |
| Finger | Raised in the tashahhud. When, and whether it moves: section 5 | Muslim 579, 580 |

**Rules for them**

- One figure, **no face**, neither man nor woman. Scholars differ even on figures without a face, so the reviewer is asked, and **Settings gets "Show poses"** to turn them off.
- Where the schools differ, the figure must not decide in silence. Section 5 says how each way is shown.
- **Women:** Hanafi and Shafi'i texts describe some postures differently, others say it is the same. One line says so under the poses until the reviewer signs it.
- It plays once, slowly, and stops. "Play again" repeats it. With Reduce Motion it is a still picture.
- Every pose has a spoken description for VoiceOver and TalkBack.

## 5. The ways that differ: raising the hands, folding them, the feet, the finger

Asked for by the owner on 28 December: feet and finger in the sitting, the place of the hands, with and without raising them (Raf' al-Yadayn), and each school told apart.

### What the hadiths have

All opened and read in the full copy of the texts.

| Matter | One way | Another way |
|---|---|---|
| **Raising the hands** | At the opening, before bowing and after it: Bukhari 735, 736, Muslim 390, 391. Also on standing for the third rakah: Bukhari 739 | Only at the opening: Tirmidhi 257, Abu Dawud 748, Nasa'i 1026 (graders differ; Abu Dawud himself doubted the wording) |
| **Hands while standing** | Right over left: Bukhari 740, Muslim 401. On the chest: Abu Dawud 759, told by Tawus, who did not meet the Prophet ﷺ | Below the navel: Abu Dawud 756, 758 (graded weak). Above it: Abu Dawud 757 (graders differ) |
| **Feet, on the left foot** (iftirash) | Sit on the left foot, right foot upright: Bukhari 827, Muslim 498, Tirmidhi 292, Nasa'i 1158 (right toes to the qibla) | |
| **Feet, on the left hip** (tawarruk) | | In the last sitting the left foot comes out to the front and the person sits on the ground: Bukhari 828, Abu Dawud 963, Nasa'i 1262 |
| **Finger** | Raised, thumb and middle finger in a ring: Muslim 579, 580, Abu Dawud 726. "I saw him moving it": Nasa'i 889, 1268 | "He did not move it": Abu Dawud 989, Nasa'i 1270 (graded weak) |

### What each school is reported to hold

**Not reviewed.** Read on fatwa sites, not in the books of the schools. It is the question list for the reviewer.

| | Hanafi | Maliki | Shafi'i | Hanbali |
|---|---|---|---|---|
| **Raises hands** | Opening only | Opening only (better known). Also at bowing, in another report from Malik | Opening, bowing, rising. Standing for the third rakah: chosen by al-Nawawi | Opening, bowing, rising. Standing for the third rakah: one report from Ahmad |
| **Hands while standing** | Below the navel | At the sides. Another view folds them | Below the chest, above the navel | Below the navel. Other reports from Ahmad allow above it, or either |
| **First sitting** | On the left foot | On the hip | On the left foot | On the left foot |
| **Last sitting, 3 or 4 rakahs** | On the left foot | On the hip | On the hip | On the hip |
| **Last sitting, 2 rakahs (Fajr, Eid)** | On the left foot | On the hip | **On the hip** | **On the left foot** |
| **Finger** | Up at "la ilaha", down at "illa Allah" | Moves left and right, all through | Up at "illa Allah", stays up, no moving | Points at each "Allah", no moving |
| **Right hand** | Ring of thumb and middle finger | Three fingers closed, thumb and first finger out | All closed but the first finger | Two fingers closed, ring of thumb and middle finger |

- So "the last sitting" needs **two** facts: the school, and whether the prayer has one sitting or two. Shafi'i and Hanbali part ways only in prayers of two rakahs.
- Raising the hands is not a fifth school. It follows from the school, but a person can also set it alone.
- Many people follow no school and put the hands on the chest and raise them at bowing. They need a way of their own. The Shafi'i answer below quotes a scholar who says the chest is the view of none of the four schools, so it is not put under a school's name.
- Hands go up to the ears or to the shoulders. Both are in the hadiths (Muslim 391, Bukhari 735), and that too is reported to differ by school.
- Still to ask: the sitting between the two prostrations, raising the hands in the takbirs of Eid and janazah, and women's posture.

### How it is shown

The first draft showed the body from the side only. From there the feet hide each other, and a finger is one pixel. So a sitting step gets **three pictures**:

| Picture | Seen from | Moves |
|---|---|---|
| Body | The side, as now | Standing to sitting |
| **Feet** | Behind | The left foot folds under the person, or slides out to the right while the hip goes down |
| **Right hand** | Close, from above | The fingers close, then the first finger does what that way says, in time with the words below it |

- **Raising the hands** is one more movement before bowing, after it, and on standing for the third rakah. With it switched off, the figure goes straight on.
- **Hands while standing** has four places: below the navel, below the chest, on the chest, at the sides.
- Words under the finger are cut from the tashahhud the app already has, not typed again.

**Choosing.** Above the figure: the way in use, and "Change".

1. **Way of praying:** Hanafi, Maliki, Shafi'i, Hanbali, or "My own". Once a school is signed, it starts from the School setting that exists. Until then it starts as Not sure, because a silent choice would also be a ruling.
2. **Raise the hands at bowing:** on or off, whatever the school.
3. **Not sure:** nothing is chosen for the person. At those four steps both ways stand side by side, the same size, each with its hadith.

Changing it never changes the Asr time, and no way is called better or wrong.

**The names of the schools.** CLAUDE.md says nothing about a school's ruling is shown until a named scholar has signed it. So:

| Where | Names |
|---|---|
| The draft page (`poses-draft.html`) | Yes, with "Not reviewed" on it. The reviewer needs to see it |
| The app, before a signature | No. The person picks by picture: "Hands raised at bowing", "Sitting on the hip". Hadith under each |
| The app, after it | Yes. One value, the reviewer's name, turns them on, school by school |

**The notice.** The words, for the app and the draft page:

> **Learn to pray from a scholar or a teacher.** This app only gives you a first idea. If your teacher shows you something else, follow your teacher.

It stands as a card on the page of every prayer and on its first step, and as one short line under every moving figure: "Learn it from a teacher. This is only a first idea." It cannot be switched off, and it is not a pop-up, because people close those unread.

### In the code

As built: `prayer_way.dart` holds five questions (raising, how high, hands, sitting, finger). Each answer can stay open, and an open one shows every way beside the others, so "Not sure" and "My own" are one thing. `signedBy` is empty; a school's name appears only when a scholar's name is put there. The takbirs of Eid and janazah have no figure, and the second bowing of the eclipse says that raising the hands is left open.

The first plan was:

```
PrayerWay   raise: opening | bowing | bowingAndThird
            hands: belowNavel | belowChest | onChest | sides
            sit(first, last, sittings): onFoot | onHip
            finger: liftAndLower | liftAndStay | pointAtName | sideToSide
```

One value for each school and one for "My own". The walk takes the way as well as the form, and the figure reads the same value. A correction by the reviewer is one word in one place.

## 6. Building it

| Phase | What | Files |
|---|---|---|
| **1. One central form.** Built on 28 December | `Moves`, `PrayerForm`, `PrayerForm.steps`. The six walks that exist come out of it unchanged, checked word for word against `test/fixtures/walks.json` | `lib/data/prayers.dart`, new `lib/data/prayer_forms.dart`, tests |
| **2. Occasional prayers.** Built on 28 December | Eid, janazah, eclipse, rain, istikhara, repentance, prostrations, journey. "Only in this prayer", "What is different", rakah count | same, `how_screen.dart`, `prayer_page.dart` |
| **3a. Draft page.** Built on 28 December | Feet, right hand, the four places of the hands, raising on and off, the choice of way, the notice. **The owner looks at it before the app gets it** | `docs/content/poses-draft.html` |
| **3b. Poses in the app.** Built on 28 December | The figure, feet and hand, `PrayerWay`, the choice, the notice, the switch in Settings | new `lib/core/widgets/pose.dart`, new `lib/data/prayer_way.dart` and `prayer_poses.dart`, new `way_screen.dart` and `pose_view.dart`, `how_screen.dart`, `prayer_page.dart`, `settings.dart` |
| **4. The rest.** Built on 28 December | Witr, tahajjud, duha and the others, the three new pages, a list of all prayers with search | `prayers.dart`, `prayer_forms.dart`, `prayer_poses.dart`, `prayers_screen.dart` (`/guides`) |
| **5. Review.** Document made on 28 December, not yet reviewed | A scholar signs the moves, the forms and the poses, school by school | `docs/content/prayer-review.pdf`, made by `tool/review/` |

Order: 3a first, because it is small and changes what the rest must hold. Then 1, 2, 3b, 4.

**Tests**

- The six walks of today are the same before and after phase 1.
- Eid has its takbirs in both rakahs, eclipse 4 bowings and 4 prostrations, janazah 4 takbirs with no bowing or prostration.
- Every step has a numbered source, and every pose a description.
- New Arabic is cut by script and tested letter by letter, as now.
- Every way gives the right sitting in a prayer of 2, 3 and 4 rakahs, and the right number of raisings.
- No school is named on a prayer page while its reviewer is empty.
- The notice stands on every prayer page and first step.
- Pictures of every pose, day and night, at 320 px with large text.

## 7. Decisions for the owner

1. **The figure:** plain and without a face. Agreed on 27 December.
2. **Who reviews?** Still open from the last plan. Wrong steps for janazah or Eid change how people pray, so this should not be released before someone signs it.
3. **Names of the schools:** in the draft now, in the app only after a signature. To show them earlier, the owner has to change that rule in CLAUDE.md himself.

## Pages read for the differences

They show where to ask, and are not reviewed rulings.

- Janazah: [islamqa.info](https://islamqa.info/en/answers/12363/how-to-pray-salat-al-janazah), [Darul Uloom Deoband](https://islamqa.org/hanafi/darulifta-deoband/78879/what-is-the-correct-way-to-perform-janazah-prayer-and-what-should-be-recited-in-the-first-takbeer/), [al-Bayhaqi 6962](https://en.tohed.com/hadith/sunan-kubra-bayhaqi/6962/)
- Eid: [SeekersGuidance](https://seekersguidance.org/answers/hanafi-fiqh/eid-prayer-at-a-masjid-behind-a-shafii/)
- Eclipse: [Hanafi, askimam](https://islamqa.org/hanafi/askimam/4498), [islamqa.info](https://islamqa.info/en/answers/6111)
- Rain: [SeekersGuidance](https://seekersguidance.org/answers/guidance-answers/how-is-the-prayer-for-rain-salat-al-istisqa-performed/)
- Women's posture: [Hanafi](https://seekersguidance.org/answers/hanafi-fiqh/what-are-the-differences-between-the-prayer-of-a-man-and-a-woman-in-the-hanafi-school/), [Shafi'i](https://islamqa.org/shafii/qibla-shafii/33651/differences-in-a-womans-and-mans-prayer/), [the same for both](https://islamqa.org/?p=2192)
- Raising the hands: [dorar.net](https://dorar.net/feqhia/907), [Hanafi, only at the opening](https://islamqa.org/hanafi/qibla-hanafi/36546/why-dont-hanafis-raise-their-hands-when-going-into-ruku-or-raising-their-heads-from-ruku/), [Hanafi, how high](https://seekersguidance.org/answers/prayer/what-is-the-ruling-and-method-of-raising-the-hands-for-the-opening-takbir/)
- Hands while standing: [dorar.net, folding](https://dorar.net/feqhia/912), [their place](https://dorar.net/feqhia/914), [Shafi'i, and a list for all four](https://seekersguidance.org/answers/shafii-fiqh/can-pray-hands-navel-shafii/)
- Sitting: [dorar.net, two sittings](https://dorar.net/feqhia/1007), [one sitting](https://dorar.net/feqhia/1009), [islamqa.info, quoting al-Majmu', al-Mughni and Kashshaf al-Qina'](https://islamqa.info/en/answers/103886)
- Finger: [IslamOnline, quoting al-Fiqh ala al-Madhahib al-Arba'ah](https://fiqh.islamonline.net/%D8%AA%D8%AD%D8%B1%D9%8A%D9%83-%D8%A7%D9%84%D8%A5%D8%B5%D8%A8%D8%B9-%D9%81%D9%8A-%D8%A7%D9%84%D8%AA%D8%B4%D9%87%D8%AF/), [dorar.net](https://dorar.net/feqhia/1012)
- Whole prayer, both written by a Hanafi office: [Hanafi](https://islamqa.org/hanafi/daruliftaa-birmingham/87501/performing-salaah-according-to-the-hanafi-fiqh-2/), [Maliki](https://islamqa.org/hanafi/daruliftaa-birmingham/87353/salah-according-to-the-maliki-school-of-thought-2/)
- Figures without a face: [allowed](https://seekersguidance.org/answers/what-is-the-ruling-regarding-drawing-living-creatures-without-features/), [scholars differ](https://www.islamweb.net/en/fatwa/8273/drawing-animate-beings-without-features)
