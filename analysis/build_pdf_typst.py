#!/usr/bin/env python3
"""Render manuscript/paper.md to a publication-quality PDF via Typst.

Replaces the previous Chromium/CSS-Paged-Media pipeline (removed; build_pdf.py now
writes only the HTML and delegates the PDF here) with a real typesetting engine. CSS Paged
Media is a best-effort browser approximation of pagination; it required five
separate rounds of patching (orphan headings, oversized blocks forced onto
fresh pages, lazy-loaded images never decoding under headless print, orphan/
widow thresholds fighting short paragraphs) and each fix could surface a new
edge case. Typst has deterministic, purpose-built layout algorithms (the
same category of tool — TeX/LaTeX being the other major one — that actual
academic publishers use), so this is a different category of fix, not one
more patch.

Pipeline:
    manuscript/paper.md
      -> strip YAML front matter (kept for the hand-built title block below;
         Pandoc's raw `-t typst` writer, without --standalone/--template,
         does not emit one)
      -> strip \\big/\\Big/\\bigl/\\bigr/... (LaTeX manual delimiter-sizing;
         Typst auto-sizes delimiters natively and Pandoc's texmath -> Typst
         math writer mishandles these, emitting a broken #scale() hack)
      -> rewrite image paths to be root-relative (../artifacts/x.png in the
         source, relative to manuscript/, isn't reachable from wherever
         Typst's project root ends up; root-relative paths always resolve)
      -> Pandoc (-f markdown -t typst): Markdown -> Typst markup, including
         native math (texmath), tables, footnotes, figures
      -> prepend a hand-written preamble (page geometry, fonts, heading
         styles, the shaded/left-ruled box for Definición/Proposición/...
         statements, table styling) + a title block built from the YAML
         front matter
      -> `typst compile` (--root repo root, so /artifacts/... resolves)

Usage:
    python analysis/build_pdf_typst.py

Requires `pandoc` and `typst` on PATH (both are standalone static binaries,
no LaTeX/TeXLive install needed — see README for where to fetch them).
"""

import datetime
import functools
import hashlib
import re
import subprocess
import tempfile
import sys
from collections.abc import Callable
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "manuscript" / "paper.md"
OUT_TYP = ROOT / "artifacts" / "paper.typ"
OUT_PDF = ROOT / "artifacts" / "paper.pdf"
WEB_COPY = ROOT / "artifacts" / "web" / "paper.pdf"

# LaTeX manual delimiter-sizing commands: Typst's math mode auto-sizes
# delimiters, so these can simply be dropped, keeping the delimiter itself.
BIG_CMD_RE = re.compile(r"\\[Bb]ig{1,2}[lr]?(?=[(){}\[\]|.])")

# LaTeX manual spacing commands (\, thin, \; medium, \! negative thin): kept
# as plain spaces. Pandoc's Typst math writer renders \, as the bare Typst
# keyword `thin`, which — with no separating whitespace in the writer's own
# output — silently concatenates onto whatever token precedes it (e.g. a
# superscript `^t` immediately followed by `\,` becomes the single unknown
# identifier `tthin`). Typst's own automatic math spacing is good enough
# that the fine distinction isn't worth the fragility.
SPACING_CMD_RE = re.compile(r"\\[,;!](?=[^a-zA-Z]|$)")


def parse_front_matter(text: str) -> tuple[dict[str, str], str]:
    meta: dict[str, str] = {}
    if text.startswith("---"):
        end = text.find("\n---", 3)
        if end != -1:
            block = text[3:end].strip()
            body = text[end + 4 :].lstrip("\n")
            for line in block.splitlines():
                if ":" in line:
                    k, v = line.split(":", 1)
                    meta[k.strip()] = v.strip().strip('"').strip("'")
            return meta, body
    return meta, text


def preprocess(body: str) -> str:
    body = BIG_CMD_RE.sub("", body)
    # One-off: a bare space between a superscript exponent and a following
    # \|...\| (norm) is insignificant in TeX math and correctly dropped by
    # Pandoc's math parser — but Pandoc's Typst writer then emits the
    # exponent's bare identifier immediately adjacent to the next token's
    # keyword (e.g. Typst's `parallel` for \|), which Typst parses as one
    # glued identifier (`tparallel`). An explicit \cdot forces real spacing
    # on both sides; safe here since juxtaposition already meant
    # multiplication in this specific expression. Must run before the
    # general spacing-command substitution below, which would otherwise
    # consume the \, this pattern matches on.
    body = body.replace(r"|\lambda|^t\,\|p\|", r"|\lambda|^t\cdot\|p\|")
    # Same glue bug, third occurrence: `\parallel E^t p \parallel` -> Typst
    # emits `parallel E^t p parallel`; the `t` from `E^t` glues to `parallel`.
    # Insert \cdot (mathematically apt: scalar × vector) to force spacing.
    body = body.replace(r"\parallel E^t p \parallel", r"\parallel E^t \cdot p \parallel")
    # Same glue bug, second (and per a full-document grep, last) occurrence:
    # `^{\top}\nabla_x` -> Typst's writer emits `top` immediately glued to
    # `nabla_x` with no separator ("topnabla_x"). \cdot is mathematically
    # apt here too (transpose of a Jacobian times a gradient — a genuine
    # product), and forces real spacing Typst's writer won't drop.
    body = body.replace(r"^{\top}\nabla_x", r"^{\top}\cdot\nabla_x")
    body = SPACING_CMD_RE.sub(" ", body)
    # A mid-word "·" (e.g. "adaptativa·heterogénea") has no whitespace
    # around it, so it's not a legal line-break point — inside a narrow
    # table column this overflows past the column/page edge instead of
    # wrapping (found live in the Apéndice H rule-taxonomy table). A
    # zero-width space right after "·" is an invisible break opportunity:
    # same rendered text, but now wrappable when the column is too narrow.
    body = re.sub(r"(?<=[a-záéíóúñ])·(?=[a-záéíóúñ])", "·​", body)
    # ](../artifacts/foo.png) -> ](/artifacts/foo.png): root-relative, so it
    # resolves regardless of where the intermediate .md/.typ files live.
    body = re.sub(r"\]\(\.\./artifacts/", "](/artifacts/", body)
    return body


PREAMBLE = r"""
#set page(
  paper: "us-letter",
  margin: 1in,
  footer: context [
    #set align(center)
    #set text(size: 9pt)
    #counter(page).display() / #counter(page).final().at(0)
    #h(0.6em) · #h(0.6em)
    #text(fill: rgb("#999999"), size: 7.5pt)[__BUILD_FINGERPRINT__]
  ],
)
#set text(font: ("Libertinus Serif", "New Computer Modern", "DejaVu Serif"), size: 10.8pt, lang: "es", hyphenate: false)
#set par(justify: true, leading: 0.65em, first-line-indent: 0pt)
#set heading(numbering: none)
#show heading.where(level: 2): it => block(above: 1.5em, below: 0.6em, sticky: true)[
  #set text(size: 12.5pt, weight: "bold")
  #it.body
]
#show heading.where(level: 3): it => block(above: 1.3em, below: 0.5em, sticky: true)[
  #set text(size: 11.3pt, weight: "bold")
  #it.body
]
#show heading.where(level: 4): it => block(above: 1.1em, below: 0.4em, sticky: true)[
  #set text(size: 10.8pt, weight: "bold", style: "italic")
  #it.body
]

// Some source display equations are long enough (several comma-separated
// clauses on one line, e.g. Definición 7's "capa lenta" formula) that
// Typst's default math layout — unlike a paragraph, it does not wrap —
// overflows the page margins on both sides rather than shrinking or
// breaking. Auto-shrink any block equation wider than its available
// width (which correctly accounts for the shaded statement boxes' own
// inset, since layout() measures the actual surrounding container, not
// just the page) instead of hunting down and hand-fixing every long
// equation in the document one at a time.
#show math.equation.where(block: true): it => layout(size => {
  let natural = measure(it)
  if natural.width > size.width {
    let ratio = size.width / natural.width
    box(width: size.width, scale(x: ratio * 100%, y: ratio * 100%, origin: top + left, reflow: true)[#it])
  } else {
    it
  }
})

// Formal-statement boxes (Definición/Observación/Proposición/Teorema/Lema/
// Corolario/Hecho): shaded background + left rule, matching the paper's
// established visual language. breakable:true lets a long statement (e.g.
// Proposición 8, 60+ lines) split across a page instead of being forced
// whole onto a fresh one — the CSS pipeline's worst recurring bug.
#show quote.where(block: true): it => block(
  fill: rgb("#fafaf8"),
  stroke: (left: 2.5pt + rgb("#bbbbbb")),
  inset: (left: 1.1em, right: 0.9em, top: 0.6em, bottom: 0.6em),
  width: 100%,
  breakable: true,
  it.body,
)

#set table(stroke: (x, y) => if y == 0 { (bottom: 1.2pt) } else { (bottom: 0.5pt + gray) })
#show table.cell.where(y: 0): set text(weight: "bold")
#set figure(gap: 0.8em)
#show figure.caption: set text(size: 9.2pt, style: "normal", fill: rgb("#555555"))
#show figure.caption: it => block(width: 100%, align(left, it))

#show link: set text(fill: rgb("#111111"))
#show raw: set text(font: ("DejaVu Sans Mono", "Liberation Mono"), size: 0.92em)
"""


# Pandoc's Typst math writer emits a one-character superscript/subscript glued to
# the next token with no space (`^t\,\|p\|` -> `^tparallel`, `(D_xF)^tx` -> `^tx`,
# `^{\top}\cdot` -> `^topdot.op`), and Typst then reads one unknown identifier.
# Braces in the LaTeX source do not help: pandoc drops them for one-character scripts.
# This used to be handled by a hand-kept list of literal replacements, one per instance,
# so every new formula with the pattern broke the PDF build until someone added its
# entry. `split_glued_scripts` handles the pattern itself: for each identifier glued to
# `^`/`_` inside math, it asks Typst whether the identifier exists, and if it does not,
# it splits it at the point where both halves are names Typst knows (`t`+`parallel`,
# `top`+`chevron.l`). A real multi-letter script such as `_max` exists and is left
# alone, which is what the discarded regex heuristic could not tell apart.
_SCRIPT_GLUE = re.compile(r"([\^_])([A-Za-z][A-Za-z0-9.]*[A-Za-z0-9])")
_known_cache: dict[str, bool] = {}


def typst_knows(name: str) -> bool:
    """True if `name` is a defined identifier in Typst math (one-letter names always are)."""
    if len(name) == 1:
        return True
    if name not in _known_cache:
        with tempfile.TemporaryDirectory() as d:
            src = Path(d) / "probe.typ"
            src.write_text(f"${name}$\n", encoding="utf-8")
            r = subprocess.run(
                ["typst", "compile", str(src), str(Path(d) / "probe.pdf")],
                capture_output=True, text=True,
            )
        _known_cache[name] = r.returncode == 0
    return _known_cache[name]


def _split(tok: str) -> str | None:
    """Split an unknown glued identifier into two known parts, longest known head first."""
    for k in range(len(tok) - 1, 0, -1):
        head, tail = tok[:k], tok[k:]
        if typst_knows(head) and typst_knows(tail):
            return f"{head} {tail}"
    return None


def split_glued_scripts(typ_src: str) -> str:
    def fix_math(seg: str) -> str:
        def sub(m: re.Match[str]) -> str:
            tok = m.group(2)
            if typst_knows(tok):
                return str(m.group(0))
            fixed = _split(tok)
            return str(m.group(1)) + fixed if fixed else str(m.group(0))

        return _SCRIPT_GLUE.sub(sub, seg)

    # Math segments are delimited by unescaped `$` in pandoc's Typst output.
    parts = re.split(r"(?<!\\)(\$)", typ_src)
    out, in_math = [], False
    for part in parts:
        if part == "$":
            in_math = not in_math
            out.append(part)
        else:
            out.append(fix_math(part) if in_math else part)
    return "".join(out)


KNOWN_GLUE_FIXES = (
    # Pandoc's Typst writer emits `#horizontalrule` for Markdown `---`
    # horizontal rules, but Typst has no such function. Replace with
    # a full-width line rule.
    ("#horizontalrule", "#line(length: 100%)"),
    # Multi-hyphen compound terms: Typst's line-breaker, when it needs to
    # wrap a long doubly-hyphenated word like "libertad-de-meta", was
    # observed inserting a spurious duplicate hyphen at the wrap point
    # (hyphenate:false does not affect this — it's about *explicit*
    # hyphens, not automatic ones). Non-breaking hyphens (U+2011) keep
    # these frequent, load-bearing terms of art visually intact.
    ("libertad-de-meta", "libertad‑de‑meta"),
    ("libertad-de-continuación", "libertad‑de‑continuación"),
)


def fix_known_glue_bugs(typ_src: str) -> str:
    # Apply line-by-line, skipping Pandoc's auto-generated heading anchor
    # labels (`<la-libertad-de-continuación>`) — Typst labels must be plain
    # ASCII identifiers, and the non-breaking-hyphen fixes above would
    # otherwise corrupt them ("unclosed label" compile error).
    lines = typ_src.split("\n")
    for i, line in enumerate(lines):
        if line.startswith("<") and line.endswith(">"):
            continue
        for bad, good in KNOWN_GLUE_FIXES:
            line = line.replace(bad, good)
        lines[i] = line
    return "\n".join(lines)


# The Apéndice A symbol table (~47 rows, multi-page) has one row that
# renders overlapping/garbled specifically when it lands straddling a page
# boundary — a minimal single-row reproduction outside the full document
# renders that exact content correctly, so the bug is in pagination, not
# content. table.cell(breakable: false) on the row didn't fix it, and
# neither did forcing the table to start at the top of a fresh page
# (#pagebreak before it) — the bad row is deep inside the table's own
# multi-page span regardless of where the table starts. Pandoc wraps every
# table in #figure(align(center)[#table(...)]), and Typst's figure() may
# not compose cleanly with a table breaking across pages the way a bare
# table does — none of this document's tables have captions (figure() is
# only needed for the two real image figures), so unwrap tables from their
# figure() wrapper entirely and let them flow as plain tables.
def unwrap_table_figures(typ_src: str) -> str:
    # Pandoc emits table figures as:
    #   #figure(
    #     align(center)[#table( ... )]
    #     , kind: table
    #     )
    # i.e. `align(center)[...]` (bracket-delimited content, not parens) is
    # only PART of #figure(...)'s parenthesized argument list — the trailing
    # `, kind: table` is a second argument that must be discarded too, not
    # kept as if it were part of the align/table content (an earlier version
    # of this function took everything up to #figure's matching ")",
    # including that trailer, which then printed as bare literal text once
    # outside a real function call: "] , kind: table").
    outer_marker = "#figure(\n  align(center)[#table("
    inner_marker = "align(center)["
    out = []
    i = 0
    n_unwrapped = 0
    while True:
        j = typ_src.find(outer_marker, i)
        if j == -1:
            out.append(typ_src[i:])
            break
        out.append(typ_src[i:j])
        align_start = j + len("#figure(\n  ")
        assert typ_src[align_start:].startswith(inner_marker)
        # Find the matching "]" for align(center)['s "[", by bracket depth
        # (table cell content can itself contain "[...]" content blocks, so
        # this has to be a real counter, not a next-"]" search).
        depth = 1
        k = align_start + len(inner_marker)
        while depth > 0:
            if k >= len(typ_src):
                raise RuntimeError("unterminated align(center)[...] table block in typst output")
            if typ_src[k] == "[":
                depth += 1
            elif typ_src[k] == "]":
                depth -= 1
            k += 1
        # "#" prefix restored: inside #figure(...)'s argument list this was
        # already in code mode, so "align(center)[...]" needed no "#" of its
        # own — but once unwrapped to sit directly in markup/prose context,
        # omitting it left "align(center)" printing as literal visible text
        # before every table (a content block `[...]` is valid bare markup,
        # so Typst didn't error — it just silently mis-rendered).
        out.append("#" + typ_src[align_start:k])
        # Skip the rest of #figure(...)'s args (e.g. ", kind: table") from the
        # end of the align block. Starting at k avoids rescanning content blocks,
        # where parens in text can desync a naive counter.
        depth = 1
        m = k
        while depth > 0:
            if m >= len(typ_src):
                raise RuntimeError("unterminated #figure(...) table wrapper in typst output")
            if typ_src[m] == "(":
                depth += 1
            elif typ_src[m] == ")":
                depth -= 1
            m += 1
        n_unwrapped += 1
        i = m
    # A source with no tables (Apéndices H and M, cut as one monograph on 2026-11-13) legitimately has
    # nothing to unwrap; the shape-change alarm is for output that HAS tables in an unknown wrapping.
    if n_unwrapped == 0 and re.search(r"\btable\(", typ_src):  # any table call, with or without «#»
        raise RuntimeError(
            "No table figure()s found to unwrap — Pandoc's table-wrapping "
            "output shape changed; update the markers above."
        )
    return "".join(out)


def title_block(meta: dict[str, str]) -> str:
    title = meta.get("title", "").replace('"', '\\"')
    author = meta.get("author", "")
    date = meta.get("date", "")
    byline = " · ".join(x for x in (author, date) if x)
    return f"""
#align(center)[
  #text(size: 17pt, weight: "bold")[{title}]
  #v(0.6em)
  #line(length: 3.2em, stroke: 0.8pt)
  #v(0.6em)
  #text(size: 10.5pt, fill: rgb("#555555"))[{byline}]
]
#v(1.2em)
"""


# A visible build fingerprint in the page footer (short content hash +
# build date) exists for exactly one reason: to make a stale copy
# self-evidently stale, on sight, without relying on anyone trusting that
# "it's fixed now" or manually diffing file timestamps. Hashes the source
# markdown AND this pipeline script, so either a content edit or a pipeline
# fix changes the fingerprint — a rebuild with no real change reproduces
# the same fingerprint byte-for-byte (useful for confirming "nothing to
# rebuild" too). This directly answers a recurring failure mode this
# session: multiple rounds of "still broken" that were actually stale
# browser/server caches showing an old build, indistinguishable from a
# real bug without a way to check at a glance.
def git_revision() -> str:
    """The commit a printed edition comes from (estrategia editorial 2026-11-06, §2): a reader who
    refutes a PDF must be able to say which version. Tag if one points at HEAD, else the short sha;
    «+cambios» when the tree has uncommitted edits."""
    def run(*args: str) -> str:
        r = subprocess.run(["git", *args], cwd=ROOT, capture_output=True, text=True)
        return r.stdout.strip() if r.returncode == 0 else ""

    rev = run("describe", "--tags", "--exact-match") or run("rev-parse", "--short", "HEAD")
    dirty = bool(run("status", "--porcelain", "--untracked-files=no"))
    return (rev or "sin git") + (" +cambios" if dirty else "")


def edition_tag() -> str | None:
    """The edition this tree is, if any: an `edicion-N` tag on HEAD with a clean tree (ERRATA.md).
    Only an edition is published on the site; any other build keeps the last edition's PDF there."""
    rev = git_revision()
    return rev if re.fullmatch(r"edicion-\d+", rev) else None


def build_fingerprint(src: Path = SRC) -> str:
    h = hashlib.sha256()
    h.update(src.read_bytes())
    h.update(Path(__file__).read_bytes())
    short = h.hexdigest()[:8]
    now = datetime.datetime.now().strftime("%Y-%m-%d %H:%M")
    edition = edition_tag()
    # a draft says so on every page: the local site shows it, and publish_web.py refuses to ship it
    head = f"Edición {edition.split('-')[1]} · " if edition else "Borrador, no es una edición · "
    return f"{head}build {short} · {now} · git {_revision_with_date()}"


def _revision_with_date() -> str:
    """«010e810 del 2026-11-14, con cambios sin commit»: the commit alone made a PDF built today read as
    five days old (2026-11-19, «pdf seems outdated», the fourth time), because nothing had been committed
    since; the footer now says which part is the commit and which part is newer."""
    rev = git_revision()
    base = rev.removesuffix(" +cambios")
    r = subprocess.run(["git", "log", "-1", "--format=%cs"], cwd=ROOT, capture_output=True, text=True)
    out = f"{base} del {r.stdout.strip()}" if r.returncode == 0 and r.stdout.strip() else base
    return out + (", con cambios sin commit" if rev.endswith(" +cambios") else "")


def outputs_for(src: Path) -> tuple[Path, Path, Path | None]:
    """(typst, pdf, web copy) for a source. The paper keeps its historical paths; a volume of the
    series gets artifacts/volumenes/<name>.pdf, from the same pipeline and the same source tree."""
    if src.resolve() == SRC.resolve():
        return OUT_TYP, OUT_PDF, WEB_COPY
    mono = ROOT / "artifacts" / "monografias"
    if src.resolve().parent == mono.resolve():  # a piece cut from paper.md by analysis/monographs.py
        base = mono / src.stem
        return base.with_suffix(".typ"), base.with_suffix(".pdf"), ROOT / "artifacts" / "web" / "monografias" / f"{src.stem}.pdf"
    base = ROOT / "artifacts" / "volumenes" / src.stem
    return base.with_suffix(".typ"), base.with_suffix(".pdf"), ROOT / "artifacts" / "web" / "volumenes" / f"{src.stem}.pdf"


def build(src: Path = SRC) -> int:
    """Run the full pipeline. Called directly by build_pdf.py's main(); `src` may be a volume."""
    out_typ, out_pdf, web_copy = outputs_for(src)
    import counts  # template values computed from the tree, so a PDF never ships a stale count

    text, unknown = counts.render(src.read_text(encoding="utf-8"))
    if unknown:
        print(f"unknown count markers: {unknown}", file=sys.stderr)
        return 1
    meta, body = parse_front_matter(counts.strip(text))
    body = preprocess(body)

    tmp_md = out_typ.with_suffix(".pp.md")
    out_typ.parent.mkdir(parents=True, exist_ok=True)
    tmp_md.write_text(body, encoding="utf-8")

    r = subprocess.run(
        ["pandoc", str(tmp_md), "-f", "markdown", "-t", "typst", "-o", "-"],
        capture_output=True,
        text=True,
    )
    if r.returncode != 0:
        print(r.stderr, file=sys.stderr)
        return r.returncode
    body_typ = fix_known_glue_bugs(split_glued_scripts(r.stdout))
    body_typ = unwrap_table_figures(body_typ)

    preamble = PREAMBLE.replace("__BUILD_FINGERPRINT__", build_fingerprint(src))
    out_typ.write_text(preamble + title_block(meta) + body_typ, encoding="utf-8")
    tmp_md.unlink()
    print(f"wrote {out_typ}")

    r = subprocess.run(
        ["typst", "compile", "--root", str(ROOT), str(out_typ), str(out_pdf)],
        capture_output=True,
        text=True,
    )
    if r.returncode != 0:
        print(r.stdout, file=sys.stderr)
        print(r.stderr, file=sys.stderr)
        return r.returncode
    if r.stderr.strip():
        print(r.stderr, file=sys.stderr)  # warnings only, non-fatal
    print(f"wrote {out_pdf}")

    # The local site always shows the PDF just built (2026-11-13: it kept an untracked 2026-10-30 build,
    # «the last edition's», although no edition had ever been tagged). The edition rule (ERRATA.md) is
    # enforced where it matters, at publishing: publish_web.py refuses a draft PDF.
    if web_copy is not None:
        web_copy.parent.mkdir(parents=True, exist_ok=True)
        web_copy.write_bytes(out_pdf.read_bytes())
        # which source this PDF was built from: a PDF older than its source is detectable (2026-11-14)
        web_copy.with_suffix(".srchash").write_text(source_hash(src.read_text(encoding="utf-8")) + "\n")
        tag = edition_tag()
        print(f"wrote {web_copy} ({'edition ' + tag if tag else 'draft, not an edition'})")
    for stale in stale_volume_pdfs():
        stale.unlink()
        print(f"removed {stale} (its volume no longer exists)")
    return 0


def source_hash(text: str) -> str:
    """The hash of a PDF's source text and of this script. A site PDF is current when the hash stored
    beside it (`<name>.srchash`) equals the hash of its source today."""
    h = hashlib.sha256()
    h.update(text.encode("utf-8"))
    h.update(Path(__file__).read_bytes())
    return h.hexdigest()[:16]


def stale_site_pdfs() -> list[str]:
    """Site PDFs built from a source that has changed since: «the PDF seems outdated» (2026-11-13 and
    2026-11-14, after edits to paper.md and to volumes 7 and 9 with no rebuild)."""
    import monographs

    web = ROOT / "artifacts" / "web"
    paper = SRC.read_text(encoding="utf-8")
    sources: dict[Path, Callable[[], str]] = {web / "paper.pdf": lambda: paper}
    for v in (ROOT / "manuscript").glob("volumen-*.md"):
        sources[web / "volumenes" / f"{v.stem}.pdf"] = functools.partial(v.read_text, encoding="utf-8")
    for name in monographs.PIECES:
        sources[web / "monografias" / f"{name}.pdf"] = functools.partial(monographs.source_text, name, paper)
    out = []
    for pdf, text in sources.items():
        if not pdf.is_file():  # only a PDF that exists can be stale; its source is computed only then
            continue
        stamp = pdf.with_suffix(".srchash")
        if not stamp.is_file() or stamp.read_text().strip() != source_hash(text()):
            out.append(str(pdf.relative_to(ROOT)))
    return out


def stale_volume_pdfs() -> list[Path]:
    """Volume PDFs, local or on the site, whose source volume no longer exists (renumbered series)."""
    current = {p.stem for p in (ROOT / "manuscript").glob("volumen-*.md")}
    dirs = [ROOT / "artifacts" / "volumenes", ROOT / "artifacts" / "web" / "volumenes"]
    return sorted(p for d in dirs if d.is_dir() for p in d.glob("volumen-*.pdf") if p.stem not in current)


if __name__ == "__main__":
    # python3 analysis/build_pdf_typst.py [manuscript/volumen-N-....md ...]: no argument builds the paper
    sources = [ROOT / a if not Path(a).is_absolute() else Path(a) for a in sys.argv[1:]] or [SRC]
    raise SystemExit(max(build(s) for s in sources))
