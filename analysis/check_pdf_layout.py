#!/usr/bin/env python3
"""Audit artifacts/paper.pdf for print-quality layout defects.

Catches the two defect classes that plain visual proofreading misses easily
in a 50+ page document and that plagued this file before 2026-07-14:

  1. Orphan headings: a section/subsection heading stranded as the last
     line of a page, with its content pushed to the next page and a large
     blank gap left behind. Fixed at the source by giving headings
     `break-after: avoid` in build_pdf.py's CSS — this script is the
     regression check for that fix.
  2. Wasted whitespace: a page that ends with a large blank gap before the
     bottom margin, usually caused by a `break-inside: avoid` block that
     doesn't fit in the remaining space and gets pushed whole to the next
     page (e.g. a 60-line Proposición that could easily split instead).

Usage:
    python analysis/check_pdf_layout.py                  # audits artifacts/paper.pdf
    python analysis/check_pdf_layout.py --rebuild         # runs build_pdf.py first
    python analysis/check_pdf_layout.py path/to/other.pdf

Exit code is nonzero iff any finding was reported (useful in CI/pre-commit).
Requires only `pdftotext` (poppler-utils, already a repo dependency) — no
Python PDF library needed.
"""

import re
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
PDF = ROOT / "artifacts" / "paper.pdf"
WEB_COPY = ROOT / "artifacts" / "web" / "paper.pdf"
SRC = ROOT / "manuscript" / "paper.md"

# Page geometry: @page { size: letter; margin: 1in } in build_pdf.py's CSS.
PAGE_H_PT = 792.0
MARGIN_PT = 72.0
PRINTABLE_BOTTOM = PAGE_H_PT - MARGIN_PT

# A gap this large at the bottom of a page (beyond the normal one) is
# suspicious — roughly 2in of dead space, well beyond a paragraph's worth.
# (A page ending a bit short of the margin is normal in any typeset book;
# this threshold is tuned to catch the "whole block pushed to next page"
# failure mode, not ordinary paragraph-boundary raggedness.)
GAP_THRESHOLD_PT = 145.0

PAGE_W_PT = 612.0
LEFT_MARGIN_PT = 72.0
RIGHT_MARGIN_PT = PAGE_W_PT - 72.0
# A few pt of slack: shaded statement boxes have their own left rule + inset
# that legitimately sits a couple pt off the raw page margin — only flag a
# real overflow past the page's actual printable width, not that variation.
MARGIN_SLACK_PT = 4.0


def heading_texts() -> set[str]:
    """Plain-text (no markdown markers) of every ##/###/#### heading in the source."""
    texts = set()
    for line in SRC.read_text(encoding="utf-8").splitlines():
        m = re.match(r"^#{2,4}\s+(.+)$", line.strip())
        if m:
            # Strip trailing markdown emphasis/inline math artifacts for a loose match.
            texts.add(re.sub(r"[*_`$]", "", m.group(1)).strip())
    return texts


def run_pdftotext_bbox(pdf: Path) -> str:
    r = subprocess.run(
        ["pdftotext", "-bbox", str(pdf), "-"], capture_output=True, text=True, check=True
    )
    return r.stdout


def parse_pages(xml_text: str):
    """Yield (page_index, page_height, [(yMin, yMax, text), ...]) grouped into lines."""
    # pdftotext's -bbox output isn't strict XHTML (unescaped &, etc.) often enough
    # to trust ET on the whole doc; parse per-page with a tolerant regex instead.
    page_re = re.compile(r'<page width="([\d.]+)" height="([\d.]+)">(.*?)</page>', re.S)
    word_re = re.compile(
        r'<word xMin="([\d.]+)" yMin="([\d.]+)" xMax="([\d.]+)" yMax="([\d.]+)">(.*?)</word>'
    )
    for i, m in enumerate(page_re.finditer(xml_text), start=1):
        _, height, body = m.groups()
        words = [
            (float(wm.group(2)), float(wm.group(4)), wm.group(5)) for wm in word_re.finditer(body)
        ]
        if not words:
            yield i, float(height), []
            continue
        # Group words into lines by yMin proximity (within ~2pt of each other).
        words.sort(key=lambda w: (round(w[0] / 2), w[0]))
        lines: list[list] = []
        for y_min, y_max, text in words:
            if lines and abs(lines[-1][0] - y_min) < 2.5:
                lines[-1][1] = max(lines[-1][1], y_max)
                lines[-1][2].append(text)
            else:
                lines.append([y_min, y_max, [text]])
        line_tuples = [(y0, y1, " ".join(toks)) for y0, y1, toks in lines]
        line_tuples.sort(key=lambda t: t[0])
        yield i, float(height), line_tuples


def find_margin_overflows(xml_text: str) -> list[str]:
    """Words whose bounding box extends past the page's printable width.

    Found live: a long single-line display equation (Definición 7's "capa
    lenta" formula, several comma-separated clauses with no line break)
    overflowed the page margins on both sides — Typst's default math layout
    doesn't wrap or shrink to fit, unlike a paragraph. Fixed at the source
    with an auto-shrink show rule for oversized block equations in
    build_pdf_typst.py's PREAMBLE; this is the permanent regression check
    for that fix and for the whole defect class (any content, not just
    equations, that ends up wider than the page).
    """
    page_re = re.compile(r'<page width="([\d.]+)" height="([\d.]+)">(.*?)</page>', re.S)
    word_re = re.compile(
        r'<word xMin="([\d.]+)" yMin="([\d.]+)" xMax="([\d.]+)" yMax="([\d.]+)">(.*?)</word>'
    )
    findings = []
    for page_no, m in enumerate(page_re.finditer(xml_text), start=1):
        _, _, body = m.groups()
        for wm in word_re.finditer(body):
            x0, y0, x1, _text = (
                float(wm.group(1)),
                float(wm.group(2)),
                float(wm.group(3)),
                wm.group(5),
            )
            if x0 < LEFT_MARGIN_PT - MARGIN_SLACK_PT:
                findings.append(
                    f"page {page_no}: word starts {LEFT_MARGIN_PT - x0:.0f}pt left of the "
                    f"margin (y={y0:.0f}) — content overflowing off the left edge"
                )
            elif x1 > RIGHT_MARGIN_PT + MARGIN_SLACK_PT:
                findings.append(
                    f"page {page_no}: word extends {x1 - RIGHT_MARGIN_PT:.0f}pt past the "
                    f"right margin (y={y0:.0f}) — content overflowing off the right edge"
                )
    return findings


def audit(pdf: Path) -> int:
    headings = heading_texts()
    xml_text = run_pdftotext_bbox(pdf)
    findings = find_margin_overflows(xml_text)
    all_pages = list(parse_pages(xml_text))

    for idx, (page_no, _height, lines) in enumerate(all_pages):
        # Drop the "N / M" page-number footer — it always sits well inside the
        # bottom margin and would otherwise masquerade as the page's last
        # content line, hiding whatever is actually stranded above it. Also
        # drop lines that are pure KaTeX invisible-spacing artifacts (no
        # visible glyphs), which otherwise register as phantom "last lines".
        def is_footer_or_invisible(text: str) -> bool:
            t = text.strip()
            if re.fullmatch(r"\d+\s*/\s*\d+", t):
                return True
            return not re.search(r"[^\s​  ]", t)

        content_lines = [ln for ln in lines if not is_footer_or_invisible(ln[2])]
        if not content_lines:
            continue
        last_y0, last_y1, last_text = content_lines[-1]
        gap = PRINTABLE_BOTTOM - last_y1
        # (is_last_page refinement would go here once total page count is known)

        # Orphan heading: the last line on the page reads like one of the
        # source's own headings, and there's real dead space beneath it
        # (a heading that legitimately ends a page flush with the margin,
        # e.g. right before a figure/table that moved on its own, is fine).
        last_clean = re.sub(r"\s+", " ", last_text).strip()
        looks_like_heading = any(
            last_clean == h or last_clean.startswith(h[:40]) for h in headings if len(h) > 4
        )
        if looks_like_heading and gap > 40:
            findings.append(
                f'page {page_no}: possible ORPHAN HEADING — last line "{last_clean[:70]}" '
                f"with {gap:.0f}pt blank below it"
            )
        elif gap > GAP_THRESHOLD_PT:
            # A figure that doesn't fit the remaining space moves whole to the
            # next page — that's correct (a split figure is worse), and the
            # gap it leaves behind is expected book layout, not a defect. If
            # the next page's early content is a "Figura N." caption, the
            # image above it (invisible to pdftotext, which only sees text)
            # is almost certainly what got pushed — don't flag this page.
            next_starts_with_figure = False
            if idx + 1 < len(all_pages):
                _, _, next_lines = all_pages[idx + 1]
                early_text = " ".join(t for _, _, t in next_lines[:4])
                next_starts_with_figure = bool(re.search(r"\bFigura\s+\d", early_text))
            if not next_starts_with_figure:
                findings.append(
                    f'page {page_no}: large blank gap ({gap:.0f}pt) after "{last_clean[:70]}"'
                )

    return findings


def audit_one(pdf: Path) -> int:
    findings = audit(pdf)
    total_pages = len(re.findall(r"<page width=", run_pdftotext_bbox(pdf)))
    # Drop a finding on the last page: a short trailing footnote/colophon page
    # ending early is normal, not a defect.
    findings = [f for f in findings if not f.startswith(f"page {total_pages}:")]

    if not findings:
        print(f"OK — {pdf} ({total_pages} pages): no orphan headings or large blank gaps found.")
        return 0

    print(f"{pdf} ({total_pages} pages): {len(findings)} finding(s)\n")
    for f in findings:
        print(" -", f)
    return 1


def main() -> int:
    args = sys.argv[1:]
    if "--rebuild" in args:
        args.remove("--rebuild")
        subprocess.run([sys.executable, str(ROOT / "analysis" / "build_pdf.py")], check=True)

    if args:
        pdfs = [Path(a) for a in args]
    else:
        # PDF is the only real build target; build_pdf.py now copies it to
        # WEB_COPY on every run, so this also doubles as a drift check — if
        # someone bypasses build_pdf.py's own copy step (e.g. hand-edits one
        # copy, or an old workflow does a one-off `cp`), this catches it.
        pdfs = [p for p in (PDF, WEB_COPY) if p.exists()]

    if not pdfs:
        print("error: no PDF found (build it first, or pass --rebuild)", file=sys.stderr)
        return 2

    if PDF in pdfs and WEB_COPY in pdfs and PDF.read_bytes() != WEB_COPY.read_bytes():
        print(
            f"DRIFT: {PDF} and {WEB_COPY} are not byte-identical — "
            f"rerun `python analysis/build_pdf.py` (it copies automatically now) "
            f"rather than hand-copying either file.\n"
        )

    worst = 0
    for pdf in pdfs:
        worst = max(worst, audit_one(pdf))
    return worst


if __name__ == "__main__":
    raise SystemExit(main())
