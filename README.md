<p align="center">
  <img src="Solo/Assets.xcassets/LogoMark.imageset/LogoMark.png" alt="One Day logo" width="112">
</p>

<h1 align="center">One Day</h1>
<p align="center"><strong>A private photo journal for iPhone</strong><br>
<em>However today went<br>it was just one day</em></p>

**iOS 17+ · SwiftUI · SwiftData · Vision · Core ML**<br>
Pre-release · Tested on an iPhone · [Try the demo](Demo/README.md) · [Explore the on-device model](#people-in-memories) · [Review the tests](#verification)

## Concept

> We came for lunch and stayed until the dinner menus came out.

That line from the demo captures the kind of moment One Day is for. You might have a photo of the food. A sentence brings back how much you had to say to each other.

One Day borrows the familiar act of posting a photo and a caption, then leaves out the audience. The home screen holds **just today**. Tomorrow starts with a blank page. When you want to look back, the calendar takes you to a date you remember, and Memories brings back the same day in earlier years.

![One Day mockups showing a journal entry and a year-over-year comparison in Memories](screenshots/overview.jpg)

*Mockups use fictional demo entries and illustrative counts. The [older simulator captures](screenshots/) show an earlier design.*

## What changed after testing on an iPhone

| Observation | Design change |
| --- | --- |
| A swipe closed the editor in the middle of a long entry. | [Text drafts](Solo/Services/TextDraft.swift) save locally after a pause and when the editor closes. Tap **+** or edit the same entry to resume. Photos must be selected again. |
| A street scene with distant pedestrians returned a count of one. | Memories now filters small faces before grouping them. A distant friend may also be filtered out, so the result remains an estimate. |
| Taller Chinese typefaces crowded the tap prompt. Short entries could leave white edges. | The vertical quote and prompt have separate space. The entry background fills the screen even for a single line. |

The app supports English and Chinese, four typefaces and a warm apricot background (`#FFE4B5`). Tap the opening screen to enter. English uses two centred lines. Chinese reads vertically from right to left.

## Run the app

Open `Solo.xcodeproj` in Xcode with an iOS 17 or later SDK. Pick a scheme and destination, then press **⌘R**. The repository includes the fonts and model. No API keys or Python setup are required.

| Scheme | Destination | What to try |
| --- | --- | --- |
| **OneDayDemo** | iPhone Simulator | Explore 20 fictional entries and 18 AI-generated photos. The journal resets on launch. For English entries, choose English in the profile settings and relaunch. |
| **Solo** | iPhone or Simulator | Create a profile and write in a persistent local journal. Add up to nine photos, edit text and revisit earlier entries. |

**Quick tour.** Open the beach entry, then go to **My One Day → Calendar** and select a marked date. Switch to **Memories** and compare Month and Year. The [demo guide](Demo/README.md) covers photo import and sample data.

**On an iPhone.** Select Solo, choose a signing team under Signing & Capabilities and use an available bundle identifier. Pair the phone with Xcode and enable Developer Mode if prompted.

## People in Memories

How many different people appear in your photos this month? If the same two friends appear together in three photos, the intended answer is two. The detail view counts detections within one entry. Memories groups similar faces across photos and estimates a total for each period.

1. **Select photos.** The default source is journal photos by entry date. Optional PhotoKit access uses authorized library photos by creation date. The scanner skips unavailable files without requesting iCloud downloads.
2. **Filter and align.** [PeopleScanner](Solo/Services/PeopleScanner.swift) uses Vision landmarks. It skips faces narrower than 6% of the image’s shorter edge or 40% of the widest face. Eye and mouth positions guide a 112 × 112 crop. Only bundled demo photos can use fallback landmarks if Vision fails.
3. **Group faces locally.** A pretrained SFace model produces a 128-value descriptor per crop. [FaceGroups](Solo/Services/PeopleSummary.swift) compares normalized descriptors with group centres using cosine similarity. Each group can match at most one face per photo. The 0.363 threshold comes from [OpenCV’s SFace example](https://docs.opencv.org/4.x/d0/dd4/tutorial_dnn_face.html).
4. **Compare periods.** The app reports an increase, decrease or tie when both periods have photos it could analyze. It compares the current month or year so far with the entire previous period. Month is the default for the last three days of January through November. Year is the default otherwise. Both are always selectable.

**Limits.** Face size cannot establish who the photographer meant to capture. Nearby strangers may count. Pose, lighting and scan order can split or merge groups. The thresholds have yet to be calibrated on a representative library. Refreshing Memories rescans photos. Existing entry details keep the original detection counts.

**Privacy.** SwiftData stores entries locally. The app copies selected journal photos into its sandbox. It has no account service or backend. Descriptors stay in memory for the scan. The app neither stores named face profiles nor reads Apple’s People groups. Device backup settings apply separately.

## Verification

With Swift installed, run this from the repository root.

```sh
./Tests/run.sh
```

- [Swift tests](Tests/PeopleSummaryTests.swift) cover draft recovery, synthetic face sizes, repeated faces, calendar boundaries, missing data and comparisons.
- [Model conversion check](Tests/README.md#optional-model-conversion-check) compared descriptors from original and exported weights in ONNX Runtime. All four sample crops exceeded 0.999 cosine similarity. This measures agreement between weights. Recognition accuracy on personal photos remains unmeasured.
- [Device test plan](Tests/README.md) covers permissions, offline use, data persistence, layout and missed or extra people. Broader device testing remains open before release.

## Project structure

| Location | Responsibility |
| --- | --- |
| [SoloApp](Solo/SoloApp.swift) and [Post](Solo/Models/Post.swift) | App entry point, font registration and SwiftData model |
| [Views](Solo/Views/) | Timeline, editor, entry details, calendar, memories and settings |
| [Services](Solo/Services/) | Drafts, photos, preferences, localization and face analysis |
| [Demo](Demo/) | Simulator app, sample journal and photo import |
| [Tests](Tests/) | Swift checks, model comparison and device test plan |
| [Tools](Tools/) | ONNX to Core ML conversion |

## Credits

**Younong Wang** · University of Toronto undergraduate studying Statistics with minors in Visual Studies and English. I designed One Day and used OpenAI Codex to assist with implementation and testing.

[OpenCV Zoo SFace](https://github.com/opencv/opencv_zoo/tree/main/models/face_recognition_sface) uses the [Apache 2.0 license](Solo/Services/SFace-LICENSE.txt). See [font sources and licenses](Solo/Fonts/Sources.txt) for typography credits.
