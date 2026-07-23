---
title: "Three New Labs Design Doc"
date: "2026-07-19"
branch: main
status: DRAFT
---

# Design Doc: Three New Interactive Labs

Generated via `/office-hours` builder mode.

## Context

The libertad project has 7 existing interactive labs (`artifacts/web/*-lab.html`). Three new labs are spec'd in TODOS.md (lines 137-165) but not built. This doc captures the design intent before implementation.

## Lab 1: Levenshtein + Economic Complexity Lab ("from a token perspective")

### Source Reference
TODOS.md lines 137-143: "a lab where the reader edits a sequence of 'tokens' and sees live Levenshtein distance to a comparison sequence, plus an economic-complexity-style diversity×ubiquity score if multiple 'capability' sequences are shown side by side (product-space intuition, J.8)."

### Core Concept
An interactive 1D sequence editor where users:
- Edit a token sequence (click to change tokens, insert/delete)
- See live Levenshtein distance to a reference sequence
- When multiple sequences shown: compute ECI-like diversity × ubiquity scores per token type
- Grounded in Apéndice J.8 (economic complexity as empirical grounding for C/sustrato) and J.9 (Levenshtein as candidate for bisimulation metric / reachability)

### Key Questions to Resolve
**What counts as a "token"?**
- Option A: Literal AC cell states (0/1 for elementary CA, more states for general CA)
- Option B: Abstract capability/skill tokens (e.g., "can loop", "can propagate", "can compute AND")
- Option C: Both — toggle between concrete states and abstract capabilities

**Recommendation**: Option C. The paper's J.8/J.9 framing explicitly maps "V·N = available/missing tokens" — so showing both levels makes the theory concrete.

### Interaction Flow
1. **Preset sequences**: Load examples from paper (CA rules 90, 110, 128, 150; attention heads; random)
2. **Edit mode**: Click token → cycle through alphabet; drag to insert/delete
3. **Reference sequence**: Second row, editable or fixed presets
4. **Live readout**: Levenshtein distance + edit script visualization
5. **Multi-sequence view** (toggle): 3-5 sequences side by side → ECI-style diversity/ubiquity per token type
6. **Export**: Copy JSON of sequences + metrics for paper verification

### Technical Spec
- **Builder**: `analysis/build_levenshtein_lab.py` (new)
- **Alphabet**: Configurable per preset (binary, ternary, 4-symbol, attention vocab)
- **Levenshtein**: Standard DP algorithm, O(nm) — fine for sequences ≤200 tokens
- **ECI computation**: Hidalgo-Hausmann method (reflections on RCA matrix) — implement simplified version
- **Integration**: Add to `nav_map.py` RAIL_STOPS, `has_rail: True`
- **Design**: Follows DESIGN.md — Fraunces/DM Sans, 3-accent system, `.eli5` callout

### Epistemic Status
**Propuesta, no desarrollada** — matches J.8/J.9 status in paper. Lab caption must include disclaimer: "Esta visualización ilustra la propuesta J.8/J.9; la métrica de Levenshtein como bisimulación a T>0 y el ECI como grounding empírico de C son conjeturas abiertas (ver Apéndice J)."

---

## Lab 2: Attention/Transformer Lab (Encoder-Decoder)

### Source Reference
TODOS.md lines 145-153: "Paper already has the exact formalism needed — Definición 1 (Q/K/V, softmax attention) and Observación 1 ('la conducta es atención') are already worked out in `campo-lab.html`. This new lab would go further: show an actual encoder-decoder pair (two attention blocks) rather than campo-lab's single self-attention step, visualizing query/key/value flow between an 'encoder' sequence and a 'decoder' sequence."

### Core Concept
Two-panel visualization:
- **Left (Encoder)**: Input token sequence → self-attention → encoder representations
- **Right (Decoder)**: Target token sequence → masked self-attention → cross-attention to encoder → decoder representations
- **Flow visualization**: Animated Q/K/V vectors, attention weight heatmaps, value aggregation

### Key Questions to Resolve
**Placement in nav rail?**
- Option A: New rail stop after `campo-lab` (extends rail to 7 dots)
- Option B: Deep-dive linked FROM `campo-lab` (not a rail stop; modal or linked page)

**Recommendation**: Option B. TODOS.md explicitly asks this question. The encoder-decoder is a natural deepening of campo-lab's self-attention demo. Keep rail at 6 stops (or 9 once mapa/tabla get rails), link prominently from campo-lab's "Observación 1" section.

**Level of abstraction?**
- Option A: Full transformer (embeddings, positional encoding, layer norm, FFN, residual)
- Option B: Attention blocks only (Q/K/V projections, softmax, output) — matches paper's Definición 1
- Option C: Minimal — just the cross-attention mechanism (the novel part vs campo-lab)

**Recommendation**: Option B. The paper's formalism stops at Definición 1 (scaled dot-product attention). Adding full transformer machinery goes beyond what the paper defines. Show encoder self-attn → cross-attn → decoder self-attn as three distinct attention operations.

### Interaction Flow
1. **Input sequences**: Editable token sequences (encoder input, decoder target)
2. **Step-through**: Button to advance through encoder layers → decoder layers
3. **Attention heatmaps**: Click any query position → highlight attended keys + values
4. **Weight inspection**: Toggle to see Q/K/V projection matrices (toy size, e.g., d=8, h=2)
5. **Paper links**: Chips linking to Definición 1, Observación 1, §4.5 softmax discussion
6. **Export**: Attention weights as CSV for analysis

### Technical Spec
- **Builder**: `analysis/build_attention_lab.py` (new)
- **Model**: Toy encoder-decoder (2 encoder layers, 2 decoder layers, d_model=32, h=4)
- **Viz**: Canvas or SVG for heatmaps; D3.js-style but vanilla (following existing lab patterns)
- **Integration**: Link from `campo-lab.html` (add "▶ profundizar: encoder-decoder" chip), NOT a new rail stop
- **Design**: Follows DESIGN.md; reuse `lab_theme.py` components

### Epistemic Status
**Demostrado en el paper** — Definición 1 and Observación 1 are established. This lab visualizes existing formalism. Caption: "Visualización interactiva de la identidad de atención (Definición 1, Observación 1). El paper no resuelve la instancia softmax del juego lento (§4.5.10, Problema 5.1a) — este lab muestra la arquitectura, no su dinámica de reglas."

---

## Lab 3: Shannon Information Theory Lab

### Source Reference
TODOS.md lines 155-161: "Need to find out WHICH cited paper the user means — check `manuscript/paper.md`'s references for Shannon-adjacent citations (Jaynes 1957 'Information theory and statistical mechanics' is already in the reference list, #34/similar). §2.1's entropy H(w) (already surfaced in campo-lab's readout, 'Atención repartida (H)') is the existing formal hook — clarify whether this new lab should visualize H(w) more deeply (channel capacity, source coding) or something else entirely."

### Core Concept
Interactive exploration of:
- **Entropy H(w)** — already in campo-lab as "Atención repartida"
- **Channel capacity** — max mutual information over input distributions
- **Source coding** — Huffman/arithmetic coding visualization
- **Rate-distortion** — if relevant to paper's framework

### Key Questions to Resolve
**Which paper / which concept?**
- Option A: Jaynes 1957 (MaxEnt, statistical mechanics) — already cited in paper
- Option B: Shannon 1948 (channel capacity, source coding) — foundational but may not be explicitly cited
- Option C: Paper's own H(w) from §2.1 (attention entropy) — deepest integration

**Recommendation**: Need user clarification. But Option C has strongest paper integration. The lab could extend campo-lab's H(w) readout into a full information-theory playground: vary temperature T → see H(w) change; visualize channel with attention as encoder; compute rate-distortion for "compressing" attention patterns.

**Scope**:
- Option A: Full Shannon toolkit (entropy, mutual info, channel capacity, source coding, rate-distortion)
- Option B: Focused on H(w) from paper + channel capacity analogy
- Option C: Just H(w) deep dive (what campo-lab already touches)

**Recommendation**: Option B. The paper's H(w) is the hook; channel capacity is the natural extension (attention as communication channel). Source coding / rate-distortion only if user confirms.

### Interaction Flow
1. **Attention channel**: Input distribution → Q/K/V → attention weights → output distribution
2. **Temperature slider**: T from 0.01 → 10 → watch H(w) and mutual information I(X;Y)
3. **Input distribution editor**: Modify prior over queries → see capacity-achieving distribution
4. **Visualization**: Sankey-style flow (input → attention → output) with entropy bars
5. **Paper link**: Chips to §2.1 H(w), Observación 1, Apéndice J.9 (Levenshtein as info-theoretic distance?)

### Technical Spec
- **Builder**: `analysis/build_shannon_lab.py` (new)
- **Math**: Entropy, mutual information, channel capacity (Blahut-Arimoto algorithm for discrete channels)
- **Integration**: Link from `campo-lab.html` (extends its H(w) readout), NOT a new rail stop
- **Design**: Follows DESIGN.md

### Epistemic Status
**Puente propuesto** — extends paper's H(w) into fuller info-theory. Caption: "Extiende la entropía de atención H(w) (§2.1) a capacidad de canal y codificación. La identificación de la atención como canal de comunicación es una analogía propuesta, no un resultado del paper."

---

## Cross-Cutting Concerns

### Navigation & Discovery
| Lab | Rail Stop? | Entry Point |
|-----|------------|-------------|
| Levenshtein/ECI | **YES** (new stop) | Rail + paper chips (J.8/J.9) |
| Attention Enc-Dec | NO | Link from campo-lab |
| Shannon Info Theory | NO | Link from campo-lab (extends H(w)) |

**Rail expansion**: Once mapa/tabla get rails (TODOS.md #6), rail goes to 9 stops. Levenshtein lab = stop 7. Stops 8-9 reserved.

### Shared Infrastructure Needs
1. **Sequence editor component** — reusable for Levenshtein lab (and potentially attention lab token inputs)
2. **Heatmap component** — reusable for attention weights, Levenshtein edit matrix, channel capacity
3. **Export utilities** — JSON/CSV export for verification
4. **Preset registry** — shared format for loading paper-relevant examples

### Implementation Order
1. **Levenshtein/ECI lab** — highest paper integration (J.8/J.9), new rail stop, most self-contained
2. **Attention Enc-Dec lab** — extends campo-lab, shares attention viz code
3. **Shannon lab** — extends campo-lab's H(w), depends on clarifying scope

### Open Decisions Requiring User Input
1. **Token alphabet** for Levenshtein lab: concrete CA states vs abstract capabilities vs both?
2. **Shannon lab scope**: H(w) deep-dive + channel capacity, or full Shannon toolkit?
3. **Encoder-decoder depth**: 2-layer toy model sufficient, or match paper's theoretical depth?
4. **Batch vs incremental**: Ship all 3 in one PR, or stagger?

---

## Appendix: Existing Lab Pattern Reference

From `analysis/build_ac_lab.py`, `build_campo_lab.py`, etc.:
- Each lab: single HTML file, self-contained (CSS/JS inlined)
- `lab_theme.py` provides: `CSS_THEME`, `FONT_LINKS`, `NAV_HTML`, `NAV_HEAD_JS`, `NAV_JS_TAIL`
- `nav_map.py` provides: `RAIL_STOPS`, `ROUTE`, `next_slug()`, `prev_slug()`, `entry_for()`
- Builders use `<!--PLACEHOLDER-->` substitution in multi-line template strings
- Tests: `tests/test_nav.py` (nav), `tests/test_lab_theme.py` (theme), `tests/test_lab_<name>.py` (lab-specific)
- ELI5 pattern: `<p class="eli5">...</p>` before technical intro
- Paper chips: injected by `build_web.py:inject_paper_lab_chips()`

---

*Design doc generated via /office-hours builder mode. Ready for /plan-ceo-review.*