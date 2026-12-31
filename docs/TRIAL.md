# Phone trial: the owner's run

This run is the gate between M1 and M2 (`docs/STATUS.md`). About 25 minutes, most of it waiting. Do every step in order. If one fails, stop, take a screenshot and note the step number: the fault is fixed, a new numbered build is made, and the **whole** run is repeated.

| | Do this | It passes when |
|---|---|---|
| 1 | Note the build (for example trial-2), phone model and Android version | |
| 2 | Uninstall any older test build, download the APK and install it. Android warns that it is not from a store: that is expected. *App not installed* means that an older test build is still on the phone. Screenshot any other warning | *Spark Lingo* is on the phone |
| 3 | Open the app | Today opens, and *Review* cannot be pressed yet. If old progress is there, Android restored it from a backup: Settings > Apps > Spark Lingo > Storage > Clear data, then open it again |
| 4 | Turn on airplane mode | |
| 5 | Press *Start a lesson*. Answer the five questions. The lesson is only half done here, so go on | Each shows *Right.*, or marks the right meaning |
| 6 | Now build the five sentences from tiles. On *İyi akşamlar*, build it wrong once, on purpose | The app marks where to look and lets you try again |
| 7 | Finish the lesson and note the time | *Lesson done*, "You answered 5 sentences this session" |
| 8 | Close the app fully: swipe it away in the list of recent apps. Open it again | *This week* still says 1 of 4 |
| 9 | Lock the phone and wait at least 11 minutes. Do not change the clock | |
| 10 | Open the app | *Review* can be pressed, with 5 sentences to review |
| 11 | Do the review, then at once close the app fully and open it once more | "Nothing to review right now." is there. About ten minutes later the sentence you got wrong comes back: that is right |
| 12 | Turn airplane mode off. Write *pass*, or the step that failed | |

**Known before you start, so not a failure:** in trial-2 only, *Merhaba*, *Selam* and *Günaydın* show a single tile, which gives the answer away. From trial-3 on they show four; a single tile is then a failure. The Read, Progress and You tabs say they are not built yet. There is no sound.

**What a pass proves:** this build works on this phone. It does not prove that it works on every Android phone, or that a new learner finds it clear. For that, three to five people with different phones try it later.

**Always a failure, however small it looks:** an answer that is lost or changed, a crash, or a number that is not true.

The app's side of this run is replayed by `test/journey/learner_journey_test.dart`; only the phone can prove the rest.

## Results

| Date | Build | Phone, Android | Result | Step and note |
|---|---|---|---|---|
| 2026-12-31 | trial-2 | not noted yet | not finished | Installed after trial-1 was removed; Today opens. Text scrolls under the clock (fixed for trial-3). **Open question:** Today showed 1 of 4 with 0 of 20 started, and the owner says they finished a lesson. Ten replays of a finished lesson on the trial-2 code, with taps on the real screens and the app left at different moments, all showed 5 of 20. A finished trial-1 lesson read by trial-2 (simulated) shows exactly what the phone showed. Android's source refuses a backup from an app signed with another key, so how trial-1's answers could have stayed is not known |
