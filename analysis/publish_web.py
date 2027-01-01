#!/usr/bin/env python3
"""
Publish artifacts/web/ to the pages branch for GitHub Pages deployment.

Usage:
    python analysis/publish_web.py              # Deploy to pages
    python analysis/publish_web.py --dry-run    # Preview what would be deployed
    python analysis/publish_web.py --message "Custom commit message"

Requires:
- GitHub Pages configured to publish from the pages branch
- Clean working tree (or --allow-dirty)
- Git remote 'origin' configured

The script:
1. Runs build_all.sh --html-only to generate fresh artifacts
2. Copies artifacts/web/ to a temp dir
3. Commits the static site in an isolated repository
4. Force-pushes it to origin/pages
"""

import argparse
import shlex
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ARTIFACTS_WEB = ROOT / "artifacts" / "web"


def _git_head() -> str:
    try:
        short = subprocess.check_output(
            ["git", "rev-parse", "--short", "HEAD"], cwd=ROOT, text=True
        ).strip()
        date = subprocess.check_output(
            ["git", "log", "-1", "--format=%ad", "--date=short"], cwd=ROOT, text=True
        ).strip()
        return f"{short} ({date})"
    except (subprocess.CalledProcessError, FileNotFoundError):
        return "unknown"
BUILD_SCRIPT = ROOT / "analysis" / "build_all.sh"


def draft_pdfs() -> list[Path]:
    """PDFs on the site when HEAD is not an edition tag: they would publish a draft as the edition."""
    pdfs = sorted(ARTIFACTS_WEB.glob("*.pdf")) + sorted(ARTIFACTS_WEB.glob("volumenes/*.pdf"))
    tag = subprocess.run(["git", "describe", "--tags", "--exact-match"], cwd=ROOT, capture_output=True,
                         text=True).stdout.strip()
    return [] if tag.startswith("edicion-") else pdfs


def auth_config(remote_url: str) -> list[str]:
    """git -c options that authenticate a push from CI (2026-11-13: main's deploy had failed since
    2026-10-30 with «could not read Username»). The deploy dir is a fresh repo, so it never had the
    credentials actions/checkout writes into the original clone; the workflow passes GITHUB_TOKEN and
    nothing used it. Same mechanism as actions/checkout: an extra Authorization header, never the token
    in the URL, which git may echo in an error."""
    import base64
    import os

    token = os.environ.get("GITHUB_TOKEN", "")
    if not token or not remote_url.startswith("https://github.com/"):
        return []
    basic = base64.b64encode(f"x-access-token:{token}".encode()).decode()
    return ["-c", f"http.https://github.com/.extraheader=AUTHORIZATION: basic {basic}"]


def run(cmd, cwd=None, check=True, capture=False):
    """Run shell command. Accepts string or list."""
    if isinstance(cmd, str):
        cmd = shlex.split(cmd)
    result = subprocess.run(
        cmd, cwd=cwd or ROOT, shell=False, capture_output=capture, text=True, check=check
    )
    return result


def main():
    ap = argparse.ArgumentParser(description="Deploy artifacts/web/ to the pages branch")
    ap.add_argument("--dry-run", action="store_true", help="Preview without pushing")
    ap.add_argument("--message", default="chore: deploy web artifacts to pages")
    ap.add_argument("--branch", default="pages", help="Deployment branch (default: pages)")
    ap.add_argument("--allow-dirty", action="store_true", help="Allow uncommitted changes")
    ap.add_argument("--skip-build", action="store_true", help="Use existing artifacts/web/")
    ap.add_argument("--full-build", action="store_true", help="Run build_all.sh without --html-only (includes PDFs)")
    ap.add_argument("--allow-draft-pdfs", action="store_true", help="Allow deploying site PDFs from a non-edition HEAD (CI main previews)")
    ap.add_argument(
        "--version",
        action="version",
        version="libertad publish_web (%s)" % _git_head(),
    )
    args = ap.parse_args()

    branch_check = run(
        ["git", "check-ref-format", "--branch", args.branch], check=False, capture=True
    )
    if branch_check.returncode != 0:
        print(f"Error: invalid deployment branch name: {args.branch!r}")
        return 2

    # 1. Check git status
    if not args.allow_dirty:
        status = run("git status --porcelain", capture=True)
        if status.stdout.strip():
            print("Error: Working tree not clean. Use --allow-dirty or commit changes.")
            print(status.stdout)
            return 1

    # 2. Build artifacts if needed
    if not args.skip_build:
        cmd = str(BUILD_SCRIPT) if args.full_build else f"{BUILD_SCRIPT} --html-only"
        print("Building artifacts...")
        result = run(cmd, check=False)
        if result.returncode != 0:
            print("Build failed:")
            print(result.stdout)
            print(result.stderr)
            return 1
        print("Build complete.")

    # 4. Verify artifacts/web exists
    if not ARTIFACTS_WEB.exists():
        print(f"Error: {ARTIFACTS_WEB} not found. Run build first.")
        return 1

    # 4b. The downloadable PDF is always an edition's (ERRATA.md). A draft PDF on the site is fine for
    # the author's preview and must not be published: refuse, do not strip (stripping would leave links).
    drafts = draft_pdfs()
    if drafts and not args.allow_draft_pdfs:
        print("Error: the site holds draft PDFs, not an edition (ERRATA.md):")
        for d in drafts:
            print(f"  {d.relative_to(ROOT)}")
        print("Tag an edition (edicion-N on a clean main), or rebuild with ./build_all.sh --html-only.")
        return 1
    if drafts and args.allow_draft_pdfs:
        print(f"Warning: deploying {len(drafts)} draft PDF(s) from non-edition HEAD (--allow-draft-pdfs).")

    # 5. Deploy
    with tempfile.TemporaryDirectory() as tmpdir:
        tmp = Path(tmpdir)
        deploy_dir = tmp / "deploy"
        deploy_dir.mkdir()

        # Copy artifacts/web/* to deploy_dir
        print("Copying artifacts...")
        for item in ARTIFACTS_WEB.iterdir():
            if item.is_dir():
                shutil.copytree(item, deploy_dir / item.name)
            else:
                shutil.copy2(item, deploy_dir / item.name)

        # Initialize an isolated repository for the static site only.
        run("git init", cwd=deploy_dir)
        run("git config user.name 'github-actions'", cwd=deploy_dir)
        run("git config user.email 'github-actions@github.com'", cwd=deploy_dir)

        # .nojekyll: required for GitHub Pages to serve jsCoq's _coq* paths
        (deploy_dir / ".nojekyll").touch()
        # CNAME: custom domain for GitHub Pages.
        (deploy_dir / "CNAME").write_text("libertadcuantificada.com\n", encoding="utf-8")

        # Add all files
        run("git add -A", cwd=deploy_dir)

        # Commit
        run(["git", "commit", "-m", args.message], cwd=deploy_dir)

        # Push to gh-pages
        remote_url = run("git config --get remote.origin.url", capture=True).stdout.strip()
        if not remote_url:
            print("Error: No remote 'origin' configured.")
            return 1

        if args.dry_run:
            print(f"[DRY RUN] Would push to {remote_url} {args.branch} branch")
            print(f"[DRY RUN] Commit message: {args.message}")
            print(f"[DRY RUN] Files: {len(list(deploy_dir.rglob('*')))} files")
            return 0

        print(f"Pushing to {args.branch}...")
        result = run(["git", *auth_config(remote_url), "push", "--force", remote_url, f"HEAD:{args.branch}"],
                     cwd=deploy_dir, check=False)
        if result.returncode != 0:
            print("Push failed:")
            print(result.stderr)
            return 1

        print("Deployed successfully!")

    return 0


if __name__ == "__main__":
    import argparse

    sys.exit(main())
