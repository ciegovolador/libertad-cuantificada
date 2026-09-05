(**********************************************************************)
(* EL PUNTO DE VOLTEO ROMPE EL DESTINO POSICIONAL                      *)
(*                                                                    *)
(* PositionalFreedomZeroSum.v probo que la libertad POSICIONAL es de   *)
(* suma cero, apoyandose en que el factor de contencion es 1/w_j y en  *)
(* que la atencion se conserva (sum w = 1). Pero ese 1/w_j salio del   *)
(* canal de valor LINEAL. Schelling (J. Math. Sociol. 1(2):143-186,    *)
(* 1971) dice que fuera del regimen lineal los micro-motivos chicos    *)
(* dan macro-comportamiento total. Habia que probarlo aca, y cambia    *)
(* la conclusion.                                                     *)
(*                                                                    *)
(* Con la conducta en forma de INCREMENTOS (secantes, sin derivadas),  *)
(* dg_i := g(e_i + d) - g(e_i) la sensibilidad LOCAL de la region i:   *)
(*                                                                    *)
(*    factor de contencion = (sum_i w_i * dg_i) / (w_j * dg_j)         *)
(*                                                                    *)
(* `uniform_sensitivity_gives_inverse_weight`: si TODAS las            *)
(* sensibilidades son iguales, eso es exactamente 1/w_j — se recupera  *)
(* el resultado lineal. Pero `tipping_breaks_positional_destiny` da un *)
(* testigo explicito: region con peso CHICO (1/10) y sensibilidad      *)
(* ENORME (100) frente a otra con peso 9/10 y sensibilidad 1. El       *)
(* factor se desploma de 10 a 1.09. El PESO no cambio; cambio la       *)
(* SENSIBILIDAD.                                                      *)
(*                                                                    *)
(* LA FACTORIZACION, que es la forma correcta de decir todo esto:      *)
(*                                                                    *)
(*    contencion = (termino POSICIONAL)  x  (termino de SENSIBILIDAD)  *)
(*                  atencion, CONSERVADA     NO conservada             *)
(*                                                                    *)
(* `sensitivity_is_not_conserved`: una sensibilidad uniforme c da suma *)
(* (n+1)*c, sin cota. O sea que TODOS pueden volverse mas sensibles a  *)
(* la vez, cosa que con la atencion es imposible.                      *)
(*                                                                    *)
(* CORRECCION DEL ALCANCE DE PositionalFreedomZeroSum.v: aquel         *)
(* resultado sigue siendo cierto, pero vale para la COMPONENTE DE      *)
(* ATENCION, no para la contencion entera. No hay que citarlo como     *)
(* "la libertad posicional es de suma cero" a secas.                   *)
(*                                                                    *)
(* Y LA LECTURA NORMATIVA MEJORA, que no es poca cosa: no se le puede  *)
(* dar mas atencion a todos, pero SI se puede hacer a todos mas        *)
(* sensibles. La posicion es de suma cero; la sensibilidad no.         *)
(*                                                                    *)
(* ALCANCE: secantes, sin derivadas ni supuestos de suavidad; la       *)
(* forma sum_i w_i g(e_i) es separable (la misma eleccion que          *)
(* SeparabilityFromCubeKeys.v deriva para transporte lineal — con g no *)
(* lineal esa derivacion NO aplica y la separabilidad vuelve a ser     *)
(* declarada).                                                        *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Libertad.AttentionWeightedContainment.
Require Import Reals Lra.
Require Import Libertad.PositionalFreedomZeroSum.
Open Scope R_scope.

Lemma sum_scal_r (w : nat -> R) (c : R) (n : nat) :
  sum_f_R0 (fun i => w i * c) n = sum_f_R0 w n * c.
Proof. induction n as [|k IH]; simpl; [ring | rewrite IH; ring]. Qed.

(* CONDUCTA NO LINEAL, en forma de INCREMENTOS (secantes, sin derivadas).
   dg i := g(e_i + d) - g(e_i) es la sensibilidad LOCAL de la region i.
   La ganancia coherente pesa todas; la local pesa solo la de j.     *)
Definition coh_gain (w dg : nat -> R) (n : nat) : R :=
  sum_f_R0 (fun i => w i * dg i) n.

Definition loc_gain (w dg : nat -> R) (j : nat) : R := w j * dg j.

(* --- CASO UNIFORME: se recupera exactamente 1/w_j --- *)
Theorem uniform_sensitivity_gives_inverse_weight
  (w : nat -> R) (c : R) (n j : nat)
  (Hnorm : sum_f_R0 w n = 1) (Hc : c <> 0) (Hwj : w j <> 0) :
  coh_gain w (fun _ => c) n / loc_gain w (fun _ => c) j = / w j.
Proof.
  unfold coh_gain, loc_gain.
  rewrite (sum_scal_r w c n), Hnorm.
  field. split; assumption.
Qed.

(* --- SCHELLING: EL PUNTO DE VOLTEO ROMPE EL DESTINO POSICIONAL ---
   Region 0 con peso CHICO (1/10) pero sensibilidad ENORME (100),
   region 1 con peso grande (9/10) y sensibilidad normal (1).
   El factor de contencion de la region 0 se desploma de 10 a 1.09. *)
Theorem tipping_breaks_positional_destiny :
  coh_gain (fun i => if Nat.eqb i 0 then 1/10 else 9/10)
           (fun i => if Nat.eqb i 0 then 100 else 1) 1
  / loc_gain (fun i => if Nat.eqb i 0 then 1/10 else 9/10)
             (fun i => if Nat.eqb i 0 then 100 else 1) 0
  < / (1/10).
Proof.
  unfold coh_gain, loc_gain. simpl. lra.
Qed.

(* Y el peso NO cambio: sigue siendo 1/10. Lo que cambio es la
   SENSIBILIDAD, que NO es un recurso conservado.                   *)
Theorem sensitivity_is_not_conserved (c : R) (n : nat) :
  sum_f_R0 (fun _ : nat => c) n = INR (S n) * c.
Proof. apply sum_const. Qed.
