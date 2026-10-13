# Coq formalization: *Libertad cuantificada y reglas de autómatas*

This directory mechanizes results of the paper `manuscript/paper.md`. The paper's §6.4 gives the
per-result status (⊢ mechanized, ◐ partial with the open link named, ∅ not mechanized), and
this file says where everything lives and how to check it.

## Two blocks

| Block | Contents | Library | Checked by |
|---|---|---|---|
| `theories/` | the main block, listed in build order in `_CoqProject` | `Coq.Reals` / `Stdlib` only | native `coqc` **and** jsCoq/WASM (`check.sh`) |
| `theories_native/` | results that need linear algebra or compactness, listed in `_CoqProject.native` | MathComp, mathcomp-analysis | native `coqc` only |

The WASM bundle (`artifacts/web/coq/`) is the artifact readers run in the browser; native
`coqc` is author-time tooling. A file can pass one checker and fail the other: `check.sh`
inlines its `Require Import Libertad.*` dependencies and runs an older stdlib, while `coqc`
links `.vo` files. Every `.v` therefore imports everything it uses. The rules, and the guards
that enforce them, are in the root `CLAUDE.md` ("Los archivos `.v` deben ser AUTOCONTENIDOS").

## Where the status lives

- **`TEST_SUMMARY.md`**: one row per file of `theories/`, with what it proves and its scope.
  `tests/test_guards_are_healthy.py` fails if a file of `theories/` has no row, or if
  `_CoqProject` lists a file that does not exist. The native block is **not** fully covered by
  this table.
- **`sources/coq-verification-table.md`**: the paper ↔ Coq map, by result.
- **`manuscript/result-ids.json`**: stable ids of the paper's numbered results, with the Coq
  files that support each one.

The file lists are not repeated here on purpose. A hand-kept copy of them drifted (by the
time it was replaced it listed about half the files), and the two sources above are kept
complete by tests.

## What "0 `Admitted`" does and does not say

- `theories/` and `theories_native/` contain no `Admitted`.
- Two `Axiom`s carry content:
  - `opial_convergence` (`BaillonHaddadSatiatedConvergence.v`) is Opial's theorem, imported.
  - `non_identifiability` (`ZeroKnowledgeProofSystem.v`) supports no numbered result of the
    paper.
- Files that import an external fact as a section `Hypothesis` say so in their
  `TEST_SUMMARY.md` row and in the paper's §6.4.
- `Coq.Reals` itself rests on the stdlib's classical axioms (`ClassicalDedekindReals`,
  functional extensionality, excluded middle). `Print Assumptions` shows them for every real
  number theorem.

## How to check

**Native** (Rocq 9.1 with MathComp, opam switch `libertad-coq`):

```bash
export PATH=$HOME/.opam/libertad-coq/bin:$PATH
cd coq
coqc -Q theories Libertad theories/FieldTheory.v                  # one file; build its deps first
```

**WASM** (no native toolchain; needs `npm install` once in `wasm/`, jsCoq 0.17.1):

```bash
cd coq && ./check.sh theories/FieldTheory.v
```

Do not run `check.sh` while the full test suite runs: they contend for the same engine.

**Everything, as the project trusts it** (from the repository root):

```bash
LIBERTAD_REQUIRE_COQ=1 LIBERTAD_REQUIRE_LIFEGPT=1 pytest tests/
```

`tests/test_coq_check.py` runs `check.sh` on every file of `theories/`.
`tests/test_coq_native_build.py` builds both blocks from scratch in `_CoqProject` order.
`tests/test_stdlib_name_collisions.py` checks the name-collision registries
(`known-stdlib-collisions.txt`, `known-duplicate-names.txt`). Without the variables, a missing
toolchain turns those tests into skips; with them it is a failure.

## Unmaintained scaffolding in this directory

None of these is used by the test suite, and none is evidence about `theories/`:

- `tests/`: old smoke files that do not compile, one of them with an `Admitted`.
- `run_tests.sh`, `Dockerfile`, `Dockerfile.dev`, `docker-compose.yml`: an
  early setup around Coq 8.17 with MathComp and Coquelicot. The project now builds with Rocq
  9.1 as above.
- `dune`: never run.
- `lib/`: empty.
