# FSRS as an implementable, testable spec for the Spark Lingo Dart engine, and the L2 spacing evidence

All sources retrieved 2026-12-07. Code was read at fixed tags or SHAs:
- py-fsrs `v6.3.4`, released 2026-11-29, tag SHA cb8b14e5
- ts-fsrs `v6.0.1`, released 2026-11-22
- fsrs-rs `v7.0.0`, released 2026-11-10, SHA 47b8a16f; also the older commit 037345fd
- dart-fsrs `main` @ cd3df9cc (pub.dev `fsrs` 2.0.1)
- rs-fsrs `v1.2.1`
- srs-benchmark `main` @ 57c0b070
- awesome-fsrs wiki "The-Algorithm" (raw markdown)

No local repo files under `app/`, `content/` or `lib/engine` were opened.

## 1. FSRS versions: formulas, parameter counts, defaults, differences

### Takeaway
There are now two current versions.
- **FSRS-6:** 21 parameters, with a trainable forgetting-curve decay w20. Its intervals are in whole days and come from a closed-form formula. Its default array is the same in every reference implementation.
- **FSRS-7:** 34 parameters, with separate short- and long-term stability. Its intervals are fractional days and are found by solving numerically. It became the default model in fsrs-rs v7.0.0 (2026-11-10) and ts-fsrs v6.0.0. py-fsrs (v6.3.4) and the Dart package do not implement it.

**Recommendation (Inference):** implement **FSRS-6** in Stage 3. Treat FSRS-7 as a later, optional upgrade.

### Cited findings
**Version history (wiki):**
- FSRS v4 has 17 parameters, uses DECAY = −1 and FACTOR = 1/9, and sets S0(G) = w[G−1].
- FSRS-4.5 has 17 parameters and changes the forgetting curve to a power law with DECAY = −0.5 and FACTOR = 19/81.
- FSRS-5 has 19 parameters. It adds the same-day review formula S′ = S·e^(w17·(G−3+w18)) and linear damping of difficulty. Its mean-reversion target is D0(4), not D0(3).
- FSRS-6 has 21 parameters. Its same-day formula gains the factor S^(−w19), and its decay becomes trainable (w20).
- FSRS-7 has 34 parameters, 11 of them for the forgetting curve. It stores (S_long, S_short, D).

Sources: [wiki The-Algorithm (raw)](https://raw.githubusercontent.com/wiki/open-spaced-repetition/awesome-fsrs/The-Algorithm.md); [rendered](https://github.com/open-spaced-repetition/awesome-fsrs/wiki/The-Algorithm). The old fsrs4anki wiki page now says "This page has moved" ([old page](https://github.com/open-spaced-repetition/fsrs4anki/wiki/The-Algorithm)).

**FSRS-6 text in the wiki, verbatim:**
- "This version uses 21 parameters."
- S′(S,G) = S·e^(w17·(G−3+w18))·S^(−w19), and "In practice, we should ensure that SInc ≥ 1 when G ≥ 2."
- R(t,S) = (1 + factor·t/S)^(−w20), where factor = 0.9^(−1/w20) − 1 "to ensure R(S,S) = 90%."

The wiki's FSRS-6 section lists only the changes from FSRS-5. The other formulas are in its FSRS-5 section ([wiki raw](https://raw.githubusercontent.com/wiki/open-spaced-repetition/awesome-fsrs/The-Algorithm.md), sections "# FSRS-6" and "# FSRS-5").

**FSRS-6 default parameters (21 values):**
```
[0.212, 1.2931, 2.3065, 8.2956, 6.4133, 0.8334, 3.0194, 0.001, 1.8722, 0.1666, 0.796, 1.4835, 0.0614, 0.2629, 1.6483, 0.6014, 1.8729, 0.5425, 0.0912, 0.0658, 0.1542]
```
These values are identical in five places:
- [py-fsrs v6.3.4 `fsrs/scheduler.py` L31–54](https://github.com/open-spaced-repetition/py-fsrs/blob/v6.3.4/fsrs/scheduler.py), as `DEFAULT_PARAMETERS`, with `FSRS_DEFAULT_DECAY = 0.1542`
- [ts-fsrs v6.0.1 `packages/fsrs/src/models/fsrs-6/constants.ts`](https://github.com/open-spaced-repetition/ts-fsrs/blob/v6.0.1/packages/fsrs/src/models/fsrs-6/constants.ts), as `FSRS6_DEFAULT_WEIGHTS`
- [fsrs-rs v7.0.0 `src/inference_v6.rs` L1–26](https://github.com/open-spaced-repetition/fsrs-rs/blob/v7.0.0/src/inference_v6.rs), as `FSRS6_DEFAULT_PARAMETERS`
- the wiki
- the [py-fsrs README](https://github.com/open-spaced-repetition/py-fsrs)

**Normative FSRS-6 formulas (py-fsrs v6.3.4 `fsrs/scheduler.py`, read verbatim; G is Again=1, Hard=2, Good=3, Easy=4):**
- **L187–188:** `DECAY = -w[20]` and `FACTOR = 0.9 ** (1 / DECAY) - 1`.
- **L225–234, retrievability:**
  - It returns 0 if the card has no `last_review` or `stability`.
  - Otherwise `elapsed_days = max(0, (now - last_review).days)`, which is whole days, floored.
  - R = `(1 + FACTOR * elapsed_days / S) ** DECAY`.
- **L664–669, initial stability:** S0 = `w[G-1]`, clamped to at least `STABILITY_MIN = 0.001`.
- **L671–679, initial difficulty:** D0 = `w[4] - e^(w[5]*(G-1)) + 1`, clamped to [1, 10].
- **L681–697, next interval:**
  - Raw value: `(S / FACTOR) * (desired_retention ** (1 / DECAY) - 1)`.
  - Then `round()` to whole days, then `max(1)`, then `min(maximum_interval)`. The default `maximum_interval` is 36500.
- **L699–716, short-term (same-day) stability:**
  - SInc = `e^(w[17]*(G-3+w[18])) * S^(-w[19])`.
  - For Hard, Good and Easy, SInc is floored at 1.0.
  - S′ = S·SInc, clamped to at least 0.001.
- **L718–736, next difficulty:**
  - ΔD = `-w[6]*(G-3)`.
  - D′ = `D + (10-D)*ΔD/9`. This is the linear damping.
  - D″ = `w[7]*D0(Easy, unclamped) + (1-w[7])*D′`. This is the mean reversion toward D0(4).
  - D″ is clamped to [1, 10].
- **L768–785, stability after a lapse:**
  - The result is the smaller of two terms.
  - Long-term term: `w[11] * D^(-w[12]) * ((S+1)^w[13] - 1) * e^((1-R)*w[14])`.
  - Short-term term: `S / e^(w[17]*w[18])`.
- **L787–806, stability after a successful recall:**
  - S′ = `S * (1 + e^w[8] * (11-D) * S^(-w[9]) * (e^((1-R)*w[10]) - 1) * hardPenalty * easyBonus)`.
  - hardPenalty is w[15] for Hard, otherwise 1. easyBonus is w[16] for Easy, otherwise 1.
- **L738–766:** every next stability is clamped to at least 0.001.

Source for all of the above: [py-fsrs v6.3.4 scheduler.py](https://github.com/open-spaced-repetition/py-fsrs/blob/v6.3.4/fsrs/scheduler.py).

**Scheduler (state-machine) defaults in py-fsrs v6.3.4:**
- `desired_retention=0.9`
- `learning_steps` of 1 minute and 10 minutes
- `relearning_steps` of 10 minutes
- `maximum_interval=36500`
- `enable_fuzzing=True`
- `FUZZ_RANGES`: 2.5–7 days ±15%, 7–20 days ±10%, more than 20 days ±5%. Intervals under 2.5 days are not fuzzed.
- Parameter bounds `LOWER_BOUNDS_PARAMETERS` and `UPPER_BOUNDS_PARAMETERS` at L56–100. The bound on w20 is [0.1, 0.8].
- A review counts as "same-day" when `(now - last_review).days < 1`, meaning less than 24 hours, not a calendar-date change. Same-day reviews use short-term stability; other reviews use next stability.

Source: [py-fsrs v6.3.4 scheduler.py](https://github.com/open-spaced-repetition/py-fsrs/blob/v6.3.4/fsrs/scheduler.py). This was read from the code with the help of a summariser; the clamps and formulas above were checked against the printed source.

**Small differences between implementations:**
- ts-fsrs FSRS-6 has an upper bound on stability, `sMax: 36500`. Its bound on w17 and w18 depends on `FSRS6_W17_W18_CEILING = 2.0` ([ts-fsrs v6.0.1 fsrs-6/constants.ts](https://github.com/open-spaced-repetition/ts-fsrs/blob/v6.0.1/packages/fsrs/src/models/fsrs-6/constants.ts)).
- py-fsrs only has a lower bound on stability (0.001).

**FSRS-7:**
- Default parameters (34 values, from the wiki and [fsrs-rs v7.0.0 `src/inference_v7.rs` L1–5](https://github.com/open-spaced-repetition/fsrs-rs/blob/v7.0.0/src/inference_v7.rs)):
  ```
  [0.1104, 2.2395, 3.9221, 11.7841, 6.1686, 0.6457, 3.6807, 1.9795, 0.0, 1.3826, 0.7024, 0.5999, 0.8146, 0.6398, 1.0, 1.3207, 0.6707, 3.8668, 0.4416, 0.0934, 1.8631, 0.6162, 1.0869, 0.1567, 0.0801, 0.2421, 0.9464, 0.1433, 0.7145, 0.0, 0.5667, 0.3734, 0.5333, 0.3048]
  ```
- The same array is in [ts-fsrs v6.0.1 `models/fsrs-7/constants.ts`](https://github.com/open-spaced-repetition/ts-fsrs/blob/v6.0.1/packages/fsrs/src/models/fsrs-7/constants.ts), with the comment "fsrs-rs c9562d6: inference_v7.rs (also srs-benchmark FSRS7.init_w)".
- **Source conflict:** the "Default Parameters" block in the [srs-benchmark README @57c0b07](https://github.com/open-spaced-repetition/srs-benchmark/blob/57c0b0700c8a63cc7b68ffb9c8270271db8fd021/README.md) lists a different FSRS-7 array starting `0.041, 2.4175, 4.1283, 11.9709, …`. It has 35 values by my count. The wiki, fsrs-rs and ts-fsrs agree with each other; the README block looks stale.
- **How FSRS-7 works:**
  - The wiki says FSRS-7 "optimizes all its parameters jointly" and that "the interval solver then finds the interval", so there is no closed-form interval.
  - The ts-fsrs FSRS-7 interval code uses Newton iteration with a fallback to bisection, `MIN_T = 1/86400` (one second), and desired-retention bounds of 0.0001–0.9999.
  - Sources: [wiki raw](https://raw.githubusercontent.com/wiki/open-spaced-repetition/awesome-fsrs/The-Algorithm.md); [ts-fsrs fsrs-7 algorithm.spec.ts and constants.ts](https://github.com/open-spaced-repetition/ts-fsrs/tree/v6.0.1/packages/fsrs/src/models/fsrs-7).
- **Status in the libraries:**
  - ts-fsrs 6.0.0's changelog says "ts-fsrs v6 introduces FSRS-7, the default model for `DefaultScheduler`" and "select `version: 'FSRS-6'` to retain the previous model" ([ts-fsrs v6.0.1 CHANGELOG](https://github.com/open-spaced-repetition/ts-fsrs/blob/v6.0.1/packages/fsrs/CHANGELOG.md)).
  - In fsrs-rs v7.0.0, `DEFAULT_PARAMETERS` is the FSRS-7 array; the doc test reads `assert_eq!(FSRS::new(&DEFAULT_PARAMETERS)?.version(), ModelVersion::Fsrs7)` ([src/model.rs](https://github.com/open-spaced-repetition/fsrs-rs/blob/v7.0.0/src/model.rs)).

### Inferences
**Why FSRS-6 for Stage 3:**
1. Its defaults are the same in three independent official implementations, and its test vectors are repeated in py-fsrs, ts-fsrs and fsrs-rs.
2. The interval is a closed-form formula in whole days, which makes it simple to port and test exactly in Dart.
3. py-fsrs, the cleanest single-file reference and MIT-licensed, is FSRS-6 only.
4. FSRS-7 is less than a month old as the default, its defaults already conflict across official sources, and it needs a numerical solver plus a second stability field.

The benchmark gain from FSRS-7 (section 5) applies to per-user optimised parameters. With default parameters, which is what Spark Lingo would ship, "FSRS-7 default param." scores a log loss of 0.3620. That is worse than optimised FSRS-6 (0.3460). There is no published row for FSRS-6 with default parameters to compare it against.

**Data model:** store raw review logs (timestamp and grade per card). The memory state can then be recomputed later under FSRS-7, or with fitted parameters, without losing data.

### Gaps
- Whether Anki has shipped FSRS-7 to users was not checked.
- The full FSRS-7 equations (fast/slow mixture curve, the L term) were not transcribed. Only the structure is noted.
- An independent check of the wiki's FSRS-5 formula text was not repeated. The py-fsrs code above is the normative source.

## 2. Reference implementations: licence, version, and where the fixed-output tests are

### Takeaway
Use **py-fsrs v6.3.4 `tests/test_basic.py`** as the normative vector source, with tolerance 1e-4. Cross-check against **ts-fsrs v6.0.1 `packages/fsrs/src/legacy/__tests__/FSRS-6.test.ts`** and **fsrs-rs commit 037345fd `src/inference.rs` `test_memory_state`**.

The pub.dev `fsrs` package (dart-fsrs 2.0.1) is **not** a valid vector source. It uses an older, different FSRS-6 default array and so produces different expected outputs.

### Cited findings
**Licences and versions:**

| Repo | Licence | Version / FSRS model | Source |
|---|---|---|---|
| py-fsrs | MIT, "Copyright (c) 2022 Open Spaced Repetition" | v6.3.4 (2026-11-29), FSRS-6, 21 weights | [LICENSE](https://github.com/open-spaced-repetition/py-fsrs/blob/v6.3.4/LICENSE) |
| ts-fsrs | MIT, "Copyright (c) 2026 Open Spaced Repetition" | npm `ts-fsrs` 6.0.1; FSRS-7 by default, and FSRS-3 to FSRS-6 as model entries | [LICENSE](https://github.com/open-spaced-repetition/ts-fsrs/blob/v6.0.1/LICENSE) |
| fsrs-rs | BSD-3-Clause, "Copyright (c) 2023, Open Spaced Repetition" | v7.0.0 (2026-11-10), FSRS-7 default plus FSRS-6; includes the optimizer | [LICENSE](https://github.com/open-spaced-repetition/fsrs-rs/blob/v7.0.0/LICENSE) |
| rs-fsrs | MIT | v1.2.1, a scheduler only | GitHub API `license.spdx_id`; tests in [`src/tests.rs`](https://github.com/open-spaced-repetition/rs-fsrs/blob/v1.2.1/src/tests.rs). Its FSRS version was not verified. |
| fsrs-browser | BSD-3-Clause | v6.6.0 (WASM optimizer and scheduler) | GitHub API |
| dart-fsrs (pub.dev `fsrs`) | MIT | 2.0.1, published 2025-06-20. CHANGELOG says "2.0.0 – FSRS-6". | [LICENSE](https://github.com/open-spaced-repetition/dart-fsrs/blob/main/LICENSE), [CHANGELOG](https://github.com/open-spaced-repetition/dart-fsrs/blob/main/CHANGELOG.md) |
| srs-benchmark | **no licence file** (GitHub API `license: null`) | | [repo](https://github.com/open-spaced-repetition/srs-benchmark) |

**Fixed vectors in py-fsrs v6.3.4 [`tests/test_basic.py`](https://github.com/open-spaced-repetition/py-fsrs/blob/v6.3.4/tests/test_basic.py).** All use the default parameters.

- **`test_review_card` (L32–49):**
  - Scheduler: `Scheduler(enable_fuzzing=False)`. The default learning steps (1m, 10m) and relearning step (10m) are in force.
  - Start: `datetime(2022,11,29,12,30, tz=UTC)`.
  - Ratings: `G,G,G,G,G,G,Again,Again,G,G,G,G,G`. Each review happens exactly at `card.due`.
  - Interval = `(due - last_review).days`.
  - Expected: `[0, 2, 11, 46, 163, 498, 0, 0, 2, 4, 7, 12, 21]`.
  - `test_custom_scheduler_args` (L349–366) repeats the same expectation.
- **`test_memo_state` (L66–89):**
  - Scheduler: `Scheduler()`. Fuzz has no effect on S and D here because the review times are fixed.
  - Ratings: `Again, Good, Good, Good, Good, Good`, applied after adding day gaps `[0,0,1,3,8,21]`.
  - Expected: S ≈ **53.62691** and D ≈ **6.3574867** (abs 1e-4).
- **`test_repeated_correct_reviews` (L51–64):** 10 Easy reviews, each a microsecond apart. Expected: D == 1.0.
- **`test_stability_lower_bound` (L855–870):** 1000 Again reviews. Expected: S ≥ 0.001 throughout.
- **`test_same_day_hard_review_does_not_decrease_stability` (L872–882):** with `learning_steps=()`, a Hard review one minute after a Good keeps S unchanged.
- **Learning-step timing tests (L432–520):** for example, Hard on the first step is due after 330 s, and Again is due after 60 s.
- Other tests cover relearning, `test_maximum_interval`, and fuzz ranges.

**Cross-implementation vectors (same defaults):**
- **ts-fsrs v6.0.1 [`packages/fsrs/src/legacy/__tests__/FSRS-6.test.ts`](https://github.com/open-spaced-repetition/ts-fsrs/blob/v6.0.1/packages/fsrs/src/legacy/__tests__/FSRS-6.test.ts):**
  - `ivl_history` expects the same `[0, 2, 11, 46, 163, 498, 0, 0, 2, 4, 7, 12, 21]`.
  - Memory state with short-term enabled is **53.62691 / 6.3574867**. With `enable_short_term: false` it is **53.335106 / 6.3574867** (toBeCloseTo, 4 digits).
  - "first repeat" on a new card expects stability `[0.212, 1.2931, 2.3065, 8.2956]` and difficulty `[6.4133, 5.11217071, 2.11810397, 1]`. ts-fsrs rounds difficulty to 8 decimals, and Easy is clamped to 1. Scheduled days are `[0,0,0,8]`.
  - Retrievability at due for the Easy card is `0.9024733`.
- **fsrs-rs commit [037345fd `src/inference.rs`, `test_memory_state`](https://github.com/open-spaced-repetition/fsrs-rs/blob/037345fd57472ea392a6086f217b1c73a9fa171a/src/inference.rs):**
  - Asserts 53.62691 / 6.3574867 with `< 1e-4`.
  - With w17 = w18 = w19 = 0 it asserts 53.335106 / 6.3574867.
  - This is f32 arithmetic. The commit message is "update default parameters (#337)".
- **fsrs-rs v7.0.0 no longer carries these FSRS-6 vectors.**
  - `src/inference_v6.rs` only has `test_model_current_retrievability_matches_fsrs6_scalar` and an S90 test.
  - Most other tests need `tests/data/collection.anki21`, which is gitignored ([docs/TEST_FIXTURES.MD](https://github.com/open-spaced-repetition/fsrs-rs/blob/v7.0.0/docs/TEST_FIXTURES.MD)).

**FSRS-7 vectors, if needed later** ([ts-fsrs v6.0.1 `packages/fsrs/src/models/fsrs-7/algorithm.spec.ts`](https://github.com/open-spaced-repetition/ts-fsrs/blob/v6.0.1/packages/fsrs/src/models/fsrs-7/algorithm.spec.ts), test "matches FSRS-7 memory-state progression from fsrs-rs and benchmark"):
- Ratings: `Again, Good×5`, with gaps `[0,0,1,3,8,21]`.
- Expected (D, S, S_fast), rounded to 4 decimals:
  1. (6.1686, 0.1104, 0.0883)
  2. (6.1092, 0.1104, 0.0883)
  3. (6.0504, 0.9169, 44.4442)
  4. (5.9922, 3.5338, 193.5973)
  5. (5.9346, 10.186, 407.6265)
  6. (5.8775, 25.9857, 700.5589)
- The spec notes "fsrs-rs c9562d6 and srs-benchmark b4b0254 agree at four decimal places".
- [`model.spec.ts`](https://github.com/open-spaced-repetition/ts-fsrs/blob/v6.0.1/packages/fsrs/src/models/fsrs-7/model.spec.ts) has more reference histories and interval-inversion cases (tolerance max(1e-8, 2e-3·interval)).

**pub.dev `fsrs` (dart-fsrs) details:**
- Publisher: **none** (unverified uploader; `publisherId: null`).
- Version 2.0.1, 160/160 pub points, 23 likes, about 17k downloads in 30 days ([pub.dev API](https://pub.dev/api/packages/fsrs), [score](https://pub.dev/api/packages/fsrs/score)).
- Repo: one source file, `lib/fsrs.dart`, and one test file, `test/basic_test.dart`. The last commit was 2025-06-20 ("release v2.0.1"). 6 open issues ([repo @cd3df9cc](https://github.com/open-spaced-repetition/dart-fsrs/tree/cd3df9cc5e3021be4940fa2c7b9aa46ce99a565b)).
- **Its defaults differ:**
  ```
  [0.2172, 1.1771, 3.2602, 16.1507, 7.0114, 0.57, 2.0966, 0.0069, 1.5261, 0.112, 1.0178, 1.849, 0.1133, 0.3127, 2.2934, 0.2191, 3.0004, 0.7536, 0.3332, 0.1437, 0.2]
  ```
  This is from `lib/fsrs.dart` L15–37; the decay is 0.2, not 0.1542.
- **Its tests therefore expect different outputs:**
  - `test_review_card` expects `[0,4,14,45,135,372,0,0,2,5,10,20,40]`.
  - `test_memo_state` adds a **seventh** Good review and expects 49.4472 / 6.8271 ([test/basic_test.dart](https://github.com/open-spaced-repetition/dart-fsrs/blob/cd3df9cc5e3021be4940fa2c7b9aa46ce99a565b/test/basic_test.dart)).
- Its formulas match the FSRS-6 structure: short-term S^(−w19), forget min(…), and `_factor = pow(0.9, 1/_decay) - 1` (`lib/fsrs.dart` L444–445 and L893–1000).

### Inferences
- **Test plan for the Dart FSRS-6 engine (Stage 3):**
  1. Constants: the default array and the bounds.
  2. Initial S and D for each grade: [0.212, 1.2931, 2.3065, 8.2956] and D0 = [6.4133, ≈5.11217071, ≈2.11810397, 1 (clamped)].
  3. The `[0,2,11,46,163,498,0,0,2,4,7,12,21]` interval history. This requires matching py-fsrs's learning-step state machine (1m/10m, 10m relearning, fuzz off, floor of 24-hour elapsed days).
  4. 53.62691 / 6.3574867, and 53.335106 with w17–w19 set to 0.
  5. The S ≥ 0.001 loop.
  6. Same-day Hard does not lower S.
  7. Repeated Easy gives D = 1.
  8. R at due ≈ 0.9 (ts-fsrs gives 0.9024733 for the Easy card because the interval is rounded).
- If Spark Lingo uses its own learning-step design rather than py-fsrs's, test 3 no longer applies. Tests 1, 2, 4–7 still apply because they exercise only the memory model.
- Use Dart `double` (f64). Expect matches to py-fsrs at about 1e-6 or better. fsrs-rs is f32, which is why its tests use 1e-4.
- **Do not depend on pub.dev `fsrs` 2.0.1:**
  - It has no verified publisher.
  - It has had no release in about 18 months.
  - Its defaults disagree with every other official implementation.
  - It does not implement FSRS-7.

  Writing the engine ourselves, from py-fsrs formulas and vectors, is consistent with the owner's "rebuild, not port" rule because the sources are published, not the old app.

### Gaps
- rs-fsrs's FSRS version and the contents of its test vectors were not inspected.
- The test coverage percentage for dart-fsrs was not measured.

## 3. Optimizer (per-user fitting) outside Python/Rust, and minimum data

### Takeaway
Fitting exists in:
- Python: py-fsrs `[optimizer]` extra, which uses torch.
- Rust: fsrs-rs `compute_parameters`.
- WASM: fsrs-browser.
- Node: ts-fsrs binding packages (`@open-spaced-repetition/binding`, napi/wasip1 builds that include training tests).

There is no Dart-native optimizer. Practical minimums are about 512 reviews (py-fsrs) and 64 training items (fsrs-rs). Anki's manual warns about fewer than "a few hundred" reviews and suggests re-optimising monthly at most.

### Cited findings
- **py-fsrs:**
  - The optimizer is "optional", installed with `pip install "fsrs[optimizer]"` ([README](https://github.com/open-spaced-repetition/py-fsrs)).
  - `compute_optimal_parameters` returns `DEFAULT_PARAMETERS` if `num_reviews < mini_batch_size`, where `mini_batch_size = 512`.
  - `compute_optimal_retention` raises "at least 512 ReviewLog objects are required" ([py-fsrs v6.3.4 fsrs/optimizer.py L43, L250, L632–634](https://github.com/open-spaced-repetition/py-fsrs/blob/v6.3.4/fsrs/optimizer.py)).
- **fsrs-rs v7.0.0:**
  - `const MIN_ITEMS_TO_TRAIN: usize = 64`.
  - For FSRS-6, fewer than 8 items returns the defaults; fewer than 64 items only initialises S0 from first reviews.
  - For FSRS-7, it returns the defaults if the training set is under 64 items or every item has only one long-term review. The code comment reads "FSRS-7 has no parameter pre-training: it trains from the default parameters".
  - Source: [src/training.rs L44, L545–570, L845–855](https://github.com/open-spaced-repetition/fsrs-rs/blob/v7.0.0/src/training.rs). An "item" is one card's review history prefix, not one review.
- **Other platforms:**
  - fsrs-browser is described as "FSRS for the browser, including Optimizer and Scheduler", BSD-3-Clause, v6.6.0 ([repo](https://github.com/open-spaced-repetition/fsrs-browser)).
  - ts-fsrs v6.0.1 ships `packages/binding` (npm builds for android-arm64, darwin, linux) with `train.spec.ts` tests ([tree](https://github.com/open-spaced-repetition/ts-fsrs/tree/v6.0.1/packages/binding-test/src)).
- **Anki manual:**
  - "the optimizer requires several reviews to fine-tune the parameters".
  - Its health check flags a "Low number of reviews (less than a few hundred)".
  - "once every month is sufficient".
  - Source: [Anki manual, Deck Options › FSRS](https://docs.ankiweb.net/deck-options.html).

### Inferences
- Options for on-device fitting in Flutter:
  - fsrs-rs via `flutter_rust_bridge` or FFI (BSD-3, needs a notice).
  - fsrs-browser WASM on Flutter web only.
  - Server-side fitting on Supabase is not feasible with Deno edge functions unless a WASM build is used.
- All of these are architecture changes that need the owner's approval (CLAUDE.md: "Never change the stack or architecture without asking the owner first").
- For launch, default parameters are fine; per-user fitting is not required. Defer fitting until a learner has several hundred reviews.

### Gaps
- No maintained Dart FFI wrapper for fsrs-rs was found; it was not searched for specifically.
- fsrs-browser's FSRS-7 support was not checked.

## 4. Desired retention: recommended range and workload trade-off

### Takeaway
Default 0.90. The Anki manual advises staying below 0.97 because workload rises steeply above 0.90. Lower values cut reviews but mean more forgetting.

### Cited findings
- "The default is 90%, which offers a good balance of retention and workload." ([Anki manual, Deck Options › FSRS](https://docs.ankiweb.net/deck-options.html))
- "Higher retention leads to shorter intervals and more reviews per day." ([same](https://docs.ankiweb.net/deck-options.html))
- "Above 90% the workload increases very quickly, and above 97% the workload can be overwhelming." ([same](https://docs.ankiweb.net/deck-options.html))
- "we suggest you be conservative when adjusting this number, and recommend you keep it lower than 97%." ([same](https://docs.ankiweb.net/deck-options.html))
- py-fsrs defaults to `desired_retention=0.9` and offers `compute_optimal_retention`, which needs 512 or more logs ([py-fsrs v6.3.4](https://github.com/open-spaced-repetition/py-fsrs/blob/v6.3.4/fsrs/optimizer.py)).
- The srs-benchmark README notes that FSRS-7 "sched. penalties" address "extremely short intervals for same-day reviews at high (97-99%) desired retention and massive interval length jumps at low desired retention" ([srs-benchmark README @57c0b07](https://github.com/open-spaced-repetition/srs-benchmark/blob/57c0b0700c8a63cc7b68ffb9c8270271db8fd021/README.md)).

### Inferences
- Ship 0.90 fixed, or offer a small set of choices such as 0.85, 0.90 and 0.95.
- Desired retention is a predicted recall probability for a review card at its due date. It is not a proficiency level, and the UI should not present it as "you will remember 90%".

### Gaps
- No numeric workload-versus-retention curve was retrieved; the expertium.github.io pages were not fetched.

## 5. Benchmark evidence (srs-benchmark)

### Takeaway
On roughly 10k Anki users, with per-user optimised parameters, log loss ranks FSRS-7 (0.340) ahead of FSRS-6 (0.346), FSRS-5 (0.356) and FSRS-4.5 (0.363), with HLR at 0.469. FSRS-7 with default parameters scores 0.362. SM-2 is not in the README table; its per-user results file averages much worse (about 0.55–0.72).

This benchmark measures **calibration of recall prediction on Anki flashcard logs**. It does not measure language proficiency or learning gains.

### Cited findings
Source for this section: [srs-benchmark README @57c0b07](https://github.com/open-spaced-repetition/srs-benchmark/blob/57c0b0700c8a63cc7b68ffb9c8270271db8fd021/README.md).

**Dataset:**
- "10 thousand users who use Anki … ~727 million reviews" ([anki-revlogs-10k](https://huggingface.co/datasets/open-spaced-repetition/anki-revlogs-10k)).
- 9,999 collections and 349,923,850 reviews were evaluated in the main table, which excludes same-day reviews.
- The README says it "is designed to assess the predictive accuracy of various algorithms."

**Results without same-day reviews** (means ± 99% confidence interval):

| Algorithm | Parameters | Log loss | RMSE(bins) | AUC |
|---|---|---|---|---|
| FSRS-7 | 34 | 0.3401±0.0043 | 0.0634 | 0.7167 |
| FSRS-7 recency | 34 | 0.3370 | 0.0593 | |
| FSRS-rs | 21 | 0.3443 | 0.0635 | |
| FSRS-6 | 21 | 0.3460±0.0042 | 0.0653 | 0.7034 |
| FSRS-5 | 19 | 0.3561 | 0.0742 | |
| FSRS-7 default param. | 0 | 0.3620 | 0.0910 | |
| FSRS-4.5 | 17 | 0.3625 | 0.0764 | |
| FSRS v4 | 17 | 0.3726 | 0.0838 | |
| HLR (Duolingo) | 3 | 0.4694 | 0.1275 | 0.6369 |
| Ebisu v2 | | 0.4989 | 0.1627 | |
| LSTM (comparison) | 8869 | 0.3332 | | |
| GRU (comparison) | 503 | 0.3328 | | |

- With same-day reviews included, FSRS-7 scores 0.3206 and FSRS-6 0.3842. The README says FSRS-7 "is the only version that can give realistic predictions of probability of recall for same-day reviews".
- **SM-2:** not in the README tables. The per-user results file [`result/SM2.jsonl` @57c0b07](https://github.com/open-spaced-repetition/srs-benchmark/blob/57c0b0700c8a63cc7b68ffb9c8270271db8fd021/result/SM2.jsonl) has 9,999 users. **My own computation** from that file:
  - Unweighted mean: log loss 0.722, RMSE(bins) 0.203.
  - Weighted by review count: log loss 0.547, RMSE(bins) 0.148.

  The README's averaging method was not verified, so these figures may not be directly comparable to the table.

### Inferences
- Honest uses of the benchmark: "FSRS predicts flashcard recall more accurately than SM-2 and Duolingo's HLR in a public benchmark of Anki users."
- Claims the benchmark does not support:
  - that Spark Lingo learners learn more, faster or better;
  - transfer from Anki users to sentence-based language practice;
  - the accuracy of default parameters on a new population.

### Gaps
- There is no FSRS-6 default-parameters row in the README.
- No benchmark covers language-app sentence exercises.

## 6. L2 spacing evidence, and studies of FSRS or SM-2 on learner outcomes

### Takeaway
Spacing reliably helps L2 learning. Kim & Webb (2022) report a medium-to-large effect, with longer spacing better on delayed tests and equal versus expanding schedules equivalent. A 2026 classroom meta-analysis finds a smaller real-classroom spacing effect (g = 0.20). The searches run here found no controlled study of FSRS, or of SM-2 against FSRS, on language learning outcomes.

### Cited findings
**Kim & Webb (2022)**, "The Effects of Spaced Practice on Second Language Learning: A Meta-Analysis", *Language Learning* 72(1), doi:[10.1111/lang.12479](https://doi.org/10.1111/lang.12479). The abstract was read via [OpenAlex](https://api.openalex.org/works/doi:10.1111/lang.12479); the Wiley page returned 403. Verbatim from the abstract:
- "98 effect sizes from 48 experiments (N= 3,411)".
- "spacing had a medium‐to‐large effect on second language learning".
- "shorter spacing was as effective as longer spacing in immediate posttests but was less effective in delayed posttests than longer spacing".
- "equal and expanding spacing were statistically equivalent".
- Moderators: "learning target, number of sessions, type of practice, activity type, feedback timing, and retention interval".

**Ruitenburg, Goos, Lambert, Kirschner & Jarodzka (2026)**, *Educational Psychology Review*, doi:[10.1007/s10648-026-10225-5](https://doi.org/10.1007/s10648-026-10225-5). This is about authentic primary and secondary classrooms in general, not L2 specifically. Abstract via [OpenAlex](https://api.openalex.org/works/doi:10.1007/s10648-026-10225-5):
- "233 effect sizes from 53 studies (published 2006–2024) including 7,303 participants".
- Testing effect: g = 0.37.
- Spacing effect: g = 0.20, "moderated by … retention interval, the ISI/RI ratio".
- Interleaving: g = 0.40.

**Other relevant studies:**
- Latimier, Peyre & Ramus (2021), "A Meta-Analytic Review of the Benefit of Spacing out Retrieval Practice Episodes on Retention", *Educational Psychology Review*, doi:[10.1007/s10648-020-09572-8](https://doi.org/10.1007/s10648-020-09572-8). The abstract was not retrieved.
- Lo (2024), *ReCALL*, doi:[10.1017/s0958344024000053](https://doi.org/10.1017/s0958344024000053). With 60 EFL learners watching dual-subtitled videos, it found "evidence indicating the superiority of immediate repetitions over spaced repetitions" (abstract via [OpenAlex](https://api.openalex.org/works/doi:10.1017/s0958344024000053)). This is a counter-example showing that context matters.
- Kim & Webb (2023), "Does spaced practice have the same effects on different second language vocabulary learning activities? Fill-in-the-blanks versus flashcards", *Modern Language Journal*, doi:[10.1111/modl.12879](https://doi.org/10.1111/modl.12879). Only the title was retrieved.

### Inferences
**Honest product-claim wording (draft):**
- Acceptable: "Spark Lingo schedules reviews with FSRS, an open-source spaced-repetition algorithm. Research on second-language learning finds that spacing practice out over time improves long-term retention compared with cramming (Kim & Webb, 2022)."
- Acceptable: "FSRS estimates when you're likely to forget a sentence and brings it back around then."
- Avoid:
  - "scientifically proven to make you fluent";
  - "remember 90%";
  - "X% faster than Duolingo or Anki";
  - any learner-specific retention percentage the learner has not earned. This also follows CLAUDE.md's honesty rule.
- Showing a predicted retrievability to the learner should be labelled as an estimate from a model, or avoided.

### Gaps
- The effect sizes for the Kim & Webb subgroups (for example g = 1.27 for vocabulary with longer spacing, and g = 0.80 on delayed posttests) appeared only in search snippets and secondary citations. They are unverified and should not be quoted.
- No FSRS or SM-2 learner-outcome study (a randomised trial on proficiency) was found in the searches run here. This is not proof that none exists; the Semantic Scholar search was rate-limited (HTTP 429).

## 7. Licence compatibility for a closed-source app

### Takeaway
Spark Lingo may port the FSRS-6 formulas and use the default parameters and test vectors in a closed-source app, provided it keeps the MIT copyright and permission notice (py-fsrs, ts-fsrs) or the BSD-3 notice (fsrs-rs) in the app's open-source licences screen. srs-benchmark has no licence, so cite its numbers but do not copy its code or data files.

### Cited findings
- py-fsrs: MIT, "Copyright (c) 2022 Open Spaced Repetition" ([LICENSE @v6.3.4](https://github.com/open-spaced-repetition/py-fsrs/blob/v6.3.4/LICENSE)).
- ts-fsrs: MIT, "Copyright (c) 2026 Open Spaced Repetition" ([LICENSE @v6.0.1](https://github.com/open-spaced-repetition/ts-fsrs/blob/v6.0.1/LICENSE)).
- fsrs-rs: "BSD 3-Clause License, Copyright (c) 2023, Open Spaced Repetition" ([LICENSE @v7.0.0](https://github.com/open-spaced-repetition/fsrs-rs/blob/v7.0.0/LICENSE)).
- dart-fsrs: MIT ([LICENSE](https://github.com/open-spaced-repetition/dart-fsrs/blob/main/LICENSE)).
- srs-benchmark: GitHub API reports `"license": null` ([repo](https://github.com/open-spaced-repetition/srs-benchmark)).

### Inferences
- MIT and BSD-3 allow use, modification and redistribution in proprietary software, provided the copyright and licence notice are kept. BSD-3 also forbids using the authors' names to endorse the product. This is general knowledge of these standard licences, not legal advice.
- A clean Dart re-implementation of the math is low-risk. Add a NOTICE/licences entry crediting py-fsrs (MIT), because the parameter arrays and test vectors are taken from it.
- Do not imply endorsement by "Open Spaced Repetition".
- Take FSRS-7 defaults from fsrs-rs (BSD-3) or ts-fsrs (MIT), not from srs-benchmark, which has no licence.

### Gaps
- Whether a bare parameter array is copyrightable at all was not researched. Keeping the notice avoids the question.
