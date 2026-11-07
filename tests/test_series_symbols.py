"""One symbol, one meaning, from one volume to the next.

2026-10-31, an in-order read of the six volumes then written found that a reader going through the
series met ρ as a contraction factor (*Seguir siendo uno mismo*), then as tanh t (*Empujar una
regla*, *Reglas que sobreviven al calor*), then as a contraction factor again (*La carrera de las
reglas*); φ as the free energy (*La atención tiene energía libre*) and the automaton rule
(*Empujar una regla*) in consecutive volumes; and «brecha» bold-defined as a distance (*La libertad
no se siente; se mide*) and as the key gap (*Reglas que sobreviven al calor*). Each volume was right
on its own. The cost was in the sequence, which no per-volume guard sees. (Titles, not numbers: the
series was renumbered again the same day, and the registry below is keyed by the current numbers.)

So every Greek symbol a volume uses is registered here with its meaning, per volume:
- a symbol a volume uses but the registry does not list for it fails, so a new use is a decision;
- two consecutive volumes that use one symbol must register the same meaning;
- a term set in bold, the way the volumes define things, in more than one volume must be listed
  in RESTATED as the same object, restated so the later volume reads alone.
Latin letters are not covered: too many of them are ordinary words or indices to classify.
"""

import re
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent

GREEK = (
    r"\\(alpha|beta|gamma|delta|Delta|varepsilon|epsilon|eta|theta|kappa|lambda|mu|nu|xi|pi|"
    r"rho|sigma|tau|varphi|phi|Phi|chi|psi|omega|Omega)\b"
)

# symbol -> {volume: meaning}
REGISTRY = {
    "gamma": {
        1: "pendiente de la curva de reacción",
        2: "pendiente de la curva de reacción",
        3: "pendiente de la curva de reacción",
    },
    "xi": {1: "punto intermedio del valor medio"},
    "lambda": {2: "autovalor", 3: "autovalor", 4: "autovalor"},
    "rho": {
        2: "radio espectral, factor de contracción",
        4: "radio espectral, factor de contracción",
    },
    "Delta": {3: "1 - alpha beta", 4: "1 - alpha beta"},
    "alpha": {3: "pendiente del perseguidor", 4: "pendiente del perseguidor"},
    "beta": {3: "pendiente del evasor", 4: "pendiente del evasor"},
    "theta": {3: "reglas de los jugadores", 4: "reglas de los jugadores"},
    "omega": {3: "frecuencia angular del giro", 4: "frecuencia angular del giro"},
    "eta": {5: "paso", 6: "paso"},
    "kappa": {5: "disipación mínima del lazo"},
    "varphi": {6: "regla de autómata"},
    "tau": {
        6: "inversa de la temperatura por celda, 1/(nT)",
        7: "inversa de la temperatura por celda, 1/(nT)",
    },
    "sigma": {6: "correlación tanh tau", 7: "correlación tanh tau"},
    "psi": {7: "factor de una regla separable"},
    "delta": {7: "separación mínima entre valores"},
    "mu": {8: "descuento por paso"},
}

# bold-defined terms that recur, each the same object restated so the later volume reads alone
RESTATED = {
    "separación",
    "valores",
    "autómata celular",
    "lectura",
    "regla 90",
    "acoplamiento",
    "punto de asiento",
    "consulta",
    "clave",
    "valor",
    "autovalor",
    "vecindario",
    "mayoría",
    "determinante",
}


def volumes() -> dict[int, str]:
    out = {}
    for p in (ROOT / "manuscript").glob("volumen-*.md"):
        m = re.match(r"volumen-(\d+)-", p.name)
        assert m, p.name
        out[int(m.group(1))] = p.read_text(encoding="utf-8")
    return out


def symbol_problems(vols: dict[int, str], registry: dict) -> list[str]:
    problems = []
    used = {n: set(re.findall(GREEK, t)) for n, t in vols.items()}
    for n, syms in sorted(used.items()):
        for s in sorted(syms):
            if n not in registry.get(s, {}):
                problems.append(f"volume {n} uses \\{s}, not registered for it")
    for s, per in registry.items():
        for n in per:
            if n in used and s not in used[n]:
                problems.append(f"\\{s} registered for volume {n}, which no longer uses it")
        for n in per:
            if n + 1 in per and per[n] != per[n + 1]:
                problems.append(
                    f"\\{s} means «{per[n]}» in volume {n} and «{per[n + 1]}» in {n + 1}"
                )
    return problems


def bold_terms(vols: dict[int, str]) -> dict[str, set[int]]:
    seen: dict[str, set[int]] = {}
    for n, t in vols.items():
        for b in re.findall(r"\*\*([a-záéíóúñ][^*]{1,40}?)\*\*", t):
            seen.setdefault(b.lower().rstrip("."), set()).add(n)
    return seen


def test_every_symbol_keeps_its_meaning_from_one_volume_to_the_next():
    problems = symbol_problems(volumes(), REGISTRY)
    assert not problems, problems


def test_a_term_defined_twice_is_the_same_object():
    repeated = {k for k, v in bold_terms(volumes()).items() if len(v) > 1}
    assert not repeated - RESTATED, (
        f"bold terms in several volumes, unacknowledged: {repeated - RESTATED}"
    )
    assert not RESTATED - repeated, f"RESTATED entries no longer repeated: {RESTATED - repeated}"


def test_symbol_guard_is_not_vacuous():
    vols = {1: r"$\rho$ radio", 2: r"$\rho=\tanh t$"}
    reg = {"rho": {1: "radio espectral", 2: "correlación"}}
    assert any("means" in p for p in symbol_problems(vols, reg))
    assert any("not registered" in p for p in symbol_problems({1: r"$\mu$"}, {}))


# Every LaTeX command the volumes use. 2026-10-31, renaming \varphi to F by substitution turned
# «\dot\varphi» into «\dotF», a command that does not exist, and the formula stopped rendering.
# A new command is added here on purpose; a glued one fails.
_COMMAND_WORDS = (
    "alpha approx ast bar begin beta big Big cdot chi cosh delta Delta det dot dots end eta exp "
    "frac gamma ge hat in kappa lambda langle le leftarrow ln lvert lVert mathbb mathcal mathrm "
    "mathsf max min mu ne neq omega operatorname partial pm prod propto psi qquad rangle rho "
    "rvert rVert sigma sqrt star sum tanh tau text tfrac theta to top varphi xi"
)
KNOWN_COMMANDS = set(_COMMAND_WORDS.split())


def unknown_commands(text: str) -> set[str]:
    return set(re.findall(r"\\([A-Za-z]+)", text)) - KNOWN_COMMANDS


def test_every_latex_command_in_the_volumes_exists():
    bad = {n: c for n, t in volumes().items() if (c := unknown_commands(t))}
    assert not bad, f"unknown or glued LaTeX commands: {bad}"


def test_glued_command_detector_is_not_vacuous():
    assert unknown_commands(r"$\dotF=c$") == {"dotF"}
    assert not unknown_commands(r"$\dot F=c$")


# Plain-word technical terms. 2026-10-31, a third in-order read found that the Greek-symbol and
# bold-term checks above let words drift: «lectura» meant an interpretation (volumes 1, 2, 5) and
# the attention output b (6, 7); «margen» meant 1 - rho (2, 4), a tolerance (5) and a score gap
# (7); «regla» meant a board update (2), an added constant (3, 4) and an automaton table (6, 7),
# and the sentence bridging the last two contradicted volume 3. Each term is registered per
# volume with its meaning, counted in the body only (the two link sections name the neighbours'
# objects on purpose). A meaning that changes between consecutive volumes must be named in the
# later volume by the bridge sentence in BRIDGES.
TERMS = {
    # 2026-11-06: volume 4 used «acoplamiento» for the cross terms of J while 1–2 use it for γ
    "acoplamiento": {
        1: "γ, cuánto responde el entorno a una unidad de esfuerzo",
        2: "γ, cuánto responde el entorno a una unidad de esfuerzo",
    },
    "regla": {
        3: "número que un jugador suma a su respuesta",
        4: "número que un jugador suma a su respuesta",
        5: "número que un jugador suma a su respuesta",
        6: "tabla de un autómata: el valor de cada vecindario",
        7: "tabla de un autómata: el valor de cada vecindario",
        8: "tabla de un autómata: el valor de cada vecindario",
    },
    "lectura": {
        6: "b, lo que devuelve la atención",
        7: "b, lo que devuelve la atención",
        8: "b, lo que devuelve la atención",
    },
    "margen": {
        2: "margen de continuación, 1 - rho",
        4: "margen de continuación, 1 - rho",
    },
    # 2026-11-07: an adversarial read of the thesis found «sensibilidad» defined in volume 4 and
    # proposed for the thesis with another object; registering it is what lets tests/test_thesis.py
    # see such a collision
    # 2026-11-07, comité ronda 3: the thesis said «giro» for the antisymmetric part while volumes
    # 3–4 use it for rules that circle; registering the thesis's image words lets tests/test_thesis.py
    # require that each one lands, with its sense, in the volume that owns it
    "giro": {4: "las reglas dan vueltas sin llegar: autovalores complejos de J"},
    "paisaje": {4: "la parte simétrica de J, con pozos y lomas"},
    "duda": {6: "la temperatura: cuánto reparte la atención entre lo que se parece"},
    "sensibilidad": {
        4: "cuánto se mueven las posiciones asentadas cuando una regla se mueve un poco",
    },
    "conducta": {
        1: "la conducta de un oligopolio, en economía",
        5: "b, lo que devuelve la atención",
        6: "b, lo que devuelve la atención",
    },
}
BRIDGES = {
    ("regla", 6): "«regla» nombraba otra cosa",
}


def body(text: str) -> str:
    text = re.sub(r"(?s)^---.*?---", "", text)
    text = re.sub(r"(?s)## De dónde viene\n.*?(?=\n## )", "", text)
    return re.sub(r"(?s)## Lo que sigue\n.*$", "", text)


def term_problems(vols: dict[int, str], terms=TERMS, bridges=BRIDGES) -> list[str]:
    problems = []
    for term, meanings in terms.items():
        used = {n for n, t in vols.items() if re.search(rf"(?i)\b{term}s?\b", body(t))}
        for n in sorted(used - set(meanings)):
            problems.append(f"«{term}» used in volume {n} but not registered")
        for n in sorted(set(meanings) - used):
            problems.append(f"«{term}» registered for volume {n}, which no longer uses it")
        for n in sorted(meanings):
            if n + 1 in meanings and meanings[n] != meanings[n + 1]:
                phrase = bridges.get((term, n + 1))
                if not phrase or phrase not in body(vols.get(n + 1, "")):
                    problems.append(
                        f"«{term}» means «{meanings[n]}» in {n} and «{meanings[n + 1]}» in "
                        f"{n + 1}, with no bridge sentence in {n + 1}"
                    )
    return problems


def test_every_term_keeps_its_meaning_or_names_the_change():
    problems = term_problems(volumes())
    assert not problems, problems


def test_term_guard_is_not_vacuous():
    terms = {"margen": {1: "1 - rho", 2: "tolerancia"}}
    vols = {1: "el margen es 1 - rho", 2: "un margen sobre los valores"}
    assert term_problems(vols, terms, {})
    assert not term_problems(vols, terms, {("margen", 2): "sobre los valores"})
    assert term_problems({1: "el margen", 2: "otro margen"}, {"margen": {1: "x"}}, {})


# 2026-11-06: the reading guide's series ↔ paper table is the middle layer a reader uses to go down
# from a volume to the paper; the committee read found «acoplamiento», «lazo» and «brecha» missing and
# «punto de asiento» glossed only in volume 5's sense. Every term whose meaning is tracked per volume
# must have a row there.
def guide_term_gaps(guide: str, terms=TERMS) -> list[str]:
    i = guide.index("| En la serie |")
    end = guide.find("\n\n", i)
    first = [
        line.split("|")[1].lower()
        for line in guide[i : end if end != -1 else len(guide)].split("\n")[2:]
        if line.startswith("|")
    ]
    return [t for t in terms if not any(re.search(rf"\b{t}", c) for c in first)]


def test_every_tracked_term_has_a_row_in_the_reading_guide():
    guide = (ROOT / "manuscript" / "GUIA_DE_LECTURA.md").read_text(encoding="utf-8")
    assert not guide_term_gaps(guide)


def test_guide_term_detector_is_not_vacuous():
    guide = "x\n\n| En la serie | En el paper | Qué es |\n|---|---|---|\n| regla | θ | un número |\n\nfin"
    assert guide_term_gaps(guide, {"regla": {}, "lazo": {}}) == ["lazo"]
