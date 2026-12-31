---
name: fix-ci
description: Get this repo's GitHub Actions CI green, and keep it green, by reproducing every job from a fresh clone BEFORE pushing — use when the user says some variant of "the PR is failing checks", "still failing", "CI is red", pastes a "CI / lint-and-test … Failing after 2m" line, or asks to push a branch whose CI has not been reproduced. Also the pre-push checklist after any change to tests/, analysis/*.py, ci.yml, ci-budgets.json, coq/README.md's opam line or the pytest markers. Never publishes: deploy-production and canary run only on push to main.
---

# Fix CI from the root cause, reproduced locally first

**The failure this exists to prevent** (2026-10-30, measured): a branch passed the full local
authoritative run (1133 tests, `LIBERTAD_REQUIRE_COQ=1`) and then failed CI **three pushes in a
row**, each time on the next step down the job. `main` had been red since 2026-09-16 (54
commits of drift nobody saw). Not one failure was in the mathematics. Every one was a check
that runs in only one place:

| Push | Failed on | Root cause | Fix that stays |
|---|---|---|---|
| 1 | Ruff (blocking, on tests/) | 11 errors + 14 unformatted files; nobody ran ruff on `tests/` locally | fixed; ruff run in this checklist |
| 1 | CI budgets | ruff 800 > 266 (579 were N806/N803 math names), mypy 735 > 230 (530 annotation-presence codes) | rules ignored in `analysis/pyproject.toml` **with the reason**; ceilings LOWERED to the max measured in both envs |
| 1 | coq-guards | job installed MathComp without `mathcomp-analysis`: "Unable to locate library" in 4 native files | `test_toolchain_versions_agree.py::test_ci_coq_job_installs_what_the_readme_documents` (README ↔ devcontainer ↔ ci.yml) |
| 2 | actionlint | shellcheck SC2129 (repeated `>> "$GITHUB_ENV"`), there since September; `@latest` | grouped `{ …; } >> "$GITHUB_ENV"`; pinned `@v1.7.12` |
| 3 | Run pytest | 16 tests read the BUILT site / `data/raw` / git history, in a job that never builds and clones shallow; 420 skips > 365 | pytest marker `after_build` (lint-and-test runs `-m "not after_build"`, the `build` job runs `-m after_build` after `build_all.sh`); `fetch-depth: 0`; `skipif` when `data/raw` is missing |

**2026-11-13: `main` red again, and four more classes.** The red was only `deploy-production`, from
2026-10-30 on.
- **The push from a fresh repo has no credentials.** `publish_web.py` pushes `gh-pages` from a temp
  repository, which never gets what `actions/checkout` writes into the clone's config. `GITHUB_TOKEN`
  was passed and unused. Now it goes as an `http.extraheader` (never in the URL, which git may echo), and
  the job declares `contents: write`. Guards: `test_the_deploy_push_authenticates_without_putting_the_token_in_the_url`
  and `test_the_deploy_job_can_write`.
- **A test that needs `node_modules` is an `after_build` test.** `render_index()` reads KaTeX from
  `analysis/node_modules`, which only the build job installs. Two tests failed in a fresh clone and
  passed in the working tree.
- **A full disk makes mypy crash, and a crashed mypy reports a small count.** The budget is a
  ceiling, so the vacuous count passes. Read mypy's last line («Found N errors in M files (checked K
  source files)»): if it is not there, the count is not a count. Check `df -h /` first.
- **A false alarm.** In a fresh clone on a machine with `coqc` and no built `.vo`,
  `test_colliding_names_resolve_to_the_project_not_the_stdlib` reports UNRESOLVED. CI's lint-and-test
  job has no `coqc` and skips it, and coq-guards builds the `.vo` first. Don't fix it.

Why the local run missed them: **the working tree is not a clone.** It has the built site
(`paper.html`, `index.html`, labs, 404), `data/raw/`, `node_modules`, full history and every
`.vo`. CI has none. A reproduction in the working tree passed and CI still failed 16 tests.

## 1. Read the failure, don't guess it

```bash
gh run list --branch <branch> --limit 6 --json databaseId,headSha,event,status,conclusion
gh run view <run> --json jobs --jq '.jobs[] | "\(.name): \(.status) \(.conclusion)"'
gh api repos/<owner>/<repo>/actions/jobs/<job-id>/logs > <scratch>/job.log   # then grep it
```

Find the failing **step**, and read `.github/workflows/ci.yml` for that step's exact command.
Steps fail in order, so the next push will show the step AFTER this one: reproduce the whole
job, not just the step that is red.

## 2. Reproduce lint-and-test from a fresh clone

The versions are CI's, not `.venv`'s. `analysis/pyproject.toml` says only `ruff>=0.6` / `mypy>=1.10`,
so CI gets whatever is newest that day: read the resolved versions from the job log's
"Install dependencies" step (2026-10-30: ruff 0.17.3 vs local 0.17.1, mypy 2.4.1 vs 2.4.0). A
new ruff release can turn CI red with no commit. Python 3.11, only `.[dev]` (no torch, no
playwright).

```bash
S=<scratchpad>
git clone -q . $S/clone && cd $S/clone/analysis          # commits only: stash nothing, push nothing
python3.11 -m venv $S/civenv && $S/civenv/bin/pip install -q -e '.[dev]'
# CI's bootstrap step — ORDER MATTERS (coq/site.css is in sw_template STATIC_ASSETS)
mkdir -p ../artifacts/web/coq && cp ../artifacts/web/site.css ../artifacts/web/coq/site.css
python3 build_sw.py
uvx ruff@<ci-ver> check ../tests && uvx ruff@<ci-ver> format --check ../tests
uvx ruff@<ci-ver> check . ../tests --select F401,F811,F841
uvx ruff@<ci-ver> check . --output-format=concise > $S/ruff.txt; grep -c ':' $S/ruff.txt
$S/civenv/bin/mypy . > $S/mypy.txt 2>&1; grep -c '^[^ ].*: error:' $S/mypy.txt
$S/civenv/bin/pytest -q ../tests --ignore=../tests/test_lab_bdd.py \
  --ignore=../tests/test_coq_check.py --ignore=../tests/test_coq_native_build.py \
  -m "not after_build" --junitxml=$S/pytest.xml > $S/pytest.log 2>&1; echo "exit=$?"
python3 ../tests/check_ci_budgets.py --junit $S/pytest.xml --ruff <n> --mypy <n>
```

- The two `--ignore`s: CI **skips** those modules (no `npx`/`coqc`); locally they would compile
  every theory for an hour. Add their ~7 skips by hand when comparing against
  `max_skipped_tests`.
- **Never pipe** the pytest run (`| tail` returns tail's exit code). Redirect, then read.
- actionlint: downloading the binary was denied by the auto-mode classifier. Don't work around
  it: ask the user, or read every `run:` block for repeated `>> "$GITHUB_ENV"` and unquoted
  `$VARS` (SC2129/SC2086).

## 3. Reproduce the build job

```bash
cd $S/clone && ln -s <repo>/analysis/node_modules analysis/node_modules
ln -s <repo>/wasm/node_modules wasm/node_modules     # CI runs `npm ci` instead
analysis/build_all.sh --html-only > $S/build.log 2>&1; echo "exit=$?"
cd analysis && $S/civenv/bin/pytest -q ../tests --ignore=../tests/test_lab_bdd.py -m after_build \
  > $S/after_build.log 2>&1; echo "exit=$?"
```

Never `build_pdf.py`, never `publish_web.py`, never touch gh-pages.

## 4. Fix the class, then guard it

- **A test that reads a generated file** gets `@pytest.mark.after_build` (or module
  `pytestmark`), never a new `-k "not …"` entry in `ci.yml`: a hand list drifts, a marker
  travels with the test. Register new markers in `analysis/pyproject.toml`, the one list;
  `tests/conftest.py` reads it so a run from the repository root sees them too
  (`test_every_marker_used_is_registered` fails on an unregistered one).
- **Config is found from the directory you run in.** pytest and ruff read `analysis/pyproject.toml`
  only when started from `analysis/`, as CI does. From the root, pytest had no markers (32
  unknown-mark warnings in the 2026-11-06 authoritative run) and ruff used its defaults, reporting
  dozens of findings CI never sees. Reproduce a CI step from `analysis/`, with CI's own command line.
- **A test that reads gitignored data** (`data/raw`, checkpoints) gets a `skipif` on the path,
  like its neighbours — and if the number matters, a `LIBERTAD_REQUIRE_*` variable so the
  authoritative run fails instead of skipping.
- **A version or package list copied in two places** gets a drift test across ALL copies
  (README opam line, `.devcontainer/devcontainer.json`, `ci.yml`), plus a non-vacuity test fed
  the old broken input. Agreement between two copies is not correctness; the third copy was
  the one that was wrong.
- **A budget overrun**: never just raise the ceiling. Find what the count is made of
  (`cut -d: -f4 | sort | uniq -c`); if a rule is noise in this repo, ignore it in config with
  the reason, then set the ceiling to the MAX measured across CI's and the local tool
  versions — and LOWER it. Record the measurement in `ci-budgets.json`'s `_ratchet`.
- **A tool at `@latest`** (or an open `>=` range) is a different checker every week; pin it
  when it blocks (actionlint is pinned; ruff/mypy are not yet, see step 2).

## 5. Push, then watch the RIGHT run

Only with the user's go-ahead this turn. After pushing:

```bash
gh run watch <new-run-id> --exit-status --interval 60 > $S/watch.log 2>&1   # background
```

Two runs per commit (push + pull_request). A watcher started on the previous commit reports
the OLD result — check `headSha` before reading a conclusion. coq-guards takes ~30+ min; report
lint-and-test/build as soon as they land and say coq-guards is still running rather than
predicting it. `deploy-preview` only echoes a URL (publishes nothing); `deploy-production` and
`canary` are main-only.

## 6. Report

Per failure: step → root cause → fix → the guard that keeps it fixed. Then a table of every
job's state on the new SHA, with "running" where it is running. Then update
`memory/reproduce-ci-before-push.md` if a new failure class appeared.
