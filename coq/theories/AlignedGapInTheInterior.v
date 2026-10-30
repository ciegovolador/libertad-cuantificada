(**********************************************************************)
(* AlignedGapInTheInterior.v                                          *)
(*                                                                    *)
(* EL HUECO QUE ATACA. La revision de arbitro del 2026-09-13 (A3)     *)
(* sostiene que la hipotesis de alineacion del Apendice B.4 -- «el    *)
(* funcional de brecha es autovector izquierdo del mapa acoplado» --  *)
(* es satisfacible SOLO EN LA FRONTERA dentro de la familia mecanica: *)
(*                                                                    *)
(*   «En el unico caso mecanizado (2x2, a=1), la ecuacion del         *)
(*    autovector fuerza gamma=1, lambda=-1: la alineacion vale        *)
(*    exactamente en la frontera que el teorema pretende certificar,  *)
(*    y en ningun interior.»                                          *)
(*                                                                    *)
(* De ahi concluye que la «restriccion falsable» de la seccion 4.4 es *)
(* contrastable solo en un conjunto de MEDIDA CERO, y el paper lo     *)
(* concedio en prosa (B.4, y el resumen de 4.4).                      *)
(*                                                                    *)
(* QUE SE PRUEBA ACA. La observacion del arbitro es CIERTA, pero de   *)
(* la brecha SIN PESOS, no de la familia. Fijar el funcional en       *)
(* h = (1,-1) -- comparar a los dos jugadores en unidades crudas --   *)
(* es lo que fuerza gamma=1. Con la brecha leida en las unidades del  *)
(* propio juego, h = (1,-c), la alineacion vale para TODO gamma>0:    *)
(*                                                                    *)
(*   1. weighted_gap_is_aligned: para todo c, h=(1,-c) es autovector  *)
(*      izquierdo de Jbil(c*c) con autovalor -c. Sin hipotesis.      *)
(*                                                                    *)
(*   2. unweighted_gap_aligned_iff_frontier: h=(1,-1) esta alineado   *)
(*      syss gamma=1 y mu=-1. Es EXACTAMENTE la cuenta del arbitro,   *)
(*      mecanizada como bicondicional -- queda ADENTRO del archivo,   *)
(*      asi que podar la distincion de unidades rompe la compilacion. *)
(*                                                                    *)
(*   3. aligned_gap_exists_in_the_interior: para todo gamma>0 con     *)
(*      gamma<>1 existe una brecha alineada cuya tasa cae ESTRICTA-   *)
(*      MENTE fuera del circulo unidad (|mu| = sqrt gamma <> 1), y    *)
(*      esa tasa anula el polinomio caracteristico. El interior NO    *)
(*      esta vacio.                                                   *)
(*                                                                    *)
(*   4. alignment_and_frontier_are_decoupled: y sin embargo la        *)
(*      frontera sigue estando en gamma=1. Esa es la carga util: la   *)
(*      alineacion deja de coincidir con el cruce. Antes la hipotesis *)
(*      solo se podia contrastar DONDE el teorema ya sabia la         *)
(*      respuesta; ahora se contrasta en un conjunto de medida plena  *)
(*      y el cruce sigue siendo un hecho separado que puede fallar.   *)
(*                                                                    *)
(* POR QUE ES LA BRECHA Y NO UN FUNCIONAL CUALQUIERA. Que existan     *)
(* autovectores izquierdos es trivial; lo que no es trivial es que el *)
(* que funciona SIGA SIENDO UNA BRECHA. h=(1,-c) es antisimetrico en  *)
(* los dos jugadores y se anula exactamente sobre la recta            *)
(* v2 = v1/c (`weighted_gap_vanishes_on_the_diagonal`): es la misma   *)
(* comparacion, con el segundo jugador medido en sus unidades. El     *)
(* cambio de unidades ya es vocabulario del marco                     *)
(* (DiagonalGaugeSymmetrization.v).                                   *)
(*                                                                    *)
(* ALCANCE HONESTO. Dimension 2, mapa lineal, gamma>0: es la misma    *)
(* linealizacion bilateral de GapObservableClosesTheTwoFreedoms.v, ni *)
(* mas general ni menos. Para gamma<0 no hay brecha alineada REAL     *)
(* (`no_real_aligned_gap_when_gamma_negative`): mu*mu=gamma no tiene  *)
(* solucion real, de modo que el resultado es de la rama gamma>0 y se *)
(* declara asi. Y esto cierra la PRIMERA mitad de la demanda A3       *)
(* -- «exhibir parametros alineados en el interior» --; la segunda    *)
(* -- acotar el desplazamiento del cruce medido contra O(eta mu') en  *)
(* la instancia softmax -- es medicion, no algebra, y sigue abierta.  *)
(**********************************************************************)

Require Import Reals.
Require Import Lra.
Require Import Libertad.GapObservableClosesTheTwoFreedoms.

Local Open Scope R_scope.

(* La brecha con peso: compara a los dos jugadores despues de reescalar
   al segundo por c. c=1 es la brecha cruda del arbitro. *)
Definition wgap (c : R) : GapVec := mk_gapvec 1 (- c).

(**********************************************************************)
(* 1. Para toda escala, la brecha pesada esta alineada                *)
(**********************************************************************)

Theorem weighted_gap_is_aligned :
  forall c : R, left_eigen (wgap c) (Jbil (c * c)) (- c).
Proof.
  intro c. unfold left_eigen, wgap, Jbil; simpl. split; ring.
Qed.

(* la misma, parametrizada por gamma: evita reescrituras por ocurrencia. *)
Theorem weighted_gap_is_aligned_at :
  forall gamma c : R, c * c = gamma -> left_eigen (wgap c) (Jbil gamma) (- c).
Proof.
  intros gamma c H; subst gamma. apply weighted_gap_is_aligned.
Qed.

(* y su tasa es raiz caracteristica: el cruce se hereda. *)
Theorem weighted_gap_rate_is_a_characteristic_root :
  forall c : R, char_at (Jbil (c * c)) (- c) = 0.
Proof.
  intro c. rewrite Jbil_char. ring.
Qed.

(* sigue siendo una BRECHA: antisimetrica, y se anula sobre la diagonal
   reescalada v2 = v1 / c. *)
Theorem weighted_gap_vanishes_on_the_diagonal :
  forall c v : R, c <> 0 -> gap_of (wgap c) (mk_gapvec v (v / c)) = 0.
Proof.
  intros c v Hc. unfold gap_of, wgap; simpl. field. exact Hc.
Qed.

(**********************************************************************)
(* 2. La cuenta del arbitro, mecanizada: sin pesos, solo la frontera  *)
(**********************************************************************)

Theorem unweighted_gap_aligned_iff_frontier :
  forall gamma mu : R,
    left_eigen (wgap 1) (Jbil gamma) mu <-> (mu = -1 /\ gamma = 1).
Proof.
  intros gamma mu. unfold left_eigen, wgap, Jbil; simpl. split.
  - intros [H1 H2]. split; lra.
  - intros [Hm Hg]; subst; split; ring.
Qed.

(**********************************************************************)
(* 3. El interior no esta vacio                                       *)
(**********************************************************************)

Theorem aligned_gap_exists_in_the_interior :
  forall gamma : R,
    0 < gamma -> gamma <> 1 ->
    exists (h : GapVec) (mu : R),
      left_eigen h (Jbil gamma) mu
      /\ char_at (Jbil gamma) mu = 0
      /\ Rabs mu <> 1
      /\ v1 h = 1 /\ v2 h < 0.
Proof.
  intros gamma Hpos Hne.
  assert (Hsq : sqrt gamma * sqrt gamma = gamma) by (apply sqrt_sqrt; lra).
  assert (Hspos : 0 < sqrt gamma) by (apply sqrt_lt_R0; exact Hpos).
  exists (wgap (sqrt gamma)), (- sqrt gamma).
  split; [ apply weighted_gap_is_aligned_at; exact Hsq | ].
  split; [ rewrite Jbil_char; nra | ].
  split.
  - rewrite Rabs_Ropp, Rabs_pos_eq by lra.
    intro Hone. apply Hne. rewrite Hone in Hsq. lra.
  - split; simpl; [ reflexivity | lra ].
Qed.

(* la tasa es la de la Proposicion 3(iv): |mu| = sqrt gamma *)
Theorem aligned_gap_rate_is_sqrt_gamma :
  forall gamma : R, 0 <= gamma -> Rabs (- sqrt gamma) = sqrt gamma.
Proof.
  intros gamma Hpos. rewrite Rabs_Ropp. apply Rabs_pos_eq, sqrt_positivity.
  exact Hpos.
Qed.

(**********************************************************************)
(* 4. Alineacion y frontera quedan DESACOPLADAS                       *)
(**********************************************************************)

Theorem alignment_and_frontier_are_decoupled :
  forall gamma : R,
    0 < gamma ->
    left_eigen (wgap (sqrt gamma)) (Jbil gamma) (- sqrt gamma)
    /\ (Rabs (- sqrt gamma) = 1 <-> gamma = 1).
Proof.
  intros gamma Hpos.
  assert (Hsq : sqrt gamma * sqrt gamma = gamma) by (apply sqrt_sqrt; lra).
  assert (Hspos : 0 < sqrt gamma) by (apply sqrt_lt_R0; exact Hpos).
  split.
  - apply weighted_gap_is_aligned_at; exact Hsq.
  - rewrite Rabs_Ropp, Rabs_pos_eq by lra. split.
    + intro Hone. rewrite Hone in Hsq. lra.
    + intro Hg. subst gamma. rewrite sqrt_1. reflexivity.
Qed.

(**********************************************************************)
(* 5. Alcance: la rama gamma < 0 no tiene brecha alineada real        *)
(**********************************************************************)

Theorem no_real_aligned_gap_when_gamma_negative :
  forall (gamma : R) (h : GapVec) (mu : R),
    gamma < 0 -> v1 h = 1 -> ~ left_eigen h (Jbil gamma) mu.
Proof.
  intros gamma h mu Hneg Hh1 [H1 H2].
  unfold Jbil in H1, H2; simpl in H1, H2.
  (* H1 : v1 h * 0 + v2 h * 1 = mu * v1 h  =>  v2 h = mu *)
  (* H2 : v1 h * gamma + v2 h * 0 = mu * v2 h  =>  gamma = mu * mu *)
  assert (Hv2 : v2 h = mu) by (rewrite Hh1 in H1; lra).
  rewrite Hh1, Hv2 in H2. nra.
Qed.
