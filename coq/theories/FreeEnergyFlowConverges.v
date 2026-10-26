(* ==================================================================== *)
(* FreeEnergyFlowConverges.v                                            *)
(*                                                                      *)
(* PROPOSICION 24(i), EL FLUJO: p_star ES GLOBALMENTE ASINTOTICAMENTE   *)
(* ESTABLE para dp/dt = b(p) = W_v <C>_w, con lazo disipativo.          *)
(*                                                                      *)
(* Todo sale de la Definicion 2 (logits <q,C_i> + s_i, phi = ln Z,      *)
(* g = <C>_w, consulta q = W_q p / T). Hipotesis, las del enunciado:    *)
(* lazo W_qv = W_q W_v con v^T W_qv v <= -kappa |v|^2, W_q invertible,  *)
(* |C_i|^2 <= R_C^2, regiones admisibles (una bola de radio rho dentro  *)
(* de conv{C_i}, rc_adm) y un equilibrio p_star. La solucion se da como *)
(* hipotesis (rf_solves: derivable con dp/dt = b(p) en todo t): el      *)
(* teorema es sobre TODA solucion; su existencia (Picard, b acotada y   *)
(* globalmente Lipschitz) no esta aca.                                  *)
(*                                                                      *)
(* La ruta es la de la recursion (FreeEnergyRecursionConverges.v), en   *)
(* tiempo continuo y sin LaSalle ni compacidad:                         *)
(*  rf_dphi: d/dt phi(q(t)) = <q'(t), g(q(t))>, la regla de la cadena    *)
(*    sobre ln, exp y la suma finita.                                   *)
(*  rf_nonincr: derivada <= 0 en [0, oo) => no crece (MVT_cor1).        *)
(*  rf_ball, rf_valence: el subnivel {phi - phi_star <= Eb} es una      *)
(*    bola, y ahi las valencias relativas quedan acotadas por L.        *)
(*  rf_grad_dominates: nu (phi - phi_star) <= |g|^2 en esa region.       *)
(*  rf_midpoint: nu |q - q_star|^2 <= 4 (phi - phi_star), por el punto  *)
(*    medio: convexidad en el medio y monotonia fuerte ahi.             *)
(*  rf_flow_converges: phi - phi_star y |q - q_star|^2 caen como         *)
(*    e^(-kappa nu t), via h = (phi - phi_star) e^(kappa nu t)          *)
(*    no creciente.                                                     *)
(*  rf_flow_stable / rf_flow_attractive: estabilidad de Lyapunov        *)
(*    uniforme sobre las soluciones, y atraccion global con tasa.       *)
(*  proposicion24_i_flow: las dos cosas EN EL ESTADO p, con             *)
(*    rf_query_solves (la consulta de una solucion resuelve             *)
(*    dq/dt = (W_q W_v / T) g) y las cotas de Frobenius para volver.    *)
(*  rf_pm_flow_converges: no vacuidad con una orbita que se MUEVE:      *)
(*    regiones +1 y -1, lazo -1, dq/dt = -tanh q, solucion explicita    *)
(*    sinh q(t) = e^(-t), que arranca en ln(1 + sqrt 2) > 0.            *)
(*                                                                      *)
(* ALCANCE. Regiones DADAS. El par con la copia lenta de (iv) no esta   *)
(* aca. El mapa acoplado F tampoco.                                     *)
(*                                                                      *)
(* 29 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                          *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Require Import Libertad.EquilibriumIsIProjection.
Require Import Libertad.FreeEnergyIsFastLyapunov.
Require Import Libertad.FreeEnergyRecursionConverges.

Lemma rf_dsum (f fprime : nat -> R -> R) (t : R) (bd : nat) :
  (forall i, (i <= bd)%nat -> derivable_pt_lim (f i) t (fprime i t)) ->
  derivable_pt_lim (fun s => sum_f_R0 (fun i => f i s) bd) t (sum_f_R0 (fun i => fprime i t) bd).
Proof.
  induction bd as [| bd IH]; intros H; simpl.
  - apply H. lia.
  - assert (Hn : derivable_pt_lim (fun s => sum_f_R0 (fun i => f i s) bd) t (sum_f_R0 (fun i => fprime i t) bd))
      by (apply IH; intros; apply H; lia).
    assert (Hlast := H (S bd) (le_n (S bd))).
    exact (derivable_pt_lim_plus (fun s => sum_f_R0 (fun i => f i s) bd) (f (S bd)) t
             (sum_f_R0 (fun i => fprime i t) bd) (fprime (S bd) t) Hn Hlast).
Qed.

Lemma rf_dmul_const (f : R -> R) (c t l : R) :
  derivable_pt_lim f t l -> derivable_pt_lim (fun s => f s * c) t (l * c).
Proof.
  intro H. pose proof (derivable_pt_lim_mult f (fun _ => c) t l 0 H (derivable_pt_lim_const c t)) as H2.
  replace (l * c) with (l * (fun _ => c) t + f t * 0) by ring. exact H2.
Qed.

Lemma rf_dconst_mul (f : R -> R) (c t l : R) :
  derivable_pt_lim f t l -> derivable_pt_lim (fun s => c * f s) t (c * l).
Proof.
  intro H. pose proof (derivable_pt_lim_mult (fun _ => c) f t 0 l (derivable_pt_lim_const c t) H) as H2.
  replace (c * l) with (0 * f t + (fun _ => c) t * l) by ring. exact H2.
Qed.

Lemma rf_dplus_const (f : R -> R) (c t l : R) :
  derivable_pt_lim f t l -> derivable_pt_lim (fun s => c + f s) t l.
Proof.
  intro H. pose proof (derivable_pt_lim_plus (fun _ => c) f t 0 l (derivable_pt_lim_const c t) H) as H2.
  replace l with (0 + l) by ring. exact H2.
Qed.

(* Una funcion con derivada <= 0 en [0, oo) no crece ahi. *)
Lemma rf_nonincr (f f' : R -> R) :
  (forall t, derivable_pt_lim f t (f' t)) -> (forall t, 0 <= t -> f' t <= 0) ->
  forall t, 0 <= t -> f t <= f 0.
Proof.
  intros Hd Hneg t Ht.
  destruct (Rle_lt_or_eq_dec _ _ Ht) as [Hp | H0]; [| rewrite <- H0; lra].
  set (pr := fun x => exist (fun l => derivable_pt_lim f x l) (f' x) (Hd x) : derivable_pt f x).
  destruct (MVT_cor1 f 0 t pr Hp) as [c [Hc [Hc0 Hct]]].
  assert (Hdc : derive_pt f c (pr c) = f' c) by reflexivity.
  rewrite Hdc in Hc.
  assert (f' c * (t - 0) <= 0 * (t - 0)) by (apply Rmult_le_compat_r; [lra | apply Hneg; lra]).
  lra.
Qed.

Section Flow.
Variables (n d : nat) (s : nat -> R) (e : nat -> nat -> R).

Local Notation pr := (fel_pair d).
Local Notation g := (fel_g n d s e).
Local Notation w := (fel_w n d s e).
Local Notation phi := (fel_phi n d s e).
Local Notation dt := (fel_dot d e).

Lemma rf_pr_sym (u v : nat -> R) : pr u v = pr v u.
Proof. unfold fel_pair. apply mej_sum_ext. intros; ring. Qed.

(* Constantes del subnivel {phi - phi_star <= Eb}. *)
Definition rf_D (qs : nat -> R) (rho Eb : R) : R := (Eb - ln (rc_min (w qs) n)) / rho.
Definition rf_L (qs : nat -> R) (rho Eb R2 : R) : R := rf_D qs rho Eb * sqrt R2.
Definition rf_nu (qs : nat -> R) (rho L : R) : R := exp (- L) * exp (- L) * rc_min (w qs) n * (rho * rho).

Lemma rf_wm_pos (qs : nat -> R) : 0 < rc_min (w qs) n.
Proof. apply rc_min_pos. intros; apply fel_w_pos. Qed.

Lemma rf_nu_pos (qs : nat -> R) (rho L : R) : 0 < rho -> 0 < rf_nu qs rho L.
Proof.
  intro Hr. unfold rf_nu. pose proof (rf_wm_pos qs).
  assert (0 < rho * rho) by (apply Rmult_lt_0_compat; lra).
  repeat apply Rmult_lt_0_compat; try apply exp_pos; lra.
Qed.

(* El subnivel es una bola de radio D. *)
Lemma rf_ball (qs q : nat -> R) (rho Eb : R) :
  0 < rho -> rc_adm n d e rho -> phi q - phi qs <= Eb ->
  sqrt (pr (fun j => q j - qs j) (fun j => q j - qs j)) <= rf_D qs rho Eb.
Proof.
  intros Hrho Hadm HE. set (u := fun j => q j - qs j).
  destruct (rc_support n d e rho u (Rlt_le _ _ Hrho) Hadm) as [i0 [Hi0 Hs]].
  pose proof (rc_coercive n d s e qs q i0 Hi0) as Hc. fold u in Hc.
  assert (Hl : ln (rc_min (w qs) n) <= ln (w qs i0)).
  { apply fel_ln_le; [apply rf_wm_pos | apply rc_min_le; exact Hi0]. }
  unfold rf_D. apply (Rmult_le_reg_l rho); [exact Hrho |].
  replace (rho * ((Eb - ln (rc_min (w qs) n)) / rho)) with (Eb - ln (rc_min (w qs) n)) by (field; lra).
  lra.
Qed.

(* Valencias relativas acotadas en el subnivel. *)
Lemma rf_valence (qs q : nat -> R) (rho Eb R2 : R) :
  0 < rho -> rc_adm n d e rho -> (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  phi q - phi qs <= Eb ->
  0 <= rf_L qs rho Eb R2 /\
  forall i, (i <= n)%nat -> Rabs (dt (fun j => q j - qs j) i) <= rf_L qs rho Eb R2.
Proof.
  intros Hrho Hadm HR HE. set (u := fun j => q j - qs j).
  pose proof (rf_ball qs q rho Eb Hrho Hadm HE) as Hb. fold u in Hb.
  assert (HR0 : 0 <= R2).
  { pose proof (rc_pr_nonneg d (e 0%nat)). pose proof (HR 0%nat (Nat.le_0_l n)). lra. }
  pose proof (rc_pr_nonneg d u) as Hu0.
  assert (HD0 : 0 <= rf_D qs rho Eb) by (pose proof (sqrt_pos (pr u u)); lra).
  assert (HL0 : 0 <= rf_L qs rho Eb R2) by (unfold rf_L; apply Rmult_le_pos; [exact HD0 | apply sqrt_pos]).
  split; [exact HL0 |]. intros i Hi.
  pose proof (rc_cs d u (e i)) as HCS. rewrite <- rc_dot_is_pair in HCS.
  pose proof (rc_pr_nonneg d (e i)) as He0.
  set (D := rf_D qs rho Eb) in *.
  assert (Huu : pr u u <= D * D).
  { rewrite <- (sqrt_sqrt (pr u u) Hu0). pose proof (sqrt_pos (pr u u)). apply Rmult_le_compat; lra. }
  assert (HLL : rf_L qs rho Eb R2 * rf_L qs rho Eb R2 = D * D * R2).
  { unfold rf_L. fold D. replace (D * sqrt R2 * (D * sqrt R2)) with (D * D * (sqrt R2 * sqrt R2)) by ring.
    rewrite sqrt_sqrt by exact HR0. ring. }
  assert (Hx2 : dt u i * dt u i <= rf_L qs rho Eb R2 * rf_L qs rho Eb R2).
  { rewrite HLL. apply (Rle_trans _ _ _ HCS). apply Rmult_le_compat; [exact Hu0 | exact He0 | exact Huu | apply HR; exact Hi]. }
  set (y := dt u i) in *. set (Lv := rf_L qs rho Eb R2) in *.
  destruct (Rle_lt_dec 0 y) as [Hy | Hy].
  - rewrite Rabs_right by lra. nra.
  - rewrite Rabs_left by lra. nra.
Qed.

(* En la region de valencias acotadas: nu (phi - phi_star) <= |g|^2  y  nu |q - q_star|^2 <= 4 (phi - phi_star). *)
Lemma rf_grad_dominates (qs q : nat -> R) (L rho : R) :
  (forall j, (j <= d)%nat -> g qs j = 0) -> 0 <= L -> 0 < rho -> rc_adm n d e rho ->
  (forall i, (i <= n)%nat -> Rabs (dt (fun j => q j - qs j) i) <= L) ->
  rf_nu qs rho L * (phi q - phi qs) <= pr (g q) (g q).
Proof.
  intros Hqs HL Hrho Hadm HxL. set (u := fun j => q j - qs j).
  set (nu := rf_nu qs rho L).
  assert (Hnu : 0 < nu) by (apply rf_nu_pos; exact Hrho).
  set (M := pr u (g q)). set (Pq := pr u u). set (Gt := pr (g q) (g q)).
  assert (HSM : nu * Pq <= M) by (apply rc_strong_mono; [exact Hqs | exact HL | lra | exact Hadm | exact HxL]).
  assert (HE : phi q - phi qs <= M).
  { pose proof (fel_ascent n d s e q qs) as Ha. rewrite rc_pair_flip in Ha. fold u in Ha. unfold M. lra. }
  pose proof (rc_cs d u (g q)) as HCS. fold M Pq Gt in HCS.
  pose proof (rc_pr_nonneg d u) as HP0. fold Pq in HP0.
  pose proof (rc_pr_nonneg d (g q)) as HG0. fold Gt in HG0.
  assert (HM0 : 0 <= M) by (apply (Rle_trans _ (nu * Pq)); [apply Rmult_le_pos; lra | exact HSM]).
  assert (HcM : nu * M <= Gt).
  { destruct (Rle_lt_or_eq_dec _ _ HM0) as [HMp | HMz].
    - assert (A1 : nu * (M * M) <= nu * (Pq * Gt)) by (apply Rmult_le_compat_l; lra).
      assert (A2 : nu * Pq * Gt <= M * Gt) by (apply Rmult_le_compat_r; lra).
      apply (Rmult_le_reg_r M); [exact HMp |].
      replace (nu * M * M) with (nu * (M * M)) by ring.
      replace (Gt * M) with (M * Gt) by ring.
      replace (nu * (Pq * Gt)) with (nu * Pq * Gt) in A1 by ring. lra.
    - rewrite <- HMz. lra. }
  assert (nu * (phi q - phi qs) <= nu * M) by (apply Rmult_le_compat_l; lra). lra.
Qed.

Lemma rf_midpoint (qs q : nat -> R) (L rho : R) :
  (forall j, (j <= d)%nat -> g qs j = 0) -> 0 <= L -> 0 < rho -> rc_adm n d e rho ->
  (forall i, (i <= n)%nat -> Rabs (dt (fun j => q j - qs j) i) <= L) ->
  rf_nu qs rho L * pr (fun j => q j - qs j) (fun j => q j - qs j) <= 4 * (phi q - phi qs).
Proof.
  intros Hqs HL Hrho Hadm HxL.
  set (m := fun j => (q j + qs j) / 2).
  set (u := fun j => q j - qs j).
  set (um := fun j => m j - qs j).
  assert (Hdm : forall i, dt um i = / 2 * dt u i).
  { intro i. unfold fel_dot, um, u, m. rewrite <- mej_sum_scal. apply mej_sum_ext. intros; field. }
  assert (HxLm : forall i, (i <= n)%nat -> Rabs (dt um i) <= L).
  { intros i Hi. rewrite Hdm, Rabs_mult, Rabs_right by lra. pose proof (HxL i Hi). fold u in H.
    pose proof (Rabs_pos (dt u i)). lra. }
  pose proof (rc_strong_mono n d s e qs m L rho Hqs HL (Rlt_le _ _ Hrho) Hadm HxLm) as HSM. fold um in HSM.
  change (exp (- L) * exp (- L) * rc_min (w qs) n * (rho * rho)) with (rf_nu qs rho L) in HSM.
  pose proof (fel_ascent n d s e m q) as Ha.
  assert (Hqm : pr (fun j => q j - m j) (g m) = pr um (g m)).
  { unfold fel_pair. apply mej_sum_ext. intros j _. unfold um, m. field. }
  rewrite Hqm in Ha.
  pose proof (fel_equilibrium_is_global_min n d s e qs m Hqs) as Hmin.
  assert (Huu : pr um um = / 4 * pr u u).
  { unfold fel_pair. rewrite <- mej_sum_scal. apply mej_sum_ext. intros j _. unfold um, u, m. field. }
  rewrite Huu in HSM.
  replace (rf_nu qs rho L * (/ 4 * pr u u)) with (/ 4 * (rf_nu qs rho L * pr u u)) in HSM by ring.
  lra.
Qed.

(* La derivada de phi a lo largo de una curva q(t): <q'(t), g(q(t))>. *)
Lemma rf_dphi (q q' : R -> nat -> R) (t : R) :
  (forall j, (j <= d)%nat -> derivable_pt_lim (fun tau => q tau j) t (q' t j)) ->
  derivable_pt_lim (fun tau => phi (q tau)) t (pr (q' t) (g (q t))).
Proof.
  intro Hd.
  set (a := fun i tau => mej_logit d s e (q tau) i).
  assert (Ha : forall i, derivable_pt_lim (a i) t (dt (q' t) i)).
  { intro i. unfold a, mej_logit, fel_dot. apply rf_dplus_const.
    apply (rf_dsum (fun j tau => q tau j * e i j) (fun j tau => q' tau j * e i j)).
    intros j Hj. apply rf_dmul_const. apply Hd. exact Hj. }
  assert (HZ : derivable_pt_lim (fun tau => sum_f_R0 (fun i => exp (a i tau)) n) t
                 (sum_f_R0 (fun i => exp (a i t) * dt (q' t) i) n)).
  { apply (rf_dsum (fun i tau => exp (a i tau)) (fun i tau => exp (a i tau) * dt (q' tau) i)).
    intros i _.
    pose proof (derivable_pt_lim_comp (a i) exp t (dt (q' t) i) (exp (a i t)) (Ha i) (derivable_pt_lim_exp _)) as H.
    exact H. }
  set (Z := fun tau => sum_f_R0 (fun i => exp (a i tau)) n).
  assert (HZp : 0 < Z t) by (apply mej_sum_pos; intros; apply exp_pos).
  pose proof (derivable_pt_lim_comp Z ln t _ _ HZ (derivable_pt_lim_ln (Z t) HZp)) as H.
  assert (Hval : / Z t * sum_f_R0 (fun i => exp (a i t) * dt (q' t) i) n = pr (q' t) (g (q t))).
  { rewrite <- (fel_mean_dot n d s e (q t) (q' t)). rewrite <- mej_sum_scal.
    apply mej_sum_ext. intros i _. unfold fel_w, mej_w, Z, a, mej_Z. unfold Rdiv. ring. }
  rewrite Hval in H. exact H.
Qed.

Lemma rf_dminus_const (f : R -> R) (c t l : R) :
  derivable_pt_lim f t l -> derivable_pt_lim (fun s => f s - c) t l.
Proof.
  intro H. pose proof (derivable_pt_lim_minus f (fun _ => c) t l 0 H (derivable_pt_lim_const c t)) as H2.
  replace l with (l - 0) by ring. exact H2.
Qed.

(* PROPOSICION 24(i), EL FLUJO, en la consulta: a lo largo de TODA solucion de dq/dt = K g(q),
   con lazo disipativo, regiones admisibles y un equilibrio q_star,
   nu |q(t) - q_star|^2 <= 4 (phi(q0) - phi_star) e^(-kappa nu t),
   con nu la constante del subnivel {phi - phi_star <= Eb}. *)
Theorem rf_flow_converges (K : nat -> nat -> R) (kappa R2 rho Eb : R) (q q' : R -> nat -> R) (qs : nat -> R) :
  (forall t j, (j <= d)%nat -> derivable_pt_lim (fun tau => q tau j) t (q' t j)) ->
  (forall t j, (j <= d)%nat -> q' t j = rc_Kv d K (g (q t)) j) ->
  0 < kappa -> (forall v, fel_quad d K v <= - kappa * pr v v) ->
  (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  0 < rho -> rc_adm n d e rho ->
  (forall j, (j <= d)%nat -> g qs j = 0) ->
  phi (q 0) - phi qs <= Eb ->
  forall t, 0 <= t ->
    phi (q t) - phi qs <= (phi (q 0) - phi qs) *
      exp (- (kappa * rf_nu qs rho (rf_L qs rho Eb R2)) * t) /\
    rf_nu qs rho (rf_L qs rho Eb R2) * pr (fun j => q t j - qs j) (fun j => q t j - qs j)
      <= 4 * (phi (q 0) - phi qs) * exp (- (kappa * rf_nu qs rho (rf_L qs rho Eb R2)) * t).
Proof.
  intros Hder Hode Hk HK HR Hrho Hadm Hqs HE0.
  set (L := rf_L qs rho Eb R2). set (nu := rf_nu qs rho L).
  assert (Hnu : 0 < nu) by (apply rf_nu_pos; exact Hrho).
  set (c := kappa * nu). assert (Hc : 0 < c) by (apply Rmult_lt_0_compat; lra).
  set (E := fun tau => phi (q tau) - phi qs).
  set (E' := fun tau => pr (q' tau) (g (q tau))).
  set (G := fun tau => pr (g (q tau)) (g (q tau))).
  assert (HdE : forall tau, derivable_pt_lim E tau (E' tau)).
  { intro tau. unfold E, E'. apply rf_dminus_const. apply rf_dphi. intros j Hj. apply Hder. exact Hj. }
  assert (HE'G : forall tau, E' tau <= - kappa * G tau).
  { intro tau. unfold E', G.
    assert (Hq : pr (q' tau) (g (q tau)) = fel_quad d K (g (q tau))).
    { rewrite rf_pr_sym. unfold fel_quad, fel_pair. apply mej_sum_ext. intros j Hj.
      rewrite (Hode tau j Hj). reflexivity. }
    rewrite Hq. apply HK. }
  assert (HG0 : forall tau, 0 <= G tau) by (intro; apply rc_pr_nonneg).
  assert (HE'0 : forall tau, 0 <= tau -> E' tau <= 0).
  { intros tau _. pose proof (HE'G tau). pose proof (HG0 tau). assert (0 <= kappa * G tau) by (apply Rmult_le_pos; lra). lra. }
  assert (Hmono : forall tau, 0 <= tau -> E tau <= E 0) by (apply rf_nonincr with E'; assumption).
  assert (Hval : forall tau, 0 <= tau ->
            0 <= L /\ forall i, (i <= n)%nat -> Rabs (dt (fun j => q tau j - qs j) i) <= L).
  { intros tau Htau. apply rf_valence; try assumption. pose proof (Hmono tau Htau). unfold E in *. lra. }
  assert (HE'c : forall tau, 0 <= tau -> E' tau <= - c * E tau).
  { intros tau Htau. destruct (Hval tau Htau) as [HL0 HxL].
    pose proof (rf_grad_dominates qs (q tau) L rho Hqs HL0 Hrho Hadm HxL) as Hgd. fold nu in Hgd.
    pose proof (HE'G tau). unfold G in *. unfold E.
    assert (kappa * (nu * (phi (q tau) - phi qs)) <= kappa * pr (g (q tau)) (g (q tau)))
      by (apply Rmult_le_compat_l; lra).
    unfold c. lra. }
  (* h = E e^(c t) no crece *)
  set (h := fun tau => E tau * exp (tau * c)).
  set (h' := fun tau => E' tau * exp (tau * c) + E tau * (exp (tau * c) * (1 * c))).
  assert (Hdh : forall tau, derivable_pt_lim h tau (h' tau)).
  { intro tau. unfold h, h'.
    assert (Hlin : derivable_pt_lim (fun s => s * c) tau (1 * c)) by (apply rf_dmul_const; apply derivable_pt_lim_id).
    pose proof (derivable_pt_lim_comp (fun s => s * c) exp tau (1 * c) (exp (tau * c)) Hlin (derivable_pt_lim_exp _)) as Hex.
    pose proof (derivable_pt_lim_mult E (comp exp (fun s => s * c)) tau (E' tau) (exp (tau * c) * (1 * c)) (HdE tau) Hex) as Hm.
    exact Hm. }
  assert (Hh'0 : forall tau, 0 <= tau -> h' tau <= 0).
  { intros tau Htau. unfold h'. pose proof (HE'c tau Htau). pose proof (exp_pos (tau * c)) as Hx.
    assert (H1 : (E' tau + c * E tau) * exp (tau * c) <= 0 * exp (tau * c)) by (apply Rmult_le_compat_r; lra).
    replace (E' tau * exp (tau * c) + E tau * (exp (tau * c) * (1 * c))) with ((E' tau + c * E tau) * exp (tau * c)) by ring.
    lra. }
  intros t Ht.
  pose proof (rf_nonincr h h' Hdh Hh'0 t Ht) as Hht.
  unfold h in Hht. replace (0 * c) with 0 in Hht by ring. rewrite exp_0, Rmult_1_r in Hht.
  assert (HEt : E t <= E 0 * exp (- c * t)).
  { assert (Hm : E t * exp (t * c) * exp (- c * t) <= E 0 * exp (- c * t))
      by (apply Rmult_le_compat_r; [left; apply exp_pos | exact Hht]).
    rewrite Rmult_assoc, <- exp_plus in Hm. replace (t * c + - c * t) with 0 in Hm by ring.
    rewrite exp_0, Rmult_1_r in Hm. exact Hm. }
  split; [exact HEt |].
  destruct (Hval t Ht) as [HL0 HxL].
  pose proof (rf_midpoint qs (q t) L rho Hqs HL0 Hrho Hadm HxL) as Hmid. fold nu in Hmid.
  unfold E in HEt. fold c.
  assert (4 * (phi (q t) - phi qs) <= 4 * ((phi (q 0) - phi qs) * exp (- c * t))) by lra.
  replace (4 * (phi (q 0) - phi qs) * exp (- c * t)) with (4 * ((phi (q 0) - phi qs) * exp (- c * t))) by ring.
  lra.
Qed.

(* El gap inicial esta controlado por la distancia inicial: phi(q0) - phi_star <= R_C |q0 - q_star|. *)
Lemma rf_gap_by_distance (qs q : nat -> R) (R2 : R) :
  (forall j, (j <= d)%nat -> g qs j = 0) -> (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  (phi q - phi qs) * (phi q - phi qs) <= pr (fun j => q j - qs j) (fun j => q j - qs j) * R2.
Proof.
  intros Hqs HR. set (u := fun j => q j - qs j).
  pose proof (fel_ascent n d s e q qs) as Ha. rewrite rc_pair_flip in Ha. fold u in Ha.
  pose proof (fel_equilibrium_is_global_min n d s e qs q Hqs) as Hmin.
  pose proof (rc_cs d u (g q)) as HCS.
  pose proof (rc_g_bound n d s e R2 q HR) as HgR.
  pose proof (rc_pr_nonneg d u) as Hu0. pose proof (rc_pr_nonneg d (g q)) as Hg0.
  set (M := pr u (g q)) in *.
  assert (H0 : 0 <= phi q - phi qs) by lra.
  assert (HEM : (phi q - phi qs) * (phi q - phi qs) <= M * M) by (apply Rmult_le_compat; lra).
  assert (pr u u * pr (g q) (g q) <= pr u u * R2) by (apply Rmult_le_compat_l; lra).
  lra.
Qed.

Lemma rf_exp_le_1 (x t : R) : 0 <= x -> 0 <= t -> exp (- x * t) <= 1.
Proof.
  intros Hx Ht. rewrite <- exp_0. apply rc_exp_mono.
  assert (0 <= x * t) by (apply Rmult_le_pos; lra). lra.
Qed.

(* Estabilidad de Lyapunov, uniforme sobre las soluciones. *)
Theorem rf_flow_stable (K : nat -> nat -> R) (kappa R2 rho : R) (qs : nat -> R) :
  0 < kappa -> (forall v, fel_quad d K v <= - kappa * pr v v) ->
  (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  0 < rho -> rc_adm n d e rho ->
  (forall j, (j <= d)%nat -> g qs j = 0) ->
  forall eps, 0 < eps -> exists r, 0 < r /\
    forall q q' : R -> nat -> R,
      (forall t j, (j <= d)%nat -> derivable_pt_lim (fun tau => q tau j) t (q' t j)) ->
      (forall t j, (j <= d)%nat -> q' t j = rc_Kv d K (g (q t)) j) ->
      pr (fun j => q 0 j - qs j) (fun j => q 0 j - qs j) < r ->
      forall t, 0 <= t -> pr (fun j => q t j - qs j) (fun j => q t j - qs j) < eps.
Proof.
  intros Hk HK HR Hrho Hadm Hqs eps Heps.
  assert (HR0 : 0 <= R2).
  { pose proof (rc_pr_nonneg d (e 0%nat)). pose proof (HR 0%nat (Nat.le_0_l n)). lra. }
  set (nu1 := rf_nu qs rho (rf_L qs rho 1 R2)).
  assert (Hnu1 : 0 < nu1) by (apply rf_nu_pos; exact Hrho).
  set (m := Rmin 1 (eps * nu1 / 8)).
  assert (Hm : 0 < m) by (apply Rmin_glb_lt; [lra | apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat |]; lra]).
  assert (Hm1 : m <= 1) by apply Rmin_l.
  assert (Hm2 : m <= eps * nu1 / 8) by apply Rmin_r.
  exists (m * m / (R2 + 1)). split; [apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat |]; lra |].
  intros q q' Hder Hode H0 t Ht.
  set (P0 := pr (fun j => q 0 j - qs j) (fun j => q 0 j - qs j)) in *.
  set (E0 := phi (q 0) - phi qs).
  assert (HE0p : 0 <= E0) by (unfold E0; pose proof (fel_equilibrium_is_global_min n d s e qs (q 0) Hqs); lra).
  pose proof (rf_gap_by_distance qs (q 0) R2 Hqs HR) as Hgap. fold P0 E0 in Hgap.
  pose proof (rc_pr_nonneg d (fun j => q 0 j - qs j)) as HP0. fold P0 in HP0.
  assert (HPR : P0 * R2 <= P0 * (R2 + 1)) by (apply Rmult_le_compat_l; lra).
  assert (HPm : P0 * (R2 + 1) < m * m).
  { apply (Rmult_lt_reg_r (/ (R2 + 1))); [apply Rinv_0_lt_compat; lra |].
    replace (P0 * (R2 + 1) * / (R2 + 1)) with P0 by (field; lra). exact H0. }
  assert (HEm : E0 < m) by nra.
  destruct (rf_flow_converges K kappa R2 rho 1 q q' qs Hder Hode Hk HK HR Hrho Hadm Hqs ltac:(fold E0; lra) t Ht)
    as [_ Hb]. fold nu1 in Hb. fold E0 in Hb.
  pose proof (rf_exp_le_1 (kappa * nu1) t ltac:(apply Rmult_le_pos; lra) Ht) as Hx.
  pose proof (exp_pos (- (kappa * nu1) * t)) as Hx0.
  assert (H4 : 4 * E0 * exp (- (kappa * nu1) * t) <= 4 * E0 * 1)
    by (apply Rmult_le_compat_l; [lra | exact Hx]).
  assert (Hlt : nu1 * pr (fun j => q t j - qs j) (fun j => q t j - qs j) < nu1 * eps).
  { assert (4 * E0 < eps * nu1) by lra. lra. }
  apply (Rmult_lt_reg_l nu1); [exact Hnu1 | exact Hlt].
Qed.

(* Atraccion global, con tasa: toda solucion converge a q_star exponencialmente. *)
Theorem rf_flow_attractive (K : nat -> nat -> R) (kappa R2 rho : R) (q q' : R -> nat -> R) (qs : nat -> R) :
  (forall t j, (j <= d)%nat -> derivable_pt_lim (fun tau => q tau j) t (q' t j)) ->
  (forall t j, (j <= d)%nat -> q' t j = rc_Kv d K (g (q t)) j) ->
  0 < kappa -> (forall v, fel_quad d K v <= - kappa * pr v v) ->
  (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  0 < rho -> rc_adm n d e rho ->
  (forall j, (j <= d)%nat -> g qs j = 0) ->
  exists A c, 0 <= A /\ 0 < c /\
    forall t, 0 <= t -> pr (fun j => q t j - qs j) (fun j => q t j - qs j) <= A * exp (- c * t).
Proof.
  intros Hder Hode Hk HK HR Hrho Hadm Hqs.
  set (E0 := phi (q 0) - phi qs).
  assert (HE0p : 0 <= E0) by (unfold E0; pose proof (fel_equilibrium_is_global_min n d s e qs (q 0) Hqs); lra).
  set (nu := rf_nu qs rho (rf_L qs rho E0 R2)).
  assert (Hnu : 0 < nu) by (apply rf_nu_pos; exact Hrho).
  exists (4 * E0 / nu), (kappa * nu). split; [| split].
  - unfold Rdiv. apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; exact Hnu].
  - apply Rmult_lt_0_compat; lra.
  - intros t Ht.
    destruct (rf_flow_converges K kappa R2 rho E0 q q' qs Hder Hode Hk HK HR Hrho Hadm Hqs ltac:(unfold E0; lra) t Ht)
      as [_ Hb]. fold nu in Hb. fold E0 in Hb.
    apply (Rmult_le_reg_l nu); [exact Hnu |].
    replace (nu * (4 * E0 / nu * exp (- (kappa * nu) * t))) with (4 * E0 * exp (- (kappa * nu) * t)) by (field; lra).
    exact Hb.
Qed.

(* ===== EN EL ESTADO p: dp/dt = b(p) = W_v <C>_w, consulta W_q p / T. ===== *)

Definition rf_solves (Wq Wv : nat -> nat -> R) (T : R) (p p' : R -> nat -> R) : Prop :=
  (forall t j, (j <= d)%nat -> derivable_pt_lim (fun tau => p tau j) t (p' t j)) /\
  (forall t j, (j <= d)%nat -> p' t j = rc_Kv d Wv (g (rc_qof d Wq T (p t))) j).

Definition rf_Kq (Wq Wv : nat -> nat -> R) (T : R) (j k : nat) : R := rc_mat d Wq Wv j k / T.

(* La consulta de una solucion en el estado resuelve la ecuacion de la consulta con K = W_q W_v / T. *)
Lemma rf_query_solves (Wq Wv : nat -> nat -> R) (T : R) (p p' : R -> nat -> R) :
  0 < T -> rf_solves Wq Wv T p p' ->
  (forall t j, (j <= d)%nat -> derivable_pt_lim (fun tau => rc_qof d Wq T (p tau) j) t
                                  (rc_Kv d (rf_Kq Wq Wv T) (g (rc_qof d Wq T (p t))) j)).
Proof.
  intros HT [Hder Hode] t j Hj.
  assert (H : derivable_pt_lim (fun tau => sum_f_R0 (fun l => Wq j l * p tau l) d * / T) t
                (sum_f_R0 (fun l => Wq j l * p' t l) d * / T)).
  { apply rf_dmul_const.
    apply (rf_dsum (fun l tau => Wq j l * p tau l) (fun l tau => Wq j l * p' tau l)).
    intros l Hl.
    exact (rf_dconst_mul (fun tau => p tau l) (Wq j l) t (p' t l) (Hder t l Hl)). }
  set (G := g (rc_qof d Wq T (p t))).
  assert (Hv : sum_f_R0 (fun l => Wq j l * p' t l) d * / T = rc_Kv d (rf_Kq Wq Wv T) G j).
  { rewrite (mej_sum_ext (fun l => Wq j l * p' t l) (fun l => sum_f_R0 (fun k => Wq j l * (Wv l k * G k)) d)).
    2:{ intros l Hl. rewrite (Hode t l Hl). unfold rc_Kv. fold G. rewrite <- mej_sum_scal. reflexivity. }
    rewrite mej_sum_swap. unfold rc_Kv, rf_Kq, rc_mat. rewrite Rmult_comm, <- mej_sum_scal.
    apply mej_sum_ext. intros k _.
    rewrite (mej_sum_ext (fun l => Wq j l * (Wv l k * G k)) (fun l => G k * (Wq j l * Wv l k))) by (intros; ring).
    rewrite mej_sum_scal. field. lra. }
  rewrite <- Hv. unfold rc_qof, Rdiv. exact H.
Qed.

Lemma rf_Kq_dissipative (Wq Wv : nat -> nat -> R) (T kappa : R) :
  0 < T -> (forall v, fel_quad d (rc_mat d Wq Wv) v <= - kappa * pr v v) ->
  forall v, fel_quad d (rf_Kq Wq Wv T) v <= - (kappa / T) * pr v v.
Proof.
  intros HT HK v.
  assert (E : fel_quad d (rf_Kq Wq Wv T) v = / T * fel_quad d (rc_mat d Wq Wv) v).
  { unfold fel_quad, rf_Kq. rewrite <- mej_sum_scal. apply mej_sum_ext. intros j _.
    rewrite (mej_sum_ext (fun k => rc_mat d Wq Wv j k / T * v k) (fun k => / T * (rc_mat d Wq Wv j k * v k)))
      by (intros; unfold Rdiv; ring).
    rewrite mej_sum_scal. ring. }
  rewrite E. pose proof (HK v). assert (0 < / T) by (apply Rinv_0_lt_compat; lra).
  assert (/ T * fel_quad d (rc_mat d Wq Wv) v <= / T * (- kappa * pr v v)) by (apply Rmult_le_compat_l; lra).
  unfold Rdiv. lra.
Qed.

(* p - p_star = T Mi (q - q_star): |p - p_star|^2 <= T^2 |Mi|_F^2 |q - q_star|^2. *)
Lemma rf_state_dist (Wq Mi : nat -> nat -> R) (T : R) (x xs : nat -> R) :
  0 < T ->
  (forall y j, (j <= d)%nat -> sum_f_R0 (fun l => Mi j l * sum_f_R0 (fun k => Wq l k * y k) d) d = y j) ->
  pr (fun j => x j - xs j) (fun j => x j - xs j) <=
  T * T * sum_f_R0 (fun j => pr (Mi j) (Mi j)) d *
  pr (fun j => rc_qof d Wq T x j - rc_qof d Wq T xs j) (fun j => rc_qof d Wq T x j - rc_qof d Wq T xs j).
Proof.
  intros HT HMi.
  set (dq := fun j => rc_qof d Wq T x j - rc_qof d Wq T xs j).
  set (F := sum_f_R0 (fun j => pr (Mi j) (Mi j)) d).
  assert (Hrep : forall j, (j <= d)%nat -> x j - xs j = T * rc_Kv d Mi dq j).
  { intros j Hj. rewrite <- (HMi (fun k => x k - xs k) j Hj).
    unfold rc_Kv. rewrite <- mej_sum_scal. apply mej_sum_ext. intros l Hl.
    unfold dq, rc_qof.
    rewrite (mej_sum_ext (fun k => Wq l k * (x k - xs k)) (fun k => Wq l k * x k + (-1) * (Wq l k * xs k)))
      by (intros; ring).
    rewrite mej_sum_add, mej_sum_scal. field. lra. }
  assert (Hpp : pr (fun j => x j - xs j) (fun j => x j - xs j) = T * T * pr (rc_Kv d Mi dq) (rc_Kv d Mi dq)).
  { unfold fel_pair at 1. rewrite (mej_sum_ext _ (fun j => T * T * (rc_Kv d Mi dq j * rc_Kv d Mi dq j))).
    - rewrite mej_sum_scal. reflexivity.
    - intros j Hj. rewrite (Hrep j Hj). ring. }
  rewrite Hpp. pose proof (rc_frobenius d Mi dq) as Hfr. fold F in Hfr.
  assert (0 <= T * T) by nra.
  assert (T * T * pr (rc_Kv d Mi dq) (rc_Kv d Mi dq) <= T * T * (F * pr dq dq)) by (apply Rmult_le_compat_l; lra).
  replace (T * T * F * pr dq dq) with (T * T * (F * pr dq dq)) by ring. lra.
Qed.

(* |q - q_star|^2 <= |W_q|_F^2 / T^2 |p - p_star|^2. *)
Lemma rf_query_dist (Wq : nat -> nat -> R) (T : R) (x xs : nat -> R) :
  0 < T ->
  pr (fun j => rc_qof d Wq T x j - rc_qof d Wq T xs j) (fun j => rc_qof d Wq T x j - rc_qof d Wq T xs j) <=
  sum_f_R0 (fun j => pr (Wq j) (Wq j)) d / (T * T) * pr (fun j => x j - xs j) (fun j => x j - xs j).
Proof.
  intro HT. set (u := fun j => x j - xs j).
  assert (Hq : forall j, rc_qof d Wq T x j - rc_qof d Wq T xs j = / T * rc_Kv d Wq u j).
  { intro j. unfold rc_qof, rc_Kv, u.
    rewrite (mej_sum_ext (fun k => Wq j k * (x k - xs k)) (fun k => Wq j k * x k + (-1) * (Wq j k * xs k)))
      by (intros; ring).
    rewrite mej_sum_add, mej_sum_scal. field. lra. }
  assert (Hpp : pr (fun j => rc_qof d Wq T x j - rc_qof d Wq T xs j) (fun j => rc_qof d Wq T x j - rc_qof d Wq T xs j)
                = / (T * T) * pr (rc_Kv d Wq u) (rc_Kv d Wq u)).
  { unfold fel_pair. rewrite <- mej_sum_scal. apply mej_sum_ext. intros j _. rewrite Hq. field. lra. }
  rewrite Hpp. pose proof (rc_frobenius d Wq u) as Hfr.
  assert (0 < / (T * T)) by (apply Rinv_0_lt_compat; nra).
  assert (/ (T * T) * pr (rc_Kv d Wq u) (rc_Kv d Wq u) <= / (T * T) * (sum_f_R0 (fun j => pr (Wq j) (Wq j)) d * pr u u))
    by (apply Rmult_le_compat_l; lra).
  unfold Rdiv. lra.
Qed.

(* PROPOSICION 24(i), EL FLUJO, EN EL ESTADO: con lazo W_qv = W_q W_v disipativo
   (v^T W_qv v <= -kappa |v|^2), W_q invertible, regiones admisibles y un equilibrio p_star,
   p_star es GLOBALMENTE ASINTOTICAMENTE ESTABLE para dp/dt = W_v <C>_w: toda solucion
   converge a el a tasa exponencial, y es estable de Lyapunov uniformemente. *)
Theorem proposicion24_i_flow (Wq Wv Mi : nat -> nat -> R) (T kappa R2 rho : R) (ps : nat -> R) :
  0 < T ->
  (forall y j, (j <= d)%nat -> sum_f_R0 (fun l => Mi j l * sum_f_R0 (fun k => Wq l k * y k) d) d = y j) ->
  0 < kappa -> (forall v, fel_quad d (rc_mat d Wq Wv) v <= - kappa * pr v v) ->
  (forall i, (i <= n)%nat -> pr (e i) (e i) <= R2) ->
  0 < rho -> rc_adm n d e rho ->
  (forall j, (j <= d)%nat -> g (rc_qof d Wq T ps) j = 0) ->
  (forall p p', rf_solves Wq Wv T p p' ->
     exists A c, 0 <= A /\ 0 < c /\
       forall t, 0 <= t -> pr (fun j => p t j - ps j) (fun j => p t j - ps j) <= A * exp (- c * t)) /\
  (forall eps, 0 < eps -> exists r, 0 < r /\
     forall p p', rf_solves Wq Wv T p p' ->
       pr (fun j => p 0 j - ps j) (fun j => p 0 j - ps j) < r ->
       forall t, 0 <= t -> pr (fun j => p t j - ps j) (fun j => p t j - ps j) < eps).
Proof.
  intros HT HMi Hk HK HR Hrho Hadm Hps.
  assert (HkT : 0 < kappa / T) by (apply Rdiv_lt_0_compat; lra).
  pose proof (rf_Kq_dissipative Wq Wv T kappa HT HK) as HKq.
  set (qs := rc_qof d Wq T ps).
  set (F := sum_f_R0 (fun j => pr (Mi j) (Mi j)) d).
  set (FW := sum_f_R0 (fun j => pr (Wq j) (Wq j)) d).
  assert (HF : 0 <= F) by (apply rc_sum_nonneg; intros; apply rc_pr_nonneg).
  assert (HFW : 0 <= FW) by (apply rc_sum_nonneg; intros; apply rc_pr_nonneg).
  assert (HTT : 0 < T * T) by nra.
  split.
  - intros p p' Hsol.
    destruct (rf_flow_attractive (rf_Kq Wq Wv T) (kappa / T) R2 rho
                (fun tau => rc_qof d Wq T (p tau))
                (fun tau j => rc_Kv d (rf_Kq Wq Wv T) (g (rc_qof d Wq T (p tau))) j) qs
                (rf_query_solves Wq Wv T p p' HT Hsol) (fun _ _ _ => eq_refl) HkT HKq HR Hrho Hadm Hps)
      as [A [c [HA [Hc Hb]]]].
    exists (T * T * F * A), c. split; [| split; [exact Hc |]].
    + apply Rmult_le_pos; [apply Rmult_le_pos; lra | exact HA].
    + intros t Ht. pose proof (rf_state_dist Wq Mi T (p t) ps HT HMi) as Hd. fold F in Hd.
      pose proof (Hb t Ht) as Hbt. cbv beta in Hbt. fold qs in Hd.
      assert (0 <= T * T * F) by (apply Rmult_le_pos; lra).
      assert (T * T * F * pr (fun j => rc_qof d Wq T (p t) j - qs j) (fun j => rc_qof d Wq T (p t) j - qs j)
              <= T * T * F * (A * exp (- c * t))) by (apply Rmult_le_compat_l; lra).
      replace (T * T * F * A * exp (- c * t)) with (T * T * F * (A * exp (- c * t))) by ring. lra.
  - intros eps Heps.
    set (eps' := eps / (T * T * F + 1)).
    assert (Heps' : 0 < eps') by (apply Rdiv_lt_0_compat; [lra | assert (0 <= T * T * F) by (apply Rmult_le_pos; lra); lra]).
    destruct (rf_flow_stable (rf_Kq Wq Wv T) (kappa / T) R2 rho qs HkT HKq HR Hrho Hadm Hps eps' Heps')
      as [r' [Hr' Hst]].
    exists (r' * (T * T) / (FW + 1)). split; [apply Rdiv_lt_0_compat; [apply Rmult_lt_0_compat |]; lra |].
    intros p p' Hsol H0 t Ht.
    assert (Hq0 : pr (fun j => rc_qof d Wq T (p 0) j - qs j) (fun j => rc_qof d Wq T (p 0) j - qs j) < r').
    { pose proof (rf_query_dist Wq T (p 0) ps HT) as Hqd. fold FW qs in Hqd.
      apply (Rle_lt_trans _ _ _ Hqd).
      assert (Hle : FW / (T * T) * pr (fun j => p 0 j - ps j) (fun j => p 0 j - ps j)
                    <= FW / (T * T) * (r' * (T * T) / (FW + 1))).
      { apply Rmult_le_compat_l; [apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra] | lra]. }
      apply (Rle_lt_trans _ _ _ Hle).
      replace (FW / (T * T) * (r' * (T * T) / (FW + 1))) with (r' * (FW / (FW + 1))) by (field; lra).
      assert (FW / (FW + 1) < 1).
      { apply (Rmult_lt_reg_r (FW + 1)); [lra |]. replace (FW / (FW + 1) * (FW + 1)) with FW by (field; lra). lra. }
      assert (r' * (FW / (FW + 1)) < r' * 1) by (apply Rmult_lt_compat_l; lra). lra. }
    pose proof (Hst (fun tau => rc_qof d Wq T (p tau))
                    (fun tau j => rc_Kv d (rf_Kq Wq Wv T) (g (rc_qof d Wq T (p tau))) j)
                    (rf_query_solves Wq Wv T p p' HT Hsol) (fun _ _ _ => eq_refl) Hq0 t Ht) as Hqt.
    cbv beta in Hqt.
    pose proof (rf_state_dist Wq Mi T (p t) ps HT HMi) as Hd. fold F qs in Hd.
    assert (HTF : 0 <= T * T * F) by (apply Rmult_le_pos; lra).
    assert (Hm : T * T * F * pr (fun j => rc_qof d Wq T (p t) j - qs j) (fun j => rc_qof d Wq T (p t) j - qs j)
                 <= T * T * F * eps') by (apply Rmult_le_compat_l; lra).
    assert (Hfin : T * T * F * eps' < eps).
    { unfold eps'. apply (Rmult_lt_reg_r (T * T * F + 1)); [lra |].
      replace (T * T * F * (eps / (T * T * F + 1)) * (T * T * F + 1)) with (T * T * F * eps) by (field; lra).
      nra. }
    lra.
Qed.

End Flow.

(* NO VACUIDAD CON UNA ORBITA QUE SE MUEVE: regiones +1 y -1, lazo -1. La ecuacion es
   dq/dt = -tanh q, con solucion explicita sinh q(t) = e^(-t), es decir
   q(t) = ln (e^(-t) + sqrt (e^(-2t) + 1)). Todas las hipotesis valen y la orbita converge. *)
Definition rf_pm_y (t : R) : R := exp (- t).
Definition rf_pm_S (t : R) : R := sqrt (rf_pm_y t * rf_pm_y t + 1).
Definition rf_pm_q (t : R) (j : nat) : R := ln (rf_pm_y t + rf_pm_S t).
Definition rf_pm_q' (t : R) (j : nat) : R := - (rf_pm_y t / rf_pm_S t).

Lemma rf_pm_facts (t : R) :
  0 < rf_pm_y t /\ 0 < rf_pm_S t /\ rf_pm_S t * rf_pm_S t = rf_pm_y t * rf_pm_y t + 1.
Proof.
  assert (Hy : 0 < rf_pm_y t) by apply exp_pos.
  assert (H1 : 0 < rf_pm_y t * rf_pm_y t + 1) by nra.
  split; [exact Hy | split]; unfold rf_pm_S.
  - apply sqrt_lt_R0. exact H1.
  - apply sqrt_sqrt. lra.
Qed.

Lemma rf_pm_deriv (t : R) (j : nat) : derivable_pt_lim (fun tau => rf_pm_q tau j) t (rf_pm_q' t j).
Proof.
  destruct (rf_pm_facts t) as [Hy [HS HSS]].
  assert (Hdy : derivable_pt_lim rf_pm_y t (- rf_pm_y t)).
  { unfold rf_pm_y.
    assert (Hn : derivable_pt_lim (fun s => - s) t (-1)).
    { pose proof (derivable_pt_lim_opp id t 1 (derivable_pt_lim_id t)) as H. exact H. }
    pose proof (derivable_pt_lim_comp (fun s => - s) exp t (-1) (exp (- t)) Hn (derivable_pt_lim_exp _)) as H.
    replace (- exp (- t)) with (exp (- t) * -1) by ring. exact H. }
  set (Y2 := fun tau => rf_pm_y tau * rf_pm_y tau + 1).
  assert (HdY2 : derivable_pt_lim Y2 t (- rf_pm_y t * rf_pm_y t + rf_pm_y t * - rf_pm_y t)).
  { unfold Y2. pose proof (derivable_pt_lim_mult rf_pm_y rf_pm_y t _ _ Hdy Hdy) as H.
    pose proof (derivable_pt_lim_plus (mult_fct rf_pm_y rf_pm_y) (fun _ => 1) t _ 0 H (derivable_pt_lim_const 1 t)) as H2.
    replace (- rf_pm_y t * rf_pm_y t + rf_pm_y t * - rf_pm_y t)
      with (- rf_pm_y t * rf_pm_y t + rf_pm_y t * - rf_pm_y t + 0) by ring. exact H2. }
  assert (HY2 : 0 < Y2 t) by (unfold Y2; nra).
  assert (HdS : derivable_pt_lim rf_pm_S t (/ (2 * sqrt (Y2 t)) * (- rf_pm_y t * rf_pm_y t + rf_pm_y t * - rf_pm_y t))).
  { pose proof (derivable_pt_lim_comp Y2 sqrt t _ _ HdY2 (derivable_pt_lim_sqrt (Y2 t) HY2)) as H. exact H. }
  change (sqrt (Y2 t)) with (rf_pm_S t) in HdS.
  assert (HA : 0 < rf_pm_y t + rf_pm_S t) by lra.
  pose proof (derivable_pt_lim_plus rf_pm_y rf_pm_S t _ _ Hdy HdS) as HdA.
  pose proof (derivable_pt_lim_comp (fun tau => rf_pm_y tau + rf_pm_S tau) ln t _ _ HdA
                (derivable_pt_lim_ln _ HA)) as H.
  unfold rf_pm_q, rf_pm_q'.
  replace (- (rf_pm_y t / rf_pm_S t))
    with (/ (rf_pm_y t + rf_pm_S t) *
          (- rf_pm_y t + / (2 * rf_pm_S t) * (- rf_pm_y t * rf_pm_y t + rf_pm_y t * - rf_pm_y t))).
  - exact H.
  - set (y := rf_pm_y t) in *. set (S := rf_pm_S t) in *.
    assert (E : - y + / (2 * S) * (- y * y + y * - y) = - y * (y + S) / S) by (field; lra).
    rewrite E. field. split; lra.
Qed.

Lemma rf_pm_ode (t : R) (j : nat) : (j <= 0)%nat ->
  rf_pm_q' t j = rc_Kv 0 (fun _ _ => -1) (fel_g 1 0 (fun _ => 0) mej_pm (rf_pm_q t)) j.
Proof.
  intro Hj. destruct (rf_pm_facts t) as [Hy [HS HSS]].
  unfold rc_Kv, fel_g, fel_w, mej_w, mej_logit, mej_Z, mej_pm. simpl.
  replace (0 + rf_pm_q t 0 * 1) with (rf_pm_q t 0) by ring.
  replace (0 + rf_pm_q t 0 * -1) with (- rf_pm_q t 0) by ring.
  set (y := rf_pm_y t) in *. set (S := rf_pm_S t) in *.
  assert (HA : 0 < y + S) by lra.
  assert (E1 : exp (rf_pm_q t 0) = y + S) by (unfold rf_pm_q; apply exp_ln; exact HA).
  rewrite exp_Ropp, E1. unfold rf_pm_q'. fold y S.
  assert (Hz : y * y + 1 - S * S = 0) by lra.
  assert (Hid : y * ((y + S) * (y + S) + 1) - S * ((y + S) * (y + S) - 1) = (y + S) * (y * y + 1 - S * S)) by ring.
  rewrite Hz, Rmult_0_r in Hid.
  set (A := y + S) in *.
  assert (HA2 : 0 < A * A + 1) by nra.
  assert (HAinv : 0 < / A) by (apply Rinv_0_lt_compat; lra).
  assert (HZ : 0 < A + / A) by lra.
  assert (Eg : A / (A + / A) * 1 + / A / (A + / A) * -1 = (A * A - 1) / (A * A + 1)).
  { field. split; lra. }
  assert (Eq : y / S = (A * A - 1) / (A * A + 1)).
  { apply (Rmult_eq_reg_r (S * (A * A + 1))); [| apply Rgt_not_eq; apply Rmult_lt_0_compat; lra].
    replace (y / S * (S * (A * A + 1))) with (y * (A * A + 1)) by (field; lra).
    replace ((A * A - 1) / (A * A + 1) * (S * (A * A + 1))) with (S * (A * A - 1)) by (field; lra).
    lra. }
  rewrite Eg, Eq. ring.
Qed.

(* La orbita arranca fuera del equilibrio: q(0) = ln (1 + sqrt 2) > 0. *)
Lemma rf_pm_moves : 0 < rf_pm_q 0 0%nat.
Proof.
  unfold rf_pm_q. destruct (rf_pm_facts 0) as [Hy [HS _]].
  assert (Hy0 : rf_pm_y 0 = 1) by (unfold rf_pm_y; rewrite Ropp_0; apply exp_0).
  assert (H : ln 1 < ln (rf_pm_y 0 + rf_pm_S 0)) by (apply ln_increasing; [lra | rewrite Hy0; lra]).
  rewrite ln_1 in H. exact H.
Qed.

Theorem rf_pm_flow_converges :
  exists A c, 0 <= A /\ 0 < c /\
    forall t, 0 <= t -> fel_pair 0 (fun j => rf_pm_q t j - 0) (fun j => rf_pm_q t j - 0) <= A * exp (- c * t).
Proof.
  apply (rf_flow_attractive 1 0 (fun _ => 0) mej_pm (fun _ _ => -1) 1 1 1 rf_pm_q rf_pm_q' (fun _ => 0)).
  - intros t j _. apply rf_pm_deriv.
  - intros t j Hj. apply rf_pm_ode. exact Hj.
  - lra.
  - intro v. unfold fel_quad, fel_pair. simpl. nra.
  - intros i Hi. unfold fel_pair, mej_pm. simpl. destruct i; lra.
  - lra.
  - exact rc_pm_admissible.
  - intros j Hj. replace j with 0%nat by lia. exact fel_pm_witness.
Qed.
