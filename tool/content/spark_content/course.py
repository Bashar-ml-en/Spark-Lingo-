"""Build one course from an archived export, its analysis, a dictionary and a goals file.

`prepare` settles every sentence's words and ranks them; `template` shows the
owner which topics the sentences can fill; `build` writes the course file and
the gloss file for exactly the words the course uses.
"""

from __future__ import annotations

import json
import tomllib
from collections import Counter
from collections.abc import Sequence
from dataclasses import dataclass
from pathlib import Path
from typing import Any, cast

from . import affixes, analysis, course_db, exports, filters, glosses, order, units
from .filters import Pair
from .fold import fold
from .lemmas import versions
from .order import Word, key


@dataclass(frozen=True)
class Prepared:
    code: str  # Tatoeba code of the language learned
    cue_code: str
    candidates: dict[int, units.Candidate]  # fit for a unit, with a translation
    pairs: dict[int, Pair]
    cues: dict[int, str]  # translations, folded
    ranking: order.Ranking
    rank_of: dict[int, int]
    left_out: Counter[str]


def prepare(folder: Path, rows: Path, code: str, dictionary: glosses.Dictionary) -> Prepared:
    english = code == exports.PARTNER
    if english:
        raise NotImplementedError("English as the language learned comes with its own goals file")
    pairs = course_db.one_translation(filters.select(folder, code).pairs)
    everything: list[order.Analysed] = []
    fit: dict[int, units.Candidate] = {}
    left_out: Counter[str] = Counter()
    for c in units.settled(affixes.read_rows(rows), dictionary):
        everything.append(order.Analysed(c.sentence_id, c.owner, c.words))
        if c.sentence_id in pairs:
            reason = units.why_not(c, code)
            if reason is None:
                fit[c.sentence_id] = c
            else:
                left_out[reason] += 1
    ranking = order.rank_lemmas(everything, analysis.CAP)
    return Prepared(
        code,
        exports.PARTNER,
        fit,
        pairs,
        {i: fold(p.english.text, exports.PARTNER) for i, p in pairs.items()},
        ranking,
        {i: max(ranking.rank[key(w)] for w in c.counted_words) for i, c in fit.items()},
        left_out,
    )


def fill(p: Prepared, goals: Sequence[units.Goal]) -> tuple[list[units.Unit], dict[str, object]]:
    made = units.fill(goals, p.candidates.values(), p.ranking, p.cues, p.code)
    return made, units.report(made, p.rank_of)


def read_topics(path: Path) -> list[units.Goal]:
    """Topics with suggested keywords; goals and statements may still be empty."""
    data = tomllib.loads(path.read_text(encoding="utf-8"))
    return [units.Goal(u["id"], u["level"], "", (), tuple(u["keywords"])) for u in cast(list[dict[str, Any]], data["unit"])]


def _quoted(text: str) -> str:
    return json.dumps(text, ensure_ascii=False)  # a TOML basic string too


def template(p: Prepared, topics: Sequence[units.Goal], note: str) -> str:
    """A goals file for a person to finish: each topic with the sentences it would get."""
    made, _ = fill(p, topics)
    support: Counter[str] = Counter()
    for c in p.candidates.values():
        if p.rank_of[c.sentence_id] <= units.MAX_RANK:
            support.update(t.id for t in topics if any(units.keyword(k, p.code) in units.findable(c, p.code) for k in t.keywords))
    out = [f"# {line}".rstrip() for line in note.strip().splitlines()]
    for u in made:
        out += ["", "", f"# {support[u.goal.id]} sentences could serve this topic; the unit would take these {len(u.taught)}:"]
        out += [f"#   {sid}  {p.pairs[sid].target.text}  =  {p.pairs[sid].english.text}" for sid in u.taught]
        out += [f"# and keep these {len(u.tasks)} unseen for the check at the end:"]
        out += [f"#   {sid}  {p.pairs[sid].target.text}  =  {p.pairs[sid].english.text}" for sid in u.tasks]
        out += ["[[unit]]", f"id = {_quoted(u.goal.id)}", f"level = {_quoted(u.goal.level)}", 'goal = ""', 'statements = ["", "", ""]', f"keywords = [{', '.join(_quoted(k) for k in u.goal.keywords)}]", "rejected = []"]
    return "\n".join(out) + "\n"


def build(p: Prepared, goals: Sequence[units.Goal], dictionary: glosses.Dictionary, source: glosses.Source, out: Path, export_date: str) -> dict[str, object]:
    """Writes <course>.db and <course>-glosses.db into `out` and reports on both."""
    made, report = fill(p, goals)
    course_id = f"{dictionary.lang}-en"
    out.mkdir(parents=True, exist_ok=True)
    meta = {
        "course_id": course_id,
        "export_date": export_date,
        "dictionary_dump": source.dump_date,
        "dictionary_sha256": source.sha256,
        "analysers": json.dumps(versions(), sort_keys=True),
        "contributor_cap": str(analysis.CAP),
        "source": "Tatoeba (tatoeba.org)",
    }
    report["files"] = {"course": course_db.write(out / f"{course_id}.db", dictionary.lang, made, p.candidates, p.pairs, p.ranking, meta)}
    words: Counter[Word] = Counter(w for u in made for sid in [*u.taught, *u.tasks] for w in p.candidates[sid].counted_words)
    report["glosses"] = glosses.write_db(out / f"{course_id}-glosses.db", dictionary.lang, "en", words, dictionary, source)
    report["left_out"] = dict(p.left_out)
    return report
