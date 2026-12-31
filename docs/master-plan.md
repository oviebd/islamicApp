# Sunnah app: master plan to build and test

Repository: `oviebd/islamicApp`. Flutter, iOS and Android, bloc.
Design source: the "Sunnah app: design" canvas (40 screens, day and night) and `Sunnah-app-screens.md`.

## 1. Can it be done here?

| Job | Where it runs | State today |
|---|---|---|
| Write the app, blocs, tests | This cloud | Ready |
| Read the repository | This cloud | Works. It holds a README and a licence only |
| Push to the repository | GitHub | **Blocked.** The Claude GitHub App is not installed on it |
| Run Flutter in this cloud | This cloud | **Blocked.** Google's download servers are not allowed here |
| Android build and emulator | GitHub's Linux machines | Possible after push works |
| iOS build and simulator | GitHub's Mac machines | Possible after push works. There is no Mac in this cloud |
| Real phone: alarm sound, background reminders, lock screen | Your phone | Only you can check this |
| App Store and Play Store upload | Your accounts | Needs your developer accounts and signing keys |

## 2. How the automatic loop works

```text
1  I write one feature and its tests on a branch
2  Push > GitHub starts by itself
3  Checks: format, analyse, unit tests, bloc tests, prayer-time tests
4  Pictures: every screen drawn at 390 x 844, day and night, compared with the design
5  Android emulator and iPhone simulator open the app, walk the main flows, take screenshots
6  Screenshots are saved to a separate branch, so I can read them and send them to you
7  Red: I read the log, fix, and push again.  Green: pull request, ready for you
```

Nothing reaches `main` until you merge the pull request. It can be done from the GitHub app on a phone.

## 3. What you see on your phone

- **This chat:** screenshots from Android and iPhone at the end of each phase, and what is done, failing or waiting.
- **Pull request:** the same pictures beside the design, and the test result.
- **Install:** an Android APK from each phase. An iPhone build needs TestFlight, so an Apple Developer account.

## 4. App structure

```text
lib/
  core/        theme (day, night), sky, moon, text styles, shared widgets, router
  data/        prayer times, hijri dates, moon, amols, zikr texts, storage, reminders
  features/    onboarding, today, prayers, fasting, moon, calendar, amol, zikr, week, settings, quran, hifz
assets/        amols.json, zikr.json, quran text, fonts, moon picture
ios/           Swift: widgets, Live Activity, suhoor alarm
android/       Kotlin: widgets, countdown notification, exact alarm
test/          unit, bloc, pictures        integration_test/   full flows
```

Rules: a screen never calculates. It reads a bloc. A bloc never talks to a plugin directly. It uses a repository, so everything can be tested without a phone.

| Bloc | Looks after |
|---|---|
| SettingsBloc | City, method, school, minute adjustments, look, Arabic size, Hijri correction |
| ClockCubit | The current minute, the next event, day or night |
| PrayerTimesBloc | Day, month, forbidden times |
| TodayBloc | Your three, completed amols, pause |
| CalendarBloc | Lunar month, day plan, merged fasts |
| AmolBloc | Search, filters, add, swap, retire |
| ZikrBloc | Sets, counts, progress |
| ReminderBloc | All reminders, suhoor alarm, daily refresh |
| MoonCubit | Moon, stars, next crescent |
| OnboardingBloc | First open |
| QuranBloc, HifzBloc | Later phase |

Main packages: `flutter_bloc`, `go_router`, a local database, `adhan` for prayer times, local notifications, home widgets. Exact versions are chosen and locked in phase 0, on the current stable Flutter.

## 5. How "pixel perfect" is checked

1. Colours, sizes, radii and spacing are copied from the design source as numbers, not read from a picture.
2. Letters and numbers use the phone's own font: San Francisco on iPhone, Roboto on Android. Only Amiri, for Arabic, is packed in the app.
3. A reference picture of every screen is exported from the design, day and night.
4. Each Flutter screen is drawn at the same size and compared. Differences are marked and fixed.
5. Small phone, large phone and large text are checked too. There the layout must hold, not match by pixel.

Text edges are drawn a little differently by Flutter and by a browser, so the target is the same position, size and colour, not identical text pixels.

## 6. Phases

Each phase is one pull request with screenshots.

| Phase | Builds | Done when |
|---|---|---|
| 0. Base | Project for both platforms, automatic checks, theme, fonts, sky, moon, navigation, reference pictures | Both apps open on emulator and simulator |
| 1. Core | First open (6), Today, Prayer times, Adjust times | Times equal the reference tables for 6 cities and 6 methods |
| 2. Habit | Zikr sets, Counter, Complete, Free counter, Fasting day, Pause, Voluntary, reminders | Counts survive a restart. Reminders are scheduled at the right minute |
| 3. Difference | Calendar, Day, Amol, All amols, Four schools, Moon tonight | One fast with two reasons shows once. Moon phase and rise match the reference |
| 4. You | This week, My amols, Reminder centre, Settings, Sources, Report | Every setting changes every screen it should |
| 5. Outside the app | Widgets, lock screen countdown, suhoor alarm, share card | Built and opened on both platforms, then checked on your phone |
| 6. Ready for stores | Speed, accessibility, small screens, icons, privacy text, store pictures | Full flow passes three times in a row on both platforms |
| 7. After Ramadan | Quran, Reader, hifz, Pro | Own release |

## 7. Tests

| Test | Covers |
|---|---|
| Unit | Prayer times, Hijri day turning at Maghrib, fasting rules, both Eids, Friday alone, last third of the night, daylight saving changes |
| Bloc | Every action in `Sunnah-app-screens.md` |
| Pictures | 40 screens, day and night |
| Full flows | First open, daily, plan ahead, zikr, fix times, pause |
| Data | Every amol has a reference and a review status. Arabic equals the source dataset letter by letter |

## 8. What stays outside my reach

- Ringing on a silent iPhone, reminders after hours in the background, battery savers on Android phones: your real phone.
- Scholars' review. Until it is signed, the app shows "Waiting for a reviewer".
- Store accounts, signing keys and payments. Never paste keys in chat. They go into GitHub's secret settings.

## 9. Defaults I will use unless you say otherwise

- Package id `com.habiburrahmanovie.sunnahamol`, working name "Sunnah". Both can change until the first store upload.
- iOS 16.1 and later (needed for Live Activity). Android 8 and later.
- English first, ready for right-to-left languages.
- No server and no account in version 1.
- Work on branches. You merge.
