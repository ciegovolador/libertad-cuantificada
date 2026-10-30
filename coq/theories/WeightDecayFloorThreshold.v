(**********************************************************************)
(* WeightDecayFloorThreshold.v                                         *)
(*                                                                     *)
(* Con reglas FACTORIZADAS el weight decay restaura el piso de la      *)
(* energia solo por encima de un umbral, y ese mismo umbral decide la  *)
(* acotacion de los iterados y la existencia de equilibrios no         *)
(* triviales. Por debajo, la energia no tiene piso y los iterados      *)
(* escapan desde fuera de la cuenca.                                   *)
(*                                                                     *)
(* POR QUE HACE FALTA. FreeEnergyUnboundedBelow.v prueba la            *)
(* coercividad de F + (mu/2)c^2 a lo largo del rayo de UN factor,      *)
(* W_q -> c W_q: ahi la valencia tiene grado 1 en c y la penalizacion  *)
(* grado 2, y el cuadratico gana siempre. Pero las reglas se aprenden  *)
(* juntas, theta = (W_q, W_k), y a lo largo del rayo CONJUNTO          *)
(* theta -> s theta las valencias alpha = p^T W_q^T W_k e son          *)
(* bilineales: grado 2, el mismo que la penalizacion. Es el caso       *)
(* k = m = 2 de la ley de grados (Proposicion 23(v)), y ahi gana el    *)
(* coeficiente, no el grado.                                           *)
(*                                                                     *)
(* LO QUE SE PRUEBA.                                                   *)
(*  1. Rayo conjunto, dos regiones, valencias a1, a2 en theta y        *)
(*     n2 = ||theta||^2:                                               *)
(*       - si mu n2 / 2 < a1 / T, la energia no esta acotada por abajo *)
(*         (joint_ray_unbounded_below_below_threshold);                *)
(*       - si a1, a2 <= M y M / T < mu n2 / 2, es coerciva             *)
(*         (joint_ray_coercive_above_threshold).                       *)
(*     Con la cota alpha <= ||p|| R_E ||theta||^2 / 2, la condicion    *)
(*     uniforme es mu > ||p|| R_E / T (threshold_is_the_one_step_     *)
(*     threshold): el MISMO umbral que la cuenta de un paso de K.4.    *)
(*  2. La instancia escalar (R = 2, c = (+1,-1), T = 1, p = 1), donde  *)
(*     ese umbral es mu = 1, y las tres lecturas coinciden:            *)
(*       - piso: sobre q = k la energia es -ln(2 cosh u) + mu u, sin   *)
(*         piso para todo mu < 1 (scalar_instance_has_no_floor_below_ *)
(*         one);                                                       *)
(*       - iterados: el paso de Euler cumple                           *)
(*         ||theta'||^2 <= (1 - eta (mu - 1))^2 ||theta||^2            *)
(*         (scalar_one_step_bound), la cuenta de K.4 en la instancia;  *)
(*         por debajo, desde todo u_0 con tanh u_0 > mu, el score      *)
(*         crece sin cota y la norma con el (iterates_escape_outside_  *)
(*         the_basin), para cualquier paso eta con eta mu <= 1;        *)
(*       - equilibrios: el radio u* = artanh(mu) EXISTE para           *)
(*         -1 < mu < 1 (the_basin_radius_exists, que cierra lo que     *)
(*         WeightDecaySetsTheBasinRadius.v dejaba sin existencia), y   *)
(*         no hay equilibrio no trivial para mu >= 1                   *)
(*         (no_nontrivial_equilibrium_from_one_up).                    *)
(*     Con mu = 0 el escape vale desde TODO u_0 > 0                    *)
(*     (without_weight_decay_every_start_escapes): la divergencia de   *)
(*     las reglas no es una observacion, es un teorema de la instancia.*)
(*                                                                     *)
(* LA DESIGUALDAD QUE LO HACE. Con t = tanh(qk), el paso es            *)
(* q' = (1 - eta mu) q + eta t k, k' = (1 - eta mu) k + eta t q, y     *)
(*   q'k' - qk (1 + eta (t - mu))^2 = eta t (1 - eta mu) (q - k)^2,    *)
(* que es >= 0: el desbalance solo puede ayudar al escape. Es la       *)
(* version discreta, y fuera de la rebanada balanceada, de la ley      *)
(* u' = 2u(tanh u - mu) de WeightDecaySetsTheBasinRadius.v.            *)
(*                                                                     *)
(* ALCANCE. Estado rapido fijo (p = 1). La instancia escalar es la del *)
(* Apendice K.4. El juego acoplado completo no esta cubierto. El signo *)
(* negativo u_0 < 0 es el mismo por la simetria k -> -k, que manda     *)
(* u a -u y deja el paso invariante (mytanh es impar); no se enuncia   *)
(* aparte.                                                             *)
(*                                                                     *)
(* Verificacion: `./coq/check.sh theories/WeightDecayFloorThreshold.v`.*)
(**********************************************************************)

Require Import Reals Lra ZArith.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.UniformDecreaseRate.
Require Import Libertad.FreeEnergyUnboundedBelow.
Require Import Libertad.WeightDecaySetsTheBasinRadius.
Open Scope R_scope.

(* |tanh| < 1, demostrado aqui y no importado: AttentionNonExpansive.v y
   RelaxationContraction.v definen los dos un `battn`, y check.sh, que inlinea
   las dependencias, rechaza la redefinicion. *)
Lemma wdf_mytanh_bounded (x : R) : -1 < mytanh x < 1.
Proof.
  unfold mytanh.
  pose proof (exp_pos x) as Hex. pose proof (exp_pos (-x)) as Hemx.
  assert (Hd : 0 < exp x + exp (-x)) by lra.
  split.
  - apply (Rmult_lt_reg_r (exp x + exp (-x))); [exact Hd |].
    replace ((exp x - exp (-x)) / (exp x + exp (-x)) * (exp x + exp (-x)))
      with (exp x - exp (-x)) by (field; lra).
    lra.
  - apply (Rmult_lt_reg_r (exp x + exp (-x))); [exact Hd |].
    replace ((exp x - exp (-x)) / (exp x + exp (-x)) * (exp x + exp (-x)))
      with (exp x - exp (-x)) by (field; lra).
    lra.
Qed.

(* ================================================================== *)
(* 1. El rayo conjunto: valencia y penalizacion, las dos de grado 2.   *)
(* ================================================================== *)

(* A lo largo de theta -> s theta las valencias valen (s*s) a_j y la   *)
(* penalizacion (mu/2) ||s theta||^2 = (mu/2) n2 (s*s).                *)
Definition Fjoint (T a1 a2 mu n2 s : R) : R :=
  Fenergy T a1 a2 (s * s) + mu / 2 * n2 * (s * s).

Theorem joint_ray_unbounded_below_below_threshold (T a1 a2 mu n2 : R)
  (HT : 0 < T) (Hgap : mu / 2 * n2 < a1 / T) :
  forall B : R, exists s : R, Fjoint T a1 a2 mu n2 s < B.
Proof.
  intro B.
  set (g := a1 / T - mu / 2 * n2).
  assert (Hg : 0 < g) by (unfold g; lra).
  set (c := Rmax 0 ((Rabs B + 1) / g)).
  assert (Hc0 : 0 <= c) by apply Rmax_l.
  assert (Hc1 : (Rabs B + 1) / g <= c) by apply Rmax_r.
  exists (sqrt c).
  unfold Fjoint. rewrite sqrt_sqrt by exact Hc0.
  pose proof (free_energy_le_linear T a1 a2 c HT) as Hle.
  assert (Hkey : Rabs B + 1 <= c * g).
  { apply (Rmult_le_reg_r (/ g)); [apply Rinv_0_lt_compat; exact Hg |].
    replace (c * g * / g) with c by (field; lra).
    exact Hc1. }
  assert (Hlin : - (c * a1 / T) + mu / 2 * n2 * c = - (c * g))
    by (unfold g; field; lra).
  pose proof (Rle_abs B) as Hup.
  pose proof (Rle_abs (- B)) as Hlow. rewrite Rabs_Ropp in Hlow.
  lra.
Qed.

Lemma Fenergy_ge_linear (T a1 a2 c M : R) (HT : 0 < T) (Hc : 0 <= c)
  (H1 : a1 <= M) (H2 : a2 <= M) :
  Fenergy T a1 a2 c >= - (c * M / T) - ln 2.
Proof.
  assert (Hinv : 0 < / T) by (apply Rinv_0_lt_compat; exact HT).
  assert (Ha1 : c * a1 / T <= c * M / T).
  { unfold Rdiv. apply Rmult_le_compat_r; [lra | apply Rmult_le_compat_l; lra]. }
  assert (Ha2 : c * a2 / T <= c * M / T).
  { unfold Rdiv. apply Rmult_le_compat_r; [lra | apply Rmult_le_compat_l; lra]. }
  pose proof (regularized_energy_lower_bound T a1 a2 0 c M HT Ha1 Ha2) as Hlb.
  unfold Freg in Hlb. lra.
Qed.

Theorem joint_ray_coercive_above_threshold (T a1 a2 mu n2 M : R)
  (HT : 0 < T) (H1 : a1 <= M) (H2 : a2 <= M) :
  forall s : R,
    Fjoint T a1 a2 mu n2 s >= (mu / 2 * n2 - M / T) * (s * s) - ln 2.
Proof.
  intro s.
  assert (Hc : 0 <= s * s) by nra.
  pose proof (Fenergy_ge_linear T a1 a2 (s * s) M HT Hc H1 H2) as Hlb.
  unfold Fjoint.
  assert (Heq : s * s * M / T = M / T * (s * s)) by (field; lra).
  lra.
Qed.

Corollary joint_ray_coercive (T a1 a2 mu n2 M : R)
  (HT : 0 < T) (H1 : a1 <= M) (H2 : a2 <= M) (Hgap : M / T < mu / 2 * n2) :
  forall B : R, exists C : R, 0 < C /\
    forall s : R, C <= s * s -> Fjoint T a1 a2 mu n2 s > B.
Proof.
  intro B.
  set (g := mu / 2 * n2 - M / T).
  assert (Hg : 0 < g) by (unfold g; lra).
  set (C := Rmax 1 ((Rabs B + ln 2 + 1) / g)).
  assert (HC1 : 1 <= C) by apply Rmax_l.
  assert (HC2 : (Rabs B + ln 2 + 1) / g <= C) by apply Rmax_r.
  exists C. split; [lra |].
  intros s Hs.
  pose proof (joint_ray_coercive_above_threshold T a1 a2 mu n2 M HT H1 H2 s) as Hlb.
  fold g in Hlb.
  assert (Hkey : Rabs B + ln 2 + 1 <= g * (s * s)).
  { apply (Rmult_le_reg_r (/ g)); [apply Rinv_0_lt_compat; exact Hg |].
    replace (g * (s * s) * / g) with (s * s) by (field; lra).
    unfold Rdiv in HC2. lra. }
  pose proof (Rle_abs B) as Hup.
  lra.
Qed.

(* La cota de valencias alpha <= P n2 / 2, con P = ||p|| R_E, convierte la
   condicion de coercividad en la condicion de un paso de K.4: mu > P / T. *)
Lemma threshold_is_the_one_step_threshold (T P mu n2 : R)
  (HT : 0 < T) (Hn : 0 < n2) (Hmu : P / T < mu) :
  (P * n2 / 2) / T < mu / 2 * n2.
Proof.
  replace ((P * n2 / 2) / T) with (P / T * n2 / 2) by (field; lra).
  nra.
Qed.

(* ================================================================== *)
(* 2. La instancia escalar: umbral mu = 1.                             *)
(* ================================================================== *)

(* Piso. Sobre q = k = s, theta = (1,1): a1 = 1, a2 = -1, n2 = 2, y la *)
(* energia es -ln(e^u + e^-u) + mu u con u = s*s.                      *)
Corollary scalar_instance_has_no_floor_below_one (mu : R) (Hmu : mu < 1) :
  forall B : R, exists s : R,
    Fenergy 1 1 (-1) (s * s) + mu * (s * s) < B.
Proof.
  intro B.
  assert (Hgap : mu / 2 * 2 < 1 / 1) by lra.
  destruct (joint_ray_unbounded_below_below_threshold 1 1 (-1) mu 2 Rlt_0_1 Hgap B)
    as [s Hs].
  exists s. unfold Fjoint in Hs.
  replace (mu * (s * s)) with (mu / 2 * 2 * (s * s)) by field.
  exact Hs.
Qed.

(* El paso de Euler de las reglas con weight decay, estado fijo p = 1. *)
Definition step_q (eta mu q k : R) : R := q + eta * wd_q mytanh mu q k.
Definition step_k (eta mu q k : R) : R := k + eta * wd_k mytanh mu q k.

(* Iterados. La cuenta de un paso de K.4 en la instancia: |tanh| <= 1 hace *)
(* de la ganancia del gradiente a lo sumo 1 = ||p|| R_E / T.              *)
Theorem scalar_one_step_bound (eta mu q k : R)
  (Heta : 0 <= eta) (Hdec : eta * mu <= 1) :
  step_q eta mu q k * step_q eta mu q k + step_k eta mu q k * step_k eta mu q k
    <= (1 - eta * (mu - 1)) * (1 - eta * (mu - 1)) * (q * q + k * k).
Proof.
  set (t := mytanh (q * k)).
  destruct (wdf_mytanh_bounded (q * k)) as [Hlo Hhi]. fold t in Hlo, Hhi.
  set (a := 1 - eta * mu).
  assert (Ha : 0 <= a) by (unfold a; lra).
  assert (Hq' : step_q eta mu q k = a * q + eta * t * k)
    by (unfold step_q, wd_q, a, t; ring).
  assert (Hk' : step_k eta mu q k = a * k + eta * t * q)
    by (unfold step_k, wd_k, a, t; ring).
  rewrite Hq', Hk'.
  (* 2 t q k <= q^2 + k^2 porque (q - t k)^2 + (1 - t^2) k^2 >= 0 *)
  assert (Htt : 0 <= 1 - t * t).
  { assert (Hp : 0 < (1 - t) * (1 + t)) by (apply Rmult_lt_0_compat; lra).
    assert (Hf : (1 - t) * (1 + t) = 1 - t * t) by ring. lra. }
  assert (Hcross : 2 * t * q * k <= q * q + k * k).
  { assert (H0 : 0 <= (q - t * k) * (q - t * k))
      by (pose proof (Rle_0_sqr (q - t * k)) as Hs; unfold Rsqr in Hs; exact Hs).
    assert (Hkk : 0 <= k * k)
      by (pose proof (Rle_0_sqr k) as Hs; unfold Rsqr in Hs; exact Hs).
    assert (H1 : 0 <= (1 - t * t) * (k * k)) by (apply Rmult_le_pos; assumption).
    assert (Hsum : q * q + k * k - 2 * t * q * k
                   = (q - t * k) * (q - t * k) + (1 - t * t) * (k * k)) by ring.
    lra. }
  assert (Hee : 0 <= eta * eta) by (apply Rmult_le_pos; lra).
  assert (Ht2 : eta * eta * (t * t) <= eta * eta * 1)
    by (apply Rmult_le_compat_l; [exact Hee | lra]).
  assert (Hqq : 0 <= q * q)
    by (pose proof (Rle_0_sqr q) as Hs; unfold Rsqr in Hs; exact Hs).
  assert (Hkk2 : 0 <= k * k)
    by (pose proof (Rle_0_sqr k) as Hs; unfold Rsqr in Hs; exact Hs).
  assert (Hn : 0 <= q * q + k * k) by lra.
  assert (Hexp : (a * q + eta * t * k) * (a * q + eta * t * k)
               + (a * k + eta * t * q) * (a * k + eta * t * q)
               = a * a * (q * q + k * k) + 2 * a * eta * (2 * t * q * k)
                 + eta * eta * (t * t) * (q * q + k * k)) by ring.
  rewrite Hexp.
  replace (1 - eta * (mu - 1)) with (a + eta) by (unfold a; ring).
  assert (Hae : 0 <= 2 * a * eta)
    by (apply Rmult_le_pos; [lra | exact Heta]).
  assert (Hm1 : 2 * a * eta * (2 * t * q * k) <= 2 * a * eta * (q * q + k * k))
    by (apply Rmult_le_compat_l; assumption).
  assert (Hm2 : eta * eta * (t * t) * (q * q + k * k) <= eta * eta * 1 * (q * q + k * k))
    by (apply Rmult_le_compat_r; assumption).
  assert (Hfin : (a + eta) * (a + eta) * (q * q + k * k)
                 = a * a * (q * q + k * k) + 2 * a * eta * (q * q + k * k)
                   + eta * eta * 1 * (q * q + k * k)) by ring.
  lra.
Qed.

(* La desigualdad del escape: el desbalance solo ayuda. *)
Theorem one_step_score_growth (eta mu q k : R)
  (Heta : 0 <= eta) (Hdec : eta * mu <= 1) (Hu : 0 < q * k) :
  step_q eta mu q k * step_k eta mu q k
    - (q * k) * ((1 + eta * (mytanh (q * k) - mu)) * (1 + eta * (mytanh (q * k) - mu)))
  = eta * mytanh (q * k) * (1 - eta * mu) * ((q - k) * (q - k)).
Proof. unfold step_q, step_k, wd_q, wd_k. ring. Qed.

Lemma wdf_sq_nonneg (x : R) : 0 <= x * x.
Proof. pose proof (Rle_0_sqr x) as Hs. unfold Rsqr in Hs. exact Hs. Qed.

Lemma mytanh_pos_on_pos (x : R) (Hx : 0 < x) : 0 < mytanh x.
Proof.
  assert (H : mytanh 0 < mytanh x) by (apply mytanh_increasing; exact Hx).
  rewrite mytanh_zero in H. exact H.
Qed.

Lemma score_grows (eta mu q k : R)
  (Heta : 0 <= eta) (Hdec : eta * mu <= 1) (Hu : 0 < q * k) :
  (q * k) * ((1 + eta * (mytanh (q * k) - mu)) * (1 + eta * (mytanh (q * k) - mu)))
    <= step_q eta mu q k * step_k eta mu q k.
Proof.
  pose proof (one_step_score_growth eta mu q k Heta Hdec Hu) as Heq.
  pose proof (mytanh_pos_on_pos (q * k) Hu) as Ht.
  assert (H0 : 0 <= eta * mytanh (q * k) * (1 - eta * mu) * ((q - k) * (q - k))).
  { apply Rmult_le_pos; [| apply wdf_sq_nonneg].
    apply Rmult_le_pos; [| lra].
    apply Rmult_le_pos; lra. }
  lra.
Qed.

Fixpoint traj (eta mu q0 k0 : R) (n : nat) : R * R :=
  match n with
  | O => (q0, k0)
  | S n' =>
      let qk := traj eta mu q0 k0 n' in
      (step_q eta mu (fst qk) (snd qk), step_k eta mu (fst qk) (snd qk))
  end.

Definition score (eta mu q0 k0 : R) (n : nat) : R :=
  fst (traj eta mu q0 k0 n) * snd (traj eta mu q0 k0 n).

(* Por debajo del umbral: desde fuera de la cuenca (tanh u_0 > mu) el    *)
(* score crece al menos linealmente en n, para CUALQUIER paso eta > 0    *)
(* con eta mu <= 1. Es el escape de la ley reducida, sin pedir rebanada.  *)
Theorem score_grows_linearly_outside_the_basin (eta mu q0 k0 : R)
  (Heta : 0 < eta) (Hdec : eta * mu <= 1) (Hu0 : 0 < q0 * k0)
  (Hout : mu < mytanh (q0 * k0)) :
  forall n : nat,
    q0 * k0 * (1 + INR n * (eta * (mytanh (q0 * k0) - mu)))
      <= score eta mu q0 k0 n.
Proof.
  set (u0 := q0 * k0) in *. set (d := eta * (mytanh u0 - mu)) in *.
  assert (Hd : 0 < d) by (unfold d; apply Rmult_lt_0_compat; lra).
  induction n as [| n IH].
  - unfold score. simpl. unfold u0. ring_simplify. lra.
  - unfold score in *. simpl traj. simpl fst. simpl snd.
    set (q := fst (traj eta mu q0 k0 n)) in *.
    set (k := snd (traj eta mu q0 k0 n)) in *.
    rewrite S_INR.
    assert (Hn : 0 <= INR n) by apply pos_INR.
    assert (Hnd : 0 <= INR n * d) by (apply Rmult_le_pos; lra).
    assert (Hp : 0 <= u0 * (INR n * d)) by (apply Rmult_le_pos; lra).
    assert (HIH : u0 * (1 + INR n * d) = u0 + u0 * (INR n * d)) by ring.
    assert (Hge : u0 <= q * k) by lra.
    assert (Hu : 0 < q * k) by lra.
    assert (Ht : mytanh u0 <= mytanh (q * k)).
    { destruct (Rle_lt_or_eq_dec _ _ Hge) as [Hlt | Heq].
      - left. apply mytanh_increasing. exact Hlt.
      - rewrite Heq. right. reflexivity. }
    set (r := 1 + eta * (mytanh (q * k) - mu)).
    assert (Hr : 1 + d <= r).
    { unfold r, d.
      assert (eta * (mytanh u0 - mu) <= eta * (mytanh (q * k) - mu))
        by (apply Rmult_le_compat_l; lra).
      lra. }
    pose proof (score_grows eta mu q k (Rlt_le _ _ Heta) Hdec Hu) as Hg.
    fold r in Hg.
    assert (Hsq : (1 + d) * (1 + d) <= r * r)
      by (apply Rmult_le_compat; lra).
    assert (Hstep : q * k * ((1 + d) * (1 + d)) <= q * k * (r * r))
      by (apply Rmult_le_compat_l; lra).
    assert (Hqd : u0 * d <= q * k * d) by (apply Rmult_le_compat_r; lra).
    assert (Hqdd : 0 <= q * k * d * d)
      by (apply Rmult_le_pos; [apply Rmult_le_pos |]; lra).
    assert (Hx1 : q * k * ((1 + d) * (1 + d)) = q * k + 2 * (q * k * d) + q * k * d * d)
      by ring.
    assert (Hx2 : u0 * (1 + (INR n + 1) * d) = u0 + u0 * (INR n * d) + u0 * d) by ring.
    assert (Hu0d : 0 <= u0 * d) by (apply Rmult_le_pos; lra).
    clearbody r q k d u0. lra.
Qed.

(* Y la norma lo sigue: ||theta||^2 >= 2 q k. *)
Theorem iterates_escape_outside_the_basin (eta mu q0 k0 : R)
  (Heta : 0 < eta) (Hdec : eta * mu <= 1) (Hu0 : 0 < q0 * k0)
  (Hout : mu < mytanh (q0 * k0)) :
  forall B : R, exists n : nat,
    B < fst (traj eta mu q0 k0 n) * fst (traj eta mu q0 k0 n)
        + snd (traj eta mu q0 k0 n) * snd (traj eta mu q0 k0 n).
Proof.
  intro B.
  set (u0 := q0 * k0) in *. set (d := eta * (mytanh u0 - mu)) in *.
  assert (Hd : 0 < d) by (unfold d; apply Rmult_lt_0_compat; lra).
  destruct (archimed (Rabs B / (2 * u0 * d))) as [Harch _].
  set (z := up (Rabs B / (2 * u0 * d))) in Harch.
  assert (Hzpos : (0 <= z)%Z).
  { apply le_IZR. assert (0 <= Rabs B / (2 * u0 * d)).
    { apply Rmult_le_pos; [apply Rabs_pos |].
      left. apply Rinv_0_lt_compat. apply Rmult_lt_0_compat; [lra | exact Hd]. }
    lra. }
  exists (Z.to_nat z).
  pose proof (score_grows_linearly_outside_the_basin eta mu q0 k0 Heta Hdec Hu0 Hout
                (Z.to_nat z)) as Hs.
  fold u0 d in Hs. unfold score in Hs.
  rewrite INR_IZR_INZ, Z2Nat.id in Hs by exact Hzpos.
  set (q := fst (traj eta mu q0 k0 (Z.to_nat z))) in *.
  set (k := snd (traj eta mu q0 k0 (Z.to_nat z))) in *.
  assert (Hnorm : 2 * (q * k) <= q * q + k * k).
  { pose proof (wdf_sq_nonneg (q - k)) as Hs'.
    assert (Hx : (q - k) * (q - k) = q * q + k * k - 2 * (q * k)) by ring. lra. }
  assert (Hkey : Rabs B < IZR z * (2 * u0 * d)).
  { assert (H2 : 0 < 2 * u0 * d) by (apply Rmult_lt_0_compat; [lra | exact Hd]).
    apply (Rmult_lt_reg_r (/ (2 * u0 * d))); [apply Rinv_0_lt_compat; exact H2 |].
    replace (IZR z * (2 * u0 * d) * / (2 * u0 * d)) with (IZR z) by (field; lra).
    exact Harch. }
  pose proof (Rle_abs B) as Hup.
  assert (Hz0 : 0 <= IZR z) by (apply IZR_le; exact Hzpos).
  assert (Hx1 : u0 * (1 + IZR z * d) = u0 + IZR z * u0 * d) by ring.
  assert (Hx2 : IZR z * (2 * u0 * d) = 2 * (IZR z * u0 * d)) by ring.
  lra.
Qed.

(* Sin weight decay el escape vale desde todo u_0 > 0. *)
Corollary without_weight_decay_every_start_escapes (eta q0 k0 : R)
  (Heta : 0 < eta) (Hu0 : 0 < q0 * k0) :
  forall B : R, exists n : nat,
    B < fst (traj eta 0 q0 k0 n) * fst (traj eta 0 q0 k0 n)
        + snd (traj eta 0 q0 k0 n) * snd (traj eta 0 q0 k0 n).
Proof.
  apply iterates_escape_outside_the_basin; try lra.
  apply mytanh_pos_on_pos. exact Hu0.
Qed.

(* Equilibrios. El radio u* = artanh(mu) existe, con forma cerrada. *)
Definition ustar (mu : R) : R := ln ((1 + mu) / (1 - mu)) / 2.

Theorem the_basin_radius_exists (mu : R) (H0 : -1 < mu) (H1 : mu < 1) :
  mytanh (ustar mu) = mu.
Proof.
  set (r := (1 + mu) / (1 - mu)).
  assert (Hr : 0 < r) by (unfold r; apply Rdiv_lt_0_compat; lra).
  unfold mytanh.
  rewrite exp_Ropp.
  set (a := exp (ustar mu)).
  assert (Hapos : 0 < a) by (unfold a; apply exp_pos).
  assert (Ha2 : a * a = r).
  { unfold a. rewrite <- exp_plus.
    replace (ustar mu + ustar mu) with (ln r) by (unfold ustar, r; field).
    apply exp_ln. exact Hr. }
  replace ((a - / a) / (a + / a)) with ((a * a - 1) / (a * a + 1))
    by (field; split; nra).
  rewrite Ha2. unfold r. field. lra.
Qed.

Corollary escape_beyond_the_radius (mu u : R) (H0 : -1 < mu) (H1 : mu < 1)
  (Hu : ustar mu < u) : mu < mytanh u.
Proof.
  rewrite <- (the_basin_radius_exists mu H0 H1) at 1.
  apply mytanh_increasing. exact Hu.
Qed.

(* Y desde mu = 1 no hay equilibrio no trivial: tanh u = mu no tiene    *)
(* solucion. El umbral del piso es el umbral de los equilibrios.         *)
Theorem no_nontrivial_equilibrium_from_one_up (mu u : R) (Hmu : 1 <= mu) :
  mytanh u <> mu.
Proof.
  destruct (wdf_mytanh_bounded u) as [_ Hhi]. lra.
Qed.
