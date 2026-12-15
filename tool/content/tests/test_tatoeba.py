from __future__ import annotations

from pathlib import Path

from spark_content import tatoeba


def test_a_carriage_return_inside_a_sentence_stays_in_its_row(tmp_path: Path) -> None:
    path = tmp_path / "s.tsv"
    path.write_bytes("1\ttur\tA\rB\tali\t\\N\t\\N\n2\ttur\tC\tali\t\\N\t\\N\n".encode())
    found = tatoeba.sentences(path)
    assert found[1].text == "A\rB"
    assert found[2].text == "C"
