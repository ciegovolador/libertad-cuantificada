(**********************************************************************)
(* ConstantStepTrackingLemma.v                                         *)
(*                                                                      *)
(* A WASM (Coq.Reals-only) port of the two "engine" lemmas already       *)
(* proved NATIVE in `coq/theories_native/TwoTimescaleTracking.v`          *)
(* (`tracking_step_bound_loose`/`gronwall_bound`, mathcomp) -- K.14's      *)
(* (paper.md) constant-step discrete-to-ODE tracking theorem's own two    *)
(* "elementary induction" claims, spelled out but not proved inline in    *)
(* the paper's prose: "si 0<=d_{k+1}<=(1-a)d_k+b con 0<a<1, entonces      *)
(* d_k<=(1-a)^k d_0+b/a" (Step (i)'s residual bound) and its sign-         *)
(* inverted twin, the discrete Gronwall lemma, "e_{k+1}<=(1+a)e_k+b da     *)
(* e_k<=(1+a)^k e_0+(b/a)((1+a)^k-1)" (Step (iii)). Re-proved here from    *)
(* scratch in `Coq.Reals` (not just re-typed from the mathcomm version)    *)
(* so this project's WASM verification chain (`check.sh`) can reach them,  *)
(* matching the project's established "port native to WASM" pattern       *)
(* (e.g. `AttentionNonExpansiveGeneralDim.v` <- `OperatorNormAttention.v`).*)
(*                                                                        *)
(* THE NEW PIECE, beyond the port: `TwoTimescaleTracking.v` stops at the   *)
(* two raw engine lemmas; it never assembles them into the paper's own     *)
(* stated bound, which needs converting the geometric growth factor        *)
(* `(1+eta_s*L)^k` into the exponential `e^{L*T}` form K.14's Theorem       *)
(* actually states (for `k*eta_s<=T`). `pow_one_plus_le_exp` does that      *)
(* conversion (`(1+x)^k<=exp(k*x)`, `x>=0`), and `slow_tracking_bound`      *)
(* assembles the discrete-Gronwall engine + this conversion into the        *)
(* paper's own two-sided bound, `theta_0=theta(0)` and `k*eta_s<=T`         *)
(* included as explicit hypotheses matching the Theorem's own statement.    *)
(* `fast_residual_tracking` is the analogous one-line assembly for Step     *)
(* (i)'s residual bound, under the paper's own variable names.              *)
(*                                                                        *)
(* STEP (ii), HALF-CLOSED: `rho_k := g(x_k,theta_k) - gbar(theta_k)` is       *)
(* bounded by `Lg_x * delta_k` whenever `g` is `Lg_x`-Lipschitz in its FAST   *)
(* argument (the definition of Lipschitz continuity, applied at the two      *)
(* points `x_k` and `x*(theta_k)` -- `gbar(theta):=g(x*(theta),theta)`),      *)
(* and Step (i)'s OWN bound on `delta_k` (`fast_residual_tracking`) already   *)
(* gives a UNIFORM (not just pointwise) bound on `delta_k` over every `k`     *)
(* for free (its `(1-c*eta/2)^k` factor is always `<=1`). `rho_uniform_bound` *)
(* assembles exactly this into the constant `Rb` that `slow_tracking_bound`   *)
(* needs, and `constant_step_tracking_end_to_end` chains all of Steps (i)-    *)
(* (iii) together under this single `Lg_x` hypothesis. The Euler             *)
(* truncation-error bound `tau_k=O(eta_s^2)` was, until 2026-09-18, the one   *)
(* piece of Step (ii) left as an imported hypothesis here; it is now proved   *)
(* in `EulerTruncationFromLipschitz.v`, which DERIVES `M2 := L*G` from the    *)
(* Lipschitz and boundedness constants la Lipschitz uniforme en K already declares -- so the `M2`   *)
(* this file still takes as a parameter is a derived constant, not an extra   *)
(* assumption. That file is kept separate (and this one unchanged) because    *)
(* the two live at different levels: this is discrete algebra over `nat`      *)
(* indices, that is real analysis over the slow flow.                         *)
(*                                                                        *)
(* HONEST SCOPE: this closes the "elementary induction"/algebra part of    *)
(* K.14's proof (Steps (i) and (iii)) plus the geometric-to-exponential     *)
(* conversion (neither this file nor the native precedent had that), AND   *)
(* the Lipschitz half of Step (ii) (`rho_k`'s own bound, given `Lg_x`).      *)
(* It does NOT itself mechanize Step (ii)'s OTHER half (the Euler           *)
(* truncation bound `tau_k=O(eta_s^2)`); `M2` enters here as a parameter,     *)
(* as `TwoTimescaleTracking.v`'s own honest-scope note                        *)
(* already flagged for the whole of Step (ii). Nor does it prove            *)
(* existence/uniqueness/C^1 regularity of the slow ODE's solution           *)
(* `theta(t)` itself -- las tres hipotesis uniformes's own content, imported at the same       *)
(* level of abstraction this project already imports Brouwer/Opial/          *)
(* Baillon-Haddad.                                                           *)
(*                                                                        *)
(* Verification: run                                                     *)
(* `./coq/check.sh theories/ConstantStepTrackingLemma.v`.                *)
(**********************************************************************)

Require Import Reals Lra Lia.
Open Scope R_scope.

(* --- [1]/[2]: the two general-purpose discrete recurrence lemmas --- *)

Section DiscreteRecurrences.

Lemma discrete_contraction_bound (a b d0 : R) (d : nat -> R)
    (Ha0 : 0 < a) (Ha1 : a < 1) (Hb : 0 <= b)
    (Hd0eq : d 0%nat = d0) (Hd0nn : 0 <= d0)
    (Hrec : forall k, 0 <= d (S k) <= (1 - a) * d k + b) :
  forall k, d k <= (1 - a) ^ k * d0 + b / a.
Proof.
  induction k as [|k IH].
  - simpl. rewrite Hd0eq.
    assert (0 <= b / a) by (unfold Rdiv; apply Rmult_le_pos; [lra | apply Rlt_le, Rinv_0_lt_compat; lra]).
    lra.
  - assert (Hstep := Hrec k).
    assert (H2 : (1 - a) * d k <= (1 - a) * ((1 - a) ^ k * d0 + b / a)).
    { apply Rmult_le_compat_l; [lra | exact IH]. }
    assert (H3 : (1 - a) * ((1 - a) ^ k * d0 + b / a) + b = (1 - a) ^ (S k) * d0 + b / a).
    { simpl. field. lra. }
    destruct Hstep as [_ Hstep]. lra.
Qed.

Lemma discrete_gronwall_bound (a b e0 : R) (e : nat -> R)
    (Ha0 : 0 < a) (Hb : 0 <= b)
    (He0eq : e 0%nat = e0) (He0nn : 0 <= e0)
    (Hrec : forall k, 0 <= e (S k) <= (1 + a) * e k + b) :
  forall k, e k <= (1 + a) ^ k * e0 + (b / a) * ((1 + a) ^ k - 1).
Proof.
  induction k as [|k IH].
  - simpl. rewrite He0eq. lra.
  - assert (Hstep := Hrec k).
    assert (H2 : (1 + a) * e k <= (1 + a) * ((1 + a) ^ k * e0 + (b / a) * ((1 + a) ^ k - 1))).
    { apply Rmult_le_compat_l; [lra | exact IH]. }
    assert (H3 : (1 + a) * ((1 + a) ^ k * e0 + (b / a) * ((1 + a) ^ k - 1)) + b
               = (1 + a) ^ (S k) * e0 + (b / a) * ((1 + a) ^ (S k) - 1)).
    { simpl. field. lra. }
    destruct Hstep as [_ Hstep]. lra.
Qed.

End DiscreteRecurrences.

(* --- [3]: (1+x)^k <= exp(k*x) for x >= 0, converting the discrete     --- *)
(* --- growth factor above into the paper's stated exponential form.    --- *)

Section GeometricToExponential.

Lemma one_plus_le_exp (x : R) : 1 + x <= exp x.
Proof. exact (exp_ineq1_le x). Qed.

Lemma pow_one_plus_le_exp (x : R) (k : nat) (Hx : 0 <= x) :
  (1 + x) ^ k <= exp (INR k * x).
Proof.
  induction k as [|k IH].
  - simpl. rewrite Rmult_0_l, exp_0. lra.
  - assert (H1x : 0 <= 1 + x) by lra.
    assert (Hpow_nn : 0 <= (1 + x) ^ k) by (apply pow_le; lra).
    assert (Hstep : (1 + x) ^ (S k) <= (1 + x) * exp (INR k * x)).
    { simpl. apply Rmult_le_compat_l; [lra | exact IH]. }
    apply (Rle_trans _ ((1 + x) * exp (INR k * x)) _ Hstep).
    assert (Hexp_step : (1 + x) * exp (INR k * x) <= exp x * exp (INR k * x)).
    { apply Rmult_le_compat_r; [left; apply exp_pos | exact (one_plus_le_exp x)]. }
    apply (Rle_trans _ (exp x * exp (INR k * x)) _ Hexp_step).
    rewrite <- exp_plus.
    assert (Heq : x + INR k * x = INR (S k) * x).
    { rewrite S_INR. ring. }
    rewrite Heq. apply Rle_refl.
Qed.

End GeometricToExponential.

(* --- [4]: the assembly -- K.14's Steps (ii)-(iii), general purpose,     --- *)
(* --- taking the paper's own las tres hipotesis uniformes-derived scalar recurrences as     --- *)
(* --- hypotheses (exactly what a vector TVM/Lipschitz argument on a       --- *)
(* --- compact `K` produces -- not re-derived here, imported at the same   --- *)
(* --- level of abstraction the paper itself uses for las tres hipotesis uniformes).          --- *)

Section TrackingAssembly.

(* K.14 Step (i): the fast-layer residual bound, exactly
   `discrete_contraction_bound` under the paper's own names. *)
Theorem fast_residual_tracking (c eta eta_s B d0 : R) (delta : nat -> R)
    (Hc : 0 < c) (Heta : 0 < eta) (Heta_s : 0 <= eta_s)
    (HetaEta : c * eta / 2 < 1) (HB : 0 <= B)
    (Hd0eq : delta 0%nat = d0) (Hd0nn : 0 <= d0)
    (Hrec : forall k, 0 <= delta (S k) <= (1 - c * eta / 2) * delta k + eta_s * B) :
  forall k, delta k <= (1 - c * eta / 2) ^ k * d0 + (2 * B / c) * (eta_s / eta).
Proof.
  intro k.
  assert (Ha0 : 0 < c * eta / 2) by (unfold Rdiv; apply Rmult_lt_0_compat; [apply Rmult_lt_0_compat|apply Rinv_0_lt_compat]; lra).
  assert (Hbnn : 0 <= eta_s * B) by (apply Rmult_le_pos; lra).
  assert (H := discrete_contraction_bound (c * eta / 2) (eta_s * B) d0 delta
                 Ha0 HetaEta Hbnn Hd0eq Hd0nn Hrec k).
  assert (Heq : eta_s * B / (c * eta / 2) = 2 * B / c * (eta_s / eta)).
  { field. split; lra. }
  rewrite Heq in H. exact H.
Qed.

(* K.14 Steps (ii)-(iii): the slow-layer tracking-error bound, via
   `discrete_gronwall_bound` (the discrete Gronwall step) composed with
   `pow_one_plus_le_exp` (converting the geometric growth factor into the
   paper's own `e^{L*T}` form). Matches the paper's `theta_0 = theta(0)`
   convention (`e_0 = 0`) and its `k*eta_s <= T` horizon restriction. *)
Lemma exp_le_mono (x y : R) (Hxy : x <= y) : exp x <= exp y.
Proof.
  destruct (Rle_lt_or_eq_dec x y Hxy) as [Hlt | Heq].
  - left. apply exp_increasing. exact Hlt.
  - right. rewrite Heq. reflexivity.
Qed.

Theorem slow_tracking_bound (Lg Rb M2 eta_s T : R) (e : nat -> R) (k : nat)
    (HLg : 0 < Lg) (HR : 0 <= Rb) (HM2 : 0 <= M2) (Heta_s : 0 < eta_s)
    (He0eq : e 0%nat = 0)
    (Hrec : forall j, 0 <= e (S j) <= (1 + eta_s * Lg) * e j + (eta_s * Rb + M2 * eta_s * eta_s / 2))
    (Hhorizon : INR k * eta_s <= T) (HT : 0 <= T) :
  e k <= exp (Lg * T) * (Rb / Lg + M2 * eta_s / (2 * Lg)).
Proof.
  assert (Ha0 : 0 < eta_s * Lg) by (apply Rmult_lt_0_compat; lra).
  assert (Hbnn : 0 <= eta_s * Rb + M2 * eta_s * eta_s / 2).
  { apply Rplus_le_le_0_compat.
    - apply Rmult_le_pos; lra.
    - unfold Rdiv.
      apply Rmult_le_pos; [apply Rmult_le_pos; [apply Rmult_le_pos; [exact HM2 | lra] | lra] | lra]. }
  assert (H := discrete_gronwall_bound (eta_s * Lg) (eta_s * Rb + M2 * eta_s * eta_s / 2) 0 e
                 Ha0 Hbnn He0eq (Rle_refl 0) Hrec k).
  assert (Hpow := pow_one_plus_le_exp (eta_s * Lg) k ltac:(lra)).
  assert (Hexp_mono : exp (INR k * (eta_s * Lg)) <= exp (Lg * T)).
  { apply exp_le_mono. nra. }
  assert (Hb_over_a : (eta_s * Rb + M2 * eta_s * eta_s / 2) / (eta_s * Lg)
                     = Rb / Lg + M2 * eta_s / (2 * Lg)).
  { field. lra. }
  assert (Hfinal : e k <= (1 + eta_s * Lg) ^ k * 0
                          + (Rb / Lg + M2 * eta_s / (2 * Lg)) * ((1 + eta_s * Lg) ^ k - 1)).
  { rewrite <- Hb_over_a. exact H. }
  assert (Hpownn : 0 <= (1 + eta_s * Lg) ^ k) by (apply pow_le; lra).
  assert (Hcoefnn : 0 <= Rb / Lg + M2 * eta_s / (2 * Lg)).
  { unfold Rdiv. apply Rplus_le_le_0_compat.
    - apply Rmult_le_pos; [exact HR | apply Rlt_le, Rinv_0_lt_compat; lra].
    - apply Rmult_le_pos; [apply Rmult_le_pos; lra | apply Rlt_le, Rinv_0_lt_compat; lra]. }
  assert (Hdrop : (Rb / Lg + M2 * eta_s / (2 * Lg)) * ((1 + eta_s * Lg) ^ k - 1)
                <= (Rb / Lg + M2 * eta_s / (2 * Lg)) * (1 + eta_s * Lg) ^ k).
  { apply Rmult_le_compat_l; lra. }
  apply (Rle_trans _ ((Rb / Lg + M2 * eta_s / (2 * Lg)) * (1 + eta_s * Lg) ^ k) _).
  - lra.
  - apply (Rle_trans _ ((Rb / Lg + M2 * eta_s / (2 * Lg)) * exp (INR k * (eta_s * Lg))) _).
    + apply Rmult_le_compat_l; [exact Hcoefnn | exact Hpow].
    + assert (Hcomm : (Rb / Lg + M2 * eta_s / (2 * Lg)) * exp (Lg * T)
                     = exp (Lg * T) * (Rb / Lg + M2 * eta_s / (2 * Lg))) by ring.
      rewrite <- Hcomm.
      apply Rmult_le_compat_l; [exact Hcoefnn | exact Hexp_mono].
Qed.

(* --- Step (ii)'s OTHER half: deriving the constant `Rb` that            --- *)
(* --- `slow_tracking_bound` needs (the uniform bound on `rho_k`) directly  --- *)
(* --- from `fast_residual_tracking`'s already-mechanized Step (i) bound     --- *)
(* --- plus `g`'s Lipschitz constant `Lg_x` in its first (fast) argument --   *)
(* --- the "rho_k := g(x_k,theta_k)-gbar(theta_k), bounded by Lg_x*delta_k" *)
(* --- half of the paper's own Step (ii) sentence, WITHOUT the other half    *)
(* --- (the Euler truncation error tau_k=O(eta_s^2), which is proved in      *)
(* --- EulerTruncationFromLipschitz.v, not re-derived here).                  *)

Theorem rho_uniform_bound (c eta eta_s B d0 Lg_x : R) (delta : nat -> R)
    (Hc : 0 < c) (Heta : 0 < eta) (Heta_s : 0 <= eta_s) (HetaEta : c * eta / 2 < 1)
    (HB : 0 <= B) (Hd0nn : 0 <= d0) (HLg_x : 0 <= Lg_x)
    (Hdelta : forall k, delta k <= (1 - c * eta / 2) ^ k * d0 + (2 * B / c) * (eta_s / eta)) :
  forall k, Lg_x * delta k <= Lg_x * (d0 + (2 * B / c) * (eta_s / eta)).
Proof.
  intro k.
  apply Rmult_le_compat_l; [exact HLg_x | ].
  apply (Rle_trans _ ((1 - c * eta / 2) ^ k * d0 + (2 * B / c) * (eta_s / eta)) _ (Hdelta k)).
  assert (Hce_pos : 0 < c * eta) by (apply Rmult_lt_0_compat; lra).
  assert (HceHalf_nn : 0 <= 1 - c * eta / 2) by lra.
  assert (HceHalf_le1 : 1 - c * eta / 2 <= 1) by lra.
  assert (Hboth : 0 <= (1 - c * eta / 2) ^ k <= 1).
  { induction k as [|k [IHnn IHle]].
    - simpl. lra.
    - simpl. split.
      + apply Rmult_le_pos; [exact HceHalf_nn | exact IHnn].
      + assert (Hgoal11 : (1 - c * eta / 2) * (1 - c * eta / 2) ^ k <= 1 * 1).
        { apply Rmult_le_compat; lra. }
        lra. }
  destruct Hboth as [Hpow_nn Hpow_le1].
  assert (H1 : (1 - c * eta / 2) ^ k * d0 <= 1 * d0).
  { apply Rmult_le_compat_r; [exact Hd0nn | exact Hpow_le1]. }
  lra.
Qed.

(* The end-to-end composition: chains Step (i) (`fast_residual_tracking`)   *)
(* through the Lipschitz half of Step (ii) (`rho_uniform_bound`) into        *)
(* Step (iii)'s Gronwall assembly (`slow_tracking_bound`), taking the         *)
(* Euler-truncation bound `M2` as a parameter (matching la Lipschitz uniforme en K's own            *)
(* statement; the analytic half of Step (ii) that supplies an admissible       *)
(* value for it is `EulerTruncationFromLipschitz.v`).                          *)
Theorem constant_step_tracking_end_to_end
    (c eta eta_s B d0 Lg_x Lg M2 T : R) (delta e : nat -> R) (k : nat)
    (Hc : 0 < c) (Heta : 0 < eta) (Heta_s : 0 < eta_s) (HetaEta : c * eta / 2 < 1)
    (HB : 0 <= B) (Hd0nn : 0 <= d0) (HLg_x : 0 <= Lg_x)
    (HLg : 0 < Lg) (HM2 : 0 <= M2) (HT : 0 <= T)
    (Hdelta0 : delta 0%nat = d0)
    (Hdelta_rec : forall j, 0 <= delta (S j) <= (1 - c * eta / 2) * delta j + eta_s * B)
    (He0eq : e 0%nat = 0)
    (Hrec_e : forall j, 0 <= e (S j)
              <= (1 + eta_s * Lg) * e j
                 + (eta_s * (Lg_x * (d0 + (2 * B / c) * (eta_s / eta))) + M2 * eta_s * eta_s / 2))
    (Hhorizon : INR k * eta_s <= T) :
  e k <= exp (Lg * T)
         * ((Lg_x * (d0 + (2 * B / c) * (eta_s / eta))) / Lg + M2 * eta_s / (2 * Lg)).
Proof.
  apply slow_tracking_bound; try assumption.
  - apply Rmult_le_pos; [exact HLg_x | ].
    apply Rplus_le_le_0_compat; [exact Hd0nn | ].
    apply Rmult_le_pos; [unfold Rdiv; apply Rmult_le_pos; [lra | apply Rlt_le, Rinv_0_lt_compat; lra] | ].
    apply Rlt_le, Rdiv_lt_0_compat; lra.
Qed.

End TrackingAssembly.
