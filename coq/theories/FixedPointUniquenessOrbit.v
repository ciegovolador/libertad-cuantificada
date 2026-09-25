(**********************************************************************)
(* Unicidad del punto fijo y decrecimiento de la orbita.               *)
(*                                                                    *)
(* Contexto. la estabilidad rapida pide TRES cosas: equilibrio unico, estabilidad       *)
(* global, y radio espectral < 1. TanhBoundGlobalContraction.v cerro   *)
(* la contraccion |F(p)| < |p| bajo cota de paso. Aqui se cierra la    *)
(* pieza de UNICIDAD, y se describe la orbita.                         *)
(*                                                                    *)
(* Lo que se prueba.                                                   *)
(*  - mytanh_zero_iff : tanh x = 0 <-> x = 0. Sale de tanh_pos/        *)
(*    tanh_neg por tricotomia; no existia.                             *)
(*  - Fc_unique_fixed_point : p es punto fijo de                       *)
(*    F(p) = p - eta*c*tanh(p/s)  <->  p = 0. No solo que 0 lo sea:    *)
(*    que NO HAY OTRO. Con eso, dos de las tres piezas de la estabilidad rapida quedan  *)
(*    cerradas sobre esta familia (unicidad + contraccion).            *)
(*  - orbit_strictly_decreasing : |orbit (S n) p| < |orbit n p|        *)
(*    mientras la orbita no haya llegado a 0.                          *)
(*  - orbit_at_zero : 0 es fijo para toda la orbita.                   *)
(*                                                                    *)
(* Lo que FALTA para la estabilidad rapida de un jugador sobre esta familia, dicho sin  *)
(* suavizar. La sucesion |orbit n p| es decreciente y acotada por      *)
(* abajo, luego converge; que su limite sea 0 NO esta probado aqui.    *)
(* No basta el argumento de factor uniforme: no lo hay. Para p grande, *)
(* tanh(p/s) -> 1 y F(p) -> p - eta*c, de modo que |F(p)|/|p| -> 1;    *)
(* la contraccion es estricta pero no uniforme. Cerrarlo pide un       *)
(* argumento de limite sobre sucesiones (Coq.Reals: sequences), que    *)
(* no se intento. Es un hueco acotado y con tecnica conocida, no una   *)
(* pregunta abierta.                                                   *)
(*                                                                    *)
(* Y sigue sin ser la estabilidad rapida del paper: una coordenada, transporte          *)
(* diagonal, UN jugador con el entorno congelado. la estabilidad rapida se enuncia      *)
(* sobre el mapa acoplado de DOS jugadores (K.4, aviso del mapa        *)
(* acoplado).                                                          *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)
Require Import Libertad.HopfieldResidualInstability.
Require Import Reals Lra.
Require Import Libertad.TanhBoundGlobalContraction.
Open Scope R_scope.

(* tanh se anula solo en 0 -- de tanh_pos/tanh_neg por tricotomia *)
Lemma mytanh_zero_iff (x : R) : mytanh x = 0 <-> x = 0.
Proof.
  split; intro H.
  - destruct (Rtotal_order x 0) as [Hlt | [Heq | Hgt]].
    + pose proof (tanh_neg x Hlt); lra.
    + exact Heq.
    + pose proof (tanh_pos x Hgt); lra.
  - subst; apply tanh_zero.
Qed.

Section Uniqueness.
Variable eta c s : R.
Hypothesis Heta : eta > 0.
Hypothesis Hc : c > 0.
Hypothesis Hs : s > 0.

(* el punto fijo de F(p) = p - eta*c*tanh(p/s) es UNICO, y es 0 *)
Theorem Fc_unique_fixed_point (p : R) :
  p - eta * c * mytanh (p / s) = p <-> p = 0.
Proof.
  assert (Hec : 0 < eta * c) by (apply Rmult_lt_0_compat; lra).
  split; intro H.
  - assert (Hz : mytanh (p / s) = 0) by nra.
    pose proof (proj1 (mytanh_zero_iff (p / s)) Hz) as Hps.
    (* p/s = 0 con s <> 0 implica p = 0 *)
    assert (Hid : p = (p / s) * s) by (field; lra).
    rewrite Hps in Hid. lra.
  - subst. replace (0 / s) with 0 by (field; lra).
    rewrite tanh_zero. ring.
Qed.

End Uniqueness.

Section Orbit.
Variable eta c s : R.
Hypothesis Heta : eta > 0.
Hypothesis Hc : c > 0.
Hypothesis Hs : s > 0.
Hypothesis Hstep : eta * c / s < 2.

Definition F (p : R) : R := p - eta * c * mytanh (p / s).

Fixpoint orbit (n : nat) (p : R) : R :=
  match n with O => p | S k => F (orbit k p) end.

(* el modulo de la orbita decrece estrictamente mientras no se llegue a 0 *)
Theorem orbit_strictly_decreasing (n : nat) (p : R) (Hp : orbit n p <> 0) :
  Rabs (orbit (S n) p) < Rabs (orbit n p).
Proof.
  simpl. unfold F.
  exact (Fc_global_contraction eta c s Heta Hc Hs Hstep (orbit n p) Hp).
Qed.

(* y 0 es punto fijo de toda la orbita *)
Theorem orbit_at_zero (n : nat) : orbit n 0 = 0.
Proof.
  induction n as [| k IH]; simpl; [reflexivity |].
  rewrite IH. unfold F.
  replace (0 / s) with 0 by (field; lra).
  rewrite tanh_zero. ring.
Qed.

End Orbit.
