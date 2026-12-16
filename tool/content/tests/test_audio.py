from __future__ import annotations

from pathlib import Path

from spark_content import audio, exports, tatoeba


def test_only_commercial_licences_with_a_recorder_are_usable(export: Path) -> None:
    reg = audio.registry(export, "eng")
    assert [c.audio_id for c in reg.usable] == [9001, 9005]
    assert reg.by_licence == {"CC BY 4.0": 1, "CC BY-NC-ND 3.0": 1, "(none)": 2, "CC0 1.0": 2}


def test_a_clip_with_an_empty_recorder_is_never_usable(export: Path) -> None:
    reg = audio.registry(export, "eng")
    assert 9006 not in {c.audio_id for c in reg.usable}


def test_summary_counts_clips_on_kept_sentences(export: Path) -> None:
    summary = audio.registry(export, "eng").summary({101, 103})
    assert summary["all_clips"] == 6
    assert summary["usable_clips"] == 2
    assert summary["usable_on_kept_sentences"] == 1
    assert summary["usable_recorders"] == 1


def test_a_language_without_clips_has_none(export: Path) -> None:
    assert audio.registry(export, "tur").usable == []


class _Sizes:
    def __init__(self, lengths: dict[int, int | None]) -> None:
        self.lengths = lengths
        self.asked: list[str] = []

    def head(self, url: str) -> exports.Head:
        self.asked.append(url)
        audio_id = int(url.rsplit("/", 1)[1])
        length = self.lengths.get(audio_id)
        return exports.Head(status=200 if length else 404, last_modified=None, etag=None, length=length)


def test_sizes_are_measured_by_head_requests_only(export: Path) -> None:
    reg = audio.registry(export, "eng")
    fake = _Sizes({9001: 40_000, 9005: 60_000})
    result = audio.sample_sizes(reg, 10, fake)
    assert fake.asked == [audio.DOWNLOAD_URL.format(audio_id=i) for i in (9001, 9005)]
    assert result["measured"] == 2
    assert result["median_bytes"] == 50_000
    assert result["max_bytes"] == 60_000
    assert result["estimated_total_bytes"] == 100_000
    assert result["requested"] == 10
    assert str(result["measured_at"]).endswith("+00:00")


def test_a_clip_that_cannot_be_sized_is_counted_not_guessed(export: Path) -> None:
    reg = audio.registry(export, "eng")
    result = audio.sample_sizes(reg, 10, _Sizes({9001: 40_000}))
    assert result["measured"] == 1
    assert result["unsized"] == 1
    assert result["estimated_total_bytes"] == 80_000


def test_the_sample_is_spread_evenly_and_capped(export: Path) -> None:
    reg = audio.registry(export, "eng")
    fake = _Sizes({9001: 1, 9005: 1})
    audio.sample_sizes(reg, 1, fake)
    assert len(fake.asked) == 1


def test_no_usable_clips_means_nothing_to_measure(export: Path) -> None:
    result = audio.sample_sizes(audio.registry(export, "tur"), 50, _Sizes({}))
    assert result["measured"] == 0
    assert result["estimated_total_bytes"] is None


def test_the_sample_asks_for_exactly_n_clips_when_there_are_more() -> None:
    clips = [tatoeba.Clip(sentence_id=i, audio_id=i, recorder="r", licence="CC0 1.0", attribution_url=None) for i in range(51)]
    reg = audio.Registry(lang="eng", export_date="2026-12-12", usable=clips, by_licence={"CC0 1.0": 51})
    fake = _Sizes({i: 1 for i in range(51)})
    audio.sample_sizes(reg, 50, fake)
    assert len(fake.asked) == 50
    assert len(set(fake.asked)) == 50


def test_failed_requests_are_counted_by_status(export: Path) -> None:
    result = audio.sample_sizes(audio.registry(export, "eng"), 10, _Sizes({9001: 40_000}))
    assert result["unsized_by_status"] == {"404": 1}


def test_a_sample_of_zero_is_refused(export: Path) -> None:
    import pytest

    with pytest.raises(ValueError):
        audio.sample_sizes(audio.registry(export, "eng"), 0, _Sizes({}))


def test_a_course_counts_clips_only_on_its_kept_pairs(export: Path) -> None:
    result = audio.course_summary(export, "tur")
    eng = result["eng"]
    assert isinstance(eng, dict)
    # 9001 (on 101, kept pair 1-101) counts; 9005 is on 106, whose pair is dropped.
    assert eng["usable_clips"] == 2
    assert eng["usable_on_kept_sentences"] == 1
    assert result["tur"] == audio.registry(export, "tur").summary(set())
