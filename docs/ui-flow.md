# UI flow

Screens and routes as they are in `lib/core/router.dart`. What each screen does is in `screens.md`.

## Map

```mermaid
flowchart TD
  subgraph First open
    welcome["/welcome"] --> location["/location"] --> check["/times-check"] --> school["/school"] --> pick["/pick"] --> rem["/reminders"]
  end
  rem --> today

  subgraph Tabs
    today["/today"]
    prayers["/prayers"]
    dua["/dua"] <--> zikr["/zikr"]
    calendar["/calendar"]
    you["/you"]
  end

  today -->|bell| centre["/centre"]
  today -->|ring| prayers
  today -->|moon| moon["/moon"]
  today -->|a fast| fasting["/fasting"]
  today -->|a prayer| voluntary["/voluntary?open=id"]
  today -->|a zikr set| count["/count/:slot"]
  today -->|another deed| amol["/amol/:id"]
  today -->|Change| mine["/my-amols"]
  today -->|plus| all
  today -->|tomorrow| day["/day/:date"]

  prayers --> adjust["/adjust"]
  prayers --> voluntary
  prayers --> guides["/guides/:group"] --> prayer
  prayers --> every["/guides, with search"] --> prayer
  prayers --> prayer["/prayer/:id"] --> how["/how/:id"] -->|obligatory prayers| count
  how --> way["/way"]
  prayer --> way
  prayers --> words["/words"]
  prayer --> words
  prayer --> report["/report?amol=, ?dua= or ?prayer="]

  dua --> group["/duas/:id"] --> one["/dua/:id"] --> report
  dua --> one
  voluntary --> amol
  fasting --> day

  calendar --> day
  calendar -->|an amol of the day| amol
  calendar --> moon
  calendar -->|search| all["/all"]
  day --> amol
  day --> count
  all --> amol
  mine --> amol
  mine -->|Swap| all
  mine -->|Write your own| own["/own/new, /own/:id"]
  all -->|Write your own| own
  amol -->|Edit, own amols| own

  amol --> schools["/schools?amol=id"]
  amol --> share["/share/:id"]
  amol --> report
  amol --> count
  schools --> sources["/sources"]
  sources --> report

  zikr --> count
  zikr --> free["/free"]
  count -->|last dua| said["/said/:slot"]
  said --> today
  said --> zikr

  you --> mine
  you --> centre
  you --> pause["/pause"]
  you --> settings["/settings"]
  you --> sources
  pause --> today
  settings --> location
  settings --> adjust
  settings --> school
```

## Main journeys

| Journey | Steps |
|---|---|
| First open | Welcome, Location, Prayer time check, School, Pick your amols, Reminders, Today |
| Daily | Today, tap a star. Or Today, a zikr set, Counter, Set complete, Today |
| Plan ahead | The reminder of the evening before, Fasting day, suhoor alarm |
| Learn | Calendar, Day, Amol, Four schools, Sources |
| Fix times | Today, Prayer times, Adjust times |
| Rest | You, Pause, Today (paused). One tap on Today ends it |

## How moving works

- `ShellRoute` keeps one sky behind everything (`lib/features/shell/shell.dart`). Screens are see-through and slide over it: the iPhone push with back swipe, on both platforms. A covered screen is taken off the stage in `_page()`.
- The five tabs replace each other. Dua and Zikr are two halves of one tab. Everything else is pushed, so Back returns to where the person was.
- Welcome, Counter, Set complete and Free counter use a deeper sky and nothing else around them.
- `:slot` is the name a zikr set is counted under: `morning`, `evening`, `sleep`, or `after-asr` for the set after one prayer. Get it from `DayView.slotOf(id)`.
- A tapped reminder goes to Today first, then opens its screen, so Back leads to Today.
- Swap opens `/all?swap=<id>`. Nothing changes until another amol is tapped, and Back leaves the list as it was. `/own/new?swap=<id>` does the same with a new amol.
- Dated amols are opened from the calendar, the day, Today or All amols. Their page leads to their next day.
- Taking an amol out offers Undo (`lib/features/amol/add_amol.dart`).

## Not built yet

- Alarm screen: rings, then "I am up" leads to Fasting day, or snoozes nine minutes. Android has this as a notification; there is no screen.
- iPhone widgets, Lock Screen widgets and Live Activity open Today or Fasting day.
- Quran becomes a tab, and You moves to a button on Today: Quran, Reader, Hifz setup, Hifz today, Hifz map, and Pro.
