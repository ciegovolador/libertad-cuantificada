#!/usr/bin/env python3
"""Build coq-pkgs/libertad.coq-pkg from Coq source files.

Uses native coqc (must match jsCoq's Coq version, currently 8.17) to compile
.vo files, then packages them into a .coq-pkg zip archive that jsCoq can load
with its --load flag (CLI) or all_pkgs config (browser).

Output goes to self-contained locations under wasm/ and artifacts/web/coq/ so
that both check.sh and the browser pages find the package.

Usage:
    python analysis/build_coq_pkg.py          # build if coqc available
    python analysis/build_coq_pkg.py --force   # build even if .coq-pkg exists

WARNING (found 2026-08-20): several theories/*.v files currently fail under
this opam switch's native coqc due to stdlib API drift unrelated to their own
content (e.g. SlowRuleGameLQ.v: "The reference R was not found") -- a
pre-existing issue, not something this script should try to work around. When
compile_v_files() can't produce ANY .vo (whether from that drift or a missing
coqc), main() falls back to build_source_pkg(), a "source-only" package --
but check.sh/jsCoq cannot correctly --load a source-only package (it throws
"Cannot load Coq.Numbers.BinNums: no physical path bound to Coq.Numbers" for
every file, not just the ones that failed to compile). Running --force while
that stdlib drift is unresolved will overwrite a working (or absent, which is
also fine -- check.sh falls back to resolve_deps.py inlining) coq-pkg with a
broken one and silently break check.sh project-wide. If this happens, delete
wasm/libertad.coq-pkg, build/coq-pkg/libertad.coq-pkg, and
artifacts/web/coq/coq-pkgs/libertad.coq-pkg to restore the inlining fallback.
"""

import json
import os
import shutil
import subprocess
import sys
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
COQ_DIR = ROOT / "coq"
THEORIES = COQ_DIR / "theories"
WASM_DIR = ROOT / "wasm"
WEB_COQ_DIR = ROOT / "artifacts" / "web" / "coq"

# Physical → logical mapping, must match -Q in _CoqProject
LOGICAL_ROOT = "Libertad"
PHYSICAL_DIR = THEORIES

# Files to compile (the shared dependency; consumers are self-contained in
# the same .coq-pkg so Require Import works top-down).
ALL_FILES = [
    "RouthHurwitzLQ.v",
    "SlowRuleGameLQ.v",
    "LinearAttention.v",
    "Pursuit.v",
    "RecursiveSelfImprovement.v",
    "RSIRegimeVerificationCircuit.v",
    "ZeroKnowledgeProofSystem.v",
    "FieldTheory.v",
    "Continuation.v",
    "Bisimulation.v",
    "Classification.v",
    "SVDJacobianLyapunov.v",
    "ThreeReadingTable.v",
    "PriceAttention.v",
    "RedQueenIndependence.v",
    "BivectorLagrange.v",
    "PeriodicTable.v",
]

# Known Require Import dependencies for manifest metadata.
DEPS: dict[str, list[str]] = {
    "SlowRuleGameLQ.v": ["Libertad.RouthHurwitzLQ"],
    "LinearAttention.v": ["Libertad.RouthHurwitzLQ"],
    "RecursiveSelfImprovement.v": ["Libertad.Pursuit"],
    "ZeroKnowledgeProofSystem.v": ["Libertad.RSIRegimeVerificationCircuit"],
}

# Name of the output package (without extension).
PKG_NAME = "libertad"


def find_coqc() -> str | None:
    """Locate coqc on PATH.  Returns None if not found."""
    coqc = shutil.which("coqc")
    if coqc:
        return coqc
    # Check for opam-managed installs
    opam_root = os.environ.get("OPAM_SWITCH_PREFIX")
    if opam_root:
        candidate = Path(opam_root) / "bin" / "coqc"
        if candidate.is_file():
            os.environ.setdefault("PATH", f"{candidate.parent}:$PATH")
            return str(candidate)
    return None


def check_coqc_version(coqc: str) -> bool:
    """Check that coqc version matches jsCoq (currently 8.17)."""
    try:
        out = subprocess.check_output([coqc, "--version"], text=True)
        for line in out.splitlines():
            if "The Coq Proof Assistant" in line:
                parts = line.strip().split()
                for p in parts:
                    if p.startswith("8.17"):
                        return True
        print(f"  ⚠ coqc version may not match jsCoq (need 8.17.x):\n{out.strip()}")
        return False
    except Exception:
        return False


def compile_v_files(coqc: str, workdir: Path) -> list[Path]:
    """Compile each .v file with coqc -Q, return list of .vo paths."""
    vo_files: list[Path] = []
    for fname in ALL_FILES:
        src = workdir / fname
        if not src.is_file():
            print(f"  ✗ source not found: {src}")
            continue
        vo_path = src.with_suffix(".vo")
        print(f"  compiling {fname} → {vo_path.name}")
        subprocess.run(
            [coqc, "-Q", str(PHYSICAL_DIR), LOGICAL_ROOT, str(src)],
            cwd=workdir,
            check=True,
        )
        if vo_path.is_file():
            vo_files.append(vo_path)
        else:
            print(f"  ✗ .vo not produced for {fname}")
    return vo_files


def build_module_manifest() -> dict:
    """Build module manifest from ALL_FILES and DEPS."""
    modules = {}
    for fname in ALL_FILES:
        stem = Path(fname).stem
        mod_name = f"{LOGICAL_ROOT}.{stem}"
        d = DEPS.get(fname)
        modules[mod_name] = {"deps": d} if d else {}
    return {
        "name": PKG_NAME,
        "deps": ["coq-base", "coq-arith", "coq-reals", "coq-collections"],
        "modules": modules,
    }


def build_coq_pkg(vo_files: list[Path], pkg_path: Path) -> None:
    """Create .coq-pkg zip from compiled .vo files."""
    pkg_path.parent.mkdir(parents=True, exist_ok=True)
    manifest = build_module_manifest()

    with zipfile.ZipFile(pkg_path, "w", zipfile.ZIP_DEFLATED) as zf:
        zf.writestr("coq-pkg.json", json.dumps(manifest, indent=2))
        for vo in vo_files:
            arcname = f"{LOGICAL_ROOT}/{vo.stem}.vo"
            zf.write(vo, arcname)

    print(f"  wrote {pkg_path} ({len(vo_files)} .vo modules)")


def build_source_pkg(pkg_path: Path, workdir: Path) -> None:
    """Create .coq-pkg zip from .v source files (fallback when coqc unavailable)."""
    pkg_path.parent.mkdir(parents=True, exist_ok=True)
    manifest = build_module_manifest()

    with zipfile.ZipFile(pkg_path, "w", zipfile.ZIP_DEFLATED) as zf:
        zf.writestr("coq-pkg.json", json.dumps(manifest, indent=2))
        for fname in ALL_FILES:
            src = workdir / fname
            if src.is_file():
                stem = Path(fname).stem
                arcname = f"{LOGICAL_ROOT}/{stem}.v"
                zf.write(src, arcname)

    print(f"  wrote {pkg_path} ({len(ALL_FILES)} .v modules, source-only)")


def install_to_wasm(pkg_path: Path) -> None:
    """Copy .coq-pkg into wasm/ so check.sh's --load can find it."""
    dst = WASM_DIR / f"{PKG_NAME}.coq-pkg"
    shutil.copy2(pkg_path, dst)
    print(f"  installed → {dst}")

    # Also copy the bundle manifest (.json) needed by browser jsCoq
    src_json = pkg_path.parent / f"{PKG_NAME}.json"
    dst_json = WASM_DIR / f"{PKG_NAME}.json"
    if src_json.exists():
        shutil.copy2(src_json, dst_json)
        print(f"  installed → {dst_json}")


def install_to_web(pkg_path: Path) -> None:
    """Copy .coq-pkg into artifacts/web/coq/ so browser pages find it."""
    pkg_dir = WEB_COQ_DIR / "coq-pkgs"
    pkg_dir.mkdir(parents=True, exist_ok=True)
    dst = pkg_dir / f"{PKG_NAME}.coq-pkg"
    shutil.copy2(pkg_path, dst)
    print(f"  installed → {dst}")

    # Bundle manifest
    src_json = pkg_path.parent / f"{PKG_NAME}.json"
    if src_json.exists():
        shutil.copy2(src_json, pkg_dir / f"{PKG_NAME}.json")
        print(f"  installed → {pkg_dir / f'{PKG_NAME}.json'}")


def main() -> int:
    force = "--force" in sys.argv

    # Output paths
    build_dir = ROOT / "build" / "coq-pkg"
    build_dir.mkdir(parents=True, exist_ok=True)
    pkg_path = build_dir / f"{PKG_NAME}.coq-pkg"

    if pkg_path.exists() and not force:
        print(f"{pkg_path} exists (use --force to rebuild)")
    else:
        # Check for coqc
        coqc = find_coqc()
        if coqc and not check_coqc_version(coqc):
            # A .vo from another Coq (e.g. the Rocq 9.1 switch of coq/README.md) does not load
            # in jsCoq 8.17, and check.sh `--load`s any package with .vo files: packaging them
            # would silently break the WASM checker. Source-only is slower but correct.
            print("coqc is not 8.17 (jsCoq's version) — building source-only .coq-pkg")
            build_source_pkg(pkg_path, THEORIES)
        elif coqc:
            print(f"Using coqc: {coqc}")
            vo_files = compile_v_files(coqc, THEORIES)
            if not vo_files:
                print("No .vo files produced — falling back to source-only package")
                build_source_pkg(pkg_path, THEORIES)
            else:
                build_coq_pkg(vo_files, pkg_path)
        else:
            print("coqc not found — building source-only .coq-pkg")
            print("  (Run `coqc` to compile .vo files for faster loading.)")
            build_source_pkg(pkg_path, THEORIES)

    install_to_wasm(pkg_path)
    install_to_web(pkg_path)
    print("Done.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
