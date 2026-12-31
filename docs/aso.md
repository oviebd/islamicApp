# Store listing and ASO

Everything to paste into App Store Connect and Google Play Console for **Sunnah Amol : Prayer Time**, and what must be true before it goes live.
Written 28 December 2026 from the code in this repository and the store rules of that day.

Texts to paste are in grey boxes. The first line above each box gives the field and its limit. All were counted; count again after any change.

## 1. Before you submit

These can block the release or make the listing untrue. The texts below are ready; these are not.

| # | What is missing | Why it matters | Store |
|---|---|---|---|
| 1 | **A scholar's signature** on the prayer steps, amols and duas | The project's own rule. Apple also rejects misleading quotations of religious texts (1.1.5) | Both |
| 2 | **Privacy policy**, as a web page and as a link inside the app. Neither exists | Both stores ask for the web page. Apple also wants it inside the app (5.1.1). Draft in section 9 | Both |
| 3 | **Support page with a contact address** | Apple 1.5 asks for an easy way to contact you. "Report an error" only opens the share sheet, because it has no address | Both |
| 4 | **Android release signing.** The release build uses the debug key | Google Play does not accept it | Play |
| 5 | **`USE_EXACT_ALARM`** may be refused | Play allows it for alarm, timer and calendar apps, and asks for a declaration. A prayer app is not named. Text in section 8. Fallback: `SCHEDULE_EXACT_ALARM`, which the person must allow | Play |
| 6 | **Closed test, 12 testers, 14 days without a break** | Needed when the Play account is personal and was made after 13 November 2023 | Play |
| 7 | **iPad.** The project is built for iPad too, but every screen was designed for a phone in portrait | iPad pictures become mandatory, and review will open it on an iPad. Simplest for version 1: iPhone only | Apple |
| 8 | **Backup.** Android copies app data to the person's Google account unless `android:allowBackup` is off, and it is not set. iPhone backups include it too | So the listing never says "nothing leaves your phone". The welcome screen and settings do say it stays on the phone. Turn Android backup off, or soften those words | Both |
| 9 | **Privacy manifest** for the app and its widget. Both use `UserDefaults` with the App Group directly, and neither has a `PrivacyInfo.xcprivacy` | Apple asks for a declared reason for this API and can refuse the upload | Apple |
| 10 | **A test on real phones**: reminders on time, alarm, widget stars, location, Android release build | The handoff says none was tested. The listing promises all of them | Both |
| 11 | ~~Name under the icon was too long~~ Done on 31 December 2026: it is `Sunnah Amol` | The store title stays long | Both |

**Time is short.** Ramadan is expected around 8 February 2027 and is when people look for this app. If number 6 applies, start the closed test by about 10 January: 14 days, then roughly a week for Google.

## 2. Positioning

> Know the prayer now, and be ready for tomorrow.

Most prayer apps lead with adhan, Qibla and Quran, and many new ones also say "ad-free". Sunnah Amol should not lead with those. What sets it apart:

1. **The evening before.** It tells you about a White Day, a Monday fast or Ashura while there is still time to prepare.
2. **Small deeds with their sources.** Each of the app's amols shows its reference and how it was graded.
3. **No pressure.** No streaks, no points, and a pause for illness, travel or periods.
4. **A calendar of real moons.**

**For:** busy English-speaking Muslims in the UK, US, Canada and Australia first; Bangla speakers second; new Muslims third.

**Voice:** as in `wording.md`. Plain and gentle. Write "dhikr", explain "amol" at first use, never call the app "Sunnah", never push.

### Never say this

| Do not claim | Because |
|---|---|
| Adhan sound, Qibla, Quran reader | The app does not have them. Leave them out of the keywords as well |
| Lock Screen widget, Live Activity | Not built |
| "Alarm that rings on silent" on iPhone | iPhone gets a normal notification. Only Android has the alarm |
| Tap a star in the widget, on iPhone | Android only |
| "Verified", "authentic", "approved by scholars" | Not until a named scholar has signed, and then only for what was signed |
| Rulings of the four schools | None is shown yet. The school only sets the Asr time |
| "Accurate" or "exact" times, "best", "#1" | Cannot be proved, or not allowed by the stores |
| A reward from Allah for using the app | Religious claim without a source |

## 3. Keywords

There are no search volumes here: no keyword tool was connected. The order is a judgement of how well a word fits and how crowded it looks. Check it in Apple Ads and Play Console before launch.

| Group | Words | Where |
|---|---|---|
| Main, crowded | prayer times, salah, namaz | Titles |
| Strong fit | dua, dhikr, azkar, tasbih, Hijri calendar, Islamic calendar | Subtitle, short description, keywords |
| **Best chance** | sunnah fasting, White Days, Monday and Thursday fast, tahajjud, last third of the night, moon phase | Description, keywords, pictures |
| Season | Ramadan, suhoor, sehri, iftar, tarawih, Laylat al-Qadr, Ashura, Arafah | Promotional text, events, keywords |
| Learning | how to pray, wudu, janazah, Eid prayer | Description, pictures |
| Bangla | নামাজের সময়, দোয়া, যিকির, সেহরি, ইফতার, হিজরি ক্যালেন্ডার, রোজা | Bangla listing |
| **Do not use** | qibla, quran, adhan, athan, azan, names of other apps | Not in the app, or not allowed |

How each store reads them:

- **Apple** uses the name, subtitle, keyword field and category. Do not repeat a word across them. Promotional text does not count for ranking.
- **Google Play** has no keyword field. Use words naturally in the title, short and full description. Lists of words break its rules.

## 4. Apple App Store, English (US)

**App name** (30)

```text max=30
Sunnah Amol : Prayer Time
```

**Subtitle** (30)

```text max=30
Dua, Dhikr & Hijri Calendar
```

To test later:

```text max=30
Sunnah Fasts, Dua & Dhikr
```

**Keywords** (100). Commas, no spaces.

```text max=100
sunnah,salah,namaz,ramadan,fasting,suhoor,iftar,islamic,muslim,tasbih,azkar,tahajjud,witr,moon,deeds
```

**Promotional text** (170). Can change any time without a new version.

```text max=170
See which prayer time it is, when suhoor ends and when iftar is. The evening before a special day, a gentle reminder gives you time to prepare.
```

**Description** (4000)

```text max=4000
Know which prayer time it is now, and be ready for the good days ahead.

Sunnah Amol brings prayer times, dua, dhikr, a Hijri calendar and small daily deeds together in one calm place. It works without an account and without internet, and it has no ads.

THE EVENING BEFORE
White Days, Ashura, the Day of Arafah, and Mondays and Thursdays if you fast them. These days are easy to miss. Sunnah Amol reminds you the evening before, while there is still time to make your intention and plan suhoor.

PRAYER TIMES
• The prayer now, when its time ends, and what comes next
• Six calculation methods: Moonsighting, Muslim World League, North America, Egypt, Karachi and Umm al-Qura
• Earlier or later Asr, to follow your school
• Move each prayer by some minutes to match your mosque
• Add your mosque's jamaah times and get a reminder before them
• A whole month in one table
• Use your approximate location, or pick from thousands of towns and cities

FASTING AND RAMADAN
• When suhoor ends and when iftar is, every day
• A countdown to iftar
• A suhoor reminder 30, 45 or 60 minutes before Fajr, on days you fast
• Your next fasts, with days that fall together shown as one

SMALL DEEDS, KEPT UP
An amol is a good deed you keep up. Choose from the app's list or write your own. One is enough.
• Each amol in the app's list shows its hadith reference and how it was graded
• Where hadith scholars differ on a grade, the app says so
• No streaks, no points and no guilt
• Pause for illness, travel, your period or a hard week. Dhikr and dua stay with you

DUA AND DHIKR
• Duas for waking, travel, food, illness, worry and more, in Arabic and English with their sources
• Dhikr for the morning, the evening, after prayer and before sleep
• A counter where the moon fills as you count
• A free counter for any phrase
• Search, and save the duas you return to

HOW TO PRAY
Walk through the prayers one step at a time: the five daily prayers, Jumuah, witr, tahajjud, tarawih, Eid, janazah, istikhara and more. Each step has simple moving figures, the words to say and a source. This is a first idea, not a replacement for a teacher. Learn to pray from a scholar or a teacher.

HIJRI CALENDAR AND THE MOON
• A month of real moon shapes, with White Days and special days marked
• The day changes at Maghrib
• Move the date by a day to match your local sighting
• Where the moon is tonight, and when to look for the next crescent

MADE WITH CARE
• Light by day and dark after Maghrib, by itself if you like
• Home Screen widgets for the next prayer and your amols
• English and Bangla
• Arabic text in five sizes

ABOUT THE CONTENT
This app may get some things wrong. If something does not match, ask a scholar and follow their guidance. You can report a mistake from the page itself. Prayer times are calculated, so please compare them with your mosque. Your mosque announces the month.

PRIVACY
No account, no ads and no tracking. We do not receive your location, your deeds or anything you write.
```

**After the scholar signs**, replace the first sentence of "About the content" with this, and fill in only what is true:

> The [prayer steps, duas and amols] were reviewed by [name and title] in [month and year].

**What's New.** The first version has no such field. Use this for the first update:

```text max=4000
Thank you for using Sunnah Amol and for telling us what to improve.

This update fixes problems you reported and makes reminders and widgets steadier.

If a time, a translation or a source looks wrong, please report it from its page. A person checks each report.
```

Change it to say what really changed. Apple does not accept vague notes for new features.

## 5. Apple App Store, English (UK)

Also fits Australia and Canada. Same name, promotional text and description as the US. The subtitle and keywords use the words common among South Asian families in the UK.

**Subtitle** (30)

```text max=30
Dua, Zikr & Islamic Calendar
```

**Keywords** (100)

```text max=100
sunnah,namaz,salah,salaat,ramadan,sehri,iftar,roza,fasting,hijri,dhikr,tasbeeh,muslim,mosque,jamaat
```

"Zikr" stands only here and is for search. In the app and descriptions it stays "dhikr".

## 6. Google Play, English

**App name** (30)

```text max=30
Sunnah Amol : Prayer Time
```

To test, because Play has no subtitle and the title carries more weight:

```text max=30
Sunnah Amol: Prayer Time & Dua
```

**Short description** (80)

```text max=80
Prayer times, dua, dhikr, Hijri calendar and reminders before sunnah fasts.
```

To test:

```text max=80
See the prayer now, and hear about special days the evening before.
```

**Full description** (4000)

```text max=4000
Sunnah Amol shows you which prayer time it is now, and reminds you of special days the evening before, while there is still time to prepare.

Prayer times, dua, dhikr, a Hijri calendar and small daily deeds, together in one calm app. It works offline. No account, no ads.

A REMINDER THE EVENING BEFORE
White Days, Ashura, the Day of Arafah, the last ten nights of Ramadan, and Mondays and Thursdays if you fast them. Sunnah Amol tells you after Maghrib the day before, so you can make your intention and plan suhoor.

PRAYER TIMES FOR YOUR CITY
• The current prayer, when it ends and what comes next
• Fajr, sunrise, Dhuhr, Asr, Maghrib, Isha and the last third of the night
• Six calculation methods: Moonsighting, Muslim World League, North America, Egypt, Karachi and Umm al-Qura
• Earlier or later Asr, to follow your school
• Adjust each prayer by minutes to match your mosque
• Reminders at each prayer, before it, or before the jamaah at your mosque
• A monthly timetable
• Your approximate location, or a city you choose

SUHOOR, IFTAR AND FASTING
• When suhoor ends and iftar begins, every day of the year
• A countdown to iftar on days you fast
• A suhoor alarm with snooze, 30, 45 or 60 minutes before Fajr
• Your next fasts, with fasts that fall on the same day shown once

SMALL DEEDS THAT LAST
An amol is a good deed you keep up. Choose from the app's list, or write your own.
• Hadith references and their grading on each amol in the list
• Reminders for your own amols
• No streaks, no points and no guilt. One is enough
• Pause for illness, travel, your period or a hard week

DUA AND DHIKR
• Duas for waking, food, travel, illness, worry, weather and more
• Arabic with English meaning and source
• Morning and evening dhikr, dhikr after prayer and before sleep
• A counter that fills like the moon, and a free counter for any phrase
• Search and save duas

LEARN HOW TO PRAY, STEP BY STEP
Simple moving figures walk you through the five prayers, Jumuah, witr, tahajjud, tarawih, Eid, janazah, istikhara and more, with the words to say and their sources. It gives you a first idea. Learn to pray from a scholar or a teacher.

HIJRI CALENDAR WITH THE REAL MOON
• White Days, Fridays and special days marked in each month
• The Hijri day turns at Maghrib
• Move the date by one day to follow your local sighting
• Where the moon stands tonight, and when to look for the next crescent

WIDGETS
• Small: the time left until the next prayer
• Wide: the next prayer and your amols for today. Mark one done without opening the app

A CALM LOOK
Light by day, a night sky after Maghrib. English and Bangla.

ABOUT THE CONTENT
This app may get some things wrong. If something does not match, ask a scholar and follow their guidance. You can report a mistake from the page itself. Prayer times are calculated, so please compare them with your mosque. Follow the moon sighting where you live.

PRIVACY
No account, no ads and no tracking. Your location, your deeds and your notes are not sent to us.
```

Swap the scholar sentence after signing, as in section 4.

**Release notes for version 1** (500)

```text max=500
The first version of Sunnah Amol.

• Prayer times with six methods, matched to your mosque
• Suhoor and iftar times every day
• Reminders the evening before special days
• Duas, dhikr and a counter
• Prayers explained step by step
• A Hijri calendar with the real moon
• Two home screen widgets

If something looks wrong, please report it from its page.
```

## 7. Bangla listing (বাংলা)

Both stores take Bangla: "Bangla" at Apple, `bn-BD` at Play. A Bangla speaker should read it once before it goes live.

**App name** (30), both stores

```text max=30
Sunnah Amol : নামাজের সময়
```

**Apple subtitle** (30)

```text max=30
দোয়া, যিকির ও হিজরি তারিখ
```

**Apple keywords** (100). Apple's pages disagree on whether this means 100 characters or 100 bytes, and one Bangla letter is 3 bytes. This one fits both. Many people also type these words in English letters.

```text max=100 bytes=100
রোজা,সেহরি,ইফতার,আমল,namaz,namaj,roza,sehri,doa,zikir,romjan
```

**Apple promotional text** (170)

```text max=170
এখন কোন ওয়াক্ত, সেহরি কখন শেষ, ইফতার কখন, এক নজরে দেখুন। বিশেষ দিনের আগের সন্ধ্যায় একটি নরম রিমাইন্ডার, যেন প্রস্তুতির সময় পান।
```

**Play short description** (80)

```text max=80
নামাজের সময়, দোয়া, যিকির, সেহরি ও ইফতার, হিজরি ক্যালেন্ডার আর রিমাইন্ডার।
```

**Full description** (4000), both stores

```text max=4000
এখন কোন নামাজের ওয়াক্ত চলছে, আর সামনে কোন বিশেষ দিন আসছে, এক জায়গায় দেখুন।

Sunnah Amol-এ আছে নামাজের সময়, দোয়া, যিকির, হিজরি ক্যালেন্ডার আর ছোট ছোট আমল। ইন্টারনেট ছাড়াই চলে। অ্যাকাউন্ট লাগে না, বিজ্ঞাপন নেই।

আগের সন্ধ্যায় রিমাইন্ডার
আইয়ামে বীজ, সোমবার ও বৃহস্পতিবারের রোজা, আশুরা, আরাফার দিন। আগের দিন মাগরিবের পর অ্যাপ জানিয়ে দেয়, যেন নিয়ত আর সেহরির প্রস্তুতি নিতে পারেন।

নামাজের সময়
• এখনকার ওয়াক্ত, কখন শেষ, এরপর কী
• হিসাবের ছয়টি পদ্ধতি, করাচি ও উম্মুল কুরাসহ
• মাযহাব অনুযায়ী আসরের সময়
• আপনার মসজিদের সঙ্গে মিলিয়ে মিনিট ঠিক করার সুযোগ
• জামাতের আগে রিমাইন্ডার
• পুরো মাসের সময়সূচি

রোজা, সেহরি ও ইফতার
• প্রতিদিনের সেহরির শেষ সময় ও ইফতারের সময়
• ইফতারের কত বাকি
• সেহরির রিমাইন্ডার
• সামনের রোজাগুলোর তালিকা

ছোট ছোট আমল
তালিকা থেকে আমল বেছে নিন, অথবা নিজের আমল লিখুন। একটিই যথেষ্ট।
• তালিকার প্রতিটি আমলে হাদিসের নম্বর ও মান
• পয়েন্ট নেই, কোনো চাপ নেই
• অসুস্থতা, সফর, মাসিক বা কঠিন সপ্তাহে বিরতি নিতে পারেন

দোয়া ও যিকির
• ঘুম থেকে ওঠা, খাওয়া, সফর, অসুস্থতা, দুশ্চিন্তা ও আরও অনেক সময়ের দোয়া
• আরবি, অর্থ ও সূত্র
• সকাল, সন্ধ্যা, নামাজের পর ও ঘুমের আগের যিকির
• গণনার সঙ্গে চাঁদ ভরে ওঠে

ধাপে ধাপে নামাজ
পাঁচ ওয়াক্ত, জুমা, বিতর, তাহাজ্জুদ, তারাবি, ঈদ, জানাজা, ইস্তিখারা ও আরও নামাজ, সহজ ছবি আর সূত্রসহ। এটি শুধু প্রাথমিক ধারণা। নামাজ শিখুন একজন আলেম বা শিক্ষকের কাছে।

হিজরি ক্যালেন্ডার ও চাঁদ
• প্রতিদিনের চাঁদের আসল আকার
• আইয়ামে বীজ ও বিশেষ দিন চিহ্নিত
• স্থানীয় চাঁদ দেখার সঙ্গে মিলিয়ে তারিখ এক দিন আগে বা পরে নেওয়া যায়

বিষয়বস্তু নিয়ে
ধর্মীয় বিষয়বস্তু এখনও কোনো আলেমের স্বাক্ষর পায়নি, আর সংশ্লিষ্ট পাতায় তা লেখা আছে। কোনো ভুল চোখে পড়লে সেই পাতা থেকেই জানাতে পারেন। সময়গুলো হিসাব করা, তাই আপনার মসজিদের সঙ্গে মিলিয়ে নিন।

গোপনীয়তা
অ্যাকাউন্ট নেই, বিজ্ঞাপন নেই, ট্র্যাকিং নেই। আপনার অবস্থান, আমল বা লেখা আমাদের কাছে আসে না।
```

## 8. Store forms

| Field | App Store | Google Play |
|---|---|---|
| Category | Lifestyle, second Reference | Lifestyle |
| Tags | Made by Apple from the listing | Choose the ones on prayer, religion and calendar that Play offers |
| Price | Free, no in-app purchases in version 1 | Free, no ads |
| Age | Answer honestly; expected 4+. The questionnaire asks about health topics: a pause reason such as "Period" is not health advice | Content rating form; target age 13 and over, so the family rules do not apply |
| Data | **Data Not Collected** | **No data collected, no data shared.** The form is still required |
| Sign-in for review | Not needed | Not needed |
| Copyright | 2027 and the legal name of the owner | |
| Bundle id | `com.habiburrahmanovie.sunnahamol`, fixed for good at the first upload | Same |

"Collected" means sent off the device to you or a partner. The app has no server, analytics or ad kit, so the answers above hold. **They change the day any is added.**

**Notes for App Review** (4000)

```text max=4000
Sunnah Amol helps Muslims know the current prayer time and prepare for special days of the Hijri calendar. There is no account, server, ad or in-app purchase. All features work offline.

HOW TO TRY IT
1. Tap Begin. Allow location, or search for a city such as London.
2. Confirm the times, choose a school or "Not sure", pick a few deeds, and allow reminders if you wish.
3. Today shows the current prayer and the day. The other tabs are Prayer, Dua, Calendar and You.
4. To see a notification at once: You > Reminders > Send a test.

LOCATION
Asked once, while in use, and only approximate. It is used on the phone to work out prayer times and the position of the moon. A person can refuse and choose a city.

NOTIFICATIONS
They are planned on the phone, are optional, and each kind can be switched off. There are no marketing messages. The app works fully without them.

WHAT IS DIFFERENT
The app plans ahead. It works out which voluntary fasts and special days are coming, merges those that fall on one day, and reminds the person the evening before. Its calendar draws each day with its calculated moon phase.

RELIGIOUS CONTENT
Hadith references are numbered, and gradings are shown. Quran meanings are from the Rowwad Translation Center (QuranEnc.com). Pages that no scholar has signed say so. The app tells people to learn prayer from a scholar or a teacher.
```

**Play, reason for exact alarms**

```text max=1000
The app is a prayer timetable and calendar. Its core function is to notify people at the minute a prayer begins, before the end of the time to eat ahead of a fast, and at the time of calendar events they have switched on. It also has a suhoor alarm that the person sets, with snooze. These times change every day, and a late alert has no use: the prayer or the fast has already begun. People choose each reminder and can switch any of them off.
```

If Google refuses, move to `SCHEDULE_EXACT_ALARM` and explain on screen why the phone asks.

## 9. Web pages needed

Two short pages. Put the same two links in both stores and in the app under You.

### Privacy policy, draft

Fill in the brackets. This is a draft, not legal advice.

> **Privacy policy of Sunnah Amol.** Last changed: [date]
>
> Sunnah Amol is made by [legal name]. We do not collect personal data. The app has no account, no ads, no analytics and no server of ours.
>
> **Location.** If you allow it, the app reads your approximate location on your phone to work out prayer times and the moon. You can pick a city instead. We do not receive it.
>
> **What you save.** Your city, settings, amols, notes, counts, reminders and any reason for a pause are stored on your phone. We cannot see them. If your phone makes backups with Apple or Google, app data may be part of your own backup, under their terms.
>
> **Sharing.** When you share a card or send a report, your phone asks which app to use. We receive only what you choose to send to us, and use it only to answer you and correct the app. [How long reports are kept.]
>
> **Deleting.** Remove the app to delete its data from the phone. Remove backups in your Apple or Google account.
>
> **Children.** The app collects no data from anyone, including children.
>
> **Contact.** [email address]. If this policy changes, the new version will be on this page with its date.

### Support page, draft

> **The times do not match my mosque.** Prayer > Adjust times. Choose the method your mosque uses, then move single prayers by minutes.
>
> **The Hijri date is a day off.** You > Settings > Hijri date today. Tap − or +.
>
> **Reminders stopped.** A phone holds only so many. Open the app every few days and it plans the next ones. Check that notifications are allowed, and on some Android phones also that battery saving is off for the app. You > Reminders > Send a test shows whether they work.
>
> **Something is wrong in a text or source.** Open its page and choose "Report an error", or write to [email address].

## 10. Pictures

**Made on 28 December 2026 for iPhone and iPad, in English:** see `store/README.md`. There the daily amols and the reminders of special days come first, and the iPad pictures are on their side. That list replaces the table below for the App Store. The Bangla and Google Play pictures are still to be made.

The first three do most of the work: on the App Store they appear in search results. Use the same order in both stores.

| # | Screen | Look | Caption | বাংলা | Seed picture in `build/shots` |
|---|---|---|---|---|---|
| 1 | Today | Day | **Know the prayer now** | এখন কোন ওয়াক্ত, এক নজরে | `day-today` |
| 2 | Evening-before reminder | Night | **Hear about it the evening before** | আগের সন্ধ্যায় জেনে নিন | `night-reminders` |
| 3 | Calendar | Night | **A month of real moons** | আসল চাঁদের মাস | `night-calendar` |
| 4 | Fasting day | Day | **Suhoor and iftar, every day** | প্রতিদিনের সেহরি ও ইফতার | `day-fasting` |
| 5 | Prayers | Day | **Match your mosque** | মসজিদের সঙ্গে মিলিয়ে নিন | `day-adjust-jamaah` |
| 6 | One prayer step | Day | **Prayer, step by step** | ধাপে ধাপে নামাজ | `day-how` |
| 7 | Dhikr counter | Night | **The moon fills as you count** | গুনুন, চাঁদ ভরে উঠুক | `night-counter` |
| 8 | Amol with sources | Day | **Small deeds, with sources** | ছোট আমল, সূত্রসহ | `day-amol` |

**How to make them**

- Take them again on a simulator. The files in `build/shots` are 780 x 1688 and too small. Hold the clock with `FIXED_NOW=2027-01-21T15:05:00Z` for day and `T20:30:00Z` for night, city London.
- Show the app itself. Caption in one or two lines, at most a fifth of the picture, on the app's own sky.
- Do not cut an Arabic text in the middle. The counter picture needs a short dhikr, with the count above zero.
- Do not crop away "Waiting for a scholar to review it".
- No "free", "best", "new", "download now", prices, stars or awards. No Android phone in the App Store pictures.
- Picture 2: the screen says "zikr", while `wording.md` asks for "dhikr". Correct it in the app first.
- Picture 5: the seed shows a warning under Asr. Set jamaah times that fit the day.
- Picture 6: the seed is step 1, which has no figure. Go on to a step with one, such as bowing. The page is unsigned; leave this picture out until a scholar has signed the prayer steps.

| | App Store | Google Play |
|---|---|---|
| Phone | 1320 x 2868, and 1206 x 2622. Apple's pages differ on which is required, so make both. Up to 10, no transparency | 1080 x 1920 or taller, at most 2.3 times the width. 2 to 8, up to 8 MB |
| Tablet | 2064 x 2752, required only if iPad stays on | Recommended, 4 or more |
| Icon | 1024 x 1024, in the project | 512 x 512 PNG, up to 1 MB. From `design/icon/icon.svg` |
| Wide banner | None | **1024 x 500**, required, JPEG or PNG without transparency |
| Video | Up to 3, 30 seconds at most | One YouTube link, no ads on it |

**Play banner:** night sky, the arch in the middle with a full moon, stars at the sides. At most the words "Ready for tomorrow". Keep the edges empty, because Play crops them.

**Alt text for Play** (140 each)

```text max=140
Today screen with a ring of the day's prayers. It is 3:05 PM, Asr lasts until 4:33 PM, and iftar is in 1 hour 28 minutes.
```
```text max=140
A sample reminder for the evening before a special day, with switches to choose which reminders you want.
```
```text max=140
Hijri calendar for Sha'ban 1448. A circle of thirty moons shows the phase of each day, with White Days ringed in gold.
```
```text max=140
Fasting day screen with a countdown to iftar, the reasons for the fast, and a suhoor alarm.
```
```text max=140
Adjust times screen, where each prayer can be moved by minutes and the jamaah times of a mosque can be set.
```
```text max=140
One step of a prayer with a plain figure, what to do and what to say.
```
```text max=140
Evening dhikr counter with Arabic text and a moon that fills with each count.
```
```text max=140
An amol page for the White Days fast, with its hadith references and gradings.
```

**Video, 20 seconds, no voice.** Today in daylight, the sun moves to Maghrib and the sky turns dark (6 s). The reminder for tomorrow arrives (4 s). The circle of moons, one White Day opens (5 s). A dhikr count fills the moon (5 s). Record the real app only. Leave it for after launch.

## 11. The year

Dates follow Umm al-Qura and can move by a day. In South Asia they are usually a day later.

| When | What | Change |
|---|---|---|
| Mid to late January | Ramadan preparation | Promotional text A, first three pictures 1, 4, 2 |
| About 8 February to 9 March | **Ramadan** | Promotional text B, event, Play short description with suhoor and iftar |
| From about 10 March | Six fasts of Shawwal | Promotional text C |
| About 7 to 15 May | First days of Dhul Hijjah, Arafah | Promotional text D |
| Mid June | Ashura | Promotional text E |

**A**

```text max=170
Ramadan is expected around 8 February. Set your mosque's times now, choose your suhoor reminder, and start with one small deed.
```

**B**

```text max=170
Ramadan Mubarak. See when suhoor ends and iftar begins where you are, with tarawih, the odd nights and the dua for them close at hand.
```

**C**

```text max=170
After Ramadan come the six fasts of Shawwal. Choose your days, and get a gentle reminder the evening before you fast.
```

**D**

```text max=170
The first ten days of Dhul Hijjah are near. See each day in the calendar, and hear about the Day of Arafah the evening before.
```

**E**

```text max=170
Ashura is near. See the 9th and 10th of Muharram in your Hijri calendar, and get a reminder the evening before, in time to plan suhoor.
```

**App Store event for Ramadan.** An event may last 31 days and can be announced 14 days before. Apple does not take general awareness or plain daily tasks as events, so it may refuse this one. Open it on the Fasting day screen.

Name (30)

```text max=30
Ramadan, Day by Day
```

Short description (50)

```text max=50
Suhoor, iftar and the odd nights, all in one place
```

Long description (120)

```text max=120
Follow each fast from suhoor to iftar, find the odd nights in your calendar, and keep one small deed through the month.
```

Badge: Special Event.

## 12. Ratings

Ratings help ranking at Apple.

- A quiet row "Rate the app" under You opens the store. Built. On iPhone it stays hidden until the Apple ID of the app is in `PhoneReview.appStoreId` (`lib/data/review_repository.dart`).
- The phone's own rating box: once, after ten days of use, on opening You. Never after a prayer step, dhikr or a finished amol, and never in a pause. Built.
- Never offer anything for a rating, never ask only happy people.
- Answer every report about a time or a source first, within two days.

**Wrong prayer time**

> Assalamu alaikum, and thank you for telling us. Mosques use different methods. In Prayer > Adjust times you can choose another one, or move a prayer by minutes. If it is still off, please send us your city and your mosque's time at [address].

**Mistake in a text**

> Thank you. This matters to us. Please send the page and what looks wrong to [address]. A person will check it against the source and correct it if it is wrong.

**Reminders do not come**

> We are sorry about that. Please open You > Reminders and tap "Send a test". On some phones, battery saving also has to be off for the app. If it still fails, write to us at [address] with your phone model.

**Asks for Qibla, Quran or adhan sound**

> Thank you for the idea. The app does not have this today. We have noted your wish.

## 13. After launch

Change one thing at a time and leave it for at least two weeks, outside Ramadan if possible. Ramadan traffic hides the result.

| Order | Test | Look at |
|---|---|---|
| 1 | First picture: Today or the evening-before reminder | People who see the page and install |
| 2 | Apple subtitle: the two in section 4 | Search terms and installs from search |
| 3 | Play title: with or without "& Dua" | Installs from search |
| 4 | Play short description: the two in section 6 | People who see the page and install |

Apple tests pictures and icons under Product Page Optimization; a subtitle needs a new version. Play has Store listing experiments. Write down the numbers of the first four weeks and compare with those, not with other apps.

Each month: drop keywords that bring no one, look at new search words in Apple Ads, read all reviews, and check this file against the app.

## 14. Check against the rules

| Rule | How this file follows it |
|---|---|
| Apple 2.3.7: name up to 30, true subtitle, no prices | Counted. No prices or claims |
| Apple 2.3.3, 2.3.10: pictures show the app, no other platforms | Section 10. The Apple texts do not name Android |
| Apple 2.3.1: describe what is new to the reviewer | Section 8 |
| Apple 4.3(b): crowded kinds of app must offer something of their own | "What is different" in section 8 |
| Apple 4.5.4: the app must work without notifications | It does; stated in the review notes |
| Apple 1.1.5: no misleading religious quotations | The listing quotes no verse or hadith |
| Play metadata: title up to 30, no emoji, capitals, ranking, prices, lists of words | Counted. Capitals only as headings inside the description |
| Play: no unnamed praise from users | None used |

**Sources, read on 28 December 2026:** [App Review Guidelines](https://developer.apple.com/app-store/review/guidelines/) · [App Store search](https://developer.apple.com/app-store/search/) · [Product page](https://developer.apple.com/app-store/product-page/) · [In-App Events](https://developer.apple.com/app-store/in-app-events/) · [App privacy](https://developer.apple.com/app-store/app-privacy-details/) · [Apple screenshots](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications/) · [Apple languages](https://developer.apple.com/help/app-store-connect/reference/app-information/app-store-localizations/) · [Play metadata](https://support.google.com/googleplay/android-developer/answer/9898842) · [Play pictures](https://support.google.com/googleplay/android-developer/answer/9866151) · [Play permissions](https://support.google.com/googleplay/android-developer/answer/16558241) · [Play data safety](https://support.google.com/googleplay/android-developer/answer/10787469) · [Play testing](https://support.google.com/googleplay/android-developer/answer/14151465)

A search for "SunnahAmal" in both stores found no app of that name. That was the earlier name; "Sunnah Amol" has not been searched yet. Only App Store Connect can say if the name is free, and this was not a trademark check.
