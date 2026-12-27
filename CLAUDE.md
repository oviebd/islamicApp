# Sunnah app

Flutter app for iPhone and Android: prayer times, small daily deeds ("amols"), chosen from the app's list or written by the person, adhkar counters, a Hijri calendar, and a reminder the evening before special days. Global audience, English first, no server, no account. Everything stays on the phone.

**Read `docs/handoff.md` before the first task.** It says what is built, what was never tested, and what comes next. `docs/README.md` lists the rest: the spec (`screens.md`), the flow (`ui-flow.md`) and the design (`design/`).

Before building or changing a screen, read its part of `docs/screens.md` and look at its picture in `docs/design/pictures/`.

## Commands

```bash
flutter pub get
dart format lib test integration_test test_driver
flutter analyze
flutter test                                   # also writes pictures to build/shots
flutter test test/screens_test.dart            # screens and flows only
flutter run
flutter run --dart-define=FIXED_NOW=2027-01-21T15:05:00Z   # holds the clock still
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/app_test.dart -d <device>      # full walk, pictures in build/device
```

Needs Flutter 3.50.4 / Dart 3.14.4 or newer.

## Structure

- `lib/data/`: plain Dart rules and repositories. No widgets. `DayView.at(now, settings, repo)` in `day_view.dart` holds the time rules; `day_plan.dart` says what a day is known for; `reminders.dart` plans notifications; `moon.dart` is the astronomy.
- `lib/features/<name>/`: a screen, with its bloc or cubit when it has one.
- `lib/core/`: theme (`theme/layl.dart`), shared widgets, clock, router.
- `lib/app.dart` wires repositories and blocs together. Everything that touches the phone comes in through its constructor, so tests can replace it.

## Rules for the code

- Use bloc. Screens read blocs or cubits; phone plugins are only reached through the repositories in `lib/data/`.
- Import `package:material_ui/material_ui.dart`, not `package:flutter/material.dart`.
- Never call `DateTime.now()` in features or rules. Use `AppClock` or the `now` you are given.
- Colours come from `Layl.of(context)`, text styles from `T.body`, `T.display` and `T.arabic`. Every screen must work in day and night, and at 320 px width with large text.
- Respect `MediaQuery.disableAnimationsOf(context)`.
- A new screen gets a line in the picture table and a flow in `test/screens_test.dart`. Look at the pictures before calling it done.

## Rules of the product (do not break)

- The Hijri day turns at Maghrib. The to-do day turns at Fajr.
- Auto look: day from sunrise to Maghrib, night otherwise.
- No limit on amols, and the list can be changed any time. The app says one is enough and never pushes for more. No streaks, no red, no points, no guilt.
- An amol with Hijri dates (`Amol.dates`) shows by itself in the calendar and on Today, and is never picked. `amolsOn(hijri)` lists a day.
- The amols are in `lib/data/amol_list.dart`, word for word from the review document, and must equal `test/fixtures/amols.json`; a test checks it. None is reviewed yet, and each page says so. The document asks not to release a row before a scholar approves it. The questions about the schools in it are unverified and stay out of the app.
- Own amols carry no source, reward or school ruling, and are always marked "Yours". Look up any id with `Settings.amol(id)`; `amolById` knows only the app's own list.
- One fast with several reasons is shown once.
- No fasting on either Eid or on 11 to 13 Dhul Hijjah. Ramadan is a fast for everyone.
- **Never invent or guess religious content.** Every amol needs a numbered source. Nothing about a school's ruling is shown until a named scholar has signed it; until then the app says it is waiting for a reviewer.
- **Never retype or "fix" Arabic.** `lib/data/zikr.dart` must equal `test/fixtures/zikr.json` letter by letter; a test checks it.
- Worship features stay free.

## Working with the owner (Habibur)

- He writes short messages, often by voice, so read for the meaning. Replies so far were in casual Bangla with English technical terms. He wants honest, critical feedback.
- Commit or push only when he asks. Keep the work in one branch.
- GitHub Actions: no iPhone runs, and Android emulator runs only rarely. He needs that capacity for his web apps.
- The repository is **public**. `docs/private/` is ignored by git; keep it that way. Never commit keys or signing files.
