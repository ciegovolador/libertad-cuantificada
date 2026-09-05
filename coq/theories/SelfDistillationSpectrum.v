(**********************************************************************)
(* EL ESPECTRO DE LA AUTO-DESTILACION: lambda' SI ES UN HECHO         *)
(* ESPECTRAL                                                          *)
(*                                                                    *)
(* La tabla de simbolos del paper declara, para lambda'/mu':          *)
(*   "lambda' NO es un hecho espectral (§4.1): comparte la intuicion   *)
(*    de rigidez con el lambda de la Definicion 5, ninguna identidad  *)
(*    entre ambos se prueba aqui".                                    *)
(* Este archivo prueba que si lo es, y calcula el espectro entero.    *)
(*                                                                    *)
(* LA DESCOMPOSICION EXACTA                                           *)
(*                                                                    *)
(* El bloque de auto-destilacion [[1-lam, lam],[beta, 1-beta]]        *)
(* se diagonaliza a mano, sin teoria espectral:                       *)
(*                                                                    *)
(*  - ema_difference_exact: la DIFERENCIA d = p - p' cumple           *)
(*        d_{t+1} = (1 - lam - beta) d_t,                             *)
(*    exactamente, y de ahi ema_difference_geometric da la forma      *)
(*    cerrada d_n = (1-lam-beta)^n d_0.                               *)
(*                                                                    *)
(*  - ema_invariant: la combinacion beta*p + lam*p' se CONSERVA,      *)
(*    paso a paso y a n pasos. Es el autovector IZQUIERDO de          *)
(*    autovalor 1, y es la razon de fondo de la recta de consenso     *)
(*    de ConsensusLineEMA.v.                                          *)
(*                                                                    *)
(*  - ema_char_poly_factors: el polinomio caracteristico factoriza    *)
(*        z^2 - (2-lam-beta) z + (1-lam-beta) = (z-1)(z-(1-lam-beta)) *)
(*    o sea, el espectro es EXACTAMENTE {1, 1-(lam+beta)}. Es una     *)
(*    identidad de anillo: `ring` la cierra. Toda la afirmacion       *)
(*    espectral cabe en una linea.                                    *)
(*                                                                    *)
(* POR QUE IMPORTA                                                    *)
(*                                                                    *)
(* El nucleo del proyecto es "libertad dinamica = 1 - gamma, que se   *)
(* generaliza al ESPECTRO del mapa acoplado". El segundo autovalor    *)
(* tiene literalmente esa forma, con (lam + beta) en el papel de      *)
(* gamma. En el eje de auto-destilacion, el margen de libertad        *)
(* dinamica es 1 - (lambda' + beta), y en la direccion de consenso    *)
(* es CERO: un jugador perfectamente alineado con su propio teacher   *)
(* no tiene margen.                                                   *)
(*                                                                    *)
(* Y da la tricotomia del eje, que replica la del Corolario 1:        *)
(*   0 < lam+beta < 2  -> contrae hacia el consenso                   *)
(*   lam+beta = 2      -> autovalor -1: periodo 2, neutro (filo)      *)
(*   lam+beta > 2      -> escape: los dos se separan                  *)
(* §2.2 barre lambda' hasta 2.0 declarando que es "para cruzar la     *)
(* frontera |lambda|=1"; esta tricotomia dice CUAL frontera es.       *)
(*                                                                    *)
(* ALCANCE HONESTO                                                    *)
(*                                                                    *)
(* - Es el bloque LIBRE de auto-destilacion: sin termino de conducta  *)
(*   y sin acoplamiento al otro jugador. Con conducta, la recta de    *)
(*   consenso se recorta a los ceros de b (ConsensusLineEMA.v) y el   *)
(*   espectro de arriba deja de ser el del mapa completo.             *)
(* - beta es el parametro de la EMA estandar, declarado aqui: §2.2    *)
(*   nombra el teacher pero no escribe su actualizacion.              *)
(* - Escalar, un grado de libertad por jugador.                       *)
(* - NO se prueba identidad alguna entre lambda' y el lambda de la    *)
(*   Definicion 5 (el autovalor del Jacobiano de §4). Lo que se       *)
(*   prueba es que lambda' DETERMINA un espectro propio; que ese      *)
(*   espectro y el de §4 coincidan es otra afirmacion, y sigue sin    *)
(*   probarse.                                                        *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)
Require Import Reals Lra.
Require Import Libertad.ConsensusLineEMA.
Open Scope R_scope.

Section EspectroAutodestilacion.
Variables lam beta : R.

Definition stepE (x : R * R) : R * R :=
  (emaP lam (fst x) (snd x), emaQ beta (fst x) (snd x)).

Fixpoint iterE (n : nat) (x : R * R) : R * R :=
  match n with O => x | S k => stepE (iterE k x) end.

(* --- (1) LA DIFERENCIA: contrae EXACTAMENTE por 1 - (lam + beta) --- *)
Theorem ema_difference_exact (x : R * R) :
  fst (stepE x) - snd (stepE x) = (1 - lam - beta) * (fst x - snd x).
Proof. unfold stepE, emaP, emaQ. simpl. ring. Qed.

Theorem ema_difference_geometric (n : nat) (x : R * R) :
  fst (iterE n x) - snd (iterE n x)
  = (1 - lam - beta) ^ n * (fst x - snd x).
Proof.
  induction n as [|k IH].
  - simpl. ring.
  - replace (iterE (S k) x) with (stepE (iterE k x)) by reflexivity.
    rewrite ema_difference_exact, IH. simpl. ring.
Qed.

(* --- (2) EL CONSENSO: beta*p + lam*p' se CONSERVA --- *)
Theorem ema_invariant_step (x : R * R) :
  beta * fst (stepE x) + lam * snd (stepE x)
  = beta * fst x + lam * snd x.
Proof. unfold stepE, emaP, emaQ. simpl. ring. Qed.

Theorem ema_invariant (n : nat) (x : R * R) :
  beta * fst (iterE n x) + lam * snd (iterE n x)
  = beta * fst x + lam * snd x.
Proof.
  induction n as [|k IH].
  - simpl. ring.
  - replace (iterE (S k) x) with (stepE (iterE k x)) by reflexivity.
    rewrite ema_invariant_step. exact IH.
Qed.

(* --- (3) EL ESPECTRO: los autovalores son EXACTAMENTE 1 y 1-(lam+beta) --- *)
(* El polinomio caracteristico de [[1-lam, lam],[beta, 1-beta]] factoriza. *)
Theorem ema_char_poly_factors (z : R) :
  z * z - (2 - lam - beta) * z + (1 - lam - beta)
  = (z - 1) * (z - (1 - lam - beta)).
Proof. ring. Qed.

(* --- (4) EL VALOR DE CONSENSO, forzado por el invariante --- *)
Theorem ema_consensus_value (p p' : R) (Hs : beta + lam <> 0) :
  let c := (beta * p + lam * p') / (beta + lam) in
  beta * c + lam * c = beta * p + lam * p'.
Proof. intro c. unfold c. field. exact Hs. Qed.

End EspectroAutodestilacion.

(* --- (5) TRICOTOMIA del eje de auto-destilacion ---
   |1 - (lam+beta)| < 1  <->  0 < lam+beta < 2.                     *)
Theorem ema_contraction_iff (lam beta : R) :
  Rabs (1 - lam - beta) < 1 <-> 0 < lam + beta < 2.
Proof.
  split.
  - intro H. apply Rabs_def2 in H. lra.
  - intro H. apply Rabs_def1; lra.
Qed.

Theorem ema_edge_period_two (lam beta : R) (H : lam + beta = 2) :
  1 - lam - beta = -1.
Proof. lra. Qed.

Theorem ema_escape (lam beta : R) (H : 2 < lam + beta) :
  1 < Rabs (1 - lam - beta).
Proof.
  rewrite Rabs_left by lra. lra.
Qed.
