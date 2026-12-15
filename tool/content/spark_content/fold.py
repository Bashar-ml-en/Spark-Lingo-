"""One normalisation for comparing text, shared by the build and the app.

Used only to compare (a typed answer with a sentence, a token with a gloss
headword); stored sentence text is never folded or changed. The Dart copy in
lib/engine/text/fold.dart follows the same steps, and both are checked
against GOLDEN below (tool/content/tests and test/engine/text).

Steps: compose letter + accent pairs (canonical composition, from a table so
Dart needs no Unicode library; marks are composed pair by pair in the order
typed, not reordered first, which is enough for the 11 launch languages); one apostrophe; lower case (Turkish dotted and
dotless i for tr); \u0451 -> \u0435 for ru; \u00df -> ss for de; punctuation to spaces;
whitespace collapsed and trimmed.
"""

from __future__ import annotations

import unicodedata
from pathlib import Path

# Letters of the launch languages: Latin, Latin Extended A/B and Additional, Cyrillic.
_RANGES = ((0x00C0, 0x024F), (0x0400, 0x04FF), (0x1E00, 0x1EFF))


def compose_table() -> dict[tuple[int, int], int]:
    table: dict[tuple[int, int], int] = {}
    for lo, hi in _RANGES:
        for cp in range(lo, hi + 1):
            d = unicodedata.decomposition(chr(cp))
            if not d or d.startswith("<"):
                continue
            parts = [int(x, 16) for x in d.split()]
            if len(parts) == 2 and unicodedata.combining(chr(parts[1])):
                table[(parts[0], parts[1])] = cp
    return table


_TABLE = compose_table()
# Every character set below is written with escapes, so an editor that
# normalises the file cannot change what is tested.
APOSTROPHES = "\u2019\u2018\u02bc\u00b4`\u2032"
HYPHENS = "\u2010\u2011"
PUNCTUATION = ".,!?\u00a1\u00bf;:\u00ab\u00bb\"\u201c\u201d\u201e\u201f()[]{}\u2026\u2014\u2013\u2039\u203a/\\*"
# One whitespace set for both sides (Python's str.split and Dart's \s differ).
WHITESPACE = (
    "\t\n\x0b\x0c\r \x1c\x1d\x1e\x1f\x85\xa0\u1680"
    "\u2000\u2001\u2002\u2003\u2004\u2005\u2006\u2007\u2008\u2009\u200a"
    "\u2028\u2029\u202f\u205f\u3000\ufeff"
)


def compose(text: str) -> str:
    out: list[str] = []
    for ch in text:
        if out and unicodedata.combining(ch):
            key = (ord(out[-1]), ord(ch))
            if key in _TABLE:
                out[-1] = chr(_TABLE[key])
                continue
        out.append(ch)
    return "".join(out)


# The build uses Tatoeba's three-letter codes; the app uses two-letter ones.
_TWO_LETTER = {"tur": "tr", "rus": "ru", "deu": "de"}


def fold(text: str, lang: str) -> str:
    """Folds text for comparison only; lang is a two-letter or Tatoeba code."""
    lang = _TWO_LETTER.get(lang, lang)
    s = compose(text)
    for a in APOSTROPHES:
        s = s.replace(a, "'")
    for h in HYPHENS:
        s = s.replace(h, "-")
    if lang == "tr":
        s = s.replace("I", "\u0131")
    # Dotted capital I lowercases to two characters in Python and JavaScript
    # but to one on the Dart VM, so it is mapped here for every language.
    s = s.replace("\u0130", "i")
    s = s.lower()
    if lang == "ru":
        s = s.replace("\u0451", "\u0435")
    if lang == "de":
        s = s.replace("\u00df", "ss")
    for p in PUNCTUATION:
        s = s.replace(p, " ")
    for w in WHITESPACE:
        s = s.replace(w, " ")
    return " ".join(w for w in s.split(" ") if w)


# (language, input, expected), written with escapes.
GOLDEN: list[tuple[str, str, str]] = [
    ("tr", "\u0130stanbul'da", "istanbul'da"),
    ("tr", "I\u015eIK", "\u0131\u015f\u0131k"),
    ("tr", "I\u011fd\u0131r\u2019a gittim.", "\u0131\u011fd\u0131r'a gittim"),
    ("en", "IRIS", "iris"),
    ("en", "\u0130stanbul", "istanbul"),
    ("de", "\u0130zmir", "izmir"),
    ("ru", "\u0401\u043b\u043a\u0430", "\u0435\u043b\u043a\u0430"),
    ("ru", "\u0412\u0421\u0401 \u0425\u041e\u0420\u041e\u0428\u041e!", "\u0432\u0441\u0435 \u0445\u043e\u0440\u043e\u0448\u043e"),
    ("ru", "\u0418\u0306 \u0415\u0308\u0436", "\u0439 \u0435\u0436"),
    ("de", "Stra\u00dfe", "strasse"),
    ("de", "GR\u00dcSSE", "gr\u00fcsse"),
    ("de", "Gru\u0308\u00dfe", "gr\u00fcsse"),
    ("fr", "C\u2019est l\u2019\u00e9t\u00e9 !", "c'est l'\u00e9t\u00e9"),
    ("fr", "\u00c7a va\u00a0?", "\u00e7a va"),
    ("fr", "\u00ab\u202fOui\u202f\u00bb", "oui"),
    ("fr", "e\u0301te\u0301", "\u00e9t\u00e9"),
    ("es", "\u00bfQu\u00e9 tal?", "qu\u00e9 tal"),
    ("es", "Nin\u0303o", "ni\u00f1o"),
    ("pt", "N\u00e3o, obrigado.", "n\u00e3o obrigado"),
    ("it", "Perch\u00e9  no?", "perch\u00e9 no"),
    ("it", "L\u2018acqua, l\u02bcolio, l\u00b4aceto, l`uovo, l\u2032olio", "l'acqua l'olio l'aceto l'uovo l'olio"),
    ("nl", "Ze zegt: \u201cnee\u201d.", "ze zegt nee"),
    ("nl", "\u201eJa\u201d \u2014 (zei hij) \u2013 a/b*c", "ja zei hij a b c"),
    ("sv", "\u00c5h, vad bra!", "\u00e5h vad bra"),
    ("id", "Rumah-rumah itu", "rumah-rumah itu"),
    ("en", "well\u2010known non\u2011stop", "well-known non-stop"),
    ("en", "  Don't   stop\u2026  ", "don't stop"),
    ("en", "\ufeffa\x85b\u2028c\x1fd", "a b c d"),
    ("en", "\u0301a q\u0301", "\u0301a q\u0301"),
]


def _dart_string(s: str) -> str:
    out: list[str] = []
    for ch in s:
        cp = ord(ch)
        if ch in "'\\$":
            out.append("\\" + ch)
        elif 0x20 <= cp < 0x7F:
            out.append(ch)
        else:
            out.append(f"\\u{{{cp:x}}}")
    return "'" + "".join(out) + "'"


def dart_tables() -> str:
    lines = [
        "// GENERATED by `uv run spark-content gen-dart` (tool/content/spark_content/fold.py). Do not edit.",
        "// dart format off",
        "",
        "/// (letter, combining mark) -> composed letter, keyed as letter * 0x110000 + mark.",
        "const Map<int, int> composeTable = {",
    ]
    for (base, mark), cp in sorted(_TABLE.items()):
        lines.append(f"  0x{base:x} * 0x110000 + 0x{mark:x}: 0x{cp:x},")
    lines += ["};", "", "/// Code points of combining marks that may follow a letter.", "const Set<int> combiningMarks = {"]
    for mark in sorted({m for _, m in _TABLE}):
        lines.append(f"  0x{mark:x},")
    lines += ["};", "", f"const String apostrophes = {_dart_string(APOSTROPHES)};", f"const String punctuation = {_dart_string(PUNCTUATION)};", f"const String hyphens = {_dart_string(HYPHENS)};", f"const String whitespace = {_dart_string(WHITESPACE)};", ""]
    return "\n".join(lines)


def dart_golden() -> str:
    lines = [
        "// GENERATED by `uv run spark-content gen-dart` (tool/content/spark_content/fold.py). Do not edit.",
        "// dart format off",
        "",
        "/// (language, input, expected), shared with the Python build.",
        "const List<(String, String, String)> foldGolden = [",
    ]
    for lang, given, want in GOLDEN:
        lines.append(f"  ({_dart_string(lang)}, {_dart_string(given)}, {_dart_string(want)}),")
    lines += ["];", ""]
    return "\n".join(lines)


TABLES_PATH = "lib/engine/text/fold_tables.g.dart"
GOLDEN_PATH = "test/engine/text/fold_golden.g.dart"


def write_dart(root: Path) -> None:
    (root / TABLES_PATH).parent.mkdir(parents=True, exist_ok=True)
    (root / GOLDEN_PATH).parent.mkdir(parents=True, exist_ok=True)
    (root / TABLES_PATH).write_text(dart_tables(), encoding="utf-8")
    (root / GOLDEN_PATH).write_text(dart_golden(), encoding="utf-8")
