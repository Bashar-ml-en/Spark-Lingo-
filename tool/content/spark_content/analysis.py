"""Run the analysers over a language's filtered sentences and report on the result.

Writes, under the cache (never git):
- analysis-<date>-<lang>.jsonl: one line per sentence: id, owner, tokens
  (surface, lemma, upos, morphemes), and second-opinion disagreements;
- the report: analysers and versions, counts, ranking stability, the most
  frequent disagreements, and the top lemmas;
- gold-<date>-<lang>.tsv: a fixed-seed sample for checking lemmas by hand.
"""

from __future__ import annotations

import json
import random
from collections import Counter
from collections.abc import Iterable, Sequence
from pathlib import Path

from . import filters, lemmas, order, tatoeba

CAP = 0.3  # one contributor's share of the counts (proposed; owner to confirm)
GOLD_SIZE = 200
GOLD_SEED = 20261216


def analysable(a: lemmas.Analysis) -> bool:
    """False when most words are unknown to the analyser: usually a sentence in
    another language under the wrong Tatoeba label. Such sentences are left out
    and counted, never guessed at."""
    words = [t for t in a.tokens if t.upos not in ("PUNCT", "NUM")]
    return not words or sum(1 for t in words if t.upos == "X") * 2 <= len(words)


def gold_sample(sentences: Sequence[tatoeba.Sentence], size: int = GOLD_SIZE, seed: int = GOLD_SEED) -> list[tatoeba.Sentence]:
    """A fixed-seed sample spread over contributors: owners take turns, so one
    prolific owner cannot fill it. Sentences of 3 to 12 words only."""
    rng = random.Random(seed)
    by_owner: dict[str, list[tatoeba.Sentence]] = {}
    for s in sentences:
        if s.owner is not None and 3 <= len(s.text.split()) <= 12:
            by_owner.setdefault(s.owner, []).append(s)
    pools = {o: rng.sample(v, len(v)) for o, v in sorted(by_owner.items())}
    owners = sorted(pools)
    rng.shuffle(owners)
    picked: list[tatoeba.Sentence] = []
    while len(picked) < size and any(pools.values()):
        for o in owners:
            if pools[o] and len(picked) < size:
                picked.append(pools[o].pop())
    return sorted(picked, key=lambda s: s.id)


def run(folder: Path, code: str, out_dir: Path, top_lemmas: int = 200) -> dict[str, object]:
    kept, drops = filters.usable_sentences(folder, code)
    an = lemmas.analyser(code)
    names = frozenset[str]()
    if isinstance(an, lemmas.English):
        names = lemmas.learn_names((s.text for s in kept), an.tokenize)
        an = lemmas.English(names)
    out_dir.mkdir(parents=True, exist_ok=True)
    date = folder.name
    analysed: list[order.Analysed] = []
    disagreements: Counter[tuple[str, str, str]] = Counter()
    with (out_dir / f"analysis-{date}-{code}.jsonl").open("w", encoding="utf-8") as f:
        for s in kept:
            a = an.analyse(s.text)
            assert s.owner is not None
            if not analysable(a):
                drops["not_analysable"] += 1
                continue
            analysed.append(order.Analysed(s.id, s.owner, tuple(t.word for t in a.tokens)))
            disagreements.update(a.disagreements)
            f.write(
                json.dumps(
                    {
                        "id": s.id,
                        "owner": s.owner,
                        "tokens": [[t.surface, t.lemma, t.upos, list(t.morphemes), [list(x) for x in t.affixes], t.headword or t.lemma] for t in a.tokens],
                        "disagree": [list(d) for d in a.disagreements],
                    },
                    ensure_ascii=False,
                )
                + "\n"
            )
    ranking = order.rank_lemmas(analysed, CAP)
    placed, unranked = order.order_sentences(analysed, ranking)
    analysed_ids = {a.sentence_id for a in analysed}
    gold = gold_sample([s for s in kept if s.id in analysed_ids])
    _write_gold(out_dir / f"gold-{date}-{code}.tsv", gold, an)
    tokens = sum(len(a.words) for a in analysed)
    return {
        "lang": code,
        "export_date": date,
        "analyser": an.name,
        "versions": lemmas.versions(),
        "filtered_sentences": len(kept),
        "analysed_sentences": len(analysed),
        "sentence_drops": dict(drops),
        "tokens": tokens,
        "unknown_tokens": sum(1 for a in analysed for w in a.words if w.upos == "X"),
        "learned_names": len(names),
        "proper_noun_tokens": sum(1 for a in analysed for w in a.words if w.upos == "PROPN"),
        "lemmas": len(ranking.rank),
        "cap": CAP,
        "capped_owners": {o: round(w, 4) for o, w in ranking.weights.items() if w < 1},
        "placed_sentences": len(placed),
        "unranked_sentences": len(unranked),
        "stability": [order.split_half_stability(analysed, CAP, n) for n in (1000, 5000)],
        "disagreement_tokens": sum(disagreements.values()),
        "top_disagreements": [[*k, n] for k, n in disagreements.most_common(50)],
        "top_lemmas": [[lemma, upos, round(ranking.weighted[(lemma, upos)], 1), ranking.raw[(lemma, upos)]] for lemma, upos in ranking.top(top_lemmas)],
        "gold_sample": len(gold),
    }


def _write_gold(path: Path, sample: Iterable[tatoeba.Sentence], an: lemmas.Analyser) -> None:
    """One row per token, with empty 'correct_lemma' and 'note' columns to fill by hand."""
    tmp = path.with_suffix(".tsv.part")
    with tmp.open("w", encoding="utf-8") as f:
        f.write("sentence_id\towner\ttoken\tsurface\tlemma\tupos\tmorphemes\tcorrect_lemma\tnote\n")
        for s in sample:
            for i, t in enumerate(an.analyse(s.text).tokens):
                f.write(f"{s.id}\t{s.owner}\t{i}\t{t.surface}\t{t.lemma}\t{t.upos}\t{'+'.join(t.morphemes)}\t\t\n")
    tmp.replace(path)
