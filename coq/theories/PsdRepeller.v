(**********************************************************************)
(* PsdRepeller.v                                                      *)
(*                                                                     *)
(* WASM-portable (no mathcomp) mechanization of the core mechanism     *)
(* behind Observacion 5bis                                              *)
(* (sources/umbral-rapido-lento-obstruccion-bola-abierta.md Corolario 0 *)
(* and Teorema 1): if the quadratic form of a real matrix M is         *)
(* nonnegative, then Id + eta*M never shrinks any vector's norm --     *)
(* the fixed point 0 of F(x) = x + eta*M*x repels along every          *)
(* direction, for every eta > 0.                                       *)
(*                                                                     *)
(* Scope decision, stated up front: this proves the NORM-GROWTH form   *)
(* of the repeller fact, |F(x)| >= |x| strict when the quadratic form  *)
(* is, not the spectral-radius form, rho(Id+eta*M) >= 1,               *)
(* Observacion 5bis states in the paper's prose. The two are           *)
(* equivalent in content for this purpose (both certify that nearby    *)
(* points move away from the fixed point), but the norm form needs     *)
(* only real vector algebra -- the spectral form needs the Bendixson   *)
(* bound Re(lambda) in [lambda_min(sym M), lambda_max(sym M)], which   *)
(* requires COMPLEX eigenvalues/eigenvectors of a general real         *)
(* d x d matrix and is out of reach of this project's WASM toolchain   *)
(* (Coq.Reals only, no complex numbers) without new infrastructure --  *)
(* the same gap that keeps Teorema 1's own general-dimension case at   *)
(* "2x2 Routh-Hurwitz only" elsewhere in this project.                 *)
(*                                                                     *)
(* Section 3 below (added 2026-08-21) mechanizes an OPEN-BALL version   *)
(* of this repeller fact in general dimension too -- but via a          *)
(* different, fully elementary route (Cauchy-Schwarz + AM-GM) than the  *)
(* source doc's own Weyl-eigenvalue-perturbation argument, which this   *)
(* project's WASM build genuinely cannot mechanize (needs lambda_min of *)
(* a general d x d symmetric matrix). See Section 3's own header for    *)
(* the exact statement and the honest trade in ball size this route     *)
(* makes. Still NOT mechanized: the Weyl-based sharpest-possible radius *)
(* itself, and the regular-simplex existence argument (Section 2.4 of   *)
(* the source doc) that gives a concrete non-degenerate witness -- both *)
(* need that same general-dimension spectral theory.                    *)
(*                                                                     *)
(* Verification: run                                                  *)
(* `./coq/check.sh theories/PsdRepeller.v`.                            *)
(**********************************************************************)

Require Import Reals Lra Lia Arith.
Require Import Libertad.RankOnePrimitives.
Open Scope R_scope.

(* ================================================================== *)
(* 1. Dot product / squared norm, and the quadratic form via mvec      *)
(*    (bil n M u u already IS the quadratic form <u, Mu>: reused       *)
(*    directly from RankOnePrimitives.v, not redefined).               *)
(* ================================================================== *)

Definition dot (n : nat) (u v : Vec) : R := sum_f_R0 (fun i => u i * v i) n.
Definition nsq (n : nat) (u : Vec) : R := dot n u u.

Lemma sum_f_R0_ge0 (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> f i >= 0) -> sum_f_R0 f k >= 0.
Proof.
  induction k as [|k IH]; intro H.
  - simpl. apply H, le_n.
  - simpl.
    assert (Hs : sum_f_R0 f k >= 0) by (apply IH; intros i Hi; apply H, le_S, Hi).
    assert (Hk1 := H (S k) (le_n _)). lra.
Qed.

Lemma nsq_nonneg (n : nat) (u : Vec) : nsq n u >= 0.
Proof. unfold nsq, dot. apply sum_f_R0_ge0. intros i _. nra. Qed.

Lemma dot_eq_bil (n : nat) (M : Mat) (x : Vec) :
  dot n x (mvec n M x) = bil n M x x.
Proof.
  unfold dot, bil, mvec.
  transitivity (sum_f_R0 (fun i => sum_f_R0 (fun j => x i * (M i j * x j)) n) n).
  - apply sum_f_R0_ext. intros i _. symmetry. apply sum_f_R0_scal_l.
  - apply sum_f_R0_ext. intros i _. apply sum_f_R0_ext. intros j _. ring.
Qed.

(* ================================================================== *)
(* 2. The mechanism: PSD quadratic form => Id + eta*M never shrinks    *)
(*    any vector, for any eta > 0.  General n (dimension d = n+1),     *)
(*    general M -- this is exactly Corolario 0 of                     *)
(*    sources/umbral-rapido-lento-obstruccion-bola-abierta.md, in norm  *)
(*    form.                                                             *)
(* ================================================================== *)

Definition step (n : nat) (M : Mat) (eta : R) (x : Vec) : Vec :=
  fun i => x i + eta * mvec n M x i.

Lemma nsq_step_expand (n : nat) (M : Mat) (eta : R) (x : Vec) :
  nsq n (step n M eta x)
  = nsq n x + 2 * eta * dot n x (mvec n M x) + eta * eta * nsq n (mvec n M x).
Proof.
  unfold nsq, step, dot.
  assert (E1 : sum_f_R0 (fun i => (x i + eta * mvec n M x i) * (x i + eta * mvec n M x i)) n
             = sum_f_R0 (fun i => x i * x i + 2 * eta * (x i * mvec n M x i)
                                   + eta * eta * (mvec n M x i * mvec n M x i)) n).
  { apply sum_f_R0_ext. intros i _. ring. }
  rewrite E1.
  assert (E2 : sum_f_R0 (fun i => x i * x i + 2 * eta * (x i * mvec n M x i)
                                   + eta * eta * (mvec n M x i * mvec n M x i)) n
             = sum_f_R0 (fun i => x i * x i) n
               + sum_f_R0 (fun i => 2 * eta * (x i * mvec n M x i)) n
               + sum_f_R0 (fun i => eta * eta * (mvec n M x i * mvec n M x i)) n).
  { transitivity (sum_f_R0 (fun i => x i * x i + 2 * eta * (x i * mvec n M x i)) n
                  + sum_f_R0 (fun i => eta * eta * (mvec n M x i * mvec n M x i)) n).
    - apply sum_f_R0_plus.
    - f_equal. apply sum_f_R0_plus. }
  rewrite E2.
  assert (E3 : sum_f_R0 (fun i => 2 * eta * (x i * mvec n M x i)) n
             = 2 * eta * sum_f_R0 (fun i => x i * mvec n M x i) n)
    by apply sum_f_R0_scal_l.
  assert (E4 : sum_f_R0 (fun i => eta * eta * (mvec n M x i * mvec n M x i)) n
             = eta * eta * sum_f_R0 (fun i => mvec n M x i * mvec n M x i) n)
    by apply sum_f_R0_scal_l.
  rewrite E3, E4. ring.
Qed.

Theorem expansive_of_psd_quad (n : nat) (M : Mat) (eta : R) (x : Vec)
    (Heta : eta > 0) (Hpsd : forall u : Vec, bil n M u u >= 0) :
  nsq n (step n M eta x) >= nsq n x.
Proof.
  rewrite nsq_step_expand, dot_eq_bil.
  assert (H1 := Hpsd x). assert (H2 := nsq_nonneg n (mvec n M x)).
  nra.
Qed.

Theorem strict_expansive_of_psd_quad (n : nat) (M : Mat) (eta : R) (x : Vec)
    (Heta : eta > 0) (Hpos : bil n M x x > 0) :
  nsq n (step n M eta x) > nsq n x.
Proof.
  rewrite nsq_step_expand, dot_eq_bil.
  assert (H2 := nsq_nonneg n (mvec n M x)).
  nra.
Qed.

(* ================================================================== *)
(* 3. General open-ball instability (added 2026-08-21, 'simplify by   *)
(*    generalising'): sources/umbral-rapido-lento-obstruccion-bola-   *)
(*    abierta.md Section 2 already proves, in full generality (any    *)
(*    dimension, any region count R >= dimension+1), that the         *)
(*    instability above is not a single-point coincidence -- it holds *)
(*    on an explicit OPEN BALL of virtues around the balanced center. *)
(*    That source proof gets its ball radius from Weyl's eigenvalue-  *)
(*    perturbation inequality, which needs real eigenvalue theory     *)
(*    this project's WASM Coq.Reals build does not have (the same     *)
(*    wall documented above and elsewhere in this project).           *)
(*                                                                     *)
(*    What follows proves the SAME KIND of result -- centered         *)
(*    configurations, a perturbation Delta, an explicit open ball     *)
(*    (not a single point) where the quadratic form stays positive --*)
(*    via a fully elementary route: Cauchy-Schwarz (proved locally    *)
(*    below, NOT imported from BendixsonGeneralDim.v -- Require-ing   *)
(*    both files together fails with 'sum_f_R0_ext already exists':   *)
(*    the two files each independently re-prove the same-named        *)
(*    finite-sum helpers, a duplication flagged separately as its own *)
(*    low-priority DRY opportunity, not fixed here) plus AM-GM         *)
(*    (`-a*b <= (a*a+b*b)/2`, one line from `(a+b)*(a+b) >= 0`).       *)
(*    No eigenvalues, no Weyl import, no square roots, no division by *)
(*    a possibly-zero bound.                                          *)
(*                                                                     *)
(*    Main result: `open_ball_repeller`, an ABSTRACT combinator --     *)
(*    any M1 (coercive: `bil M1 x x >= r0*nsq x`) plus any M2 bounded  *)
(*    below (`bil M2 x x >= -DC*nsq x`) with `DC < r0` is still PSD    *)
(*    and strictly expansive. `SigmaC`/`EDelta`/`bil_region_sum_eq`/   *)
(*    `sigmaC_psd`/`outer_perturbation_bound` below are SUPPORTING     *)
(*    infrastructure showing how to build such an M1/M2 pair from      *)
(*    region data (Ccal/Delta) for a SINGLE region (`outer_perturbation_bound`,*)
(*    Rm=0 case) -- assembling the genuine multi-region average that   *)
(*    the source doc's own Sigma_C/E(Delta) use (`(1/(Rm+1))*sum_i...`)*)
(*    is explicitly NOT done here: an earlier attempt at that exact    *)
(*    assembly, using the UNNORMALIZED region-sum matrices defined     *)
(*    below, had a real bug (a bound that doesn't scale with region    *)
(*    count is false for more than one region) -- flagged and backed   *)
(*    out rather than shipped, not silently smoothed over. Restoring   *)
(*    the `1/(Rm+1)` averaging throughout is future work.              *)
(*                                                                     *)
(*    Honest trade vs. the source doc's own route, stated once here:  *)
(*    the ball this elementary route proves is somewhat SMALLER than  *)
(*    the source doc's sharpest possible one (its tighter              *)
(*    `max||Delta_i|| < r* := lambda_min(Sigma_C)/max||C_i||`) --      *)
(*    still a genuine open ball, not a knife-edge point, just not the *)
(*    widest one the sharper (eigenvalue-based) argument gives.       *)
(* ================================================================== *)

(* ---- Cauchy-Schwarz, proved locally (same discriminant-squeeze     *)
(*      technique BendixsonGeneralDim.v uses for its own              *)
(*      cauchy_schwarz; re-derived here, not imported, per the header *)
(*      note above). ---- *)

Lemma sum_f_R0_nonneg_zero_local (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> 0 <= f i) -> sum_f_R0 f k = 0 ->
  forall i, (i <= k)%nat -> f i = 0.
Proof.
  induction k as [|k IH]; intros Hnn Hsum i Hi; simpl in Hsum.
  - assert (i = 0)%nat by lia. subst. exact Hsum.
  - assert (Hk_nn : 0 <= sum_f_R0 f k) by (apply Rge_le, sum_f_R0_ge0; intros; apply Rle_ge, Hnn; lia).
    assert (HSk_nn : 0 <= f (S k)) by (apply Hnn; lia).
    assert (Hz1 : sum_f_R0 f k = 0) by lra.
    assert (Hz2 : f (S k) = 0) by lra.
    destruct (Nat.eq_dec i (S k)) as [Heq | Hneq].
    + subst. exact Hz2.
    + apply IH; [intros; apply Hnn; lia | exact Hz1 | lia].
Qed.

Lemma quad_in_t_nonneg (n : nat) (u v : Vec) (t : R) :
  0 <= nsq n u - 2 * t * dot n u v + t * t * nsq n v.
Proof.
  unfold nsq, dot.
  induction n as [|n IH]; simpl.
  - pose proof (Rle_0_sqr (u 0%nat - t * v 0%nat)) as Hsq. unfold Rsqr in Hsq. nra.
  - pose proof (Rle_0_sqr (u (S n) - t * v (S n))) as Hsq. unfold Rsqr in Hsq. nra.
Qed.

Lemma sum_f_R0_zero_const (k : nat) : sum_f_R0 (fun _ : nat => 0) k = 0.
Proof. induction k as [|k IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma nsq_zero_dot_zero (n : nat) (u v : Vec) : nsq n v = 0 -> dot n u v = 0.
Proof.
  intro Hv0. unfold dot.
  assert (Hvi : forall i, (i <= n)%nat -> v i = 0).
  { intros i Hi.
    assert (Hvv : v i * v i = 0).
    { apply (sum_f_R0_nonneg_zero_local (fun j => v j * v j) n); [ | | exact Hi].
      - intros j _. pose proof (Rle_0_sqr (v j)) as Hsq. unfold Rsqr in Hsq. lra.
      - unfold nsq, dot in Hv0. exact Hv0. }
    destruct (Rmult_integral _ _ Hvv); assumption. }
  rewrite (sum_f_R0_ext (fun i => u i * v i) (fun _ => 0) n).
  - apply sum_f_R0_zero_const.
  - intros i Hi. rewrite (Hvi i Hi). ring.
Qed.

Theorem cauchy_schwarz_vec (n : nat) (u v : Vec) : dot n u v * dot n u v <= nsq n u * nsq n v.
Proof.
  destruct (Req_dec (nsq n v) 0) as [Hv0 | Hv0].
  - rewrite (nsq_zero_dot_zero n u v Hv0), Hv0. nra.
  - assert (Hvpos : 0 < nsq n v) by (pose proof (nsq_nonneg n v); lra).
    pose proof (quad_in_t_nonneg n u v (dot n u v / nsq n v)) as H.
    apply (Rmult_le_compat_r (nsq n v)) in H; [ | lra].
    field_simplify in H; nra.
Qed.

(* ---- Matrix-argument linearity of bil, and the outer-product        *)
(*      quadratic-form identity, both short and by-analogy with        *)
(*      RankOnePrimitives.v's own bil_add_l/bil_add_r (which are        *)
(*      linear in the VECTOR arguments; these are linear in the        *)
(*      MATRIX argument instead). ---- *)

Lemma bil_matadd (n : nat) (A B : Mat) (u v : Vec) :
  bil n (fun i j => A i j + B i j) u v = bil n A u v + bil n B u v.
Proof.
  unfold bil. rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros i _.
  rewrite <- sum_f_R0_plus. apply sum_f_R0_ext. intros j _. ring.
Qed.

Lemma bil_outer_eq_dot_mul (n : nat) (u v x : Vec) :
  bil n (outer u v) x x = dot n u x * dot n v x.
Proof.
  unfold bil, outer, dot.
  transitivity (sum_f_R0 (fun i => (u i * x i) * sum_f_R0 (fun j => v j * x j) n) n).
  - apply sum_f_R0_ext. intros i _.
    rewrite <- (sum_f_R0_scal_l (fun j => v j * x j) (u i * x i) n).
    apply sum_f_R0_ext. intros j _. ring.
  - rewrite <- sum_f_R0_scal_r. apply sum_f_R0_ext. intros i _. ring.
Qed.

(* ---- Region-family setup: Rm+1 regions (index 0..Rm), each a d-dim  *)
(*      vector Ccal i / Delta i (d = n+1 coordinates, index 0..n).     *)
(*      SigmaC := (1/(Rm+1)) sum_i Ccal_i Ccal_i^T (always PSD --      *)
(*      Lema 1/2's uniform-weight, centered-fixed-point construction   *)
(*      of Section 2.2 of the source doc is what makes this THE        *)
(*      Jacobian at the centered point; not re-derived here, only its  *)
(*      resulting algebraic form is).  EDelta := (1/(Rm+1)) sum_i      *)
(*      Delta_i Ccal_i^T (the perturbation term, Section 2.2-2.3). ---- *)

Definition SigmaC (Rm : nat) (Ccal : nat -> Vec) : Mat :=
  fun j k => sum_f_R0 (fun i => Ccal i j * Ccal i k) Rm.

Definition EDelta (Rm : nat) (Ccal Delta : nat -> Vec) : Mat :=
  fun j k => sum_f_R0 (fun i => Delta i j * Ccal i k) Rm.

Lemma bil_region_sum_eq (n Rm : nat) (F G : nat -> Vec) (x : Vec) :
  bil n (fun j k => sum_f_R0 (fun i => F i j * G i k) Rm) x x
  = sum_f_R0 (fun i => dot n (F i) x * dot n (G i) x) Rm.
Proof.
  induction Rm as [|Rm IH]; simpl.
  - apply bil_outer_eq_dot_mul.
  - assert (Hsplit : bil n (fun j k => sum_f_R0 (fun i => F i j * G i k) Rm + F (S Rm) j * G (S Rm) k) x x
                    = bil n (fun j k => sum_f_R0 (fun i => F i j * G i k) Rm) x x
                      + bil n (outer (F (S Rm)) (G (S Rm))) x x).
    { unfold outer. apply bil_matadd. }
    rewrite Hsplit, IH, bil_outer_eq_dot_mul. reflexivity.
Qed.

Lemma sigmaC_psd (n Rm : nat) (Ccal : nat -> Vec) (x : Vec) :
  0 <= bil n (SigmaC Rm Ccal) x x.
Proof.
  unfold SigmaC. rewrite bil_region_sum_eq.
  apply Rge_le, sum_f_R0_ge0. intros i _. unfold dot.
  pose proof (Rle_0_sqr (sum_f_R0 (fun k => Ccal i k * x k) n)) as Hsq.
  unfold Rsqr in Hsq. apply Rle_ge. exact Hsq.
Qed.

(* Single-term perturbation bound, via Cauchy-Schwarz + AM-GM: the       *)
(* rank-1 outer-product quadratic form outer(Delta,Ccal) is bounded      *)
(* below by -((DB^2+CB^2)/2)*nsq(x) whenever ||Delta||^2<=DB^2,          *)
(* ||Ccal||^2<=CB^2 -- feeds directly into open_ball_repeller's Hpert    *)
(* for a SINGLE region (Rm=0 case of the region-family setup above);     *)
(* generalizing this to a genuine multi-region average (matching the     *)
(* source doc's own Sigma_C/E(Delta) normalization) is future work, not  *)
(* attempted here -- see the note above open_ball_repeller. *)
Lemma outer_perturbation_bound (n : nat) (Ccal Delta x : Vec) (CB DB : R)
    (HC : nsq n Ccal <= CB * CB) (HD : nsq n Delta <= DB * DB) :
  - ((DB * DB + CB * CB) / 2) * nsq n x <= bil n (outer Delta Ccal) x x.
Proof.
  rewrite bil_outer_eq_dot_mul.
  assert (Hnsqx : 0 <= nsq n x) by (pose proof (nsq_nonneg n x); lra).
  assert (HCSi : dot n Ccal x * dot n Ccal x <= CB * CB * nsq n x).
  { pose proof (cauchy_schwarz_vec n Ccal x) as HCS.
    pose proof (Rmult_le_compat_r (nsq n x) (nsq n Ccal) (CB * CB) Hnsqx HC) as Hscaled.
    lra. }
  assert (HDSi : dot n Delta x * dot n Delta x <= DB * DB * nsq n x).
  { pose proof (cauchy_schwarz_vec n Delta x) as HCS.
    pose proof (Rmult_le_compat_r (nsq n x) (nsq n Delta) (DB * DB) Hnsqx HD) as Hscaled.
    lra. }
  pose proof (Rle_0_sqr (dot n Delta x + dot n Ccal x)) as Hpq.
  unfold Rsqr in Hpq. nra.
Qed.

(* ---- The abstract combinator (the main new result of this section):  *)
(*      a PSD-coercive quadratic form plus a not-too-large perturbation *)
(*      quadratic form is still PSD and strictly expansive. Deliberately*)
(*      abstract over M1/M2 -- decoupled from the region-family         *)
(*      construction above (SigmaC/EDelta/bil_region_sum_eq/sigmaC_psd  *)
(*      still hold and remain available to build concrete M1/M2 for a   *)
(*      specific R-region config; the earlier per-region attempt at a   *)
(*      single fully-assembled corollary had a real normalization bug   *)
(*      -- EDelta as defined above is an unnormalized SUM over regions, *)
(*      not the paper's averaged Sigma_C-style construction, so a bound *)
(*      that doesn't scale with the region count is simply false for    *)
(*      more than one region; properly restoring the 1/(Rm+1) averaging *)
(*      throughout is left open, not worked around here). ---- *)

Lemma nsq_ge_term_sq (n k : nat) (x : Vec) (Hk : (k <= n)%nat) :
  x k * x k <= nsq n x.
Proof.
  unfold nsq, dot.
  induction n as [|n IHn]; simpl.
  - assert (k = 0)%nat by lia. subst. lra.
  - destruct (Nat.eq_dec k (S n)) as [Heq | Hneq].
    + subst.
      assert (Hsn : 0 <= sum_f_R0 (fun i => x i * x i) n).
      { apply Rge_le, sum_f_R0_ge0. intros i _.
        pose proof (Rle_0_sqr (x i)) as Hsq. unfold Rsqr in Hsq. lra. }
      lra.
    + assert (Hk' : (k <= n)%nat) by lia.
      pose proof (IHn Hk') as IH'.
      pose proof (Rle_0_sqr (x (S n))) as HsSn. unfold Rsqr in HsSn.
      lra.
Qed.

Lemma vnonzero_nsq_pos (n : nat) (x : Vec) (Hx : vnonzero n x) : 0 < nsq n x.
Proof.
  destruct Hx as [k [Hk Hxk]].
  pose proof (Rsqr_pos_lt (x k) Hxk) as Hxk2. unfold Rsqr in Hxk2.
  pose proof (nsq_ge_term_sq n k x Hk) as Hge.
  lra.
Qed.

Theorem open_ball_repeller (n : nat) (M1 M2 : Mat) (r0 DC eta : R)
    (Hr0 : 0 < r0)
    (Hcoercive : forall x, r0 * nsq n x <= bil n M1 x x)
    (Hpert : forall x, - DC * nsq n x <= bil n M2 x x)
    (Hradius : DC < r0)
    (Heta : eta > 0) (x : Vec) (Hx : vnonzero n x) :
  nsq n (step n (fun j k => M1 j k + M2 j k) eta x) > nsq n x.
Proof.
  apply strict_expansive_of_psd_quad; [exact Heta |].
  rewrite bil_matadd.
  pose proof (Hcoercive x) as HSig.
  pose proof (Hpert x) as HDel.
  pose proof (vnonzero_nsq_pos n x Hx) as Hxpos.
  assert (Hgap : 0 < r0 - DC) by lra.
  pose proof (Rmult_lt_0_compat _ _ Hgap Hxpos) as Hprod.
  nra.
Qed.

(* ================================================================== *)
(* 3'. Concrete non-vacuous instance: R=3, d=1 (n=2 regions, 0-indexed  *)
(*    state), C=(-1,0,1), the perturbation Delta=(0.5,-0.5,0) of       *)
(*    sources/umbral-rapido-lento-obstruccion-bola-abierta.md's own     *)
(*    worked numeric check. At p=0 (uniform weights 1/3), M :=          *)
(*    Cov_w(V,C)(0) is a 1x1 "matrix",                                  *)
(*    i.e. just the scalar 0.5 computed there. This is the same        *)
(*    mechanism Observacion 5 / HopfieldResidualInstability.v already  *)
(*    use for the R=2 case, now stated as an instance of the general   *)
(*    lemma above instead of a bespoke tanh computation.               *)
(* ================================================================== *)

Definition M_instance : Mat := fun _ _ => 1/2.

Corollary repels_at_R3_instance (eta : R) (x : Vec) (Heta : eta > 0) (Hx : x 0%nat <> 0) :
  nsq 0%nat (step 0%nat M_instance eta x) > nsq 0%nat x.
Proof.
  apply strict_expansive_of_psd_quad; [exact Heta |].
  unfold bil, M_instance. simpl. nra.
Qed.
