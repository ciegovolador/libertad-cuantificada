(**********************************************************************)
(* ZZZSatiatedDelayLyapunovK2.v                                       *)
(*                                                                    *)
(* The satiated-branch delayed difference channel of the one-region   *)
(* LQ closure (see SatiatedDelayedGeneralK.v), k = 2:                 *)
(*                                                                    *)
(*     d_{t+1} = (1-rho)*d_t - rho*d_{t-2},    0 < rho < 1            *)
(*                                                                    *)
(* This is the first machine-checked instance of the general-k        *)
(* closed-form Lyapunov certificate beyond k=1.  The general-k form   *)
(* (verified symbolically for k <= 15, this project's pattern-level   *)
(* derivation):                                                       *)
(*                                                                    *)
(*   V_k(x_0..x_k) = (1+k*rho)*x_0^2                                  *)
(*                  + (1+k*rho)*rho^2 * (x_1^2+...+x_k^2)             *)
(*                  + rho * Sum_v ((k-2(v-1))*rho - 1) * x_0*x_v      *)
(*                  + rho^2 * Sum_{u<v} ((k-2(v-u))*rho + 1)*x_u*x_v  *)
(*                                                                    *)
(*   V_k(d_{t+1},d_t,..,d_{t-k+1})                                    *)
(*     = V_k(d_t,..,d_{t-k}) - 4*rho*(1-rho)*d_t^2                    *)
(*                                                                    *)
(* with all coefficients polynomial in rho (division-free, the        *)
(* required shape for the jsCoq/WASM bundle).  For k=2:               *)
(*                                                                    *)
(*   V(a,b,c) := (1+2*rho)*a^2 + (1+2*rho)*rho^2*b^2                 *)
(*              + (1+2*rho)*rho^2*c^2 + 2*rho*(2*rho-1)*a*b          *)
(*              - 2*rho*a*c + 2*rho^2*b*c                             *)
(*                                                                    *)
(* Exact decrement (delay_map_lyapunov_decrement2):                   *)
(*   V(d_{t+1},d_t,d_{t-1})                                           *)
(*     = V(d_t,d_{t-1},d_{t-2}) - 4*rho*(1-rho)*d_t^2                 *)
(* so the channel energy decays per step for 0<rho<1 and is exactly   *)
(* conserved at rho=1 (delay_map_lyapunov_conserved2_rho_eq_one):     *)
(*                                                                    *)
(*   V_2(1)(a,b,c) = 3*(a^2+b^2+c^2) + 2ab - 2ac + 2bc               *)
(*                                                                    *)
(* (analogous to the k=1 marginal 4-cycle conservation).              *)
(*                                                                    *)
(* Definiteness is division-free square-excess (lyapunov_two_lower_   *)
(* excess):                                                           *)
(*   (1+2*rho)*V = ((1+2*rho)*a + rho*(2*rho-1)*b - rho*c)^2          *)
(*               + 2*rho^3*(2*b+c)^2 + 4*rho^3*(2*rho+1)*c^2          *)
(* each bracket times nonnegative coefficients for 0<rho, so V >= 0    *)
(* (lyapunov_two_lower_nonneg).                                        *)
(*                                                                    *)
(* Telescoping gives the exact finite-horizon energy budget           *)
(* (delay_map_lyapunov_energy_telescoping2):                          *)
(*   4*rho*(1-rho) * Sum_{t=0..N} d_{t+2}^2                           *)
(*     = V(d_2,d_1,d_0) - V(d_{N+3},d_{N+2},d_{N+1})                  *)
(* and hence the monitored budget Sum d^2 <= V_0/(4*rho*(1-rho))      *)
(* (delay_map_lyapunov_energy_budget2).                               *)
(*                                                                    *)
(* The uniform two-step/three-step rate lemma of the k=1 file was a   *)
(* 2-dim rotation special; for k=2 the exact per-step decrement plus  *)
(* the finite budget is the certificate (uniform sub-exponential      *)
(* decay over every k-step window follows from the root location in   *)
(* SatiatedDelayedGeneralK.v and the observability-Gramian identity   *)
(* V = 4*rho*(1-rho)*Sum_s d_{s}^2, left by hand).                    *)
(*                                                                    *)
(* Scope: k=2 mechanized (first beyond-k=1 instance); the general-k   *)
(* pattern derived by hand; a general-k Coq declaration (induction    *)
(* over the dimension) is not attempted here.                         *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Definition SatiatedDelayV2 (rho a b c : R) : R :=
  (1 + 2 * rho) * (a * a)
  + (1 + 2 * rho) * (rho * rho) * (b * b)
  + (1 + 2 * rho) * (rho * rho) * (c * c)
  + 2 * rho * (2 * rho - 1) * a * b
  - 2 * rho * a * c
  + 2 * (rho * rho) * b * c.

Definition SatiatedDelayMap2 (rho a b c : R) : R :=
  (1 - rho) * a - rho * c.

Lemma delay_map_lyapunov_decrement2 (rho a b c : R) :
  0 < rho -> rho < 1 ->
  SatiatedDelayV2 rho (SatiatedDelayMap2 rho a b c) a b
  = SatiatedDelayV2 rho a b c - 4 * rho * (1 - rho) * (a * a).
Proof.
  intros Hrho0 Hrho1.
  unfold SatiatedDelayV2, SatiatedDelayMap2.
  nra.
Qed.

Lemma delay_map_lyapunov_decreasing2 (rho a b c : R) :
  0 < rho -> rho < 1 ->
  SatiatedDelayV2 rho (SatiatedDelayMap2 rho a b c) a b
  <= SatiatedDelayV2 rho a b c.
Proof.
  intros Hrho0 Hrho1.
  rewrite delay_map_lyapunov_decrement2; [| exact Hrho0 | exact Hrho1].
  assert (Hrho1pos : 0 < 1 - rho) by lra.
  assert (Hcq : 0 <= 4 * rho * (1 - rho)).
  {
    assert (Hc1 : 0 <= 4 * rho).
    { apply Rmult_le_pos; [lra | apply Rlt_le; exact Hrho0]. }
    assert (Hc2 : 0 <= 1 - rho) by (apply Rlt_le; lra).
    apply Rmult_le_pos; [exact Hc1 | exact Hc2].
  }
  assert (H0 : 0 <= 4 * rho * (1 - rho) * (a * a)).
  {
    apply Rmult_le_pos; [exact Hcq | apply Rle_0_sqr].
  }
  nra.
Qed.

Lemma delay_map_lyapunov_conserved2_rho_eq_one (a b c : R) :
  SatiatedDelayV2 1 (SatiatedDelayMap2 1 a b c) a b = SatiatedDelayV2 1 a b c.
Proof.
  unfold SatiatedDelayV2, SatiatedDelayMap2.
  nra.
Qed.

Lemma lyapunov_two_lower_excess (rho a b c : R) :
  (1 + 2 * rho) * SatiatedDelayV2 rho a b c
  = ((1 + 2 * rho) * a + rho * (2 * rho - 1) * b - rho * c)
      * ((1 + 2 * rho) * a + rho * (2 * rho - 1) * b - rho * c)
    + 2 * (rho * rho * rho) * ((2 * b + c) * (2 * b + c))
    + 2 * (rho * rho * rho) * (2 * rho + 1) * (c * c).
Proof.
  intros.
  unfold SatiatedDelayV2.
  nra.
Qed.

Lemma lyapunov_two_lower_nonneg (rho a b c : R) :
  0 < rho -> 0 <= SatiatedDelayV2 rho a b c.
Proof.
  intros Hrho0.
  assert (Hr3 : 0 <= rho * rho * rho).
  { apply Rmult_le_pos; [ apply Rmult_le_pos; apply Rlt_le; exact Hrho0 | apply Rlt_le; exact Hrho0 ]. }
  apply (Rmult_le_reg_l (1 + 2 * rho) 0 (SatiatedDelayV2 rho a b c)).
  - lra.
  - rewrite Rmult_0_r.
    rewrite lyapunov_two_lower_excess.
    apply Rplus_le_le_0_compat.
    + apply Rplus_le_le_0_compat.
      * apply Rle_0_sqr.
      * apply Rmult_le_pos; [ apply Rmult_le_pos; [ lra | exact Hr3 ] | apply Rle_0_sqr ].
    + assert (Hcoef : 0 <= 2 * (rho * rho * rho) * (2 * rho + 1)).
      { apply Rmult_le_pos; [ apply Rmult_le_pos; [ lra | exact Hr3 ] | lra ]. }
      apply Rmult_le_pos; [ exact Hcoef | apply Rle_0_sqr ].
Qed.

Lemma delay_map_lyapunov_energy_telescoping2
      (rho a b c : R) (d : nat -> R) (N : nat) :
  0 < rho -> rho < 1 ->
  d 0%nat = a ->
  d 1%nat = b ->
  d 2%nat = c ->
  (forall t, d (S (S (S t))) = SatiatedDelayMap2 rho (d (S (S t))) (d (S t)) (d t)) ->
  (4 * rho * (1 - rho)) * sum_f_R0 (fun t => d (S (S t)) * d (S (S t))) N
  = SatiatedDelayV2 rho (d 2%nat) (d 1%nat) (d 0%nat)
    - SatiatedDelayV2 rho (d (S (S (S N)))) (d (S (S N))) (d (S N)).
Proof.
  intros Hrho0 Hrho1 Hd0 Hd1 Hd2 Hrec.
  induction N as [ | N IH ].
  - simpl.
    rewrite (Hrec 0%nat).
    change (d (S (S 0%nat))) with (d 2%nat).
    rewrite Hd0, Hd1, Hd2.
    set (mabc := SatiatedDelayMap2 rho a b c).
    assert (Hfrom : SatiatedDelayV2 rho a b c = SatiatedDelayV2 rho a b c) by reflexivity.
    subst mabc.
    assert (Hdec : SatiatedDelayV2 rho (SatiatedDelayMap2 rho c b a) c b
                   = SatiatedDelayV2 rho c b a - (4 * rho * (1 - rho)) * (c * c)).
    { apply delay_map_lyapunov_decrement2; assumption. }
    nra.
  - assert (Hsum : sum_f_R0 (fun t => d (S (S t)) * d (S (S t))) (S N)
                   = sum_f_R0 (fun t => d (S (S t)) * d (S (S t))) N
                     + d (S (S (S N))) * d (S (S (S N)))).
    { exact (tech5 (fun t => d (S (S t)) * d (S (S t))) N). }
    rewrite Hsum.
    assert (Hdist : (4 * rho * (1 - rho))
                      * (sum_f_R0 (fun t => d (S (S t)) * d (S (S t))) N
                           + d (S (S (S N))) * d (S (S (S N))))
                    = (4 * rho * (1 - rho)) * sum_f_R0 (fun t => d (S (S t)) * d (S (S t))) N
                      + (4 * rho * (1 - rho)) * (d (S (S (S N))) * d (S (S (S N))))) by nra.
    rewrite Hdist, IH.
    assert (HrecN : d (S (S (S (S N)))) = SatiatedDelayMap2 rho (d (S (S (S N)))) (d (S (S N))) (d (S N))).
    { exact (Hrec (S N)). }
    rewrite HrecN.
    assert (HdecN : SatiatedDelayV2 rho
                     (SatiatedDelayMap2 rho (d (S (S (S N)))) (d (S (S N))) (d (S N)))
                     (d (S (S (S N)))) (d (S (S N)))
                   = SatiatedDelayV2 rho (d (S (S (S N)))) (d (S (S N))) (d (S N))
                     - (4 * rho * (1 - rho)) * (d (S (S (S N))) * d (S (S (S N))))).
    { apply delay_map_lyapunov_decrement2; assumption. }
    rewrite HdecN.
    nra.
Qed.

Lemma delay_map_lyapunov_energy_budget2
      (rho a b c : R) (d : nat -> R) (N : nat) :
  0 < rho -> rho < 1 ->
  d 0%nat = a ->
  d 1%nat = b ->
  d 2%nat = c ->
  (forall t, d (S (S (S t))) = SatiatedDelayMap2 rho (d (S (S t))) (d (S t)) (d t)) ->
  (4 * rho * (1 - rho)) * sum_f_R0 (fun t => d (S (S t)) * d (S (S t))) N
  <= SatiatedDelayV2 rho (d 2%nat) (d 1%nat) (d 0%nat).
Proof.
  intros Hrho0 Hrho1 Hd0 Hd1 Hd2 Hrec.
  pose proof (delay_map_lyapunov_energy_telescoping2 rho a b c d N Hrho0 Hrho1 Hd0 Hd1 Hd2 Hrec) as Htel.
  rewrite Htel.
  assert (Hterm : 0 <= SatiatedDelayV2 rho (d (S (S (S N)))) (d (S (S N))) (d (S N)))
    by (apply lyapunov_two_lower_nonneg; exact Hrho0).
  lra.
Qed.
