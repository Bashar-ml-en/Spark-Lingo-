"""The community check: numbered sheets, the replies to them, and the count.

The rule (docs/SPEC.md, 2026-12-31): a sentence is community-checked when at least
three native readers answered for it, none has a problem with it and at least two say
OK. One problem with a reason puts it on hold, a second removes it. A problem without
a reason yet keeps it open. A sentence nobody answered for is open, never approved.

The sentences of the units and those of the reading shelves are two parts: each has
its own sheets, build code and count, so a change to a shelf never makes a unit sheet
out of date. Sheet numbers follow the course order, so they belong to one build only. Answers are
saved under the Tatoeba numbers and a hash of both texts: when either text changes,
the old answers stop counting. The answers file is public with the project: it holds
reader codes and short reasons, never a name or a contact.
"""

from __future__ import annotations

import hashlib
import os
import re
import sqlite3
from dataclasses import astuple, dataclass
from pathlib import Path

READERS = 3
OKS = 2
STATUSES = ("checked", "hold", "remove", "open")
LANGUAGES = {"tr": "Turkish"}
PARTS = ("units", "shelves")
FIELDS = ("reader", "sentence", "translation", "texts", "answer", "note")
NOTE_LENGTH = 80

SHEET = """# {language} sentences {first} to {last}: {unit}

{kind} {number} of {total}, build `{code}`, from the Tatoeba export of {date}.

**Who can help:** people who grew up speaking {language} and read English well.
It is for a language app that is still being built.

For each sentence, please answer:

- **OK**: a {language} speaker would say this, and the English means the same.
- **Problem**: a {language} speaker would not say it, or the English means something
  else, or it is rude or unkind. Please add a few words on why.
- **Not sure**.

You can stop at any number. A sentence you do not name has no answer from you, and
that is fine. Copy this and fill it in:

> {kind} {number}, build {code}.
> I grew up speaking {language}: yes / no. I read English well: yes / no.
> OK (numbers): ___
> Problem (number and why): ___
> Not sure (numbers): ___

Your answers are kept with this public project under a code such as R01, with your
reasons shortened, and never with your name.

{about}
"""

CREDIT = """
Sentences and translations: [Tatoeba](https://tatoeba.org) volunteers, CC BY 2.0 FR
or CC0 1.0, unedited. Goals: drafted by AI.
"""

INDEX_MARK = "<!-- Written by `spark-content review`; do not edit. -->"

INDEX = INDEX_MARK + """
# {language} sentences to check

Course {course}, build `{code}`, from the Tatoeba export of {date}: {count} sentences
on {total} sheets. How many are checked so far is in `docs/STATUS.md`.

A sentence is community-checked when at least three people who grew up speaking
{language} and read English well answered for it, none has a problem with it and at
least two say OK. One problem with a reason puts it on hold; a second removes it.

| Sheet | Sentences | Can-do goal |
|---|---|---|
"""

SHELF_INDEX = """
## Reading shelves

Build `{code}`: {count} more sentences on {total} sheets, for reading only. They are
counted apart from the sentences above, by the same rule.

| Sheet | Sentences | Shelf |
|---|---|---|
"""


class Unclear(ValueError):
    """Something that cannot be saved or counted as it stands; nothing was written."""


@dataclass(frozen=True)
class Row:
    """One sentence of a course, with its number on the sheets."""

    number: int
    unit: str
    role: str
    sentence: int
    text: str
    author: str
    translation: int
    english: str
    translator: str

    @property
    def texts(self) -> str:
        return hashlib.sha256(f"{self.text}\n{self.english}".encode()).hexdigest()[:12]


@dataclass(frozen=True)
class Answer:
    reader: str
    sentence: int
    translation: int
    texts: str
    answer: str
    note: str


def _open(course: Path) -> sqlite3.Connection:
    return sqlite3.connect(f"file:{course}?mode=ro", uri=True)


def rows(course: Path, part: str = "units") -> list[Row]:
    """Every sentence of one part in course order: each unit's taught sentences, then those
    kept for its check; or each shelf's, numbered on from the last one of the units."""
    item = "i.id, i.text, i.author, i.translation_id, i.translation, i.translation_author"
    with _open(course) as db:
        if part == "units":
            first = 1
            found = db.execute(
                f"SELECT u.id, m.role, {item} FROM unit u JOIN unit_item m ON m.unit_id = u.id JOIN item i ON i.id = m.item_id"
                " ORDER BY u.n, m.role = 'task', m.n"
            ).fetchall()
        else:
            first = db.execute("SELECT count(*) + 1 FROM unit_item").fetchone()[0]
            found = db.execute(
                f"SELECT s.id, 'read', {item} FROM shelf s JOIN shelf_item m ON m.shelf_id = s.id JOIN item i ON i.id = m.item_id"
                " ORDER BY s.n, m.n"
            ).fetchall()
    return [Row(n, *r) for n, r in enumerate(found, first)]


def build_code(course: Path, part: str = "units") -> str:
    """Six letters and digits that change when any number on the sheets of this part would mean something else."""
    lines = "\n".join(f"{r.number} {r.sentence} {r.translation} {r.texts}" for r in rows(course, part))
    return hashlib.sha256(lines.encode()).hexdigest()[:6]


def cell(text: str) -> str:
    return text.replace("|", "\\|").replace("\n", " ")


def _source(sentence_id: int, author: str) -> str:
    return f"[{sentence_id}](https://tatoeba.org/sentences/show/{sentence_id}) {cell(author)}"


def sheets(course: Path) -> dict[str, str]:
    """One Markdown sheet per unit and per reading shelf, by file name, and README.md listing them."""
    with _open(course) as db:
        meta = dict(db.execute("SELECT key, value FROM meta"))
        units = db.execute("SELECT id, level, goal FROM unit ORDER BY n").fetchall()
        statements = db.execute("SELECT unit_id, text FROM statement ORDER BY unit_id, n").fetchall()
        shelves = db.execute("SELECT s.id, s.title, u.goal FROM shelf s JOIN unit u ON u.id = s.id ORDER BY s.n").fetchall()
    every = rows(course)
    about = {
        "language": LANGUAGES[meta["course_id"].split("-")[0]],
        "course": meta["course_id"],
        "code": build_code(course),
        "date": meta.get("export_date", "not known"),
        "total": len(units),
        "count": len(every),
    }
    index = INDEX.format(**about)
    out = {"README.md": ""}
    for number, (unit, level, goal) in enumerate(units, 1):
        mine = [r for r in every if r.unit == unit]
        first, last = mine[0].number, mine[-1].number
        teaches = f"**This unit teaches:** {goal} ({level})"
        lines = [SHEET.format(**about, kind="Sheet", number=number, unit=unit, about=teaches, first=first, last=last)]
        lines += [f"- {text}" for of, text in statements if of == unit]
        for role, title in (("teach", "Taught, in this order"), ("task", "Not taught: the app will ask these at the end of the unit")):
            if part := [r for r in mine if r.role == role]:
                lines += ["", f"**{title}**", "", *_table(part)]
        name = f"{number:02}-{unit}.md"
        out[name] = "\n".join(lines) + "\n" + CREDIT
        index += f"| [{unit}]({name}) | {first}-{last} | {cell(goal)} |\n"
    if shelves:
        every = rows(course, "shelves")
        about |= {"code": build_code(course, "shelves"), "total": len(shelves), "count": len(every)}
        index += SHELF_INDEX.format(**about)
    for number, (shelf, title, goal) in enumerate(shelves, 1):
        mine = [r for r in every if r.unit == shelf]
        first, last = mine[0].number, mine[-1].number
        what = f"**Reading shelf:** {title}, for people who finished the unit: {goal}\n\n**To read, in this order**"
        lines = [SHEET.format(**about, kind="Reading sheet", number=number, unit=f"reading, {title}", about=what, first=first, last=last)]
        name = f"{len(units) + number:02}-read-{shelf}.md"
        out[name] = "\n".join([*lines, *_table(mine)]) + "\n" + CREDIT
        index += f"| [{title}]({name}) | {first}-{last} | {cell(title)} |\n"
    out["README.md"] = index + CREDIT
    return out


def _table(part: list[Row]) -> list[str]:
    return [
        "| No. | Sentence | English | Source | English source |",
        "|---|---|---|---|---|",
        *(
            f"| {r.number} | {cell(r.text)} | {cell(r.english)} | {_source(r.sentence, r.author)} | {_source(r.translation, r.translator)} |"
            for r in part
        ),
    ]


def write_sheets(course: Path, folder: Path) -> None:
    """Writes the sheets, and removes those of an earlier build."""
    new = sheets(course)
    index = folder / "README.md"
    old = list(folder.glob("[0-9][0-9]-*.md"))
    if (old or index.exists()) and not (index.exists() and index.read_text(encoding="utf-8").startswith(INDEX_MARK)):
        raise Unclear(f"{folder} is not a folder of sheets: it holds other files with these names")
    folder.mkdir(parents=True, exist_ok=True)
    for sheet in old:
        if sheet.name not in new:
            sheet.unlink()
    for name, text in new.items():
        (folder / name).write_text(text, encoding="utf-8")


def _checked_answer(a: Answer) -> Answer:
    """[a], or [Unclear] when it breaks a rule every saved answer keeps."""
    if not re.fullmatch(r"R(0[1-9]|[1-9][0-9]+)", a.reader):
        raise Unclear(f"{a.reader} is not a reader code such as R01; names are never saved")
    if a.answer not in ("ok", "problem", "not sure"):
        raise Unclear(f'"{a.answer}" is not ok, problem or not sure')
    if a.note and a.answer != "problem":
        raise Unclear(f'only a problem has a reason, not "{a.answer}"')
    # Not every name can be recognised; whoever saves a reply shortens the reason in their own words.
    if re.search(r"[@_#]|\b[ur]/\w{3}|://|\w\.\w\w|[0-9]{6}", a.note):
        raise Unclear("the reason holds a name, a link or another contact: leave it out")
    if len(a.note) > NOTE_LENGTH:
        raise Unclear(f"the reason is longer than {NOTE_LENGTH} letters: shorten it")
    return a


def reply(course: Path, code: str, reader: str, native: str, said: str) -> list[Answer]:
    """One reader's reply to one sheet: "1-25 ok; 7 problem: odd word order; 12 not sure".

    A single number overrides the range around it. A number that is not named gets no
    answer. [native] is "native" when the reader said yes to both questions on the sheet.
    """
    if native != "native":
        raise Unclear("only a reader who grew up with the language and reads English well counts (then write: native)")
    part_of = {build_code(course, p): p for p in PARTS if rows(course, p)}
    if code not in part_of:
        raise Unclear(f"sheet {code} is from another build, so its numbers mean other sentences: use the course file of that build")
    every = {r.number: r for r in rows(course, part_of[code])}
    low, high = min(every), max(every)
    ranges: dict[int, tuple[str, str]] = {}
    singles: dict[int, tuple[str, str]] = {}
    for part in filter(None, (p.strip() for p in said.split(";"))):
        found = re.fullmatch(r"([0-9]+)(?:-([0-9]+))? (?:(ok|not sure)|(problem)(?:: *(.*))?)", part, re.DOTALL)
        if not found:
            raise Unclear(f'"{part}" is not like "1-25 ok", "7 problem: why" or "12 not sure"')
        first, last = int(found[1]), int(found[2] or found[1])
        if not low <= first <= last <= high:
            raise Unclear(f"{part}: the numbers go from {low} to {high}")
        if found[4] and found[2]:
            raise Unclear(f"{part}: name each problem by its own number")
        into = ranges if found[2] else singles
        for number in range(first, last + 1):
            if number in into:
                raise Unclear(f"{number} is answered twice")
            into[number] = (found[3] or found[4], " ".join((found[5] or "").split()))
    answers = {**ranges, **singles}
    if not answers:
        raise Unclear("there are no answers in this reply")
    if len({every[n].unit for n in answers}) > 1:
        raise Unclear("a reply is for one sheet: save each sheet on its own")
    return [
        _checked_answer(Answer(reader, r.sentence, r.translation, r.texts, *answers[n])) for n, r in every.items() if n in answers
    ]


def _key(a: Answer) -> tuple[str, int, int, str]:
    return (a.reader, a.sentence, a.translation, a.texts)


def read(file: Path) -> list[Answer]:
    """The saved answers. A line that is not whole and clear stops the count."""
    try:
        lines = file.read_text(encoding="utf-8").split("\n")
    except (OSError, UnicodeDecodeError) as e:
        raise Unclear(f"{file} cannot be read: {e}") from e
    if tuple(lines[0].split("\t")) != FIELDS:
        raise Unclear(f"{file} line 1: not an answers file")
    out: list[Answer] = []
    seen: set[tuple[str, int, int, str]] = set()
    if lines[-1]:
        raise Unclear(f"{file} line {len(lines)}: the last line is cut off")
    for n, line in enumerate(lines[1:-1], 2):
        fields = line.split("\t")
        try:
            if len(fields) != len(FIELDS):
                raise Unclear("a field is missing")
            if not re.fullmatch(r"[0-9a-f]{12}", fields[3]):
                raise Unclear("the mark of the texts is damaged")
            a = _checked_answer(Answer(fields[0], int(fields[1]), int(fields[2]), *fields[3:]))
            if _key(a) in seen:
                raise Unclear(f"{a.reader} is counted twice for sentence {a.sentence}")
        except ValueError as e:
            raise Unclear(f"{file} line {n}: {e}") from e
        seen.add(_key(a))
        out.append(a)
    return out


def add(file: Path, new: list[Answer], replace: bool = False) -> list[Answer]:
    """Adds one reader's reply, all of it or nothing. A second answer to a sentence is
    refused, unless [replace]: then every answer must have an earlier one, which it
    replaces. Their other answers stay. Returns the replaced answers."""
    old = read(file) if file.exists() else []
    keys = {_key(a) for a in new}
    gone = [a for a in old if _key(a) in keys]
    if gone and not replace:
        raise Unclear(f"{gone[0].reader} already answered for sentence {gone[0].sentence}: to change it, use correct")
    if replace:
        for a in new:
            if _key(a) not in {_key(g) for g in gone}:
                raise Unclear(f"{a.reader} has no answer to correct for sentence {a.sentence}")
        old = [a for a in old if _key(a) not in keys]
    lines = ["\t".join(FIELDS), *("\t".join(map(str, astuple(a))) for a in [*old, *new])]
    data = ("\n".join(lines) + "\n").encode("utf-8")
    file.parent.mkdir(parents=True, exist_ok=True)
    whole = file.with_name(file.name + ".new")
    whole.write_bytes(data)
    os.replace(whole, file)
    return gone


def status(answers: list[Answer]) -> str:
    """The owner's rule for one sentence, from its answers (one per reader)."""
    problems = [a for a in answers if a.answer == "problem"]
    explained = sum(bool(a.note) for a in problems)
    if explained:
        return "hold" if explained == 1 else "remove"
    oks = sum(a.answer == "ok" for a in answers)
    return "checked" if not problems and len(answers) >= READERS and oks >= OKS else "open"


def answers_for(row: Row, answers: list[Answer]) -> list[Answer]:
    return [a for a in answers if (a.sentence, a.translation, a.texts) == (row.sentence, row.translation, row.texts)]


def tally(course: Path, answers: list[Answer], part: str = "units") -> dict[str, list[Row]]:
    """The sentences of one part of the course by status."""
    out: dict[str, list[Row]] = {s: [] for s in STATUSES}
    for row in rows(course, part):
        out[status(answers_for(row, answers))].append(row)
    return out


def report(course: Path, file: Path) -> str:
    """The count in words, with every sentence that must leave the course or needs a reason."""
    answers = read(file)
    counts = {p: tally(course, answers, p) for p in PARTS}
    found = {s: [r for p in PARTS for r in counts[p][s]] for s in STATUSES}
    every = [r for part in found.values() for r in part]
    with _open(course) as db:
        meta = dict(db.execute("SELECT key, value FROM meta"))
    here = {(r.sentence, r.translation, r.texts) for r in every}
    lost = [a for a in answers if (a.sentence, a.translation, a.texts) not in here]
    lines = [
        f"{meta['course_id']}, build {' and '.join(build_code(course, p) for p in PARTS if any(counts[p].values()))}, export {meta.get('export_date', 'not known')}; answers: {file}",
        f"{len(answers)} answers from {len({a.reader for a in answers})} readers",
    ]
    for p, name in (("units", "sentences"), ("shelves", "reading sentences")):
        if total := sum(map(len, counts[p].values())):
            lines.append(f"{len(counts[p]['checked'])} of {total} {name} community-checked")
            lines += [f"{s}: {len(counts[p][s])}" for s in ("hold", "remove", "open")]
    if lost:
        lines.append(f"{len(lost)} answers are for texts that are not in this course: an older build, or a damaged line")
        lines += [f"  not counted {a.sentence} ({a.reader}: {a.note or 'no reason yet'})" for a in lost if a.answer == "problem"]
    for s in ("hold", "remove"):
        for row in found[s]:
            why = "; ".join(f"{a.reader}: {a.note}" for a in answers_for(row, answers) if a.note)
            lines.append(f"  {s} {row.sentence} {row.text} = {row.english} ({why})")
    for row in every:
        if who := [a.reader for a in answers_for(row, answers) if a.answer == "problem" and not a.note]:
            lines.append(f"  ask why {row.sentence} {row.text} = {row.english} ({', '.join(who)})")
    return "\n".join(lines)
