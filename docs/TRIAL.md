# Phone trial: the owner's run

This run was the gate between M1 and M2 (`docs/STATUS.md`), and is repeated with each new trial. About 25 minutes, most of it waiting. Do every step in order. If one fails, stop, take a screenshot and note the step number: the fault is fixed, a new numbered build is made, and the **whole** run is repeated.

| | Do this | It passes when |
|---|---|---|
| 1 | Note the build (for example trial-2), phone model and Android version | |
| 2 | If trial-1, trial-2 or trial-3 is on the phone, uninstall it first (this erases its progress). From trial-4 on, install over the last one, and your progress stays. Download the APK and install it. Android warns that it is not from a store: that is expected. *App not installed* means that an older test build is still on the phone. Screenshot any other warning | *Spark Lingo* is on the phone |
| 3 | Open the app. From trial-4 on: press *Start*, then *Continue*. The first lesson opens; close it with the X. Scroll Today | *Spark Lingo* with a seedling, then *Choose your course* with English and Turkish, then the lesson. Today opens, *Review* cannot be pressed yet, no text runs under the phone's clock, and the clock can be read. If old progress is there, Android restored it from a backup: Settings > Apps > Spark Lingo > Storage > Clear data, then open it again |
| 4 | Turn on airplane mode | |
| 5 | Press *Start a lesson*. Answer the five questions. The lesson is only half done here, so go on | Each shows *Right.*, or marks the right meaning |
| 6 | Now build the five sentences from tiles. On *İyi akşamlar*, build it wrong once, on purpose | The app marks where to look and lets you try again |
| 7 | Finish the lesson and note the time. From trial-4 on, *Your week* opens: leave it on 4 and press *Continue* | *Lesson done*, "You answered 5 sentences this session". Back on Today, **at once**, it says *This week: 1 of 4* and *Sentences started: 5 of 20*. If it says 0 of 20, take a screenshot before you do anything else |
| 8 | Close the app fully: swipe it away in the list of recent apps. Open it again | It still says 1 of 4 and 5 of 20 |
| 9 | Lock the phone and wait at least 11 minutes. Do not change the clock | |
| 10 | Open the app | *Review* can be pressed, with 5 sentences to review |
| 11 | Do the review, then at once close the app fully and open it once more | "Nothing to review right now." is there. About ten minutes later the sentence you got wrong comes back: that is right |
| 12 | Only if You has *Save a backup*. Press it and save the file in Downloads. Open Files: the file is there and is not empty (0 B). Then erase the app's progress: Settings > Apps > Spark Lingo > Storage > Clear data. Open the app: it starts from zero, with *Start*. Press *Start*, *Continue*, close the lesson with the X and open You. Press *Restore a backup*, choose the file, *Restore* | *Backup saved.*, then *Backup restored.* Today says 1 of 4 and 5 of 20 again. If the file is missing or empty, stop **before** you clear the data |
| 13 | Turn airplane mode off. Write *pass*, or the step that failed | |

**Known before you start, so not a failure:** in trial-2 only, *Merhaba*, *Selam* and *Günaydın* show a single tile, which gives the answer away. From trial-3 on they show four; a single tile is then a failure. The Read and Progress tabs say they are not built yet. There is no sound.

**What a pass proves:** this build works on this phone. It does not prove that it works on every Android phone, or that a new learner finds it clear. For that, three to five people with different phones try it later.

**Always a failure, however small it looks:** an answer that is lost or changed, a crash, or a number that is not true.

The app's side of this run is replayed by `test/journey/learner_journey_test.dart`; only the phone can prove the rest.

## Results

| Date | Build | Phone, Android | Result | Step and note |
|---|---|---|---|---|
| 2026-12-31 to 2027-01-01 | trial-2 | not noted yet | **pass**, reported by the owner | Installed after trial-1 was removed; Today opens. Text scrolls under the clock (fixed for trial-4). Today showed 1 of 4 with 0 of 20 started at 8:39 pm; on 2027-01-01 it shows 5 of 20 for the finished lesson, so no answer was lost. Not known: whether the lesson was finished after that screenshot, or Today showed an old number for a while. Ten replays never showed an old number |
