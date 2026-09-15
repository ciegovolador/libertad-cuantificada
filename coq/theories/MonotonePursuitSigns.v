(**********************************************************************)
(* EL EJE DE SIGNO ES DE ORDEN, NO METRICO                             *)
(*                                                                    *)
(* PursuitMarginBridge.v dejo estrechado pero vivo un ∅: que la curva  *)
(* de reaccion —y las velocidades del par— fueran AFINES era una       *)
(* eleccion de modelo. Este archivo muestra que la afinidad NO HACE    *)
(* NINGUNA FALTA para lo que importa.                                 *)
(*                                                                    *)
(* Con f y g cualesquiera, estrictamente crecientes, y                 *)
(*     velP(p,e) = f(e - p),   velE(p,e) = g(e - p),                   *)
(* la respuesta cruzada del perseguidor CRECE y la del que huye        *)
(* DECRECE — porque p entra RESTANDO en el hueco. El signo se da       *)
(* vuelta por la GEOMETRIA del hueco, no por la forma de la respuesta. *)
(*                                                                    *)
(* `secant_product_negative` es el criterio de signo entero, en forma  *)
(* de SECANTES: el producto de las dos respuestas cruzadas es          *)
(* negativo. Es "b*c < 0" para un par de persecucion-huida ARBITRARIO, *)
(* sin derivadas, sin linealidad, sin constantes.                      *)
(*                                                                    *)
(* LO QUE ESTO DICE DE LA TEORIA, y es el punto:                       *)
(* los dos ejes de asimetria de NUCLEO.md §15 (4quater) no solo son    *)
(* independientes y antagonicos — son de TIPO MATEMATICO DISTINTO.     *)
(*                                                                    *)
(*   eje de SIGNO      -> de ORDEN. Solo pide monotonia. Sin metrica,  *)
(*                        sin derivadas, sin linealidad.               *)
(*   eje de MAGNITUD   -> METRICO. Constantes de Lipschitz, razones,   *)
(*                        el descuento 1/R.                            *)
(*                                                                    *)
(* Ahi esta la razon de fondo de que ninguno implique al otro: viven   *)
(* en estructuras distintas. Un hecho de orden no puede producir un    *)
(* hecho de magnitud, ni al reves.                                     *)
(*                                                                    *)
(* ALCANCE: el criterio de rotacion por discriminante sigue siendo     *)
(* sobre un Jacobiano (derivadas); lo que se prueba aca es la version  *)
(* de SECANTES del signo, que es la que no necesita nada. Pasar de     *)
(* secantes a entradas del Jacobiano pide diferenciabilidad, y ahi la  *)
(* monotonia estricta da b >= 0 >= c, no necesariamente estricto.      *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.PursuitMarginBridge.
Open Scope R_scope.

Section PersecucionMonotona.

(* NADA de afinidad: solo que cada jugador responde MONOTONAMENTE al
   hueco. El perseguidor acelera cuando el hueco crece; el que huye,
   tambien.                                                          *)
Variables f g : R -> R.
Hypothesis Hf : forall x y : R, x < y -> f x < f y.
Hypothesis Hg : forall x y : R, x < y -> g x < g y.

Definition velPgen (p e : R) : R := f (e - p).
Definition velEgen (p e : R) : R := g (e - p).

(* Respuesta CRUZADA del perseguidor a la posicion del otro: CRECE. *)
Theorem pursuer_cross_increasing (p e e' : R) (H : e < e') :
  velPgen p e < velPgen p e'.
Proof. unfold velPgen. apply Hf. lra. Qed.

(* Respuesta CRUZADA del que huye a la posicion del perseguidor:
   DECRECE — porque p entra RESTANDO en el hueco. El signo se da
   vuelta por la geometria, no por ninguna eleccion de forma.        *)
Theorem fleer_cross_decreasing (p p' e : R) (H : p < p') :
  velEgen p' e < velEgen p e.
Proof. unfold velEgen. apply Hg. lra. Qed.

(* EL CRITERIO DE SIGNO, EN FORMA DE SECANTES: el producto de las dos
   respuestas cruzadas es NEGATIVO, sin derivadas y sin afinidad.
   Es exactamente "b*c < 0" para un par de persecucion-huida
   arbitrario, con tal de que ambos sean monotonos.                  *)
Theorem secant_product_negative (p p' e e' : R) (Hp : p < p') (He : e < e') :
  (velPgen p e' - velPgen p e) * (velEgen p' e - velEgen p e) < 0.
Proof.
  assert (H1 : 0 < velPgen p e' - velPgen p e).
  { assert (velPgen p e < velPgen p e') by (apply pursuer_cross_increasing; exact He).
    lra. }
  assert (H2 : velEgen p' e - velEgen p e < 0).
  { assert (velEgen p' e < velEgen p e) by (apply fleer_cross_decreasing; exact Hp).
    lra. }
  nra.
Qed.

End PersecucionMonotona.

(* La instancia afin es un caso: v -> k*v es estrictamente creciente
   cuando k > 0.                                                     *)
Theorem affine_is_monotone (k : R) (Hk : 0 < k) :
  forall x y : R, x < y -> k * x < k * y.
Proof. intros x y H. nra. Qed.
