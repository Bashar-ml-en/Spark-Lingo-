"""A numbered sheet of a course's sentences, for people who speak the language.

A reader answers with a number ("7 is odd"). A sentence two people flag goes into
`rejected` in the goals file and the course is built again (docs/SPEC.md section 11).
The numbers follow the course order, so they belong to one build only.
"""

from __future__ import annotations

import sqlite3
from pathlib import Path

HEAD = """# Sentences to check: {course}

Built from the Tatoeba export of {date}. Status: **not checked by the community yet**.

Is a sentence wrong, odd, unkind, or not what its English says? Answer with its
number and a word on why: "7 is odd". When two people flag a sentence, it leaves
the course. The numbers change with every build; the Tatoeba numbers do not.

Sentences and translations: [Tatoeba](https://tatoeba.org) volunteers, CC BY 2.0 FR
or CC0 1.0, unedited. Goals: drafted by AI, waiting for the owner's approval.
"""


def cell(text: str) -> str:
    return text.replace("|", "\\|").replace("\n", " ")


def _source(sentence_id: int, author: str) -> str:
    return f"[{sentence_id}](https://tatoeba.org/sentences/show/{sentence_id}) {cell(author)}"


def sheet(course: Path) -> str:
    """The whole course as Markdown: each unit's taught sentences, then those kept for its check."""
    with sqlite3.connect(f"file:{course}?mode=ro", uri=True) as db:
        meta = dict(db.execute("SELECT key, value FROM meta"))
        out = [HEAD.format(course=meta["course_id"], date=meta.get("export_date", "not known"))]
        n = 0
        for unit, level, goal in db.execute("SELECT id, level, goal FROM unit ORDER BY n").fetchall():
            out += [f"## {unit}: {goal} ({level})", ""]
            out += [f"- {s}" for (s,) in db.execute("SELECT text FROM statement WHERE unit_id = ? ORDER BY n", (unit,))]
            for role, title in (("teach", "Taught, in this order"), ("task", "Kept unseen for the check at the end")):
                rows = db.execute(
                    "SELECT i.id, i.text, i.author, i.translation_id, i.translation, i.translation_author"
                    " FROM unit_item u JOIN item i ON i.id = u.item_id WHERE u.unit_id = ? AND u.role = ? ORDER BY u.n",
                    (unit, role),
                ).fetchall()
                if not rows:
                    continue
                out += ["", f"**{title}**", "", "| No. | Sentence | English | Source | English source |", "|---|---|---|---|---|"]
                for sid, text, author, tid, english, translator in rows:
                    n += 1
                    out.append(f"| {n} | {cell(text)} | {cell(english)} | {_source(sid, author)} | {_source(tid, translator)} |")
            out.append("")
    return "\n".join(out)
