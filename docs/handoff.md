# Handoff, 26 December 2026

Written by the Claude session that planned, designed and built the app in the cloud. It had no Flutter, no Mac and no real phone; everything ran in GitHub Actions. Trust the code over this file where they differ.

## 1. Where things stand

- `main` holds everything (merge of PR #1, commit `479b8e5`).
- One change is **not committed**: `ios/Runner/AppDelegate.swift` sets the notification centre delegate. Without it iOS does not show a reminder while the app is open. It follows the plugin's README, but has not been compiled.
- `flutter test`: 281 passed. A full walk of 28 screens passed on an Android emulator (API 34, debug build).

| Phase | State |
|---|---|
| 0 Base, 1 Core | Done |
| 2 Habit: zikr, fasting, pause, voluntary, reminders | Done |
| 3 Calendar, Day, Amol, All amols, Four schools, Moon | Done |
| 4 You: week, my amols, reminder centre, settings, sources, report | Done |
| 5 Outside the app | Android: two widgets, ringing suhoor alarm. Share card: both platforms. iPhone: home widgets only |
| 6 Ready for stores | App icon and launch colours only |
| 7 Quran, Reader, hifz, Pro | Not started. Planned after Ramadan |

**Added on 27 December 2026:** 12-hour time, both dates, time now and current prayer, a Prayer tab (every prayer, step by step) and a Dua tab (62 duas, saved duas, search). Tested with `flutter test`, and opened once on an iPhone 17 simulator (setup, Today, Prayer, Dua). Never on a real phone or on Android. **Do not release the prayer steps before a scholar has signed them.** Open: transliteration, and opening each hadith number on sunnah.com. Details in `plan-prayer-dua.md`. On 28 December every prayer got a step-by-step walk, with moving figures and a choice of way (`/way`), and a list of all prayers with search (`/guides`). Only a scholar's review is left. Hand over `content/prayer-review.pdf`; after any change to a prayer text or figure make it again with `flutter test tool/review/export.dart && python3 tool/review/build.py` (needs Chrome on a Mac). Its version number changes with the content, and a signature holds for one version. The plan is in `plan-prayer-guide.md`.

**Then the look changed, at the owner's wish:** the phone's own font instead of Marcellus and Figtree, lists as rows on one card, a simpler Prayer tab, iPhone page slides with back swipe. The sky and the colours stayed. Today, Prayer and one prayer page were seen on the iPhone 17 simulator, in the night look only; the rest in test pictures. The pictures in `design/` show the old look.

**Added on 28 December 2026: the Mihrab look**, at the owner's wish. Every screen was rebuilt with arches and cards; colours, texts and rules stayed. Format, analyze and 782 tests pass. The full walk on an iPhone 17 simulator passed, night and day; only the last integration test failed (the phone took 0 of 60 reminders), most likely because a fresh simulator has no notification permission; not checked. Never on a real phone or Android. Differences to know: the "Change" button left Today (My amols is under You); the Prayer tab shows the other prayers behind four tiles; the circle of moons has small touch targets (about 22 px on a 320 px phone), with the week of arches under it as the larger way; the arch on Today is tall, so only the first amol shows above the fold.

**Early and jamaah reminders, and daily suhoor and iftar, also on 28 December 2026.** `lib/data/jamaah.dart` holds the times of a mosque, `planReminders` the rules, `lib/features/fasting/fast_times.dart` the card. The jamaah numbers of older versions were made up by the app, so those that were never changed load as not set. Analyze and 811 tests pass. On an iPhone 17 simulator the phone took all 60 and an early reminder arrived. On an Android emulator all 300 were taken, in 5 seconds on a debug build; every change of a setting plans them again, so watch the smoothness on a real phone and lower `PhoneReminders.limit` if it stutters. Arrival on Android and on any real phone was not checked.

**Now, waiting moments, special days and the iPhone widget, on 28 December 2026** (`plan-now-and-month.md`). `lib/data/waits.dart`, `special_days.dart` and `now.dart` hold the rules. The minutes of the waiting moments are not reviewed. The Android widgets drew themselves on an emulator. The iPhone widget (`ios/SunnahWidget/`, App Group `group.com.habiburrahmanovie.sunnahamol`) was built and placed on an iPhone 17 simulator, small and medium. A real iPhone needs a signing team with that App Group for both `com.habiburrahmanovie.sunnahamol` and `com.habiburrahmanovie.sunnahamol.widget`. It has no Lock Screen size and its stars cannot be tapped.

**Tablet layout, first part, on 28 December 2026.** `lib/core/widgets/room.dart` decides by the window; the rules are in `screens.md` under Tablets. Built: the side rail, Today and Prayer. Every other screen is one column of 640 beside the rail; Welcome, Counter and Moon still stretch over the whole window. Still to build: the two-column layouts of the other screens, and a word for "phone" that suits a tablet. With it, the calendar now moves to the next Hijri day at Maghrib, as Today did.

**Arabic text, 29 December 2026.** One widget, `ArabicWords` (`lib/features/dua/arabic_words.dart`), draws it everywhere. `lib/data/quran.dart` says where each ayah ends as word counts, so no Arabic letter was changed; the counts were compared with the Uthmani text of api.alquran.cloud. A new Quran text needs its counts there, and a test checks them. Seen in test pictures and on an iPhone 17 simulator; never on a real phone or Android.

**Words on the amol pages, 29 December 2026.** An amol that names a dua or a dhikr now shows it under "What to say" (`lib/data/amol_duas.dart`, at most four). 46 texts were added to `content/duas.json`, so the Dua tab has 108 duas in 19 groups. The Arabic was cut by a script from the hadith data with sunnah.com numbers, and the Quran from QuranEnc.com. sunnah.com itself was not opened. The dua for entering home (Abu Dawud 5096) was left out, because its graders call it weak. The Eid takbir is the words of Ibn Mas'ud, Ibn Abi Shaybah 5769; its vowel marks were put together from other hadith texts. Al-Mulk, al-Kahf, as-Sajdah and al-Insan are only named, because they are whole long surahs. Not reviewed by a scholar.

**Release build decision, 28 December 2026.** The owner asked to treat all content as passed by an alem. The "waiting for review" notes are gone and `AskAlem` warns on the first screen and under religious content. No scholar has signed anything: the app claims no review, names no school's way, and `signedBy` is empty. This replaces the "do not release before a signature" line above. The review documents were not changed. On 29 December 2026, at the owner's wish, the warning became small and grey and was left only on the first screen and under Sources.

**Ratings, 29 December 2026.** A "Rate the app" row under You and the phone's own rating box, both through `in_app_review` (`lib/data/review_repository.dart`, `lib/features/review/`). Put the Apple ID in `PhoneReview.appStoreId` once App Store Connect gives it. Tests and both debug builds pass; the box and the store page were never seen on a phone. On Android the box only works for a build installed through Google Play. The Android build warns that `in_app_review` 2.0.12 still applies the Kotlin Gradle plugin, which a later Flutter will refuse: update the package before moving Flutter up.

**Pronunciation and review, 1 January 2027.** `lib/data/pronounce.dart` works out English and Bangla letters from the vowel marks, with no tajweed rules; `SaidWords` shows them under the Arabic. `flutter test tool/review/duas.dart` makes `content/dua-review.pdf` for the scholar, with the open questions in yellow. The narrator's words were taken out of the istikhara Arabic. Hadith texts and numbers were compared with two public datasets, not with sunnah.com, which refuses automated requests; the Eid takbir was not checked. No audio, at the owner's wish. The same day the Arabic of 84 duas and prayer words was compared with dua.gtaf.org (the same words once vowel marks and alef spellings are set aside), by running both through the script. Three script faults were found and fixed. Three vowel differences are for the scholar: `toilet-in` (khubuthi, theirs khubthi), `keep-blessing` (niqmatika, theirs naqmatika), `loss` (u’jurni, theirs ajurni). No text of theirs was copied; they state no licence. In Bangla a short note under every pronunciation says it may have mistakes.

**Noorani look, 1 January 2027.** Arabic is drawn with the DigitalKhatt IndoPak font (OFL, a pre-release), with Amiri behind it for the marks it lacks. The Quran texts are now the Indo-Pak ones of DigitalKhatt (MIT), cut by `tool/indopak.py`; ayah numbers in al-Fatiha follow that print. The paragraphs above that name QuranEnc describe the older text. Checked the same day on the iPhone 17 simulator and the Pixel 9 emulator: all 134 distinct texts drawn one by one, and the dua, counter, tasbih, settings, Fajr step and istikhara screens. No broken, missing or clipped letters seen. Never on a real phone.

**Counter redesign, 1 January 2027.** The counter shows the words ayah by ayah for the Quran (Arabic right, sound and meaning left) and counts with a small round button in place of the large moon. The meanings per ayah are Rowwad's from QuranEnc, footnote marks removed; a test checks that they join to the meanings already shown. The free counter and the Dua pages did not change. In the morning and evening sets the three suras are three steps, three times each; in the sleep set they stay one step, as Bukhari 5017 has them read together.

**Automatic amols, 1 January 2027.** Decided by the owner. Only daily amols, the weekly fast and own amols are picked and reminded one by one. Friday and dated amols show by themselves in Today's list, above the person's own, marked "Special". One switch (`special`) gives one note on the morning of a special day (a month-long one only on its first day), the evening-before notes and the duas of the moment; the separate switches for Friday, Ashura and the rest are gone, and the hour-of-dua reminder no longer has its own time. Amols for an occasion (travel, illness and so on) and the two monthly ones with no date are only read. The home-screen widget and "This week" still show only the picked ones. The design pictures show the older lists.

## 2. Never tested

- **iPhone:** only the first four screens, on an early version, in a simulator. Everything after School is new there.
- **Any real phone:** reminders arriving on time, the alarm sound and snooze, tapping a star on the Android widget, Use my location, the share sheet, smoothness.
- **The Android release build:** it compiles, but nobody has opened it. The emulator ran the debug build.

## 3. What to do next

1. Get it running on iPhone and fix what shows up. Walk every screen, day and night. Try You > Reminders > "Send a test" with the app open.
2. iPhone native work, on the Mac with Xcode:
   - WidgetKit: Lock Screen widgets, and tapping a star (iOS 17 App Intents). The home widgets are built.
   - Live Activity for the fast: suhoor countdown, then iftar.
   - Suhoor alarm through AlarmKit where iOS has it. Today iOS gets a normal notification. It is marked time sensitive, which does nothing until the Time Sensitive Notifications capability is added.
   - The deployment target is 15.0. The plan says 16.1, needed for Live Activities.
3. Phase 6: speed on a real phone, VoiceOver and TalkBack, small screens, privacy text, store pictures.
4. Phase 7.

## 4. Known gaps and loose ends

- Report an error opens the share sheet, because there is no address yet. Ask the owner for one, then use it in `lib/features/you/report_screen.dart`.
- The first open does not pick a calculation method by country. It starts with Moonsighting, and the user checks the times on the next screen. The product plan has a table of defaults per country.
- iPhone still allows landscape, but every phone screen was designed for portrait.
- `pubspec.lock` is not in git, because `.gitignore` has `*.lock`. An app should commit it. The versions the tests used: `git show origin/results/checks:pubspec.lock > pubspec.lock`.
- Android release signs with the debug key, and shrinking is off (`isMinifyEnabled = false`), because it can drop what the notification plugin needs. Add its rules and test before turning it on.
- Android uses `USE_EXACT_ALARM`. Google Play reviews that permission.
- A phone keeps about 64 planned notifications per app, so the app plans the next 60 (300 on Android). With the usual reminders that is about a week on iPhone, with every early and jamaah reminder on only three or four days. The last one asks to open the app. The reminder centre says so.
- The sky animates all the time. Its cost was never measured on a real phone.
- The reminder of the evening before has no "Set alarm" button yet. The design has one.

## 5. Where the app differs from `docs/screens.md`

The document came first. These are deliberate:

- Calendar has arrows and a swipe to change month.
- Settings has no Language or Pro row, because neither exists yet.
- Sleep dhikr reminds one hour after Isha, not at a chosen bedtime.
- Far north and south, where the sun may not rise or set, times come from the closest latitude where it does, and the screen says so.

## 6. How the data was made and checked

| Data | Source | Check |
|---|---|---|
| Prayer times | `adhan` package, 6 methods | Reference tables for 6 cities, `test/fixtures/prayer_times.json`. Also order and date at places all over the world, and at the date line |
| Moon, sun, crescent | `lib/data/moon.dart`, after Meeus and Yallop | Tables made with Astronomy Engine, `test/fixtures/moon.json` |
| Hijri dates | Umm al-Qura, `hijri` package | Bangladesh starts a day later (`usualHijriShift`). Compared with the announced Rajab 1448 and Dhul Hijjah 1447 only. The user can shift by one day either way from there |
| Cities | GeoNames, CC BY 4.0, 5000 people or more | Rebuilt with `tool/cities.py` |
| Dhikr | Arabic from hadith datasets | Compared letter by letter with `test/fixtures/zikr.json` |
| Amols | 20 in the app, from a list of 102 | Every number looked up in a public hadith text. **No scholar has reviewed any of it** |

The usual test moment is London, 21 January 2027, 15:05 UTC (13 Sha'ban 1448: a Thursday and a White Day), and 20:30 UTC for night.

Jerusalem is shown without a country on purpose.

## 7. Tests

- `test/support.dart`: `openApp()` starts the whole app with fakes for the store, reminders, share sheet, widgets and location. `shoot()` saves a picture to `build/shots`.
- `test/pages.dart` lists the screens. `pictures_test.dart` takes a picture of each in day and night, `fits_test.dart` looks for overflow on small phones, `screens_test.dart` walks the flows. They are apart so that they run at the same time.
- `integration_test/app_test.dart`: the walk on a real device or emulator, the whole reminder plan handed to the phone, and pictures of the Android widgets.
- On a slow emulator, wait for a widget to appear rather than for a fixed time.

## 8. GitHub Actions

`.github/workflows/ci.yml` runs on pushes to `build/**` only, not on `main`:

- every push: format, analyze, tests (about a minute)
- `[android]` in the commit message: emulator walk, about ten minutes. Rarely, please
- `[apk]` in the commit message: a small arm64 release APK
- iPhone: manual start only. The owner does not want it run

Results land in the branches `results/*`. They are output, not code: never merge them. `build/habit`, `build/next` and `build/try` are old, fully contained in `main`, and can be deleted.

## 9. Design

Everything is in `docs/design/`; its `README.md` explains the parts. For what is left to build, look at `pictures/todo-*.webp` and `prototype/screens3.html`.

## 10. Other documents

- `docs/screens.md`: the app spec, every screen with purpose, actions and rules.
- `docs/ui-flow.md`: how the screens connect, with the real routes.
- `docs/master-plan.md`: phases and tests. Its parts about cloud runs and one pull request per phase are out of date.
- `docs/private/product-plan.md`: market, positioning, features, income, roadmap. In Bangla.
- `docs/private/amols.csv` and `amols-weak.csv`: the full research list, and practices left out because their source is weak. The live sheet for reviewers may be newer: https://claude.ai/artifact/1qqmoMtePU3gXog27YkVFg

`docs/private/` ignores itself in git, because the repository is public.

## 11. Open decisions, for the owner

- Which two schools launch first (Hanafi and Shafi'i were suggested), and who reviews them.
- Decided on 31 December 2026: the store name is **Sunnah Amol : Prayer Time**, the name under the icon is **Sunnah Amol**, and the id is `com.habiburrahmanovie.sunnahamol` on both platforms. The id is fixed for good at the first store upload.
- The address for error reports.
- Pro price, reciter audio and translation licences.
- The morning wording of the opening dua (Muslim 2723) needs a reviewer.
