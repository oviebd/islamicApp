# Sunnah app: screens and functionality

Working plan for the design and the build. Theme: Layl, night and day. Date: 26 December 2026.

**28 screens at launch, 6 surfaces outside the app, 6 screens after Ramadan.**

## 1. How the app is put together

- Four tabs at launch: **Today, Calendar, Zikr, You**. Quran joins as the middle tab in version 1.5.
- A tab keeps its place. Other screens slide in over a sky that never moves, and go back the same way.
- Everything works without an account and without internet. Prayer times, Hijri dates and the moon are calculated on the phone.

### Main flows

```text
First open   Welcome > Location > Prayer time check > School > Pick your three > Reminders > Today
Daily        Today > star an amol          Today > Zikr set > Counter > Set complete > Today
Plan ahead   Reminder (evening before) > Day > Set alarm > Suhoor alarm > Fasting day
Learn        Calendar > Day > Amol > Four schools > Sources
Fix times    Today > Prayer times > Adjust times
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
| Three at most | The app never offers a fourth daily amol |
| No streaks | No broken chains, no red, no points |
| Sources always visible | Every amol shows its references and their strength |
| No unreviewed rulings | Until a scholar signs off, the school card says it is waiting |
| Worship is free | Pro covers hifz plans, backup and family only |

### Reminders

| Reminder | When | Default |
|---|---|---|
| The evening before a special day | 30 minutes after Maghrib | On |
| Suhoor alarm | 45 minutes before Fajr, can be changed | Off until set |
| Prayer times | At each prayer, one switch each | On |
| Morning and evening adhkar | 20 minutes after Fajr and after Asr | On |
| Sleep adhkar | Bedtime chosen by the person | Off |
| Friday, the last hour | 60 minutes before Maghrib | On |

### What the app remembers

City, method, school, minute adjustments, your three, what was completed each day, zikr counts, reminders, pause, look, Arabic size, Hijri correction, bookmarks and hifz history. All on the phone. Backup is optional and part of Pro.

## 3. Screens

### 1. First open

Runs once. Six steps, no account, under a minute.

#### Welcome

Say what the app does in one breath, then get out of the way.

**Shows**

- A rising moon and one sentence
- One button, no sign-up

**Actions**

- Begin: go to Location

**Rules and states**

- Shown only on first open

**Data:** None  
**Leads to:** Location

#### Location

Everything that follows depends on where the person is.

**Shows**

- Use my location
- A searchable city list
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
- Continue: go to Pick your three

**Rules and states**

- Not sure is a full answer: earlier Asr, and all four views shown equally

**Data:** School setting  
**Leads to:** Pick your three

#### Pick your three

Start small. The most beloved deeds are the regular ones (Bukhari 6464).

**Shows**

- Six good amols to begin with
- A counter: how many of three are chosen

**Actions**

- Tap to choose or drop
- A fourth tap is refused kindly: swap one first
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
- Three switches: the evening before, prayer times, adhkar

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

Answer three questions in two seconds: what is next, what are my three, what must I prepare.

**Shows**

- Hijri and Gregorian date. The Hijri day turns at Maghrib
- The day ring: sun by day, moon by night, prayers as points
- Countdown to the next event, worded by context: iftar, suhoor, or a prayer
- Your three, with a star to complete each
- Tomorrow, with one action

**Actions**

- Tap the star: mark an amol done
- Tap the name: open the amol or its zikr set
- Tap the countdown: Prayer times
- Tap the moon: Moon tonight
- Set alarm: the suhoor alarm is set
- Sun or moon button: change the look

**Rules and states**

- Fasting day: says Iftar in or Suhoor ends in
- Paused: fasting is hidden, zikr stays
- The day resets at Fajr, so witr still counts at night

**Data:** Prayer times, Hijri date, your three  
**Leads to:** Prayer times, Moon tonight, Amol, Zikr sets, Day, Reminder centre

#### Prayer times

The full day and the full month, with a bell for each prayer.

**Shows**

- Five prayers and sunrise, with the current one lit
- Times when voluntary prayer is not prayed (Muslim 831)
- Month: 30 days in a table

**Actions**

- Bell: turn that prayer's reminder on or off
- Day or Month: switch the view
- Adjust: go to Adjust times
- Voluntary prayers: open that screen

**Rules and states**

- Adjusted times show how many minutes were added

**Data:** adhan, adjustments  
**Leads to:** Adjust times, Voluntary prayers, Fasting day

#### Adjust times

Match the mosque to the minute.

**Shows**

- Minus and plus for each prayer, with the new time
- Method and Asr choice
- Jamaah time, if the person wants it

**Actions**

- Plus or minus: moves that prayer everywhere in the app
- Method: change it and see all times move
- Reset: back to the calculated times

**Rules and states**

- Limit of 30 minutes either way
- Suhoor and iftar follow the adjusted Fajr and Maghrib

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

- 30 moons. White Days ringed in gold, fasts and Fridays marked
- The chosen day below, with source

**Actions**

- Tap a day: its amols appear
- Open the day: full plan
- Month or List: switch the view
- All amols: browse everything
- Remind me: the evening before

**Rules and states**

- Month start follows the calendar chosen in Settings, with a one-day correction

**Data:** Hijri calendar, moon phase, amol dates  
**Leads to:** Day, All amols, Moon tonight

#### Day

One plan for one day, in order of time.

**Shows**

- A timeline from the evening before to Maghrib
- Overlapping amols merged: one fast can count for two

**Actions**

- Tap a line: open that amol
- Remind me of this day: sets the evening and suhoor reminders
- Arrows: previous or next day

**Rules and states**

- An ordinary day says so: keep your three

**Data:** Prayer times, amol rules  
**Leads to:** Amol, Calendar

#### Amol

One deed, fully explained and fully sourced.

**Shows**

- What to do, when, and why
- Each reference with its strength
- The view of your school, or its review status

**Actions**

- Add to my three, or remove
- Remind me
- Compare all four schools
- Share
- Report an error

**Rules and states**

- Three already chosen: asks which one to swap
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

- Not reviewed yet: the card says so and shows no ruling

**Data:** Reviewed rulings only  
**Leads to:** Sources and reviewers

#### All amols

Find any amol and add it.

**Shows**

- Search and filters: daily, weekly, monthly, yearly
- Each with its time and strength

**Actions**

- Type to search
- Plus: add to my three
- Tap: open the amol

**Rules and states**

- No result: offers to clear the search

**Data:** Amol list  
**Leads to:** Amol, My amols

### 4. Zikr

Say it, count it, finish it.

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

One dua at a time. The moon fills as you count.

**Shows**

- Arabic, transliteration, meaning, source
- The count and what is left

**Actions**

- Tap anywhere on the moon: count one
- Undo one
- Next dua: moves on, also before the count is full

**Rules and states**

- Reaching the target moves on by itself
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

- Seven days by your three, as stars
- One kind sentence in words
- Doors to the rest of You

**Actions**

- Tap a star: correct a past day
- My amols, Reminders, Pause, Settings, Sources

**Rules and states**

- A quiet week shows no red and no zero
- Paused days are left blank, not missed

**Data:** Completed amols  
**Leads to:** My amols, Reminder centre, Pause, Settings, Sources and reviewers

#### My amols

Keep the list short and yours.

**Shows**

- Your one to three amols, in order

**Actions**

- Move up: change the order in Today
- Swap: choose another
- Retire: it leaves with its history kept
- Add: when there is room

**Rules and states**

- Four or more is not offered

**Data:** Your three  
**Leads to:** All amols, Amol

#### Reminder centre

Every reminder in one list. Nothing hidden.

**Shows**

- Prayers, adhkar, the evening before, suhoor
- The next reminder and its time

**Actions**

- Switch each on or off
- Send a test: a banner drops down

**Rules and states**

- Phone permission off: a line at the top explains how to turn it on
- iPhone keeps 64 scheduled reminders, so the app refreshes them each day

**Data:** Reminder settings  
**Leads to:** Reminder, Fasting day

#### Settings

One page. No menus inside menus.

**Shows**

- Look, Arabic size, city, method, school
- Hijri calendar and a one-day correction

**Actions**

- Look: Auto, Day or Night. Auto follows sunrise and Maghrib
- Arabic size: see it change
- Hijri correction: the calendar moves by a day

**Rules and states**

- Worship is never locked behind a payment

**Data:** All settings, on the phone  
**Leads to:** Adjust times, Location, Sources and reviewers, Pro

#### Sources and reviewers

Let anyone check the work.

**Shows**

- Four reviewer places, one for each school
- How an amol is approved
- Data and licences

**Actions**

- Report an error

**Rules and states**

- Empty reviewer places are shown as empty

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

Next prayer and today's three, without opening the app.

**Shows**

- Small: countdown and moon
- Wide: next prayer and your three

**Actions**

- Tap: open Today
- Tap a star in the wide widget: mark it done

**Rules and states**

- Colours follow day and night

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
| Open a screen | Content slides in 28 px and fades. The sky stays still | 380 ms |
| Go back | The same, reversed | 320 ms |
| Change tab | Fade with a small rise | 300 ms |
| Lists | Rows rise one after another | 45 ms apart |
| Day to night | The sky cross-fades, the sun travels the ring and becomes the moon | 1.5 s |
| Complete an amol | The star fills and settles | 400 ms |
| Count a zikr | The moon grows, one soft ring spreads | 250 ms |
| Set complete | Lattice draws itself around a full moon | 2.4 s |
| Sheets and banners | Rise from the edge they belong to | 420 ms |

With Reduce Motion on, all of this becomes a plain fade or no motion. Vibration: light on each count, stronger at 33 and at the end.

## 5. Build order

1. **Core:** prayer times, Hijri date, Today, Prayer times, Adjust times, first-open steps.
2. **The habit:** your three, reminders, suhoor alarm, Fasting day, Zikr sets and Counter.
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
