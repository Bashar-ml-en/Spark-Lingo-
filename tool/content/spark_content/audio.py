"""Which Tatoeba clips a course may ship (docs/SPEC.md section 11).

A clip's licence is its recorder's current setting in the export, so it is
snapshotted per export and checked again on every build. Clips with no
recorder or licence (\\N or empty) are never used.
"""

from __future__ import annotations

import statistics
from datetime import UTC, datetime
from collections import Counter
from dataclasses import dataclass
from pathlib import Path
from typing import Protocol

from . import exports, tatoeba

# Licences that allow commercial use (spec 11: CC0, CC BY, CC BY-SA), as Tatoeba spells them.
ALLOWED = frozenset({"CC0 1.0", "CC BY 4.0", "CC BY-SA 4.0"})
DOWNLOAD_URL = "https://tatoeba.org/en/audio/download/{audio_id}"


@dataclass(frozen=True)
class Registry:
    lang: str
    export_date: str
    usable: list[tatoeba.Clip]
    by_licence: dict[str, int]

    def summary(self, sentence_ids: set[int] | None = None) -> dict[str, object]:
        on_kept = [c for c in self.usable if sentence_ids is None or c.sentence_id in sentence_ids]
        return {
            "lang": self.lang,
            "export_date": self.export_date,
            "all_clips": sum(self.by_licence.values()),
            "by_licence": dict(sorted(self.by_licence.items())),
            "usable_clips": len(self.usable),
            "usable_on_kept_sentences": len(on_kept),
            "usable_recorders": len({c.recorder for c in on_kept}),
        }


def usable(clip: tatoeba.Clip) -> bool:
    return clip.recorder is not None and clip.licence in ALLOWED


def registry(folder: Path, lang: str) -> Registry:
    manifest = exports.verify(folder)
    path = exports.archived(folder, f"per_language/{lang}/{lang}_sentences_with_audio.tsv.bz2")
    all_clips = [] if path is None else list(tatoeba.clips(path))
    by_licence = Counter(c.licence or "(none)" for c in all_clips)
    return Registry(
        lang=lang,
        export_date=str(manifest["export_date"]),
        usable=sorted((c for c in all_clips if usable(c)), key=lambda c: c.audio_id),
        by_licence=dict(by_licence),
    )


def course_summary(folder: Path, lang: str, english: Registry | None = None) -> dict[str, object]:
    """Usable clips of one course, counted only on the sentences of its kept pairs."""
    from . import filters

    selection = filters.select(folder, lang)
    eng = english or registry(folder, exports.PARTNER)
    return {
        "course": lang,
        "export_date": selection.export_date,
        lang: registry(folder, lang).summary({p.target.id for p in selection.pairs}),
        exports.PARTNER: eng.summary({p.english.id for p in selection.pairs}),
    }


class Sizer(Protocol):
    def head(self, url: str) -> exports.Head: ...


def sample_sizes(reg: Registry, n: int, sizer: Sizer, now: datetime | None = None) -> dict[str, object]:
    """Sizes min(n, usable) clips spread evenly by audio id, from HEAD requests only.

    The sizes come from the live server at measured_at, not from the export.
    Clips the server does not size are counted by status, never guessed; the
    total is the measured mean times the number of usable clips (an estimate).
    """
    if n < 1:
        raise ValueError("sample size must be at least 1")
    clips = reg.usable
    count = min(n, len(clips))
    picked = [clips[i * len(clips) // count] for i in range(count)] if count else []
    measured_at = (now or datetime.now(UTC)).isoformat(timespec="seconds")
    sizes: list[int] = []
    unsized: Counter[str] = Counter()
    for clip in picked:
        head = sizer.head(DOWNLOAD_URL.format(audio_id=clip.audio_id))
        if head.status == 200 and head.length:
            sizes.append(head.length)
        else:
            unsized[str(head.status)] += 1
    return {
        "lang": reg.lang,
        "export_date": reg.export_date,
        "measured_at": measured_at,
        "requested": n,
        "usable_clips": len(clips),
        "measured": len(sizes),
        "unsized": len(picked) - len(sizes),
        "unsized_by_status": dict(sorted(unsized.items())),
        "median_bytes": int(statistics.median(sizes)) if sizes else None,
        "mean_bytes": round(statistics.fmean(sizes)) if sizes else None,
        "max_bytes": max(sizes) if sizes else None,
        "estimated_total_bytes": round(statistics.fmean(sizes) * len(clips)) if sizes else None,
    }
