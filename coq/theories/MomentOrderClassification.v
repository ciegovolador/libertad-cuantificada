(* ==================================================================== *)
(* MomentOrderClassification.v                                          *)
(*                                                                      *)
(* LA RECIPROCA del reparto por orden de momento.                       *)
(* MomentOrderDecidesTheSlowField.v prueba la suficiencia: si           *)
(* d(alpha_i)/d(theta) es una funcion LINEAL f de la region e_i, su     *)
(* promedio de Gibbs muere en todo equilibrio rapido (<e>_w = 0); y     *)
(* constant_coupling_never_dies, que una constante no muere.            *)
(*                                                                      *)
(* Aca, la necesidad, cuantificando sobre configuraciones: si           *)
(*     sum_i w_i e_i = 0   ->   sum_i w_i f(e_i) = 0                    *)
(* vale para TODA configuracion de a lo sumo tres regiones y todo peso  *)
(* de probabilidad, entonces f es lineal -- aditiva y homogenea:        *)
(*   un punto en 0 con peso 1        -> f(0) = 0                        *)
(*   e y (-1)e con pesos 1/2         -> f((-1)e) = -f(e)                *)
(*   a, b, (-1)(a+b) con pesos 1/3   -> f(a+b) = f(a) + f(b)            *)
(*   r e y (-1)e, o r e y e          -> f(r e) = r f(e)                 *)
(* Junto con la suficiencia: el campo de un parametro muere en todo     *)
(* equilibrio rapido, para toda configuracion, SYSS su acoplamiento es  *)
(* lineal homogeneo en la region. La clasificacion queda cerrada; es    *)
(* elemental (la version a configuracion fija es el calculo de un       *)
(* anulador).                                                           *)
(*                                                                      *)
(* Vectores como nat -> R con operaciones puntuales. Todas las          *)
(* igualdades de vectores que la prueba usa son por conversion (beta),  *)
(* sin extensionalidad funcional.                                       *)
(*                                                                      *)
(* 6 Qed, 0 Admitted, 0 Axiom.                                          *)
(* ==================================================================== *)

Require Import Reals Lra.
Open Scope R_scope.

Definition moc_vec := nat -> R.
Definition moc_add (x y : moc_vec) : moc_vec := fun i => x i + y i.
Definition moc_scal (r : R) (x : moc_vec) : moc_vec := fun i => r * x i.
Definition moc_zero : moc_vec := fun _ => 0.

Section Classification.

Variable f : moc_vec -> R.

(* El campo de f muere en todo equilibrio rapido de a lo sumo tres regiones. *)
Definition moc_dies_at_every_equilibrium : Prop :=
  forall (w1 w2 w3 : R) (a b c : moc_vec),
    0 <= w1 -> 0 <= w2 -> 0 <= w3 -> w1 + w2 + w3 = 1 ->
    (forall i, w1 * a i + w2 * b i + w3 * c i = 0) ->
    w1 * f a + w2 * f b + w3 * f c = 0.

(* premisa de seccion, descargada al cerrar: no es un hecho importado *)
Variable Hdies : moc_dies_at_every_equilibrium.

Lemma moc_zero_value : f moc_zero = 0.
Proof.
  pose proof (Hdies 1 0 0 moc_zero moc_zero moc_zero) as H.
  assert (E : 1 * f moc_zero + 0 * f moc_zero + 0 * f moc_zero = 0)
    by (apply H; try lra; intro i; unfold moc_zero; ring).
  lra.
Qed.

Lemma moc_odd (e : moc_vec) : f (moc_scal (-1) e) = - f e.
Proof.
  assert (E : / 2 * f e + / 2 * f (moc_scal (-1) e) + 0 * f moc_zero = 0).
  { apply Hdies; try lra. intro i. unfold moc_scal, moc_zero. ring. }
  lra.
Qed.

Theorem moc_additive (a b : moc_vec) : f (moc_add a b) = f a + f b.
Proof.
  assert (E : / 3 * f a + / 3 * f b + / 3 * f (moc_scal (-1) (moc_add a b)) = 0).
  { apply Hdies; try lra. intro i. unfold moc_scal, moc_add. field. }
  rewrite moc_odd in E. lra.
Qed.

Theorem moc_homogeneous (r : R) (e : moc_vec) : f (moc_scal r e) = r * f e.
Proof.
  destruct (Rtotal_order r 0) as [Hr | [Hr | Hr]].
  - (* r < 0: r e y e, pesos 1/(1-r) y -r/(1-r) *)
    assert (E : / (1 - r) * f (moc_scal r e) + (- r / (1 - r)) * f e + 0 * f moc_zero = 0).
    { apply Hdies.
      - left. apply Rinv_0_lt_compat. lra.
      - unfold Rdiv. apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra].
      - lra.
      - field. lra.
      - intro i. unfold moc_scal, moc_zero. field. lra. }
    assert (Hp : 0 < 1 - r) by lra.
    apply (Rmult_eq_reg_l (/ (1 - r))); [| apply Rgt_not_eq, Rinv_0_lt_compat; lra].
    unfold Rdiv in E. lra.
  - (* r = 0 *)
    subst r.
    assert (E : 1 * f (moc_scal 0 e) + 0 * f moc_zero + 0 * f moc_zero = 0).
    { apply Hdies; try lra. intro i. unfold moc_scal, moc_zero. ring. }
    lra.
  - (* r > 0: r e y (-1) e, pesos 1/(1+r) y r/(1+r) *)
    assert (E : / (1 + r) * f (moc_scal r e) + (r / (1 + r)) * f (moc_scal (-1) e)
                + 0 * f moc_zero = 0).
    { apply Hdies.
      - left. apply Rinv_0_lt_compat. lra.
      - unfold Rdiv. apply Rmult_le_pos; [lra | left; apply Rinv_0_lt_compat; lra].
      - lra.
      - field. lra.
      - intro i. unfold moc_scal, moc_zero. field. lra. }
    rewrite moc_odd in E.
    apply (Rmult_eq_reg_l (/ (1 + r))); [| apply Rgt_not_eq, Rinv_0_lt_compat; lra].
    unfold Rdiv in E. lra.
Qed.

End Classification.

(* EL ENUNCIADO: un acoplamiento cuyo campo muere en todo equilibrio rapido es
   lineal (aditivo y homogeneo). Con first_moment_coupling_dies_at_equilibrium
   (la suficiencia, en MomentOrderDecidesTheSlowField.v), la clasificacion es un syss. *)
Theorem coupling_that_dies_everywhere_is_linear (f : moc_vec -> R) :
  moc_dies_at_every_equilibrium f ->
  (forall a b, f (moc_add a b) = f a + f b) /\
  (forall r e, f (moc_scal r e) = r * f e).
Proof.
  intros H. split; [apply moc_additive | apply moc_homogeneous]; exact H.
Qed.

(* No vacuidad: el segundo momento (la reparacion minima) NO cumple la hipotesis.
   f(e) = e_0^2 con regiones +1 y -1 a pesos 1/2: media 0, pero el promedio de f es 1. *)
Theorem second_moment_does_not_die_everywhere :
  ~ moc_dies_at_every_equilibrium (fun e => e 0%nat * e 0%nat).
Proof.
  intros H.
  assert (E : / 2 * (1 * 1) + / 2 * (-1 * -1) + 0 * (0 * 0) = 0).
  { apply (H (/ 2) (/ 2) 0 (fun _ => 1) (fun _ => -1) (fun _ => 0)); try lra.
    intro i. lra. }
  lra.
Qed.
