<p align="center">
  <img src="Solo/Assets.xcassets/LogoMark.imageset/LogoMark.png" alt="One Day logo" width="140">
</p>

<h1 align="center">One Day （一日）</h1>

<p align="center"><em>A private post stream for iOS — a timeline containing only your own life.</em></p>

<p align="center">
  「无论今天过得如何，都只是一日而已。」<br>
  <em>However today went, it was just one day.</em>
</p>

---

## Concept

Social media turns us into spectators of other people's lives while our own days go unnoticed. **One Day removes the audience.** You post text and photos to a feed that only you can see, and scroll back through your own life — no followers, no likes, no one else's feed.

The app is built around a single idea: **seeing your own life**. Everything in the design follows from that — it is a diary that borrows the familiar form of a post stream, but the only person in it is you.

## Design decisions

- **A ritual opening.** Every launch begins with a splash page carrying the line above — *「无论今天过得如何，都只是一日而已。」* In Chinese it is set **vertically, column by column from right to left, like a Hong Kong book**; in English it sits horizontally. The page waits for a light tap to enter, so opening the app starts with a pause rather than a feed.
- **Home is today only.** The home screen shows only today's entries. When a new day begins, it clears itself — yesterday is not gone, it moves into the calendar. The home screen is for the day you are living, not an endless archive.
- **「我的一日 / My One Day」.** Tapping the home title opens a page where the **calendar and memories live together**: every recorded day on a calendar, and "On This Day" memories from past years. Past days are revisited deliberately, not scrolled past.
- **Book-page cards.** Each entry on the home screen is laid out like an open book page — **text on the left half, photo on the right half**, split by a faint spine line. The text shows only its opening lines; tapping opens the full entry. A **photo-only entry fills the whole card**, like a picture hung on the wall.
- **Colour and type.** An orange-yellow ground with green, grey, and black alternating for titles, metadata, and body text. Type is set in **PingFang** throughout — the same quiet, everyday voice in both languages.
- **Your face in the corner.** On first launch you set an avatar and nickname; they sit in the top-right of the home screen, where the compose button used to be. Composing moved to a single **+** at the bottom centre. The person is present; the action is unobtrusive.

## Features

- **Post** text with up to 9 photos; photos are copied into the app sandbox, so deleting the originals from your photo library does not affect your entries
- **Home （我的一日）** — today's entries only, book-page cards, avatar + nickname, bottom-centre compose button
- **Calendar** — see which days you recorded; tap a day to revisit it
- **Memories** — "On This Day" from past years, plus estimated distinct people per month or year, compared with the previous calendar period
- **Edit and delete** entries
- **First-launch onboarding** — avatar and nickname, stored locally; no account
- **Bilingual UI （中文 / English)** — follows the system language by default, with a manual switch in Settings; the app name itself localises （一日 / One Day)
- **Font switching** — pick your journal's typeface in Settings: PingFang （苹方， default), Songti （宋体， serif), Kaiti （楷体） or Yuanti （圆体， rounded), all built into iOS; the whole UI, splash quote included, changes instantly
- **Fully local** — no backend, no account, no feed, nothing leaves the device

## Tech stack

| Area | Choice |
|---|---|
| Language / UI | Swift, SwiftUI |
| Persistence | SwiftData, local-only; photos in the app sandbox |
| Photos | PhotosUI picker, optional PhotoKit access for Memories |
| On-device ML | Vision landmarks and Core ML (SFace) |
| Localisation | Custom string table with instant switching (system / 中文 / English), localised display name |
| Platform | iOS 17+ |

There is deliberately no server. A private diary should not need one, and local-only storage keeps the privacy story simple and true: your entries never leave your phone.

## Screenshots

<p align="center">
  <img src="screenshots/splash.png" width="200" alt="One Day splash screen — However today went, it was just one day.">
  <img src="screenshots/home.png" width="200" alt="Home — today only, book-page cards with text left and photo right">
  <img src="screenshots/calendar.png" width="200" alt="My One Day — calendar view with Memories tab">
  <img src="screenshots/memories.png" width="200" alt="Memories — On This Day and your world in numbers">
</p>

<p align="center"><em>Every launch begins with the same sentence — tap to enter. Home holds today only, in book-page cards (text left, photo right). Past days live in “My One Day”: the calendar, and Memories with “On This Day”.</em></p>

## Project structure

```
one-day/
├── Solo.xcodeproj
└── Solo/                        # project codename "Solo"; display name 一日 / One Day
    ├── SoloApp.swift            # app entry, SwiftData container
    ├── Models/
    │   └── Post.swift           # entry model
    ├── Services/
    │   ├── AppSettings.swift    # bilingual strings, profile storage
    │   ├── FaceCounter.swift    # Vision face counting
    │   └── PhotoStore.swift     # sandbox photo storage
    ├── Views/
    │   ├── ContentView.swift    # root, theme, splash overlay
    │   ├── AppExtras.swift      # splash, onboarding, My One Day, settings
    │   ├── TimelineView.swift   # home — today only
    │   ├── ComposeView.swift    # new entry
    │   ├── PostDetailView.swift # full entry, edit/delete
    │   ├── CalendarView.swift   # recorded days
    │   ├── MemoriesView.swift   # On This Day
    │   └── Components/
    │       └── PostCard.swift   # book-page card
    ├── Assets.xcassets/         # app icon, logo mark
    ├── en.lproj/                # "One Day"
    └── zh-Hans.lproj/           # 「一日」
```

## How to run

1. Clone this repository and open `Solo.xcodeproj` in Xcode
2. Pick an iPhone simulator and press ▶ (Cmd+R)
3. For a real device: sign in with your Apple ID under Xcode → Settings → Accounts, select your personal team under Signing & Capabilities, then run

## Status and roadmap

**Status: v1.** Working end to end — posting, today-only home, calendar, memories, bilingual UI, onboarding. It runs in the simulator and on device via Xcode; it is **not yet on the App Store**.

Roadmap:

- App Store submission (in progress — developer account, listing materials, screenshots)
- More screenshots in this README (compose)
- v2 UI direction: integrating my original character **Jujube** into empty states, onboarding, and the app icon

## Author

**Younong Wang** — undergraduate at the University of Toronto (Statistics, with minors in Visual Studies and English). One Day is a self-built project: concept, design, and code are my own.

## People in Memories

The default source is journal photos dated by entry. The source menu also offers the system photo library, dated by creation date. Only that option requests read access. Limited access covers just the authorized selection. The scanner skips unavailable photos and does not download iCloud originals. Large libraries can take time to scan. Tap refresh to rescan.

The last three calendar days of each month default to monthly counts, except at year end. Otherwise the default is yearly. The picker overrides this while the view is open. Each comparison uses all photos available in the two calendar periods, so an incomplete current period can have fewer people.

Vision locates faces. A local SFace model compares aligned face crops within each period. Face vectors stay in memory for the scan. No names, Apple Photos people groups or persistent face profiles are used. Results are estimates. Pose, lighting, obstructions, and similar appearances can cause misses, duplicates or incorrect merges.

The bundled Core ML weights derive from [OpenCV Zoo SFace](https://github.com/opencv/opencv_zoo/tree/main/models/face_recognition_sface), under [Apache 2.0](Solo/Services/SFace-LICENSE.txt). See Tools/convert_sface.py for conversion and Tests/PeopleSummaryTests.swift for calendar and grouping tests.
