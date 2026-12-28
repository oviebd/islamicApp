# Design

Theme "Layl": a real night sky, and a light day look. Calm, soft, slow motion.

**Since 28 December 2026 the layout is "Mihrab"**, chosen by the owner: the same colours, with pointed arches, a card for each thing, and a circle of moons for the calendar. Its canvas, 41 screens night and day, is https://claude.ai/artifact/Wb1oqciuGvp78UwFjCtYzq (private to the owner; it also holds the three directions not chosen). Everything below is the earlier design: still right for colours, texts and what each screen does, not for how it looks. `flutter test` shows the present look in `build/shots`.

| Folder | What it holds |
|---|---|
| `overview-day.webp`, `overview-night.webp` | All 40 screens on one picture, in each look |
| `pictures/` | Screens and states at 390 x 844, from the running prototype. Names starting with `todo-` are not built in Flutter yet |
| `canvas/` | The design files from Claude Design, as saved there |
| `icon/` | The app icon, "Five arches", one for each daily prayer. `icon.svg` is the full square for iPhone and stores; `icon-android.svg` is the smaller art without a background, for Android's adaptive icon |
| `prototype/` | The readable source that the canvas files were made from. **Start here for exact sizes, colours and texts** |

## canvas/

- `App.dc.html`: the whole app as one running prototype. `Run.dc.html` shows it with a control desk.
- `Day-*.dc.html`, `Night-*.dc.html`: one file per screen. Each only opens `App.dc.html` at that screen.
- `Layl-*.dc.html`, `Main.dc.html`: the first drawings of the chosen theme.
- `Mihrab-*`, `Ufuq-*`, `Zellige-*`: the three themes that were **not** chosen. Do not use them.
- `Screen-Plan.dc.html`: the first plan of the screens. `docs/screens.md` replaced it.
- The moon pictures are in `images/`. In the files, `/_blob/7d44e35e...` is `moon-night.webp` and `/_blob/d4dde94b...` is `moon-day.webp`.

These files need the Claude Design runtime (`support.js`), which is not here, so a browser shows nothing useful. To use the prototype, open https://claude.ai/artifact/45LPfWWEZKpHK7EPwLnLTM (private to the owner).

## prototype/

| File | Holds |
|---|---|
| `screens1.html` | First open, Today and what belongs to it |
| `screens2.html` | Calendar, Zikr, You |
| `screens3.html` | Outside the app, Quran, hifz, Pro. **The source for most of what is left to build** |
| `app.css` | Shared styles and motion |
| `app.js` | What every button does, and the texts that depend on the time |
| `spec.py` | Purpose, actions and rules of each screen, as data |
| `build.py` | Shared pieces, the amols and the zikr sets, and how the parts were joined. It needs files that are not here, so it will not run |
| `data.json`, `texts.json` | Sample prayer times and moon tables; the Arabic texts |

## Reading the pictures

- They were taken without the real fonts. Go by layout, colour and content. The app uses the phone's own font for titles, numbers and text, and Amiri for Arabic. Lists are now rows on one rounded card, without outlines, so they look different from these pictures.
- **Never copy Arabic from a picture.** Some letters are missing there because the font was missing.
- In Flutter the colours are in `lib/core/theme/layl.dart`.
- `flutter test` writes pictures of the built screens to `build/shots`, at the same 390 x 844, for a side-by-side look.
