"""Teaching order: lemma frequency over a language's own Tatoeba sentences (docs/SPEC.md section 4).

A sentence is ranked by the rarest lemma it contains. Counts run over every
filtered sentence of the language, not only translated ones. Proper nouns,
numbers and punctuation never set a sentence's rank. One contributor's share of
the counts is capped, so a prolific owner's habits do not decide the order.
Ties break by raw count, then by the lemma itself, so the order is repeatable.
"""

from __future__ import annotations

import statistics
from collections import Counter
from collections.abc import Iterable, Sequence
from dataclasses import dataclass

# Parts of speech (Universal Dependencies UPOS) that never set a sentence's rank.
UNRANKED_POS = frozenset({"PROPN", "NUM", "PUNCT", "SYM", "X"})


@dataclass(frozen=True)
class Word:
    """One analysis word of a sentence: its lemma and UPOS part of speech."""

    lemma: str
    upos: str


@dataclass(frozen=True)
class Analysed:
    sentence_id: int
    owner: str
    words: tuple[Word, ...]


def key(word: Word) -> tuple[str, str]:
    return (word.lemma, word.upos)


def counted(word: Word) -> bool:
    return word.upos not in UNRANKED_POS


def contributor_weights(tokens_by_owner: dict[str, int], cap: float) -> dict[str, float]:
    """Weights that keep every owner's share of the weighted counts at or under `cap`.

    Owners above the cap are scaled down to exactly the cap; the rest keep
    weight 1. When there are too few owners for the cap (cap < 1 / owners),
    every owner gets an equal share instead.
    """
    if not 0 < cap <= 1:
        raise ValueError("cap must be in (0, 1]")
    owners = {o: t for o, t in tokens_by_owner.items() if t > 0}
    if not owners:
        return {}
    if cap * len(owners) < 1:
        return {o: 1 / t for o, t in owners.items()}
    capped: set[str] = set()
    while True:
        free = sum(t for o, t in owners.items() if o not in capped)
        # Weighted total T solves: free + cap * T * |capped| = T.
        total = free / (1 - cap * len(capped))
        newly = {o for o, t in owners.items() if o not in capped and t > cap * total}
        if not newly:
            break
        capped |= newly
    return {o: (cap * total / t if o in capped else 1.0) for o, t in owners.items()}


@dataclass(frozen=True)
class Ranking:
    cap: float
    weights: dict[str, float]
    weighted: dict[tuple[str, str], float]
    raw: Counter[tuple[str, str]]
    rank: dict[tuple[str, str], int]  # 1 = most frequent

    def top(self, n: int) -> list[tuple[str, str]]:
        return sorted(self.rank, key=self.rank.__getitem__)[:n]


def rank_lemmas(sentences: Iterable[Analysed], cap: float) -> Ranking:
    items = list(sentences)
    tokens_by_owner: Counter[str] = Counter()
    for s in items:
        tokens_by_owner[s.owner] += sum(1 for w in s.words if counted(w))
    weights = contributor_weights(dict(tokens_by_owner), cap)
    weighted: dict[tuple[str, str], float] = {}
    raw: Counter[tuple[str, str]] = Counter()
    for s in items:
        for w in s.words:
            if counted(w):
                weighted[key(w)] = weighted.get(key(w), 0.0) + weights[s.owner]
                raw[key(w)] += 1
    ordered = sorted(weighted, key=lambda k: (-weighted[k], -raw[k], k))
    return Ranking(
        cap=cap,
        weights=weights,
        weighted=weighted,
        raw=raw,
        rank={k: i + 1 for i, k in enumerate(ordered)},
    )


@dataclass(frozen=True)
class Placed:
    sentence_id: int
    hardest_rank: int
    hardest: tuple[str, str]


def order_sentences(sentences: Iterable[Analysed], ranking: Ranking) -> tuple[list[Placed], list[int]]:
    """Sentences by their rarest counted lemma, easiest first; and the ids with no counted lemma.

    A sentence made only of names, numbers or punctuation has no rank and is
    returned separately, never placed first by default.
    """
    placed: list[tuple[int, int, int, Placed]] = []
    unranked: list[int] = []
    for s in sentences:
        ranks = [(ranking.rank[key(w)], key(w)) for w in s.words if counted(w) and key(w) in ranking.rank]
        if not ranks:
            unranked.append(s.sentence_id)
            continue
        hardest_rank, hardest = max(ranks)
        # Ties: fewer counted words first, then the sentence id.
        placed.append((hardest_rank, len(ranks), s.sentence_id, Placed(s.sentence_id, hardest_rank, hardest)))
    placed.sort(key=lambda t: t[:3])
    return [p for *_, p in placed], sorted(unranked)


def spearman(a: Sequence[float], b: Sequence[float]) -> float:
    """Spearman's rank correlation of two equal-length sequences (average ranks for ties)."""
    if len(a) != len(b) or len(a) < 2:
        raise ValueError("need two sequences of the same length, at least 2")

    def ranks(xs: Sequence[float]) -> list[float]:
        order = sorted(range(len(xs)), key=lambda i: xs[i])
        out = [0.0] * len(xs)
        i = 0
        while i < len(order):
            j = i
            while j + 1 < len(order) and xs[order[j + 1]] == xs[order[i]]:
                j += 1
            for k in range(i, j + 1):
                out[order[k]] = (i + j) / 2 + 1
            i = j + 1
        return out

    ra, rb = ranks(a), ranks(b)
    if statistics.pstdev(ra) == 0 or statistics.pstdev(rb) == 0:
        return 0.0
    return statistics.correlation(ra, rb)


def split_half_stability(sentences: Iterable[Analysed], cap: float, top: int) -> dict[str, object]:
    """Ranks the even- and odd-id halves separately and correlates the full ranking's top lemmas.

    A lemma missing from a half gets that half's last rank plus one. A low
    correlation means the corpus is too small to order those lemmas reliably.
    """
    items = list(sentences)
    full = rank_lemmas(items, cap)
    halves = [rank_lemmas([s for s in items if s.sentence_id % 2 == parity], cap) for parity in (0, 1)]
    keys = full.top(top)
    if len(keys) < 2:
        return {"top": top, "lemmas": len(keys), "spearman": None}

    def rank_in(r: Ranking, k: tuple[str, str]) -> float:
        return float(r.rank.get(k, len(r.rank) + 1))

    return {
        "top": top,
        "lemmas": len(keys),
        "spearman": round(spearman([rank_in(halves[0], k) for k in keys], [rank_in(halves[1], k) for k in keys]), 4),
        "missing_from_a_half": sum(1 for k in keys if k not in halves[0].rank or k not in halves[1].rank),
    }
