# Plan: time, dates, prayer and dua

27 December 2026. **Phases A, B and C are built. D is open: no scholar has reviewed any of it.**

Built differently from the plan: Voluntary prayers stays a screen of its own, called Tonight on the Prayer tab. The other prayers are three rows there, each opening its own list (`/guides/:group`). The screen does not stay on during the steps, because that needs another plugin. Isha shows no end time. The janazah page leaves out what no cited hadith says.

Goes with: [content/duas.md](content/duas.md) (62 duas), [content/prayers.md](content/prayers.md) (every prayer, with steps and references), `content/duas.json` (the Arabic, for code), and [content/screens-draft.html](content/screens-draft.html) (six screens; open it in a browser).

## 1. What was asked, and what is there today

| Request | Today | Work |
|---|---|---|
| 12-hour time | Every time goes through one function, `hm()` in `lib/data/day_view.dart`, which writes 24-hour | Small |
| English and Hijri date | Today shows both, without the English year. Prayer times shows neither. Day and Moon show only the English one | Small |
| Current prayer time | Prayer times lights the current row. Today shows only the **next** event | Medium |
| Current time | Nowhere | Small |
| Daily duas | Four counted zikr sets. No duas for daily moments | Large, mostly content |
| Prayer section | Times, and four voluntary prayers with one line each. No rakahs, steps or words | Large, mostly content |

## 2. Before starting

1. **The newest code is not committed.** The open amol list, own amols and 102 amols are only in the worktree `flutter-app-qa-audit-a51824`: more than 40 changed or new files. This work touches the same files (`today_screen`, `day_view`, `router`, `screens_test`). Commit and merge that first.
2. **A reviewer is needed.** How to pray is a school's ruling almost by definition, and `CLAUDE.md` forbids showing one unsigned. Section 6 says how to build without breaking that.

## 3. Rules

### Current prayer

`DayView.latest` is not enough. It answers Fajr at 10 in the morning, when Fajr ended at sunrise. Add `DayView.current`:

| From | To | Shows |
|---|---|---|
| Fajr | Sunrise | Fajr, until 7:54 AM |
| Sunrise | Dhuhr | **No prayer time now.** Dhuhr at 12:17 PM |
| Dhuhr | Asr | Dhuhr |
| Asr | Maghrib | Asr |
| Maghrib | Isha | Maghrib |
| Isha | Fajr | Isha |

- On Friday, Dhuhr is called Jumuah.
- The end of Isha differs between schools. Show "until Fajr", and name the middle of the night on the detail page. A reviewer confirms this.
- `latest` stays as it is, because the after-prayer zikr set needs it.

### 12-hour time

- Change `hm()` to give `4:33 PM`. About 50 places follow, including reminders and widget data.
- The month table has six times in a row and must fit 320 px. There, write `4:33` and put AM or PM in the column heading.
- Midnight is `12:05 AM` and noon `12:17 PM`. Test both.
- No 24-hour switch for now. Add one if people in Europe ask.

### Current time

- `DayCubit` already ticks at each minute and when the app is reopened. Show hours and minutes, no seconds.
- It is the time in the **chosen city**, not of the phone. When the two differ, add the city name: "3:05 PM in London".

### Dates

- One line for both, everywhere: `13 Sha'ban 1448` and `Thursday 21 January 2027`.
- The Hijri date turns at Maghrib and the English one at midnight. After Maghrib keep today's words: "Thursday night, 21 January".
- Add both to Prayer, Day and Moon.

## 4. Screens

### Tabs

**Today, Prayer, Dua, Calendar, You.** Five fit at 320 px.

- Prayer becomes a tab because people open it five times a day.
- Zikr becomes a part of Dua: two halves, Duas and Zikr. Nothing is lost, and the counter does not change.
- **Quran was planned as the fifth tab.** When it comes, You moves to a button on Today. Six tabs would be too many.

### Today

The ring keeps its place. Inside it, from top to bottom: time now, **current prayer** and its end, then the countdown to the next event. A tap opens Prayer.

### Prayer tab

1. **Now:** current prayer, from, until, time left, and "How to pray".
2. **Today's times** with fard and sunnah counts. The bells stay. Month and Adjust move to the top.
3. **More prayers:**
   - Night and day: witr, tahajjud, tarawih, duha, after sunrise, mosque, after wudu
   - Friday and Eid
   - On occasion: janazah, istikhara, repentance, eclipse, rain, travel
   - Learn: wudu, one full prayer, when something goes wrong

Tarawih shows in Ramadan, Jumuah on Friday and Eid on its day, all at the top.

### One prayer

- **Steps:** one step on each page, with what to do, what to say, the meaning and the source. The screen stays on.
- **Rakahs:** sunnah, fard, sunnah, witr, as a row.
- **Words:** all Arabic on one page, for learning.
- **Sources:** references, grades, and what waits for a reviewer.

The steps come from one shared list. Maghrib is that list with three rakahs, so the text is written once.

No pictures of positions in the first version. A wrong picture teaches a wrong prayer, and hand and sitting positions differ between schools.

### Dua tab

- **For now:** one or two that fit this hour, from rules the app already knows: on waking after Fajr, at iftar on a fasting day, the crescent on the first night, Laylat al-Qadr in the last ten nights.
- **Groups:** 12, with search in English.
- **One dua:** Arabic (size from Settings), how to say it, meaning, when, source, grades. Save, Share, Report.
- Saved duas come first. No counting, no completion, no streak.

## 5. Building it

| Phase | What | Files |
|---|---|---|
| **A. Time and dates** | 12-hour, both dates, time now, current prayer on Today | `day_view.dart`, `day_ring.dart`, `today_screen.dart`, `prayers_screen.dart`, tests |
| **B. Dua** | `lib/data/duas.dart` and fixture, tab with Zikr inside, list, one dua, saved | new `features/dua/`, `sets_screen.dart`, `router.dart`, `shell.dart`, `settings.dart` |
| **C. Prayer** | Tab, detail, steps, words, all types | new `lib/data/prayers.dart`, `features/prayers/`. `voluntary_screen.dart` goes into it |
| **D. Review** | Transliteration, reviewer's corrections, then the "not reviewed" note comes off item by item | content only |

A can ship alone, and answers four of the five requests. B before C, because B is simpler and settles how text, source and review status look.

**Code notes**

- Reuse the `Dua` class from `zikr.dart` and add `when`, `grades` and `id`. Words said in prayer are the same class.
- Keep content as Dart constants, like the amols. It is small and needs no loading.
- Copy `content/duas.json` to `test/fixtures/` and test letter by letter, as `zikr_test.dart` does.
- Keep `/zikr`, `/count/:slot`, `/prayers` and `/voluntary?open=` working. Reminders and widgets open them.
- Saved duas are a list of ids in `Settings`.

**Tests**

- `hm` at midnight, noon and one-digit hours.
- `current` one minute before and at each change, after midnight, on Friday, and in a far north city.
- About 25 existing expectations hold 24-hour text and must change.
- Pictures of each new screen, day and night, at 320 px with large text.
- Every dua and step has a source with a number.

## 6. Religious content

- **Arabic** was cut from hadith texts and quran.com by script. The quran.com text of Ayat al-Kursi equals the one already in the app, letter by letter.
- **Found on the way:** one common copy of Bukhari 834 has a broken letter, and Bukhari 831 has the narrator's words inside the tashahhud. Bukhari 6326 and 1202 are used instead.
- **Numbers** were looked up in a full copy of the texts. Six were also opened on sunnah.com and matched. Open the rest there before release.
- **Schools:** each step shows only what the hadith says. Where schools differ, the step says so and that it waits for a reviewer. No choice is made for the person.
- **Every page** carries "Not reviewed by a scholar yet", as the amols do.
- **My advice: do not release C to the public before one scholar has signed the steps.** A wrong dua meaning is a mistake. A wrong prayer guide changes how someone prays. A and B carry far less risk.
- **Sunnah.com** does not allow scraping or copying whole collections. Citing numbers is fine. Its English translations are not used.

## 7. Decisions for the owner

1. Tabs: Today, Prayer, Dua, Calendar, You, with Zikr inside Dua. Yes?
2. Who reviews the prayer steps? Without a name, phase C can be built but should not be released.
3. Which school first? Hanafi and Shafi'i were suggested before.
4. Bangla meanings beside the English? The app is English first, so this plan leaves them out.
