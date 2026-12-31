"""Register the suite's markers wherever pytest is started from.

The pytest config lives in `analysis/pyproject.toml`, which pytest finds only when it runs from
`analysis/` (as CI does). The authoritative run in CLAUDE.md starts from the repository root, where
no config is found, so `after_build` was an unknown mark there: 32 warnings on 2026-11-06, and a
`-m after_build` selection that only worked by accident. The list stays in one place, the
pyproject; this file reads it. Guard: `tests/test_guards_are_healthy.py::
test_every_marker_used_is_registered`.

Parsed with a regex, not `tomllib`: the system interpreter of the authoritative run is 3.10.
"""

from __future__ import annotations

import re
from pathlib import Path

PYPROJECT = Path(__file__).resolve().parent.parent / "analysis" / "pyproject.toml"


def registered_markers() -> list[str]:
    """Each `"name: help"` line of the `markers = [...]` list in [tool.pytest.ini_options]."""
    text = PYPROJECT.read_text(encoding="utf-8")
    section = text.split("[tool.pytest.ini_options]", 1)[1].split("\n[", 1)[0]
    block = re.search(r"^markers\s*=\s*\[(.*?)^\]", section, re.S | re.M)
    return re.findall(r'^\s*"([^"]+)"', block.group(1), re.M) if block else []


def pytest_configure(config):
    for line in registered_markers():
        config.addinivalue_line("markers", line)
