(* ==================================================================== *)
(* FreeEnergyPairFlowConverges.v                                        *)
(*                                                                      *)
(* PROPOSICION 24(iv): LA COPIA LENTA NO ROMPE LA ESTABILIDAD GLOBAL.   *)
(* Con la auto-destilacion de 2.2 en tiempo continuo,                   *)
(*   dp/dt = lam (p' - p) + W_v <C>_w,   dp'/dt = beta (p - p'),        *)
(* lazo W_qv = W_q W_v disipativo, W_q invertible, regiones admisibles  *)
(* y un equilibrio p_star, el par (p_star, p_star) es GLOBALMENTE       *)
(* ASINTOTICAMENTE ESTABLE para todo lam >= 0 y todo beta > 0, con tasa *)
(* exponencial. Las soluciones se dan como hipotesis (rp_state_solves); *)
(* su existencia (Picard) no esta aca.                                  *)
(*                                                                      *)
(* Sin LaSalle ni compacidad. En la consulta (q = W_q p/T, r = W_q p'/T)*)
(* la funcion del paper, V = (phi(q) - phi_star) + (lam/beta)           *)
(* (phi(r) - phi_star), cumple                                          *)
(*   dV/dt = g^T K g - lam <q - r, g(q) - g(r)> <= -kappa |g(q)|^2      *)
(* en TODO punto: la monotonia del campo (fel_centroid_monotone) es     *)
(* global. Eso deja a q en el subnivel de V(0). La distancia de la      *)
(* copia, D = |r - q_star|^2, cumple dD/dt <= -beta D + beta |q-q_star|^2*)
(* (rp_dsq), asi que queda acotada; y en la region acotada vale la      *)
(* SUAVIDAD phi(r) - phi_star <= e^L R_C^2 D (rp_smooth, desde          *)
(* e^x - 1 - x <= x(e^x - 1) <= e^L x^2, rp_exp_upper). Con             *)
(* W = V + k D, k = kappa nu^2/(8 beta):                                *)
(*   dW/dt <= -(kappa/2)|g|^2 - k beta D <= -c W.                       *)
(*  rp_pair_converges: W(t) <= W(0) e^(-c t), y de ahi las distancias.  *)
(*  rp_pair_attractive / rp_pair_stable: atraccion global con tasa y    *)
(*    estabilidad de Lyapunov uniforme, en la consulta.                 *)
(*  rp_query_solves: la consulta de una solucion del estado resuelve    *)
(*    el sistema de la consulta, con K = W_q W_v / T.                   *)
(*  proposicion24_iv_flow: las dos cosas EN EL ESTADO (p, p').          *)
(*  rp_pm_pair_converges: no vacuidad de las hipotesis (regiones +1 y   *)
(*    -1, lazo -1, lam = beta = 1).                                     *)
(*                                                                      *)
(* ALCANCE. Regiones DADAS (un jugador, el otro congelado). El mapa     *)
(* acoplado F, con las copias de los dos jugadores vivas, no esta aca.  *)
(*                                                                      *)
(* 17 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                          *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Libertad.EquilibriumIsIProjection.
Require Import Libertad.FreeEnergyIsFastLyapunov.
Require Import Libertad.FreeEnergyRecursionConverges.
Require Import Libertad.FreeEnergyFlowConverges.

(* e^x - 1 - x <= e^L x^2 en |x| <= L, sin derivadas: las dos mitades son e^y >= 1 + y. *)
Lemma rp_exp_upper (x L : R) : 0 <= L -> Rabs x <= L -> exp x - 1 - x <= exp L * (x * x).
Proof.
  intros HL Hx.
  assert (H1 : exp x - 1 - x <= x * (exp x - 1)).
  { pose proof (exp_ineq1_le (- x)) as E. pose proof (exp_pos x) as Hp.
    assert (Hm : exp x * (1 + - x) <= exp x * exp (- x)) by (apply Rmult_le_compat_l; lra).
    rewrite <- exp_plus in Hm. replace (x + - x) with 0 in Hm by ring. rewrite exp_0 in Hm. nra. }
  assert (HeL : 1 <= exp L) by (pose proof (exp_ineq1_le L); lra).
  assert (H2 : x * (exp x - 1) <= exp L * (x * x)).
  { destruct (Rle_lt_dec 0 x) as [Hp | Hn].
    - pose proof (exp_ineq1_le (- x)) as E. pose proof (exp_pos x) as Hex.
      assert (Hm : exp x * (1 + - x) <= exp x * exp (- x)) by (apply Rmult_le_compat_l; lra).
      rewrite <- exp_plus in Hm. replace (x + - x) with 0 in Hm by ring. rewrite exp_0 in Hm.
      assert (Ee : exp x * (1 + - x) = exp x - x * exp x) by ring.
      assert (Hxe : exp x - 1 <= x * exp x) by lra.
      assert (Hle : exp x <= exp L).
      { apply rc_exp_mono. rewrite Rabs_right in Hx by lra. exact Hx. }
      assert (x * (exp x - 1) <= x * (x * exp x)) by (apply Rmult_le_compat_l; lra).
      assert (x * x * exp x <= x * x * exp L) by (apply Rmult_le_compat_l; [nra | exact Hle]).
      replace (x * (x * exp x)) with (x * x * exp x) in * by ring.
      replace (exp L * (x * x)) with (x * x * exp L) by ring. lra.
    - pose proof (exp_ineq1_le x) as E. pose proof (exp_pos x) as Hex.
      assert (Hx1 : exp x <= 1) by (rewrite <- exp_0; apply rc_exp_mono; lra).
      assert (H0 : 0 <= (- x) * (1 - exp x)) by (apply Rmult_le_pos; lra).
      assert (H3 : (- x) * (1 - exp x) <= (- x) * (- x)) by (apply Rmult_le_compat_l; lra).
      assert (x * x <= exp L * (x * x)) by (assert (0 <= x * x) by nra; nra).
      replace (x * (exp x - 1)) with ((- x) * (1 - exp x)) by ring.
      replace ((- x) * (- x)) with (x * x) in H3 by ring. lra. }
  lra.
Qed.

Section Pair.
Variables (n d : nat) (s : nat -> R) (e : nat -> nat -> R).

Local Notation pr := (fel_pair d).
Local Notation g := (fel_g n d s e).
Local Notation w := (fel_w n d s e).
Local Notation phi := (fel_phi n d s e).
Local Notation dt := (fel_dot d e).

(* SUAVIDAD en la region: phi(r) - phi_star <= e^L R_C^2 |r - q_star|^2. *)
Lemma rp_smooth (qs r : nat -> R) (L R2 : R) :
  (forall j, (j <= d)%nat -> g qs j = 0) -> (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  0 <= L -> (forall i, (i <= n)%nat -> Rabs (dt (fun j => r j - qs j) i) <= L) ->
  phi r - phi qs <= exp L * R2 * pr (fun j => r j - qs j) (fun j => r j - qs j).
Proof.
  intros Hqs HR HL HxL. set (u := fun j => r j - qs j). set (x := dt u).
  set (S := sum_f_R0 (fun k => w qs k * exp (x k)) n).
  assert (HS : 0 < S) by (apply mej_sum_pos; intros; apply Rmult_lt_0_compat; [apply fel_w_pos | apply exp_pos]).
  assert (Hphi : phi r - phi qs = ln S).
  { unfold fel_phi. rewrite (fel_Z_shift n d s e qs r). fold u. fold x. fold S.
    pose proof (mej_Z_pos n (mej_logit d s e qs)). rewrite ln_mult by lra. ring. }
  rewrite Hphi. pose proof (mej_ln_le S HS) as Hln.
  assert (H0 : sum_f_R0 (fun k => w qs k * x k) n = 0).
  { unfold x. rewrite (fel_mean_dot n d s e qs u). apply rc_pair_zero. exact Hqs. }
  assert (HS1 : S - 1 = sum_f_R0 (fun k => w qs k * (exp (x k) - 1 - x k)) n).
  { assert (E : sum_f_R0 (fun k => w qs k * (exp (x k) - 1 - x k)) n
                = sum_f_R0 (fun k => w qs k * exp (x k)) n + (-1) * sum_f_R0 (w qs) n
                  + (-1) * sum_f_R0 (fun k => w qs k * x k) n).
    { rewrite <- !mej_sum_scal, <- !mej_sum_add. apply mej_sum_ext. intros; ring. }
    rewrite (fel_w_sum n d s e qs), H0 in E. fold S in E. lra. }
  assert (HR0 : 0 <= R2).
  { pose proof (rc_pr_nonneg d (e 0%nat)). pose proof (HR 0%nat (Nat.le_0_l n)). lra. }
  assert (Hb : sum_f_R0 (fun k => w qs k * (exp (x k) - 1 - x k)) n
               <= sum_f_R0 (fun k => (exp L * R2 * pr u u) * w qs k) n).
  { apply mej_sum_le. intros k Hk. rewrite (Rmult_comm (exp L * R2 * pr u u)).
    apply Rmult_le_compat_l; [left; apply fel_w_pos |].
    apply (Rle_trans _ (exp L * (x k * x k))); [apply rp_exp_upper; [exact HL | apply HxL; exact Hk] |].
    pose proof (rc_cs d u (e k)) as HCS. rewrite <- rc_dot_is_pair in HCS. fold x in HCS.
    pose proof (rc_pr_nonneg d u). pose proof (rc_pr_nonneg d (e k)). pose proof (HR k Hk).
    assert (pr u u * pr (e k) (e k) <= pr u u * R2) by (apply Rmult_le_compat_l; lra).
    assert (exp L * (x k * x k) <= exp L * (pr u u * R2)) by (apply Rmult_le_compat_l; [left; apply exp_pos | lra]).
    replace (exp L * R2 * pr u u) with (exp L * (pr u u * R2)) by ring. lra. }
  rewrite mej_sum_scal, (fel_w_sum n d s e qs), Rmult_1_r in Hb. lra.
Qed.

(* d/dt |r(t) - q_star|^2 = 2 <r(t) - q_star, r'(t)>. *)
Lemma rp_dsq (qs : nat -> R) (r r' : R -> nat -> R) (t : R) :
  (forall j, (j <= d)%nat -> derivable_pt_lim (fun tau => r tau j) t (r' t j)) ->
  derivable_pt_lim (fun tau => pr (fun j => r tau j - qs j) (fun j => r tau j - qs j)) t
    (2 * pr (fun j => r t j - qs j) (r' t)).
Proof.
  intro Hd. unfold fel_pair.
  assert (H : derivable_pt_lim (fun tau => sum_f_R0 (fun j => (r tau j - qs j) * (r tau j - qs j)) d) t
                (sum_f_R0 (fun j => r' t j * (r t j - qs j) + (r t j - qs j) * r' t j) d)).
  { apply (rf_dsum (fun j tau => (r tau j - qs j) * (r tau j - qs j))
                   (fun j tau => r' tau j * (r tau j - qs j) + (r tau j - qs j) * r' tau j)).
    intros j Hj.
    pose proof (rf_dminus_const (fun tau => r tau j) (qs j) t (r' t j) (Hd j Hj)) as H1.
    exact (derivable_pt_lim_mult _ _ t _ _ H1 H1). }
  replace (2 * sum_f_R0 (fun j => (r t j - qs j) * r' t j) d)
    with (sum_f_R0 (fun j => r' t j * (r t j - qs j) + (r t j - qs j) * r' t j) d).
  - exact H.
  - rewrite <- mej_sum_scal. apply mej_sum_ext. intros; ring.
Qed.

Lemma rp_pr_lin (a : R) (u v z : nat -> R) :
  pr (fun j => a * u j + v j) z = a * pr u z + pr v z.
Proof. unfold fel_pair. rewrite <- mej_sum_scal, <- mej_sum_add. apply mej_sum_ext. intros; ring. Qed.

Lemma rp_pr_sub (u v z : nat -> R) :
  pr (fun j => u j - v j) z = pr u z - pr v z.
Proof.
  unfold fel_pair. rewrite (mej_sum_ext _ (fun j => u j * z j + (-1) * (v j * z j))) by (intros; ring).
  rewrite mej_sum_add, mej_sum_scal. ring.
Qed.

Lemma rp_pr_subr (u v z : nat -> R) :
  pr z (fun j => u j - v j) = pr z u - pr z v.
Proof. rewrite (rf_pr_sym d z), rp_pr_sub, (rf_pr_sym d u), (rf_pr_sym d v). reflexivity. Qed.

Lemma rp_pr_scal (a : R) (u z : nat -> R) : pr (fun j => a * u j) z = a * pr u z.
Proof. unfold fel_pair. rewrite <- mej_sum_scal. apply mej_sum_ext. intros; ring. Qed.

(* Constantes del par. *)
Definition rp_nu (qs : nat -> R) (rho Eb R2 : R) : R := rf_nu n d s e qs rho (rf_L n d s e qs rho Eb R2).
Definition rp_k (kappa nu beta : R) : R := kappa * (nu * nu) / (8 * beta).
Definition rp_sigma (Db R2 : R) : R := exp (sqrt Db * sqrt R2) * R2.
Definition rp_c (kappa nu beta mu sigma k : R) : R := Rmin (kappa * nu / 2) (k * beta / (mu * sigma + k)).

(* PROPOSICION 24(iv), EN LA CONSULTA: dq/dt = lam (r - q) + K g(q), dr/dt = beta (q - r).
   W = (phi(q) - phi_star) + (lam/beta)(phi(r) - phi_star) + k |r - q_star|^2 decae como e^(-c t). *)
Theorem rp_pair_converges (K : nat -> nat -> R) (kappa R2 rho lam beta Eb Db : R)
    (q q' r r' : R -> nat -> R) (qs : nat -> R) :
  (forall t j, (j <= d)%nat -> derivable_pt_lim (fun tau => q tau j) t (q' t j)) ->
  (forall t j, (j <= d)%nat -> derivable_pt_lim (fun tau => r tau j) t (r' t j)) ->
  (forall t j, (j <= d)%nat -> q' t j = lam * (r t j - q t j) + rc_Kv d K (g (q t)) j) ->
  (forall t j, (j <= d)%nat -> r' t j = beta * (q t j - r t j)) ->
  0 <= lam -> 0 < beta ->
  0 < kappa -> (forall v, fel_quad d K v <= - kappa * pr v v) ->
  (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  0 < rho -> rc_adm n d e rho ->
  (forall j, (j <= d)%nat -> g qs j = 0) ->
  (phi (q 0) - phi qs) + lam / beta * (phi (r 0) - phi qs) <= Eb ->
  pr (fun j => r 0 j - qs j) (fun j => r 0 j - qs j) <= Db ->
  4 * Eb / rp_nu qs rho Eb R2 <= Db ->
  forall t, 0 <= t ->
    let nu := rp_nu qs rho Eb R2 in
    let k := rp_k kappa nu beta in
    let c := rp_c kappa nu beta (lam / beta) (rp_sigma Db R2) k in
    let W0 := (phi (q 0) - phi qs) + lam / beta * (phi (r 0) - phi qs)
              + k * pr (fun j => r 0 j - qs j) (fun j => r 0 j - qs j) in
    nu * pr (fun j => q t j - qs j) (fun j => q t j - qs j) <= 4 * W0 * exp (- c * t) /\
    k * pr (fun j => r t j - qs j) (fun j => r t j - qs j) <= W0 * exp (- c * t).
Proof.
  intros Hdq Hdr Hoq Hor Hlam Hbeta Hk HK HR Hrho Hadm Hqs HV0 HD0 HDb t Ht nu k c W0.
  set (mu := lam / beta).
  assert (Hmu : 0 <= mu) by (unfold mu; apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra]).
  assert (Hmub : mu * beta = lam) by (unfold mu; field; lra).
  assert (Hnu : 0 < nu) by (apply rf_nu_pos; exact Hrho).
  assert (Hkp : 0 < k) by (unfold k, rp_k; apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat; [lra | nra] | lra]).
  assert (HR0 : 0 <= R2).
  { pose proof (rc_pr_nonneg d (e 0%nat)). pose proof (HR 0%nat (Nat.le_0_l n)). lra. }
  set (sigma := rp_sigma Db R2).
  assert (Hsig : 0 <= sigma) by (unfold sigma, rp_sigma; apply Rmult_le_pos; [left; apply exp_pos | exact HR0]).
  assert (Hc : 0 < c).
  { unfold c, rp_c. apply Rmin_glb_lt.
    - apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat |]; lra.
    - apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat; lra |].
      assert (0 <= mu * sigma) by (apply Rmult_le_pos; lra). fold sigma. fold mu. lra. }
  set (Eq := fun tau => phi (q tau) - phi qs).
  set (Er := fun tau => phi (r tau) - phi qs).
  set (D := fun tau => pr (fun j => r tau j - qs j) (fun j => r tau j - qs j)).
  set (Pq := fun tau => pr (fun j => q tau j - qs j) (fun j => q tau j - qs j)).
  set (G := fun tau => pr (g (q tau)) (g (q tau))).
  assert (HEq0 : forall tau, 0 <= Eq tau) by (intro; unfold Eq; pose proof (fel_equilibrium_is_global_min n d s e qs (q tau) Hqs); lra).
  assert (HEr0 : forall tau, 0 <= Er tau) by (intro; unfold Er; pose proof (fel_equilibrium_is_global_min n d s e qs (r tau) Hqs); lra).
  assert (HD0' : forall tau, 0 <= D tau) by (intro; apply rc_pr_nonneg).
  assert (HG0 : forall tau, 0 <= G tau) by (intro; apply rc_pr_nonneg).
  (* V and its derivative *)
  set (V := fun tau => Eq tau + mu * Er tau).
  set (V' := fun tau => pr (q' tau) (g (q tau)) + mu * pr (r' tau) (g (r tau))).
  assert (HdV : forall tau, derivable_pt_lim V tau (V' tau)).
  { intro tau. unfold V, V', Eq, Er.
    apply derivable_pt_lim_plus.
    - apply rf_dminus_const. apply rf_dphi. intros; apply Hdq; assumption.
    - apply rf_dconst_mul. apply rf_dminus_const. apply rf_dphi. intros; apply Hdr; assumption. }
  assert (HV'G : forall tau, V' tau <= - kappa * G tau).
  { intro tau. unfold V', G.
    assert (E1 : pr (q' tau) (g (q tau)) = lam * pr (fun j => r tau j - q tau j) (g (q tau)) + fel_quad d K (g (q tau))).
    { rewrite (rf_pr_sym d (q' tau)). unfold fel_quad, fel_pair.
      rewrite (mej_sum_ext (fun j => g (q tau) j * q' tau j)
                 (fun j => lam * ((r tau j - q tau j) * g (q tau) j) + g (q tau) j * rc_Kv d K (g (q tau)) j)).
      - rewrite mej_sum_add, mej_sum_scal. reflexivity.
      - intros j Hj. rewrite (Hoq tau j Hj). ring. }
    assert (E2 : mu * pr (r' tau) (g (r tau)) = lam * pr (fun j => q tau j - r tau j) (g (r tau))).
    { unfold fel_pair. rewrite <- Hmub, <- !mej_sum_scal. apply mej_sum_ext. intros j Hj. rewrite (Hor tau j Hj). ring. }
    rewrite E1, E2.
    pose proof (fel_centroid_monotone n d s e (q tau) (r tau)) as Hm.
    rewrite rp_pr_subr in Hm.
    assert (Hflip : pr (fun j => r tau j - q tau j) (g (q tau)) = - pr (fun j => q tau j - r tau j) (g (q tau)))
      by apply rc_pair_flip.
    rewrite Hflip.
    assert (0 <= lam * (pr (fun j => q tau j - r tau j) (g (q tau)) - pr (fun j => q tau j - r tau j) (g (r tau))))
      by (apply Rmult_le_pos; lra).
    pose proof (HK (g (q tau))). lra. }
  assert (HV'0 : forall tau, 0 <= tau -> V' tau <= 0).
  { intros tau _. pose proof (HV'G tau). pose proof (HG0 tau). assert (0 <= kappa * G tau) by (apply Rmult_le_pos; lra). lra. }
  assert (HVmono : forall tau, 0 <= tau -> V tau <= V 0) by (apply rf_nonincr with V'; assumption).
  assert (HV0' : V 0 <= Eb) by exact HV0.
  assert (HEqb : forall tau, 0 <= tau -> Eq tau <= Eb).
  { intros tau Htau. pose proof (HVmono tau Htau). pose proof (HEr0 tau).
    assert (0 <= mu * Er tau) by (apply Rmult_le_pos; lra). unfold V in *. lra. }
  (* q stays in the region of Eb *)
  assert (HqReg : forall tau, 0 <= tau ->
            0 <= rf_L n d s e qs rho Eb R2 /\
            forall i, (i <= n)%nat -> Rabs (dt (fun j => q tau j - qs j) i) <= rf_L n d s e qs rho Eb R2).
  { intros tau Htau. apply rf_valence; try assumption. exact (HEqb tau Htau). }
  assert (HPG : forall tau, 0 <= tau -> nu * Pq tau <= 4 * Eq tau /\ nu * Eq tau <= G tau).
  { intros tau Htau. destruct (HqReg tau Htau) as [HL0 HxL]. split.
    - apply (rf_midpoint n d s e qs (q tau) _ rho Hqs HL0 Hrho Hadm HxL).
    - apply (rf_grad_dominates n d s e qs (q tau) _ rho Hqs HL0 Hrho Hadm HxL). }
  (* D' <= -beta D + beta Pq *)
  set (D' := fun tau => 2 * pr (fun j => r tau j - qs j) (r' tau)).
  assert (HdD : forall tau, derivable_pt_lim D tau (D' tau)).
  { intro tau. apply rp_dsq. intros; apply Hdr; assumption. }
  assert (HD'b : forall tau, D' tau <= - beta * D tau + beta * Pq tau).
  { intro tau. unfold D', D, Pq.
    set (a := fun j => r tau j - qs j). set (b := fun j => q tau j - qs j).
    assert (E3 : pr a (r' tau) = beta * (pr a b - pr a a)).
    { unfold fel_pair.
      rewrite (mej_sum_ext (fun j => a j * r' tau j) (fun j => beta * (a j * b j) + (- beta) * (a j * a j))).
      - rewrite mej_sum_add, !mej_sum_scal. ring.
      - intros j Hj. rewrite (Hor tau j Hj). unfold a, b. ring. }
    rewrite E3. pose proof (rc_amgm d a b) as Hab.
    assert (beta * (2 * pr a b) <= beta * (pr a a + pr b b)) by (apply Rmult_le_compat_l; lra).
    lra. }
  (* D stays below Db *)
  assert (HDbound : forall tau, 0 <= tau -> D tau <= Db).
  { set (hD := fun tau => (D tau - Db) * exp (tau * beta)).
    set (hD' := fun tau => D' tau * exp (tau * beta) + (D tau - Db) * (exp (tau * beta) * (1 * beta))).
    assert (Hdh : forall tau, derivable_pt_lim hD tau (hD' tau)).
    { intro tau. unfold hD, hD'.
      assert (Hlin : derivable_pt_lim (fun s0 => s0 * beta) tau (1 * beta)) by (apply rf_dmul_const; apply derivable_pt_lim_id).
      pose proof (derivable_pt_lim_comp (fun s0 => s0 * beta) exp tau _ _ Hlin (derivable_pt_lim_exp (tau * beta))) as Hex.
      pose proof (rf_dminus_const D Db tau (D' tau) (HdD tau)) as H1.
      exact (derivable_pt_lim_mult _ _ tau _ _ H1 Hex). }
    assert (Hh'0 : forall tau, 0 <= tau -> hD' tau <= 0).
    { intros tau Htau. unfold hD'. pose proof (HD'b tau). destruct (HPG tau Htau) as [HP _].
      pose proof (HVmono tau Htau) as HVm.
      pose proof (HEqb tau Htau) as HEqb'.
      assert (HPb : Pq tau <= Db).
      { assert (Hnu' : nu * Pq tau <= 4 * Eb) by lra.
        apply (Rle_trans _ (4 * Eb / nu)); [| exact HDb].
        apply (Rmult_le_reg_l nu); [exact Hnu |]. replace (nu * (4 * Eb / nu)) with (4 * Eb) by (field; lra). exact Hnu'. }
      pose proof (exp_pos (tau * beta)) as Hx.
      replace (D' tau * exp (tau * beta) + (D tau - Db) * (exp (tau * beta) * (1 * beta)))
        with ((D' tau + beta * (D tau - Db)) * exp (tau * beta)) by ring.
      assert (D' tau + beta * (D tau - Db) <= 0).
      { assert (beta * Pq tau <= beta * Db) by (apply Rmult_le_compat_l; lra). lra. }
      assert ((D' tau + beta * (D tau - Db)) * exp (tau * beta) <= 0 * exp (tau * beta)) by (apply Rmult_le_compat_r; lra).
      lra. }
    intros tau Htau. pose proof (rf_nonincr hD hD' Hdh Hh'0 tau Htau) as Hh.
    unfold hD in Hh. replace (0 * beta) with 0 in Hh by ring. rewrite exp_0, Rmult_1_r in Hh.
    assert (D 0 - Db <= 0) by (unfold D; lra).
    pose proof (exp_pos (tau * beta)).
    destruct (Rle_lt_dec (D tau) Db) as [Hok | Hbad]; [exact Hok |].
    assert (0 < (D tau - Db) * exp (tau * beta)) by (apply Rmult_lt_0_compat; lra). lra. }
  (* r in its region, and smoothness *)
  assert (HEr_s : forall tau, 0 <= tau -> Er tau <= sigma * D tau).
  { intros tau Htau. unfold Er, D, sigma, rp_sigma.
    replace (exp (sqrt Db * sqrt R2) * R2 * pr (fun j => r tau j - qs j) (fun j => r tau j - qs j))
      with (exp (sqrt Db * sqrt R2) * R2 * pr (fun j => r tau j - qs j) (fun j => r tau j - qs j)) by ring.
    apply rp_smooth; try assumption.
    - apply Rmult_le_pos; apply sqrt_pos.
    - intros i Hi. set (u := fun j => r tau j - qs j).
      pose proof (rc_cs d u (e i)) as HCS. rewrite <- rc_dot_is_pair in HCS.
      pose proof (HDbound tau Htau) as HDt. unfold D in HDt. fold u in HDt.
      pose proof (rc_pr_nonneg d u) as Hu0. pose proof (rc_pr_nonneg d (e i)) as He0.
      assert (HDb0 : 0 <= Db) by lra.
      assert (Hsq : dt u i * dt u i <= (sqrt Db * sqrt R2) * (sqrt Db * sqrt R2)).
      { replace ((sqrt Db * sqrt R2) * (sqrt Db * sqrt R2)) with ((sqrt Db * sqrt Db) * (sqrt R2 * sqrt R2)) by ring.
        rewrite !sqrt_sqrt by lra. apply (Rle_trans _ _ _ HCS). apply Rmult_le_compat; try lra. apply HR; exact Hi. }
      assert (0 <= sqrt Db * sqrt R2) by (apply Rmult_le_pos; apply sqrt_pos).
      set (y := dt u i) in *. set (Lr := sqrt Db * sqrt R2) in *.
      destruct (Rle_lt_dec 0 y) as [Hy | Hy].
      + rewrite Rabs_right by lra. nra.
      + rewrite Rabs_left by lra. nra. }
  (* W = V + k D, W' <= - c W *)
  set (W := fun tau => V tau + k * D tau).
  set (W' := fun tau => V' tau + k * D' tau).
  assert (HdW : forall tau, derivable_pt_lim W tau (W' tau)).
  { intro tau. unfold W, W'. apply derivable_pt_lim_plus; [apply HdV | apply rf_dconst_mul; apply HdD]. }
  assert (HW'c : forall tau, 0 <= tau -> W' tau <= - c * W tau).
  { intros tau Htau. unfold W', W, V.
    destruct (HPG tau Htau) as [HP HEG].
    pose proof (HV'G tau). pose proof (HD'b tau). pose proof (HEr_s tau Htau).
    pose proof (HG0 tau). pose proof (HD0' tau). pose proof (HEq0 tau).
    assert (HPG2 : nu * nu * Pq tau <= 4 * G tau).
    { assert (nu * (nu * Pq tau) <= nu * (4 * Eq tau)) by (apply Rmult_le_compat_l; lra). lra. }
    assert (Hkb : k * beta * 4 = kappa * (nu * nu) / 2) by (unfold k, rp_k; field; lra).
    assert (HkD' : k * D' tau <= - k * beta * D tau + kappa / 2 * G tau).
    { assert (k * D' tau <= k * (- beta * D tau + beta * Pq tau)) by (apply Rmult_le_compat_l; lra).
      assert (k * beta * (nu * nu * Pq tau) <= k * beta * (4 * G tau)) by (apply Rmult_le_compat_l; [apply Rmult_le_pos; lra | lra]).
      assert (k * beta * Pq tau * (nu * nu) <= kappa * (nu * nu) / 2 * G tau) by (rewrite <- Hkb; nra).
      assert (Hnn : 0 < nu * nu) by nra.
      assert (k * beta * Pq tau <= kappa / 2 * G tau).
      { apply (Rmult_le_reg_r (nu * nu)); [exact Hnn |].
        replace (kappa / 2 * G tau * (nu * nu)) with (kappa * (nu * nu) / 2 * G tau) by (field; lra). lra. }
      lra. }
    assert (HWle : Eq tau + mu * Er tau + k * D tau <= G tau / nu + (mu * sigma + k) * D tau).
    { assert (Eq tau <= G tau / nu).
      { apply (Rmult_le_reg_l nu); [exact Hnu |]. replace (nu * (G tau / nu)) with (G tau) by (field; lra). lra. }
      assert (mu * Er tau <= mu * (sigma * D tau)) by (apply Rmult_le_compat_l; lra). lra. }
    assert (Hc1 : c <= kappa * nu / 2) by (unfold c, rp_c; apply Rmin_l).
    assert (Hc2 : c <= k * beta / (mu * sigma + k)) by (unfold c, rp_c; fold sigma; unfold mu; apply Rmin_r).
    assert (Hms : 0 < mu * sigma + k) by (assert (0 <= mu * sigma) by (apply Rmult_le_pos; lra); lra).
    assert (HcG : c * (G tau / nu) <= kappa / 2 * G tau).
    { assert (c * (G tau / nu) <= kappa * nu / 2 * (G tau / nu))
        by (apply Rmult_le_compat_r; [apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra] | lra]).
      replace (kappa * nu / 2 * (G tau / nu)) with (kappa / 2 * G tau) in H5 by (field; lra). lra. }
    assert (HcD : c * ((mu * sigma + k) * D tau) <= k * beta * D tau).
    { assert (c * (mu * sigma + k) <= k * beta).
      { apply (Rle_trans _ (k * beta / (mu * sigma + k) * (mu * sigma + k))).
        - apply Rmult_le_compat_r; lra.
        - right. field. lra. }
      replace (c * ((mu * sigma + k) * D tau)) with (c * (mu * sigma + k) * D tau) by ring.
      apply Rmult_le_compat_r; lra. }
    assert (c * (Eq tau + mu * Er tau + k * D tau) <= c * (G tau / nu + (mu * sigma + k) * D tau))
      by (apply Rmult_le_compat_l; lra).
    lra. }
  (* Gronwall *)
  set (hW := fun tau => W tau * exp (tau * c)).
  set (hW' := fun tau => W' tau * exp (tau * c) + W tau * (exp (tau * c) * (1 * c))).
  assert (HdhW : forall tau, derivable_pt_lim hW tau (hW' tau)).
  { intro tau. unfold hW, hW'.
    assert (Hlin : derivable_pt_lim (fun s0 => s0 * c) tau (1 * c)) by (apply rf_dmul_const; apply derivable_pt_lim_id).
    pose proof (derivable_pt_lim_comp (fun s0 => s0 * c) exp tau _ _ Hlin (derivable_pt_lim_exp (tau * c))) as Hex.
    exact (derivable_pt_lim_mult _ _ tau _ _ (HdW tau) Hex). }
  assert (HhW'0 : forall tau, 0 <= tau -> hW' tau <= 0).
  { intros tau Htau. unfold hW'. pose proof (HW'c tau Htau). pose proof (exp_pos (tau * c)).
    replace (W' tau * exp (tau * c) + W tau * (exp (tau * c) * (1 * c))) with ((W' tau + c * W tau) * exp (tau * c)) by ring.
    assert ((W' tau + c * W tau) * exp (tau * c) <= 0 * exp (tau * c)) by (apply Rmult_le_compat_r; lra). lra. }
  pose proof (rf_nonincr hW hW' HdhW HhW'0 t Ht) as HhW.
  unfold hW in HhW. replace (0 * c) with 0 in HhW by ring. rewrite exp_0, Rmult_1_r in HhW.
  assert (HWt : W t <= W 0 * exp (- c * t)).
  { assert (Hm : W t * exp (t * c) * exp (- c * t) <= W 0 * exp (- c * t))
      by (apply Rmult_le_compat_r; [left; apply exp_pos | exact HhW]).
    rewrite Rmult_assoc, <- exp_plus in Hm. replace (t * c + - c * t) with 0 in Hm by ring.
    rewrite exp_0, Rmult_1_r in Hm. exact Hm. }
  assert (HW0 : W 0 = W0) by reflexivity.
  rewrite HW0 in HWt.
  destruct (HPG t Ht) as [HP _].
  pose proof (HEr0 t). pose proof (HD0' t). pose proof (HEq0 t).
  assert (0 <= mu * Er t) by (apply Rmult_le_pos; lra).
  assert (0 <= k * D t) by (apply Rmult_le_pos; lra).
  unfold W, V in HWt. fold Pq. fold D.
  change (pr (fun j => q t j - qs j) (fun j => q t j - qs j)) with (Pq t).
  change (pr (fun j => r t j - qs j) (fun j => r t j - qs j)) with (D t).
  replace (4 * W0 * exp (- c * t)) with (4 * (W0 * exp (- c * t))) by ring.
  split; lra.
Qed.

Lemma rp_valence_from_dist (u : nat -> R) (B R2 : R) :
  0 <= B -> pr u u <= B -> (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  0 <= sqrt B * sqrt R2 /\ forall i, (i <= n)%nat -> Rabs (dt u i) <= sqrt B * sqrt R2.
Proof.
  intros HB Hu HR.
  assert (HR0 : 0 <= R2).
  { pose proof (rc_pr_nonneg d (e 0%nat)). pose proof (HR 0%nat (Nat.le_0_l n)). lra. }
  split; [apply Rmult_le_pos; apply sqrt_pos |]. intros i Hi.
  pose proof (rc_cs d u (e i)) as HCS. rewrite <- rc_dot_is_pair in HCS.
  pose proof (rc_pr_nonneg d u). pose proof (rc_pr_nonneg d (e i)).
  assert (Hsq : dt u i * dt u i <= (sqrt B * sqrt R2) * (sqrt B * sqrt R2)).
  { replace ((sqrt B * sqrt R2) * (sqrt B * sqrt R2)) with ((sqrt B * sqrt B) * (sqrt R2 * sqrt R2)) by ring.
    rewrite !sqrt_sqrt by lra. apply (Rle_trans _ _ _ HCS). apply Rmult_le_compat; try lra. apply HR; exact Hi. }
  assert (0 <= sqrt B * sqrt R2) by (apply Rmult_le_pos; apply sqrt_pos).
  set (y := dt u i) in *. set (Lr := sqrt B * sqrt R2) in *.
  destruct (Rle_lt_dec 0 y) as [Hy | Hy].
  - rewrite Rabs_right by lra. nra.
  - rewrite Rabs_left by lra. nra.
Qed.

Definition rp_solves (K : nat -> nat -> R) (lam beta : R) (q q' r r' : R -> nat -> R) : Prop :=
  (forall t j, (j <= d)%nat -> derivable_pt_lim (fun tau => q tau j) t (q' t j)) /\
  (forall t j, (j <= d)%nat -> derivable_pt_lim (fun tau => r tau j) t (r' t j)) /\
  (forall t j, (j <= d)%nat -> q' t j = lam * (r t j - q t j) + rc_Kv d K (g (q t)) j) /\
  (forall t j, (j <= d)%nat -> r' t j = beta * (q t j - r t j)).

(* Atraccion global del par, con tasa. *)
Theorem rp_pair_attractive (K : nat -> nat -> R) (kappa R2 rho lam beta : R) (q q' r r' : R -> nat -> R) (qs : nat -> R) :
  rp_solves K lam beta q q' r r' ->
  0 <= lam -> 0 < beta -> 0 < kappa -> (forall v, fel_quad d K v <= - kappa * pr v v) ->
  (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  0 < rho -> rc_adm n d e rho -> (forall j, (j <= d)%nat -> g qs j = 0) ->
  exists A c, 0 <= A /\ 0 < c /\ forall t, 0 <= t ->
    pr (fun j => q t j - qs j) (fun j => q t j - qs j) + pr (fun j => r t j - qs j) (fun j => r t j - qs j)
    <= A * exp (- c * t).
Proof.
  intros [Hdq [Hdr [Hoq Hor]]] Hlam Hbeta Hk HK HR Hrho Hadm Hqs.
  set (V0 := (phi (q 0) - phi qs) + lam / beta * (phi (r 0) - phi qs)).
  assert (HV0 : 0 <= V0).
  { unfold V0. pose proof (fel_equilibrium_is_global_min n d s e qs (q 0) Hqs).
    pose proof (fel_equilibrium_is_global_min n d s e qs (r 0) Hqs).
    assert (0 <= lam / beta) by (apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra]).
    assert (0 <= lam / beta * (phi (r 0) - phi qs)) by (apply Rmult_le_pos; lra). lra. }
  set (nu := rp_nu qs rho V0 R2).
  assert (Hnu : 0 < nu) by (apply rf_nu_pos; exact Hrho).
  set (D0 := pr (fun j => r 0 j - qs j) (fun j => r 0 j - qs j)).
  set (Db := Rmax D0 (4 * V0 / nu)).
  set (k := rp_k kappa nu beta).
  assert (Hkp : 0 < k) by (unfold k, rp_k; apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat; [lra | nra] | lra]).
  set (c := rp_c kappa nu beta (lam / beta) (rp_sigma Db R2) k).
  set (W0 := V0 + k * D0).
  assert (HW0 : 0 <= W0) by (unfold W0; assert (0 <= k * D0) by (apply Rmult_le_pos; [lra | apply rc_pr_nonneg]); lra).
  assert (Hc : 0 < c).
  { unfold c, rp_c. apply Rmin_glb_lt.
    - apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat |]; lra.
    - apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat; lra |].
      assert (0 <= lam / beta) by (apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra]).
      assert (0 <= rp_sigma Db R2).
      { unfold rp_sigma. apply Rmult_le_pos; [left; apply exp_pos |].
        pose proof (rc_pr_nonneg d (e 0%nat)). pose proof (HR 0%nat (Nat.le_0_l n)). lra. }
      assert (0 <= lam / beta * rp_sigma Db R2) by (apply Rmult_le_pos; lra). lra. }
  exists (4 * W0 / nu + W0 / k), c. split; [| split; [exact Hc |]].
  - assert (0 <= 4 * W0 / nu) by (apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra]).
    assert (0 <= W0 / k) by (apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra]). lra.
  - intros t Ht.
    destruct (rp_pair_converges K kappa R2 rho lam beta V0 Db q q' r r' qs Hdq Hdr Hoq Hor Hlam Hbeta Hk HK HR
                Hrho Hadm Hqs ltac:(unfold V0; lra) (Rmax_l _ _) (Rmax_r _ _) t Ht) as [H1 H2].
    fold nu k c in H1, H2. change ((phi (q 0) - phi qs) + lam / beta * (phi (r 0) - phi qs)) with V0 in H1, H2.
    fold D0 in H1, H2. fold W0 in H1, H2.
    pose proof (exp_pos (- c * t)) as Hx.
    assert (A1 : pr (fun j => q t j - qs j) (fun j => q t j - qs j) <= 4 * W0 / nu * exp (- c * t)).
    { apply (Rmult_le_reg_l nu); [exact Hnu |].
      replace (nu * (4 * W0 / nu * exp (- c * t))) with (4 * W0 * exp (- c * t)) by (field; lra). exact H1. }
    assert (A2 : pr (fun j => r t j - qs j) (fun j => r t j - qs j) <= W0 / k * exp (- c * t)).
    { apply (Rmult_le_reg_l k); [exact Hkp |].
      replace (k * (W0 / k * exp (- c * t))) with (W0 * exp (- c * t)) by (field; lra). exact H2. }
    lra.
Qed.

(* Estabilidad de Lyapunov del par, uniforme sobre las soluciones. *)
Theorem rp_pair_stable (K : nat -> nat -> R) (kappa R2 rho lam beta : R) (qs : nat -> R) :
  0 <= lam -> 0 < beta -> 0 < kappa -> (forall v, fel_quad d K v <= - kappa * pr v v) ->
  (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  0 < rho -> rc_adm n d e rho -> (forall j, (j <= d)%nat -> g qs j = 0) ->
  forall eps, 0 < eps -> exists r0, 0 < r0 /\
    forall q q' r r', rp_solves K lam beta q q' r r' ->
      pr (fun j => q 0 j - qs j) (fun j => q 0 j - qs j) < r0 ->
      pr (fun j => r 0 j - qs j) (fun j => r 0 j - qs j) < r0 ->
      forall t, 0 <= t ->
        pr (fun j => q t j - qs j) (fun j => q t j - qs j) + pr (fun j => r t j - qs j) (fun j => r t j - qs j) < eps.
Proof.
  intros Hlam Hbeta Hk HK HR Hrho Hadm Hqs eps Heps.
  assert (HR0 : 0 <= R2).
  { pose proof (rc_pr_nonneg d (e 0%nat)). pose proof (HR 0%nat (Nat.le_0_l n)). lra. }
  set (mu := lam / beta).
  assert (Hmu : 0 <= mu) by (unfold mu; apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra]).
  set (nu1 := rp_nu qs rho 1 R2).
  assert (Hnu : 0 < nu1) by (apply rf_nu_pos; exact Hrho).
  set (Db1 := 4 * 1 / nu1 + 1).
  assert (HDb1 : 4 * 1 / nu1 <= Db1) by (unfold Db1; lra).
  assert (Hq4 : 0 <= 4 * 1 / nu1) by (apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra]).
  set (k1 := rp_k kappa nu1 beta).
  assert (Hk1 : 0 < k1) by (unfold k1, rp_k; apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat; [lra | nra] | lra]).
  set (sig0 := exp (sqrt 1 * sqrt R2) * R2).
  assert (Hsig0 : 0 <= sig0) by (unfold sig0; apply Rmult_le_pos; [left; apply exp_pos | lra]).
  set (C := sig0 * (1 + mu) + k1).
  assert (HC : 0 < C) by (unfold C; assert (0 <= sig0 * (1 + mu)) by (apply Rmult_le_pos; lra); lra).
  set (B := 4 / nu1 + 1 / k1).
  assert (HB : 0 < B) by (unfold B; assert (0 < 4 / nu1) by (apply Rdiv_lt_0_compat; lra);
                          assert (0 < 1 / k1) by (apply Rdiv_lt_0_compat; lra); lra).
  set (r0 := Rmin 1 (Rmin (1 / (C + 1)) (eps / (B * C + 1)))).
  assert (Hr01 : r0 <= 1) by apply Rmin_l.
  assert (Hr0C : r0 <= 1 / (C + 1)) by (apply (Rle_trans _ _ _ (Rmin_r _ _)); apply Rmin_l).
  assert (Hr0e : r0 <= eps / (B * C + 1)) by (apply (Rle_trans _ _ _ (Rmin_r _ _)); apply Rmin_r).
  assert (HBC : 0 < B * C) by (apply Rmult_lt_0_compat; lra).
  assert (Hr0 : 0 < r0).
  { unfold r0. apply Rmin_glb_lt; [lra | apply Rmin_glb_lt; apply Rdiv_lt_0_compat; lra]. }
  exists r0. split; [exact Hr0 |].
  intros q q' r r' Hsol Hq0 Hr0' t Ht.
  destruct Hsol as [Hdq [Hdr [Hoq Hor]]].
  set (P0 := pr (fun j => q 0 j - qs j) (fun j => q 0 j - qs j)) in *.
  set (D0 := pr (fun j => r 0 j - qs j) (fun j => r 0 j - qs j)) in *.
  pose proof (rc_pr_nonneg d (fun j => q 0 j - qs j)) as HP0. fold P0 in HP0.
  pose proof (rc_pr_nonneg d (fun j => r 0 j - qs j)) as HD0. fold D0 in HD0.
  destruct (rp_valence_from_dist (fun j => q 0 j - qs j) 1 R2 ltac:(lra) ltac:(fold P0; lra) HR) as [HLq HxLq].
  destruct (rp_valence_from_dist (fun j => r 0 j - qs j) 1 R2 ltac:(lra) ltac:(fold D0; lra) HR) as [HLr HxLr].
  pose proof (rp_smooth qs (q 0) _ R2 Hqs HR HLq HxLq) as HEq. fold P0 in HEq. fold sig0 in HEq.
  pose proof (rp_smooth qs (r 0) _ R2 Hqs HR HLr HxLr) as HEr. fold D0 in HEr. fold sig0 in HEr.
  pose proof (fel_equilibrium_is_global_min n d s e qs (q 0) Hqs) as Hm1.
  pose proof (fel_equilibrium_is_global_min n d s e qs (r 0) Hqs) as Hm2.
  set (W0 := (phi (q 0) - phi qs) + mu * (phi (r 0) - phi qs) + k1 * D0).
  assert (HW0C : W0 <= C * r0).
  { unfold W0, C.
    assert (sig0 * P0 <= sig0 * r0) by (apply Rmult_le_compat_l; lra).
    assert (sig0 * D0 <= sig0 * r0) by (apply Rmult_le_compat_l; lra).
    assert (mu * (phi (r 0) - phi qs) <= mu * (sig0 * r0)) by (apply Rmult_le_compat_l; lra).
    assert (k1 * D0 <= k1 * r0) by (apply Rmult_le_compat_l; lra). nra. }
  assert (HW00 : 0 <= W0).
  { unfold W0. assert (0 <= mu * (phi (r 0) - phi qs)) by (apply Rmult_le_pos; lra).
    assert (0 <= k1 * D0) by (apply Rmult_le_pos; lra). lra. }
  assert (HCr : C * r0 < 1).
  { assert (C * r0 <= C * (1 / (C + 1))) by (apply Rmult_le_compat_l; lra).
    assert (C * (1 / (C + 1)) < 1).
    { apply (Rmult_lt_reg_r (C + 1)); [lra |]. replace (C * (1 / (C + 1)) * (C + 1)) with C by (field; lra). lra. }
    lra. }
  assert (HV0 : (phi (q 0) - phi qs) + lam / beta * (phi (r 0) - phi qs) <= 1).
  { fold mu. assert (0 <= k1 * D0) by (apply Rmult_le_pos; lra). unfold W0 in HW0C. lra. }
  destruct (rp_pair_converges K kappa R2 rho lam beta 1 Db1 q q' r r' qs Hdq Hdr Hoq Hor Hlam Hbeta Hk HK HR
              Hrho Hadm Hqs HV0 ltac:(fold D0; unfold Db1; lra) HDb1 t Ht) as [H1 H2].
  fold nu1 in H1, H2. fold k1 in H1, H2. fold mu in H1, H2. fold D0 in H1, H2.
  change ((phi (q 0) - phi qs) + mu * (phi (r 0) - phi qs) + k1 * D0) with W0 in H1, H2.
  set (cc := rp_c kappa nu1 beta mu (rp_sigma Db1 R2) k1) in *.
  assert (Hx : exp (- cc * t) <= 1).
  { rewrite <- exp_0. apply rc_exp_mono.
    assert (0 < cc).
    { unfold cc, rp_c. apply Rmin_glb_lt.
      - apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat |]; lra.
      - apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat; lra |].
        assert (0 <= rp_sigma Db1 R2) by (unfold rp_sigma; apply Rmult_le_pos; [left; apply exp_pos | lra]).
        assert (0 <= mu * rp_sigma Db1 R2) by (apply Rmult_le_pos; lra). lra. }
    assert (0 <= cc * t) by (apply Rmult_le_pos; lra). lra. }
  pose proof (exp_pos (- cc * t)).
  assert (HA1 : 4 * W0 * exp (- cc * t) <= 4 * W0) by (assert (0 <= 4 * W0) by lra; nra).
  assert (HA2 : W0 * exp (- cc * t) <= W0) by nra.
  assert (A1 : pr (fun j => q t j - qs j) (fun j => q t j - qs j) <= 4 / nu1 * W0).
  { apply (Rmult_le_reg_l nu1); [exact Hnu |]. replace (nu1 * (4 / nu1 * W0)) with (4 * W0) by (field; lra). lra. }
  assert (A2 : pr (fun j => r t j - qs j) (fun j => r t j - qs j) <= 1 / k1 * W0).
  { apply (Rmult_le_reg_l k1); [exact Hk1 |]. replace (k1 * (1 / k1 * W0)) with W0 by (field; lra). lra. }
  assert (HBW : B * W0 <= B * (C * r0)) by (apply Rmult_le_compat_l; lra).
  assert (HBr : B * C * r0 < eps).
  { assert (B * C * r0 <= B * C * (eps / (B * C + 1))) by (apply Rmult_le_compat_l; lra).
    assert (B * C * (eps / (B * C + 1)) < eps).
    { apply (Rmult_lt_reg_r (B * C + 1)); [lra |].
      replace (B * C * (eps / (B * C + 1)) * (B * C + 1)) with (B * C * eps) by (field; lra). nra. }
    lra. }
  unfold B in HBW. replace ((4 / nu1 + 1 / k1) * W0) with (4 / nu1 * W0 + 1 / k1 * W0) in HBW by ring.
  replace ((4 / nu1 + 1 / k1) * (C * r0)) with (B * C * r0) in HBW by (unfold B; ring).
  lra.
Qed.

(* ===== EN EL ESTADO: dp/dt = lam (p' - p) + W_v <C>_w, dp'/dt = beta (p - p'). ===== *)

Definition rp_state_solves (Wq Wv : nat -> nat -> R) (T lam beta : R) (p p' pc pc' : R -> nat -> R) : Prop :=
  (forall t j, (j <= d)%nat -> derivable_pt_lim (fun tau => p tau j) t (p' t j)) /\
  (forall t j, (j <= d)%nat -> derivable_pt_lim (fun tau => pc tau j) t (pc' t j)) /\
  (forall t j, (j <= d)%nat ->
     p' t j = lam * (pc t j - p t j) + rc_Kv d Wv (g (rc_qof d Wq T (p t))) j) /\
  (forall t j, (j <= d)%nat -> pc' t j = beta * (p t j - pc t j)).

Lemma rp_dqof (Wq : nat -> nat -> R) (T : R) (p p' : R -> nat -> R) :
  (forall t j, (j <= d)%nat -> derivable_pt_lim (fun tau => p tau j) t (p' t j)) ->
  forall t j, derivable_pt_lim (fun tau => rc_qof d Wq T (p tau) j) t
                (sum_f_R0 (fun l => Wq j l * p' t l) d * / T).
Proof.
  intros Hder t j. unfold rc_qof, Rdiv. apply rf_dmul_const.
  apply (rf_dsum (fun l tau => Wq j l * p tau l) (fun l tau => Wq j l * p' tau l)).
  intros l Hl. exact (rf_dconst_mul (fun tau => p tau l) (Wq j l) t (p' t l) (Hder t l Hl)).
Qed.

Lemma rp_qof_lin (Wq : nat -> nat -> R) (T a : R) (x y : nat -> R) (j : nat) :
  0 < T ->
  sum_f_R0 (fun l => Wq j l * (a * (x l - y l))) d * / T = a * (rc_qof d Wq T x j - rc_qof d Wq T y j).
Proof.
  intro HT. unfold rc_qof.
  rewrite (mej_sum_ext (fun l => Wq j l * (a * (x l - y l))) (fun l => a * (Wq j l * x l) + (- a) * (Wq j l * y l)))
    by (intros; ring).
  rewrite mej_sum_add, !mej_sum_scal. field. lra.
Qed.

Lemma rp_query_solves (Wq Wv : nat -> nat -> R) (T lam beta : R) (p p' pc pc' : R -> nat -> R) :
  0 < T -> rp_state_solves Wq Wv T lam beta p p' pc pc' ->
  rp_solves (rf_Kq d Wq Wv T) lam beta
    (fun tau => rc_qof d Wq T (p tau))
    (fun tau j => lam * (rc_qof d Wq T (pc tau) j - rc_qof d Wq T (p tau) j)
                  + rc_Kv d (rf_Kq d Wq Wv T) (g (rc_qof d Wq T (p tau))) j)
    (fun tau => rc_qof d Wq T (pc tau))
    (fun tau j => beta * (rc_qof d Wq T (p tau) j - rc_qof d Wq T (pc tau) j)).
Proof.
  intros HT [Hdp [Hdc [Hop Hoc]]].
  split; [| split; [| split]].
  - intros t j Hj. pose proof (rp_dqof Wq T p p' Hdp t j) as H.
    set (G := g (rc_qof d Wq T (p t))) in *.
    assert (Hv : sum_f_R0 (fun l => Wq j l * p' t l) d * / T
                 = lam * (rc_qof d Wq T (pc t) j - rc_qof d Wq T (p t) j) + rc_Kv d (rf_Kq d Wq Wv T) G j).
    { rewrite (mej_sum_ext (fun l => Wq j l * p' t l)
                 (fun l => Wq j l * (lam * (pc t l - p t l)) + sum_f_R0 (fun k => Wq j l * (Wv l k * G k)) d)).
      2:{ intros l Hl. rewrite (Hop t l Hl). unfold rc_Kv. fold G. rewrite Rmult_plus_distr_l, <- mej_sum_scal. reflexivity. }
      rewrite mej_sum_add, Rmult_plus_distr_r, rp_qof_lin by exact HT. f_equal.
      rewrite mej_sum_swap. unfold rc_Kv, rf_Kq, rc_mat. rewrite Rmult_comm, <- mej_sum_scal.
      apply mej_sum_ext. intros k _.
      rewrite (mej_sum_ext (fun l => Wq j l * (Wv l k * G k)) (fun l => G k * (Wq j l * Wv l k))) by (intros; ring).
      rewrite mej_sum_scal. field. lra. }
    rewrite <- Hv. exact H.
  - intros t j Hj. pose proof (rp_dqof Wq T pc pc' Hdc t j) as H.
    assert (Hv : sum_f_R0 (fun l => Wq j l * pc' t l) d * / T
                 = beta * (rc_qof d Wq T (p t) j - rc_qof d Wq T (pc t) j)).
    { rewrite (mej_sum_ext (fun l => Wq j l * pc' t l) (fun l => Wq j l * (beta * (p t l - pc t l))))
        by (intros l Hl; rewrite (Hoc t l Hl); reflexivity).
      apply rp_qof_lin. exact HT. }
    rewrite <- Hv. exact H.
  - intros; reflexivity.
  - intros; reflexivity.
Qed.

(* PROPOSICION 24(iv), EN EL ESTADO: con la copia lenta de la auto-destilacion,
   dp/dt = lam (p' - p) + W_v <C>_w, dp'/dt = beta (p - p'), lazo disipativo, W_q invertible,
   regiones admisibles y un equilibrio p_star, el par (p_star, p_star) es GLOBALMENTE
   ASINTOTICAMENTE ESTABLE para todo lam >= 0 y todo beta > 0. *)
Theorem proposicion24_iv_flow (Wq Wv Mi : nat -> nat -> R) (T kappa R2 rho lam beta : R) (ps : nat -> R) :
  0 < T ->
  (forall y j, (j <= d)%nat -> sum_f_R0 (fun l => Mi j l * sum_f_R0 (fun k => Wq l k * y k) d) d = y j) ->
  0 <= lam -> 0 < beta ->
  0 < kappa -> (forall v, fel_quad d (rc_mat d Wq Wv) v <= - kappa * pr v v) ->
  (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  0 < rho -> rc_adm n d e rho ->
  (forall j, (j <= d)%nat -> g (rc_qof d Wq T ps) j = 0) ->
  (forall p p' pc pc', rp_state_solves Wq Wv T lam beta p p' pc pc' ->
     exists A c, 0 <= A /\ 0 < c /\ forall t, 0 <= t ->
       pr (fun j => p t j - ps j) (fun j => p t j - ps j) + pr (fun j => pc t j - ps j) (fun j => pc t j - ps j)
       <= A * exp (- c * t)) /\
  (forall eps, 0 < eps -> exists r0, 0 < r0 /\
     forall p p' pc pc', rp_state_solves Wq Wv T lam beta p p' pc pc' ->
       pr (fun j => p 0 j - ps j) (fun j => p 0 j - ps j) < r0 ->
       pr (fun j => pc 0 j - ps j) (fun j => pc 0 j - ps j) < r0 ->
       forall t, 0 <= t ->
         pr (fun j => p t j - ps j) (fun j => p t j - ps j) + pr (fun j => pc t j - ps j) (fun j => pc t j - ps j) < eps).
Proof.
  intros HT HMi Hlam Hbeta Hk HK HR Hrho Hadm Hps.
  assert (HkT : 0 < kappa / T) by (apply Rdiv_lt_0_compat; lra).
  pose proof (rf_Kq_dissipative d Wq Wv T kappa HT HK) as HKq.
  set (qs := rc_qof d Wq T ps).
  set (F := sum_f_R0 (fun j => pr (Mi j) (Mi j)) d).
  set (FW := sum_f_R0 (fun j => pr (Wq j) (Wq j)) d).
  assert (HF : 0 <= F) by (apply rc_sum_nonneg; intros; apply rc_pr_nonneg).
  assert (HFW : 0 <= FW) by (apply rc_sum_nonneg; intros; apply rc_pr_nonneg).
  assert (HTT : 0 < T * T) by nra.
  assert (HTF : 0 <= T * T * F) by (apply Rmult_le_pos; lra).
  split.
  - intros p p' pc pc' Hsol.
    destruct (rp_pair_attractive _ (kappa / T) R2 rho lam beta _ _ _ _ qs
                (rp_query_solves Wq Wv T lam beta p p' pc pc' HT Hsol) Hlam Hbeta HkT HKq HR Hrho Hadm Hps)
      as [A [c [HA [Hc Hb]]]].
    exists (T * T * F * A), c. split; [apply Rmult_le_pos; lra | split; [exact Hc |]].
    intros t Ht. pose proof (Hb t Ht) as Hbt. cbv beta in Hbt.
    pose proof (rf_state_dist d Wq Mi T (p t) ps HT HMi) as Hd1. fold F qs in Hd1.
    pose proof (rf_state_dist d Wq Mi T (pc t) ps HT HMi) as Hd2. fold F qs in Hd2.
    assert (T * T * F * (pr (fun j => rc_qof d Wq T (p t) j - qs j) (fun j => rc_qof d Wq T (p t) j - qs j)
                         + pr (fun j => rc_qof d Wq T (pc t) j - qs j) (fun j => rc_qof d Wq T (pc t) j - qs j))
            <= T * T * F * (A * exp (- c * t))) by (apply Rmult_le_compat_l; lra).
    replace (T * T * F * A * exp (- c * t)) with (T * T * F * (A * exp (- c * t))) by ring. lra.
  - intros eps Heps.
    set (eps' := eps / (T * T * F + 1)).
    assert (Heps' : 0 < eps') by (apply Rdiv_lt_0_compat; lra).
    destruct (rp_pair_stable _ (kappa / T) R2 rho lam beta qs Hlam Hbeta HkT HKq HR Hrho Hadm Hps eps' Heps')
      as [r' [Hr' Hst]].
    exists (r' * (T * T) / (FW + 1)). split; [apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat |]; lra |].
    intros p p' pc pc' Hsol H0 H0c t Ht.
    assert (Hsmall : forall x, pr (fun j => x j - ps j) (fun j => x j - ps j) < r' * (T * T) / (FW + 1) ->
              pr (fun j => rc_qof d Wq T x j - qs j) (fun j => rc_qof d Wq T x j - qs j) < r').
    { intros x Hx. pose proof (rf_query_dist d Wq T x ps HT) as Hqd. fold FW qs in Hqd.
      apply (Rle_lt_trans _ _ _ Hqd).
      assert (Hle : FW / (T * T) * pr (fun j => x j - ps j) (fun j => x j - ps j)
                    <= FW / (T * T) * (r' * (T * T) / (FW + 1))).
      { apply Rmult_le_compat_l; [apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra] | lra]. }
      apply (Rle_lt_trans _ _ _ Hle).
      replace (FW / (T * T) * (r' * (T * T) / (FW + 1))) with (r' * (FW / (FW + 1))) by (field; lra).
      assert (FW / (FW + 1) < 1).
      { apply (Rmult_lt_reg_r (FW + 1)); [lra |]. replace (FW / (FW + 1) * (FW + 1)) with FW by (field; lra). lra. }
      assert (r' * (FW / (FW + 1)) < r' * 1) by (apply Rmult_lt_compat_l; lra). lra. }
    pose proof (Hst _ _ _ _ (rp_query_solves Wq Wv T lam beta p p' pc pc' HT Hsol)
                  (Hsmall (p 0) H0) (Hsmall (pc 0) H0c) t Ht) as Hqt.
    cbv beta in Hqt.
    pose proof (rf_state_dist d Wq Mi T (p t) ps HT HMi) as Hd1. fold F qs in Hd1.
    pose proof (rf_state_dist d Wq Mi T (pc t) ps HT HMi) as Hd2. fold F qs in Hd2.
    assert (Hm : T * T * F * (pr (fun j => rc_qof d Wq T (p t) j - qs j) (fun j => rc_qof d Wq T (p t) j - qs j)
                             + pr (fun j => rc_qof d Wq T (pc t) j - qs j) (fun j => rc_qof d Wq T (pc t) j - qs j))
                 <= T * T * F * eps') by (apply Rmult_le_compat_l; lra).
    assert (Hfin : T * T * F * eps' < eps).
    { unfold eps'. apply (Rmult_lt_reg_r (T * T * F + 1)); [lra |].
      replace (T * T * F * (eps / (T * T * F + 1)) * (T * T * F + 1)) with (T * T * F * eps) by (field; lra). nra. }
    lra.
Qed.

End Pair.

(* NO VACUIDAD de las hipotesis del par: regiones +1 y -1, lazo -1, lam = beta = 1; el
   equilibrio constante es solucion y el teorema se aplica. (La orbita que se mueve, para (i),
   esta en FreeEnergyFlowConverges.v.) *)
Lemma rp_pm_pair_solves :
  rp_solves 1 0 (fun _ => 0) mej_pm (fun _ _ => -1) 1 1
    (fun _ _ => 0) (fun _ _ => 0) (fun _ _ => 0) (fun _ _ => 0).
Proof.
  split; [| split; [| split]].
  - intros t j _. apply derivable_pt_lim_const.
  - intros t j _. apply derivable_pt_lim_const.
  - intros t j Hj. replace j with 0%nat by lia. unfold rc_Kv. simpl.
    pose proof fel_pm_witness as Hw.
    rewrite Hw. ring.
  - intros t j _. ring.
Qed.

Theorem rp_pm_pair_converges :
  exists A c, 0 <= A /\ 0 < c /\ forall t, 0 <= t ->
    fel_pair 0 (fun j => 0 - 0) (fun j => 0 - 0) + fel_pair 0 (fun j => 0 - 0) (fun j => 0 - 0) <= A * exp (- c * t).
Proof.
  apply (rp_pair_attractive 1 0 (fun _ => 0) mej_pm (fun _ _ => -1) 1 1 1 1 1
           (fun _ _ => 0) (fun _ _ => 0) (fun _ _ => 0) (fun _ _ => 0) (fun _ => 0) rp_pm_pair_solves).
  - lra.
  - lra.
  - lra.
  - intro v. unfold fel_quad, fel_pair. simpl. nra.
  - intros i Hi. unfold fel_pair, mej_pm. simpl. destruct i; lra.
  - lra.
  - exact rc_pm_admissible.
  - intros j Hj. replace j with 0%nat by lia. exact fel_pm_witness.
Qed.
