---
name: attack-coq-gap
description: Close a real, well-scoped Coq gap — use when the user says some variant of "work in sources, use native Coq, solve the main issue, make bold thing that moves the whole project forward, follow the process" (13+ occurrences in this project's history), "u need something that moves the needle, do the important thing, follow the plan, be bold," or a terse direct nudge once a target is already agreed ("do it," "what's missing for a fully vectorized theory"). This is a directive to actually prove something, not to plan or survey — pair with `calibration-check` first only if the target isn't already chosen.
---

# Attack a Coq gap

1. **Read the target's own source doc and paper section before writing any Coq.** The
   `sources/*.md` file for the gap (or the nearest `coq-verification-table.md` row) usually
   already states the honest scope and the specific remaining piece — don't re-derive from
   scratch what's already been scoped. If no doc exists yet for the thing you're attacking,
   this is exactly `source-integration`'s step 0: write one, even a short one, before or
   alongside the Coq work.
2. **Derive the mathematical content BY HAND first, and verify it before touching Coq.**
   This project's own history: closures that skipped this step and went straight to Coq
   wasted the most time; the ones that worked (deriving Observación 11's descent lemma
   connection, verifying Observación 15's wedge formula algebraically) checked the algebra
   by hand, confirmed it matched the paper's own claim, *then* mechanized. If the hand
   derivation doesn't check out, stop — don't mechanize a wrong claim.
3. **"Bold" does not mean "unverifiable."** If the honest route to closing something needs a
   multi-page symbolic computation with no Coq/CAS way to check it (this project's own
   example: the Hopf cubic coefficient, needing third-order Taylor terms of an unknown
   sign), that's a sign to say so and redirect, not to grind through it by hand and hope.
   Prefer a route that stays inside what `check.sh` can confirm.
4. **Scratch first, iterate, then port.** Write to a `ZZZ`-prefixed scratch file in
   `coq/theories/`, run `./coq/check.sh theories/ZZZWhatever.v` after every real change (not
   after a whole file), fix based on the actual error text, then copy the verified content
   into the real filename and delete the scratch file. Never trust a `Qed.` you haven't run
   `check.sh` against this session — a source doc's own "0 Admitted" claim is unverified
   until you've compiled it yourself.
5. **Known jsCoq/WASM failure modes, hit repeatedly across sessions — check these before
   assuming a bug is exotic:**
   - `nra`/`lra` cannot multiply two hypotheses together (e.g. derive `0<c*eta` from
     `0<c` and `0<eta`) — that's nonlinear; `assert` the product fact explicitly via
     `Rmult_lt_0_compat`/`Rmult_le_pos` first, then `lra` can use it as a linear atom.
     Same failure mode, subtler form: if hypothesis `HA` contains an atom `k*X` and a
     separate fact relates `X` to `Y` linearly, `lra` cannot derive anything about `k*Y` —
     it never multiplies out; compute the scaled relation as its own `assert` first.
   - `intros i _` silently discards a hypothesis (commonly `i <= k`) that a later
     `lia`/`apply` needs — use `intros i Hi` and reference `Hi` explicitly unless truly
     unused. Bit this project twice in one proof before being caught.
   - `unfold X at 1` (or any positional `unfold`) unfolds the OCCURRENCE at that position
     in the CURRENT goal — if an earlier tactic already changed how many times `X` appears
     or in what order, the position shifts and `at 1` silently unfolds the wrong instance.
     Prefer unfolding by name without a position when there's any doubt, or re-check the
     goal's literal shape right before the `unfold` rather than assuming it from three
     tactics back.
   - Bare `apply derivable_pt_lim_mult`/`_plus` sometimes can't decompose the goal's
     function into `f*g`/`f+g` (higher-order unification ambiguity) — and supplying
     explicit function arguments sometimes *also* breaks it, because the lemma's stated
     conclusion uses a `(f*g)%F`/`mult_fct` wrapper that doesn't unify against the goal's
     plain `Rmult`/`Rplus`-headed form. No single fix works every time; if one form fails,
     try the other before concluding the lemma is unusable, and prefer composing already-
     proven derivative lemmas (`derivable_pt_lim_comp` with a helper like `affine_deriv`)
     over rebuilding the same product/sum shape from primitives each time.
   - `rewrite <- (Rmult_1_r 1)` (or any rewrite targeting a bare literal like `1` or `0`
     to reshape a goal) is ambiguous when that literal appears elsewhere in the goal too —
     it can silently rewrite the wrong occurrence. State the target shape as an explicit
     `assert` instead of rewriting into it.
   - A `Lemma`/`Definition` inside a `Section` gets exactly the section variables it
     *transitively uses* prepended when the section closes — not the full section variable
     list. Calling it from another file needs the minimal actual dependency list, not a
     copy-paste of every `Variable`/`Hypothesis` in that section; check by attempting the
     call and reading which argument the type error lands on.
   - Naming a local variable the same as a type in scope (e.g. a real number called `R`)
     shadows the type itself and breaks every later type annotation in that region —
     distinctive tell: an error like "term X has type Y which should be Set/Prop/Type."
   - `Susc_deriv_le`-shaped lemmas: when a positional argument list to an imported theorem
     mismatches (wrong count/order after minimal-dependency generalization), switch to
     `apply LemmaName; assumption` / `apply LemmaName with (x:=...)` and let unification
     infer the rest from the goal, rather than guessing the exact positional order. Faster
     than guessing: append `Check LemmaName.` to the `resolve_deps.py`-flattened source and
     run it through native `coqc` (`eval $(opam env --switch=libertad-coq --set-switch)`,
     append `\n` before appending if the resolved file lacks a trailing newline, else the
     new command merges onto the last source line and gives a bogus syntax error) — prints
     the exact post-flatten signature, generalized over only the section variables the
     lemma actually transitively uses, in declaration order, dropping any that aren't.
   - `unfold a, b` (or any multi-name `unfold`) runs ONE PASS PER NAME, IN LIST ORDER — not
     iteratively. If unfolding `b` reveals a fresh occurrence of `a` (e.g. `dist2 := nsq
     (vsub _ _)`), `unfold nsq, dist2` leaves that new `nsq` un-expanded because `nsq`'s
     pass already ran; `nra`/`lra` then fails on it with "Cannot find witness" (two
     propositionally-equal terms treated as different opaque atoms). Fix: order so names
     that REVEAL others come first — `unfold dist2, nsq`.
   - `field; lra` on an identity like `2/L = 2*r` (`r := 1/L`) can fail with "Cannot find
     witness" when `L` sits behind a local `set`-bound abbreviation rather than a bare
     `Variable`, even with the positivity hypothesis in context. `unfold r, Rdiv; ring`
     sidesteps it: division is just multiplication by an opaque `/L` atom for `ring`, so no
     nonzero-ness side condition is ever needed for this identity shape.
   - Writing a query-point/threshold asterisk in prose inside a `.v` file's comment —
     `i*)`, `T*)`, any `<name>*` immediately followed by a closing paren — creates the
     literal substring `*)`, closing the Coq comment mid-header. Everything after becomes
     "code" and fails with `[Error] Syntax error: illegal begin of vernac`, with an error
     location that points at generic `ToplevelInput`, not the real offending line — useless
     for direct localization. Bisect the header against `check.sh` (half, then quarter,
     etc.) to isolate the line, since visual review of quote-balance alone won't catch it
     (this is a different bug from the quote-spanning-lines "comment-terminator-in-string"
     warning below — no quotes involved, just a bare `*` before `)`). Prevention: `grep -n
     '\*)' file.v | grep -v ' \*)$'` finds any `*)` not sitting cleanly at line-end, before
     trusting a `Qed.` you haven't run `check.sh` against. Fix: write `istar`/`Tstar` or
     similar in comments, never `i*`/`T*` immediately before `)`.
   - `assert (H : T) := term.` (supplying a term directly alongside an explicit type
     annotation) is NOT valid Coq syntax — it fails as a genuine parser error
     (`[ltac_use_default] expected after [tactic]`), not a tactic failure, so the usual
     "read the goal state" debugging instinct doesn't help. Use `pose proof (term) as H.`
     instead when you already have the proof term and just want to name it.
   - `rewrite H` (for `H : a = b`) only fires when `a` — the LEFT side of `H` — appears
     literally in the current goal. If the goal actually contains `b` (the fact is true
     but stated in the direction you don't currently need), the fix is `rewrite <- H`,
     not restating `H` differently. "Found no subterm matching" on an `H` that looks
     obviously relevant is often just this — check the rewrite direction before assuming
     the goal shape is wrong.
   - `let x := expr in ...` inside a `Lemma`/`Theorem` statement is not reliably unfolded
     by `simpl` alone, so later tactics written in terms of the underlying `expr` can fail
     to match anything (the goal still shows the opaque local name `x`). Writing the raw
     expression directly in the statement, with no `let`-binder, sidesteps the ambiguity
     entirely rather than debugging whether/when a given tactic unfolds the binder.
   - `nra` tampoco deriva el signo de un producto de **tres** factores a partir de los
     signos por separado (`eta>0`, `m<0`, `tanh>0` ⊬ `eta*m*tanh<0`). Es el mismo fallo
     que el de dos factores ya listado arriba, un escalón más: hay que encadenar dos
     `assert` —primero `eta*m<0`, después `eta*m*tanh<0`— y recién ahí `lra`. Aparece
     apenas se combinan un paso, un coeficiente con signo y una función acotada, que es
     la forma de casi todo criterio de estabilidad de este proyecto.
   - `Rdiv_neg_pos` **no existe** en este bundle. Para `p<0`, `s>0` ⟹ `p/s<0`:
     `unfold Rdiv; assert (0 < /s) by (apply Rinv_0_lt_compat; lra); nra`. Conviene
     probar el nombre antes de asumirlo: la familia `Rdiv_*` está mucho menos poblada que
     la `Rmult_*`.
   - **`derive_increasing_interv` exige derivada ESTRICTAMENTE positiva** (`0 < derive_pt`),
     así que no sirve para "g es no decreciente" cuando la derivada se anula en un extremo
     —el caso típico: `g(x)=x-tanh x` tiene `g'(0)=0`—. La ruta que sí funciona es
     `MVT_cor1`: da `g b - g a = g' c * (b-a)` con `a<c<b`, y con `g a = 0` y `g' >= 0`
     basta. Ambos nombres existen en este bundle; el error es elegir el primero.
   - **`Rabs_right` pide `r >= 0`**, y en una contracción con sobrepaso eso es *falso*:
     con `1 < eta*c/s < 2` el mapa cruza el punto fijo y `F(p)` cambia de signo, aunque
     `|F(p)| < |p|` siga valiendo. Usar `Rabs_def1` (`x < a -> -a < x -> Rabs x < a`), que
     no supone el signo. Coq rechaza el atajo, pero el síntoma es una condición lateral
     que no cierra, no un error de tipo — fácil de leer mal como problema de táctica.
6. **Register everything once it compiles, at ALL FIVE points — this project has
   independently rediscovered a missed registration as a gap twice**: `coq/_CoqProject`,
   `coq/README.md`, `coq/TEST_SUMMARY.md`, `sources/coq-verification-table.md` (new row or
   updated existing row — check whether the gap already has a row before adding a
   duplicate), and — only if the file is meant to ship in the browser bundle, not every
   new file needs this — `analysis/build_coq_web.py`'s `ALL_THEORIES` list. Update the
   paper's own honest-scope sentence to match precisely: not overclaiming (the whole
   theorem isn't closed just because a piece of it is) and not underclaiming (stale "not
   mechanized" language left after the gap actually closed). Update `TODOS.md` with what
   closed, what debugging lessons were new, and what's still open — future sessions read
   this before re-deriving the same fix.
7. **Run `tests/test_coq_table_drift.py`** after any table/registration edit — it catches
   `paper.md` §6.4 and `sources/coq-verification-table.md` disagreeing.
8. **Before a large or risky Coq push** (a generalization touching many files, a
   renumbering-adjacent change), consider a checkpoint commit *first*, not only after —
   this project has explicitly asked for that ordering ("commit first since this may be a
   major change") when a multi-file attempt was about to start. Still never commit without
   asking that turn (standing rule) — this is about WHEN to ask, not a standing
   authorization to commit unprompted. If the user asks to "save this session, don't lose
   any data," that means commit AND push together, and — if also asked — a short handoff
   `.md` a fresh session could read to continue without the original context.
