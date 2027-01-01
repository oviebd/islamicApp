# Sunnah app: screens and functionality

Working plan for the design and the build. Theme: Layl, night and day. Date: 26 December 2026.

**34 screens at launch, 6 surfaces outside the app, 6 screens after Ramadan.**

## 1. How the app is put together

- Five tabs at launch: **Today, Prayer, Dua, Calendar, You**. Zikr is the second half of Dua. When Quran comes in version 1.5 it needs a tab, and You moves to a button on Today.
- A tab keeps its place. Other screens slide in over a sky that never moves, and go back the same way.
- Everything works without an account and without internet. Prayer times, Hijri dates and the moon are calculated on the phone.

### Tablets

The window decides, not the device. The code is `Room` in `lib/core/widgets/room.dart`.

| Window | Layout |
|---|---|
| Under 600 wide, or under 480 high | The phone layout with the tab bar. Also a narrow half of an iPad, and a phone on its side |
| 600 to 999 wide | A rail of tabs on the left, two columns where they fit |
| 1000 wide and up | The rail, and two columns that scroll apart |

- The rail is 92 wide and replaces the tab bar. Reminders and the look button stand at its foot, not at the head of the tabs. It leaves for the first steps, the counters and the moon.
- **Today:** the ring grows. On its side it stays while the amols scroll. Amols stand two in a row.
- **Prayer:** the current prayer and the other prayers on the left, the times on the right. Upright, the month takes the whole width. Adjust times is a button at the top.
- Every other screen is one column, at most 640 wide, until its own tablet layout is built.

### Main flows

```text
First open   Welcome > Location > Prayer time check > School > Pick your amols > Reminders > Today
Daily        Today > star an amol          Today > Zikr set > Counter > Set complete > Today
Plan ahead   Reminder (evening before) > Day > Set alarm > Suhoor alarm > Fasting day
Learn        Calendar > Day > Amol > Four schools > Sources
Pray         Prayer > How to pray > Step by step > Dhikr after prayer
Dua          Dua > For this hour, or search > One dua > Save
Fix times    Prayer > Adjust times
Rest         You > Pause > Today (paused)
```

## 2. Rules that hold everywhere

| Rule | What it means in the app |
|---|---|
| The Hijri day turns at Maghrib | After Maghrib the date, the calendar and the moon move to the next day |
| The to-do day turns at Fajr | Witr and tahajjud after midnight still count for the same day |
| Look follows the sky | Auto: day from sunrise to Maghrib, night from Maghrib to sunrise. Can be fixed in Settings |
| One fast, several reasons | Fasts that fall together are shown once |
| Fasting limits | No fasting cards on either Eid. A note when Friday would be fasted alone |
| Dated amols show by themselves | An amol tied to Hijri dates (White Days, Ashura, Arafah, Ramadan, the Eids) cannot be picked. It is in the calendar for everyone, and on Today when its day comes |
| 12-hour time | Every time reads 4:33 PM. Only the month table leaves AM and PM out |
| Any number, one is enough | There is no limit on amols, and the app never pushes for more |
| Own amols | Always marked "Yours". They carry no source, no reward and no school ruling |
| No streaks | No broken chains, no red, no points |
| Sources always visible | Every amol shows its references and their strength |
| No unsigned rulings | Until a named scholar signs, the school card shows no ruling and says to ask an alem |
| Worship is free | Pro covers hifz plans, backup and family only |

### Reminders

| Reminder | When | Default |
|---|---|---|
| The evening before a special day | 30 minutes after Maghrib | On |
| Suhoor alarm | 45 minutes before Fajr, can be changed | Off until set |
| Prayer times | At each prayer, one switch each | On |
| Before a prayer, before sunrise | 20 minutes before, or 5 to 60. One switch each; sunset is Maghrib | Off |
| Before the jamaah | 20 minutes before, or 5 to 60. One switch each, Jumuah apart | On once a time is set |
| Morning and evening dhikr | 20 minutes after Fajr and after Asr | On |
| Sleep dhikr | Bedtime chosen by the person | Off |
| Short dhikr | 1 to 3 times a day, evenly between Duha and Isha, never in a waiting moment | Off |
| Special days (one switch) | A note on the morning of a Friday or a dated day, the evening before, and the dua at iftar, the new moon and the last ten nights | On |
| After sunrise (ishraq) | 20 minutes after sunrise | Off |
| 12 rakahs of sunnah | 5 minutes after Fajr begins | Off |
| Friday, the last hour | 60 minutes before Maghrib | On |

### What the app remembers

City, method, school, minute adjustments, your amols, the amols you wrote, retired amols, what was completed each day, zikr counts, reminders, pause, look, Arabic size, Hijri correction, saved duas, bookmarks and hifz history. All on the phone. Backup is optional and part of Pro.

## 3. Screens

### 1. First open

Runs once. Six steps, no account, under a minute.

#### Welcome

Say what the app does in one breath, then get out of the way.

**Shows**

- Language at the top: Phone, English, বাংলা
- A rising moon and one sentence
- One button, no sign-up

**Actions**

- Language: the app turns at once
- Begin: go to Location

**Rules and states**

- Shown only on first open

**Data:** None  
**Leads to:** Location

#### Location

Everything that follows depends on where the person is.

**Shows**

- Use my location
- A searchable city list, each with the time there now, marked "Now"
- Where the location is kept: on the phone only

**Actions**

- Pick a city: prayer times, moon and calendar change for that place
- Continue: go to Prayer time check

**Rules and states**

- Permission refused: the city list does the whole job
- Travel: Today asks once if the city should change

**Data:** City list with coordinates and time zone  
**Leads to:** Prayer time check

#### Prayer time check

Win trust early. A person who sees wrong times leaves.

**Shows**

- Today's five times for the chosen city
- The question: do these match your mosque?
- Today's Hijri date, with a day earlier and a day later

**Actions**

- They match: go to School
- Not quite: open the list of methods and watch the times move

**Rules and states**

- The method starts from the country
- Small gaps are fixed later in Adjust times

**Data:** Calculated on the phone (adhan)  
**Leads to:** School

#### School

Set the Asr time and decide which ruling is shown first.

**Shows**

- Hanafi, Maliki, Shafi'i, Hanbali, or not sure
- The Asr time for that choice, live

**Actions**

- Choose one: the Asr time updates
- Continue: go to Pick your amols

**Rules and states**

- Not sure is a full answer: earlier Asr, and all four views shown equally

**Data:** School setting  
**Leads to:** Pick your amols

#### Pick your amols

Start small. The most beloved deeds are the regular ones (Bukhari 6464).

**Shows**

- Six good amols to begin with
- How many are chosen, and that they can be changed any time

**Actions**

- Tap to choose or drop
- Continue: go to Reminders

**Rules and states**

- One is enough to continue
- Zero is allowed through Skip

**Data:** Amol list  
**Leads to:** Reminders

#### Reminders

Explain the reason first, then ask the phone for permission.

**Shows**

- A sample of the evening-before reminder
- Three switches: the evening before, prayer times, dhikr

**Actions**

- Allow reminders: the phone asks, then Today opens
- Not now: Today opens, and the app does not nag

**Rules and states**

- Permission is asked once, here

**Data:** Reminder settings  
**Leads to:** Today

### 2. Today

The tab people open many times a day.

#### Today

Answer three questions in two seconds: what is next, what are my amols, what must I prepare.

**Shows**

- Hijri and Gregorian date. The Hijri day turns at Maghrib
- The day ring: sun by day, moon by night, prayers as points
- Under the ring, the "Now" card, from `nowFor` in `lib/data/now.dart`: the prayer (or the waiting moment), a dua when one fits, and a dhikr. The dhikr is the morning, evening or sleep set while open and not said, else one short dhikr that changes by the hour
- In the ring: the time now, the current prayer and its end, and the countdown to the next event (iftar, suhoor, or a prayer)
- When suhoor ends and when iftar is, every day. After Maghrib, those of tomorrow
- Your amols that belong to today, with a star to complete each
- Today's amols, one list: first those of the weekday or date, marked "Special" (three, then all on a tap), then the person's own
- Tomorrow, with one action

**Actions**

- Tap the star: mark an amol done
- Tap the name: open the amol or its zikr set
- Plus: All amols, to add one
- Tap the ring, or one of the five prayer arches under it: the Prayer tab
- Tap the moon: Moon tonight
- Set alarm: the suhoor alarm is set
- Sun or moon button: change the look

**Rules and states**

- Fasting day: says Iftar in or Suhoor ends in
- Between sunrise and Dhuhr it says No prayer time now. Isha shows no end, because the schools differ on it
- The time is that of the chosen city. When the phone's clock differs, the city is named
- Paused: fasting is hidden, zikr stays. The suhoor and iftar card goes too, unless it is a Ramadan day still fasted
- On both Eids and 11 to 13 Dhul Hijjah the card says No fasting today
- The day resets at Fajr, so witr still counts at night
- One fast with two reasons is shown once, and its star counts for both
- A night amol, such as tarawih, shows on the day whose Maghrib begins it
- The iftar countdown and the suhoor alarm on a White Day, Ashura or Arafah need the Monday and Thursday fast on the list

**Data:** Prayer times, Hijri date, your amols  
**Leads to:** Prayer times, Moon tonight, Amol, My amols, All amols, Zikr sets, Day, Reminder centre

#### Prayer (tab)

What is prayed now, the full day and month, and a way into every prayer.

**Shows**

- Both dates, and the current prayer with its times and what is left
- What belongs to today: Jumuah, Eid, tarawih
- Every other prayer behind four tiles: night and day, Friday and Eid, on occasion, learn
- Five prayers and sunrise, with the current one lit
- When suhoor ends and when iftar is, as on Today
- Times when voluntary prayer is not prayed (Muslim 831)
- Month: 30 days in a table

**Actions**

- Bell: turn that prayer's reminder on or off
- Day or Month: switch the view
- A prayer: open its page
- Adjust times, and Tonight (the voluntary prayers of the night)
- **All prayers** (`/guides`): every prayer in one list, with a search by name, other spellings (zuhr, taraweeh) and plain words (funeral, chair)

**Rules and states**

- Adjusted times show how many minutes were added

**Data:** adhan, adjustments  
**Leads to:** One prayer, Adjust times, Voluntary prayers, Words of the prayer

#### One prayer, Step by step, Words of the prayer

When it is prayed, how many rakahs, how, and what is said.

**Rules and states**

- The moves are written once, and a form puts them in order for each prayer
- Every prayer has a walk. The pages without one are wudu, when something goes wrong, and when prayer waits. Outside the five and Jumuah, a page starts with "What is different", and their own steps carry "Only in this prayer"
- A step inside a rakah says which one: "Rakah 1 of 2". Witr shows the last rakah only, and says so
- Praying when ill, and forgetting in prayer, are walks too. The figure sits, bends and lies; how to lie is left open
- The last button is "Dhikr after it" for the obligatory prayers, and "Done" for the rest
- Each line has a numbered source that is in `content/prayers.md`; a test checks it
- Where the schools differ, the page says on what, and never which school holds which view
- Every page warns that the app can be wrong and to ask an alem
- "Learn to pray from a scholar or a teacher" stands on every prayer and on the first step, and a short line on every other step. It cannot be switched off
- A step has a plain moving figure without a face. It plays once and stops; "Play again" repeats it. With Reduce Motion the postures stand beside each other
- Sitting has three pictures: Body, Feet, Right hand. The words of the tashahhud follow the finger
- Where the ways differ and the person has not chosen, every way stands beside the others with its hadith
- **Your way of praying** (`/way`): raising the hands, how high, where they rest, sitting, the finger. Picked by picture, without the names of schools. It changes only the pictures, never the times
- Settings > Show poses turns the figures off

**Data:** `lib/data/prayers.dart`, `lib/data/prayer_forms.dart`, `lib/data/prayer_poses.dart`, `lib/data/prayer_way.dart`, `lib/data/dua_list.dart`  
**Leads to:** Counter, Report an error

#### Adjust times

Match the mosque to the minute.

**Shows**

- Minus and plus for each prayer, with the new time
- Method and Asr choice
- Jamaah time of the five prayers and Jumuah: not set, minutes after the adhan, or a fixed time

**Actions**

- Plus or minus: moves that prayer everywhere in the app
- Method: change it and see all times move
- Reset: back to the calculated times. The jamaah times stay
- A first jamaah time turns its reminder on

**Rules and states**

- Limit of 30 minutes either way
- Suhoor and iftar follow the adjusted Fajr and Maghrib
- A fixed jamaah time outside the time of its prayer says so, and no reminder comes that day

**Data:** Adjustments, method, school  
**Leads to:** Prayer times

#### Voluntary prayers

Show when each window is open, and how to pray it in three lines.

**Shows**

- A night bar from Isha to Fajr with the last third marked
- Tahajjud, Witr, Duha and the 12 rakahs

**Actions**

- Tap a prayer: open its short guide
- Remind me: a reminder at the start of the window

**Rules and states**

- A window that is open now is lit

**Data:** Prayer times, last third of the night  
**Leads to:** Amol

#### Fasting day

Everything a fasting person needs, on one screen. Used daily in Ramadan.

**Shows**

- Countdown to iftar or to the end of suhoor
- Progress of the fast
- Why today: which fasts are counted together
- The next fasts

**Actions**

- I kept this fast: marks it in Today and in This week
- Suhoor alarm: on or off, and how long before Fajr
- See the lock screen: the live countdown

**Rules and states**

- A note appears when Friday would be fasted alone (Bukhari 1985)
- Both Eids are blocked

**Data:** Prayer times, Hijri date, amol rules  
**Leads to:** Live Activity, Suhoor alarm, Day

#### Pause

For periods, illness, travel, or a hard week. No guilt.

**Shows**

- What stops and what stays
- How long

**Actions**

- Choose a reason: it stays on the phone and can be left blank
- Start pause: fasting and prayer amols step back, zikr and dua stay
- End pause: from Today, one tap

**Rules and states**

- Nothing is counted as missed

**Data:** Pause state, on the phone only  
**Leads to:** Today

#### Moon tonight

Show where the moon is, and when to look for the next crescent.

**Shows**

- The real sky from the chosen city
- Rise, highest point and set
- The next crescent: day, time, direction, difficulty

**Actions**

- Drag the time: moon and stars move
- Play: watch the whole night

**Rules and states**

- The app never declares a month. It says when the moon could be seen

**Data:** Astronomy Engine, star positions  
**Leads to:** Calendar

### 3. Calendar

Plan ahead. Know what is coming before it comes.

#### Calendar

See the lunar month at a glance, each day with its real moon.

**Shows**

- Under the month name, its English dates. In Sha’ban, when Ramadan starts, and in Ramadan, the first fast
- A circle of moons, one for each day of the month, with tonight's in the middle. White Days ringed in gold, fasts and Fridays marked
- Under it, the chosen week as seven arches, which are easier to tap
- The chosen day below, with source, and its dated amols with every reference

**Actions**

- Tap a day: its amols appear
- Open the day: full plan
- Month or List: switch the view
- All amols: browse everything
- Remind me: the evening before

**Rules and states**

- From Maghrib the next Hijri day is today, and the middle of the circle names the evening it began in. Coming up counts plain days
- Months follow Umm al-Qura, a day later in Bangladesh, with a one-day correction in Settings

**Data:** Hijri calendar, moon phase, amol dates  
**Leads to:** Day, All amols, Moon tonight

#### Day

One plan for one day, in order of time.

**Shows**

- When suhoor ends and when iftar is, or that there is no fasting
- A timeline from the evening before to Maghrib
- Overlapping amols merged: one fast can count for two

**Actions**

- Tap a line: open that amol
- Remind me of this day: sets the evening and suhoor reminders
- Arrows: previous or next day

**Rules and states**

- An ordinary day says so: keep your amols

**Data:** Prayer times, amol rules  
**Leads to:** Amol, Calendar

#### Amol

One deed, fully explained and fully sourced.

**Shows**

- What to do, when, and why
- What to say: the words that belong to it, at most four, with how often, meaning, source and grades (`lib/data/amol_duas.dart`). When the hadith names no fixed words, the page says so. The counted sets show theirs in the counter
- Each reference with its strength
- What each grader said, and the warning to ask an alem
- The view of your school, or its review status
- A dated amol: when it comes next. No button to add it
- The last four weeks as stars, with one kind line. An amol that is not on the list shows them only when something was marked

**Actions**

- Add to my amols, or take out, with Undo
- Tap a star: correct a past day
- Remind me
- Compare all four schools
- Share
- Report an error

**Rules and states**

- An amol of your own shows its name, days, note, stars, reminder and Edit. It has no sources, school, share or report
- Nothing marked: a gentle line, never a zero
- Graders differ: said plainly, never hidden

**Data:** Amol list with references  
**Leads to:** Four schools, Share card, Report an error, My amols

#### Four schools

Show honest differences side by side, without picking a winner.

**Shows**

- Your school first, then the other three
- Who reviewed each line

**Actions**

- Switch topic
- For Asr: drag the shadow to see why the times differ

**Rules and states**

- Not signed: the card shows no ruling and says to ask an alem

**Data:** Reviewed rulings only  
**Leads to:** Sources and reviewers

#### All amols

Find any amol and add it.

**Shows**

- 102 amols from the review document and the four zikr sets, by kind, offline
- Search by English or Bangla name or by reference. Filters: daily, weekly, monthly, yearly, on occasion
- An amol of a weekday or date says "Shows by itself" and has no plus. Only daily amols, the weekly fast and own amols have one
- Each with its time and strength

**Actions**

- Type to search
- Plus: add to my amols, or take out with Undo
- Write your own
- Opened from Swap: a tap takes the place of the old amol. Going back changes nothing
- Tap: open the amol

**Rules and states**

- No result: offers to clear the search

**Data:** Amol list  
**Leads to:** Amol, My amols

### 4. Dua and zikr

Read a dua. Say zikr, count it, finish it.

#### Duas

The right dua for this moment, and all others by group.

**Shows**

- Prayer duas: the words of the prayer pages, in two groups, also found by the search
- Arabic to read is centred, in the size chosen in Settings (26, 30, 34, 38, 42), and never made smaller to fit
- Words of the Quran show the number after each ayah. The three Quls show each surah's name and a small Bismillah; al-Fatiha's Bismillah is its first ayah
- Lists show the first two lines of Arabic, at 70% of the chosen size
- For this hour, only when something fits: waking, iftar on a fasting day, the crescent, the last ten nights, waking at night
- Dua of the day, saved duas, and 19 groups. Search in English
- One dua: the Arabic, meaning, when, source and grades

**Actions**

- Save, Share, Report an error

**Rules and states**

- Nothing is counted or completed here
- No transliteration yet. It waits for the reviewer

**Data:** `lib/data/dua_list.dart`, saved duas  
**Leads to:** Zikr sets, Report an error

#### Zikr sets

Open the right words for this hour.

**Shows**

- The set for now, on top
- After prayer, morning, evening, sleep
- Progress as a moon that fills

**Actions**

- Tap a set: continue where it stopped
- Free counter: any phrase

**Rules and states**

- Morning opens at Fajr, evening at Asr, sleep after Isha
- Every set can be opened at any time

**Data:** Zikr sets, time of day  
**Leads to:** Counter, Free counter

#### Counter

One dua at a time, to read and learn, with a small button that counts. (Changed on 1 January 2027, at the owner's wish; the design picture still shows the large moon.)

**Shows**

- The words take most of the screen and scroll. The Arabic is set from the right; under it, from the left, how it sounds and what it means
- Words of the Quran go ayah by ayah, each with its own sound and meaning (`lib/data/ayah_meanings.dart`). A dua of a hadith stays whole
- The source, and the note on the Bangla letters, once at the end
- What is left, with "Previous" beside it after the first dua, and under it one row: Undo one, the round button with the count and a ring that fills, Next

**Actions**

- Tap the round button: count one
- Undo one
- Next dua: moves on, also before the count is full
- Previous dua: goes back. Every dua keeps its own count

**Rules and states**

- Reaching the target moves on by itself
- After a count the words go back to the top
- Text size follows Settings
- Leaving keeps the count

**Data:** Zikr sets, counts  
**Leads to:** Set complete, Zikr sets

#### Set complete

A quiet finish. No points, no confetti.

**Shows**

- A full moon and one line

**Actions**

- Back to Today: the amol is already marked

**Rules and states**

- Also shows the next set and when it opens

**Data:** Counts  
**Leads to:** Today

#### Free counter

A string of 33 beads for any phrase.

**Shows**

- The beads turn with each tap
- Phrase and target

**Actions**

- Tap: count one
- Choose a phrase
- Target 33, 100 or open
- Reset

**Rules and states**

- The total for today is kept

**Data:** Counts  
**Leads to:** Zikr sets

### 5. You

What stayed regular, and every setting.

#### This week

Show what stayed regular. Never a broken streak.

**Shows**

- Seven days by your amols, as stars
- One kind sentence in words
- Language: Phone, English, বাংলা
- Doors to the rest of You

**Actions**

- Tap a star: correct a past day
- My amols, Reminders, Pause, Settings, Sources
- Rate the app: opens the store. Hidden while there is no store page

**Rules and states**

- The phone's rating box is asked for once, on opening You, after the app was used on 10 different days. Never in a pause, never anywhere else
- A quiet week shows no red and no zero
- Paused days are left blank, not missed
- The sentence counts from the first day an amol was marked

**Data:** Completed amols  
**Leads to:** My amols, Reminder centre, Pause, Settings, Sources and reviewers

#### My amols

A list that is yours to change, any time.

**Shows**

- Your amols, in order
- Retired amols

**Actions**

- Move up or down: change the order in Today
- Swap: choose another. The old one keeps its place until then
- Retire: it leaves with its history kept, with Undo
- Put a retired amol back
- Add an amol, or write your own
- Edit: an amol of your own

**Rules and states**

- No limit. The screen says that one is enough

**Data:** Your amols  
**Leads to:** All amols, Amol, Write your own

#### Write your own

An amol in your own words. The same screen edits it.

**Shows**

- Name, days of the week, a note, a reminder
- That it is yours: the app gives it no source and no reward

**Actions**

- Pick every day, or some days
- Remind me: 20 minutes after a prayer, or at a time
- Save
- Delete: asks first

**Rules and states**

- Save waits for a name
- The note is never shown in a notification
- Own reminders rest in a pause
- Phone permission off: the screen says the reminder will not come
- Deleting stops the reminder and erases the name and the note

**Data:** Own amols, reminder settings  
**Leads to:** My amols

#### Reminder centre

Every reminder in one list. Nothing hidden.

**Shows**

- Prayers, before a prayer, before the jamaah, dhikr, the evening before, suhoor
- The next reminder and its time
- Reminders of your own amols, under "Yours"

**Actions**

- Switch each on or off
- Choose how many minutes before, once for prayers and once for the jamaah
- Send a test: a banner drops down

**Rules and states**

- Phone permission off: a line at the top explains how to turn it on
- iPhone keeps 64 scheduled reminders, so the app plans 60 there and 300 on Android, and refreshes them at each opening. A full list ends with a reminder to open the app
- An early and a jamaah reminder of one prayer within ten minutes of each other come as one

**Data:** Reminder settings  
**Leads to:** Reminder, Fasting day

#### Settings

One page. No menus inside menus.

**Shows**

- Look, Arabic size, city, method, school
- Today's Hijri date, a one-day correction, and a friendly line on why to check it now and then

**Actions**

- Look: Auto, Day or Night. Auto follows sunrise and Maghrib
- Arabic size: see it change
- Hijri date, − or +: the calendar and the special days move by a day

**Rules and states**

- Worship is never locked behind a payment

**Data:** All settings, on the phone  
**Leads to:** Adjust times, Location, Sources and reviewers, Pro

#### Sources and reviewers

Let anyone check the work.

**Shows**

- The warning that the app can be wrong, and to ask an alem
- How an amol is approved
- Data and licences

**Actions**

- Report an error

**Rules and states**

- No reviewer is named or implied

**Data:** Review log  
**Leads to:** Report an error

#### Report an error

Make correcting the app easy.

**Shows**

- The item, already attached
- What is wrong, in one tap

**Actions**

- Choose the type, add a note, send

**Rules and states**

- Sent: thanks, and what happens next

**Data:** Error report  
**Leads to:** Amol

### 6. Outside the app

Where most days are spent. The app speaks here first.

#### Home widget

What fits now, the next prayer and three amols of today, without opening the app.

**Shows**

- Small: the "now" line, countdown and (Android) moon
- Wide: next prayer, the "now" line with its dua or dhikr, and up to three amols of today, the ones still open first

**Actions**

- Tap: open Today
- Tap a star in the wide widget: mark it done (Android only; on iPhone the stars only show, and a tap opens the app)

**Rules and states**

- Colours follow day and night
- The words change by themselves for two days after the app was last open

**Data:** Shared data from the app  
**Leads to:** Today

#### Lock Screen widget

The countdown in one glance.

**Shows**

- A small ring with the time left

**Actions**

- Tap: open Today

**Rules and states**

- One colour only: the phone decides it

**Data:** Shared data from the app  
**Leads to:** Today

#### Live Activity

Iftar or suhoor, counting down on the lock screen.

**Shows**

- Time left, end time and progress

**Actions**

- Tap: open Fasting day

**Rules and states**

- Starts 90 minutes before iftar, and before the end of suhoor
- Ends by itself

**Data:** Prayer times  
**Leads to:** Fasting day

#### Reminder

The evening before, while there is still time to prepare.

**Shows**

- What tomorrow is, and when suhoor ends

**Actions**

- Tap: open the plan for tomorrow
- Set alarm: right from the reminder

**Rules and states**

- One reminder for the whole day, not one for each amol

**Data:** Amol rules, reminder settings  
**Leads to:** Day, Suhoor alarm

#### Suhoor alarm

A real alarm that rings on silent.

**Shows**

- The time, minutes left until Fajr

**Actions**

- I am up: the alarm stops and the suhoor countdown opens
- Snooze 9 minutes

**Rules and states**

- iOS 26 and later use a system alarm. Older phones get a loud reminder

**Data:** Fajr time, alarm lead  
**Leads to:** Fasting day

#### Share card

Invite family without preaching.

**Shows**

- A card with the moon of that day and one line

**Actions**

- Choose one of three looks
- Share: opens the phone's share sheet

**Rules and states**

- The source is on the card. No app advert across it

**Data:** Amol, moon phase  
**Leads to:** Amol

### 7. After Ramadan

Version 1.5. Adds Quran as a fifth tab, in the middle.

#### Quran

Continue where you stopped.

**Shows**

- Continue reading, today's hifz
- Surah list with search

**Actions**

- Tap a surah: open the Reader
- Hifz: open today's portions

**Rules and states**

- Becomes the middle tab

**Data:** Quran text, bookmarks  
**Leads to:** Reader, Hifz today, Hifz setup

#### Reader

Read with calm. Controls appear when needed.

**Shows**

- Arabic with a translation below
- Bookmark and play

**Actions**

- Play: verses light up in turn
- Translation: show or hide
- Tap a verse: bookmark it

**Rules and states**

- Reciter audio downloads by surah

**Data:** Quran text, translation, audio  
**Leads to:** Quran, Hifz today

#### Hifz setup

A plan that ends on a date you can believe.

**Shows**

- Surah, verses a day, days a week
- The finish date, live

**Actions**

- Change any value: the date moves
- Start: go to Hifz today

**Rules and states**

- A gentle warning above 10 verses a day

**Data:** Hifz plan  
**Leads to:** Hifz today

#### Hifz today

New, recent and old portions. In that order of weight.

**Shows**

- Three portions for today
- Practice: words hidden until you ask

**Actions**

- Reveal: show the next word
- Again, Shaky, Easy: decides when it returns

**Rules and states**

- A missed day moves the plan. It never doubles it

**Data:** Hifz plan, review history  
**Leads to:** Hifz map, Hifz setup

#### Hifz map

See weak and strong pages.

**Shows**

- Pages of a juz, darker when stronger

**Actions**

- Tap a page: its last review and a button to revise it

**Rules and states**

- A page fades slowly when it is not revised

**Data:** Review history  
**Leads to:** Hifz today

#### Pro

Pay for tools, never for worship.

**Shows**

- Hifz plan, backup, family
- What stays free for good

**Actions**

- Monthly or yearly
- Not now: closes, and does not return for 30 days

**Rules and states**

- Price is still open

**Data:** Store purchase  
**Leads to:** Settings

## 4. Motion

| Moment | Motion | Time |
|---|---|---|
| Open a screen | Slides in from the right, as on an iPhone, on both platforms. The page below fades. The sky stays still | 480 ms |
| Go back | The same, reversed. The page can also be drawn back from the left edge | 420 ms |
| Change tab | Fade | 220 ms |
| Two-way switches | The gold thumb slides to the choice, with a light tick | 320 ms |
| Lists | Rows rise one after another | 45 ms apart |
| Day to night | The sky cross-fades, the sun travels the ring and becomes the moon | 1.5 s |
| Complete an amol | The star fills and settles | 400 ms |
| Count a zikr | The moon grows, one soft ring spreads | 250 ms |
| Set complete | Lattice draws itself around a full moon | 2.4 s |
| Sheets and banners | Rise from the edge they belong to | 420 ms |

With Reduce Motion on, all of this becomes a plain fade or no motion. Vibration: light on each count, stronger at 33 and at the end.

## 5. Build order

1. **Core:** prayer times, Hijri date, Today, Prayer times, Adjust times, first-open steps.
2. **The habit:** your amols, reminders, suhoor alarm, Fasting day, Zikr sets and Counter.
3. **The difference:** Calendar, Day, Amol, All amols, Moon tonight.
4. **Trust:** Sources, Report an error, Four schools with reviewed content.
5. **Outside the app:** widgets, Live Activity, share card.
6. **After Ramadan:** Quran, Reader, hifz, Pro.

## 6. Still open

- Reviewers: who signs off for each school, and which two schools launch first.
- App name.
- Pro price.
- Reciter audio and translation licences.
- Morning wording of the opening dua (Muslim 2723) needs a reviewer.
