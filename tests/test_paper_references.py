"""The paper's «Referencias» list against its body (2026-11-06).

An identifier audit found the list healthy where it had been checked (58 DOIs and arXiv ids,
none pointing to the wrong work) and broken where nothing checked it: two entries (Black 1934,
MacFarlane y Postlethwaite 1977) had been orphaned by a rewrite that dropped the sentence citing
them, two more (Hidalgo et al. 2007, Diekmann et al. 2010) by a condensation, two were cited
without their year, Kalman 1960 carried another paper's pages, and 34 entries had no
identifier although 20 of them have one. Each check below is the cheap mechanical form of one
of those failures.
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PAPER = ROOT / "manuscript" / "paper.md"

IDENTIFIER = re.compile(
    r"doi:|arXiv:|ISBN|RePEc:|Math-Net\.Ru|hdl:|Open Library|JSTOR|PMLR"
    r"|\b[\w-]+\.(?:org|com|edu|net|ai|io|gov|ro|no|cc|pub)(?:[:/]|\b)",
    re.I,
)

# Works with no identifier anywhere, each checked at the source on 2026-11-06.
NO_ID = {
    "Hautus": "Indagationes Mathematicae 1969: not in Crossref; only the 1970 sequel has a DOI",
    "Luft": "Johari window, 1955 UCLA proceedings, never digitized",
    "Page": "Stanford InfoLab TR 1999-66: the report number is the identifier; the server was down",
}


def _split(text: str) -> tuple[str, list[str]]:
    i = text.index("\n## Referencias")
    j = text.index("\n## ", i + 5)
    items = [line for line in text[i:j].split("\n") if re.match(r"^\d+\. ", line)]
    return text[:i], items


def _authors_and_year(item: str) -> tuple[list[str], str]:
    head, year = re.match(r"^\d+\. (.*?)\((\d{4})", item).groups()
    # surnames: the words before each «, X.» initial block, split on « y » and «, »
    names = re.findall(
        r"(?:^|, |y )((?:[Vv]an |[Vv]on |de )?[A-ZÁÉÍÓÚÄÖÜ][\w'’ -]*?)(?:, [A-Z]\.|\s*$)",
        head.strip(),
    )
    return [n.strip() for n in names if n.strip()] or [head.split(",")[0].strip()], year


def uncited(text: str) -> list[str]:
    body, items = _split(text)
    low = body.lower()
    out = []
    for item in items:
        authors, year = _authors_and_year(item)
        first = authors[0].lower()
        if not any(
            year in body[m.start() - 10 : m.end() + 200] for m in re.finditer(re.escape(first), low)
        ):
            out.append(item[:90])
    return out


def unidentified(text: str) -> list[str]:
    _, items = _split(text)
    return [
        item[:90]
        for item in items
        if not IDENTIFIER.search(item) and _authors_and_year(item)[0][0] not in NO_ID
    ]


def duplicates(text: str) -> list[str]:
    _, items = _split(text)
    seen, out = {}, []
    for item in items:
        authors, year = _authors_and_year(item)
        title = re.sub(r"^.*?\(\d{4}[a-z]?\)\.\s*", "", item)[:40].lower()
        k = (authors[0], year, title)
        if k in seen:
            out.append(item[:90])
        seen[k] = item
    return out


def test_every_reference_is_cited_with_its_year():
    bad = uncited(PAPER.read_text(encoding="utf-8"))
    assert not bad, "\n".join(bad)


def test_every_reference_carries_an_identifier_or_a_reason():
    bad = unidentified(PAPER.read_text(encoding="utf-8"))
    assert not bad, "\n".join(bad)


def test_no_reference_is_listed_twice_and_numbering_is_consecutive():
    text = PAPER.read_text(encoding="utf-8")
    assert not duplicates(text)
    _, items = _split(text)
    nums = [int(re.match(r"^(\d+)\.", item).group(1)) for item in items]
    assert nums == list(range(1, len(nums) + 1))


def missing_from_bibliography(text: str, bib: str) -> list[str]:
    """DOIs and arXiv ids of the paper's list that sources/bibliografia.md does not record."""
    _, items = _split(text)
    low = bib.lower()
    out = []
    for item in items:
        for ident in re.findall(r"doi:\s*(10\.[^\s,;]+?)(?=[\s,;]|\.?$)", item) + re.findall(
            r"arXiv:\s*([\w./-]*\d{4}\.?\d{3,5})", item
        ):
            if ident.rstrip(".").lower() not in low:
                out.append(f"{ident}: {item[:70]}")
    return out


def test_every_paper_identifier_is_recorded_in_the_bibliography():
    bib = (ROOT / "sources" / "bibliografia.md").read_text(encoding="utf-8")
    bad = missing_from_bibliography(PAPER.read_text(encoding="utf-8"), bib)
    assert not bad, "\n".join(bad)


def test_reference_detectors_are_not_vacuous():
    doc = (
        "El umbral (Nyquist, 1932) y Sethares sin año.\n\n## Referencias\n\n"
        "1. Black, H. S. (1934). Stabilized feed-back amplifiers. *BSTJ*, 13(1), 1–18. doi:10.1002/x\n"
        "2. Nyquist, H. (1932). Regeneration theory. *BSTJ*, 11(1), 126–147.\n"
        "3. Sethares, W. A. (2005). *Tuning, Timbre, Spectrum, Scale*. ISBN 978-1-85233-797-1\n"
        "4. Nyquist, H. (1932). Regeneration theory. *BSTJ*, 11(1), 126–147.\n"
        "\n## Material suplementario\n"
    )
    assert any("Black" in s for s in uncited(doc))  # orphaned entry
    assert any("Sethares" in s for s in uncited(doc))  # cited without its year
    assert any("Nyquist" in s for s in unidentified(doc))
    assert duplicates(doc)
    assert missing_from_bibliography(doc, "Nyquist")  # Black's DOI is not recorded


# --- the volumes cite a work with the paper's identifier (2026-11-06) -------------------------
# The committee read found Bresnahan 1981/1982, Lau, Theocharis, O'Donnell and Geshkovski cited in
# the volumes without the identifier the paper gives them, or with another one. The paper is where
# a reader goes to check the series, so the two must point to the same record.
_ID = re.compile(r"doi:\s*10\.[^\s,;)]+|RePEc:[^\s,;)]+|arXiv:\s*\d{4}\.\d{4,5}|Math-Net\.Ru", re.I)


def volume_identifier_gaps(paper: str, volumes: dict[str, str]) -> list[str]:
    _, items = _split(paper)
    entries = []
    for item in items:
        authors, year = _authors_and_year(item)
        ids = [i.rstrip(".").lower().replace(" ", "") for i in _ID.findall(item)]
        if ids:
            entries.append((authors[0], year, ids))
    out = []
    for name, text in volumes.items():
        low = text.lower().replace(" ", "")
        for surname, year, ids in entries:
            # once per volume: the first mention may be short if «Trabajo previo» gives the record
            if re.search(rf"{re.escape(surname)}[^()\n]{{0,40}}?\(?{year}", text) and not any(
                i in low.replace("\n", "") for i in ids
            ):
                out.append(f"{name}: {surname} {year} without the paper's identifier ({ids[0]})")
    return sorted(set(out))


def _volumes() -> dict[str, str]:
    return {
        p.name: p.read_text(encoding="utf-8")
        for p in sorted((ROOT / "manuscript").glob("volumen-*.md"))
    }


def test_volumes_cite_with_the_papers_identifiers():
    bad = volume_identifier_gaps(PAPER.read_text(encoding="utf-8"), _volumes())
    assert not bad, "\n".join(bad)


def test_volume_identifier_detector_is_not_vacuous():
    paper = "x\n\n## Referencias\n\n1. Theocharis, R. D. (1960). On the stability. *RES*, 27(2). doi:10.2307/2296135\n\n## Fin\n"
    assert volume_identifier_gaps(paper, {"v": "el mismo cálculo (Theocharis, 1960, *RES* 27(2))."})
    assert not volume_identifier_gaps(
        paper, {"v": "(Theocharis, 1960, *RES* 27(2), doi:10.2307/2296135)."}
    )
