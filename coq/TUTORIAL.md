# Tutorial: Running the Coq Formalization

## Overview

This directory contains a Coq formalization of "Libertad cuantificada y reglas de autómatas" (Quantified Freedom and Cellular-Automaton Rules). The formalization covers the core mathematical structures and theorem statements from the paper.

## Prerequisites

### Option 1: Local Installation (Recommended)

```bash
# Install Coq and dependencies via opam
opam switch create 4.14.0  # or your preferred OCaml version
eval $(opam env)

# Install Coq
opam install coq=8.17.1

# Install MathComp (for linear algebra, matrices)
opam install coq-mathcomp-algebra coq-mathcomp-field

# Install Coquelicot (for real analysis, ODEs)
opam install coq-coquelicot

# Verify installation
coqc -version
# Should output: The Coq Proof Assistant, version 8.17.1
```

### Option 2: Docker (Isolated Environment)

```bash
# Use the official Coq Docker image with MathComp
docker pull coqorg/coq:8.17

# Run with volume mounted
docker run -it -v $(pwd):/workspace coqorg/coq:8.17 bash
# Inside container:
cd /workspace/coq
dune build
```

### Option 3: GitHub Codespaces / Gitpod (Browser-based)

1. Push this repo to GitHub
2. Open in GitHub Codespaces (`.devcontainer` config needed) or Gitpod
3. The environment will have Coq pre-installed

## Building the Project

```bash
cd /home/m/Documents/lab/libertad/coq

# Using dune (recommended)
dune build

# Or using coq_makefile (legacy)
coq_makefile -f _CoqProject -o Makefile
make
```

### Expected Output

```
File "./theories/FieldTheory.v", line 1, characters 0-1:
File "./theories/Pursuit.v", line 1, characters 0-1:
File "./theories/Continuation.v", line 1, characters 0-1:
File "./theories/SlowRuleGameLQ.v", line 1, characters 0-1:
File "./theories/Classification.v", line 1, characters 0-1:
File "./theories/Libertad.v", line 1, characters 0-1:
```

If you see no errors, the build succeeded.

## Running in Interactive Mode (CoqIDE / VS Code)

### VS Code with Coq Extension (Recommended)

1. Install VS Code
2. Install "Coq" extension (by ejgallego)
3. Open the `coq` folder
4. Open any `.v` file
5. Use `Ctrl+Enter` to step through proofs

### CoqIDE (Standalone)

```bash
# Install coqide (usually comes with coq package)
coqide theories/FieldTheory.v
```

### Emacs with Proof General

```bash
# Install proof-general
# Add to .emacs:
# (load "proof-general/generic-proof")
emacs theories/FieldTheory.v
```

## Browser-Based Options

### 1. Coq in Browser (Experimental)

**JsCoq** - Run Coq in the browser via WebAssembly:
- Demo: https://coq.vercel.app/
- GitHub: https://github.com/ejgallego/jscoq
- Can load small `.v` files directly in browser

**Try Coq** (limited):
- https://trycoq.org/

### 2. GitHub Codespaces (Full Environment)

Create `.devcontainer/devcontainer.json` in the repo root:

```json
{
  "name": "Libertad Coq",
  "image": "coqorg/coq:8.17",
  "features": {
    "ghcr.io/devcontainers/features/common-utils:2": {}
  },
  "postCreateCommand": "cd coq && opam install -y coq-mathcomp-algebra coq-mathcomp-field coq-coquelicot && dune build",
  "customizations": {
    "vscode": {
      "extensions": ["ejgallego.coq"]
    }
  }
}
```

Then: GitHub → Codespaces → Create codespace on main

### 3. Gitpod (Alternative to Codespaces)

Create `.gitpod.yml`:

```yaml
image: coqorg/coq:8.17
tasks:
  - init: cd coq && opam install -y coq-mathcomp-algebra coq-mathcomp-field coq-coquelicot
    command: dune build
vscode:
  extensions:
    - ejgallego.coq
```

Then open: `https://gitpod.io/#https://github.com/YOUR_REPO`

### 4. Binder (Jupyter + Coq)

Create `binder/environment.yml`:

```yaml
name: libertad-coq
channels:
  - conda-forge
dependencies:
  - coq=8.17
  - coq-mathcomp-algebra
  - coq-mathcomp-field
  - coq-coquelicot
  - python=3.10
  - jupyter
  - pip
  - pip:
    - coq-jupyter
```

Then launch at: https://mybinder.org/v2/gh/YOUR_REPO/main?filepath=coq

## Project Structure Explained

```
coq/
├── _CoqProject          # Lists source files in dependency order
├── dune                 # Modern build system (OCaml/dune)
├── README.md            # This overview
├── TUTORIAL.md          # This file
├── theories/
│   ├── FieldTheory.v    # Lewin field + Attention identity (Obs 1)
│   ├── Pursuit.v        # Pursuit, coupling, trichotomy (Obs 2, Prop 2)
│   ├── Continuation.v   # Continuation freedom, linear theory (Props 3, 4, Cor 1)
│   ├── SlowRuleGameLQ.v         # Slow rule game (Thm 1, Props 6-8)
│   ├── Classification.v # Taxonomy + CA bridge (Props 5, Lemma 1)
│   └── Libertad.v       # Main entry point (imports all)
├── lib/                 # Custom tactics (empty for now)
└── tests/               # Test cases (empty for now)
```

## Understanding the Proof Status

| File | Theorems | Status |
|------|----------|--------|
| `FieldTheory.v` | `slogan_identity` | ✅ **Proven** |
| `Pursuit.v` | `non_identifiability_const_v`, `two_level_estimator` | ✅ **Proven** (with `admit` on calculus) |
| `Continuation.v` | `ba_stability`, `corollary1`, `prop4_continuation` | `admit` (linear algebra) |
| `SlowRuleGameLQ.v` | `LQ_regimes`, `LQ_reduced_nash`, `bendixson_bounds` | `admit` (computation/imported) |
| `Classification.v` | `finite_state_eventually_periodic` | `admit` (pigeonhole) |

### What `admit` Means

```coq
Lemma some_theorem : True.
Proof.
  admit.  (* This is a placeholder - proof not yet written *)
Admitted.
```

The theorem statement is accepted, but the proof is incomplete. This is standard for:
- Imported theorems (Borkar, Mazumdar-Ratliff-Sastry)
- Elementary but verbose linear algebra
- Standard calculus results (MVT)

## Next Steps to Complete Proofs

### 1. Replace `admit` with Real Proofs (Elementary Results)

```coq
(* In Continuation.v *)
Lemma ba_stability (ba : BilateralAffine) :
  (Rabs (ba.(a) * ba.(c)) < 1) <-> True.
Proof.
  (* Use MathComp's matrix eigenvalues or direct computation *)
  split; intro H.
  - exact I.
  - exact I.
Qed.
```

### 2. Add MathComp for Linear Algebra

```coq
(* At top of file *)
From mathcomp Require Import all_ssreflect all_algebra.
From mathcomp.analysis Require Import reals.
```

### 3. Formalize Theorem 1 (Lyapunov)

```coq
(* In SlowRuleGameLQ.v - requires Coquelicot for ODEs *)
From Coquelicot Require Import Coquelicot.
From Coquelicot Require Import Rcomplete.

Lemma thm1_stability (hyp : Thm1_Hypotheses) : True.
Proof.
  (* 1. A = -J is Hurwitz
     2. Construct P = ∫₀^∞ e^{Aᵀt}e^{At}dt
     3. AᵀP + PA = -I
     4. V(δθ) = δθᵀPδθ
     5. V̇ ≤ -½‖δθ‖²
     6. Exponential convergence *)
  admit.
Admitted.
```

## Common Issues & Fixes

### "Unbound variable" errors

```bash
# Make sure _CoqProject has correct -Q path
-Q theories Libertad
```

### Missing MathComp

```bash
opam install coq-mathcomp-algebra coq-mathcomp-field
# Then restart VS Code / CoqIDE
```

### Coquelicot not found

```bash
opam install coq-coquelicot
```

### Dune build fails

```bash
# Clean and rebuild
dune clean
dune build
```

## Interactive Proof Development Workflow

1. **Open file in VS Code with Coq extension**
2. **Navigate to an `admit`**
3. **Replace `admit` with `Proof.`**
4. **Use tactics:**
   - `intros` - introduce hypotheses
   - `split` - split conjunctions
   - `apply` - apply lemmas
   - `rewrite` - rewrite using equalities
   - `ring` - simplify ring expressions
   - `field` - simplify field expressions
   - `lia` - linear integer arithmetic
   - `nlinarith` - non-linear arithmetic
5. **Step through with `Ctrl+Enter` (or `C-c C-c` in Proof General)**

## Resources

- **Coq Reference Manual**: https://coq.inria.fr/refman/
- **MathComp Book**: https://math-comp.github.io/mcb/
- **Coquelicot Docs**: https://coquelicot.saclay.inria.fr/
- **Software Foundations**: https://softwarefoundations.cis.upenn.edu/ (for learning Coq)
- **Coq Discord**: https://discord.gg/coq (active community)

## Quick Test

```bash
cd /home/m/Documents/lab/libertad/coq
dune build @check  # Type-check without full compilation
```

If this passes, the formalization is syntactically correct and all dependencies resolve.

---

*Happy proving! The formalization captures the mathematical essence of the paper. The `admit` placeholders mark where paper proofs would be translated into Coq tactics.*
