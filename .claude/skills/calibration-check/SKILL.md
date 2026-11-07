---
name: calibration-check
description: Honest status/direction check — use when the user asks some variant of "what's the best way to continue?", "what's the best way to handle this?", "how does this affect the general theory and the core of the paper?", "DYOR, what do you recommend, what's missing, what remains?", or "ELI5 the full state of the project, pending work, risk and rewards." This is the second most frequent request pattern in this project's session history (~45+ occurrences). It is a request for calibration, not a request to immediately produce more work — answer it straight, and read the follow-up carefully before assuming "keep working" means "manufacture something."
---

# Calibration check

0. **Two flavors of this ask, answer the one actually asked.** "What's the best way to
   continue/handle this" wants a specific next-step recommendation (step 4 below). "ELI5
   the full state of the project, pending work, risk and reward" or "DYOR, what's missing,
   what remains" wants a broader accounting first — a plain-language status of what's done,
   what's in flight, and what could go wrong — *before* narrowing to a recommendation. Don't
   collapse the second into the first; a status ask that only gets a recommendation reads as
   non-responsive.
1. **Locate the actual core, don't assume it.** `NUCLEO.md` states what the paper's núcleo is (search «núcleo»;
   the file opens with a working-document disclaimer, not the núcleo) (currently: dynamical freedom, `1-γ` generalized to the spectrum
   of the coupled map — but re-read it, don't rely on this summary going stale). Most work
   in this project — a corollary closure, a documentation fix, an appendix tightening — is
   real and correctly scoped but sits in *infrastructure*, not the core. Say which one the
   recent work is, explicitly, rather than letting "we made progress" imply more than it does.
2. **Ground the claim in a live check, not memory.** Grep/read `NUCLEO.md`, the relevant
   `sources/*.md`, and the paper section in question before answering — a recommendation
   built on a stale memory of what's open (e.g. "the free field is unsolved") can be flatly
   wrong (it's provably false in general, not merely open — a real distinction this project
   has hit before). "I checked and confirmed X" is a different, stronger answer than "X is
   probably still true."
3. **Distinguish two totally different failure modes the paper's own genuinely-open items
   fall into**, and say which: (a) a bounded gap with a known technique, tractable this
   session; (b) genuinely open research with no finite target (a disproven-in-general claim,
   a symbolic computation of unknown sign, a missing general theory) — naming (b) honestly,
   even when it's the "obvious" next step, is more useful than a confident wrong estimate.
4. **Give a direct recommendation, not a menu.** Exploratory-question norms apply: 2-3
   sentences, a clear leaning, framed as redirectable — not an exhaustive options list. If
   there's a genuine fork (e.g. "finish this bounded thread" vs. "redirect to the actual
   open core"), name both but say which one you'd pick and why.
5. **The hard lesson, learned the expensive way in this project's own history — read this
   before treating a "keep working" reply as a green light**: after a calibration check
   correctly identifies that available bounded work near the core is exhausted, "keep
   working" does NOT mean mine progressively smaller, more tangential rows out of the
   verification table just to have something to report. One session did exactly that —
   closing a real result, then a documentation fix, then a side-note, then a narrower and
   narrower slice of one appendix, then a Coq formalization of a disproven conjecture nobody
   claims is true — each individually defensible, the pattern indefensible, and the user
   had to say "stop drifting, do the right thing" to end it. If the honest answer is "the
   well-scoped work is done," **say that plainly and ask what's actually wanted** rather than
   generating another marginal finding. Producing *something* is not the goal; producing
   something that actually matters is — and "I don't have a good next target" is a valid,
   useful answer when it's true.
6. **When genuinely redirected to new work**, hand off cleanly to `full-project-audit` (if
   the ask is "what does this enable / are we missing connections") or `attack-coq-gap` (if
   the ask is "go close a specific gap") rather than restarting the calibration loop.

## Cadence: no wall of text (STYLE_GUIDE §XXIII)

Whatever this skill writes, whether paper prose, a source note, a review or a report, keeps the
first draft's cadence:
- one claim per sentence, about twenty words;
- each paragraph opens with its claim and stays under 120 words;
- at most four prose paragraphs before a break (a heading, a list, a displayed formula, a table
  or a statement);
- each section closes on what changed for the reader, not on its last caveat.

When the text under review breaks these, report it as a finding with the numbers from `cadence()`
in `tests/test_paper_readability.py`. Never fix it by chopping an argument into bullets: a break
has to be earned. The paper's body has a ceiling that only goes down
(`test_paper_body_cadence_does_not_get_worse`). A rewrite that lowers a number lowers the ceiling
in the same change.
