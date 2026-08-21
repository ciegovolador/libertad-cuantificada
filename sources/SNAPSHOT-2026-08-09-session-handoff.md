src: snapshot / session handoff (Claude Code)
title: Session handoff, 2026-08-08/09 — tracking theorem integration, two review responses, structural fixes, and the H.10/K.9/Apéndice B/vectorized-γ exploration thread
o/: written at explicit user request ("write an md detailed md so another model can continue") at the end of a long session, to survive a context/model boundary without losing the reasoning behind what was done

# Session handoff — where everything is, and what to do next

This file exists so a **different model, with no memory of this conversation**, can pick
up exactly where it left off. Read this file, then `NUCLEO.md`, then the two `sources/`
files named below in full, before touching `manuscript/paper.md` again.

## 0. Git state (verify this first — it may have drifted)

- Branch: `experiment/virtud-satiation-conditions-as-capabilities`.
- This session's two commits: `7de8407` and `85ee47e` (both already pushed to
  `origin/experiment/virtud-satiation-conditions-as-capabilities`, upstream tracking
  set). Run `git log --oneline -5` and `git status --short` to confirm nothing drifted
  since — if `git status` shows more than `artifacts/web/embed/index.html`,
  `artifacts/web/shared/components/TourEngine.js` (a **different, concurrent session's**
  work — never touch, per standing project rule) and possibly an untracked `review/`
  directory (pre-existing historical record, also never touch), something changed after
  this handoff was written and this file may be stale on those points.
- **Never commit without the user explicitly asking that turn.** This was true all
  session and predates it (see `NUCLEO.md`-adjacent memory: `no-commit-without-explicit-ask`).
  The two commits above happened only because the user explicitly said so both times.
- **Never push without being explicitly asked**, same rule, separate ask each time.

## 1. What shipped in `manuscript/paper.md` (committed, live)

All of this is **in the paper now**, not proposed:

1. **Apéndice K.14** — full write-up of the constant-step tracking theorem (closes the
   "§5 ítem 1(a)" gap that used to say pasos-constantes tracking was unproven). Theorem,
   3-step proof, pseudo-trajectory corollary, and the decreasing-step companion theorem
   (Hecho 5 applied to the iterate itself). ~9 other locations across the paper (Resumen,
   §5, §6.1, K.2, K.10, K.12, K.13's H3 row, §6.4) were updated to stop calling this open.
2. **Apéndice B** — two additions: (a) κ₀ (Teorema 1's rule-level stability margin) as a
   **fourth scale** of the existing γ=1/|λ|=1/Λ=0 "one frontier, three scales" result,
   via exact Euler-discretization algebra (no approximation, verified numerically 200k
   cases); (b) a short, definition-preserving note that γ has the same latent
   square/non-square gap as $E$ — no live definition changed.
3. **Apéndice H.10** — a new Corolario: dimension mismatch between two rules' generated
   spaces $\mathcal V_A,\mathcal V_B$ obstructs *exact* bisimulation between them
   (rank-nullity, reuses H.10's own `g` function, no new machinery). Bidirectional
   cross-reference added between H.10 and Observación 9's "generación afín" (same rank
   question, two different objects, previously never cross-cited).
4. **Apéndice K.9** — extension: Proposición 7's (i)/(ii)/(v) (fast-layer stability,
   fixed point, $S_J+A$ split) generalize from scalar rules to **matrix** rules
   $A,C\in\mathbb R^{n\times n}$, **without needing $A,C$ to commute** (a wrong assumption
   I made and then corrected — see §3 below). Formulas verified to machine precision,
   reduce exactly to the paper's own scalar formulas at $n=1$. Honest limit, with an
   explicit counterexample (not a supposition): the clean 3-regime classification (iv)
   fails at $n\ge2$ — same general-dimension gap Teorema 1 already has, not a new one.
5. **Two independent reviews addressed**: `reviews/clean-slate-audit-2026-08-08.md` and
   `reviews/comprehensive-audit-2026-08-08.md`, each with a dated "Response" section
   appended (not editing the original findings — append-only, per how this project treats
   reviews). Both reviews were verified claim-by-claim, not trusted at face value; several
   of their "CRITICAL" findings turned out to be false positives (documented in the
   Response sections with the reasoning).
6. Assorted STYLE_GUIDE §VIII cleanup (removed internal file-path citations that had crept
   into finished prose, including ones this session itself introduced and caught),
   Resumen rebalancing (the paper's own "framework, not theorems" thesis now leads instead
   of being buried), and small numbering/consistency fixes across `sources/*.md` files
   (`gaps-demostrados.md`, `etapa-4-teorema.md`, `umbral-rapido-lento-*.md`, etc.) that had
   drifted after prior renumbering passes.

## 2. What's derived, verified, but **NOT** in the paper — lives only in `sources/`

Two files, both created this session, both mid-conversation-and-corrected (read the
correction notes inside them, not just the first draft of each section — several early
claims in both files were found wrong or overclaimed later in the same session and fixed
in place, with the correction left visible rather than silently edited out):

### `sources/cuarta-escala-frontera-critica-kappa0.md` (87 lines)
Retroactive write-up of the κ₀-as-fourth-scale derivation (item 2a above) — this was
derived live in chat and written straight into the paper *before* a source file existed
for it, which is exactly the process gap fixed in §4 below. Short, self-contained, fully
verified, already integrated — this file is now just the audit trail for something
already shipped, nothing pending here.

### `sources/rango-generacion-bisimulacion-entre-reglas-y-gamma.md` (526 lines) — the big one
This is where almost all of the *unresolved* work lives. Structure:
- **§0-§2**: the H.10 bisimulation corollary (shipped, item 3 above) — closed.
- **§3.1-§3.2**: a **full vectorization of γ** (Definición 3/4, Proposición 1 — currently
  scalar effort/reaction $v,u\ge0$) to vector-valued $\vec v,\vec u\in\mathbb R^n$. Derived
  via $S+A$ decomposition of $\Gamma:=Du(\vec v)$ (**not** SVD — corrected from an initial
  wrong instinct to reach for SVD; $S+A$ is the right tool because $\Gamma$ is naturally
  square, matching Proposición 5 and Apéndice B's own already-established tooling, not the
  genuinely-rectangular case SVD is for). Also derived a vectorized Proposición 1: the
  exact vector Fundamental Theorem of Calculus identity survives (unbiased for a
  **path-averaged** Jacobian $\bar\Gamma$), losing only the scalar MVT's *pointwise*
  reading, not unbiasedness itself (an earlier draft of this same section wrongly said
  only an inequality survives — corrected in place, read the "Corrección" callouts).
- **§3.2b, §3.3, §4, §6**: **major self-corrections and missing-connection finds**,
  triggered by the user repeatedly asking "did we lose information / check missing
  connections" — this is the most important part of the file for a fresh reader, because
  it documents real mistakes caught mid-session:
  - The "S+A, quadratic form" fact I derived and verified numerically for $\Gamma$ is
    **not new** — it's a weaker corollary of **Proposición 5** (already proven, for *any*
    real square matrix, already Coq-verified, K.18). Should be cited, not re-derived.
  - **Apéndice K.11** (Observación 4 + Proposición 8) already generalizes the *identical*
    "measure by perturbation" principle to vector-valued rule-space $\theta$, and the
    paper's own text (Observación 2) explicitly names this as a recurring pattern before
    this session ever touched it. Proposición 8's technique (infinitesimal per-axis
    probing) is cleaner than the finite-pair approach used in §3.2.
  - **Apéndice C**'s fluctuation-dissipation identity, $\partial b/\partial N =
    \mathrm{Cov}_w(V,C)/T$, is a **fourth** existing instance of the same principle —
    the closest structural match of all of them (same "static function, vector in/out"
    shape). Checked directly against **Observación 6/K.25**: the *real* half of this
    question (does $\mathrm{Cov}_w(V,C)$'s symmetric part destabilize the free field) is
    **already answered** there (reuses Proposición 5(i)'s Bendixson bound verbatim). The
    *antisymmetric* half — whether $\mathrm{Cov}_w(V,C)$'s rotational part is nonzero in
    the free field, and what it means under the bivector isomorphism (Lema 3, Apéndice L,
    which is stated in full generality and just... applies) — has **never been touched
    anywhere in the paper**. This is the single most concrete, well-scoped, genuinely open
    mathematical question this session produced. Nobody has checked it yet.
  - §6 packages all of the above into **one general Principle** (a $C^1$ map
    $f:\mathbb R^p\to\mathbb R^q$, an operating point, four elementary facts) with **four**
    named instances in a table: scalar γ (§3 of the body), rule-sensitivity (K.11),
    fluctuation-dissipation (Apéndice C), and the new vectorized γ (this document). This
    was the user's explicit ask ("I want to simplify by generalising") — deliberately
    **not** proposed as a rewrite of the existing three (too risky, touches stable
    published results for no gain beyond tidiness); only the new instance would cite the
    Principle rather than repeat its proof, if it's ever integrated.
- **§5**: the honest status ledger. As of this file's last edit, §1/§2/§3.3 are fully
  resolved and shipped; §3.1/§3.2 (vectorized γ itself) are fully derived, fully
  corrected, and **deliberately not integrated** — this is a scope decision, not a
  verification gap. The user was explicit: *"witout toching paper"* while deriving it.

## 3. Explicit corrections made mid-session (do not repeat these mistakes)

1. First instinct for generalizing γ reached for **SVD** (copying Apéndice B's
   *non-square* $E$ case). Wrong tool for a naturally-square $\Gamma$ — $S+A$ is right,
   matching Proposición 5/Apéndice B's *other*, square-non-normal case.
2. Claimed the vectorized Proposición 1 only survives as an **inequality with bias**.
   Wrong — the vector FTC gives an **exact** identity for a path-averaged Jacobian; what's
   lost is only the pointwise ξ-interpretation, not unbiasedness.
3. Claimed the K.9 matrix generalization ($\mathrm{spec}(M)^2=\mathrm{spec}(AC)$) needed
   $A,C$ to **commute**. Wrong — direct eigenvector computation shows it holds
   unconditionally; verified against 2000 non-commuting random pairs.
4. Claimed the $S+A$ quadratic-form fact for $\Gamma$ was a **new, independently verified
   finding**. Wrong — it's a corollary of the already-proven Proposición 5; should have
   been a citation, not a derivation.
5. **Wrote the κ₀ result directly into `paper.md` before any `sources/` file existed for
   it.** This is a process violation, not a math error — fixed by writing the retroactive
   source file (§2 above) and adding a new **Step 0** to
   `.claude/skills/source-integration/SKILL.md` requiring the source file to exist
   *before or alongside* any paper edit, never after. Read that Step 0 before adding
   anything new to the paper — it uses this exact incident as its own worked example.

None of these were caught by getting them right the first time — all five were caught by
the user's own recurring checklist ("did we lose information, check missing connections,
2nd/3rd order, are you looking for DOI and Coq") forcing a re-verification pass. **Expect
to need the same discipline going forward**: verify claims against the live file, not
memory of the file; check named-but-unvisited cross-references (Observación 2 named *two*
appendices, K.11 and Apéndice C — only one was checked on the first pass).

## 4. Two dead ends, recorded so they aren't retried from scratch

- **γ for F4 (discrete, no-gradient rules) via Levenshtein distance**: tried twice.
  First attempt tested the wrong thing (configuration-space perturbation under a fixed
  rule — that's what Λ/Apéndice B already measures for row F1). Second, correctly-targeted
  attempt (perturbing the *rule table* by one bit, same initial configuration) came back
  negative — elementary CA rule-space isn't "smooth" under raw Hamming distance on rule
  bits, so no class-dependent signal survives. Recorded in `NUCLEO.md`. Not disproven in
  principle — a behaviorally-weighted rule metric might still work — but the naive version
  is closed, don't repeat it verbatim.
- **H(w) empowerment (Observación 13) / T>0 bisimulation metric (Props 16/17) connected to
  γ/|λ|**: rejected on a clean type-mismatch, not just difficulty. Both live under the
  paper's own explicitly-flagged "lectura de política de muestreo," which the text itself
  says is **not a consequence** of Definiciones 1–4 — the same definitions γ/|λ| are built
  on. Forcing the connection would be a category error, not a stretch. Recorded in
  `NUCLEO.md`.

## 5. The single most concrete open thread, if continuing this exact line of work

Check whether $A:=\tfrac12(\mathrm{Cov}_w(V,C)-\mathrm{Cov}_w(C,V))$ (the antisymmetric
part of the Apéndice C fluctuation-dissipation Jacobian) is nonzero in the free field
($V$ unrelated to $C$), and if so, what its bivector reading (Lema 3, Apéndice L) means
concretely. This is precisely scoped, sits on machinery that already exists on both ends
(the object is already in the paper in closed form; the bivector isomorphism is already
proven in full generality), and nobody — including this session — has actually computed
it. See `sources/rango-generacion-bisimulacion-entre-reglas-y-gamma.md` §4 for the exact
framing and why it's distinct from what Observación 6 already proves (real part only).

> **Closure, 2026-08-11.** This thread is **closed** by `coq/theories/AntisymmetricFD_Bivector.v`
> (a session that started before this handoff was written, then this handoff). Free-field
> family of 2-region examples ($V$=identity, $C=(1,1)\|(1,-1)$, $T=1$) where the softmax
> weights collapse structurally to $1/2$ (α₀=α₁=s), proving
> `beta_nonzero : forall s, A₁₂ = 1/4 ≠ 0` for **every** query $N=(s,0)$, $s\in\mathbb R$ —
> a whole one-parameter family, not a single point — and `beta_bivector_nonzero`
> (iota link mechanized via `iota_zero_iff`, 0 admits, passes `check.sh`/jsCoq); by Lema 3
> the antisymmetric part reads as the bivector $B=\frac14\,e_1e_2$. It is an *existential*
> negation of "bivector trivial in the free field" along an entire family — **not** "for all
> free fields" (median degeneracies like $V=C$ making $\mathrm{Cov}$ symmetric; the fully
> general "generically ≠0 over all V,C,N" claim is NOT mechanized). Status updates recorded
> in NUCLEO.md (new bullet), `sources/fluctuation-dissipation-linear-response.md` (item 2),
> `sources/rango-generacion-bisimulacion-entre-reglas-y-gamma.md` §4 (the "plausible but
> not verified here" passage now says verified-by-family), and a new row in
> `sources/coq-verification-table.md`.

## 6. Process notes for whoever picks this up

- `NUCLEO.md` has three new/updated bullets from this session: the κ₀ fourth-scale entry,
  the Observación 9 geometric-hypotheses correction, and the F4/γ negative-result entry —
  read them, they're short and current as of this commit.
- `.claude/skills/source-integration/SKILL.md` has a new Step 0 (read it) — this
  supersedes the old implicit assumption that a `sources/` file always precedes paper
  work; it does now, explicitly, with an enforcement example.
- Standing rules that predate and outlived this session, still in force: never commit or
  push without an explicit ask that turn; never touch `artifacts/web/*` (different
  session's territory); never edit contents of `review/` or `reviews/` (frozen historical
  records — append-only "Response" sections are the one exception, already used twice this
  session); always verify a citation/DOI before using it, never recall-and-trust.
