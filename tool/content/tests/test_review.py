from __future__ import annotations

import sqlite3
from pathlib import Path

import pytest

from spark_content import review
from spark_content.cli import main
from spark_content.review import Answer

_ROWS = [
    (9019450, "Merhaba.", "soliloquist", 538123, "Hi.", "CM", "greetings", "teach"),
    (473723, "Teşekkürler!", "soliloquist", 448645, "Thanks!", "CK", "greetings", "teach"),
    (373288, "Hoş geldin!", "duran", 4771541, "Welcome!", "gar|borg", "greetings", "task"),
    (476708, "Nerelisin?", "deyta", 370703, "Where are you from?", "saeb", "travel", "teach"),
]


def _course(path: Path, changed: str | None = None, turned: bool = False, text4: str = "Nerelisin?") -> Path:
    """Two units of real Tatoeba pairs: 1 to 3 (the third for the check), then 4.
    [changed] is another English text for 4, [text4] its Turkish; [turned] swaps 1 and 2."""
    with sqlite3.connect(path) as db:
        db.executescript(
            "CREATE TABLE meta (key, value); CREATE TABLE unit (id, n, level, goal); CREATE TABLE statement (unit_id, n, text);"
            "CREATE TABLE item (id, text, author, translation_id, translation, translation_author);"
            "CREATE TABLE unit_item (unit_id, role, n, item_id);"
            "CREATE TABLE shelf (id, n, title); CREATE TABLE shelf_item (shelf_id, n, item_id);"
        )
        db.executemany("INSERT INTO meta VALUES (?, ?)", [("course_id", "tr-en"), ("export_date", "2026-12-12")])
        db.executemany("INSERT INTO unit VALUES (?, ?, 'A1', ?)", [("greetings", 1, "Say hello"), ("travel", 2, "Travel")])
        db.execute("INSERT INTO statement VALUES ('greetings', 0, 'I can say hello.')")
        for n, (sid, text, author, tid, english, translator, unit, role) in enumerate(_ROWS):
            db.execute("INSERT INTO item VALUES (?, ?, ?, ?, ?, ?)", (sid, text4 if n == 3 else text, author, tid, changed if changed and n == 3 else english, translator))
            db.execute("INSERT INTO unit_item VALUES (?, ?, ?, ?)", (unit, role, 0 if role == "task" else 1 - n if turned and n < 2 else n, sid))
    return path


def _save(course: Path, file: Path, reader: str, said: str, replace: bool = False) -> None:
    review.add(file, review.reply(course, review.build_code(course), reader, "native", said), replace=replace)


def _status(course: Path, file: Path) -> dict[int, str]:
    return {row.number: s for s, found in review.tally(course, review.read(file)).items() for row in found}


@pytest.fixture
def course(tmp_path: Path) -> Path:
    return _course(tmp_path / "c.db")


@pytest.fixture
def file(tmp_path: Path) -> Path:
    return tmp_path / "answers" / "tr-en.tsv"


# The rule.


@pytest.mark.parametrize(
    ("given", "status"),
    [
        ((), "open"),
        (("ok", "ok"), "open"),  # two readers are not enough
        (("ok", "ok", "ok"), "checked"),
        (("ok", "ok", "not sure"), "checked"),
        (("ok", "not sure", "not sure"), "open"),  # three readers, but one OK
        (("problem: odd",), "hold"),
        (("ok", "ok", "ok", "problem: odd"), "hold"),  # OKs never outvote a problem
        (("problem: odd", "ok", "problem: odd"), "remove"),
        (("ok", "ok", "ok", "problem"), "open"),  # no reason given yet: never checked
        (("problem: odd", "problem"), "hold"),
    ],
)
def test_the_owners_rule(given: tuple[str, ...], status: str) -> None:
    answers = [Answer(f"R{n:02}", 1, 2, "x", a.split(":")[0], a.partition(": ")[2]) for n, a in enumerate(given, 1)]
    assert review.status(answers) == status


# The sheets.


def test_each_unit_has_its_own_sheet_with_one_numbering_and_both_credits(course: Path) -> None:
    sheets = review.sheets(course)
    assert list(sheets) == ["README.md", "01-greetings.md", "02-travel.md"]
    first, second = sheets["01-greetings.md"], sheets["02-travel.md"]
    assert (
        "| 1 | Merhaba. | Hi. | [9019450](https://tatoeba.org/sentences/show/9019450) soliloquist"
        " | [538123](https://tatoeba.org/sentences/show/538123) CM |" in first
    )
    assert "gar\\|borg |" in first  # a bar stays inside its cell
    barred = review.sheets(_course(course.with_name("b.db"), text4="A | B", changed="C | D"))["02-travel.md"]
    assert "| A \\| B | C \\| D |" in barred
    assert "- I can say hello." in first
    assert "| 4 | Nerelisin? |" in second and "Nerelisin?" not in first
    assert first.index("| 2 |") < first.index("| 3 | Hoş geldin!")
    for text in ("grew up speaking Turkish", "rude or unkind", "OK (numbers): ___"):
        assert text in first
    assert "[greetings](01-greetings.md)" in sheets["README.md"]


def test_the_sheets_never_assume_an_answer_or_state_a_count(course: Path) -> None:
    for text in review.sheets(course).values():
        assert "others" not in text
        assert "not checked" not in text  # it would be false one day; docs/STATUS.md has the count


def test_the_sheets_of_an_earlier_build_go_and_other_files_stay(course: Path, tmp_path: Path) -> None:
    folder = tmp_path / "sheets"
    review.write_sheets(course, folder)
    (folder / "07-gone.md").write_text("an earlier build")
    (folder / "notes.md").write_text("not ours")
    review.write_sheets(course, folder)
    assert sorted(p.name for p in folder.iterdir()) == ["01-greetings.md", "02-travel.md", "README.md", "notes.md"]


@pytest.mark.parametrize("name", ["README.md", "01-mine.md"])
def test_a_folder_that_is_not_ours_is_left_alone(course: Path, tmp_path: Path, name: str) -> None:
    (tmp_path / "docs").mkdir()
    (tmp_path / "docs" / name).write_text("mine")
    with pytest.raises(review.Unclear, match="not a folder of sheets"):
        review.write_sheets(course, tmp_path / "docs")
    assert [p.read_text() for p in (tmp_path / "docs").iterdir()] == ["mine"]


def test_the_build_code_changes_with_the_order_and_the_text(course: Path, tmp_path: Path) -> None:
    codes = {review.build_code(c) for c in (course, _course(tmp_path / "t.db", turned=True), _course(tmp_path / "e.db", changed="Where from?"), _course(tmp_path / "f.db", text4="Nereli?"))}
    assert len(codes) == 4
    assert review.build_code(_course(tmp_path / "same.db")) in codes


# A reply.


def test_a_reply_is_saved_by_tatoeba_number_and_only_for_what_was_answered(course: Path) -> None:
    found = review.reply(course, review.build_code(course), "R01", "native", "1-2 ok; 2 problem: too\n short")
    assert found == [
        Answer("R01", 9019450, 538123, review.rows(course)[0].texts, "ok", ""),
        Answer("R01", 473723, 448645, review.rows(course)[1].texts, "problem", "too short"),
    ]  # 3 was not named, so it has no answer


@pytest.mark.parametrize(
    ("reader", "native", "said", "why"),
    [
        ("ali_1990", "native", "1 ok", "code"),
        ("Rana", "native", "1 ok", "code"),
        ("R001", "native", "1 ok", "code"),  # R01 again under another spelling
        ("R٠١", "native", "1 ok", "code"),
        ("R01", "no", "1 ok", "grew up"),
        ("R01", "native", "", "no answers"),
        ("R01", "native", "1-9 ok", "9"),
        ("R01", "native", "3-1 ok", "3-1"),
        ("R01", "native", "3-4 ok", "one sheet"),
        ("R01", "native", "2 not sure; 2 ok", "twice"),
        ("R01", "native", "1-2 ok; 2-3 not sure", "twice"),
        ("R01", "native", "1-2 problem: odd", "each problem"),
        ("R01", "native", "2 maybe", "2 maybe"),
        ("R01", "native", "2 ok: fine", "2 ok: fine"),
        ("R01", "native", "2 problem: ali@example.com says odd", "contact"),
        ("R01", "native", "2 problem: u/ali says odd", "contact"),
        ("R01", "native", "2 problem: see https://reddit.com/x", "contact"),
        ("R01", "native", "2 problem: ali_1990 says odd", "contact"),
        ("R01", "native", "2 problem: see WWW.example", "contact"),
        ("R01", "native", "2 problem: reddit.com says odd", "contact"),
        ("R01", "native", "2 problem: ali#1234", "contact"),
        ("R01", "native", "2 problem: call 5551234", "contact"),
        ("R01", "native", "2 problem: " + "x" * 81, "80"),
    ],
)
def test_a_reply_that_is_not_clear_is_refused(course: Path, reader: str, native: str, said: str, why: str) -> None:
    with pytest.raises(review.Unclear, match=why):
        review.reply(course, review.build_code(course), reader, native, said)


def test_a_remark_about_letters_is_not_a_contact(course: Path) -> None:
    assert review.reply(course, review.build_code(course), "R01", "native", "2 problem: wrong vowel u/ü.")[0].note == "wrong vowel u/ü."


def test_a_late_reply_is_saved_against_the_course_it_was_read_on(course: Path, file: Path, tmp_path: Path) -> None:
    new = _course(tmp_path / "new.db", changed="Where from?", turned=True)
    with pytest.raises(review.Unclear, match="another build"):
        review.reply(new, review.build_code(course), "R01", "native", "1 ok")
    _save(course, file, "R01", "1 ok")
    assert [r.number for r in review.rows(new) if review.answers_for(r, review.read(file))] == [2]  # Merhaba. moved


# The answers file.


def test_a_reader_counts_once_and_a_reply_can_be_corrected(course: Path, file: Path) -> None:
    _save(course, file, "R01", "1-3 ok")
    _save(course, file, "R02", "1 ok")
    before = file.read_bytes()
    with pytest.raises(review.Unclear, match="R01 already"):
        _save(course, file, "R01", "2 problem: odd")
    assert file.read_bytes() == before
    _save(course, file, "R01", "2 problem: odd", replace=True)
    said = {(a.reader, a.sentence): a.answer for a in review.read(file)}
    assert said == {("R01", 9019450): "ok", ("R01", 473723): "problem", ("R01", 373288): "ok", ("R02", 9019450): "ok"}
    _save(course, file, "R01", "3 not sure", replace=True)
    assert _status(course, file)[2] == "hold"  # correcting 3 leaves the problem with 2 alone
    before = file.read_bytes()
    with pytest.raises(review.Unclear, match="R02 has no answer"):  # perhaps the wrong reader
        _save(course, file, "R02", "1-2 ok", replace=True)
    assert file.read_bytes() == before


def test_the_count_ignores_answers_to_a_text_that_changed_and_says_so(course: Path, file: Path, tmp_path: Path) -> None:
    for reader in ("R01", "R02", "R03"):
        _save(course, file, reader, "1-3 ok; 1 problem: odd" if reader == "R01" else "1-3 ok")
        _save(course, file, reader, "4 ok")
    assert _status(course, file) == {1: "hold", 2: "checked", 3: "checked", 4: "checked"}
    new = _course(tmp_path / "new.db", changed="Where from?")
    assert _status(new, file)[4] == "open"
    review.add(file, review.reply(course, review.build_code(course), "R04", "native", "4 problem: old"))
    said = review.report(new, file)
    assert "13 answers from 4 readers" in said
    assert "4 answers are for texts that are not in this course" in said
    assert "not counted 476708 (R04: old)" in said  # a problem never goes without a word
    assert "not in this course" not in review.report(course, file)


def test_both_numbers_and_the_texts_must_match(course: Path) -> None:
    row = review.rows(course)[0]
    right = Answer("R01", row.sentence, row.translation, row.texts, "ok", "")
    others = [Answer("R02", 1, row.translation, row.texts, "ok", ""), Answer("R03", row.sentence, 1, row.texts, "ok", ""), Answer("R04", row.sentence, row.translation, "x", "ok", "")]
    assert review.answers_for(row, [right, *others]) == [right]


@pytest.mark.parametrize(
    ("old", "new", "why"),
    [
        ("\tproblem\t", "\tProblem\t", "line 4"),
        ("\tproblem\todd", "\tprob", "line 4"),
        ("R03\t", "ali\t", "line 4"),
        ("R03\t", "R01\t", "line 4.*twice"),
        ("odd", "u/ali says odd", "line 4"),
        ("\todd\n", "\todd", "line 4.*cut off"),
        ("reader\t", "who\t", "line 1"),
        ("\tok\t\n", '\tok\t"\n', "line 2"),  # a quotation mark must not swallow the lines after it
    ],
)
def test_a_damaged_file_is_refused_not_counted(course: Path, file: Path, old: str, new: str, why: str) -> None:
    for reader, said in (("R01", "1 ok"), ("R02", "1 ok"), ("R03", "1 problem: odd")):
        _save(course, file, reader, said)
    text = file.read_text(encoding="utf-8")
    assert old in text
    file.write_text(text.replace(old, new, 1), encoding="utf-8")
    with pytest.raises(review.Unclear, match=why):
        review.read(file)


def test_a_damaged_mark_of_the_texts_is_refused(course: Path, file: Path) -> None:
    _save(course, file, "R01", "1 ok")
    mark = review.rows(course)[0].texts
    file.write_text(file.read_text(encoding="utf-8").replace(mark, mark[:-1]), encoding="utf-8")
    with pytest.raises(review.Unclear, match="line 2.*mark"):
        review.read(file)


def test_the_report_lists_problems_that_still_need_a_reason(course: Path, file: Path) -> None:
    _save(course, file, "R01", "1 ok; 2 problem")
    assert "ask why 473723 Teşekkürler! = Thanks! (R01)" in review.report(course, file)
    _save(course, file, "R01", "1 ok; 2 problem: odd", replace=True)
    assert "ask why" not in review.report(course, file)


def test_a_failed_save_leaves_the_file_as_it_was(course: Path, file: Path, monkeypatch: pytest.MonkeyPatch) -> None:
    _save(course, file, "R01", "1-3 ok")
    before = file.read_bytes()
    with pytest.raises(UnicodeEncodeError):
        _save(course, file, "R02", "1 problem: odd \udcff")
    assert file.read_bytes() == before

    def stopped(*_: object) -> None:
        raise OSError("stopped")

    monkeypatch.setattr(review.os, "replace", stopped)
    with pytest.raises(OSError, match="stopped"):
        _save(course, file, "R02", "1 ok")
    assert file.read_bytes() == before


def test_the_commands_write_the_sheets_save_a_reply_and_count(course: Path, file: Path, tmp_path: Path, capsys: pytest.CaptureFixture[str]) -> None:
    def run(*args: str) -> tuple[int, str]:
        return main([args[0], str(course), *args[1:]]), capsys.readouterr().out

    code, answers = review.build_code(course), str(file)
    assert run("review", str(tmp_path / "sheets"))[0] == 0
    assert run("tally", answers) == (1, f"{answers} does not exist\n")
    status, out = run("answer", answers, code, "R01", "native", "1-3 ok; 1 problem: odd")
    assert (status, "R01: 2 ok, 1 problem, 0 not sure" in out, "new file" in out, answers in out) == (0, True, True, True)
    status, out = run("answer", answers, code, "R02", "native", "1 problem: rude; 2 problem")
    assert (status, "new file" in out) == (0, False)
    status, out = run("answer", answers, code, "R01", "native", "1 ok")
    assert (status, "not saved" in out) == (1, True)
    assert run("correct", answers, code, "R02", "native", "2 not sure") == (0, f"R02: 0 ok, 0 problem, 1 not sure, in {answers}\n  473723 was: problem\n")
    assert run("answer", answers, code, "R02", "native", "3 problem: old")[0] == 0
    status, out = run("answer", answers, code, "R03", "native", "1 problem: \udcff")
    assert (status, "not saved" in out) == (1, True)
    status, out = run("tally", str(tmp_path))
    assert (status, "not counted" in out) == (1, True)
    (tmp_path / "bad.tsv").write_bytes(b"\xff\x00")
    status, out = run("tally", str(tmp_path / "bad.tsv"))
    assert (status, "not counted" in out) == (1, True)
    (tmp_path / "README.md").write_text("mine")
    status, out = run("review", str(tmp_path))
    assert (status, "not written" in out) == (1, True)
    status, out = run("tally", answers)
    assert status == 0
    for text in ("tr-en", code, "2026-12-12", answers, "0 of 4 sentences community-checked", "hold: 1", "remove: 1", "open: 2"):
        assert text in out
    assert "remove 9019450 Merhaba. = Hi. (R01: odd; R02: rude)" in out
    assert "hold 373288 Hoş geldin! = Welcome! (R02: old)" in out


def _with_shelf(course: Path, english: str = "I have a kid.") -> Path:
    with sqlite3.connect(course) as db:
        db.execute("INSERT INTO shelf VALUES ('travel', 0, 'Family')")
        db.execute("INSERT INTO item VALUES (2489218, 'Bir çocuğum var.', 'duran', 2489217, ?, 'CK')", (english,))
        db.execute("INSERT INTO shelf_item VALUES ('travel', 0, 2489218)")
    return course


def test_shelf_sheets_go_on_counting_and_leave_the_unit_sheets_as_they_were(course: Path, tmp_path: Path) -> None:
    before, code = review.sheets(course), review.build_code(course)
    _with_shelf(course)
    after = review.sheets(course)
    assert review.build_code(course) == code
    assert {n: t for n, t in after.items() if n in before and n != "README.md"} == {n: t for n, t in before.items() if n != "README.md"}
    shelf = after["03-read-travel.md"]
    mine = review.build_code(course, "shelves")
    assert f"Reading sheet 1 of 1, build `{mine}`" in shelf and "| 5 | Bir çocuğum var. | I have a kid. |" in shelf
    assert mine != code and mine in after["README.md"]
    assert mine != review.build_code(_with_shelf(_course(tmp_path / "other.db"), "I have a child."), "shelves")


def test_a_reply_goes_to_the_part_its_code_names_and_each_part_has_its_count(course: Path, file: Path) -> None:
    _with_shelf(course)
    mine = review.build_code(course, "shelves")
    for reader in ("R01", "R02", "R03"):
        review.add(file, review.reply(course, mine, reader, "native", "5 ok"))
    for code, said in ((mine, "1 ok"), (review.build_code(course), "5 ok")):
        with pytest.raises(review.Unclear, match="the numbers go from"):
            review.reply(course, code, "R04", "native", said)
    said = review.report(course, file)
    assert "0 of 4 sentences community-checked" in said
    assert "1 of 1 reading sentences community-checked" in said
    assert f"build {review.build_code(course)} and {mine}, export" in said


def test_the_sheets_in_the_repository_belong_to_the_shipped_course() -> None:
    root = Path(__file__).resolve().parents[3]
    folder = root / "docs/review/tr-en"
    assert {p.name: p.read_text(encoding="utf-8") for p in folder.iterdir()} == review.sheets(root / "assets/content/tr-en.db")


def test_the_saved_answers_are_whole_and_hold_no_contact() -> None:
    for file in (Path(__file__).resolve().parents[1] / "answers").glob("*"):
        assert file.suffix == ".tsv"
        review.read(file)
