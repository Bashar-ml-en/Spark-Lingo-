---
name: content-pipeline
description: Build, check or change Spark Lingo course content from Tatoeba (tool/content/): fetching and archiving exports, filtering sentence pairs, audio licences, the shared text fold, yields reports. Use for any work on tool/content/, course files, credits or licences of content.
---

# Content pipeline

Course content is **selected, never written or edited**: every shipped sentence is the unedited text of a Tatoeba export we archived, credited to its owner, under a licence that allows commercial use (`docs/SPEC.md` sections 4 and 11; method in the Stage 4 research report, `reports/Spark Lingo Stage 4 content pipeline.md`, kept outside git).

## Sources (allow-list)
| Source | What | Licence accepted | Credit |
|---|---|---|---|
| Tatoeba weekly exports | sentences, direct links | CC BY 2.0 FR, CC0 1.0 | sentence owner + both sentence ids |
| Tatoeba audio | sentence clips | CC0 1.0, CC BY 4.0, CC BY-SA 4.0 (recorder's setting, per export) | recorder + licence |
| Lingua Libre (Commons) | word clips | CC0, CC BY, CC BY-SA (per file) | recorder + licence |
| Kaikki (Wiktionary) | glosses, separate file | CC BY-SA 4.0 | Wiktionary + dump date |
| CC-CEDICT, JMdict | glosses, separate file (only for a course that needs them) | CC BY-SA 4.0 | project + release date |

Anything else needs the owner's yes and a spec entry first. Nothing machine-written or machine-translated, ever.

## Commands (from `tool/content/`)
```bash
uv sync                                  # pinned deps (uv.lock)
uv run pytest                            # fixtures only, never the network
pyright                                  # strict; 1.1.414 (pinned in CI: .github/workflows/content.yml)
uv run spark-content fetch tur ind       # archive the current export (8 s between files)
uv run spark-content yields 2026-12-12 tur ind
uv run spark-content audio 2026-12-12 tur ind eng
uv run spark-content audio-sizes 2026-12-12 eng 50   # HEAD only, 8 s apart; sizes are live, not from the export
uv run spark-content gen-dart            # regenerate lib/engine/text/fold_tables.g.dart + golden
uv run spark-content lemmas 2026-12-12 tur eng   # analyse every filtered sentence: ranking, stability, gold sample (~5 min each)
uv run spark-content affixes 2026-12-12        # Turkish affix inventory + 300-token check sample (after lemmas)
uv run spark-content glosses 2026-12-12 2026-10-01 tur   # gloss coverage over the whole language (needs the Kaikki extract)
uv run spark-content goals 2026-12-12 goals/tr-en.topics.toml goals/tr-en.toml   # template for the owner; never overwrites
uv run spark-content course 2026-12-12 2026-10-01 goals/tr-en.toml   # course file + gloss file; stops while a goal is empty; also reads goals/tr-en.shelves.toml and goals/tr-en.words.toml
uv run spark-content review ../../assets/content/tr-en.db ../../docs/review/tr-en   # one numbered sheet per unit and reading shelf (two build codes), for the community
uv run spark-content answer ../../assets/content/tr-en.db answers/tr-en.tsv BUILD R01 native "1-25 ok; 7 problem: odd word order; 12 not sure"   # save one reply to one sheet
uv run spark-content correct ...   # same words as answer: replaces what this reader said for the numbers named, nothing else
uv run spark-content tally ../../assets/content/tr-en.db answers/tr-en.tsv   # checked, hold, remove, open
```
Kaikki extracts live in `~/.cache/spark-lingo/content/kaikki/<dump date>/`; `glosses.read` refuses a cut-off file. Goals, statements and phrases are drafted by you and approved by the owner (SPEC, 2026-12-30); mark a draft as a draft. Phrases only search: never write a sentence.

Community check (SPEC, 2026-12-31): save only replies people really gave, and only what they wrote: a number they did not name has no answer, and a problem without a reason stays a problem (ask why). `native` means they said yes to both questions on the sheet; otherwise do not save the reply. BUILD is on the sheet; a reply to an older build is saved against that build's course file (`git show <commit>:assets/content/tr-en.db`). `answers/tr-en.tsv` is committed and public: codes only, reasons shortened in your own words, never a name, link or contact; which code is whom stays out of the repository. Never edit the file by hand. Read what `answer` prints: "(new file)" after the first reply means a mistyped path. After a tally, put the sentences on hold or to remove into `rejected` in the goals file, and update the count in `docs/STATUS.md`.

Read the gold and check TSVs with `csv.QUOTE_NONE`: tokens can be a bare `"`. Archives and reports live in `~/.cache/spark-lingo/content/` (override with `SPARK_CONTENT_CACHE`), never in git. An archived export is immutable: builds read it, never the live URLs, and `exports.verify` re-checks every SHA-256.

## Rules when changing the pipeline
1. Write the failing test first with a fixture row shaped like the real export (tab-separated, no header, `\N` for null). Add a row for every new edge case you meet in real data.
2. Never strip, trim or normalise stored text. `fold` (Python `spark_content/fold.py`, Dart `lib/engine/text/fold.dart`) is for comparison only; both pass the same `GOLDEN` table. Change both together and rerun `gen-dart`.
3. Every filter counts its drops by reason; report yields with the export date.
4. Outside requests: generic User-Agent, no project name or contact detail; one request at a time with a pause. The Commons User-Agent needs a contact address the owner supplies.
5. Check analyser licences by their *training data and every bundled vector or model* (Stanza's taggers were ruled out by the CC BY-NC-SA CoNLL 2017 vectors); name every analyser and version. Turkish: zeyrek; English: simplemma (spec, 2026-12-16).
6. Words are settled once (`units.settled`): ranking, tokens and glosses all use the same word and the same two-letter code in `lemma_id`.
7. The course file's tables are described twice, in `course_db.py` and `lib/data/services/content_database.dart`: change both, raise both versions and rebuild `test/data/fixtures/`.
8. Course assets go under `assets/content/` with their SHA-256 in `assets/content/SHA256SUMS` (the old-app guard forbids only the old `content/*.json` folders and a bare `content/` asset line).

## Before asking the owner to commit
- `uv run pytest`, `pyright`, `flutter analyze`, `flutter test`. A course change also needs new review sheets and new `SHA256SUMS`.
- Read every sentence the build chose, unit by unit and shelf by shelf, with the word behind each token: the rules match words, not meaning. Move misses to `off_topic`, put misread words right in `goals/<course>.words.toml`, and remove corrections the build report lists as `corrections_unused` or `meanings_unused`.
- Run the `content-pipeline-reviewer` agent.
- Report measured numbers plainly, with the export date; never round up a yield.
