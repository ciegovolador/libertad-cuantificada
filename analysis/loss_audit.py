#!/usr/bin/env python3
"""Audit a working tree for information LOST relative to a git ref.

The question is not "what lines changed" -- reflowing a paragraph changes every
line and loses nothing. The question is "does every claim the old text made still
appear somewhere in the new text". So: chunk the OLD text, normalise both sides
into one word stream, and ask whether any WINDOW-word run of each old chunk
survives ANYWHERE in the new file.

A declared rename is not loss. Pass --map "old=new" (repeatable); the map is
applied to the OLD text before comparison, so a rename you meant is invisible and
a rename you did not mean is reported.

Exit code 1 if anything is lost, so it can gate a commit.
"""
from __future__ import annotations
import argparse, re, subprocess, sys, unicodedata

TEXT_SUFFIXES = {".md", ".v", ".py", ".txt", ".json", ".sh", ".yml", ".yaml"}


def normalise(text: str) -> list[str]:
    text = unicodedata.normalize("NFKD", text)
    text = "".join(c for c in text if not unicodedata.combining(c))
    return re.sub(r"[^a-z0-9]+", " ", text.lower()).split()


def chunks(text: str, prose: bool) -> list[str]:
    parts = re.split(r"(?<=[.;:])\s+", text) if prose else text.splitlines()
    return [p.strip() for p in parts if p.strip()]


def lost_chunks(old: str, new: str, mapping: dict[str, str],
                window: int = 8, prose: bool = True) -> list[str]:
    """Core, pure, testable. Returns old chunks with no surviving window."""
    for a, b in mapping.items():
        old = old.replace(a, b)
    stream = " ".join(normalise(new))
    out = []
    for chunk in chunks(old, prose):
        words = normalise(chunk)
        if len(words) < window:
            continue
        if not any(" ".join(words[i:i + window]) in stream
                   for i in range(len(words) - window + 1)):
            out.append(chunk)
    return out


def changed_files(ref: str) -> list[str]:
    cmd = ["git", "diff", "--name-only", "--diff-filter=MD", ref]
    out = subprocess.run(cmd, capture_output=True, text=True, check=True).stdout
    return [f for f in out.splitlines()
            if any(f.endswith(s) for s in TEXT_SUFFIXES)]


def old_text(ref: str, path: str) -> str | None:
    r = subprocess.run(["git", "show", f"{ref}:{path}"],
                       capture_output=True, text=True)
    return r.stdout if r.returncode == 0 else None


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--ref", default="HEAD")
    ap.add_argument("--window", type=int, default=8)
    ap.add_argument("--map", action="append", default=[],
                    help='declared rename, "old=new"; repeatable')
    ap.add_argument("paths", nargs="*")
    args = ap.parse_args()

    mapping = {}
    for m in args.map:
        k, _, v = m.partition("=")
        mapping[k] = v

    files = args.paths or changed_files(args.ref)
    total, hits = 0, 0
    for path in files:
        old = old_text(args.ref, path)
        if old is None:
            continue
        try:
            new = open(path, encoding="utf-8").read()
        except (FileNotFoundError, UnicodeDecodeError):
            new = ""
        lost = lost_chunks(old, new, mapping, args.window,
                           prose=path.endswith(".md"))
        total += 1
        if lost:
            hits += 1
            print(f"\n=== {path}: {len(lost)} chunk(s) with no surviving "
                  f"{args.window}-word window ===")
            for c in lost[:40]:
                print("  *", re.sub(r"\s+", " ", c)[:190])
            if len(lost) > 40:
                print(f"  ... and {len(lost) - 40} more")
    print(f"\naudited {total} file(s); {hits} with possible loss")
    return 1 if hits else 0


if __name__ == "__main__":
    sys.exit(main())
