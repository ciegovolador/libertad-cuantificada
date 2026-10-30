(**********************************************************************)
(* Tasa uniforme de decrecimiento fuera de la bola: cierra el hueco    *)
(* que dejo FixedPointUniquenessOrbit.v, y lo cierra CUANTITATIVAMENTE.*)
(*                                                                    *)
(* El hueco. TanhBoundGlobalContraction.v da |F(p)| < |p| y            *)
(* FixedPointUniquenessOrbit.v da que 0 es el UNICO punto fijo, de     *)
(* modo que |orbit n p| decrece y converge. Que el limite sea 0 no se  *)
(* seguia: la contraccion es estricta pero NO uniforme -- para p       *)
(* grande tanh(p/s) -> 1, luego F(p) -> p - eta*c y |F(p)|/|p| -> 1.   *)
(* La ruta asintotica pedia un argumento de limite sobre sucesiones.   *)
(*                                                                    *)
(* La ruta de aqui evita las sucesiones y da MAS: fuera de la bola de  *)
(* radio eps, cada paso baja al menos una cantidad FIJA               *)
(*     delta := eta * c * tanh(eps/s) > 0,                             *)
(* por ambos lados (uniform_decrease_right / _left). De ahi el iterado *)
(* no puede quedarse fuera de la bola mas de |p|/delta pasos, lo que   *)
(* da la convergencia con TASA EXPLICITA en vez de una existencia.     *)
(*                                                                    *)
(* Lo que hubo que probar antes, y no existia en el proyecto:          *)
(*  - mytanh_lt_1 / mytanh_gt_m1 : |tanh| < 1. Trivial una vez visto   *)
(*    (el numerador es menor que el denominador porque exp(-x) > 0),   *)
(*    pero nadie lo habia enunciado.                                   *)
(*  - mytanh_deriv_pos : 0 < 1 - tanh^2, que es lo que ahora SI        *)
(*    habilita derive_increasing_interv -- el mismo lema que en        *)
(*    TanhBoundGlobalContraction.v no servia, porque alli la derivada  *)
(*    relevante (g' = tanh^2) se anula en 0 y aqui la derivada de      *)
(*    tanh no se anula nunca.                                          *)
(*  - mytanh_increasing : tanh estrictamente creciente.                *)
(*                                                                    *)
(* Alcance honesto. Sigue siendo una coordenada, transporte diagonal,  *)
(* capa rapida, UN jugador con el entorno congelado. El paso de "no    *)
(* puede quedarse fuera de la bola" a "orbit n p -> 0" es un argumento *)
(* aritmetico de conteo de pasos que NO se formaliza aqui: se deja el  *)
(* lema cuantitativo, que es la pieza matematica. Y nada de esto es    *)
(* la estabilidad rapida del paper, enunciada sobre el mapa acoplado de DOS jugadores   *)
(* (K.4, aviso del mapa acoplado).                                     *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)
Require Import Libertad.TanhBoundGlobalContraction.
Require Import Libertad.RelaxationGlobalContraction.
Require Import Libertad.HopfieldResidualInstability.
Require Import Reals Lra.
Require Import Libertad.FixedPointUniquenessOrbit.
Open Scope R_scope.

(* |tanh x| < 1 : el numerador es estrictamente menor que el denominador *)
Lemma mytanh_lt_1 (x : R) : mytanh x < 1.
Proof.
  unfold mytanh.
  pose proof (tanh_denom_pos x) as Hd.
  pose proof (exp_pos (-x)) as He.
  apply Rmult_lt_reg_r with (r := exp x + exp (-x)); [lra |].
  unfold Rdiv. rewrite Rmult_assoc, Rinv_l by lra. lra.
Qed.

Lemma mytanh_gt_m1 (x : R) : -1 < mytanh x.
Proof.
  unfold mytanh.
  pose proof (tanh_denom_pos x) as Hd.
  pose proof (exp_pos x) as He.
  apply Rmult_lt_reg_r with (r := exp x + exp (-x)); [lra |].
  unfold Rdiv. rewrite Rmult_assoc, Rinv_l by lra. lra.
Qed.

(* de ahi: la derivada 1 - tanh^2 es ESTRICTAMENTE positiva *)
Lemma mytanh_deriv_pos (x : R) : 0 < 1 - mytanh x * mytanh x.
Proof.
  pose proof (mytanh_lt_1 x); pose proof (mytanh_gt_m1 x). nra.
Qed.

Lemma mytanh_derivable_fn : derivable mytanh.
Proof. intro x. exists (1 - mytanh x * mytanh x). apply mytanh_derivable. Qed.

Lemma mytanh_derive_pt (x : R) (pr : derivable mytanh) :
  derive_pt mytanh x (pr x) = 1 - mytanh x * mytanh x.
Proof. apply derive_pt_eq_0. apply mytanh_derivable. Qed.

(* mytanh es estrictamente creciente *)
Theorem mytanh_increasing (x y : R) (Hxy : x < y) : mytanh x < mytanh y.
Proof.
  apply (derive_increasing_interv (x - 1) (y + 1) mytanh mytanh_derivable_fn);
    try lra.
  intros t _. rewrite (mytanh_derive_pt t mytanh_derivable_fn).
  apply mytanh_deriv_pos.
Qed.

Section UniformRate.
Variable eta c s eps : R.
Hypothesis Heta : eta > 0.
Hypothesis Hc : c > 0.
Hypothesis Hs : s > 0.
Hypothesis Heps : eps > 0.

Definition Fr (p : R) : R := p - eta * c * mytanh (p / s).

(* TASA UNIFORME: fuera de la bola de radio eps, cada paso baja al menos
   una cantidad FIJA delta := eta*c*tanh(eps/s) > 0. *)
Definition delta : R := eta * c * mytanh (eps / s).

Lemma delta_pos : 0 < delta.
Proof.
  unfold delta.
  assert (0 < eps / s) by (apply Rdiv_lt_0_compat; lra).
  assert (0 < mytanh (eps / s)) by (apply tanh_pos; lra).
  apply Rmult_lt_0_compat; [apply Rmult_lt_0_compat|]; lra.
Qed.

Theorem uniform_decrease_right (p : R) (Hp : eps <= p) : Fr p <= p - delta.
Proof.
  unfold Fr, delta.
  assert (Hdiv : eps / s <= p / s).
  { unfold Rdiv. assert (0 < / s) by (apply Rinv_0_lt_compat; lra). nra. }
  assert (Hmono : mytanh (eps / s) <= mytanh (p / s)).
  { destruct (Rle_lt_or_eq_dec _ _ Hdiv) as [Hlt | Heq].
    - left. apply mytanh_increasing; exact Hlt.
    - right. rewrite Heq. reflexivity. }
  assert (Hec : 0 < eta * c) by (apply Rmult_lt_0_compat; lra).
  assert (eta * c * mytanh (eps/s) <= eta * c * mytanh (p/s))
    by (apply Rmult_le_compat_l; lra).
  lra.
Qed.

Theorem uniform_decrease_left (p : R) (Hp : p <= - eps) : p + delta <= Fr p.
Proof.
  unfold Fr, delta.
  assert (Hdiv : p / s <= - (eps / s)).
  { unfold Rdiv. assert (0 < / s) by (apply Rinv_0_lt_compat; lra). nra. }
  assert (Hmono : mytanh (p / s) <= mytanh (- (eps / s))).
  { destruct (Rle_lt_or_eq_dec _ _ Hdiv) as [Hlt | Heq].
    - left. apply mytanh_increasing; exact Hlt.
    - right. rewrite Heq. reflexivity. }
  rewrite mytanh_odd in Hmono.
  assert (Hec : 0 < eta * c) by (apply Rmult_lt_0_compat; lra).
  assert (eta * c * mytanh (p/s) <= eta * c * (- mytanh (eps/s)))
    by (apply Rmult_le_compat_l; lra).
  lra.
Qed.

End UniformRate.
