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
1a. **Read the whole target `.v` file, not just its scope header, before writing a lemma
   into its subject area.** This project came within one `check.sh` run of re-deriving
   `tanh_scaled_lipschitz` and `bsep_lipschitz` from scratch — both already sitting at the
   bottom of `CoupledSmallGain.v`, below the `End Section`, in a witness block the scope
   header never mentions. What caught it was `[Error] <name> already exists`, which only
   fires if the name collides exactly; a differently-named duplicate would have shipped.
   Cheap check before writing: `grep -nE "^(Definition|Theorem|Lemma)" <file>.v` on every
   file you are about to build on, and on the obvious neighbours.
1b. **A "declared gap" is sometimes half-closed already — say which half you closed.**
   `CoupledSmallGain.v` declared the small-gain region's non-vacuity open;
   `ValueChannelCriterion.v` had since *characterized* when it is non-empty, leaving only
   the *witness* missing. Claiming the whole gap would have been an overclaim of exactly
   the kind STYLE_GUIDE §XVII names. Check the neighbouring rows in
   `sources/coq-verification-table.md` for what has already landed against the same gap.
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
   - `derive_increasing_interv` pide la derivabilidad **global** (`derivable f`, no
     `derivable_pt` en un punto) y positividad **estricta** en el intervalo ABIERTO. Dos
     consecuencias prácticas: (i) hay que envolver el lema puntual del proyecto en un
     `Lemma f_derivable_fn : derivable f. Proof. intro x. exists (<derivada>). apply
     f_derivable. Qed.`, y recuperar el valor con `derive_pt_eq_0`; (ii) el lema es sobre
     un `[a,b]` fijo, así que para monotonía en TODO $\mathbb{R}$ se instancia con
     `a := x - 1`, `b := y + 1` y se descargan las inclusiones con `lra`. Si la derivada se
     anula aunque sea en un punto (caso típico: $g'=\tanh^2$ en 0), el lema **no** aplica
     y hay que ir por `MVT_cor1` — ese fue exactamente el reparto entre
     `TanhBoundGlobalContraction.v` (MVT) y `UniformDecreaseRate.v` (derive_increasing).
   - Para pasar de monotonía **estricta** (`x < y -> f x < f y`) a la no estricta
     (`x <= y -> f x <= f y`), que es la forma que casi siempre pide el goal, no hay lema
     directo cómodo: `destruct (Rle_lt_or_eq_dec _ _ H) as [Hlt | Heq]` y se resuelven las
     dos ramas por separado (`left; apply mono` / `right; rewrite Heq; reflexivity`).
   - `Rabs_eq_0` **no existe** en este bundle (misma familia escasa que `Rdiv_*`). Para
     `Rabs x <= 0 -> x = 0`, no hay lema directo: se prueba a mano con
     `destruct (Req_dec x 0)` y `Rabs_pos_lt` en la rama negativa. Conviene tenerlo como
     helper de nivel superior una sola vez y reusarlo, en vez de repetir el destruct.
   - Al portar un scratch a su archivo definitivo con `body.split("\n",1)[1]` para pegarle
     una cabecera, se descarta la PRIMERA LÍNEA — que en un scratch sin cabecera es el
     `Require Import`. El síntoma es desconcertante (`[Error] Scope R_scope is not
     declared.`) y no apunta al import que falta. Verificar que el `Require` sobrevivió
     antes de suponer un problema de scopes.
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
   - **Los fallos de CARGA del motor jsCoq son intermitentes, y mienten sobre su causa.**
     Tres firmas vistas el mismo día sobre archivos que verifican limpio al re-correr:
     `Cannot load Coq.Program.Basics: no physical path bound to Coq.Program`, `Cannot find
     library Coq.Reals.SplitRmult in loadpath`, y `Anomaly "... DynLinkFailed(".../
     ring_plugin.cma")"`. Ninguno es un problema de dependencias, de tácticas ni de orden de
     `Require` — esa fue la primera hipótesis, se «confirmó» con un experimento que pasó por
     casualidad, y era falsa. **Antes de diagnosticar, re-correr `check.sh` una segunda vez.**
     Sólo si el error persiste vale la pena mirar la cadena de `Require`. Corolario para el
     suite: `tests/test_coq_check.py` reintenta ante estas firmas y sólo ante ellas.
   - `apply <iff> in H` puede elegir la **dirección equivocada**. Con
     `L : forall x, f x = 0 <-> x = 0` y `H : f (p/s) = 0`, `apply L in H` unificó contra el
     lado *derecho* (`?x = 0` con `?x := f (p/s)`) y dejó `f (f (p/s)) = 0`. El síntoma es un
     «Found no subterm matching» que menciona un término **que uno nunca escribió** — señal
     inequívoca de esto, no de un goal mal formado. Fijar la dirección a mano:
     `apply (proj1 (L arg))`.
   - `apply L; assumption` falla con **«Unable to find an instance for the variable X»**
     cuando `L` tiene una variable que aparece sólo en sus HIPÓTESIS y no en su conclusión
     (caso real: el índice `j` de la región perturbada en `value_gain_local_abs` — la
     conclusión habla del valor de `b`, no de cuál región se movió). La unificación no puede
     inventarla desde el goal. Instanciarla a mano: `apply (L a b c d j); assumption`. Es un
     error distinto del de aridad ya listado: acá el orden de argumentos es correcto, lo que
     falta es un argumento que el goal no determina.
   - `nra` de este bundle **no** deduce solo que un cuadrado es no negativo:
     `0 <= (a-d)*(a-d)` falla con «Cannot find witness». Darle el signo a mano en un lema
aparte —`destruct (Rle_lt_dec 0 (a-d)) as [Hp|Hn]; nra`— y después usar `lra`. Misma
      familia que las otras entradas de `nra` de esta lista: el motor no factoriza ni
      reconoce formas, hay que entregarle el hecho.
    - `inv_from_product` (r*y=1, r<>0 => /r=y) concluye en la forma `/r = y`; si el goal
      es `y = /r` (p. ej. `exp(-a) = /exp(a)` vía `exp(0)=1`), `apply` falla con
      «Unable to unify» — `symmetry` primero, no un lemma distinto. (2026-09-23,
      `ExpMinusHalfInv` en la instancia Regla 30.)
    - `unfold Rplus` es un error de OPACIDAD en `Coq.Reals` (`Rplus` no es unfoldable);
      para positividad de una suma lineal usá `lra`/`nra`, no `unfold`. (2026-09-23.)
    - `field` tras una doble `rewrite` de los dos lados a una forma común deja las
      condiciones de no-nulado del denominador como submetas: cerrarlas con
      `repeat split; nra` exige tener el signo del denominador COMPLETO como hipótesis
      previa (`0 < den1 + den2`), separado en sus dos mitades — `nra` solo no deriva
      `0 < x^3 + 3x + 3/x + 1/x^3` desde positividades parciales. (2026-09-23.)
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
6a. **El chequeo de `*)` en comentarios tiene un hueco conocido.** `grep -n '\*)' f.v |
   grep -v ' \*)$'` NO alcanza: una línea con un `*)` temprano que además termina en ` *)`
   queda filtrada, y este proyecto cayó exactamente en eso escribiendo `F(x*)` dentro de un
   comentario. Usar `awk '{n=gsub(/\*\)/,"*)"); if(n>1) print NR": "$0}' f.v`, que marca
   cualquier línea con más de un `*)`. El síntoma sigue siendo el inútil `[Error] Syntax
   error: illegal begin of vernac` apuntando a `ToplevelInput`.

6b. **Cuidado con los backticks al registrar desde bash.** Varias de estas
   registraciones se hacen con un heredoc de Python dentro de `bash`. Si el heredoc va
   SIN comillas (`<<PYEOF`, necesario cuando hay que interpolar `$T`/`$L` del shell),
   bash ejecuta como comando todo lo que esté entre backticks — y los nombres de lemas
   en Markdown van entre backticks. El resultado es una fila con los nombres
   **silenciosamente borrados** y un `command not found` que es fácil pasar por alto
   entre la salida. Dos salidas: escapar cada backtick (`\``) o —mejor— calcular los
   números en Python y usar heredoc citado (`<<'PYEOF'`). Verificar siempre con un
   `grep -c '<nombre_de_lema>'` sobre el archivo escrito.

6c. **Detectar prosa corrompida por expansión de variables de shell.** El modo de fallo 6b
   (heredoc sin comillas) no sólo borra backticks: **expande `$K`, `$c_V`, `$T`, `$D_Eb`
   como variables de shell**, y en `sources/coq-verification-table.md` dejó `$K/T^2$`
   como `(/T^2$`, `$c_V$` como un `$` suelto y `$T\to\infty$` como `103<TAB>o\infty$` — un
   número de línea incrustado en la prosa, sin que nada fallara. El detector que funciona
   es buscar **TABs** en los `.md` de prosa: `grep -rlP "\t" sources/*.md coq/*.md`. El
   chequeo de paridad de `$` por línea **no** sirve: las filas largas de la tabla envuelven
   y dan paridad impar legítima. Reconstruir desde la fila gemela de `coq/TEST_SUMMARY.md`,
   que suele estar intacta, y escribir siempre con heredoc **citado** (`<<'PYEOF'`).
6d. **Marcar toda identificación IMPORTADA de la que dependa una conclusión — y cerrarla
   antes de que se propague.** Caso real del 2026-09-04: un resultado matricial (contención
   ⟹ antisimetría ≠ 0) se leyó como «la contención fuerza el régimen Reina Roja», apoyándose
   en la identificación *antisimétrica = rotación* que el proyecto usa como vocabulario. Se
   persistió **marcada** como importada/no verificada, con un «no citar hasta cerrar». Al
   cerrarla al día siguiente resultó **falsa** a signo común: en 2×2 la identificación es el
   **discriminante**, hace falta $\alpha^2>s^2+((a-d)/2)^2$, y el reparto de la contención
   tiene $bc>0$, o sea nunca rota. La marca evitó que la afirmación llegara al paper. Regla:
   si una conclusión depende de una identificación que **no** verificaste en la misma pasada,
   márcala en el archivo, en la tabla y en la nota persistida — y ciérrala pronto, porque la
   experiencia de este proyecto es que a veces la identificación no aguanta.
6e. **Dos símbolos con el mismo rol narrativo pero distinto referente formal.** Caso real
   del 2026-09-04, atrapado justo antes de escribirse: un criterio sobre las entradas fuera
   de diagonal `b,c` de un Jacobiano parecía confirmado por el testigo RR2 de
   `RedQueenIndependence.v` (`a0=-11/10`, `c0=9/10`, signos opuestos). Pero `a0,c0` ahí son
   **parámetros del modelo LQ**, no entradas del Jacobiano — mismo papel en la prosa («los
   dos parámetros cruzados»), referente formal distinto. Verificado a mano, `RR2_LQ` **admite**
   `a0*c0>0` (`a0=1/10`, `c0=21/10`), o sea la lectura habría sido falsa. Antes de usar un
   testigo ajeno como confirmación, comprobar que sus símbolos son **el mismo objeto** que los
   tuyos, y buscar un contraejemplo dentro de su propia definición. El puente honesto suele
   estar un nivel más arriba (acá: la identidad de anillo entre `(a-d)^2+4bc` y `tr^2-4det`).
6f. **Si la pregunta es de SIGNO, no toques derivadas: usá secantes.** Dos veces el mismo día
   (2026-09-04) una pregunta sobre signos del Jacobiano se contesto entera con diferencias
   finitas. Primero con una instancia **afin** (entradas exactas, todo cierra con `ring`), y
   despues sin ni siquiera afinidad: con `f`, `g` solo **estrictamente monotonas**, el
   producto de las dos secantes cruzadas ya es negativo — que es el criterio completo. Cero
   `derivable_pt_lim`, cero de la familia de errores que esa maquinaria arrastra en este
   bundle. Regla: preguntar primero si el enunciado se puede escribir con **diferencias**; el
   paso a derivadas suele ser innecesario, y cuando es necesario conviene saber que se esta
   pagando por algo (y que en el limite el signo estricto puede degenerar a `>=`).
6g. **Si un resultado compara MAGNITUDES de cosas distintas, preguntar SIEMPRE «¿con qué vara
   se miden?».** Caso real del 2026-09-04, encontrado por revision adversarial despues de que
   el resultado ya estuviera persistido como impacto sobre el nucleo: la asimetria de
   contencion (factor R entre las dos ganancias cruzadas) resulto ser un artefacto de medir el
   desplazamiento en norma del **maximo**; en L1 (desplazamiento total) las dos ganancias
   **coinciden** y la asimetria desaparece entera. Los teoremas seguian siendo ciertos —eran
   sobre cantidades abstractas— pero la LECTURA era relativa a una eleccion de norma que nunca
   se habia declarado. Antes de persistir «X tiene R veces mas que Y», escribir explicitamente
   la norma, y probar el resultado en al menos una norma alternativa para ver si sobrevive.
6h. **`classic` NO esta disponible en este bundle.** Para pasar de «no vale para todos» a
   «existe un contraejemplo» sobre los reales, usar la **decidibilidad** (`Rlt_dec`) y hacer
   **busqueda acotada** por induccion sobre el indice: sale constructivo, no pide axiomas y es
   igual de corto. Patron: un lema `(exists k, k<=n /\ P k) \/ (forall k, k<=n -> ~P k)` por
   induccion, y despues destructurarlo.
6i. **Inventario de «pesos»: este proyecto tiene VARIAS familias de coeficientes con el mismo
   papel narrativo y distinto referente formal, y confundirlas ya costo tres veces en un dia.**
   Al 2026-09-04 hay al menos: (a) pesos de ATENCION w_i (softmax, **suman 1** — esa
   normalizacion es lo que da los argumentos de suma cero); (b) coeficientes de TRANSPORTE
   m_i/s (**sin** normalizar, salen de la fila de M); (c) parametros del modelo LQ a0,c0 (no son
   entradas de Jacobiano); (d) las R **regiones** del entorno frente a las n=2 **coordenadas**
   de claves-cubo. Antes de componer dos resultados, comprobar que sus pesos son la MISMA
   familia; si no lo son, decirlo y NO componer.
6j. **`rewrite` de un lema cuya conclusion tiene un LAMBDA bajo `sum_f_R0` falla o dispara en
   el lugar equivocado — y el sintoma aparece DESPLAZADO.** Caso real del 2026-09-04: el error
   reportado fue «Tactic failure: not a valid ring equation» en un `ring` **posterior**, tres
   lemas mas abajo del `rewrite` que en realidad fallaba; bisecar el archivo fue la unica forma
   de localizarlo. La ruta que si funciona, y conviene usar desde el principio con sumas:
   `pose proof (lema instanciado) as H` + `cbv beta in H` (para normalizar la aplicacion del
   lambda) + `lra`, tratando cada `sum_f_R0` como un ATOMO. `lra` cierra cualquier reordenamiento
   lineal de sumas sin tocar su interior, que es justo lo que hace falta al descomponer formas
   cuadraticas en bloques.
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
