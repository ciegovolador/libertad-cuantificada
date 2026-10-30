---
name: full-project-audit
description: Full-project connections audit — check for lost information, what recent work newly enables, 2nd/3rd-order links, DOI/Coq backing, and what's still needed to fully solve the thing in front of you. Use when the user asks some variant of "did we lose information? what's enabled now? check missing connections and links, 2nd and 3rd order, follow the process, are you looking for DOI and Coq? what do you need to fully solve it?" — this is the single most frequent request pattern in this project's session history (~75+ occurrences across near-identical phrasings), almost always fired right after a result lands, not as a cold start.
---

# Full project audit

This is `source-integration`'s steps 1-3 (missing connections, 2nd/3rd-order effects,
placement) run **project-wide** instead of against one new `sources/` file — trigger it
the same way, but don't assume there's a single new file to vet; the "source" here is
whatever just changed (a Coq closure, a paper edit, a session's worth of work).

1. **Check for lost information first, literally.** Before looking for what's new, check
   whether anything already-true became stale: `NUCLEO.md` bullets, `sources/coq-verification-table.md`
   rows, and `manuscript/paper.md`'s own honest-scope notes drift out of sync with the
   actual repo state constantly in this project — a result closes, and three docs that
   described it as open don't get told. Grep for the specific claim ("no integrado",
   "sigue sin", "todavía", "pendiente") near the topic that just changed and verify it
   against the live file, not against what you remember writing. This has caught real
   staleness more than once (a whole Observación was already integrated into `paper.md`
   while `NUCLEO.md` still said "pendiente de revisión del usuario" — the revision had
   already happened, the note just never got removed).
2. **"What's enabled now?"** — name the specific NEW thing the recent work makes
   reachable that wasn't reachable before, not a restatement of what was just done. A
   closed Coq file is not itself "what's enabled" — the fact that some OTHER previously-blocked
   theorem can now cite it directly is. If nothing is newly enabled, say that plainly.
3. **2nd/3rd-order connections.** 2nd-order: a direct implication of what just landed that
   nothing has stated yet. 3rd-order: only visible by combining the new thing with a
   *second*, separate piece (another `sources/*.md` file, or the paper's own §5 open-problems
   list). Check `NUCLEO.md` and sibling `sources/` files for related objects the new work
   doesn't itself mention — this is where the real finds are, not in the thing you just built.
4. **DOI and Coq, both, every time.** "Are you looking for DOI and Coq" is not rhetorical —
   check literally: does every new external claim have a real, verifiable citation (never a
   recalled one), and does every new mathematical claim have a `check.sh`-passing Coq file
   backing it, not just prose asserting it. A citation or a `Qed.` you haven't verified this
   session is a claim, not a fact yet.
5. **"What do you need to fully solve it?"** — name the SPECIFIC remaining blocker precisely,
   not "more work." Distinguish three cases explicitly, because they call for different
   responses: (a) a bounded, well-scoped gap with a known technique (name it, offer to do
   it); (b) genuinely open research with no finite target (say so plainly — don't dress it
   up as a to-do item; the free-field fast-stability problem and the Hopf cubic coefficient are this
   project's own standing examples); (c) already closed, and the question is stale (see
   step 1). Never answer this with a vague "needs more investigation" — that's a non-answer
   dressed as one.
6. **"Do a full project research"** means grep/read the actual current files across the
   whole repo (`NUCLEO.md`, `sources/*.md`, `manuscript/paper.md`, `coq/theories*/`) —
   not a summary from memory of what this project generally contains. Spawn a fork for the
   raw reading if the search is broad; synthesize the answer yourself.
7. **Report format**: what's stale (and get it fixed), what's newly enabled, the 2nd/3rd-order
   links found (or "none found" if genuinely none), DOI/Coq status, and the precise remaining
   blocker with its category (a/b/c above). Don't pad a thin finding to look thorough —
   several rounds of this project's actual history found "mostly already correct, one real
   staleness fix" and reported exactly that.
8. **The near-universal follow-on, once findings land: "sort by risk and impact, create a
   plan."** This project asks for this after essentially every audit/review, regardless of
   which skill produced the findings — treat it as the expected next step, not a new
   request to figure out from scratch. Group findings into a short prioritized list (this
   project's own recurring format: P0 = coherence blockers, P1 = high leverage, P2 = polish)
   and get explicit sign-off on the plan before executing anything that touches
   `manuscript/paper.md`.
