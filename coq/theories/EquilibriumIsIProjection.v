(* ==================================================================== *)
(* EquilibriumIsIProjection.v                                           *)
(*                                                                      *)
(* QUE ATIENDE UN JUGADOR EN EQUILIBRIO, y cuanto vale su energia libre *)
(* ahi. Logits a_i = s_i + <q,e_i>: s un prior (s = 0, atencion         *)
(* estandar), q la consulta efectiva (W_k^T W_q p / T: reglas,          *)
(* temperatura y estado entran SOLO por q).                             *)
(*                                                                      *)
(* En un equilibrio rapido con W_v inyectiva el centroide de Gibbs es   *)
(* cero (fast_equilibrium_is_exactly_zero_centroid). Se prueba:         *)
(*  mej_gibbs: la desigualdad de Gibbs, <a>_v + H(v) <= ln Z(a), para   *)
(*    toda distribucion v (via ln y <= y - 1).                          *)
(*  equilibrium_lnZ_is_entropy: en el equilibrio, ln Z = H(w) + <s>_w   *)
(*    -- el centroide cero mata la parte de q.                          *)
(*  equilibrium_is_the_I_projection: w maximiza H(v) + <s>_v entre      *)
(*    TODAS las distribuciones de centroide cero; equivalentemente      *)
(*    minimiza KL(v || pi_s): es la proyeccion-I del prior (Csiszar).   *)
(*  equilibrium_free_energy_is_rule_independent: dos consultas que      *)
(*    equilibran sobre las mismas regiones con el mismo prior dan el    *)
(*    MISMO ln Z -- cualesquiera reglas, cualquier temperatura. Sin     *)
(*    unicidad.                                                         *)
(*  equilibrium_is_max_entropy: con s = 0, la atencion de equilibrio es *)
(*    la de maxima entropia de centroide cero, y la energia libre de    *)
(*    equilibrio es -H_max(regiones).                                   *)
(*  mej_pm_is_equilibrium: no vacuidad (regiones +1, -1, q = 0).        *)
(*                                                                      *)
(* CONSECUENCIA (paper, K.1): como las regiones de P se leen del estado *)
(* de E, la energia libre de equilibrio de P depende de sus propias     *)
(* reglas solo a traves del estado del otro jugador.                    *)
(*                                                                      *)
(* ALCANCE: rama inyectiva (centroide cero). En la hoja (W_v singular)  *)
(* el equilibrio pide solo <e>_w en ker W_v y las reglas vuelven a      *)
(* importar. Existencia y unicidad con prior: el bloque nativo,         *)
(* FastEquilibriumExistsInteriorHull.v.                                 *)
(*                                                                      *)
(* 20 Qed, 0 Admitted, 0 Axiom, 0 Hypothesis.                          *)
(* ==================================================================== *)

Require Import Reals Lra Lia.
Open Scope R_scope.

Definition mej_logit (d : nat) (s : nat -> R) (e : nat -> nat -> R) (q : nat -> R) (i : nat) : R :=
  s i + sum_f_R0 (fun j => q j * e i j) d.
Definition mej_Z (n : nat) (a : nat -> R) : R := sum_f_R0 (fun i => exp (a i)) n.
Definition mej_w (n : nat) (a : nat -> R) (i : nat) : R := exp (a i) / mej_Z n a.
Definition mej_ent (n : nat) (v : nat -> R) : R := - sum_f_R0 (fun i => v i * ln (v i)) n.
Definition mej_dist (n : nat) (v : nat -> R) : Prop :=
  (forall i, (i <= n)%nat -> 0 < v i) /\ sum_f_R0 v n = 1.
Definition mej_centroid_zero (n d : nat) (e : nat -> nat -> R) (v : nat -> R) : Prop :=
  forall j, (j <= d)%nat -> sum_f_R0 (fun i => v i * e i j) n = 0.

Lemma mej_sum_ext (f g : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> f i = g i) -> sum_f_R0 f n = sum_f_R0 g n.
Proof.
  induction n as [| n IH]; intro H; simpl.
  - apply H; lia.
  - rewrite IH by (intros; apply H; lia). rewrite (H (S n)) by lia. reflexivity.
Qed.

Lemma mej_sum_le (f g : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> f i <= g i) -> sum_f_R0 f n <= sum_f_R0 g n.
Proof.
  induction n as [| n IH]; intro H; simpl.
  - apply H; lia.
  - apply Rplus_le_compat; [apply IH; intros; apply H; lia | apply H; lia].
Qed.

Lemma mej_sum_pos (f : nat -> R) (n : nat) :
  (forall i, (i <= n)%nat -> 0 < f i) -> 0 < sum_f_R0 f n.
Proof.
  induction n as [| n IH]; intro H; simpl.
  - apply H; lia.
  - apply Rplus_lt_0_compat; [apply IH; intros; apply H; lia | apply H; lia].
Qed.

Lemma mej_sum_add (f g : nat -> R) (n : nat) :
  sum_f_R0 (fun i => f i + g i) n = sum_f_R0 f n + sum_f_R0 g n.
Proof. induction n as [| n IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma mej_sum_scal (c : R) (f : nat -> R) (n : nat) :
  sum_f_R0 (fun i => c * f i) n = c * sum_f_R0 f n.
Proof. induction n as [| n IH]; simpl; [ring | rewrite IH; ring]. Qed.

Lemma mej_sum_swap (f : nat -> nat -> R) (n m : nat) :
  sum_f_R0 (fun i => sum_f_R0 (fun j => f i j) m) n =
  sum_f_R0 (fun j => sum_f_R0 (fun i => f i j) n) m.
Proof.
  induction n as [| n IH]; simpl.
  - reflexivity.
  - rewrite IH. rewrite <- mej_sum_add. reflexivity.
Qed.

Lemma mej_ln_le (y : R) : 0 < y -> ln y <= y - 1.
Proof.
  intro Hy. pose proof (exp_ineq1_le (ln y)) as H. rewrite exp_ln in H by exact Hy. lra.
Qed.

Lemma mej_ln_div (x y : R) : 0 < x -> 0 < y -> ln (x / y) = ln x - ln y.
Proof.
  intros Hx Hy. unfold Rdiv. rewrite ln_mult by (auto using Rinv_0_lt_compat).
  rewrite ln_Rinv by exact Hy. ring.
Qed.

Section Gibbs.
Variables (n : nat) (a : nat -> R).

Lemma mej_Z_pos : 0 < mej_Z n a.
Proof. unfold mej_Z. apply mej_sum_pos. intros. apply exp_pos. Qed.

Lemma mej_w_pos i : 0 < mej_w n a i.
Proof. unfold mej_w. apply Rdiv_lt_0_compat; [apply exp_pos | apply mej_Z_pos]. Qed.

Lemma mej_w_sum : sum_f_R0 (mej_w n a) n = 1.
Proof.
  unfold mej_w. pose proof mej_Z_pos as HZ.
  rewrite (mej_sum_ext _ (fun i => / mej_Z n a * exp (a i))) by (intros; unfold Rdiv; ring).
  rewrite mej_sum_scal. fold (mej_Z n a). field. lra.
Qed.

Lemma mej_ln_w i : ln (mej_w n a i) = a i - ln (mej_Z n a).
Proof.
  unfold mej_w. rewrite mej_ln_div by (apply exp_pos || apply mej_Z_pos). rewrite ln_exp. reflexivity.
Qed.

(* LA DESIGUALDAD DE GIBBS: para toda distribucion v, <a>_v + H(v) <= ln Z(a). *)
Theorem mej_gibbs (v : nat -> R) : mej_dist n v ->
  sum_f_R0 (fun i => v i * a i) n + mej_ent n v <= ln (mej_Z n a).
Proof.
  intros [Hpos Hsum].
  assert (Hle : sum_f_R0 (fun i => v i * ln (mej_w n a i / v i)) n
                <= sum_f_R0 (fun i => mej_w n a i - v i) n).
  { apply mej_sum_le. intros i Hi. pose proof (Hpos i Hi) as Hv.
    pose proof (mej_w_pos i) as Hw.
    pose proof (mej_ln_le (mej_w n a i / v i)) as H.
    assert (H' : ln (mej_w n a i / v i) <= mej_w n a i / v i - 1)
      by (apply H; apply Rdiv_lt_0_compat; lra).
    apply (Rmult_le_compat_l (v i)) in H'; [| lra].
    replace (v i * (mej_w n a i / v i - 1)) with (mej_w n a i - v i) in H' by (field; lra).
    exact H'. }
  rewrite (mej_sum_ext (fun i => mej_w n a i - v i) (fun i => mej_w n a i + (-1) * v i)) in Hle
    by (intros; ring).
  rewrite mej_sum_add, mej_sum_scal, mej_w_sum, Hsum in Hle.
  rewrite (mej_sum_ext (fun i => v i * ln (mej_w n a i / v i)) (fun i => v i * a i + (- ln (mej_Z n a) * v i
                                   + (-1) * (v i * ln (v i))))) in Hle.
  2: { intros i Hi. pose proof (Hpos i Hi) as Hv. pose proof (mej_w_pos i).
       rewrite mej_ln_div by lra. rewrite mej_ln_w. ring. }
  rewrite !mej_sum_add, !mej_sum_scal, Hsum in Hle. unfold mej_ent. lra.
Qed.

(* LA IDENTIDAD: ln Z = H(w) + <a>_w con w = softmax(a). *)
Theorem mej_lnZ_is_entropy_plus_mean :
  ln (mej_Z n a) = mej_ent n (mej_w n a) + sum_f_R0 (fun i => mej_w n a i * a i) n.
Proof.
  unfold mej_ent.
  rewrite (mej_sum_ext (fun i => mej_w n a i * ln (mej_w n a i))
             (fun i => mej_w n a i * a i + (- ln (mej_Z n a)) * mej_w n a i))
    by (intros; rewrite mej_ln_w; ring).
  rewrite mej_sum_add, mej_sum_scal, mej_w_sum. ring.
Qed.
End Gibbs.

Section Equilibrium.
Variables (n d : nat) (s : nat -> R) (e : nat -> nat -> R).

(* el centroide cero mata la parte lineal de los logits *)
Lemma mej_centroid_kills_query (v q : nat -> R) :
  mej_centroid_zero n d e v ->
  sum_f_R0 (fun i => v i * mej_logit d s e q i) n = sum_f_R0 (fun i => v i * s i) n.
Proof.
  intro Hc. unfold mej_logit.
  rewrite (mej_sum_ext _ (fun i => v i * s i + sum_f_R0 (fun j => q j * (v i * e i j)) d)).
  2: { intros. rewrite Rmult_plus_distr_l. f_equal. rewrite <- mej_sum_scal.
       apply mej_sum_ext; intros; ring. }
  rewrite mej_sum_add.
  rewrite (mej_sum_swap (fun i j => q j * (v i * e i j))).
  rewrite (mej_sum_ext (fun j => sum_f_R0 (fun i => q j * (v i * e i j)) n) (fun _ => 0)).
  - assert (H0 : forall m, sum_f_R0 (fun _ : nat => 0) m = 0)
      by (induction m; simpl; [reflexivity | rewrite IHm; ring]).
    rewrite H0. ring.
  - intros j Hj. rewrite mej_sum_scal. rewrite (Hc j Hj). ring.
Qed.

(* (2) LA ENERGIA LIBRE DE EQUILIBRIO: en todo equilibrio rapido (centroide cero) el
   log-partition vale H(w) + <s>_w -- con s = 0, la entropia de la atencion de equilibrio. *)
Theorem equilibrium_lnZ_is_entropy (q : nat -> R) :
  mej_centroid_zero n d e (mej_w n (mej_logit d s e q)) ->
  ln (mej_Z n (mej_logit d s e q)) =
  mej_ent n (mej_w n (mej_logit d s e q)) + sum_f_R0 (fun i => mej_w n (mej_logit d s e q) i * s i) n.
Proof.
  intro Hc. rewrite mej_lnZ_is_entropy_plus_mean. f_equal.
  apply mej_centroid_kills_query. exact Hc.
Qed.

(* LA PROYECCION-I: el equilibrio maximiza H(v) + <s>_v entre TODAS las distribuciones de
   centroide cero -- equivalentemente minimiza KL(v || pi_s). *)
Theorem equilibrium_is_the_I_projection (q v : nat -> R) :
  mej_centroid_zero n d e (mej_w n (mej_logit d s e q)) ->
  mej_dist n v -> mej_centroid_zero n d e v ->
  mej_ent n v + sum_f_R0 (fun i => v i * s i) n
  <= mej_ent n (mej_w n (mej_logit d s e q)) + sum_f_R0 (fun i => mej_w n (mej_logit d s e q) i * s i) n.
Proof.
  intros Hw Hv Hcv.
  rewrite <- (equilibrium_lnZ_is_entropy q Hw).
  pose proof (mej_gibbs n (mej_logit d s e q) v Hv) as G.
  rewrite (mej_centroid_kills_query v q Hcv) in G. lra.
Qed.

(* (1)+(2) LA ENERGIA LIBRE DE EQUILIBRIO NO DEPENDE DE LA CONSULTA: dos consultas
   cualesquiera -- cualesquiera reglas, cualquier temperatura -- que equilibran sobre las
   mismas regiones con el mismo prior dan el mismo ln Z. Sin unicidad. *)
Theorem equilibrium_free_energy_is_rule_independent (q1 q2 : nat -> R) :
  mej_centroid_zero n d e (mej_w n (mej_logit d s e q1)) ->
  mej_centroid_zero n d e (mej_w n (mej_logit d s e q2)) ->
  ln (mej_Z n (mej_logit d s e q1)) = ln (mej_Z n (mej_logit d s e q2)).
Proof.
  intros H1 H2.
  assert (D1 : mej_dist n (mej_w n (mej_logit d s e q1)))
    by (split; [intros; apply mej_w_pos | apply mej_w_sum]).
  assert (D2 : mej_dist n (mej_w n (mej_logit d s e q2)))
    by (split; [intros; apply mej_w_pos | apply mej_w_sum]).
  pose proof (equilibrium_is_the_I_projection q1 _ H1 D2 H2) as A.
  pose proof (equilibrium_is_the_I_projection q2 _ H2 D1 H1) as B.
  rewrite (equilibrium_lnZ_is_entropy q1 H1), (equilibrium_lnZ_is_entropy q2 H2). lra.
Qed.
End Equilibrium.

(* Sin prior (s = 0): la atencion de equilibrio es la de MAXIMA ENTROPIA de centroide cero,
   y la energia libre de equilibrio es -H_max. *)
Corollary equilibrium_is_max_entropy (n d : nat) (e : nat -> nat -> R) (q v : nat -> R) :
  mej_centroid_zero n d e (mej_w n (mej_logit d (fun _ => 0) e q)) ->
  mej_dist n v -> mej_centroid_zero n d e v ->
  mej_ent n v <= mej_ent n (mej_w n (mej_logit d (fun _ => 0) e q)).
Proof.
  intros Hw Hv Hc.
  pose proof (equilibrium_is_the_I_projection n d (fun _ => 0) e q v Hw Hv Hc) as H.
  assert (Z0 : forall (u : nat -> R) m, sum_f_R0 (fun i => u i * 0) m = 0)
    by (intros u m; induction m; simpl; [ring | rewrite IHm; ring]).
  rewrite !Z0 in H. lra.
Qed.

(* NO VACUIDAD: dos regiones en +1 y -1, consulta cero: pesos 1/2, centroide cero,
   ln Z = ln 2 = H(w). *)
Definition mej_pm (i j : nat) : R := match i with O => 1 | _ => -1 end.

Lemma mej_pm_is_equilibrium :
  mej_centroid_zero 1 0 mej_pm (mej_w 1 (mej_logit 0 (fun _ => 0) mej_pm (fun _ => 0))).
Proof.
  assert (L : forall i, mej_logit 0 (fun _ => 0) mej_pm (fun _ => 0) i = 0)
    by (intro i; unfold mej_logit; simpl; ring).
  intros j Hj. unfold mej_w, mej_Z. cbn [sum_f_R0]. rewrite !L, exp_0.
  unfold mej_pm. field.
Qed.
