(** * Tier B, span preservation (upper half, dropped case): a discarded
    vector never changes the span

    Tier B of sources/muro-espectral-numeros-complejos-nativo-2026-08-22.md
    Section 7, same session (2026-08-22/23). [GramSchmidtResidualCombination.v]
    gave the lower half (a vanishing residual forces dependence). This file
    builds the actual span notion for a `seq 'rV[R]_n` directly (no
    `mxalgebra.v` subspace machinery -- everything stays in the same
    seq/bigop world the whole Tier A-B thread has used) and closes the
    DROPPED half of `gs_step`'s two cases: when `gs_step` discards `v`
    (because its residual against `es` was already `0`), the span doesn't
    change.

    [in_span vs x]: `x` is an explicit `R`-linear combination of `vs`'s
    elements (the same style [GramSchmidtResidualCombination.v]'s
    [project_all_affine] already used, made into its own reusable
    definition).

    [same_span]: mutual [in_span] containment between two lists.

    [in_span_rcons_l]: extending a list only grows what it spans --
    monotonicity, needed both directions of the dropped case.

    [in_span_rcons_dep]: the closure fact the dropped case needs -- if `x`
    is spanned by `rcons base v` AND `v` itself is already spanned by
    `base`, then `x` was already spanned by `base` alone (substitute `v`'s
    own combination into `x`'s).

    [gs_step_same_span_dropped]: assembles the two lemmas above into the
    dropped-case half of the theorem `GramSchmidtSpanPreservation`'s name
    promises.

    **Honest scope, stated plainly**: this file closes only the DROPPED
    case. The KEPT case (`gs_step` appends `normalize (project_all v es)`)
    needs a parallel argument through `project_all_affine` plus an
    `in_span_rcons_r`-style lemma (the appended vector is trivially in the
    extended list's own span) that is NOT built here, and the top-level
    `foldl`/`gram_schmidt` assembly across both cases is not attempted
    either. See the plan file for the exact remaining shape.

    Pure real linear algebra, no complex numbers -- no
    `rocq-mathcomp-real-closed` dependency, same profile as the rest of
    this Tier A-C thread.

    REQUIRES the native Coq + mathcomp toolchain, opam switch [libertad-coq].
    Does NOT compile under [coq/check.sh] (jsCoq/WASM bundle).

    Verification: `coqc -R . Libertad GramSchmidtSpanPreservation.v`
    (from coq/theories_native/, with `eval $(opam env --switch=libertad-coq)`
    first; must be built after `GramSchmidtStep.v`, `GramSchmidtList.v`,
    `GramSchmidtConstruct.v`, `GramSchmidtResidualCombination.v`). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Require Import Reals.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Libertad.GramSchmidtStep.
Require Import Libertad.GramSchmidtList.
Require Import Libertad.GramSchmidtResidualCombination.
Require Import Libertad.GramSchmidtConstruct.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section GramSchmidtSpanPreservation.

Variable n : nat.

Definition in_span (vs : seq 'rV[R]_n) (x : 'rV[R]_n) : Prop :=
  exists cs : seq R, size cs = size vs /\
    x = \sum_(i < size vs) (nth 0 cs i) *: (nth 0 vs i).

Definition same_span (as_ bs : seq 'rV[R]_n) : Prop :=
  (forall x, in_span as_ x -> in_span bs x) /\
  (forall x, in_span bs x -> in_span as_ x).

Lemma in_span_rcons_l (vs : seq 'rV[R]_n) (x y : 'rV[R]_n) :
  in_span vs x -> in_span (rcons vs y) x.
Proof.
move=> [cs [Hsize Heq]].
exists (rcons cs 0); split; first by rewrite !size_rcons Hsize.
rewrite size_rcons big_ord_recr /=.
have -> : nth 0 (rcons cs 0) (@ord_max (size vs)) = 0.
  by rewrite nth_rcons Hsize ltnn eqxx.
rewrite scale0r addr0 Heq.
apply: eq_bigr => i _.
have Hi := ltn_ord i.
by rewrite !nth_rcons Hsize Hi.
Qed.

Lemma in_span_rcons_dep (base : seq 'rV[R]_n) (v x : 'rV[R]_n) :
  in_span base v -> in_span (rcons base v) x -> in_span base x.
Proof.
move=> [ds [Hdsize Hdeq]] [cs [Hcsize Hceq]].
exists [seq (nth 0 cs i) + (nth 0 cs (size base)) * (nth 0 ds i)
       | i <- iota 0 (size base)].
split.
  by rewrite size_map size_iota.
rewrite Hceq size_rcons big_ord_recr /=.
have -> : nth 0 (rcons base v) (@ord_max (size base)) = v.
  by rewrite nth_rcons ltnn eqxx.
have -> : \sum_(i < size base) (nth 0 cs i) *: (nth 0 (rcons base v) i)
        = \sum_(i < size base) (nth 0 cs i) *: (nth 0 base i).
  apply: eq_bigr => i _.
  by rewrite nth_rcons ltn_ord.
rewrite Hdeq scaler_sumr -big_split /=.
apply: eq_bigr => i _.
have -> : nth 0 [seq (nth 0 cs j) + (nth 0 cs (size base)) * (nth 0 ds j)
                | j <- iota 0 (size base)] i
        = (nth 0 cs i) + (nth 0 cs (size base)) * (nth 0 ds i).
  rewrite (nth_map 0%N); first by rewrite size_iota ltn_ord.
  rewrite nth_iota; first exact: ltn_ord.
  by rewrite add0n.
by rewrite scalerA -scalerDl.
Qed.

Theorem gs_step_same_span_dropped (es base : seq 'rV[R]_n) (vv : 'rV[R]_n) :
  same_span es base -> project_all n vv es = 0 ->
  same_span es (rcons base vv).
Proof.
move=> [Hfwd Hbwd] Hzero.
have [cs [Hsize Heq]] := project_all_zero_combination n vv es Hzero.
have Hv_es : in_span es vv by exists cs.
have Hv_base : in_span base vv by apply: Hfwd.
split.
  move=> x Hx; exact: in_span_rcons_l (Hfwd x Hx).
move=> x Hx.
apply: Hbwd.
exact: in_span_rcons_dep Hv_base Hx.
Qed.

(** Span algebra toolkit for the still-open KEPT case (see header): [in_span]
    is closed under addition and scaling, and the appended vector of an
    extended list is trivially in that list's own span. Not yet assembled
    into the KEPT case itself -- that still needs a decomposition lemma
    (the converse of [in_span_rcons_dep]'s substitution: split an element
    of `in_span (rcons vs y)` back into an `in_span vs` part plus a
    multiple of `y`) not built here. *)

Lemma in_span_add (vs : seq 'rV[R]_n) (x y : 'rV[R]_n) :
  in_span vs x -> in_span vs y -> in_span vs (x + y).
Proof.
move=> [cs [Hcs Heqx]] [ds [Hds Heqy]].
exists [seq (nth 0 cs i) + (nth 0 ds i) | i <- iota 0 (size vs)].
split; first by rewrite size_map size_iota.
rewrite Heqx Heqy -big_split /=.
apply: eq_bigr => i _.
have -> : nth 0 [seq (nth 0 cs j) + (nth 0 ds j) | j <- iota 0 (size vs)] i
        = (nth 0 cs i) + (nth 0 ds i).
  rewrite (nth_map 0%N); first by rewrite size_iota ltn_ord.
  rewrite nth_iota; first exact: ltn_ord.
  by rewrite add0n.
by rewrite scalerDl.
Qed.

Lemma in_span_scale (vs : seq 'rV[R]_n) (a : R) (x : 'rV[R]_n) :
  in_span vs x -> in_span vs (a *: x).
Proof.
move=> [cs [Hcs Heq]].
exists [seq a * (nth 0 cs i) | i <- iota 0 (size vs)].
split; first by rewrite size_map size_iota.
rewrite Heq scaler_sumr.
apply: eq_bigr => i _.
have -> : nth 0 [seq a * (nth 0 cs j) | j <- iota 0 (size vs)] i = a * (nth 0 cs i).
  rewrite (nth_map 0%N); first by rewrite size_iota ltn_ord.
  rewrite nth_iota; first exact: ltn_ord.
  by rewrite add0n.
by rewrite scalerA.
Qed.

Lemma in_span_rcons_r (vs : seq 'rV[R]_n) (y : 'rV[R]_n) : in_span (rcons vs y) y.
Proof.
exists (rcons (nseq (size vs) 0) 1); split.
  by rewrite !size_rcons size_nseq.
rewrite size_rcons big_ord_recr /=.
have -> : nth 0 (rcons (nseq (size vs) (0:R)) (1:R)) (@ord_max (size vs)) = 1.
  by rewrite nth_rcons size_nseq ltnn eqxx.
have -> : nth 0 (rcons vs y) (@ord_max (size vs)) = y.
  by rewrite nth_rcons ltnn eqxx.
have -> : \sum_(i < size vs) nth 0 (rcons (nseq (size vs) (0:R)) (1:R)) i
            *: nth 0 (rcons vs y) i = 0.
  apply: big1 => i _.
  have -> : nth 0 (rcons (nseq (size vs) (0:R)) (1:R)) i = 0.
    by rewrite nth_rcons size_nseq ltn_ord nth_nseq ltn_ord.
  by rewrite scale0r.
by rewrite scale1r add0r.
Qed.

(** The decomposition lemma the KEPT case needs -- the converse of
    [in_span_rcons_dep]'s substitution: split an element of the extended
    list's span back into a part spanned by the original list plus a
    multiple of the appended vector. *)
Lemma in_span_rcons_split (vs : seq 'rV[R]_n) (y x : 'rV[R]_n) :
  in_span (rcons vs y) x ->
  exists x0 a, in_span vs x0 /\ x = x0 + a *: y.
Proof.
move=> [cs [Hcsize Hceq]].
exists (\sum_(i < size vs) (nth 0 cs i) *: (nth 0 vs i)), (nth 0 cs (size vs)).
split.
  exists (take (size vs) cs); split.
    by rewrite size_take Hcsize size_rcons ltnSn.
  apply: eq_bigr => i _.
  by rewrite nth_take.
rewrite Hceq size_rcons big_ord_recr /=.
have -> : nth 0 (rcons vs y) (@ord_max (size vs)) = y.
  by rewrite nth_rcons ltnn eqxx.
congr (_ + _).
apply: eq_bigr => i _.
by rewrite nth_rcons ltn_ord.
Qed.

(** The KEPT case, decoupled from [project_all]/[normalize] specifics: given
    `v = w + S` with `S` spanned by `es`, and `nw = c *: w` for `c != 0`,
    appending `nw` to `es` spans exactly what appending `v` to `base` spans
    (given `es`/`base` already do). This is the reusable combinatorial
    content; [gs_step_same_span_kept] below just supplies the concrete
    `w := project_all v es`, `S`, `nw := normalize w`, `c := (sqrt (dotv w
    w))^-1` matching [GramSchmidtStep.v]/[GramSchmidtResidualCombination.v]. *)
Lemma same_span_kept_generic (es base : seq 'rV[R]_n) (w s v nw : 'rV[R]_n) (c : R) :
  same_span es base -> in_span es s -> v = w + s -> nw = c *: w -> c != 0 ->
  same_span (rcons es nw) (rcons base v).
Proof.
move=> [Hfwd Hbwd] Hs_es Hv_eq Hnw_eq Hc_ne0.
have Hs_base : in_span base s by apply: Hfwd.
have Hw_from_nw : w = c^-1 *: nw.
  by rewrite Hnw_eq scalerA mulVf // scale1r.
have Hv_in : in_span (rcons es nw) v.
  rewrite Hv_eq Hw_from_nw.
  apply: in_span_add.
    apply: in_span_scale; exact: in_span_rcons_r.
  exact: in_span_rcons_l Hs_es.
have Hw_eq2 : w = v - s by rewrite Hv_eq addrK.
have Hnw_in : in_span (rcons base v) nw.
  have -> : nw = c *: v + (- c) *: s.
    by rewrite Hnw_eq Hw_eq2 scalerBr scaleNr.
  apply: in_span_add.
    apply: in_span_scale; exact: in_span_rcons_r.
  apply: in_span_scale; exact: in_span_rcons_l Hs_base.
split.
  move=> x Hin.
  have [x0 [a [Hx0 Hxeq]]] := in_span_rcons_split es nw x Hin.
  rewrite Hxeq.
  apply: in_span_add.
    exact: in_span_rcons_l (Hfwd x0 Hx0).
  exact: in_span_scale Hnw_in.
move=> x Hx.
have [x0 [a [Hx0 Hxeq]]] := in_span_rcons_split base v x Hx.
rewrite Hxeq.
apply: in_span_add.
  exact: in_span_rcons_l (Hbwd x0 Hx0).
exact: in_span_scale Hv_in.
Qed.

Theorem gs_step_same_span_kept (es base : seq 'rV[R]_n) (v : 'rV[R]_n) :
  same_span es base -> project_all n v es != 0 ->
  same_span (rcons es (normalize n (project_all n v es))) (rcons base v).
Proof.
move=> Hss Hnz.
have [cs [Hcsize Haffine]] := project_all_affine n v es.
pose s := \sum_(i < size es) (nth 0 cs i) *: (nth 0 es i).
have Hs : in_span es s by exists cs.
have Hveq : v = project_all n v es + s by rewrite Haffine addrNK.
have Hww_pos : 0 < dotv n (project_all n v es) (project_all n v es).
  rewrite lt0r; apply/andP; split; last exact: dotv_ge0.
  by apply: contra_neqN Hnz => /eqP; exact: dotv_eq0.
have Hc_ne0 :
  (Num.sqrt (dotv n (project_all n v es) (project_all n v es)))^-1 != 0.
  by apply: invr_neq0; apply: lt0r_neq0; rewrite sqrtr_gt0.
have Hnw_eq : normalize n (project_all n v es)
            = (Num.sqrt (dotv n (project_all n v es) (project_all n v es)))^-1
                *: (project_all n v es) by [].
exact: same_span_kept_generic Hss Hs Hveq Hnw_eq Hc_ne0.
Qed.

(** The two cases assembled: one [gs_step] never changes the span, whether
    or not it drops its input vector. *)
Theorem gs_step_same_span (es base : seq 'rV[R]_n) (v : 'rV[R]_n) :
  same_span es base -> same_span (gs_step n es v) (rcons base v).
Proof.
move=> Hss; rewrite /gs_step.
case: ifP => Hw0.
  move/eqP: Hw0 => Hw0'.
  exact: gs_step_same_span_dropped Hss Hw0'.
apply: (gs_step_same_span_kept es base v Hss).
by rewrite Hw0.
Qed.

(** The top-level theorem Tier B's plan asked for: [gram_schmidt] never
    changes what its input spans, regardless of whether it drops any
    vectors along the way. *)
Theorem gram_schmidt_foldl_same_span (vs es base : seq 'rV[R]_n) :
  same_span es base -> same_span (foldl (gs_step n) es vs) (base ++ vs).
Proof.
elim: vs es base => [| v vs' IH] es base Hss /=.
  by rewrite cats0.
rewrite -cat_rcons.
exact: IH (gs_step n es v) (rcons base v) (gs_step_same_span es base v Hss).
Qed.

Theorem gram_schmidt_same_span (vs : seq 'rV[R]_n) :
  same_span (gram_schmidt n vs) vs.
Proof.
rewrite /gram_schmidt.
exact: gram_schmidt_foldl_same_span vs [::] [::] (conj (fun x H => H) (fun x H => H)).
Qed.

End GramSchmidtSpanPreservation.
