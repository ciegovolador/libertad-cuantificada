(**********************************************************************)
(* WeightDecayBuysRuleMargin.v                                         *)
(*                                                                     *)
(* El weight decay compra margen de estabilidad de la REGLA, y compra   *)
(* exactamente mu.                                                     *)
(*                                                                     *)
(* DE DONDE SALE. La capa lenta desciende g(x,theta). Agregar un        *)
(* termino (mu/2)||theta||^2 a la energia agrega mu*theta al gradiente, *)
(* de modo que el Jacobiano del juego pasa de J a J + mu*I. Y sumar     *)
(* mu*I a una matriz corre TODO su espectro en mu:                      *)
(*                                                                     *)
(*     spec(J + mu I) = spec(J) + mu    =>   kappa_0 -> kappa_0 + mu    *)
(*                                                                     *)
(* donde kappa_0 := min Re lambda es, en la notacion del propio paper,  *)
(* el margen de estabilidad del juego lento (Teorema 1(i)).             *)
(*                                                                     *)
(* POR QUE IMPORTA PARA LA TEORIA, no solo para el algoritmo. El paper  *)
(* define sus dos libertades sobre el ESTADO: la libertad-de-meta sobre *)
(* la reaccion del entorno y la libertad-de-continuacion sobre el filo  *)
(* |lambda| = 1 de la iteracion del estado. Ninguna mide theta. Pero    *)
(* kappa_0 = 0 es exactamente el filo analogo un piso mas arriba -- el  *)
(* de la REGLA -- y el paper lo archiva como «una cuarta escala de la   *)
(* misma frontera» en vez de como lo que mide: si la regla se sostiene. *)
(*                                                                     *)
(* Con eso, el weight decay deja de ser higiene y pasa a tener PRECIO   *)
(* en la moneda del marco: mu de margen de continuacion de la regla,    *)
(* uno a uno. Y como el corrimiento es rigido, el precio no depende de  *)
(* J: se paga lo mismo en un juego docil que en uno adversarial.        *)
(*                                                                     *)
(* ALCANCE (2026-10-12). Lo de arriba es algebra sobre un J FIJO. Como  *)
(* afirmacion sobre el juego vale solo en un punto que sigue siendo     *)
(* estacionario al regularizar (el origen): en cualquier otro, la       *)
(* penalizacion MUEVE el estacionario, y el Jacobiano regularizado se   *)
(* evalua en otro punto. Ahi el resultado es el contrario: a d >= 2 el  *)
(* cero del gauge de rotacion sobrevive (ScaleRayNoMyopicNash.v,        *)
(* Proposicion 23(iii)), y el equilibrio no trivial escalar es silla.   *)
(*                                                                     *)
(* Se mecaniza en m = 2 via traza y determinante -- el idioma que el    *)
(* proyecto ya usa para Routh-Hurwitz (Proposiciones 12 y 14) -- porque *)
(* ahi la positivo-estabilidad es tr > 0 y det > 0 sin tocar            *)
(* autovalores.                                                        *)
(*                                                                     *)
(* Verificacion: `./coq/check.sh theories/WeightDecayBuysRuleMargin.v`. *)
(**********************************************************************)

Require Import Reals Lra Lia.
Open Scope R_scope.

(* J = [[a, b], [c, d]], y su version regularizada J + mu I. *)
Definition wd_tr (a d mu : R) : R := (a + mu) + (d + mu).
Definition wd_det (a b c d mu : R) : R := (a + mu) * (d + mu) - b * c.

(* ================================================================== *)
(* 1. El corrimiento es RIGIDO: traza y determinante se mueven de      *)
(*    manera exactamente predecible.                                   *)
(* ================================================================== *)

Theorem trace_shifts_by_two_mu (a d mu : R) :
  wd_tr a d mu = (a + d) + 2 * mu.
Proof. unfold wd_tr. ring. Qed.

Theorem det_shifts_predictably (a b c d mu : R) :
  wd_det a b c d mu = (a * d - b * c) + mu * (a + d) + mu * mu.
Proof. unfold wd_det. ring. Qed.

(* El polinomio caracteristico se desplaza: z es autovalor de J + mu I
   syss z - mu lo es de J. Es la forma sin autovalores del corrimiento
   rigido del espectro, y es lo que hace que kappa_0 suba exactamente mu. *)
Theorem char_poly_shifts (a b c d mu z : R) :
  (z - (a + mu)) * (z - (d + mu)) - b * c
  = ((z - mu) - a) * ((z - mu) - d) - b * c.
Proof. ring. Qed.

(* ================================================================== *)
(* 2. Y por lo tanto: SIEMPRE alcanza con suficiente weight decay.     *)
(*                                                                     *)
(*    En m = 2 la positivo-estabilidad es tr > 0 y det > 0 (criterio de *)
(*    Routh-Hurwitz de grado 2). Ambos se vuelven positivos pasado un   *)
(*    umbral explicito, para CUALQUIER J.                              *)
(* ================================================================== *)

Theorem weight_decay_always_stabilizes (a b c d mu : R)
  (Hmu1 : 1 <= mu)
  (Hmu2 : Rabs (a + d) + Rabs (a * d - b * c) < mu) :
  wd_tr a d mu > 0 /\ wd_det a b c d mu > 0.
Proof.
  pose proof (Rabs_pos (a + d)) as Ht0.
  pose proof (Rabs_pos (a * d - b * c)) as Hd0.
  pose proof (Rle_abs (a + d)) as Htu.
  pose proof (Rle_abs (- (a + d))) as Htl. rewrite Rabs_Ropp in Htl.
  pose proof (Rle_abs (a * d - b * c)) as Hdu.
  pose proof (Rle_abs (- (a * d - b * c))) as Hdl. rewrite Rabs_Ropp in Hdl.
  split.
  - rewrite trace_shifts_by_two_mu. lra.
  - rewrite det_shifts_predictably.
    (* mu^2 >= mu > |tr| + |det| >= mu*|tr|/mu + |det|; con mu >= 1 alcanza *)
    assert (Hsq : mu * mu >= mu * (Rabs (a + d) + Rabs (a * d - b * c)))
      by nra.
    nra.
Qed.

(* ================================================================== *)
(* 3. El precio, dicho como precio.                                    *)
(*                                                                     *)
(*    El corrimiento de la traza es 2*mu y no depende de J: se paga lo  *)
(*    mismo en un juego docil que en uno adversarial. Eso es lo que     *)
(*    hace del weight decay una cantidad del marco y no una heuristica. *)
(* ================================================================== *)

Theorem margin_purchased_is_independent_of_the_game (a d a' d' mu : R) :
  wd_tr a d mu - (a + d) = wd_tr a' d' mu - (a' + d').
Proof. unfold wd_tr. ring. Qed.

(* Y es monotono: mas regularizacion, mas margen, sin saturacion. *)
Theorem more_decay_more_margin (a d mu mu' : R) (H : mu < mu') :
  wd_tr a d mu < wd_tr a d mu'.
Proof. unfold wd_tr. lra. Qed.
