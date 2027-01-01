"""One source, every PDF (estrategia editorial 2026-11-06, §2, the HoTT book's format).

`analysis/build_pdf_typst.py` built only `manuscript/paper.md`; the eight volumes, the series'
foundational papers, reached no PDF. It now takes any source, gives a volume its own output path,
and prints the git revision in the build fingerprint so a reader can say which version they refute.
These checks do not run pandoc or typst.
"""

import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "analysis"))
import build_pdf_typst as b  # noqa: E402


def test_every_volume_has_its_own_pdf_path_and_the_paper_keeps_its_own():
    vols = sorted((ROOT / "manuscript").glob("volumen-*.md"))
    paths = {b.outputs_for(v)[1] for v in vols}
    # one distinct path per volume file, never a typed count: «== 8» failed on the ninth (2026-11-12)
    assert len(paths) == len(vols) and all(p.parent.name == "volumenes" for p in paths)
    assert b.outputs_for(b.SRC)[1] == b.OUT_PDF


def test_fingerprint_names_the_source_and_the_git_revision():
    vol = sorted((ROOT / "manuscript").glob("volumen-*.md"))[0]
    assert "· git " in b.build_fingerprint(vol)
    assert b.build_fingerprint(vol) != b.build_fingerprint(b.SRC)


# 2026-11-13: «the PDF after a build is old». The local site kept an untracked 2026-10-30 build as «the
# last edition's» although no edition had ever been tagged, the pages checked artifacts/paper.pdf but
# linked the site copy, and every volume page linked a PDF the site did not have.


def test_a_draft_says_so_on_every_page():
    if b.edition_tag():
        return
    assert b.build_fingerprint(b.SRC).startswith("Borrador, no es una edición")


def test_stale_volume_pdfs_are_detected(tmp_path, monkeypatch):
    (tmp_path / "manuscript").mkdir()
    (tmp_path / "manuscript" / "volumen-1-a.md").write_text("x")
    d = tmp_path / "artifacts" / "volumenes"
    d.mkdir(parents=True)
    (d / "volumen-1-a.pdf").write_bytes(b"")
    (d / "volumen-1-viejo.pdf").write_bytes(b"")
    monkeypatch.setattr(b, "ROOT", tmp_path)
    assert [p.name for p in b.stale_volume_pdfs()] == ["volumen-1-viejo.pdf"]


def test_publishing_refuses_a_draft_pdf(tmp_path, monkeypatch):
    import publish_web

    monkeypatch.setattr(publish_web, "ARTIFACTS_WEB", tmp_path)
    assert publish_web.draft_pdfs() == []
    (tmp_path / "paper.pdf").write_bytes(b"")
    if not b.edition_tag():
        assert publish_web.draft_pdfs() == [tmp_path / "paper.pdf"]


import pytest  # noqa: E402


def _site_pages():
    """(relative path, id set, local href/src) for every authored HTML page."""
    import os
    from html.parser import HTMLParser

    class Page(HTMLParser):
        def __init__(self):
            super().__init__()
            self.ids = set()
            self.refs = []

        def handle_starttag(self, tag, attrs):
            d = dict(attrs)
            if d.get("id"):
                self.ids.add(d["id"])
            for a in ("href", "src"):
                if a in d:
                    self.refs.append(d[a].strip())

    web = ROOT / "artifacts" / "web"
    pages = {}
    for p in sorted(web.rglob("*.html")):
        if "vendor" in p.parts:
            continue
        parser = Page()
        parser.feed(p.read_text(encoding="utf-8", errors="replace"))
        rel = Path(os.path.normpath(str(p.relative_to(web))))
        pages[rel] = parser
    return web, pages


@pytest.mark.after_build
def test_every_link_on_the_site_resolves_to_a_real_file_and_anchor():
    import os

    web, pages = _site_pages()
    bad = []
    for rel, parser in pages.items():
        for url in parser.refs:
            if url.startswith(("http", "mailto:", "data:", "javascript:", "//")):
                continue
            path, _, frag = url.partition("#")
            path = path.split("?")[0]
            target = Path(os.path.normpath(str(rel.parent / path))) if path else rel
            if not (web / target).is_file():
                bad.append(f"{rel} -> {url} (missing file)")
            elif frag and frag not in pages[target].ids:
                bad.append(f"{rel} -> {url} (missing anchor)")
    assert not bad, bad


@pytest.mark.after_build
def test_every_pdf_link_on_the_site_points_to_a_file():
    import hashlib
    import os

    web, pages = _site_pages()
    dead, stale, seen = [], [], 0
    for rel, parser in pages.items():
        for href in parser.refs:
            url, _, ver = href.partition("?")
            ver = ver.removeprefix("v=")
            if not url.endswith(".pdf"):
                continue
            seen += 1
            f = web / Path(os.path.normpath(str(rel.parent / url)))
            if not f.is_file():
                dead.append(f"{rel} -> {href}")
                continue
            data = f.read_bytes()
            if not data.startswith(b"%PDF-") or b"%%EOF" not in data[-64:]:
                dead.append(f"{rel} -> {href} (not a PDF)")
            if ver and ver != hashlib.sha256(data).hexdigest()[:10]:
                # the PDF was rebuilt and the page was not: a cache keyed on the URL serves the old one
                stale.append(f"{rel} -> {href}")
    assert not dead, dead
    assert not stale, f"rebuild the pages after the PDF (build_all.sh does): {stale}"
    if (web / "paper.pdf").is_file():
        assert seen, "no PDF link found: the link pattern no longer matches the pages"


def test_a_source_with_no_tables_builds_and_an_unknown_table_shape_still_fails():
    """Apéndices H and M, cut as one monograph, have no tables: nothing to unwrap is not an error
    (2026-11-13). A table in a wrapping the unwrapper does not know still is."""
    assert (
        b.unwrap_table_figures("= Título\nTexto sin tablas.\n") == "= Título\nTexto sin tablas.\n"
    )
    try:
        b.unwrap_table_figures("#figure(table(columns: 2)[a][b], kind: table)")
    except RuntimeError:
        return
    raise AssertionError("an unknown table shape passed")


def test_the_edition_check_names_its_blockers():
    """«When to tag edicion-1» is a list of blockers (analysis/edition_check.py, 2026-11-13)."""
    import edition_check as ec

    b = ec.blockers(run_ci=False)
    if ec._git("branch", "--show-current") != "main":
        assert any("main" in x for x in b)
    assert ec.next_edition() >= 1


def test_the_deploy_push_authenticates_without_putting_the_token_in_the_url(
    monkeypatch,
):
    """main's deploy-production failed from 2026-10-30: «could not read Username». The fresh deploy repo
    had no credentials and GITHUB_TOKEN was passed but unused (2026-11-13)."""
    import publish_web

    monkeypatch.delenv("GITHUB_TOKEN", raising=False)
    assert publish_web.auth_config("https://github.com/o/r.git") == []
    monkeypatch.setenv("GITHUB_TOKEN", "t0k3n")
    cfg = publish_web.auth_config("https://github.com/o/r.git")
    assert (
        cfg[0] == "-c" and "extraheader=AUTHORIZATION: basic " in cfg[1] and "t0k3n" not in cfg[1]
    )
    assert publish_web.auth_config("git@github.com:o/r.git") == []


def test_the_deploy_job_can_write():
    ci = (ROOT / ".github" / "workflows" / "ci.yml").read_text(encoding="utf-8")
    job = ci[ci.index("  deploy-production:") :]
    job = job[: job.index("\n  canary:")] if "\n  canary:" in job else job
    assert "contents: write" in job
    assert "python3 analysis/publish_web.py" in job
    assert "--branch pages" in job
    assert "GITHUB_TOKEN: ${{ secrets.GITHUB_TOKEN }}" in job


def test_pages_deploy_is_limited_to_main_and_edition_tags():
    ci = (ROOT / ".github" / "workflows" / "ci.yml").read_text(encoding="utf-8")
    job = ci[ci.index("  deploy-production:") :]
    assert (
        "if: github.event_name == 'push' && (github.ref == 'refs/heads/main' "
        "|| startsWith(github.ref, 'refs/tags/edicion-'))"
    ) in job
    assert "page_url: ${{ steps.deployment.outputs.page_url }}" in job
    assert "Record public site URL" in job
    assert "actions/deploy-pages@v4" not in job


def test_pages_canary_uses_the_deployed_url():
    ci = (ROOT / ".github" / "workflows" / "ci.yml").read_text(encoding="utf-8")
    canary = ci[ci.index("  canary:") : ci.index("\n  coq-guards:")]
    assert "PAGES_URL: ${{ needs.deploy-production.outputs.page_url }}" in canary
    assert 'BASE="${PAGES_URL%/}"' in canary
    assert "libertadcuantificada.com" not in canary


def test_pages_artifact_uses_the_configured_url_and_keeps_nojekyll():
    ci = (ROOT / ".github" / "workflows" / "ci.yml").read_text(encoding="utf-8")
    build = ci[ci.index("  build:") : ci.index("\n  deploy-production:")]
    publisher = (ROOT / "analysis" / "publish_web.py").read_text(encoding="utf-8")
    assert "actions/configure-pages@v5" in build
    assert "id: pages" in build
    assert "LIBERTAD_BASE_URL: ${{ steps.pages.outputs.base_url }}" in build
    assert "actions/upload-artifact@v4" in build
    assert "path: artifacts/" in build
    assert '(deploy_dir / ".nojekyll").touch()' in publisher
    assert '(deploy_dir / "CNAME")' in publisher
    assert "actions/upload-pages-artifact@v3" not in build


def test_publisher_dry_run_targets_only_the_pages_branch(tmp_path, monkeypatch, capsys):
    import publish_web

    monkeypatch.setattr(publish_web, "ARTIFACTS_WEB", tmp_path)
    (tmp_path / "index.html").write_text("site", encoding="utf-8")
    monkeypatch.setattr(
        sys,
        "argv",
        ["publish_web.py", "--dry-run", "--skip-build", "--allow-dirty", "--branch", "pages"],
    )

    assert publish_web.main() == 0
    assert "pages branch" in capsys.readouterr().out


def test_pages_branch_does_not_trigger_the_source_ci_workflow():
    ci = (ROOT / ".github" / "workflows" / "ci.yml").read_text(encoding="utf-8")
    assert "branches: ['**', '!pages']" in ci


def test_site_pdfs_are_built_from_the_current_source():
    """«The PDF seems outdated» (2026-11-13, 2026-11-14): the sources changed after the last PDF build and
    nothing noticed. Each site PDF stores the hash of the source it was built from (<name>.srchash); a
    PDF whose source changed since fails here, locally. CI builds no PDFs, so it has nothing to compare."""
    stale = b.stale_site_pdfs()
    assert not stale, f"rebuild the PDFs (analysis/build_all.sh, without --html-only): {stale}"


def test_a_changed_source_makes_its_pdf_stale(tmp_path, monkeypatch):
    web = tmp_path / "artifacts" / "web"
    web.mkdir(parents=True)
    src = tmp_path / "paper.md"
    src.write_text("uno")
    (web / "paper.pdf").write_bytes(b"%PDF")
    (web / "paper.srchash").write_text(b.source_hash("uno") + "\n")
    monkeypatch.setattr(b, "ROOT", tmp_path)
    monkeypatch.setattr(b, "SRC", src)
    assert b.stale_site_pdfs() == []
    src.write_text("dos")
    assert b.stale_site_pdfs() == ["artifacts/web/paper.pdf"]


def test_the_footer_says_when_the_pdf_was_built_and_what_is_newer_than_the_commit():
    """2026-11-19, «pdf seems outdated» a fourth time: the PDF was built that day, and its footer named only
    the last commit, five days old, because the work was uncommitted. The footer carries the build time, the
    commit's own date, and says when the source has changes newer than that commit."""
    fp = b.build_fingerprint(b.SRC)
    assert re.search(
        r"build [0-9a-f]{8} · \d{4}-\d{2}-\d{2} \d{2}:\d{2} · git \S+ del \d{4}-\d{2}-\d{2}",
        fp,
    ), fp
    if b.git_revision().endswith(" +cambios"):
        assert fp.endswith(", con cambios sin commit"), fp
