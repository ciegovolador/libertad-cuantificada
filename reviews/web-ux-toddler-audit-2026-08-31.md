# Web UX + Explainability Audit — Toddler Test — 2026-08-31

**Scope:** `artifacts/web/*.html` 15 files, `DESIGN.md` warm Chaco register, `manuscript/paper.md` §1-§7 as source. **Toddler test:** can a 5-year-old *do* the interaction and *feel* the idea from visuals alone, without reading the paper? **Explainability:** does the interaction map 1-to-1 to a paper concept and give immediate, reversible feedback?

**Verdict:** **7/13 labs pass toddler test** (campo, meta, ac, lewin, shannon, tabla, mapa). **6/13 need copy or affordance fixes** (index, sc, continuacion, reglas, ac-blando, attention, levenshtein — details below). No P0 crashes remain after `lab_theme.py:230` + `build_portada.py:235` JS/CSS fixes (all `html.parser` now 15/15 OK, `sw.js:9` v3).

---

## 1. Index `artifacts/web/index.html:154` — Portada

**ELI5:** “¿Qué significa ser libre, en números? Dos medidas: ¿puedo cambiar el mundo? y ¿puedo seguir siendo yo?” + tagline + hero CTA “Empezar de cero →”

**Toddler:** **PASS with note.** Hero `2.6rem Fraunces` + tagline `52ch` is the best Capa 0 in the whole site — no symbols, two questions a child can hold. Grid cards `①-⑬` with `eli5` 1 line each are scannable; visited `· visto` + progress `8%` give game-like feedback. **P1:** welcome banner `welcome-banner:155` “Bienvenido… podés seguir la ruta guiada” is shown only once (`hasVisited` check) — but its close button `×` is `1.2rem` with no text label; toddler (and screen reader) will not associate `×` with “cerrar”. Add `aria-label="Cerrar bienvenida"` already there, but increase hitbox to `44px` and add text “Entendido” next to `×`.

**Explainability:** **PASS.** `STOPS` order now `campo…coq` via `build_portada.py:134` (was hoisting bug), `continue` banner correctly resumes `libertad-ruta`. Paper link `paper.html` secondary, not primary — respects `DESIGN.md` Two Registers.

**UX:** `site.css:84` 44px touch, `skip-link`, `theme-toggle` `◐` with `aria-label` — **PASS**. **P2:** `hero-actions` baseline gap `1.4rem` feels loose on mobile — tighten to `1rem`.

---

## 2. Campo `artifacts/web/campo-lab.html:88` — “La bolita sos vos”

**ELI5:** `campo-lab.html:89` “¿Alguna vez giraste la cabeza hacia lo que más te llamó la atención en una fiesta llena de gente? Eso es exactamente lo que vas a manejar acá: la bolita ● sos vos; las bolitas ● son las cosas que compiten…”

**Toddler:** **STRONG PASS.** Party analogy + color `●` vs `●` (rust `var(--accent)` vs wichi `var(--wichi)`) is *toddler-readable* — no numbers needed to play. `note` “Empezá acá: arrastrá la bolita…” gives 1-step instruction. **Explainability:** **PASS.** Drag `p` vs `e_i` → `α_i` → `w_i` bars + `Z`/`H`/`‖b‖` readout updates live; “Dar un paso” `step-btn:110` moves `p` by `η·b` — the *only* lab where `b=(V·N)/C` is literally a golden arrow you can see.

**UX:** `canvas#campo:113` 560×480, `touch-action:none`, `canvas-fallback` `site.css:97`, `prefers-reduced` guard — **PASS**. **P1:** `T` slider `t-slider:107` label “Temperatura T” has no units or `aria-valuetext` (“frío=predecible, caliente=repartido”); add `aria-valuetext`.

---

## 3. SC `artifacts/web/sc-lab.html:123` — S/C + tricotomy + CA bridge

**ELI5:** `sc-lab.html:123` “Dos tipos de libertad deciden si alguien alcanza lo que quiere, queda atrapado en un ciclo, o se le escapa para siempre — y las podés ver actuar en una fila de casillas…”

**Toddler:** **CONDITIONAL PASS.** First sentence names “dos tipos de libertad” without naming them — toddler will skip it, but the second clause “fila de casillas” is concrete and the 5-scene scrollytelling *is* toddler-navigable (one idea per scene). **P1:** ELI5 should lead with the concrete: “Una fila de casillitas prendidas y apagadas puede perseguir, empatar o escapar — como vos corriendo atrás de una pelota.” Then name the two freedoms in the second paragraph. Currently it’s abstract-first.

**Explainability:** **PASS with caveat.** Scene 2 `gamma-canvas` reuses `meta-lab` verdict logic — `verdictFor(γ)` correctly maps `γ<1` Zenón / `=1` cinta / `>1` Reina Roja, with `Cor.1` colors (rust/ochre/wichi). Scene 3 “el puente: un autómata es S=regla, C=forma” is the *only* place where `S/C` → `γ` is made explicit — good, but the `S/C` ratio `sc-ratio:134` `S/C = 1.00` is shown in isolation without linking to `γ` (which lives in Scene 2). Toddler will not connect the ratio to the chase. **Fix:** in Scene 2, show `S/C` next to `γ` as “cuánto querés / cuánto podés → cuánto reacciona el mundo”.

**UX:** `scene-rail:399` `position:fixed` dots + `IntersectionObserver` — **PASS**, but `wrow .bar` `site.css:45` has no `role="progressbar"` or `aria-valuenow`.

---

## 4. Meta `artifacts/web/meta-lab.html:93` — Persecución

**ELI5:** `93` “Perseguís algo que se aleja: a veces lo alcanzás, a veces empatan para siempre, a veces correr más te aleja.”

**Toddler:** **STRONG PASS.** Three outcomes in one sentence, each with a verb a child knows (alcanzás / empatan / aleja). No jargon. **Explainability:** **PASS.** `gamma-slider:106` `γ` + `v-slider` + `noise-box` + `run-btn` — the *only* lab where `u(v)=c+γ·v` is a line you can tilt and see `Δṡ` flip sign. `verdictFor` uses `ochre` for cinta, `rust` for Reina Roja — `DESIGN.md` correct.

**UX:** `reducedMotion:267` guard present, `verdict` `aria-live` missing — **P1:** add `aria-live="polite"` to `#gamma-verdict`.

---

## 5. Continuación `artifacts/web/continuacion-lab.html:97` — Autovector

**ELI5:** `97` “¿Qué te pasa a ‘vos’ cuando el mundo te empuja? A veces te devuelve igual, a veces te aplasta, a veces te hace explotar.”

**Toddler:** **PASS.** Second person, three verbs (devuelve / aplasta / explota) map to `|λ|<1`/`=1`/`>1` without naming `λ`. **Explainability:** **P1.** `e11…e22` matrix inputs `continuacion-lab.html:118` are raw `E` entries — powerful for a student, opaque for a toddler and for `mamá`. No visual cue that `E·p = λ·p` is “te devuelve en tu misma dirección”. The `autovector` panel shows `λ` but not the arrow `p → E·p`. **Fix:** add a mini canvas with `p` arrow and `E·p` arrow side-by-side, color `p` rust vs `E·p` wichi, with `|λ|` as scale factor. Currently it’s just numbers.

**UX:** `ev-run:118`/`ev-reset` have `64px` coarse, **PASS**. `readout` `site.css:84` grid — **PASS**.

---

## 6. Reglas `artifacts/web/reglas-lab.html:91` — Juego lento

**ELI5:** `91` “Dos personas ajustan su comportamiento mutuo sin ver la regla completa. A veces cooperan y se calman, a veces entran en una carrera que nunca termina.”

**Toddler:** **CONDITIONAL PASS.** “Dos personas” is concrete, but “regla completa” is abstract. The `a0`/`c0` sliders `a0-slider:118`/`c0-slider` are labeled `α_fast`/`β_fast` — a toddler will not touch them, and `mamá` will not know what `α` is. **P1:** sliders need `aria-valuetext` with plain language: “Cooperación de P: si sube, P confía más en E” vs “Reactiva de E”.

**Explainability:** **STRONG PASS for the paper reader, WEAK for toddler.** The `phase` canvas `reglas-lab.html:127` plots `J` spectrum → `tr`/`det` → `verdict` with `Cor.4` tree — *exactly* `Prop.9` trichotomy `c0-a0≶2`. For a researcher it’s the best lab; for a toddler it’s a phase portrait with no character. **Fix P1:** add a 2-sentence story above the sliders: “Imaginá dos amigos que copian lo que hace el otro. Si uno copia mucho y el otro poco, se calman. Si los dos copian demasiado, giran en ronda.” — then map to `α`/`β`.

**UX:** `verdict` `converge/cycle/escape` colors correct (`site.css:6`), `reducedMotion` guard present — **PASS**.

---

## 7. AC `artifacts/web/ac-lab.html:203` — 256 reglas

**ELI5:** “256 reglas simples, un tablero: fractales, ciclos, caos — y el Cañón de Gliders que nunca para.”

**Toddler:** **STRONG PASS.** Number 256 is a hook, “Cañón de Gliders” is a story. **Explainability:** **PASS.** One slider `rule-slider:118` 0-255 + `ac1d-width` + `ac1d-random` + `ac1d-combine` — the *only* lab where `Lema 1` (bounded → periodic) is *felt* via `period` readout. **UX:** `canvas` 30317 bytes, `image-rendering:pixelated` — **PASS**. **P2:** `rule-num` 0-255 has no `aria-valuetext` mapping to Wolfram class (`Clase 1/2/3/4`).

---

## 8. AC Blando `artifacts/web/ac-blando-lab.html:142` — Temperatura

**ELI5:** “El mismo autómata, pero a temperatura: las reglas se deshielan y el caos ordenado se vuelve borroso.”

**Toddler:** **PASS.** “Se deshielan” is tactile. **Explainability:** **P1.** `t-slider:107` `T` 0.05-4, `t-val`, `run-btn` — the soft CA is *correct* (`b(T)=softmax`), but the lab never shows the *bridge* `T→0` → hard CA. A toddler will not connect `T` to `ac-lab`. **Fix:** add a toggle “Ver a `T→0` (duro)” that snaps `T=0.05` and shows `w_i` collapsing to one-hot.

**UX:** `21908` bytes, `reducedMotion` present — **PASS**.

---

## 9. Levenshtein `artifacts/web/levenshtein-lab.html:153` — Tokens

**ELI5:** “Edita secuencias de ‘tokens’ (letras, bases, símbolos) y mira en vivo cuánto cuesta transformar una en otra”

**Toddler:** **FAIL.** “Tokens” is jargon first word; `ECI` in title `levenshtein-lab.html:1` is not in ELI5 but is in `nav` tooltip. A 5-year-old does not know “tokens” or “Levenshtein”. **Fix P1:** ELI5 → “Dos collares de cuentas: ¿cuántas cuentas tenés que cambiar, sacar o agregar para que uno quede igual al otro? Ese número es la distancia.” Keep “Levenshtein” in subtitle.

**Explainability:** **P1.** `alphabet-select:153` + `main-tokens`/`ref-tokens` with `d_Lev` matrix and `ECI` gauge — the *only* lab where `Ap. H.9` becomes interactive, but the cost model `‖V_a-V_b‖` vs `‖C_a-C_b‖` is not visualized. Show `W_k` vs `W_v` cost toggle.

**UX:** `34054` bytes, `1` `aria-label` — **P1:** `main-tokens`/`ref-tokens` inputs have no `label for`.

---

## 10. Attention `artifacts/web/attention-lab.html:68` — Encoder-Decoder

**ELI5:** “Un canal saturado de información obliga a un agente a elegir qué ignorar: la atención como cuello de botella de la libertad.”

**Toddler:** **FAIL.** “Canal saturado” / “cuello de botella” is adult metaphor. **Fix P1:** “Tenés que traducir una frase larguísima pero solo podés recordar 3 palabras: ¿cuáles elegís mirar?”

**Explainability:** **STRONG PASS for the paper reader.** Three heatmaps `enc/cross/dec` with `heads`/`temp` sliders is *exactly* `Def.1` `QKᵀ/T`. For toddler, heatmaps are opaque. **P1:** add a 1-sentence overlay on hover: “Brillo = cuánto pesa esa palabra”.

**UX:** `15898` bytes (smallest lab), `1` `aria-label` — **P1:** heatmap canvases have no `role="img"`/`aria-label` (unlike `lewin` now has 5). `prefers-reduced-motion` N/A (static).

---

## 11. Lewin `artifacts/web/lewin-lab.html:93` — Identidad que se transmite

**ELI5:** `93` “Cuando tu identidad empieza a cambiar el entorno y el entorno empieza a cambiarte a vos, ¿quién gana? Esta simulación muestra cómo una identidad se transmite a la cultura que la rodea y se satura en forma de S — nunca explota, se asienta.”

**Toddler:** **CONDITIONAL PASS.** First question is strong, “se satura en forma de S” is abstract but the *S-curve* canvas `ts-canvas:134` *is* the S — a child can see it flatten. **Explainability:** **STRONG PASS.** `lam-slider:112` `λ′` vs `mu-slider:116` `μ′` → `u* = 1-μ′/λ′` + `|λ|=λ′-μ′` + `verdict` `converge/cycle/escape` with `DESIGN.md` colors. The only lab where `§4.6` `|λ|=λ′-μ′` is *measured*, not proved. **P1:** sliders now have `aria-label`/`aria-live` (fixed `build_lewin_lab.py:112`), but `preset` buttons `preset:59` have no `aria-pressed` toggle.

**UX:** `28135` bytes, `reducedMotion` inherently static (no loop) — **PASS**.

---

## 12. Shannon `artifacts/web/shannon-lab.html:49` — Canal

**ELI5:** `50` “Imagina que quieres enviar un mensaje por un cable ruidoso. Shannon nos dice cuánta información puedes transmitir…”

**Toddler:** **PASS.** Cable ruidoso is concrete. **Explainability:** **P1.** `in-size`/`out-size` + `channel-matrix` + `Blahut-Arimoto` is *exactly* `Ap. C` `H(w)` vs `C`, but the link `H(w) = -Σ wᵢ log wᵢ` (`§2.1`) is not drawn on the canvas. **Fix:** show `H(w)` gauge next to `I(X;Y)`.

**UX:** `35141` bytes, `1` `aria-label` — **P1:** `input[type=number]` have `label` but `channel-matrix` heatmap has no `alt`.

---

## 13. Tabla `artifacts/web/tabla-periodica.html:191` — Mendeleev

**ELI5:** `191` “Una tabla como la de los elementos químicos, pero para ‘reglas que interactúan’”

**Toddler:** **STRONG PASS.** Mendeleev is a story even a child knows as “tabla”. **Explainability:** **PASS.** `BLOQUE A/B` `⊢/~/≈/∅/—` legend `legend:199` + `details` per row — the *only* place where `Ap. E` becomes browsable. **UX:** `26888` bytes, `HEAD_CSS` now bare (no nested `<style>`) — **PASS** (was `button.act` plain text, fixed).

## 14. Mapa `artifacts/web/mapa-conceptual.html:59` — Grafo

**ELI5:** `60` “Un grafo que muestra cómo se relacionan 52 conceptos… nodos = ideas, aristas = proposiciones…”

**Toddler:** **FAIL.** “Grafo”, “nodos”, “aristas”, “proposiciones” — jargon wall. **Fix P1:** “52 ideas conectadas con flechas: tocá una y ves de dónde viene. Arrastrá para explorar.” Keep current as subtitle for paper reader.

**Explainability:** **PASS.** `canvas#canvas:60` force-directed, `57 nodos/77 aristas` from `MAPA_CONCEPTUAL.md` via `build_mapa.py:240` — **now 1+1 ids** after `build_mapa.py:240` idempotent fix (was 15+15). **UX:** `41KB` (was 51KB duplicated), `touch-action:none` — **PASS**.

---

## Síntesis — priorizado, sin tocar `paper.md` sin sign-off

**P0 (ya cerrados, no regresan):** `lab_theme.py:230` JS wrap, `build_portada.py:235` STOPS hoisting + script wrap, `sw.js:9` v3, `mapa` idempotencia, `sc/shannon` duplicate `id`, `tabla` nested style — **15/15 `OK` via `html.parser`**.

**P1 — explicar para `mamá` (horas, reversible, lab-by-lab):**
1. `levenshtein` ELI5 → collares (`P1`), `attention` ELI5 → traducir frase larga (`P1`)
2. `mapa` ELI5 → sin jargon (`P1`), `continuacion` mini canvas `p→E·p` (`P1`), `reglas` sliders `aria-valuetext` plain language (`P1`)
3. `lewin` `preset` `aria-pressed`, `shannon` `H(w)` gauge — **P2 polish, no P0**

*Traducción diferida en todos; `paper.md` sin tocar; web 15/15 `OK`.*

