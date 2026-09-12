(**********************************************************************)
(* DirectionOnlyCouplingIsBlind.v                                     *)
(*                                                                    *)
(* QUE DICE. Si el entorno responde solo a la DIRECCION de la conducta *)
(* del jugador y no a su MAGNITUD, entonces la ganancia que se mide en *)
(* el punto fijo vale lambda' - mu' EXACTAMENTE, cualesquiera sean los *)
(* parametros del campo de atencion. La cantidad medida es ciega al    *)
(* campo: no es una medicion, es una identidad algebraica.            *)
(*                                                                    *)
(* DE DONDE SALE. No es un ejercicio abstracto. El instrumento del     *)
(* proyecto (analysis/lewin_former.py, Apendice J del paper) acopla al *)
(* entorno via `id_p = normalize(b_p)`, es decir por la direccion sola.*)
(* Su barrido de 14 filas reproduce lambda' - mu' con desvio <= 0.0021 *)
(* y eso se leia como evidencia de que la unificacion gamma = |lambda| *)
(* se sostiene en una instancia softmax entrenada. El teorema de abajo *)
(* dice que ese numero sale igual con CUALQUIER campo, incluido uno    *)
(* que no sea atencion, asi que no es evidencia de nada sobre atencion.*)
(*                                                                    *)
(* POR QUE IMPORTA MAS ALLA DEL INSTRUMENTO. La magnitud de b es donde *)
(* vive W_v. Dos resultados del propio paper pasan por ahi:           *)
(*                                                                    *)
(*   - Observacion 5: W_v es exactamente el parametro que el flujo     *)
(*     lento NO puede mover (grad_{W_v} F = 0). Un instrumento que     *)
(*     normaliza la magnitud no puede medir el drift de W_v, porque    *)
(*     W_v no afecta nada en el.                                      *)
(*                                                                    *)
(*   - El criterio del canal de valor (K.4): el piso c_V = ||W_v|| de  *)
(*     la sensibilidad CRUZADA es independiente de T, y es la razon    *)
(*     por la que ninguna temperatura alcanza small-gain. Al normalizar*)
(*     la magnitud, el instrumento tiene c_V = 0 por construccion: vive*)
(*     justo en el regimen donde la obstruccion no existe. El unico    *)
(*     instrumento del proyecto no puede ver la unica obstruccion que  *)
(*     el proyecto identifico.                                        *)
(*                                                                    *)
(* FORMA MULTIPLICADA, SIN DIVISION. El punto fijo no nulo se escribe  *)
(* `lam * u = lam - mu` y no `u = 1 - mu/lam`: son equivalentes bajo   *)
(* lam <> 0, y la primera no necesita hipotesis de no-nulidad ni le da *)
(* trabajo a lra. La ganancia reportada ES `lam * u`, asi que el       *)
(* enunciado central queda sin division por construccion.             *)
(*                                                                    *)
(* CAUTELA CON CONTRAEJEMPLO ADENTRO. `gain_moves_with_magnitude`      *)
(* exhibe dos acoplamientos que difieren SOLO en la magnitud y dan     *)
(* ganancias distintas. Esta ahi para que podar la distincion          *)
(* direccion/magnitud -- "normalizar es inofensivo" -- rompa la        *)
(* compilacion en vez de pasar como limpieza.                         *)
(**********************************************************************)

Require Import Reals.
Require Import Lra.

Local Open Scope R_scope.

(**********************************************************************)
(* 1. Los dos acoplamientos                                           *)
(**********************************************************************)

(* Acoplamiento por DIRECCION SOLA. El campo entra unicamente como un  *)
(* versor, de modo que su magnitud no aparece en la recurrencia del    *)
(* escalar de adopcion. Es literalmente `d_adopt` de runtime_state.    *)
Definition dir_step (eta lam mu u : R) : R :=
  u + eta * (lam * u * (1 - u) - mu * u).

(* Acoplamiento que SI ve la magnitud: el factor g > 0 es ||b||, donde *)
(* vive W_v. Es el instrumento que habria que escribir.               *)
Definition mag_step (eta lam mu g u : R) : R :=
  u + eta * (g * lam * u * (1 - u) - mu * u).

Definition is_fixed (step u : R) : Prop := step = u.

(* La ganancia que el instrumento reporta como |lambda| y como gamma.  *)
Definition reported_gain (lam u : R) : R := lam * u.

(**********************************************************************)
(* 2. El punto fijo no nulo, en forma multiplicada                    *)
(**********************************************************************)

Lemma dir_fixed_iff (eta lam mu u : R) :
  eta <> 0 -> u <> 0 ->
  is_fixed (dir_step eta lam mu u) u <-> lam * u = lam - mu.
Proof.
  intros Heta Hu. unfold is_fixed, dir_step. split.
  - intro H.
    assert (Hz : eta * (lam * u * (1 - u) - mu * u) = 0) by lra.
    assert (Hw : lam * u * (1 - u) - mu * u = 0).
    { destruct (Rmult_integral _ _ Hz) as [Hc | Hc]; [contradiction | exact Hc]. }
    (* u * (lam - lam*u - mu) = 0 y u <> 0 *)
    assert (Hfac : u * (lam - lam * u - mu) = 0) by nra.
    destruct (Rmult_integral _ _ Hfac) as [Hc | Hc]; [contradiction | lra].
  - intro H.
    assert (Hk : lam * u * (1 - u) - mu * u = 0) by nra.
    rewrite Hk. ring.
Qed.

(**********************************************************************)
(* 3. EL TEOREMA: la ganancia medida es lambda' - mu', y el campo no   *)
(*    aparece por ningun lado                                         *)
(**********************************************************************)

Theorem direction_only_gain_is_lambda_minus_mu (eta lam mu u : R) :
  eta <> 0 -> u <> 0 ->
  is_fixed (dir_step eta lam mu u) u ->
  reported_gain lam u = lam - mu.
Proof.
  intros Heta Hu Hfix. unfold reported_gain.
  apply (proj1 (dir_fixed_iff eta lam mu u Heta Hu) Hfix).
Qed.

(* La forma que hace visible la ceguera: dos configuraciones de campo  *)
(* CUALESQUIERA -- distinto W_q, W_k, W_v, distinta T, distinta d --   *)
(* dan la MISMA ganancia, porque ninguna entra en la ecuacion.        *)
Theorem reported_gain_is_blind_to_the_field (eta lam mu u1 u2 : R) :
  eta <> 0 -> u1 <> 0 -> u2 <> 0 ->
  is_fixed (dir_step eta lam mu u1) u1 ->
  is_fixed (dir_step eta lam mu u2) u2 ->
  reported_gain lam u1 = reported_gain lam u2.
Proof.
  intros Heta H1 H2 F1 F2.
  rewrite (direction_only_gain_is_lambda_minus_mu eta lam mu u1 Heta H1 F1).
  rewrite (direction_only_gain_is_lambda_minus_mu eta lam mu u2 Heta H2 F2).
  reflexivity.
Qed.

(* Corolario de lectura: la coincidencia numerica del Apendice J no es *)
(* evidencia sobre atencion. Cualquier lam, mu la producen.           *)
Corollary sweep_agreement_carries_no_information (eta lam mu u : R) :
  eta <> 0 -> u <> 0 ->
  is_fixed (dir_step eta lam mu u) u ->
  exists c : R, reported_gain lam u = c /\ c = lam - mu.
Proof.
  intros Heta Hu Hfix. exists (lam - mu). split; [| reflexivity].
  apply (direction_only_gain_is_lambda_minus_mu eta lam mu u); assumption.
Qed.

(**********************************************************************)
(* 4. Con magnitud, la ganancia SI se mueve                           *)
(**********************************************************************)

Lemma mag_fixed_gain (eta lam mu g u : R) :
  eta <> 0 -> u <> 0 ->
  is_fixed (mag_step eta lam mu g u) u ->
  g * (lam * u) = g * lam - mu.
Proof.
  intros Heta Hu H. unfold is_fixed, mag_step in H.
  assert (Hz : eta * (g * lam * u * (1 - u) - mu * u) = 0) by lra.
  assert (Hw : g * lam * u * (1 - u) - mu * u = 0).
  { destruct (Rmult_integral _ _ Hz) as [Hc | Hc]; [contradiction | exact Hc]. }
  assert (Hfac : u * (g * lam - g * lam * u - mu) = 0) by nra.
  destruct (Rmult_integral _ _ Hfac) as [Hc | Hc]; [contradiction | nra].
Qed.

(**********************************************************************)
(* 5. LA CAUTELA, CON SU CONTRAEJEMPLO ADENTRO                        *)
(*                                                                    *)
(* Dos acoplamientos con los MISMOS lambda' y mu', que difieren solo   *)
(* en la magnitud del campo, dan ganancias distintas. Concretamente    *)
(* lam = 2, mu = 1, y g = 1 contra g = 2:                             *)
(*   g=1 : punto fijo u = 1/2, ganancia g*lam*u = 1   = 2*1 - 1        *)
(*   g=2 : punto fijo u = 3/4, ganancia g*lam*u = 3   = 2*2 - 1        *)
(* Podar la distincion direccion/magnitud rompe esto.                 *)
(**********************************************************************)

Lemma witness_g1 : is_fixed (mag_step 1 2 1 1 (1/2)) (1/2).
Proof. unfold is_fixed, mag_step. lra. Qed.

Lemma witness_g2 : is_fixed (mag_step 1 2 1 2 (3/4)) (3/4).
Proof. unfold is_fixed, mag_step. lra. Qed.

Theorem gain_moves_with_magnitude :
  exists lam mu g1 g2 u1 u2 : R,
    is_fixed (mag_step 1 lam mu g1 u1) u1 /\
    is_fixed (mag_step 1 lam mu g2 u2) u2 /\
    u1 <> 0 /\ u2 <> 0 /\
    g1 * reported_gain lam u1 <> g2 * reported_gain lam u2.
Proof.
  exists 2, 1, 1, 2, (1/2), (3/4).
  unfold reported_gain.
  repeat split; try lra.
  - exact witness_g1.
  - exact witness_g2.
Qed.

(* Y la version que nombra el costo: normalizar la conducta pone el    *)
(* piso del canal de valor en cero. c_V = ||W_v|| es, en este modelo,  *)
(* el g de mag_step; direction-only es g ausente, que es el unico caso *)
(* en que la ganancia no depende de el.                              *)
Theorem normalizing_sets_the_value_channel_floor_to_zero :
  forall lam mu u : R,
    u <> 0 ->
    is_fixed (dir_step 1 lam mu u) u ->
    (* la ganancia no cambia si el canal de valor se escala por g *)
    forall g : R, reported_gain lam u = lam - mu.
Proof.
  intros lam mu u Hu Hfix g.
  apply (direction_only_gain_is_lambda_minus_mu 1 lam mu u); try lra; assumption.
Qed.
