"""Choose the sentence pairs a course may use (docs/SPEC.md section 11).

A pair is a direct Tatoeba link between a sentence in the course language and
an English sentence. Each side must exist in the export, have an owner who is a
native speaker of that side's language, have no "not OK" review and no blocking
tag; English sentences of unknown origin are left out. Nothing is edited.
"""

from __future__ import annotations

from collections import Counter
from dataclasses import dataclass, field
from importlib import resources
from pathlib import Path

from . import exports, tatoeba
from .exports import PARTNER

# The order reasons are checked in; a sentence is counted under its first reason.
REASONS = ("missing", "orphan", "not_native", "negative_review", "blocked_tag", "unknown_origin")


def block_tags() -> set[str]:
    text = resources.files(__package__).joinpath("block_tags.txt").read_text(encoding="utf-8")
    return {line for line in text.splitlines() if line and not line.startswith("#")}


@dataclass(frozen=True)
class Pair:
    target: tatoeba.Sentence  # in the course language
    english: tatoeba.Sentence
    target_licence: str
    english_licence: str


@dataclass
class Selection:
    lang: str
    export_date: str
    pairs: list[Pair]
    links_read: int
    duplicate_links: int
    # Unique pairs lost because the course-language side failed, or only the English side.
    pair_drops: dict[str, int]
    sentence_drops: dict[str, Counter[str]] = field(default_factory=lambda: {})

    def summary(self) -> dict[str, object]:
        targets = {p.target.id: p.target for p in self.pairs}
        english = {p.english.id: p.english for p in self.pairs}

        def contributors(side: dict[int, tatoeba.Sentence]) -> dict[str, object]:
            owners = Counter(s.owner for s in side.values())
            top = owners.most_common(1)
            return {
                "contributors": len(owners),
                "top_share": round(top[0][1] / len(side), 3) if top else 0.0,
            }

        return {
            "lang": self.lang,
            "export_date": self.export_date,
            "links_read": self.links_read,
            "duplicate_links": self.duplicate_links,
            "pair_drops": dict(self.pair_drops),
            "pairs": len(self.pairs),
            "target_sentences": len(targets),
            "english_sentences": len(english),
            "target": contributors(targets),
            "english": contributors(english),
            "drops": {side: dict(c) for side, c in self.sentence_drops.items()},
        }


def select(folder: Path, lang: str) -> Selection:
    """Every usable pair between `lang` and English in the archived export at `folder`."""
    manifest = exports.verify(folder)

    def path(name: str) -> Path | None:
        return exports.archived(folder, name)

    def need(name: str) -> Path:
        p = path(name)
        if p is None:
            raise FileNotFoundError(name)
        return p

    raw = list(tatoeba.links(need(f"per_language/{lang}/{lang}-{PARTNER}_links.tsv.bz2")))
    pair_ids = sorted(set(raw))
    target_ids = {a for a, _ in pair_ids}
    english_ids = {b for _, b in pair_ids}

    natives = tatoeba.native_speakers(need("user_languages.csv"))
    negative = tatoeba.negative_reviews(need("users_sentences.csv"))
    blocked = tatoeba.tagged(need("tags.csv"), block_tags(), target_ids | english_ids)

    def side(code: str, ids: set[int], drop_unknown_origin: bool) -> tuple[dict[int, tatoeba.Sentence], dict[int, str], Counter[str], set[int]]:
        found = tatoeba.sentences(need(f"per_language/{code}/{code}_sentences_detailed.tsv.bz2"), ids)
        unknown: set[int] = (
            tatoeba.unknown_origin(need(f"per_language/{code}/{code}_sentences_base.tsv.bz2"), ids)
            if drop_unknown_origin
            else set()
        )
        public_domain = tatoeba.cc0(path(f"per_language/{code}/{code}_sentences_CC0.tsv.bz2"))
        drops: Counter[str] = Counter()
        why: dict[int, str] = {}
        for sid in ids:
            s = found.get(sid)
            reason = (
                "missing" if s is None or s.lang != code
                else "orphan" if s.owner is None
                else "not_native" if (code, s.owner) not in natives
                else "negative_review" if sid in negative
                else "blocked_tag" if sid in blocked
                else "unknown_origin" if sid in unknown
                else None
            )
            if reason:
                drops[reason] += 1
                why[sid] = reason
        return found, why, drops, public_domain

    t_found, t_why, t_drops, t_cc0 = side(lang, target_ids, drop_unknown_origin=False)
    e_found, e_why, e_drops, e_cc0 = side(PARTNER, english_ids, drop_unknown_origin=True)

    def licence(sid: int, public_domain: set[int]) -> str:
        return "CC0 1.0" if sid in public_domain else "CC BY 2.0 FR"

    pair_drops = {
        "target_side": sum(1 for a, _ in pair_ids if a in t_why),
        "english_side_only": sum(1 for a, b in pair_ids if a not in t_why and b in e_why),
    }
    pairs = [
        Pair(t_found[a], e_found[b], licence(a, t_cc0), licence(b, e_cc0))
        for a, b in pair_ids
        if a not in t_why and b not in e_why
    ]
    return Selection(
        lang=lang,
        export_date=str(manifest["export_date"]),
        pairs=pairs,
        links_read=len(raw),
        duplicate_links=len(raw) - len(pair_ids),
        pair_drops=pair_drops,
        sentence_drops={lang: t_drops, PARTNER: e_drops},
    )


def usable_sentences(folder: Path, code: str) -> tuple[list[tatoeba.Sentence], Counter[str]]:
    """Every sentence of one language that passes the sentence filters, linked or not.

    Frequency counts run over these (docs/SPEC.md section 4: all filtered
    sentences of the language, not only translated ones). English sentences of
    unknown origin are left out, as in select().
    """
    exports.verify(folder)

    def need(name: str) -> Path:
        p = exports.archived(folder, name)
        if p is None:
            raise FileNotFoundError(name)
        return p

    found = tatoeba.sentences(need(f"per_language/{code}/{code}_sentences_detailed.tsv.bz2"))
    ids = set(found)
    natives = tatoeba.native_speakers(need("user_languages.csv"))
    negative = tatoeba.negative_reviews(need("users_sentences.csv"))
    blocked = tatoeba.tagged(need("tags.csv"), block_tags(), ids)
    unknown: set[int] = (
        tatoeba.unknown_origin(need(f"per_language/{code}/{code}_sentences_base.tsv.bz2"), ids)
        if code == PARTNER
        else set()
    )
    drops: Counter[str] = Counter()
    kept: list[tatoeba.Sentence] = []
    for sid in sorted(ids):
        s = found[sid]
        reason = (
            "missing" if s.lang != code
            else "orphan" if s.owner is None
            else "not_native" if (code, s.owner) not in natives
            else "negative_review" if sid in negative
            else "blocked_tag" if sid in blocked
            else "unknown_origin" if sid in unknown
            else None
        )
        if reason:
            drops[reason] += 1
        else:
            kept.append(s)
    return kept, drops
