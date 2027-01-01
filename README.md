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

![One Day interface mockups showing a photo journal and a comparison of distinct people across years](screenshots/overview.jpg)

*Interface mockups using the demo assets. Counts are illustrative. [Earlier simulator captures](screenshots/) show an older design and counting method.*

**iOS 17+ · SwiftUI · SwiftData · Vision · Core ML**

Pre-release iPhone app. [Run the demo](#run-the-app) · [Trace the AI feature](#people-in-memories) · [Check the logic](#verification)

## Design decisions

- **Opening ritual.** A cold launch shows the quote without punctuation, in two vertical Chinese columns read right to left or two centred English lines. Tap to enter. The simulator demo also advances after three seconds.
- **Today on the home screen.** The timeline filters entries by local date. Older entries stay in the calendar. Memories groups earlier entries from the same month and day by year.
- **Text drafts.** Swipe down, then reopen the new entry or edit the same post to resume. Drafts are stored locally and separately from published entries. Select photos again after closing the editor.
- **Book-page cards.** A caption and photo share the card. Text-only and photo-only entries use its full width. Tap for the full entry, edit the text or delete the entry.
- **Typography.** The background is warm apricot (`#FFE4B5`). The main app defaults to system PingFang. Three [bundled fonts](Solo/Fonts/Sources.txt) provide serif, Kai and rounded styles. The language setting follows the system or selects Chinese or English. iOS controls the localized Home Screen name.

## Run the app

Open `Solo.xcodeproj` in Xcode with an iOS 17 or later SDK. Choose a scheme and destination, then press **⌘R**. The fonts and model are committed to the repo. No API keys or Python setup are needed to run the app.

| Scheme | Destination | Data |
| --- | --- | --- |
| `OneDayDemo` | iPhone Simulator only | 20 fictional entries and 18 AI-generated images. The in-memory journal resets on launch. Preferences persist. |
| `Solo` | iPhone or Simulator | Local journal with first-run profile setup. No demo entries or demo image folder. |

**Demo walkthrough.** Open the beach entry to see multiple photos. Return to the timeline, tap **我的一日 / My One Day**, pick a marked date and switch to **回忆 / Memories**. Compare Month and Year. For English sample text, select English in the profile settings and relaunch the demo. See the [demo guide](Demo/README.md) for photo import.

**On an iPhone.** Select Solo, choose a signing team under Signing & Capabilities, and use an available bundle identifier. Pair the phone with Xcode and enable Developer Mode if prompted. Local testing does not require App Store publication.

## People in Memories

The original average counted the same face repeatedly. The current question is how many different people appear across a period. For example, if the same two friends appear in three photos, the intended count is two. The entry detail still reports face detections for that entry.

1. **Select photos.** Journal photos use entry dates. Choosing the system library requests PhotoKit access and uses creation dates. Limited access includes only authorized photos. The scanner skips unavailable files and does not request iCloud downloads.
2. **Locate faces.** [PeopleScanner](Solo/Services/PeopleScanner.swift) runs Vision landmark detection. Before alignment, it skips faces narrower than 6% of the image’s shorter edge or 40% of the widest face. It aligns each remaining crop to 112 × 112 pixels using the eyes and mouth corners. If Vision throws on bundled demo images, the demo can use [precomputed landmarks](Demo/DemoApp.swift). User photos do not use this fallback.
3. **Compare locally.** A pretrained SFace model produces a 128-value descriptor. [FaceGroups](Solo/Services/PeopleSummary.swift) normalizes it and compares it with each group's centre using cosine similarity. Each group can match at most one face per photo. The reference cutoff of 0.363 comes from [OpenCV's SFace example](https://docs.opencv.org/4.x/d0/dd4/tutorial_dnn_face.html).
4. **Report a difference.** Each period gets its own groups. The UI subtracts the prior count from the current count and handles increases, decreases and ties. A period without analyzed photos cannot support a comparison. The difference describes total counts, not which individuals joined or left.

The last three days of a month default to Month, except at year end. Otherwise the default is Year. The picker allows manual switching. A partial month or year is compared with the entire previous period.

**Limits.** Face size is a proxy for prominence. Nearby strangers may count and distant group members may be missed. Existing entry detail counts retain their original values, while Memories rescans the photos. Pose, lighting, similar appearances and scan order can split or merge groups. The threshold has not been calibrated on a representative personal photo library. The estimate is unsuitable for verifying identity. Large libraries can take time to rescan.

**Data handling.** SwiftData stores entries. The app copies up to nine selected photos per entry into its sandbox. There is no app account or backend. Face descriptors are held in memory during a scan. The app does not store named face profiles or read Apple's People groups. Device backup settings are separate.

## Verification

With Swift installed, run the following at the repository root.

```sh
./Tests/run.sh
```

The [Swift checks](Tests/PeopleSummaryTests.swift) exercise draft restoration, synthetic face sizes, calendar boundaries, daylight saving time, missing data, positive, negative and zero differences, repeated faces, and the matching threshold with synthetic vectors. They do not measure image recognition accuracy. A separate [model conversion check](Tests/README.md#optional-model-conversion-check) compares descriptors from the original and exported weights on four demo face crops. All four exceeded 0.999 cosine similarity in ONNX Runtime. [Device checks](Tests/README.md) remain open before release.

## Project structure

| Location | Responsibility |
| --- | --- |
| [SoloApp](Solo/SoloApp.swift) and [Post](Solo/Models/Post.swift) | App entry point, font registration and SwiftData model |
| [Views](Solo/Views/) | Timeline, composition, details, calendar, memories, onboarding and settings |
| [Services](Solo/Services/) | Preferences, bilingual copy, image storage, face detection and grouping |
| [Fonts](Solo/Fonts/) and [assets](Solo/Assets.xcassets/) | Typefaces, licenses, app icon and logo |
| [Demo](Demo/) | Separate simulator entry point, seed data and photo import script |
| [Tests](Tests/) | Standalone Swift checks and manual test plan |
| [Tools](Tools/convert_sface.py) | Converts pretrained ONNX weights to a Core ML model with FP16 weights |

## Credits

The model comes from [OpenCV Zoo SFace](https://github.com/opencv/opencv_zoo/tree/main/models/face_recognition_sface) under [Apache 2.0](Solo/Services/SFace-LICENSE.txt). Font sources and license notices are included in [Fonts](Solo/Fonts/Sources.txt).

## Author

**Younong Wang** — undergraduate at the University of Toronto (Statistics, with minors in Visual Studies and English). Product concept and design by Younong Wang. Implementation and testing included assistance from OpenAI Codex.
