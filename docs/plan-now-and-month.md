# Plan: now, prohibited times and the special days of a month

28 December 2026. **All phases are built.** iPhone's widget shows stars but cannot mark them, and it was seen only in the simulator. The 12 rakahs reminder comes just after Fajr begins. It follows the owner's list of the same day.

## 1. What was asked, and what is there today

| # | Request | Today | Work |
|---|---|---|---|
| 1 | No yellowish tint in the day look | `cardOn` is cream (`#FFF3D2`): the current prayer row, the selected tab, done amols, notes. Icons and small titles are brown (`#7A4F08`) | Small |
| 2 | "Adhkar" becomes "dhikr" | About ten places on screen and in reminders | Small |
| 3 | Suhoor and iftar times | **Built, not committed**: a card on Today and on a day's page. Not on the Prayer tab | Small |
| 4 | Chasht and the other voluntary prayers | Duha (chasht), ishraq, tahajjud, witr and more have pages, but sit behind tiles. "Chasht" is only a hidden search word | Medium |
| 5 | Prohibited times shown properly | One grey sentence under the list. It gives no start and end | Medium |
| 6 | Prayer duas in the Dua tab | 25 texts are in the app, but only on the prayer pages. Dua search does not find them | Small |
| 7 | Bismillah on its own line | Runs into al-Fatiha as one text | Small |
| 8 | "Now": dua, prayer, short dhikr, on the home screen and as reminders | Today shows the current prayer only. The Dua tab knows a dua for this hour | Large |
| 9 | Upcoming special amols, with day and time | "Coming up" in Calendar is mostly Mondays, Thursdays and Fridays, so the rare days drown | Medium |
| 10 | No Ramadan date under Rajab | The subtitle looks for the next Ramadan from any month | Small |
| 11 | Special amols of the month, in Calendar | Only for the chosen day | Medium |

**Found on the way:** from sunrise to Dhuhr, Today and Prayer say "No prayer time now". That is right for the five prayers, but it is the time of Duha. Items 4, 5 and 8 fix it together.

## 2. Rules

### Colour (1)

- `cardOn` becomes a pale blue, about `#E1ECFB`. Icons, links and small titles go from brown to the blue `#2F62B8`.
- Gold stays for the thin line in an arch, the star, the sun and the main button. Night does not change.
- Contrast of text on the new colour is at least 4.5 to 1.

### Words (2, 7)

- "Morning dhikr", "Evening dhikr", "Sleep dhikr", "Dhikr after prayer". The spelling is **dhikr**, which the app already uses. Change `wording.md`, and the names in `zikr.dart` and its fixture together. No Arabic changes.
- When a text opens with the whole Bismillah ar-Rahman ar-Rahim, the screen draws it on its own line. The stored text stays letter by letter. One shared widget draws it on every screen that shows Arabic.
- "Bismillahi tawakkaltu" and "Bismillahilladhi la yadurru" are one sentence and are **not** broken.

### Prohibited times (5)

`DayView.waits` gives three windows, each with a start, an end and a reason (Muslim 831):

| Window | From | To |
|---|---|---|
| The sun rises | Sunrise | 20 minutes after |
| The sun is at its highest | 10 minutes before Dhuhr | Dhuhr |
| The sun sets | 15 minutes before Maghrib | Maghrib |

- The hadith gives no minutes. 20 and 10 are already used for Duha; 15 is new. The page says "about", and **the reviewer confirms all three**.
- Each window is its own row between the prayers, muted, with an hourglass and both times. Small grey arcs mark them on the ring of Today. No red.
- During one, Today and Prayer say "The sun is rising. Voluntary prayer waits until about 8:14 AM".
- Near sunset it adds that whoever has not prayed Asr still prays it (Bukhari 579).
- After Fajr and after Asr (Bukhari 581) stay words, not a clock: they begin when the person has prayed.
- The schools differ on prayers with a cause. The page says so and names no school.
- No voluntary prayer is offered, and no reminder for one is sent, inside a window.

### Voluntary prayers (4)

- The Prayer tab gets a list "Voluntary prayers today", in order of time: after sunrise (ishraq), Duha (chasht), the 12 rakahs, witr, tahajjud. Each with its time, "Open now" when it is, a bell, and a way to its page.
- The name reads "Duha (chasht)" everywhere.
- Left out, as before: six rakahs after Maghrib (graded weak) and salat al-hajah (very weak). Salat at-tasbih waits for the reviewer.

### Now (8)

One rule, `nowFor(DayView, Settings)`, used by Today, the widget and the reminders, so they never disagree. It gives up to three lines:

1. **Prayer:** the current one with its end, or the voluntary prayer that is open, or the waiting window.
2. **Dua:** `duasNow`, with more moments: leaving Fajr, the hour of dua on Friday, Arafah. If nothing fits, no line.
3. **Short dhikr:** one line from the sourced list (a024, a033, a034, a035), changing through the day. Morning, evening or sleep dhikr takes its place while its set is open and not said.

On Today it is a card under the ring, before the five arches.

### Reminders (8, 9)

| Reminder | When | Default |
|---|---|---|
| Short dhikr | 1, 2 or 3 times a day, between Duha and Isha | Off |
| Dua of the moment | At iftar on a fasting day, the crescent, the last ten nights | Off |
| After sunrise, and the 12 rakahs | At the start of the window | Off |
| A special day | The evening before, as today | On |

- iPhone holds 64 notifications, and the app plans 60. Three dhikr reminders a day would shorten the plan from about a week to about five days. So a full list drops the short dhikr first and **never a prayer**. Today the plan simply cuts by time.
- A text says what to say, never that something was missed. Everything new rests in a pause except dhikr and dua.

### Special days (9, 10, 11)

- `specialDays(from, settings)` lists dated amols only: no Mondays, Thursdays or Fridays. A month-long amol is one line, not thirty.
- **Today:** "Coming up", the next three, each with its Hijri and English date, how many days are left, and the time ("from Maghrib" for a night, "suhoor ends 6:14 AM" for a fast).
- **Calendar, Month:** a section "Special in Rajab" under the chosen day: what holds all month first, then by date. A tap chooses that day.
- **Calendar, Coming up:** special days first, with a switch to add the weekly fasts and Fridays.
- **Subtitle:** the English dates of the month, such as "10 December to 8 January". The Ramadan date shows in Sha'ban only, and Ramadan keeps "is the first fast".
- **Some months have little.** In the review document, Safar, both Rabi, both Jumada, Rajab and Dhul Qa'dah have no amol of their own. They show the White Days and the new moon dua, and say so. The app does not fill them. No special fast or prayer is shown for Rajab or for mid-Sha'ban.

## 3. Phases

| Phase | Items | Files |
|---|---|---|
| **0** | Commit the jamaah and suhoor work | 22 files are uncommitted, and this plan touches many of the same |
| **A. Quick fixes** | 1, 2, 3, 6, 7, 10 | `layl.dart`, `zikr.dart`, `amols.dart`, `day_plan.dart`, `duas.dart`, `dua_screen.dart`, `dua_text.dart`, `pose_view.dart`, `counter_screen.dart`, `calendar_screen.dart`, `prayers_screen.dart` |
| **B. Prayer** | 4, 5 | `day_view.dart`, `prayers.dart`, `prayers_screen.dart`, `voluntary_screen.dart`, `day_ring.dart` |
| **C. Special days** | 9, 11 | new `lib/data/special_days.dart`, `calendar_screen.dart`, `today_screen.dart` |
| **D. Now and reminders** | 8 | new `lib/data/now.dart`, `today_screen.dart`, `reminders.dart`, `centre_screen.dart` |
| **E. Phone widget** | 8 | Android: a "now" line in `widget_repository.dart` and `SunnahWidget.kt`. iPhone: WidgetKit from nothing, with an App Group |

B comes before D, because "now" needs the windows. E stands apart: the iPhone half is native work and needs a real phone.

**For item 6:** the groups are "In the prayer" (opening to salam), "After the prayer", and "Witr, janazah, istikhara and others". The texts are already sourced; only `tool/duas.py`, the groups and the search change. The page keeps "Waiting for a scholar to review it".

## 4. Tests

- Windows: one minute before, at and after each edge; in the far north, where they could meet; with adjusted times.
- No voluntary prayer or its reminder falls inside a window, on every day of a year in six cities.
- `nowFor` at every hour of an ordinary day, a Friday, Ramadan, an Eid and a pause.
- A full plan of 60 never drops a prayer for a dhikr.
- The month section for all twelve months, also with the Hijri date moved by a day.
- The subtitle in Rajab, Sha'ban, Ramadan and Shawwal.
- Al-Fatiha on two lines equals the stored text when joined again.
- Pictures in day and night, and at 320 px with large text.

## 5. For the reviewer

- The minutes of the three windows.
- Whether the window before Dhuhr holds on Friday.
- The hour chosen for each short dhikr. The hadiths say "any time" or "every day", so the app must not suggest that an hour is special.
