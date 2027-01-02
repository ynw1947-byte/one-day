# One Day simulator demo

Explore a seaside town through 20 fictional entries and 18 AI-generated photos. The sample journal is built in, so you can start with an empty Simulator photo library.

## Take a quick tour

1. Open `Solo.xcodeproj` in Xcode. Select **OneDayDemo** and an iPhone Simulator, then press **⌘R**. Tap the opening screen or wait three seconds.
2. The demo starts in Chinese with a serif typeface. For English, tap the profile at the top right, choose **English** in the language picker, then quit and relaunch the demo to regenerate the sample entries in English.
3. Open the beach entry to see both photos. Return to the timeline and scroll back through lunch and breakfast.
4. Tap **My One Day** and select a marked date. Near the start of a month, go back one month to find more entries.
5. Open **Memories** to revisit the kitten's first day home. Switch between Month and Year to compare the estimates.

Press **⌘S** in Simulator to capture a screen. The demo schedules entries in local time, so some entries may appear later than the current time.

## What persists

The demo uses its own app identifier and recreates the in-memory journal on launch. Entries you add or edit reset. The profile, language and font settings persist. Use the **Solo** scheme to test a persistent journal on an iPhone. Solo excludes the demo entry point and sample photo folder.

Seeded entry counts are illustrative. If Vision fails on a bundled demo image, the demo can use precomputed landmarks. See [how Memories works](../README.md#people-in-memories) before interpreting results.

## Optional photo import

To try composing a new entry, drag the JPG files from [Photos](Photos/) onto a running iPhone Simulator. You can also boot exactly one simulator and run this command from the repository root.

```sh
bash Demo/Import.command
```

Check the Photos app, reopen the journal's photo picker and select a photo. Importing again may create duplicates.
