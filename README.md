# One Day (一日)

A private post stream for iOS — a timeline containing only your own posts.

Social media turns us into spectators of other people's lives while our own days go unnoticed. One Day removes the audience: you post text and photos to a feed only you can see, and scroll back through your own life.

> 无论今天过得如何，都只是一日而已。
> However today went, it was just one day.

Every launch opens with that line — set vertically, Hong Kong book style, in Chinese — before fading into your timeline.

## Features

- **My One Day home** — your timeline, with your avatar and nickname in the top-right; tap the 「我的一日 / My One Day」 title to open Calendar + Memories together
- **First-launch onboarding** — set your avatar and nickname; stored locally, no account
- **Bilingual UI (中文 / English)** — follows the system language by default, switchable in Settings
- **Post** text + up to 9 photos (photos are copied into the app sandbox, so deleting the originals doesn't affect your entries)
- **Calendar** — see which days you recorded; tap a day to revisit it
- **Memories** — "On This Day" from past years, plus on-device Vision face counting that visualizes a growing circle of people
- **Fully local** — SwiftData + app sandbox storage, no backend, no account, no feed

## Tech

SwiftUI + SwiftData, local-only architecture. iOS 17+.

## Run it

1. Open `Solo.xcodeproj` in Xcode (the project codename is Solo; the app display name is 一日 / One Day)
2. Pick an iPhone simulator and press ▶
3. For a real device: sign in with your Apple ID under Xcode → Settings → Accounts, select your personal team under Signing & Capabilities, then run

## Status

v1 working in the simulator, now with bilingual UI, splash quote, and onboarding. v2 UI direction: integrating my original character Jujube into empty states, onboarding, and the app icon.
