(**********************************************************************)
(* LO QUE EL GAUGE HABILITA: LA COTA DE BENDIXSON SE PUEDE OPTIMIZAR  *)
(* -- Y EN EL CASO DE ESPECTRO REAL SE VUELVE EXACTA                   *)
(*                                                                    *)
(* DE DONDE SALE. PotentialRotationalIsGaugeDependent.v mostro que la  *)
(* particion J = S_J + A no es libre de unidades. Eso suena a mala     *)
(* noticia, y para la ETIQUETA "potencial/rotacional" lo es. Pero para *)
(* la COTA tiene el signo contrario: si S_J se mueve con las unidades  *)
(* y los autovalores NO, entonces la cota de Bendixson                 *)
(*                                                                    *)
(*     Re(lambda)  <=  lambda_max(S_J)                                 *)
(*                                                                    *)
(* -- la cota de Bendixson -- se puede MINIMIZAR sobre el gauge, y todas *)
(* las versiones son validas a la vez porque el lado izquierdo es      *)
(* invariante. Una cota que se puede optimizar gratis es una cota      *)
(* mejor. Esto es lo que el resultado de gauge HABILITA, no lo que     *)
(* rompe.                                                             *)
(*                                                                    *)
(* EL CALCULO, en 2x2. Bajo el gauge t, la parte simetrica conserva la *)
(* diagonal (a, d) y su fuera-de-diagonal pasa a ser                   *)
(*                                                                    *)
(*     m(t) = (t*b + c/t)/2 ,                                          *)
(*                                                                    *)
(* de modo que lambda_max(S) = (a+d)/2 + sqrt( ((a-d)/2)^2 + m(t)^2 ). *)
(* Como (a+d)/2 y (a-d)/2 no dependen de t, minimizar la cota es       *)
(* minimizar m(t)^2. Y ahi:                                           *)
(*                                                                    *)
(*  `gauge_cross_term_at_least_bc` -- para todo t>0 con b,c>0 se tiene *)
(*    (y `_any_sign`: para todo t>0 y b,c reales; el minimo, con     *)
(*    b*c > 0 de cualquier signo, en `_same_sign`, 2026-11-19)        *)
(*     m(t)^2 >= b*c   (es AM-GM, via (t*b - c/t)^2 >= 0);            *)
(*                                                                    *)
(*  `optimal_gauge_attains_bc` -- y el minimo se ALCANZA, en           *)
(*     t_opt = sqrt(c/b), donde m(t_opt)^2 = b*c exactamente.                *)
(*                                                                    *)
(* EL COROLARIO, que es el punto: los autovalores de J son            *)
(*     (a+d)/2 +- sqrt( ((a-d)/2)^2 + b*c ),                           *)
(* asi que en el gauge optimo la cota de Bendixson NO es una cota:     *)
(* es el autovalor. `bendixson_is_exact_at_optimal_gauge`.             *)
(*                                                                    *)
(* > En el regimen de espectro real (b*c > 0) la cota de Bendixson,    *)
(* > optimizada sobre unidades, es EXACTA.                             *)
(*                                                                    *)
(* Y en el regimen complementario b*c < 0 -- el eje de signo, donde    *)
(* PotentialRotationalIsGaugeDependent.v probo que la rotacion NO se   *)
(* puede quitar -- el optimo es el otro extremo: se puede anular m(t)  *)
(* del todo (`pursuit_gauge_kills_the_cross_term`, t = sqrt(-c/b)),    *)
(* dejando S_J DIAGONAL y la cota en max(a,d). Ahi no es exacta: la    *)
(* parte real verdadera es (a+d)/2, y sobra |a-d|/2. Se dice, no se    *)
(* suaviza.                                                           *)
(*                                                                    *)
(* LA LECTURA. Los dos regimenes del proyecto se separan otra vez, y   *)
(* por tercera vez por el mismo signo:                                 *)
(*   b*c > 0 : la rotacion es removible, y la cota se vuelve exacta;   *)
(*   b*c < 0 : la rotacion es irremovible, y la cota queda con una     *)
(*             holgura de |a-d|/2 que ninguna eleccion de unidades     *)
(*             puede cerrar.                                           *)
(* La holgura de Bendixson NO es un defecto de la desigualdad: es      *)
(* exactamente la parte rotacional que el gauge no puede tocar.        *)
(*                                                                    *)
(* ALCANCE HONESTO:                                                    *)
(*  - 2x2. La version general-n de "optimizar Bendixson sobre gauge    *)
(*    diagonal" es un problema de optimizacion real, no una identidad; *)
(*    no se intenta aca.                                               *)
(*  - Se prueban las identidades y la desigualdad AM-GM sobre m(t)^2;  *)
(*    que lambda_max(S) tenga esa forma cerrada es algebra 2x2         *)
(*    estandar y se usa como lectura, no se re-mecaniza.               *)
(*  - No se afirma que el gauge optimo sea "el correcto" en ningun     *)
(*    sentido de modelado: es el que da la mejor cota.                 *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

(* El termino fuera de diagonal de la parte simetrica, bajo el gauge t. *)
Definition cross_sym (t b c : R) : R := (t * b + c / t) / 2.

(* AM-GM en forma limpia, sin divisiones en el contexto. *)
Lemma amgm_half (u v : R) : u * v <= (u + v) / 2 * ((u + v) / 2).
Proof.
  pose proof (Rle_0_sqr (u - v)) as Hsq. unfold Rsqr in Hsq. lra.
Qed.

(* AM-GM: ninguna eleccion de unidades baja el cruzado por debajo de b*c. *)
Lemma gauge_cross_term_at_least_bc (t b c : R) :
  0 < t -> 0 < b -> 0 < c -> b * c <= cross_sym t b c * cross_sym t b c.
Proof.
  intros Ht Hb Hc. unfold cross_sym.
  assert (Hcancel : (t * b) * (c / t) = b * c) by (field; lra).
  rewrite <- Hcancel. apply amgm_half.
Qed.

(* Y el minimo se alcanza: en t* = sqrt(c/b) el cruzado es exactamente b*c. *)
Lemma optimal_gauge_attains_bc (b c : R) (Hb : 0 < b) (Hc : 0 < c) :
  cross_sym (sqrt (c / b)) b c * cross_sym (sqrt (c / b)) b c = b * c.
Proof.
  assert (Hcb : 0 < c / b) by (apply Rdiv_lt_0_compat; assumption).
  assert (Hs : 0 < sqrt (c / b)) by (apply sqrt_lt_R0; exact Hcb).
  assert (Hsq : sqrt (c / b) * sqrt (c / b) = c / b) by (apply sqrt_sqrt; lra).
  unfold cross_sym.
  (* t*b = c/t en el gauge optimo, luego el cruzado es t*b y su cuadrado b*c *)
  assert (Hbal : sqrt (c / b) * b = c / sqrt (c / b)).
  { apply (Rmult_eq_reg_r (sqrt (c / b))); [| lra].
    replace (sqrt (c / b) * b * sqrt (c / b))
      with ((sqrt (c / b) * sqrt (c / b)) * b) by ring.
    rewrite Hsq. field. split; [lra | lra]. }
  rewrite <- Hbal.
  replace ((sqrt (c / b) * b + sqrt (c / b) * b) / 2)
    with (sqrt (c / b) * b) by field.
  replace (sqrt (c / b) * b * (sqrt (c / b) * b))
    with ((sqrt (c / b) * sqrt (c / b)) * (b * b)) by ring.
  rewrite Hsq. field. lra.
Qed.

(* EL COROLARIO. Los autovalores de J son (a+d)/2 +- sqrt(((a-d)/2)^2 + b*c);
   en el gauge optimo la cota de Bendixson tiene EXACTAMENTE esa forma, o
   sea que deja de ser cota y pasa a ser el autovalor. *)
Theorem bendixson_is_exact_at_optimal_gauge (a d b c : R) (Hb : 0 < b) (Hc : 0 < c) :
  (a + d) / 2
    + sqrt (((a - d) / 2) * ((a - d) / 2)
            + cross_sym (sqrt (c / b)) b c * cross_sym (sqrt (c / b)) b c)
  = (a + d) / 2 + sqrt (((a - d) / 2) * ((a - d) / 2) + b * c).
Proof.
  rewrite (optimal_gauge_attains_bc b c Hb Hc). reflexivity.
Qed.

(* EL REGIMEN COMPLEMENTARIO. Con b*c < 0 -- persecucion-huida -- el gauge
   optimo hace lo contrario: ANULA el cruzado, dejando S_J diagonal. *)
Lemma pursuit_gauge_kills_the_cross_term (b c : R) (Hb : 0 < b) (Hc : c < 0) :
  cross_sym (sqrt (- c / b)) b c = 0.
Proof.
  assert (Hcb : 0 < - c / b) by (apply Rdiv_lt_0_compat; lra).
  assert (Hs : 0 < sqrt (- c / b)) by (apply sqrt_lt_R0; exact Hcb).
  assert (Hsq : sqrt (- c / b) * sqrt (- c / b) = - c / b)
    by (apply sqrt_sqrt; lra).
  unfold cross_sym.
  apply (Rmult_eq_reg_r (sqrt (- c / b))); [| lra].
  rewrite Rmult_0_l.
  replace ((sqrt (- c / b) * b + c / sqrt (- c / b)) / 2 * sqrt (- c / b))
    with (((sqrt (- c / b) * sqrt (- c / b)) * b + c) / 2)
    by (field; lra).
  rewrite Hsq. field. lra.
Qed.

(* THE SAME FOR BOTH SIGNS (2026-11-19). AM-GM needs no sign: the bound m(t)^2 >= b*c holds for
   every t > 0 and all real b, c, and the minimum is attained at t = sqrt(c/b) whenever b*c > 0,
   so with b, c < 0 too. *)
Lemma gauge_cross_term_at_least_bc_any_sign (t b c : R) :
  0 < t -> b * c <= cross_sym t b c * cross_sym t b c.
Proof.
  intro Ht. unfold cross_sym.
  assert (Hcancel : (t * b) * (c / t) = b * c) by (field; lra).
  rewrite <- Hcancel. apply amgm_half.
Qed.

Lemma optimal_gauge_attains_bc_same_sign (b c : R) (Hbc : 0 < b * c) :
  cross_sym (sqrt (c / b)) b c * cross_sym (sqrt (c / b)) b c = b * c.
Proof.
  assert (Hb : b <> 0) by (intro E; rewrite E in Hbc; lra).
  assert (Hcb : 0 < c / b).
  { replace (c / b) with (b * c * (/ b * / b)) by (field; exact Hb).
    apply Rmult_lt_0_compat; [exact Hbc|].
    assert (0 < / b * / b).
    { destruct (Rlt_dec 0 b) as [Hp | Hn].
      - assert (0 < / b) by (apply Rinv_0_lt_compat; exact Hp). nra.
      - assert (b < 0) by lra. assert (/ b < 0) by (apply Rinv_lt_0_compat; lra). nra. }
    exact H. }
  assert (Hs : 0 < sqrt (c / b)) by (apply sqrt_lt_R0; exact Hcb).
  assert (Hsq : sqrt (c / b) * sqrt (c / b) = c / b) by (apply sqrt_sqrt; lra).
  unfold cross_sym.
  assert (Hbal : sqrt (c / b) * b = c / sqrt (c / b)).
  { apply (Rmult_eq_reg_r (sqrt (c / b))); [| lra].
    replace (sqrt (c / b) * b * sqrt (c / b)) with ((sqrt (c / b) * sqrt (c / b)) * b) by ring.
    rewrite Hsq. field. split; lra. }
  rewrite <- Hbal.
  replace ((sqrt (c / b) * b + sqrt (c / b) * b) / 2) with (sqrt (c / b) * b) by field.
  replace (sqrt (c / b) * b * (sqrt (c / b) * b)) with ((sqrt (c / b) * sqrt (c / b)) * (b * b)) by ring.
  rewrite Hsq. field. exact Hb.
Qed.

Theorem bendixson_is_exact_at_optimal_gauge_same_sign (a d b c : R) (Hbc : 0 < b * c) :
  (a + d) / 2
    + sqrt (((a - d) / 2) * ((a - d) / 2)
            + cross_sym (sqrt (c / b)) b c * cross_sym (sqrt (c / b)) b c)
  = (a + d) / 2 + sqrt (((a - d) / 2) * ((a - d) / 2) + b * c).
Proof. rewrite (optimal_gauge_attains_bc_same_sign b c Hbc). reflexivity. Qed.

(* the case the earlier lemmas left out: both entries negative *)
Corollary bendixson_exact_with_both_negative (a d b c : R) (Hb : b < 0) (Hc : c < 0) :
  (a + d) / 2
    + sqrt (((a - d) / 2) * ((a - d) / 2)
            + cross_sym (sqrt (c / b)) b c * cross_sym (sqrt (c / b)) b c)
  = (a + d) / 2 + sqrt (((a - d) / 2) * ((a - d) / 2) + b * c).
Proof. apply bendixson_is_exact_at_optimal_gauge_same_sign. nra. Qed.
