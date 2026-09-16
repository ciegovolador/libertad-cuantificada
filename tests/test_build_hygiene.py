"""The tracked side of the build must stay honest with git.

Found 2026-09-16 (DX pass): `artifacts/web/build.json` is tracked while the HTML
it explains is gitignored (regens are normal, tracked sources are canon), and a
stale commit shipped with `git_sha: a12ecf5` while HEAD was `a5437c1`; nothing
failed. Three contracts close the gap without tripping over the PR-merge life
cycle (a pre-merge sha cannot equal the post-merge sha, so exact-equality is
provably unmaintainable and is deliberately not asserted):

1. The sha build.json _claims_ must resolve to a commit that actually exists and
   is reachable from HEAD -- a fabricated, truncated, or orphaned sha is a lie a
   reader will copy into an issue.
2. gitignore and `git ls-files` must not disagree -- a tracked file that git
   would ignore is a "stop tracking regenerables" revert waiting to happen.
3. Tracked regenerable metadata must name its builder in analysis/ -- a tracked
   file with no generator would die in a fresh clone exactly like a `.v`
   absent from _CoqProject."""

import json
import subprocess
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BUILD_JSON = ROOT / "artifacts" / "web" / "build.json"
TRACKED_REGENERABLES = {
    "artifacts/web/build.json": "build_buildinfo.py",
    "artifacts/web/site.webmanifest": "build_manifest.py",
}


def _git(args: list[str]) -> str:
    return subprocess.check_output(["git", *args], cwd=ROOT, text=True).strip()


def _embedded_sha(extra_args: list[str]) -> str:
    blob = subprocess.check_output(
        ["git", "show", "HEAD:artifacts/web/build.json", *extra_args],
        cwd=ROOT,
        text=True,
    )
    return json.loads(blob)["git_sha"]


def test_committed_build_json_references_a_real_reachable_commit() -> None:
    """The committed build.json must name a commit that exists and is reachable
    from HEAD. Exact equality with HEAD is not asserted: through a PR-merge the
    committed sha is the pre-merge source head, which is a valid ancestor, and
    requiring post-merge equality would make every merged PR fail."""
    sha = _embedded_sha([])
    assert sha, "committed build.json has an empty git_sha (built outside git?)"
    resolved = subprocess.run(
        ["git", "rev-parse", "--verify", "--quiet", f"{sha}^{{commit}}"],
        cwd=ROOT,
        text=True,
        capture_output=True,
    ).stdout.strip()
    assert resolved, f"git_sha {sha!r} does not name any commit in this repo"
    reachable = subprocess.run(
        ["git", "merge-base", "--is-ancestor", resolved, "HEAD"],
        cwd=ROOT,
        text=True,
    )
    assert reachable.returncode == 0, (
        f"committed build.json claims revision {sha}, which is not reachable "
        f"from HEAD -- the metadata describes a commit git cannot reproduce"
    )


def test_no_tracked_file_is_ignored() -> None:
    """git ls-files and gitignore must agree: a tracked file matching an ignore
    pattern is a half-removed artifact -- git stops recomputing its hash, a
    `git clean -fxd` deletes it, and clones disagree with the origin tree."""
    tracked = _git(["ls-files"]).splitlines()
    ignored = subprocess.run(
        ["git", "check-ignore", *tracked], cwd=ROOT, text=True, stdout=subprocess.PIPE
    ).stdout.splitlines()
    assert not ignored, (
        f"{len(ignored)} tracked file(s) match an ignore pattern "
        f"(stop-tracking or un-ignore them):\n  " + "\n  ".join(ignored)
    )


def test_tracked_regenerable_metadata_names_its_builder() -> None:
    """Every tracked regenerable in the web tree must have a named generator in
    analysis/. Without one, a fresh clone cannot rebuild it and the metadata
    becomes a dead file instead of a build product."""
    missing = []
    for rel, builder in TRACKED_REGENERABLES.items():
        path = ROOT / rel
        if not path.is_file():
            missing.append(f"{rel}: not present in the working tree")
            continue
        builder_path = ROOT / "analysis" / builder
        if not builder_path.is_file():
            missing.append(f"{rel}: builder {builder} does not exist")
            continue
        if path.name not in builder_path.read_text(encoding="utf-8"):
            missing.append(f"{rel}: builder {builder} never mentions {path.name}")
    assert not missing, "\n".join(missing)


def test_build_json_present_for_non_git_checkouts() -> None:
    """build_buildinfo.py documents an exit-0 'unknown' path for non-git
    checkouts (tarballs). Guard the WORKING tree only -- never the committed
    claim -- so a source tarball still builds without lying about history."""
    assert BUILD_JSON.exists(), "run build_buildinfo.py (orchestrator Phase 1)"
    data = json.loads(BUILD_JSON.read_text(encoding="utf-8"))
    assert data.get("git_sha"), "working-tree build.json has no git_sha"
