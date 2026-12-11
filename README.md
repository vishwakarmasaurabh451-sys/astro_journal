# Astro Journal — Flutter UI Assignment

Pixel-accurate Flutter implementation of the **Home**, **Journal** and **Insights**
screens from the supplied Figma file, built with Clean Architecture and
`flutter_bloc` (Cubit), using local mock data.

| Home | Journal | Insights |
|:---:|:---:|:---:|
| <img src="docs/screenshots/home.png" width="250"> | <img src="docs/screenshots/journal.png" width="250"> | <img src="docs/screenshots/insights.png" width="250"> |

Full-length captures: [Home](docs/screenshots/home_full.png) ·
[Journal](docs/screenshots/journal_full.png) ·
[Insights](docs/screenshots/insights_full.png)
Walkthrough (navigation, interactions, animations): [`docs/demo.gif`](docs/demo.gif)

## Screen recording & APK

The device screen recording and the installable Android APK are in this Google Drive folder:

**https://drive.google.com/drive/folders/1j1t-jtwtlQP1a-SPGazYTfVnCxoKO69R**

To install the APK on an Android phone, download it and open it. You may need to
allow "Install unknown apps" for your browser or file manager.

---

## 1. Versions

| Tool | Version |
|---|---|
| Flutter | **3.44.2** (stable) |
| Dart | **3.12.2** |
| Android | compileSdk from Flutter defaults (tested build: `flutter build apk --debug`) |

## 2. Setup & run

```bash
flutter pub get
flutter run                 # on a connected device / emulator
```

Tests:

```bash
flutter test                                # unit + widget + golden (29 tests)
flutter test test/golden --update-goldens   # regenerate screenshots after UI changes
```

Regenerate the demo recording (renders frames with the real app, no device needed):

```bash
flutter test tool/demo_recording_test.dart --dart-define=FRAMES_DIR=build/demo_frames
```

## 3. Packages

| Package | Why |
|---|---|
| `flutter_bloc` | Cubit state management (required by the brief) |
| `equatable` | Value equality for entities and states, so Cubits only rebuild on real change |
| `intl` | Date formatting (`13 August 2026`, `Oct`, `06:30 PM`) |
| `bloc_test` *(dev)* | Declarative Cubit tests |

No SVG package is needed: Figma's SVG export relies on blur, noise and
drop-shadow filters that `flutter_svg` cannot render, so decorative artwork is
shipped as @3x PNG (see §6).

---

## 4. Architecture

Feature-first Clean Architecture. Each feature owns three layers, and dependencies only point inwards
(`presentation → domain ← data`).

```
lib/
├── main.dart
├── app/
│   ├── app.dart              # MaterialApp, BlocProviders, design-scale scope
│   └── dependencies.dart     # composition root: mocks → repositories → use cases
├── core/
│   ├── domain/               # ZodiacSign, UseCase contract
│   ├── responsive/           # 402-pt design units (`12.r`), status-bar offsets
│   ├── theme/                # AppColors (Figma tokens), AppText (Figma text styles)
│   ├── constants/            # AppAssets
│   └── widgets/              # FadeSlideIn, Pressable, SectionTitle, NumerologyCard,
│                             # JournalCover, ornaments, line icons
└── features/
    ├── home/
    │   ├── domain/           # AgeBreakdown, HomeOverview entities, HomeRepository, GetHomeOverview
    │   ├── data/             # mock data source (JSON maps) → model → repository impl
    │   └── presentation/     # HomeCubit, AgeClockCubit, HomePage, AgeDial painter, cards
    ├── journal/              # JournalEntry, Get/Add use cases, in-memory store, JournalCubit
    ├── insights/             # InsightPeriod/Report, cached repository, InsightsCubit
    ├── navigation/           # NavigationCubit, AppShell, AppBottomNavBar
    └── goals/                # placeholder tab (no Figma frame)
```

* **Domain** holds plain Dart entities, repository *interfaces* and use cases. It
  doesn't depend on Flutter.
* **Data** provides mock data sources that return JSON-shaped maps (so parsing works
  the same way it would with an API), plus repository implementations. Swapping in a
  backend only means changing `app/dependencies.dart`.
* **Presentation** contains Cubits, pages and widgets. Widgets never touch
  repositories; they read Cubit state and call Cubit methods.

### BLoC / Cubit usage

Cubits are used everywhere because each piece of state has a single, simple input.
Full `Bloc`s with event classes would add ceremony without benefit, which the brief
asks to avoid.

| Cubit | State | Drives |
|---|---|---|
| `NavigationCubit` | `AppTab` | Selected bottom tab; also used by Home links (journal cover → Journal, “Read more” → Insights, “Create Your Goal” → Goals) |
| `HomeCubit` | `loading / ready / failure` + `HomeOverview` | Greeting, traits, horoscope, numerology |
| `AgeClockCubit` | `AgeBreakdown?` every second | The live age dial. The clock is injectable for tests, and ticking pauses while Home is off-screen |
| `JournalCubit` | months, selected month, entries, last added id | Month selector filter, entry list, **Add Entry** flow |
| `InsightsCubit` | selected `InsightPeriod`, overview, report | Period tabs. The tab switches immediately and the reading cross-fades in when loaded; late results for a period the user already left are ignored |

All Cubits are provided once at the app root (`MultiBlocProvider`), so tab
switches, rotation and resizing keep their state.

---

## 5. Animations

1. **Live age dial.** A `CustomPainter` draws the six rings. On first load the rings
   spin into place. Every second, each ring whose value changed rotates one step,
   and the size and opacity of the numbers interpolate so the new value glides into
   the highlighted slot.
2. **Staggered entrance.** Sections fade and slide in one after another (`FadeSlideIn`)
   the first time each tab is opened. Tabs are built lazily so this happens when the
   user actually sees them.
3. **Tab transitions.** Pages cross-fade with a subtle zoom. The teal tab marker
   *slides* to the selected item with its glow, and icon and label colours tween.
4. **Selection states.** Month pills animate colour and snap-scroll to centre, and the
   entry list cross-fades and slides per month. Insights period tabs grow a `─•─`
   underline from the centre, auto-scroll, and every reading text cross-fades. The
   lucky number pops in.
5. **Ambient motion.** The Insights constellation ring rotates slowly, the lion
   “breathes”, sign bubbles pop in staggered, and the Gemini coin floats slowly
   (4.8 s bob) and every 7 s turns once in 3D like a real coin, catching the light
   as it spins.
6. **Press feedback.** Cards and buttons scale down slightly on press, with a
   selection haptic.
7. **Hero entry transition (Journal).** Tapping a journal entry card flies the card
   (`Hero`) from the list to the top of a full-screen entry page, while the page
   fades in; the full text then slides in beneath it. Back reverses the flight.
8. **Call-to-action shimmer (Home).** A soft band of light sweeps across the
   “Create Your Goal” button every few seconds (`ShimmerSweep`), drawing the eye
   to the empty state’s primary action without changing its layout.
9. **Destiny Number reveal (Insights).** When the destiny illustration first
   scrolls into view, the number counts up and pops into the ring with an elastic
   scale, then the “Destiny Number · archetype” caption fades up.
10. **Opening journal book (Home + Journal).** One shared widget
    (`OpenableJournal`) on both screens. While closed, the cover *peeks*: every
    6.5 s it lifts slightly on the spiral spine and drops shut with a small
    bounce, hinting that the book opens. Tapping swings the cover fully open in
    3D (`Matrix4` perspective + `rotateY`). The cover darkens as it turns and its
    shadow lifts off the page, then “Today’s Page” fades in with a
    **Write an entry** button. On Journal, tapping the page closes the book. On
    Home, the book opens and then hands over to the Journal tab. At rest, the
    original artwork is drawn untouched, so both screens still match Figma.

### Where the animations are

Captured on a real device (Moto G96 5G, release build). The red outline marks
where the animation is on the screen, and the frames after it show the motion.

**Home: “Create Your Goal” light sweep**

<img src="docs/animations/home_cta_shimmer.jpg" width="640">

**Home: Gemini coin spin**

<img src="docs/animations/home_coin_spin.jpg" width="400">

**Home: journal book peek, then tap to open and go to the Journal tab**

<img src="docs/animations/home_book.jpg" width="760">

**Journal: book cover opens to Today’s Page**

<img src="docs/animations/journal_book_open.jpg" width="640">

**Journal: entry card Hero transition to the entry page**

<img src="docs/animations/journal_hero.jpg" width="640">

**Insights: Destiny Number counts up when scrolled into view**

<img src="docs/animations/insights_destiny.jpg" width="640">

---

## 6. How visual fidelity was achieved

* **Measurements come from the Figma export, not by eye.** The screen SVGs were
  parsed to get exact positions, sizes, radii, gradients and shadows. Text styles
  come from Figma's inspect panel. Where a style wasn't inspected, the font and size
  were found by matching both the width and the height of each text's outline
  against the real font files.
* **Design units.** Every dimension is written in Figma points and converted with
  `.r` (`DesignScale`). On a 402 pt-wide phone it renders 1:1 with the frames, and
  other widths scale proportionally (clamped 0.8–1.3×; content is capped at 520 pt
  wide on tablets).
* **Text boxes** use `TextLeadingDistribution.even`, which centres the line in its
  line-height the way Figma does, so vertical positions match.
* **Artwork** (mountains, coin, lion, compass, destiny landscape, card backgrounds,
  journal cover) was cut out of the Figma SVGs **without any text** and rendered to
  @3x PNG. All text, numbers, chips, cards, nav and the age dial are Flutter
  widgets. No screen screenshots are used as UI.
* **Golden tests** render each screen at 402 × 874 @2x with the real fonts and a
  fixed clock (the dial then reads exactly 22y 9m 20d 14h 8m 20s, as in the
  frame). These were compared side by side with the Figma exports while tuning.

---

## 7. Assumptions

Where the design was ambiguous, I chose the following instead of silently changing it:

1. **Fonts.** Geist (titles), Satoshi (body) and Chillax (selected period tab) are
   confirmed from the Figma inspect panel. The **dial numerals** weren't inspected;
   **Oswald** is the closest open-licensed match to their condensed proportions and
   is isolated in `AppFonts.dial` so it can be swapped in one line.
2. **The age dial is live.** Figma shows static numbers. Here they are the user's
   real age from a mock birth date, updated every second.
3. **Status bar.** Frames include a 54 pt iOS status bar. Content is positioned
   relative to the device's real top inset, so spacing below the status bar matches
   on every phone.
4. **Journal months vs. entry dates.** The frame selects **Oct** but lists entries
   dated *Aug* with a placeholder “Mon” for all of them. Here the selector filters
   entries by month, so October shows the same three entries dated in October with
   their real weekdays.
5. **Goals tab** has no frame and isn't one of the three required screens. It shows
   the designed “No Goals Yet” empty state so navigation never dead-ends.
6. **Add Entry, entry tap, profile and notifications** have no frames. Add Entry
   opens a small sheet built from the existing tokens, an entry opens a read-only
   detail sheet, and profile/bell give press feedback only.
7. **Greeting** follows the time of day (morning / afternoon / evening). The frame
   shows the evening variant.
8. **Insights mock data.** Every period has its own reading. Lucky colour stays
   *Pink* because the clover artwork is pink. Profile data (“Gilli Gaurav Singh,
   Sept 22, 2001, Cancer / Leo”) is kept exactly as designed.
9. **Orientation and text scaling.** The app is portrait-only, like the frames. The
   system text scale is honoured up to 1.15× so the tuned layout can't overflow.
10. **Emoji** in the fun fact (☀️) uses the platform emoji font. The test renderer
    used for screenshots has none, so it shows as a box in those images only.

## 8. Tests

* `test/unit`: `AgeBreakdown` calendar maths (month ends, leap day, borrowing) and
  every Cubit, including filtering, adding entries, period switching and pausing
  the clock.
* `test/widget`: navigation between all tabs, journal cover deep link, month
  filtering, period tabs, and **no-overflow checks at 360×740, 430×932 and
  768×1024**.
* `test/golden`: pixel snapshots of the three screens (viewport and full length).
