(* ==================================================================== *)
(* FreeEnergyExpansiveNoApproach.v                                      *)
(*                                                                      *)
(* PROPOSICION 24: LA FORMULA DE phi' Y LA RAMA EXPANSIVA (ii) ENTERA.  *)
(*  proposicion24_dphi: a lo largo de dp/dt = b(p) = W_v <C>_w,         *)
(*    d/dt phi(W_q p / T) = (1/T) <C>_w^T W_qv <C>_w, W_qv = W_q W_v.   *)
(*  proposicion24_ii_strict: con lazo expansivo (forma > 0 fuera de 0), *)
(*    phi crece ESTRICTAMENTE en cada paso fuera de los equilibrios,    *)
(*    para todo paso eta > 0.                                           *)
(*  proposicion24_ii_no_approach: con lazo semidefinido positivo,       *)
(*    ninguna orbita que arranque fuera de q_star se le acerca: su      *)
(*    distancia^2 queda >= min(1, (phi(q0) - phi_star)/(sigma + 1)) > 0 *)
(*    para todo t y todo paso. Usa que phi no baja                      *)
(*    (fel_expansive_orbit_never_descends), que phi(q0) > phi_star      *)
(*    fuera del equilibrio (rf_midpoint) y la suavidad cerca de q_star  *)
(*    (rp_smooth): una orbita que se acercara bajaria phi.              *)
(*                                                                      *)
(* ALCANCE. Regiones DADAS.                                             *)
(*                                                                      *)
(* 3 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                           *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Libertad.EquilibriumIsIProjection.
Require Import Libertad.FreeEnergyIsFastLyapunov.
Require Import Libertad.FreeEnergyRecursionConverges.
Require Import Libertad.FreeEnergyFlowConverges.
Require Import Libertad.FreeEnergyPairFlowConverges.

Section Expansive.
Variables (n d : nat) (s : nat -> R) (e : nat -> nat -> R).

Local Notation pr := (fel_pair d).
Local Notation g := (fel_g n d s e).
Local Notation phi := (fel_phi n d s e).
Local Notation dt := (fel_dot d e).

(* La formula de la Proposicion 24: a lo largo de dp/dt = b(p),
   d/dt phi(W_q p / T) = (1/T) <C>_w^T W_qv <C>_w. *)
Theorem proposicion24_dphi (Wq Wv : nat -> nat -> R) (T : R) (p p' : R -> nat -> R) (t : R) :
  0 < T -> rf_solves n d s e Wq Wv T p p' ->
  derivable_pt_lim (fun tau => phi (rc_qof d Wq T (p tau))) t
    (/ T * fel_quad d (rc_mat d Wq Wv) (g (rc_qof d Wq T (p t)))).
Proof.
  intros HT Hsol.
  pose proof (rf_dphi n d s e (fun tau => rc_qof d Wq T (p tau))
                (fun tau j => rc_Kv d (rf_Kq d Wq Wv T) (g (rc_qof d Wq T (p tau))) j) t
                (fun j Hj => rf_query_solves n d s e Wq Wv T p p' HT Hsol t j Hj)) as H.
  cbv beta in H. set (G := g (rc_qof d Wq T (p t))) in *.
  assert (E : pr (fun j => rc_Kv d (rf_Kq d Wq Wv T) G j) G = / T * fel_quad d (rc_mat d Wq Wv) G).
  { rewrite rf_pr_sym. unfold fel_quad, fel_pair, rc_Kv, rf_Kq. rewrite <- mej_sum_scal.
    apply mej_sum_ext. intros j _.
    rewrite (mej_sum_ext (fun k => rc_mat d Wq Wv j k / T * G k) (fun k => / T * (rc_mat d Wq Wv j k * G k)))
      by (intros; unfold Rdiv; ring).
    rewrite mej_sum_scal. ring. }
  rewrite E in H. exact H.
Qed.

(* PROPOSICION 24(ii): con lazo expansivo, phi crece ESTRICTAMENTE en cada paso fuera de los
   equilibrios, para todo paso eta > 0 ... *)
Theorem proposicion24_ii_strict (K : nat -> nat -> R) (eta : R) (q : nat -> R) :
  0 < eta -> (forall v, (exists j, (j <= d)%nat /\ v j <> 0) -> 0 < fel_quad d K v) ->
  (exists j, (j <= d)%nat /\ g q j <> 0) ->
  phi q < phi (fel_step n d s e K eta q).
Proof.
  intros Heta HK Hg. pose proof (fel_ascent n d s e q (fel_step n d s e K eta q)) as H.
  rewrite fel_step_pair in H. pose proof (HK (g q) Hg).
  assert (0 < eta * fel_quad d K (g q)) by (apply Rmult_lt_0_compat; lra). lra.
Qed.

(* ... y ninguna orbita que arranque fuera de q_star se le acerca: su distancia queda acotada
   por debajo, uniformemente en t, por min(1, (phi(q0) - phi_star)/(sigma + 1)) > 0. *)
Theorem proposicion24_ii_no_approach (K : nat -> nat -> R) (eta R2 rho : R) (q0 qs : nat -> R) :
  0 <= eta -> (forall v, 0 <= fel_quad d K v) ->
  (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  0 < rho -> rc_adm n d e rho ->
  (forall j, (j <= d)%nat -> g qs j = 0) ->
  0 < pr (fun j => q0 j - qs j) (fun j => q0 j - qs j) ->
  exists m, 0 < m /\ forall t,
    m <= pr (fun j => fel_orbit n d s e K eta q0 t j - qs j) (fun j => fel_orbit n d s e K eta q0 t j - qs j).
Proof.
  intros Heta HK HR Hrho Hadm Hqs H0.
  assert (HR0 : 0 <= R2).
  { pose proof (rc_pr_nonneg d (e 0%nat)). pose proof (HR 0%nat (Nat.le_0_l n)). lra. }
  set (E0 := phi q0 - phi qs).
  (* E0 > 0 by the midpoint bound at q0 *)
  destruct (rf_valence n d s e qs q0 rho E0 R2 Hrho Hadm HR ltac:(unfold E0; lra)) as [HL0 HxL].
  pose proof (rf_midpoint n d s e qs q0 _ rho Hqs HL0 Hrho Hadm HxL) as Hmid.
  pose proof (rf_nu_pos n d s e qs rho (rf_L n d s e qs rho E0 R2) Hrho) as Hnu.
  assert (HE0 : 0 < E0).
  { assert (0 < rf_nu n d s e qs rho (rf_L n d s e qs rho E0 R2) * pr (fun j => q0 j - qs j) (fun j => q0 j - qs j))
      by (apply Rmult_lt_0_compat; lra). unfold E0. lra. }
  set (sig := exp (sqrt 1 * sqrt R2) * R2).
  assert (Hsig : 0 <= sig) by (unfold sig; apply Rmult_le_pos; [left; apply exp_pos | lra]).
  exists (Rmin 1 (E0 / (sig + 1))). split.
  { apply Rmin_glb_lt; [lra | apply Rdiv_lt_0_compat; lra]. }
  intro t. set (qt := fel_orbit n d s e K eta q0 t).
  set (Pt := pr (fun j => qt j - qs j) (fun j => qt j - qs j)).
  pose proof (fel_expansive_orbit_never_descends n d s e K eta q0 Heta HK t) as Hup. fold qt in Hup.
  destruct (Rle_lt_dec Pt 1) as [Hle | Hgt]; [| apply (Rle_trans _ 1); [apply Rmin_l | lra]].
  apply (Rle_trans _ (E0 / (sig + 1))); [apply Rmin_r |].
  pose proof (rc_pr_nonneg d (fun j => qt j - qs j)) as HP0. fold Pt in HP0.
  destruct (rp_valence_from_dist n d e (fun j => qt j - qs j) 1 R2 ltac:(lra) ltac:(fold Pt; lra) HR) as [HLt HxLt].
  pose proof (rp_smooth n d s e qs qt _ R2 Hqs HR HLt HxLt) as Hs. fold Pt in Hs. fold sig in Hs.
  assert (Hst : E0 <= sig * Pt) by (unfold E0; lra).
  assert (sig * Pt <= (sig + 1) * Pt) by (apply Rmult_le_compat_r; lra).
  apply (Rmult_le_reg_l (sig + 1)); [lra |].
  replace ((sig + 1) * (E0 / (sig + 1))) with E0 by (field; lra). lra.
Qed.

End Expansive.
