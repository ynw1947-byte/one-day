<p align="center">
  <img src="Solo/Assets.xcassets/LogoMark.imageset/LogoMark.png" alt="One Day logo" width="112">
</p>

<h1 align="center">One Day</h1>
<p align="center"><strong>A private journaling app for iOS</strong></p>

**iOS 17+ · SwiftUI · SwiftData · Vision · Core ML**<br>
Pre-release · Tested on an iPhone · [Try the demo](Demo/README.md) · [Explore the on-device model](#people-in-memories) · [Review the tests](#verification)

## Concept

During my second year at university, I spent so much time watching other people live their lives that I barely noticed my own. Whether I was scrolling through social media or sitting in the university library, I kept wondering why everyone else seemed to be having a more interesting day.

One day, walking home from class, I realized I was judging my whole life by how that one day had gone. I wrote down a sentence to remind myself.

> However today went, it was just one day.

I built **One Day** to help people rediscover the value of their own ordinary days. It’s a private timeline of your own posts. With no audience to impress, you can record your day in words, photos, or both. The home screen shows only today. The calendar keeps earlier entries within reach.

**I hope that paying closer attention to your own life can gradually make your world bigger.** As you make time for what you care about, you may meet people who bring that same care to their own lives.

Maybe you start taking a longer route home because you like the walk. Over time, you notice that someone from your class takes the same route. Soon you’re walking home together every week, and somewhere along the way, a classmate has become a friend.

In **Memories**, you can revisit this day in past years. A feature called **Your World** estimates how many different people appear in your photos this month or year and compares that with the previous period.

I hope this small comparison helps you notice something that’s easy to miss from one day to the next. As you make time for the things you love, your world may be quietly growing. Even when your days feel much the same, the life you’re building can be just as rich as the ones you admire online.

![From my world to yours. The timeline shows text, photos and combinations of both. Two entries a year apart change from “I took the long way home” to “We took the long way home.” Memories shows one more person in this year’s photos.](screenshots/overview.jpg)

*Mockups show fictional entries and sample counts.*

## What changed after testing on an iPhone

| Observation | Design change |
| --- | --- |
| I accidentally swiped down while writing a long text entry. The editor closed and I lost the unsaved text. | [Text drafts](Solo/Services/TextDraft.swift) save locally after a pause and when the editor closes. Tap **+** or edit the same entry to resume. Photos must be selected again. |
| Your World counted one person in a set of photos where the only people visible were two distant passersby. | Memories now filters small faces before grouping them. A distant friend may also be filtered out, so the result remains an estimate. |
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
