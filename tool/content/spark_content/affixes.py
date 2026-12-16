"""Turkish affix inventory (docs/SPEC.md section 4: agglutinative languages).

An affix is a morpheme tag, not a spelling: -da/-de/-ta/-te are all `Loc`, so the
learner learns the morpheme once. A word counts as known only when its lemma and
every A1 affix written in it are known; A2 affixes are not yet required.

The A1 list follows the Stage 4 research report (plural, possessives, cases,
copula, progressive, past, future, aorist, negation, ability) plus the personal
endings every finite verb carries, inability (-AmA) and the -mAk infinitive,
added after the 300-token check (2026-12-16). It is a proposal from grammar descriptions,
not a cited standard: it is fixed in the spec only after a hand check of 300
tokens. Every other tag zeyrek writes is A2.
"""

from __future__ import annotations

import json
import random
from collections import Counter
from collections.abc import Iterable
from pathlib import Path

A1: dict[str, str] = {
    "A3pl": "plural -lAr (also 3rd person plural on verbs)",
    "P1sg": "my -(I)m",
    "P2sg": "your -(I)n",
    "P3sg": "his/her/its -(s)I",
    "P1pl": "our -(I)mIz",
    "P2pl": "your (pl.) -(I)nIz",
    "P3pl": "their -lArI",
    "Acc": "accusative -(y)I",
    "Dat": "dative -(y)A",
    "Loc": "locative -DA",
    "Abl": "ablative -DAn",
    "Gen": "genitive -(n)In",
    "Ins": "with -(y)lA",
    "Cop": "copula -DIr",
    "Prog1": "progressive -Iyor",
    "Past": "past -DI",
    "Fut": "future -(y)AcAk",
    "Aor": "aorist -Ar/-Ir",
    "Neg": "negation -mA",
    "Able": "ability -(y)Abil",
    "Unable": "inability -(y)AmA (Able + Neg in one suffix)",
    "Inf1": "infinitive -mAk (the dictionary form; gitmek istiyorum)",
    "A1sg": "I -(y)Im / -m",
    "A2sg": "you -sIn / -n",
    "A1pl": "we -(y)Iz / -k",
    "A2pl": "you (pl.) -sInIz / -nIz",
}

LEVEL_A1 = "A1"
LEVEL_A2 = "A2"


def level(tag: str) -> str:
    return LEVEL_A1 if tag in A1 else LEVEL_A2


def token_affixes(token: list[object]) -> list[tuple[str, str]]:
    """The (surface, tag) affixes of one analysis-jsonl token row."""
    raw: object = token[4] if len(token) > 4 else []
    assert isinstance(raw, list)
    out: list[tuple[str, str]] = []
    for pair in raw:  # type: ignore[union-attr]
        assert isinstance(pair, list) and len(pair) == 2  # type: ignore[arg-type]
        out.append((str(pair[0]), str(pair[1])))  # type: ignore[index]
    return out


def read_rows(path: Path) -> Iterable[dict[str, object]]:
    with path.open(encoding="utf-8") as f:
        for line in f:
            yield json.loads(line)


def inventory(rows: Iterable[dict[str, object]]) -> dict[str, object]:
    """Counts of each affix tag and its spellings, and how many word tokens need only A1 affixes."""
    tags: Counter[str] = Counter()
    spellings: dict[str, Counter[str]] = {}
    words = with_affix = only_a1 = 0
    for row in rows:
        tokens = row["tokens"]
        assert isinstance(tokens, list)
        for tok in tokens:  # type: ignore[union-attr]
            assert isinstance(tok, list)
            if tok[2] in ("PUNCT", "NUM", "PROPN", "X"):  # type: ignore[index]
                continue
            words += 1
            affixes = token_affixes(tok)  # type: ignore[arg-type]
            if affixes:
                with_affix += 1
            if all(level(tag) == LEVEL_A1 for _, tag in affixes):
                only_a1 += 1
            for surface, tag in affixes:
                tags[tag] += 1
                spellings.setdefault(tag, Counter())[surface.casefold()] += 1
    return {
        "word_tokens": words,
        "with_affixes": with_affix,
        "only_a1_affixes": only_a1,
        "only_a1_share": round(only_a1 / words, 4) if words else None,
        "tags": [
            {
                "tag": tag,
                "level": level(tag),
                "count": n,
                "meaning": A1.get(tag, ""),
                "spellings": [s for s, _ in spellings[tag].most_common(8)],
            }
            for tag, n in tags.most_common()
        ],
        "a1_tags_never_seen": sorted(set(A1) - set(tags)),
    }


def check_sample(rows: Iterable[dict[str, object]], size: int = 300, seed: int = 20261216) -> list[tuple[int, str, str, str]]:
    """A fixed-seed sample of word tokens that carry affixes, for the hand check:
    (sentence id, surface, lemma, segmentation like 'ev+ler:A3pl+imiz:P1pl+de:Loc')."""
    pool: list[tuple[int, str, str, str]] = []
    for row in rows:
        sid = row["id"]
        tokens = row["tokens"]
        assert isinstance(sid, int) and isinstance(tokens, list)
        for tok in tokens:  # type: ignore[union-attr]
            assert isinstance(tok, list)
            affixes = token_affixes(tok)  # type: ignore[arg-type]
            if affixes and tok[2] not in ("PUNCT", "NUM", "PROPN", "X"):  # type: ignore[index]
                seg = "+".join(f"{s}:{t}" for s, t in affixes)
                pool.append((sid, str(tok[0]), str(tok[1]), seg))  # type: ignore[index]
    rng = random.Random(seed)
    return sorted(rng.sample(pool, min(size, len(pool))))
