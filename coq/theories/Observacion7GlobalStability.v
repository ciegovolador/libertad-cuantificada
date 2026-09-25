(**********************************************************************)
(* OBSERVACION 7: LA CLAUSULA GLOBAL QUE FALTABA                      *)
(*                                                                    *)
(* EL HUECO, encontrado por la revision independiente del 2026-09-05. *)
(* El paper define la estabilidad rapida como estabilidad GLOBAL de la capa rapida     *)
(* ("x_star(theta) unico, globalmente asintoticamente estable"), pero el  *)
(* enunciado de la Observacion 7 la glosa como "existencia y          *)
(* estabilidad LOCAL del punto fijo" y sobre esa glosa monta un       *)
(* "si y solo si". El propio paper se contradice dos veces: la fila   *)
(* de la estabilidad rapida dice que la Observacion 7 es "no una resolucion completa   *)
(* de existencia/unicidad/estabilidad global", y la Observacion 9     *)
(* lleva el matiz correcto. TODOS.md registra el arreglo como hecho;  *)
(* git muestra que la frase entro una vez y nunca se toco.            *)
(*                                                                    *)
(* ESTE ARCHIVO NO PONE UN MATIZ: CIERRA EL HUECO.                    *)
(* La regla de CLAUDE.md manda intentar la causa raiz antes que el    *)
(* disclaimer, y aca la causa raiz es corta.                          *)
(*                                                                    *)
(* LA CONDUCTA. Para R=2 con claves C_pm = ±1 (Observacion 7),        *)
(*     b(p) = A + B*tanh(p/T),   A := (V+ + V-)/2,  B := (V+ - V-)/2, *)
(* y la rama de realimentacion negativa "V+ < V-" ES exactamente      *)
(* B < 0. Sobre esa rama:                                             *)
(*                                                                    *)
(*  - `b_strictly_decreasing`: b es estrictamente decreciente. Sale   *)
(*    de `mytanh_increasing` (UniformDecreaseRate.v) mas B < 0.       *)
(*  - `fixed_point_unique`: hay a lo sumo UN punto fijo -- la pieza   *)
(*    de unicidad de la estabilidad rapida, sin hipotesis extra.                       *)
(*  - `lyapunov_strict_decrease`: (p - pstar) * b(p) < 0 para todo       *)
(*    p <> pstar. O sea: la derivada de V(p) := (1/2)*(p - pstar)^2 a lo     *)
(*    largo de p' = b(p) es ESTRICTAMENTE NEGATIVA en todo el         *)
(*    espacio, no en un entorno. Eso es estabilidad asintotica        *)
(*    GLOBAL de la EDO, que es la forma en que la estabilidad rapida se enuncia (el    *)
(*    segundo aviso del paper: "la estabilidad rapida se enuncia para la EDO porque    *)
(*    es lo que consume el teorema importado").                       *)
(*                                                                    *)
(* Con esto la Observacion 7 puede decir "la estabilidad rapida" sin glosa que la      *)
(* recorte: sobre la rama V+ < V- se tiene existencia (ya en el       *)
(* paper), unicidad y estabilidad asintotica global.                  *)
(*                                                                    *)
(* ALCANCE HONESTO, sin suavizar:                                     *)
(*  - Es la EDO p' = b(p), no el mapa p_{t+1} = p_t + eta*b(p_t).     *)
(*    Para el mapa la atraccion global pide ademas control del        *)
(*    sobrepaso, y ahi el umbral explicito en eta que la Observacion  *)
(*    7 ya declara es lo que hace falta; no se prueba aca.            *)
(*  - Es R=2 escalar con claves fijas C_pm = ±1 y W_q = 1, la         *)
(*    instancia de la Observacion 7. No dice nada de R>=3 ni del      *)
(*    mapa acoplado de dos jugadores (K.4, cuarto aviso).             *)
(*  - La EXISTENCIA del punto fijo no se re-demuestra: se toma como   *)
(*    hipotesis `Hfix`. La condicion |V+ + V-| < |V+ - V-| que la da  *)
(*    ya esta en la Observacion 7 y pide sobreyectividad de tanh      *)
(*    sobre (-1,1), otro argumento.                                   *)
(*                                                                    *)
(* Verificacion: 0 Admitted, coqc y ./coq/check.sh codigo 0.          *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.UniformDecreaseRate.
Open Scope R_scope.

Section Observacion7Global.

Variables Vp Vm T : R.
Hypothesis HT : 0 < T.

Definition Amid : R := (Vp + Vm) / 2.
Definition Bhalf : R := (Vp - Vm) / 2.

(* La conducta de la Observacion 7, forma cerrada. *)
Definition bR2 (p : R) : R := Amid + Bhalf * mytanh (p / T).

(* LA RAMA. "V+ < V-" (direccion de realimentacion negativa) es B < 0. *)
Hypothesis Hbranch : Vp < Vm.

Lemma Bhalf_neg : Bhalf < 0.
Proof. unfold Bhalf. lra. Qed.

Lemma div_lt_div (p q : R) : p < q -> p / T < q / T.
Proof.
  intro Hpq. unfold Rdiv.
  apply Rmult_lt_compat_r; [apply Rinv_0_lt_compat; exact HT | exact Hpq].
Qed.

(* b es estrictamente DECRECIENTE en toda la recta. *)
Theorem b_strictly_decreasing (p q : R) : p < q -> bR2 q < bR2 p.
Proof.
  intro Hpq. unfold bR2.
  assert (Ht : mytanh (p / T) < mytanh (q / T))
    by (apply mytanh_increasing; apply div_lt_div; exact Hpq).
  pose proof Bhalf_neg as HB. nra.
Qed.

(* PIEZA DE UNICIDAD DE la estabilidad rapida: a lo sumo un punto fijo, sin hipotesis extra. *)
Theorem fixed_point_unique (p q : R) : bR2 p = 0 -> bR2 q = 0 -> p = q.
Proof.
  intros Hp Hq.
  destruct (Rtotal_order p q) as [H | [H | H]].
  - pose proof (b_strictly_decreasing p q H). lra.
  - exact H.
  - pose proof (b_strictly_decreasing q p H). lra.
Qed.

Section GlobalAttraction.

Variable pstar : R.
Hypothesis Hfix : bR2 pstar = 0.

(* PIEZA DE ESTABILIDAD GLOBAL DE la estabilidad rapida. La derivada de la funcion de
   Lyapunov V(p) := (1/2)*(p - pstar)^2 a lo largo de p' = b(p) es
   (p - pstar) * b(p), y es estrictamente negativa para TODO p distinto
   de pstar. No hay entorno: es toda la recta. *)
Theorem lyapunov_strict_decrease (p : R) : p <> pstar ->
  (p - pstar) * bR2 p < 0.
Proof.
  intro Hne.
  destruct (Rtotal_order p pstar) as [H | [H | H]].
  - pose proof (b_strictly_decreasing p pstar H) as Hlt.
    rewrite Hfix in Hlt. nra.
  - contradiction.
  - pose proof (b_strictly_decreasing pstar p H) as Hlt.
    rewrite Hfix in Hlt. nra.
Qed.

(* La misma cosa dicha como el paper la usa: el campo apunta SIEMPRE
   hacia el punto fijo, desde cualquier punto de partida. *)
Corollary field_points_inward_from_the_right (p : R) : pstar < p -> bR2 p < 0.
Proof.
  intro H. pose proof (b_strictly_decreasing pstar p H). rewrite Hfix in *. lra.
Qed.

Corollary field_points_inward_from_the_left (p : R) : p < pstar -> 0 < bR2 p.
Proof.
  intro H. pose proof (b_strictly_decreasing p pstar H). rewrite Hfix in *. lra.
Qed.

End GlobalAttraction.

End Observacion7Global.
