#!/usr/bin/env python3
"""
Resolve Require Import Libertad.X by inlining dependencies.
Collects stdlib Requires and emits them at top level.
Strips Libertad.X. qualifiers for section-free modules.
"""

import re
import sys
from pathlib import Path

THEORIES = Path(__file__).parent / "theories"

RE_LIBERTAD_REQUIRE = re.compile(
    r'^\s*Require\s+Import\s+Libertad\.(\w+)\s*\.\s*(?:$|\(\*)'
)
RE_STD_REQUIRE = re.compile(
    r'^\s*Require\s+Import\s+(?!(Libertad|Coq)\b)(\w+(?:\s+\w+)*)\s*\.'
)

_seen_files: set[Path] = set()


def _has_sections(path: Path) -> bool:
    return bool(re.search(r'^\s*Section\s+\w+', path.read_text(encoding="utf-8"), re.MULTILINE))


def _qualifier_free(mod: str) -> bool:
    f = THEORIES / f"{mod}.v"
    return f.is_file() and not _has_sections(f)


def resolve(path: Path) -> str:
    """Resolve all Libertad.Requires recursively, returning inlined content.

    _seen_files is checked before any caching: a file already inlined once
    this run (whether via a circular dependency or a genuine diamond --
    two different requirers pulling in the same shared dependency, e.g.
    both LyapunovRayleighSandwich.v and LyapunovQuadraticDerivative.v
    Require Import Libertad.BendixsonGeneralDim) must return "" on repeat
    encounters, not its full content again -- otherwise the dependency's
    definitions get emitted twice, and coqc/jsCoq rejects the redefinition."""
    if path in _seen_files:
        return ""  # already inlined once this run
    _seen_files.add(path)

    src = path.read_text(encoding="utf-8")
    lines = src.splitlines(keepends=True)
    out: list[str] = []

    for line in lines:
        m = RE_LIBERTAD_REQUIRE.match(line)
        if m:
            dep_mod = m.group(1)
            dep_file = THEORIES / f"{dep_mod}.v"
            if dep_file.is_file():
                # Recursively resolve dep
                dep_content = resolve(dep_file)
                out.append(dep_content)
                if not dep_content.endswith("\n"):
                    out.append("\n")
                # Don't keep the original Require line
            else:
                out.append(line)  # dep not found, keep original
        else:
            out.append(line)

    return "".join(out)


def main() -> int:
    if len(sys.argv) < 2:
        print(f"usage: {sys.argv[0]} <file.v>", file=sys.stderr)
        return 1
    src = Path(sys.argv[1])
    if not src.is_file():
        print(f"file not found: {src}", file=sys.stderr)
        return 1

    # Clear state for a fresh run
    _seen_files.clear()

    # Get fully inlined content
    inlined = resolve(src)

    # Track which Libertad modules were inlined (for qualifier stripping)
    inlined_mods: set[str] = set()
    for line in inlined.splitlines():
        m = RE_LIBERTAD_REQUIRE.match(line)
        if m:
            dep_mod = m.group(1)
            dep_file = THEORIES / f"{dep_mod}.v"
            if dep_file.is_file():
                inlined_mods.add(dep_mod)

    # Extract stdlib requires from inlined content
    std_imports: set[str] = set()
    clean_lines: list[str] = []
    for line in inlined.splitlines():
        if RE_STD_REQUIRE.match(line):
            std_imports.add(line.strip())
        else:
            clean_lines.append(line)

    # Build output: stdlib requires first, then clean content
    out_lines: list[str] = []
    if std_imports:
        out_lines.extend(sorted(std_imports))
        out_lines.append("")  # blank line

    out_lines.extend(clean_lines)
    result = "\n".join(out_lines)

    # Strip Libertad.X. qualifiers for section-free modules
    for mod in sorted(inlined_mods):
        if _qualifier_free(mod):
            result = result.replace(f"Libertad.{mod}.", "")

    sys.stdout.write(result)
    return 0


if __name__ == "__main__":
    raise SystemExit(main())