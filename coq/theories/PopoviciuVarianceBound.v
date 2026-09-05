(**********************************************************************)
(* Popoviciu's inequality for a weighted (softmax-like) finite         *)
(* distribution: Var_w(X) <= ((max-min)/2)^2.                          *)
(*                                                                     *)
(* Corresponds to: sources/network-science-combinatorial-bridge.md,   *)
(* section "Resuelto: la no-expansividad de b, derivada desde cero",   *)
(* the step "Por la desigualdad de Popoviciu (Var(X)<=(rango(X)/2)^2,  *)
(* cierta para cualquier distribucion con soporte acotado)". That      *)
(* section derives, for GENERAL N regions, the operator-norm bound      *)
(* ||db/dp||_op <= (1/T)*||Wq||*||Wk||*||Wv||*R_E^2 via a three-step    *)
(* chain: (i) db/dN = (1/T)*Cov_w(V,C) (Apendice C identity, taken as   *)
(* given), (ii) Cauchy-Schwarz turning the operator-norm covariance     *)
(* bound into a product of two SCALAR variances                        *)
(* Var_w(u^T V) * Var_w(v^T C), and (iii) Popoviciu bounding each        *)
(* scalar variance by (range/2)^2. This file formalizes step (iii)      *)
(* (Section Popoviciu) and MOST of step (ii) (Section                  *)
(* WeightedCauchySchwarz, added 2026-07-27) -- both self-contained      *)
(* finite-sum real-number statements checkable without a matrix/        *)
(* operator-norm library.                                              *)
(*                                                                     *)
(* Step (i) is NOT mechanized: a stated identity from the paper's own   *)
(* Apendice C (same "taken as given" status as db/dp for tanh in        *)
(* AttentionNonExpansive.v). Step (ii): investigated adding an          *)
(* external Coq library (Coquelicot / mathcomp-analysis) to formalize   *)
(* it directly against real operator norms -- confirmed infeasible in  *)
(* this environment (jsCoq 0.17.1 ships exactly six prebuilt packages,  *)
(* no third-party contrib libraries, and building one from source needs *)
(* native coqc to compile it into jsCoq's .coq-pkg format, absent here, *)
(* same constraint as everywhere else in this project). Instead: the    *)
(* actual mathematical content of (ii) -- once the operator norm is     *)
(* tested against unit vectors u,v (X:=u^T V, Y:=v^T C, standard        *)
(* definition of operator norm as a sup) -- reduces to the WEIGHTED     *)
(* CAUCHY-SCHWARZ inequality for scalar random variables under a        *)
(* softmax weighting, Cov_w(X,Y)^2 <= Var_w(X)*Var_w(Y), which IS a     *)
(* finite-sum, sum_f_R0-expressible fact needing no library -- proved   *)
(* from scratch below (Theorem weighted_cauchy_schwarz), same style as  *)
(* the Popoviciu step. What remains genuinely unformalized, and is a    *)
(* real but much narrower gap than before: packaging this scalar        *)
(* inequality as a statement literally about the operator norm's sup-   *)
(* over-unit-vectors definition -- that packaging step, and only that   *)
(* one, would still need real vector-space machinery.                  *)
(*                                                                     *)
(* Verification status: COMPILES CLEAN via jsCoq                        *)
(* (`check.sh theories/PopoviciuVarianceBound.v`), 0 Admitted,           *)
(* confirmed on independent reruns, 2026-07-27 (both sections).          *)
(**********************************************************************)

Require Import Reals Lra Arith Lia.
Open Scope R_scope.

(* `le_lt_or_eq` desaparecio de la stdlib en Rocq 9 y sigue existiendo en el
   bundle jsCoq; para que el archivo compile en LAS DOS rutas se usa un
   helper local con nombre propio en vez de depender de cual este en scope. *)
Lemma le_lt_or_eq_loc (n m : nat) : (n <= m)%nat -> (n < m)%nat \/ n = m.
Proof.
  intro H. destruct (Nat.eq_dec n m) as [E | E]; [right; exact E | left; lia].
Qed.


Section Popoviciu.

(* --- generic helper lemmas on sum_f_R0 (mirrors FluctuationDissipation.v) --- *)

Lemma sum_f_R0_scal (f : nat -> R) (c : R) (k : nat) :
  sum_f_R0 (fun i => c * f i) k = c * sum_f_R0 f k.
Proof.
  induction k as [|k IH]; simpl; [ring | rewrite IH; ring].
Qed.

Lemma sum_f_R0_plus (f g : nat -> R) (k : nat) :
  sum_f_R0 (fun i => f i + g i) k = sum_f_R0 f k + sum_f_R0 g k.
Proof.
  induction k as [|k IH]; simpl; [ring | rewrite IH; ring].
Qed.

Lemma sum_f_R0_minus (f g : nat -> R) (k : nat) :
  sum_f_R0 (fun i => f i - g i) k = sum_f_R0 f k - sum_f_R0 g k.
Proof.
  induction k as [|k IH]; simpl; [ring | rewrite IH; ring].
Qed.

Lemma sum_f_R0_ext (f g : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> f i = g i) -> sum_f_R0 f k = sum_f_R0 g k.
Proof.
  induction k as [| k IH]; intro Hfg.
  - simpl. apply Hfg, le_n.
  - simpl. rewrite IH, (Hfg (S k) (le_n _)).
    + reflexivity.
    + intros i Hi. apply Hfg, le_S, Hi.
Qed.

Lemma sum_f_R0_le (f g : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> f i <= g i) -> sum_f_R0 f k <= sum_f_R0 g k.
Proof.
  induction k as [| k IH]; intro Hfg.
  - simpl. apply Hfg, le_n.
  - simpl.
    assert (Hrec : sum_f_R0 f k <= sum_f_R0 g k)
      by (apply IH; intros i Hi; apply Hfg, le_S, Hi).
    assert (Hlast : f (S k) <= g (S k)) by (apply Hfg, le_n).
    lra.
Qed.

(* --- weighted finite sample: index 0..n, weights w, values X --- *)

Variable n : nat.
Variable X w : nat -> R.
Variable m M : R.

Hypothesis Hw_nonneg : forall i, (i <= n)%nat -> 0 <= w i.
Hypothesis Hw_sum : sum_f_R0 w n = 1.
Hypothesis HX_bounds : forall i, (i <= n)%nat -> m <= X i <= M.

Definition wmean : R := sum_f_R0 (fun i => w i * X i) n.

Definition wvar : R := sum_f_R0 (fun i => w i * (X i - wmean) * (X i - wmean)) n.

(* Step A: the weighted mean lies inside [m, M]. *)
Lemma wmean_bounds : m <= wmean <= M.
Proof.
  unfold wmean.
  split.
  - assert (Hlow : sum_f_R0 (fun i => m * w i) n <= sum_f_R0 (fun i => w i * X i) n).
    { apply sum_f_R0_le; intros i Hi.
      pose proof (Hw_nonneg i Hi) as Hwi.
      destruct (HX_bounds i Hi) as [HXlo _].
      nra. }
    rewrite sum_f_R0_scal in Hlow. rewrite Hw_sum in Hlow. lra.
  - assert (Hhigh : sum_f_R0 (fun i => w i * X i) n <= sum_f_R0 (fun i => M * w i) n).
    { apply sum_f_R0_le; intros i Hi.
      pose proof (Hw_nonneg i Hi) as Hwi.
      destruct (HX_bounds i Hi) as [_ HXhi].
      nra. }
    rewrite sum_f_R0_scal in Hhigh. rewrite Hw_sum in Hhigh. lra.
Qed.

(* Step B: variance identity, Var_w(X) = E_w[X^2] - mean^2. *)
Lemma wvar_identity :
  wvar = sum_f_R0 (fun i => w i * (X i * X i)) n - wmean * wmean.
Proof.
  unfold wvar.
  rewrite (sum_f_R0_ext
             (fun i => w i * (X i - wmean) * (X i - wmean))
             (fun i => (w i * (X i * X i) - (2 * wmean) * (w i * X i))
                       + wmean * wmean * w i) n).
  - rewrite sum_f_R0_plus, sum_f_R0_minus, (sum_f_R0_scal (fun i => w i * X i) (2 * wmean)),
      (sum_f_R0_scal w (wmean * wmean)).
    fold wmean. rewrite Hw_sum. ring.
  - intros i _. ring.
Qed.

(* Step C: term-wise Popoviciu bound X_i^2 <= (m+M)*X_i - m*M, then sum it. *)
Lemma wsq_sum_bound :
  sum_f_R0 (fun i => w i * (X i * X i)) n <= (m + M) * wmean - m * M.
Proof.
  assert (Hstep : sum_f_R0 (fun i => w i * (X i * X i)) n
                   <= sum_f_R0 (fun i => w i * ((m + M) * X i - m * M)) n).
  { apply sum_f_R0_le; intros i Hi.
    apply Rmult_le_compat_l; [apply Hw_nonneg, Hi |].
    destruct (HX_bounds i Hi) as [Hlo Hhi].
    nra. }
  rewrite (sum_f_R0_ext (fun i => w i * ((m + M) * X i - m * M))
             (fun i => (m + M) * (w i * X i) - (m * M) * w i) n) in Hstep.
  - rewrite sum_f_R0_minus, (sum_f_R0_scal (fun i => w i * X i) (m + M)),
      (sum_f_R0_scal w (m * M)) in Hstep.
    fold wmean in Hstep. rewrite Hw_sum in Hstep. lra.
  - intros i _. ring.
Qed.

(* Main theorem: Popoviciu's inequality for the weighted sample. *)
Theorem popoviciu_variance_bound : wvar <= ((M - m) / 2) * ((M - m) / 2).
Proof.
  rewrite wvar_identity.
  pose proof wsq_sum_bound as Hsq.
  pose proof wmean_bounds as [Hlo Hhi].
  (* Var <= (m+M)*mean - m*M - mean^2 = (mean-m)*(M-mean) <= ((M-m)/2)^2, the   *)
  (* last step being AM-GM (mean-m)*(M-mean) <= ((mean-m)+(M-mean))^2/4, i.e.  *)
  (* 4ab <= (a+b)^2, i.e. 0 <= (a-b)^2 -- jsCoq's `nra` cannot close this in    *)
  (* one shot from raw hypotheses (documented jsCoq quirk, see                 *)
  (* RelaxationContraction.v), so the square-nonnegativity witness is supplied *)
  (* explicitly via Rle_0_sqr rather than left for nra to search for.          *)
  assert (Hsquare : 0 <= ((wmean - m) - (M - wmean)) * ((wmean - m) - (M - wmean))).
  { pose proof (Rle_0_sqr ((wmean - m) - (M - wmean))) as Hr.
    unfold Rsqr in Hr. exact Hr. }
  nra.
Qed.

End Popoviciu.

(**********************************************************************)
(* Weighted Cauchy-Schwarz: |Cov_w(X,Y)| <= sqrt(Var_w(X)*Var_w(Y)),   *)
(* stated in squared form to avoid sqrt entirely (Cov_w(X,Y)^2 <=      *)
(* Var_w(X)*Var_w(Y)). Added 2026-07-27, closing the largest piece of  *)
(* PopoviciuVarianceBound.v's originally-deferred "link (ii)": the     *)
(* general-N non-expansiveness chain's operator-norm Cauchy-Schwarz    *)
(* step reduces to exactly this weighted-covariance inequality once    *)
(* the operator norm is tested against unit vectors u,v (X:=u^T V,     *)
(* Y:=v^T C) -- a finite-sum, sum_f_R0-expressible fact, same style as *)
(* Popoviciu above, needing NO vector/operator-norm library. What      *)
(* remains genuinely unformalized (a real, smaller gap than before):   *)
(* packaging this scalar inequality as a statement about the operator  *)
(* norm itself (the sup-over-unit-vectors definition) -- that step, and*)
(* only that step, would still need real vector-space machinery this   *)
(* project's Coq base does not carry. Investigated adding an external  *)
(* library (Coquelicot/mathcomp-analysis) for that remaining step:     *)
(* infeasible in this environment -- jsCoq 0.17.1 ships exactly six    *)
(* prebuilt packages (init, coq-base, coq-arith, ltac2, coq-reals,     *)
(* coq-collections), no third-party contrib libraries, and building    *)
(* one from source needs native `coqc` to compile it into jsCoq's      *)
(* .coq-pkg format -- confirmed absent from this environment (no       *)
(* opam/coqc/docker found), same constraint documented in every other  *)
(* file's header this session.                                        *)
(**********************************************************************)

(* Two more generic sum_f_R0 helpers, explicit k argument, same style as *)
(* sum_f_R0_scal/plus/minus/ext/le above (now free-standing lemmas,      *)
(* reusable here, since Section Popoviciu already closed). Needed for   *)
(* the degenerate wvarZ(Y)=0 case of Cauchy-Schwarz below. *)

Lemma sum_f_R0_nonneg (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> 0 <= f i) -> 0 <= sum_f_R0 f k.
Proof.
  induction k as [| k IH]; intro Hf.
  - simpl. apply Hf, le_n.
  - simpl.
    assert (Hrec : 0 <= sum_f_R0 f k) by (apply IH; intros i Hi; apply Hf, le_S, Hi).
    assert (Hlast : 0 <= f (S k)) by (apply Hf, le_n).
    lra.
Qed.

Lemma sum_f_R0_nonneg_zero (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> 0 <= f i) -> sum_f_R0 f k = 0 ->
  forall i, (i <= k)%nat -> f i = 0.
Proof.
  induction k as [| k IH]; intros Hf Hsum i Hi.
  - simpl in Hsum. inversion Hi. lra.
  - simpl in Hsum.
    assert (Hrec_nonneg : 0 <= sum_f_R0 f k) by (apply sum_f_R0_nonneg; intros j Hj; apply Hf, le_S, Hj).
    assert (Hlast_nonneg : 0 <= f (S k)) by (apply Hf, le_n).
    assert (Hrec_zero : sum_f_R0 f k = 0) by lra.
    assert (Hlast_zero : f (S k) = 0) by lra.
    destruct (Nat.eq_dec i (S k)) as [Heqi | Hneqi].
    + rewrite Heqi. exact Hlast_zero.
    + apply IH; [intros j Hj; apply Hf, le_S, Hj | exact Hrec_zero |].
      apply le_S_n. apply le_n_S in Hi.
      destruct (le_lt_or_eq_loc _ _ Hi) as [Hlt | Heq].
      * apply le_S_n, Hlt.
      * exfalso; apply Hneqi; injection Heq; auto.
Qed.

Section WeightedCauchySchwarz.

Variable n : nat.
Variable w X Y : nat -> R.

Hypothesis Hwc_nonneg : forall i, (i <= n)%nat -> 0 <= w i.
Hypothesis Hwc_sum : sum_f_R0 w n = 1.

Definition wmeanZ (Z : nat -> R) : R := sum_f_R0 (fun i => w i * Z i) n.
Definition wvarZ (Z : nat -> R) : R :=
  sum_f_R0 (fun i => w i * (Z i - wmeanZ Z) * (Z i - wmeanZ Z)) n.
Definition wcov : R :=
  sum_f_R0 (fun i => w i * (X i - wmeanZ X) * (Y i - wmeanZ Y)) n.

(* wvarZ is always nonnegative: a sum of nonneg terms (w_i >= 0 times a  *)
(* square). *)
Lemma wvarZ_nonneg (Z : nat -> R) : 0 <= wvarZ Z.
Proof.
  unfold wvarZ. apply sum_f_R0_nonneg.
  intros i Hi. pose proof (Hwc_nonneg i Hi) as Hwi.
  pose proof (Rle_0_sqr (Z i - wmeanZ Z)) as Hsq. unfold Rsqr in Hsq. nra.
Qed.

(* Degenerate case: if wvarZ Y = 0, every term of wcov vanishes too --   *)
(* term-by-term, from w_i*(Yi-meanY)^2=0 with w_i>=0, via Rmult_integral *)
(* twice (w_i=0, or (Yi-meanY)=0; either way the wcov term is 0), not    *)
(* via concluding w_i*(Yi-meanY)=0 as an intermediate (that would need a *)
(* stronger fact than a=0 has). *)
Lemma wcov_zero_if_wvarY_zero (Hzero : wvarZ Y = 0) : wcov = 0.
Proof.
  unfold wcov.
  unfold wvarZ in Hzero.
  assert (Hyterm_nonneg : forall j, (j <= n)%nat -> 0 <= w j * (Y j - wmeanZ Y) * (Y j - wmeanZ Y)).
  { intros j Hj. pose proof (Hwc_nonneg j Hj) as Hwj.
    pose proof (Rle_0_sqr (Y j - wmeanZ Y)) as Hsq. unfold Rsqr in Hsq. nra. }
  rewrite (sum_f_R0_ext (fun i => w i * (X i - wmeanZ X) * (Y i - wmeanZ Y))
                         (fun i => 0) n).
  - clear. induction n as [|k IH]; simpl; [reflexivity | rewrite IH; ring].
  - intros i Hi.
    pose proof (sum_f_R0_nonneg_zero
                  (fun j => w j * (Y j - wmeanZ Y) * (Y j - wmeanZ Y)) n
                  Hyterm_nonneg Hzero i Hi) as Hterm.
    (* Hterm : w i * (Y i - wmeanZ Y) * (Y i - wmeanZ Y) = 0, parsed as   *)
    (* (w i * (Y i - wmeanZ Y)) * (Y i - wmeanZ Y). Two applications of   *)
    (* Rmult_integral (a real field has no zero divisors) give either    *)
    (* w i = 0 or Y i - wmeanZ Y = 0; either way the wcov term at i has a*)
    (* literal zero factor, closed by rewrite + ring rather than nra.    *)
    destruct (Rmult_integral _ _ Hterm) as [Hwy0 | Hy0].
    + destruct (Rmult_integral _ _ Hwy0) as [Hw0 | Hy0'].
      * rewrite Hw0. ring.
      * rewrite Hy0'. ring.
    + rewrite Hy0. ring.
Qed.

(* The quadratic-nonneg identity: for every real t, the sum of squared   *)
(* deviations (Xi-meanX) - t*(Yi-meanY), weighted by w_i, is nonneg --   *)
(* expands exactly to wvarZ X - 2t*wcov + t^2*wvarZ Y. *)
Lemma wquad_nonneg (t : R) : 0 <= wvarZ X - 2 * t * wcov + t * t * wvarZ Y.
Proof.
  assert (Hid : wvarZ X - 2 * t * wcov + t * t * wvarZ Y
              = sum_f_R0 (fun i => w i * ((X i - wmeanZ X) - t * (Y i - wmeanZ Y))
                                        * ((X i - wmeanZ X) - t * (Y i - wmeanZ Y))) n).
  { unfold wvarZ, wcov.
    rewrite (sum_f_R0_ext
      (fun i => w i * ((X i - wmeanZ X) - t * (Y i - wmeanZ Y)) * ((X i - wmeanZ X) - t * (Y i - wmeanZ Y)))
      (fun i => (w i * (X i - wmeanZ X) * (X i - wmeanZ X)
                 - (2 * t) * (w i * (X i - wmeanZ X) * (Y i - wmeanZ Y)))
                + (t * t) * (w i * (Y i - wmeanZ Y) * (Y i - wmeanZ Y))) n).
    - rewrite sum_f_R0_plus, sum_f_R0_minus,
        (sum_f_R0_scal (fun i => w i * (X i - wmeanZ X) * (Y i - wmeanZ Y)) (2 * t)),
        (sum_f_R0_scal (fun i => w i * (Y i - wmeanZ Y) * (Y i - wmeanZ Y)) (t * t)).
      ring.
    - intros i _. ring. }
  rewrite Hid. apply sum_f_R0_nonneg.
  intros i Hi. pose proof (Hwc_nonneg i Hi) as Hwi.
  pose proof (Rle_0_sqr ((X i - wmeanZ X) - t * (Y i - wmeanZ Y))) as Hsq.
  unfold Rsqr in Hsq. nra.
Qed.

(* Headline: weighted Cauchy-Schwarz, squared form (no sqrt needed). *)
Theorem weighted_cauchy_schwarz : wcov * wcov <= wvarZ X * wvarZ Y.
Proof.
  destruct (Rtotal_order (wvarZ Y) 0) as [Hlt | [Heq | Hgt]].
  - exfalso. pose proof (wvarZ_nonneg Y). lra.
  - assert (Hcov0 := wcov_zero_if_wvarY_zero Heq). rewrite Hcov0, Heq. nra.
  - pose proof (wquad_nonneg (wcov / wvarZ Y)) as Hq.
    assert (Hne : wvarZ Y <> 0) by lra.
    assert (Hcancel : wcov / wvarZ Y * wcov * 2 - (wcov / wvarZ Y) * (wcov / wvarZ Y) * wvarZ Y = wcov * wcov / wvarZ Y).
    { field. exact Hne. }
    assert (Hq' : 0 <= wvarZ X - wcov * wcov / wvarZ Y).
    { assert (Heq2 : wvarZ X - 2 * (wcov / wvarZ Y) * wcov + (wcov / wvarZ Y) * (wcov / wvarZ Y) * wvarZ Y
                    = wvarZ X - wcov * wcov / wvarZ Y).
      { field. exact Hne. }
      rewrite Heq2 in Hq. exact Hq. }
    apply (Rmult_le_compat_r (wvarZ Y)) in Hq'; [| lra].
    assert (Hfinal : (wvarZ X - wcov * wcov / wvarZ Y) * wvarZ Y = wvarZ X * wvarZ Y - wcov * wcov).
    { field. exact Hne. }
    rewrite Hfinal in Hq'. lra.
Qed.

(* Corollary added 2026-07-28, corresponds to sources/h1-exact-criterion-  *)
(* n2-attention.md, section "Dimension general d>1 y el limite N->infty": *)
(* the "V=C" (pure self-attention, a region's value IS its own key) case  *)
(* of the paper's db/dp = (1/T)*Cov_w(V,C) identity (Apendice C). When    *)
(* Y coincides with X pointwise (the Cov_w(V,C) covariance becomes        *)
(* Var_w(V), a genuine variance), it is automatically nonnegative -- no   *)
(* new proof needed, just wvarZ_nonneg specialized via the hypothesis     *)
(* that Y and X agree on every index. This generalizes Observacion 9's    *)
(* Case A (V_+ > V_-, always unstable at N=2, scalar) to: whenever        *)
(* V=C, the fixed point (if one exists) is never a genuine attractor,     *)
(* for ANY N (this section is already general-N) -- because, at the       *)
(* fixed point, F' = 1 + (eta/T)*Cov_w(V,C) = 1 + (eta/T)*Var_w(V) >= 1    *)
(* always. *)
Theorem wcov_is_variance_when_Y_eq_X (HYX : forall i, (i <= n)%nat -> Y i = X i) :
  wcov = wvarZ X.
Proof.
  assert (HmeanEq : wmeanZ Y = wmeanZ X).
  { unfold wmeanZ. apply sum_f_R0_ext. intros i Hi. rewrite (HYX i Hi). reflexivity. }
  unfold wcov, wvarZ.
  apply sum_f_R0_ext.
  intros i Hi. rewrite (HYX i Hi), HmeanEq. reflexivity.
Qed.

Corollary self_attention_covariance_nonneg
  (HYX : forall i, (i <= n)%nat -> Y i = X i) : 0 <= wcov.
Proof.
  rewrite (wcov_is_variance_when_Y_eq_X HYX). apply wvarZ_nonneg.
Qed.

End WeightedCauchySchwarz.
