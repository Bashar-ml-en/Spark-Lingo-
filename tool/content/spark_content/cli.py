"""uv run spark-content <command>

  fetch LANG...           archive the current Tatoeba export for LANG and English
  yields DATE LANG...     filter pairs and write the drops/yields report
  audio DATE LANG...      usable clips of each LANG course, on its kept pairs (both sides)
  audio-sizes DATE LANG [N]  size N usable clips (default 50) by HEAD requests
  lemmas DATE LANG...     analyse every filtered sentence; ranking, stability, gold sample
  affixes DATE            Turkish affix inventory and a 300-token check sample (after lemmas)
  gen-dart                write the Dart fold tables and golden cases
"""

from __future__ import annotations

import json
import os
import sys
from pathlib import Path

from . import affixes, analysis, audio, exports, filters, fold

CACHE = Path(os.environ.get("SPARK_CONTENT_CACHE", Path.home() / ".cache" / "spark-lingo" / "content"))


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
    elif command == "gen-dart":
        root = Path(__file__).resolve().parents[3]
        fold.write_dart(root)
    else:
        print(__doc__)
        return 2
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
