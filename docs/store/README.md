# App Store screenshots

Eight pictures for iPhone and the same eight for iPad, in English. Made on 28 December 2026.

## What Apple asks

Read on the live pages on 28 December 2026.

| Rule | What we do |
|---|---|
| [Sizes](https://developer.apple.com/help/app-store-connect/reference/app-information/screenshot-specifications): large iPhone 1260 x 2736, 1290 x 2796 or 1320 x 2868. iPad 13-inch 2752 x 2064 or 2732 x 2048 on its side | iPhone **1320 x 2868** upright, iPad **2752 x 2064** on its side |
| 1 to 10 pictures, JPEG or PNG, no transparency | 8 PNG files, no alpha channel |
| 2.3.3: show the app in use, not only a title, login or splash screen. Words on top are allowed | Every picture is one real screen of the app. Only the clock, the frame and, on pictures 1 and 2, the reminders are drawn around it. The reminders have the words and times the app itself plans (`planReminders`) |
| 2.3.7: no prices | None. Also no "free", "best", stars or awards |
| 2.3.8: fit for age 4 and up | Yes |
| 2.3.9: rights to all material, and no real person's data | Only our own drawings and a sample setup in London |
| 2.3.10: no other phones or stores | The device frame is a plain drawing |
| [Product page advice](https://developer.apple.com/app-store/product-page/): the first one to three show in search; one benefit each; show Dark Mode | The first three tell the whole story, and two of the eight are dark |

## The story

The owner's direction: lead with the daily amols and with the special days the app reminds of, not only with fasting. One idea each, readable in a second at the size of a search result: a headline of at most five words, and one short line below it.

| # | Headline | Line below | Screen |
|---|---|---|---|
| 1 | Your daily amols, on time | Small good deeds, with gentle reminders | Today, with the reminders of that day |
| 2 | Reminded of special days | Friday, Ramadan, Arafah, Ashura and more | Calendar, with reminders of the year |
| 3 | Know the prayer now | How long it lasts, and what comes next | Today |
| 4 | A plan for special days | What to do, and when to do it | The page of a Friday |
| 5 | The moon fills as you count | Dhikr for morning, evening and sleep | Counter |
| 6 | Duas you can understand | Arabic, meaning and source together | One dua |
| 7 | Prayer, step by step | What to do and what to say | One step of Asr |
| 8 | Small deeds, with sources | Choose from the list, or write your own | All amols |

Do not write "every amol" or "every special day" about reminders: only some amols can have one, and the app knows a fixed list of days. The reminders of Duha, Witr and an own amol are off until the person turns them on; the sample setup has them on.

## The files

- `iphone-1320x2868/` for "iPhone with Dynamic Island (large display)", `ipad-2752x2064/` for "iPad 13-inch". Upload them in the order of their numbers.
- Apple's page is not consistent about iPhone: the list at the top calls the medium size (1206 x 2622) required, while the text says the largest size is scaled down for the others. If App Store Connect asks for the medium size, add it to `devices` in `tool/store/build.py`.
- iPad is only needed while the app is offered for iPad (`TARGETED_DEVICE_FAMILY` is `1,2`). The screens have the layout of an 11-inch iPad, because the 13-inch one still leaves much of most screens empty.

## Make them again

After any change to a screen that is in a picture, so the listing stays true:

```bash
flutter test tool/store/capture.dart && python3 tool/store/build.py
python3 tool/store/build.py iphone 2 7   # only these
```

The screens come from the test renderer with San Francisco, not from a simulator, and need a Mac with Chrome and Pillow. The moment is London, 21 January 2027, 3:05 PM and 8:30 PM; picture 2 is the evening before.
