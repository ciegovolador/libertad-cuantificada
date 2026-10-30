(**********************************************************************)
(* El signo del transporte decide la direccion: dicotomia de estabilidad *)
(* para la coordenada del sistema de claves de cubo.                   *)
(*                                                                    *)
(* Contexto. ProductMeasureCubeKeysN2.v prueba que, sobre claves de    *)
(* cubo con transporte diagonal, la conducta de la coordenada l es     *)
(*     b_l(p) = (m_l/sqrt n) * tanh(p_l/(T sqrt n)),                   *)
(* de modo que la capa rapida se parte en coordenadas independientes,  *)
(* cada una identica al sistema R=2 de la Observacion 7.               *)
(*                                                                    *)
(* Lo que se prueba aca. Para el mapa aditivo de una coordenada        *)
(*     F_m(p) = p + eta * m * tanh(p/s),   eta, s > 0,                 *)
(* el signo de m decide la direccion del movimiento respecto del punto *)
(* fijo p* = 0 (que existe siempre, Fm_fixed_at_zero):                 *)
(*   - m < 0: el iterado se ACERCA a 0 por ambos lados;                *)
(*   - m > 0: se ALEJA por ambos lados.                                *)
(* Ambas mitades en sign_dichotomy_pos_side / _neg_side.               *)
(*                                                                    *)
(* Por que importa. El caso m > 0 es exactamente                       *)
(* HopfieldResidualInstability.repels_from_zero, el resultado          *)
(* NEGATIVO del paper: ahi la estabilidad rapida falla. Lo que faltaba era la otra      *)
(* mitad, y con ella el criterio de signo queda completo sobre esta    *)
(* familia: la estabilidad local depende del signo del transporte, que *)
(* es la instancia diagonal de la pregunta abierta del propio paper    *)
(* (Apendice K.13, seccion 5 item 1(b)): para que familias de V es la  *)
(* parte simetrica de Cov_w(V,C) W_q definida negativa.                *)
(*                                                                    *)
(* Alcance honesto. Es "se mueve hacia" / "se aleja", NO convergencia: *)
(* no se acota el paso, asi que no se prueba que el iterado converja   *)
(* (con eta grande puede sobrepasar y oscilar). Probar contraccion     *)
(* global exigiria tanh(x) <= x, que este bundle no tiene y cuya       *)
(* demostracion pide una cota tipo Pade -- no intentada. Es una        *)
(* coordenada con transporte diagonal; para M llena no hay desacople.  *)
(* Nada aqui prueba la estabilidad rapida, que ademas pide existencia y estabilidad     *)
(* global del mapa acoplado de dos jugadores (K.4, aviso del mapa      *)
(* acoplado).                                                          *)
(*                                                                    *)
(* Nota de depuracion (nueva, para la skill): `nra` no deriva el signo *)
(* de un producto de TRES factores (eta * m * tanh) a partir de los    *)
(* signos por separado; hay que armar el producto en dos `assert`      *)
(* encadenados. Y `Rdiv_neg_pos` no existe en este bundle: p/s < 0     *)
(* se obtiene via `Rinv_0_lt_compat` mas `nra`.                        *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)
Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Open Scope R_scope.

Section SignCriterion.
Variable eta s c : R.
Hypothesis Heta : eta > 0.
Hypothesis Hs : s > 0.
Hypothesis Hc : c > 0.   (* c := -m/sqrt n > 0, es decir transporte m < 0 *)

(* coordenada del sistema de cubo con transporte diagonal NEGATIVO *)
Definition Fneg (p : R) : R := p - eta * c * mytanh (p / s).

Lemma Fneg_fixed_at_zero : Fneg 0 = 0.
Proof.
  unfold Fneg. replace (0 / s) with 0 by (field; lra).
  rewrite tanh_zero. lra.
Qed.

(* el mapa se mueve HACIA el punto fijo, en ambos lados *)
Theorem Fneg_moves_toward_zero_pos (p : R) (Hp : p > 0) : Fneg p < p.
Proof.
  unfold Fneg.
  assert (Hps : p / s > 0) by (apply Rdiv_lt_0_compat; lra).
  pose proof (tanh_pos _ Hps).
  assert (eta * c > 0) by (apply Rmult_lt_0_compat; lra).
  nra.
Qed.

Theorem Fneg_moves_toward_zero_neg (p : R) (Hp : p < 0) : Fneg p > p.
Proof.
  unfold Fneg.
  assert (Hps : p / s < 0).
  { unfold Rdiv. assert (0 < / s) by (apply Rinv_0_lt_compat; lra). nra. }
  pose proof (tanh_neg _ Hps).
  assert (eta * c > 0) by (apply Rmult_lt_0_compat; lra).
  nra.
Qed.

End SignCriterion.

Section SignDichotomy.
Variable eta s : R.
Hypothesis Heta : eta > 0.
Hypothesis Hs : s > 0.

(* el mapa de una coordenada, con transporte m de signo LIBRE *)
Definition Fm (m p : R) : R := p + eta * m * mytanh (p / s).

Lemma Fm_fixed_at_zero (m : R) : Fm m 0 = 0.
Proof.
  unfold Fm. replace (0 / s) with 0 by (field; lra).
  rewrite tanh_zero. lra.
Qed.

(* LA DICOTOMÍA: el signo del transporte decide la dirección del movimiento.
   m < 0  -> el iterado se acerca al punto fijo;
   m > 0  -> se aleja (es el caso de HopfieldResidualInstability.repels_from_zero). *)
Theorem sign_dichotomy_pos_side (m p : R) (Hp : p > 0) :
  (m < 0 -> Fm m p < p) /\ (m > 0 -> Fm m p > p).
Proof.
  assert (Hps : p / s > 0) by (apply Rdiv_lt_0_compat; lra).
  pose proof (tanh_pos _ Hps) as Ht.
  unfold Fm; split; intro Hm.
  - (* nra no multiplica tres hipotesis: se arma el producto a mano *)
    assert (eta * m < 0) by nra.
    assert (eta * m * mytanh (p / s) < 0) by nra. lra.
  - assert (eta * m > 0) by nra.
    assert (eta * m * mytanh (p / s) > 0) by nra. lra.
Qed.

Theorem sign_dichotomy_neg_side (m p : R) (Hp : p < 0) :
  (m < 0 -> Fm m p > p) /\ (m > 0 -> Fm m p < p).
Proof.
  assert (Hps : p / s < 0).
  { unfold Rdiv. assert (0 < / s) by (apply Rinv_0_lt_compat; lra). nra. }
  pose proof (tanh_neg _ Hps) as Ht.
  unfold Fm; split; intro Hm.
  - assert (eta * m < 0) by nra.
    assert (eta * m * mytanh (p / s) > 0) by nra. lra.
  - assert (eta * m > 0) by nra.
    assert (eta * m * mytanh (p / s) < 0) by nra. lra.
Qed.

End SignDichotomy.
