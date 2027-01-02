"""uv run spark-content <command>

  fetch LANG...           archive the current Tatoeba export for LANG and English
  yields DATE LANG...     filter pairs and write the drops/yields report
  audio DATE LANG...      usable clips of each LANG course, on its kept pairs (both sides)
  audio-sizes DATE LANG [N]  size N usable clips (default 50) by HEAD requests
  lemmas DATE LANG...     analyse every filtered sentence; ranking, stability, gold sample
  affixes DATE            Turkish affix inventory and a 300-token check sample (after lemmas)
  glosses DATE DUMP LANG  gloss file and missing words for one side (tur or eng), after lemmas
  goals DATE TOPICS OUT   a goals file to finish by hand: each topic with its sentences (Turkish)
  course DATE DUMP GOALS  the course file and its gloss file, from a finished goals file and, next to it,
                          X.shelves.toml (reading shelves) and X.words.toml (corrected words)  (Turkish)
  review COURSE FOLDER    numbered sheets of a course file's sentences, one per unit and shelf, for people to check
  answer COURSE FILE BUILD READER native SAID   save one reply: "1-25 ok; 7 problem: odd word order; 12 not sure"
  correct ... (as answer)                       replace what this reader said for these numbers only
  tally COURSE FILE       how many sentences are community-checked, on hold, to remove or open
  gen-dart                write the Dart fold tables and golden cases
"""

from __future__ import annotations

import json
import os
import sys
from pathlib import Path

from . import affixes, analysis, audio, corrections, course, exports, filters, fold, glosses, review, shelves, units

CACHE = Path(os.environ.get("SPARK_CONTENT_CACHE", Path.home() / ".cache" / "spark-lingo" / "content"))


_KAIKKI = "https://kaikki.org/dictionary/"
# Tatoeba code -> file, URL, two-letter code, gloss language, name credited.
GLOSS_SOURCES = {
    "tur": ("kaikki.org-dictionary-Turkish.jsonl", _KAIKKI + "Turkish/kaikki.org-dictionary-Turkish.jsonl", "tr", "en", "English Wiktionary, extracted by Kaikki (wiktextract)"),
    "eng": ("tr-extract.jsonl.gz", _KAIKKI + "downloads/tr/tr-extract.jsonl.gz", "en", "tr", "Turkish Wiktionary, extracted by Kaikki (wiktextract)"),
}


def _exports() -> Path:
    return CACHE / "exports"


def _report(name: str, data: object) -> Path:
    out = CACHE / "reports" / name
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps(data, indent=1, sort_keys=True, ensure_ascii=False) + "\n", encoding="utf-8")
    return out


def main(argv: list[str] | None = None) -> int:
    args = sys.argv[1:] if argv is None else argv
    if not args:
        print(__doc__)
        return 2
    command, rest = args[0], args[1:]
    if command in ("yields", "audio", "audio-sizes", "lemmas") and len(rest) < 2 or command == "fetch" and not rest:
        print(__doc__)
        return 2
    if command == "fetch":
        folder = exports.fetch(rest, _exports(), exports.HttpTransport())
        print(folder)
    elif command == "yields":
        date, langs = rest[0], rest[1:]
        result = [filters.select(_exports() / date, lang).summary() for lang in langs]
        print(_report(f"yields-{date}.json", result))
        print(json.dumps(result, indent=1, ensure_ascii=False))
    elif command == "audio":
        date, langs = rest[0], rest[1:]
        folder = _exports() / date
        english = audio.registry(folder, exports.PARTNER)
        result = [audio.course_summary(folder, lang, english) for lang in langs if lang != exports.PARTNER]
        print(_report(f"audio-{date}.json", result))
        print(json.dumps(result, indent=1, ensure_ascii=False))
    elif command == "audio-sizes":
        date, lang = rest[0], rest[1]
        if len(rest) > 2 and not (rest[2].isdigit() and int(rest[2]) >= 1):
            print(__doc__)
            return 2
        n = int(rest[2]) if len(rest) > 2 else 50
        result = audio.sample_sizes(audio.registry(_exports() / date, lang), n, exports.HttpTransport(head_pause_seconds=8.0))
        print(_report(f"audio-sizes-{date}-{lang}.json", result))
        print(json.dumps(result, indent=1, ensure_ascii=False))
    elif command == "lemmas":
        date, langs = rest[0], rest[1:]
        for lang in langs:
            result = analysis.run(_exports() / date, lang, CACHE / "analysis" / date)
            print(_report(f"lemmas-{date}-{lang}.json", result))
    elif command == "affixes":
        if not rest:
            print(__doc__)
            return 2
        date = rest[0]
        rows = CACHE / "analysis" / date / f"analysis-{date}-tur.jsonl"
        print(_report(f"affixes-{date}-tur.json", affixes.inventory(affixes.read_rows(rows))))
        sample = CACHE / "analysis" / date / f"affix-check-{date}-tur.tsv"
        with sample.open("w", encoding="utf-8") as f:
            f.write("sentence_id\tsurface\tlemma\tsegmentation\tverdict\tnote\n")
            for sid, surface, lemma, seg in affixes.check_sample(affixes.read_rows(rows)):
                f.write(f"{sid}\t{surface}\t{lemma}\t{seg}\t\t\n")
        print(sample)
    elif command == "glosses":
        if len(rest) != 3 or rest[2] not in GLOSS_SOURCES:
            print(__doc__)
            return 2
        date, dump, lang = rest
        file, url, code, gloss_lang, name = GLOSS_SOURCES[lang]
        extract = CACHE / "kaikki" / dump / file
        dictionary = glosses.read(extract, code)
        rows = CACHE / "analysis" / date / f"analysis-{date}-{lang}.jsonl"
        words, derived = glosses.count_words(affixes.read_rows(rows), dictionary)
        out = CACHE / "glosses" / f"glosses-{code}-{gloss_lang}-{date}.db"
        out.parent.mkdir(parents=True, exist_ok=True)
        source = glosses.Source(name, url, dump, exports.sha256_of(extract))
        result = glosses.write_db(out, code, gloss_lang, words, dictionary, source)
        result["derived_words"] = [[*k, n] for k, n in derived.most_common()]
        print(out)
        print(_report(f"glosses-{date}-{code}-{gloss_lang}.json", result))
    elif command == "goals":
        if len(rest) != 3:
            print(__doc__)
            return 2
        date, topics, target = rest
        if Path(target).exists():
            print(f"{target} exists: it may hold written goals, so it is never overwritten")
            return 1
        # Words are counted by their roots here; the dictionary only refines them in `course`.
        ready = course.prepare(_exports() / date, CACHE / "analysis" / date / f"analysis-{date}-tur.jsonl", "tur", glosses.Dictionary("tr"))
        note = (Path(topics).with_suffix(".note.txt")).read_text(encoding="utf-8")
        Path(target).write_text(course.template(ready, course.read_topics(Path(topics)), note), encoding="utf-8")
        print(target)
    elif command == "course":
        if len(rest) != 3:
            print(__doc__)
            return 2
        date, dump, goals_file = rest
        try:  # first: an unfinished file stops before the long work
            goals = units.read_goals(Path(goals_file))
            shelves_file, words_file = (Path(goals_file).with_suffix(f".{kind}.toml") for kind in ("shelves", "words"))
            plans, rejected = shelves.read(shelves_file, [g.id for g in goals]) if shelves_file.exists() else ([], frozenset[int]())
        except units.GoalsIncomplete as e:
            print(f"{goals_file} is not finished:\n  " + str(e).replace("; ", "\n  "))
            return 1
        except shelves.PlansUnclear as e:
            print(f"the shelves are not clear: {e}")
            return 1
        file, url, code, _, name = GLOSS_SOURCES["tur"]
        extract = CACHE / "kaikki" / dump / file
        dictionary = glosses.read(extract, code)
        try:
            fixes = corrections.read(words_file, dictionary) if words_file.exists() else None
        except corrections.CorrectionUnclear as e:
            print(f"{words_file}: {e}")
            return 1
        ready = course.prepare(_exports() / date, CACHE / "analysis" / date / f"analysis-{date}-tur.jsonl", "tur", dictionary)
        out = CACHE / "courses" / date
        result = course.build(ready, goals, dictionary, glosses.Source(name, url, dump, exports.sha256_of(extract)), out, date, plans, rejected, fixes)
        print(out)
        print(_report(f"course-{date}-{code}-en.json", result))
    elif command == "review":
        if len(rest) != 2:
            print(__doc__)
            return 2
        try:
            review.write_sheets(Path(rest[0]), Path(rest[1]))
        except (review.Unclear, OSError) as e:
            print(f"not written: {e}")
            return 1
        print(rest[1])
    elif command in ("answer", "correct"):
        if len(rest) != 6:
            print(__doc__)
            return 2
        source, file = Path(rest[0]), Path(rest[1])
        try:
            new = review.reply(source, *rest[2:])
            fresh = not file.exists()
            gone = review.add(file, new, replace=command == "correct")
        except (review.Unclear, OSError, UnicodeEncodeError) as e:
            print(f"not saved: {e}")
            return 1
        said = ", ".join(f"{sum(a.answer == kind for a in new)} {kind}" for kind in ("ok", "problem", "not sure"))
        print(f"{rest[3]}: {said}, in {file}{' (new file)' if fresh else ''}")
        for a in gone:
            print(f"  {a.sentence} was: {a.answer}{': ' + a.note if a.note else ''}")
    elif command == "tally":
        if len(rest) != 2:
            print(__doc__)
            return 2
        if not Path(rest[1]).exists():
            print(f"{rest[1]} does not exist")
            return 1
        try:
            print(review.report(Path(rest[0]), Path(rest[1])))
        except review.Unclear as e:
            print(f"not counted: {e}")
            return 1
    elif command == "gen-dart":
        root = Path(__file__).resolve().parents[3]
        fold.write_dart(root)
    else:
        print(__doc__)
        return 2
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
