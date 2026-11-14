"""The series reads in one order, and each volume still stands alone.

2026-10-30, the author: the reading order of the series is its numbering and its writing
order, to keep the reader's load low; each volume follows from the previous one and is
self-contained at the same time. The first numbering put volume 1 (automata, attention,
Fourier) before the volume that introduces a single slope, and «leer primero el 2» was a
note beside the numbers. These checks keep the structure that fixed it:

- volumes are numbered 1, 2, …, k with no gaps, and the front matter says the same number;
- every volume after the first opens with «De dónde viene», which names the previous volume
  and says the volume can be read alone;
- every volume ends with «Lo que sigue», which names the next one.

Self-containment itself (every definition restated) is a reading job; the newcomer read of the
editorial-review skill checks it.

2026-10-31, an in-order read found the series was a tree walked depth-first, not a line: the
volume then numbered 6 (*La carrera de las reglas*) opened by naming volume 5 and passed every
check above, while its body used only volume 2's game, and changed what «regla» meant at that
seam. Naming the predecessor in a transition sentence is not depending on it. So:

- a volume must cite its predecessor in its body, outside «De dónde viene» and «Lo que sigue»;
- outside «Alcance» and «Lo que sigue», no volume cites a later one;
- a volume that returns to an earlier thread instead is a SEAM, listed below with its reason,
  and the series has at most one: two threads can merge once; a third return means the order is
  wrong again.
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def volumes() -> dict[int, str]:
    out = {}
    for p in (ROOT / "manuscript").glob("volumen-*.md"):
        m = re.match(r"volumen-(\d+)-", p.name)
        assert m, p.name
        out[int(m.group(1))] = p.read_text(encoding="utf-8")
    return out


def structure_problems(vols: dict[int, str]) -> list[str]:
    problems = []
    if sorted(vols) != list(range(1, len(vols) + 1)):
        problems.append(f"volumes are not numbered 1..k: {sorted(vols)}")
    for n, text in sorted(vols.items()):
        m = re.search(r'series:\s*".*volumen (\d+)"', text)
        if not m or int(m.group(1)) != n:
            problems.append(f"volume {n}: front matter says {m and m.group(1)}")
        if n > 1:
            sec = re.search(r"(?s)## De dónde viene\n(.*?)\n## ", text)
            if not sec:
                problems.append(f"volume {n}: no «De dónde viene»")
            elif f"volumen {n - 1}" not in sec.group(1) or "solo" not in sec.group(1):
                problems.append(
                    f"volume {n}: «De dónde viene» must name volumen {n - 1} and say it reads alone"
                )
        nxt = re.search(r"(?s)## Lo que sigue\n(.*)$", text)
        if not nxt or f"volumen {n + 1}" not in nxt.group(1):
            problems.append(f"volume {n}: «Lo que sigue» must name volumen {n + 1}")
    return problems


# volume -> (the earlier volume it actually builds on, why the series returns there)
SEAMS = {
    4: (
        2,
        (
            "the rule game (4, 5) grows out of volume 2's two players, after the identity-and-culture "
            "volume (3) took the same two players by the side of what one leaves in the other"
        ),
    ),
    6: (
        2,
        (
            "attention (6, 7, 8, 9) grows out of volume 2's single person. Cheapest first puts the "
            "game first."
        ),
    ),
}
# 2026-11-12 (author): a second seam, so that the root «identidad-cultura» (estrategia §10) has a
# volume. It builds on volume 2 (the factor and its threshold at one), never on the volume before
# it, so every placement needed one more seam; faking a dependency by naming the previous volume
# was the alternative this rule exists to prevent. Three threads now grow out of volume 2.
MAX_SEAMS = 2


def _sections(text: str) -> dict[str, str]:
    """Body text split by second-level heading, front matter dropped."""
    text = re.sub(r"(?s)^---.*?---", "", text)
    parts = re.split(r"(?m)^## (.*)$", text)
    return {parts[i].strip(): parts[i + 1] for i in range(1, len(parts) - 1, 2)}


def _cited(text: str) -> set[int]:
    out: set[int] = set()
    for m in re.finditer(r"vol[uú]men(?:es)? (\d+(?:(?:, | y )\d+)*)", text):
        out |= {int(x) for x in re.findall(r"\d+", m.group(1))}
    return out


def dependency_problems(vols: dict[int, str], seams=SEAMS) -> list[str]:
    problems = []
    if len(seams) > MAX_SEAMS:
        problems.append(f"{len(seams)} seams; the order is a tree again: {sorted(seams)}")
    for n, text in sorted(vols.items()):
        secs = _sections(text)
        body = "".join(
            v
            for k, v in secs.items()
            if k not in ("De dónde viene", "Lo que sigue")
            and k != "Alcance"
            and not k.endswith(". Alcance")
        )
        scope = "".join(v for k, v in secs.items() if k == "Alcance" or k.endswith(". Alcance"))
        later = {k for k in _cited(body) if k > n}
        if later:
            problems.append(
                f"volume {n} uses later volume(s) {sorted(later)} outside «Alcance»/«Lo que sigue»"
            )
        if n == 1:
            continue
        uses = _cited(body) | _cited(scope)
        if n in seams:
            target, _ = seams[n]
            if target not in uses or f"volumen {target}" not in secs.get("De dónde viene", ""):
                problems.append(
                    f"volume {n}: seam back to volumen {target} must be used and named in «De dónde viene»"
                )
        elif n - 1 not in _cited(body):
            problems.append(
                f"volume {n} names volumen {n - 1} only in its transitions; its body builds on "
                f"{sorted(k for k in _cited(body) if k < n)} — reorder, or list it as the one seam"
            )
    return problems


def test_each_volume_builds_on_the_one_before_it():
    problems = dependency_problems(volumes())
    assert not problems, problems


def test_dependency_detector_is_not_vacuous():
    """The pre-2026-10-31 shape: volume 3 opens from volume 2 but its body uses only volume 1."""

    def vol(n, body):
        return (
            f'series: "x — volumen {n}"\n## De dónde viene\n\nEl volumen {n - 1} ... solo.\n'
            f"## 1. A\n\n{body}\n## Lo que sigue\n\nEl volumen {n + 1} ..."
        )

    ok = {
        1: "## 1. A\n\nx\n## Lo que sigue\n\nEl volumen 2",
        2: vol(2, "como en el volumen 1"),
        3: vol(3, "como en el volumen 2"),
    }
    assert dependency_problems(ok, seams={}) == []
    jump = {**ok, 3: vol(3, "vuelve al juego del volumen 1")}
    assert dependency_problems(jump, seams={})
    forward = {**ok, 2: vol(2, "como en el volumen 1 y el volumen 3")}
    assert dependency_problems(forward, seams={})
    assert dependency_problems(ok, seams={2: (1, ""), 3: (1, "")})  # two seams


def test_the_series_reads_in_order_and_each_volume_stands_alone():
    problems = structure_problems(volumes())
    assert not problems, problems


def test_series_structure_detector_is_not_vacuous():
    ok = {
        1: 'series: "x — volumen 1"\n## Resumen\n\n## Lo que sigue\n\nEl volumen 2 ...',
        2: 'series: "x — volumen 2"\n## De dónde viene\n\nEl volumen 1 ... se puede leer solo.\n## 1. A\n\n## Lo que sigue\n\nEl volumen 3 ...',
    }
    assert structure_problems(ok) == []
    gap = {1: ok[1], 3: ok[2].replace("volumen 2", "volumen 3")}
    assert structure_problems(gap)
    no_link = {1: ok[1], 2: ok[2].replace("## De dónde viene", "## Otra cosa")}
    assert structure_problems(no_link)


# 2026-10-31, the volume plan says one sitting, 1,500 to 2,000 words, and the editorial skill says
# «a volume that runs well past the others' length is two volumes». Nothing measured it, and
# *Reglas que sobreviven al calor* grew to 2,898 words with four ideas before a reader noticed;
# split into *Reglas que sobreviven al calor* (rounding) and *El peso de la clave correcta*
# (sampling and a trained network). The ceiling leaves room for restating definitions, which
# self-containment requires, and stops a fifth concept from moving in quietly.
MAX_WORDS = 2400


def _readable(text: str) -> str:
    text = re.sub(r"(?s)^---.*?---", "", text)
    text = re.sub(r"(?s)<!--.*?-->", "", text)
    return re.sub(r"(?m)^\[[^\]]+\]: .*$", "", text)


def length_problems(vols: dict[int, str], ceiling: int = MAX_WORDS) -> list[str]:
    return [
        f"volume {n}: {w} words, over {ceiling}: one sitting, one concept; split it"
        for n, text in sorted(vols.items())
        # what is read: no front matter, no link-definition lines, no HTML comments (2026-11-06:
        # the generated «En el paper» column added a definition line per cited result)
        if (w := len(_readable(text).split())) > ceiling
    ]


def test_each_volume_is_one_sitting():
    problems = length_problems(volumes())
    assert not problems, problems


def test_length_detector_is_not_vacuous():
    assert length_problems({1: "palabra " * 10}, ceiling=5)
    assert not length_problems({1: "palabra " * 5}, ceiling=5)


_JARGON = re.compile(r"(?i)\b(consulta|claves?|virtud(es)?|operador de ruido|fourier|softmax)\b")


def hook_problems(text: str) -> list[str]:
    """The abstract opens on a hook in plain words (editorial-review, context test 1): its first sentence
    stays short and uses none of the project's vocabulary before defining it (2026-11-14: volume 7 opened
    on 30 words of «fórmula de atención… regla de un autómata celular… versión borrosa»)."""
    body = text[text.index("## Resumen") + len("## Resumen") :].strip()
    first = re.split(r"(?<=[.?!])\s", body, maxsplit=1)[0]
    out = []
    if len(first.split()) > 25:
        out.append(f"{len(first.split())} words")
    if _JARGON.search(first):
        out.append(f"jargon «{_JARGON.search(first).group(0)}»")
    return out


def test_every_volume_opens_on_a_plain_hook():
    bad = {
        p.name: hook_problems(p.read_text(encoding="utf-8"))
        for p in sorted((ROOT / "manuscript").glob("volumen-*.md"))
    }
    bad = {k: v for k, v in bad.items() if v}
    assert not bad, bad
    old = "## Resumen\n\nLa fórmula de atención de los modelos de lenguaje, aplicada a la regla de un autómata celular como el Juego de la Vida, devuelve una versión borrosa de la regla. Más."
    assert hook_problems(old)
