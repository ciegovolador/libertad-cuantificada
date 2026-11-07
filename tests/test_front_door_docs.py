"""The repository's front door says the same thing as the paper, and shows every page.

Found 2026-10-13 (approachability audit): the project carried three subtitles at once
(paper front matter; CITATION.cff and README's BibTeX; the living paper's description), the
README listed seven labs when the site had eleven, and CITATION.cff -- the first text GitHub
shows -- called the slow-game result "exacto y demostrado" while the paper states it as
local and conditional. The title now lives once, in manuscript/paper.md's front matter
(`paper_refs.front_matter()`); these checks keep the copies that cannot read it in step.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
import nav_map  # noqa: E402
import paper_refs  # noqa: E402

FM = paper_refs.front_matter()
README = (ROOT / "README.md").read_text(encoding="utf-8")
CITATION = (ROOT / "CITATION.cff").read_text(encoding="utf-8")


def _flat(text: str) -> str:
    return " ".join(text.split())


# 2026-10-30, the author: «Libertad cuantificada y reglas de autómatas» is the title of the
# work, not negotiable, with no subtitle and no author line for now. The title is pinned here
# so that a rewrite cannot drift it, and every copy carries it bare.
TITLE = "Libertad cuantificada y reglas de autómatas"


def test_the_work_has_its_fixed_title_and_no_subtitle():
    assert FM["title"] == TITLE
    assert "subtitle" not in FM, "the work has no subtitle (author's decision, 2026-10-30)"


def test_readme_title_is_the_paper_title():
    assert README.splitlines()[0] == f"# {FM['title']}"


def test_citation_title_is_the_paper_title():
    m = re.search(r'^title: "(.*)"$', CITATION, re.M)
    assert m and m.group(1) == FM["title"], m and m.group(1)


def test_readme_bibtex_title_matches():
    m = re.search(r"title\s*=\s*\{(.*?)\},", README, re.S)
    assert m and _flat(m.group(1)) == FM["title"], m and m.group(1)


def test_readme_lists_every_page_of_the_site():
    missing = [
        e["slug"]
        for e in nav_map.ROUTE
        if e["slug"] != "portada"
        and f"artifacts/web/{'coq/' if e['slug'] == 'coq' else e['slug'] + '.html'}" not in README
    ]
    assert not missing, f"README.md no lista: {missing}"


# Result and section numbers move when the paper is renumbered; the README is not built,
# so it cannot resolve [[ref:...]] tokens -- it describes in words instead.
NUMBERED = re.compile(
    r"\b(?:Definici[oó]n|Proposici[oó]n|Proposiciones|Observaci[oó]n|Corolario|Teorema|Lema)\s+\d+"
    r"|§\s*\d|\bAp[eé]ndices?\s+[A-Z]\b"
)


def test_front_door_carries_no_paper_numbers():
    bad = [
        f"{name}: {m.group(0)}"
        for name, text in (("README.md", README), ("CITATION.cff", CITATION))
        for m in NUMBERED.finditer(text)
    ]
    assert not bad, "\n".join(bad)
    assert NUMBERED.search("ver Apéndices E, F y L.3") and NUMBERED.search("(Teorema 1)")


def test_doc_indexes_are_current():
    """sources/INDEX.md and reviews/INDEX.md are generated; a new note must show up in them."""
    import subprocess

    res = subprocess.run(
        [sys.executable, str(ROOT / "analysis" / "build_doc_indexes.py"), "--check"],
        capture_output=True,
        text=True,
    )
    assert res.returncode == 0, res.stdout + res.stderr


def first_step_paths(readme: str) -> list[str]:
    section = readme.split("## Por dónde empezar", 1)[1].split("\n## ", 1)[0]
    first = re.split(r"\n(?=\d+\. )", section.strip())[0]
    return re.findall(r"\]\(([^)#]+)\)", first)


def test_readme_first_step_exists_in_a_fresh_clone():
    """The first step used to send readers to artifacts/web/index.html and artifacts/paper.pdf,
    both gitignored: a fresh clone had neither (found 2026-10-15). Whatever step 1 links to
    must be a file git tracks."""
    import subprocess

    tracked = set(
        subprocess.run(["git", "ls-files"], cwd=ROOT, capture_output=True, text=True).stdout.split()
    )
    paths = first_step_paths((ROOT / "README.md").read_text(encoding="utf-8"))
    assert paths, "step 1 of «Por dónde empezar» links no file"
    assert all(p in tracked for p in paths), [p for p in paths if p not in tracked]


def test_first_step_detector_sees_an_untracked_target():
    old = "## Por dónde empezar\n\n1. **El sitio** ([index](artifacts/web/index.html)): x\n2. y\n"
    assert first_step_paths(old) == ["artifacts/web/index.html"]


def test_every_tracked_root_file_is_explained_in_the_readme():
    """A newcomer could not tell the plan files, one-off scripts and agent instructions at the
    root from the project's real entry points (found 2026-10-15). Every tracked root file must
    be named in README's «Estructura del repositorio» section, so a new one gets explained."""
    import subprocess

    root_files = [
        p
        for p in subprocess.run(
            ["git", "ls-files"], cwd=ROOT, capture_output=True, text=True
        ).stdout.split()
        if "/" not in p
    ]
    readme = (ROOT / "README.md").read_text(encoding="utf-8")
    section = readme.split("## Estructura del repositorio", 1)[1].split("\n## ", 1)[0]
    missing = [p for p in root_files if p not in section]
    assert not missing, missing


def _series_titles() -> list[str]:
    out = {}
    for p in (ROOT / "manuscript").glob("volumen-*.md"):
        n = int(re.match(r"volumen-(\d+)-", p.name).group(1))
        m = re.search(r'^title:\s*"(.+)"', p.read_text(encoding="utf-8"), re.M)
        out[n] = m.group(1)
    return [out[n] for n in sorted(out)]


def test_front_door_presents_the_series_in_order():
    """2026-10-31, the publishing committee: README, the reading guide and CITATION.cff named
    «volumen» zero times while eight volumes existed, and the README called everything but the
    paper «material de trabajo». No guard asked. Now the README lists every volume title in reading
    order, the guide carries the series↔paper correspondence table, and CITATION names the series."""
    titles = _series_titles()
    positions = [README.find(t) for t in titles]
    assert all(i >= 0 for i in positions), [
        t for t, i in zip(titles, positions, strict=True) if i < 0
    ]
    assert positions == sorted(positions), "README lists the volumes out of reading order"
    guide = (ROOT / "manuscript" / "GUIA_DE_LECTURA.md").read_text(encoding="utf-8")
    assert "## Si se llega desde la serie" in guide and "| En la serie | En el paper |" in guide
    assert "serie de" in CITATION and "volúmenes" in CITATION


def front_door_disagreements() -> list[str]:
    """Title, author line and licenses must agree across CITATION.cff, .zenodo.json, LICENSE and the
    README (comité, ronda 3, 2026-11-07: LICENSE said «M.», CITATION «Proyecto libertad», and
    .zenodo.json declared only CC BY)."""
    import json

    zen = json.loads((ROOT / ".zenodo.json").read_text(encoding="utf-8"))
    lic = (ROOT / "LICENSE").read_text(encoding="utf-8")
    out = []
    if zen["title"] != FM["title"] or FM["title"] not in CITATION or FM["title"] not in lic:
        out.append("title differs")
    author = zen["creators"][0]["name"]
    if f'name: "{author}"' not in CITATION or author not in lic:
        out.append(f"author line differs from {author!r}")
    if '"CC-BY-4.0"' not in CITATION or '"MIT"' not in CITATION or "MIT" not in zen["description"]:
        out.append("licenses differ: text CC BY 4.0, code MIT")
    # YAML and JSON cannot carry a count marker (the comment would show): compare the word instead
    import sys

    sys.path.insert(0, str(ROOT / "analysis"))
    import counts

    word = counts.VALUES["volumes_es"]()
    for name, text in (("CITATION.cff", CITATION), (".zenodo.json", zen["description"])):
        for said in re.findall(r"\b(\w+) volúmenes\b", text):
            if said in counts._ES and said != word:
                out.append(f"{name} says {said} volúmenes, the series has {word}")
    return out


def test_front_door_files_agree_on_title_author_and_licenses():
    bad = front_door_disagreements()
    assert not bad, bad
