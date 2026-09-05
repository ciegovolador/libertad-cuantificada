(**********************************************************************)
(* LA CONTENCION ES EXPONENCIAL EN EL NUMERO DE COORDENADAS            *)
(*                                                                    *)
(* ProductMeasureBridgesWeights.v probo que el factor de contencion de *)
(* un vertice es el PRODUCTO de los factores por coordenada, y dejo    *)
(* anotado como ∅ que lo "exponencial en n" era la extrapolacion obvia *)
(* del producto y NO estaba probado. Aca se prueba, para n general.    *)
(*                                                                    *)
(*  - `cprod_le_pow`: un producto de n+1 factores acotados por c esta  *)
(*    acotado por c^(n+1);                                            *)
(*  - `containment_is_exponential_in_coordinates`: luego el factor de  *)
(*    contencion es al menos (1/c)^(n+1). General en n, abstracto en   *)
(*    la familia de marginales.                                       *)
(*                                                                    *)
(* INSTANCIA CONCRETA SOBRE CLAVES-CUBO. `cube_marginal_le_half`: con  *)
(* el campo de una coordenada no negativo, su marginal negativa es     *)
(* <= 1/2 (sale directo de marg_m = (1-tanh a)/2 y tanh a >= 0). Luego *)
(* `all_minus_vertex_containment_at_least_two_pow`: con TODOS los      *)
(* campos no negativos, el factor de contencion del vertice "todo      *)
(* menos" es al menos 2^(n+1).                                        *)
(*                                                                    *)
(* LECTURA, y es fuerte. La libertad INTRINSECA no escala con n: el    *)
(* margen 1-|1-lambda'| esta acotado por 1 pase lo que pase            *)
(* (dyn_margin_le_one, en la otra rama del arco). La contencion        *)
(* POSICIONAL, en cambio, crece como 2^n. Asi que la brecha entre las  *)
(* dos se abre EXPONENCIALMENTE con la dimension: en un entorno de     *)
(* muchas coordenadas, QUIEN SOS pesa exponencialmente menos que DONDE *)
(* ESTAS.                                                             *)
(*                                                                    *)
(* Eso conecta con la linea de topocracia: Borondo-Hidalgo hacen la    *)
(* transicion meritocracia -> topocracia con la RALITUD de la red;     *)
(* aca la fuerza la DIMENSIONALIDAD, y exponencialmente. Es la misma   *)
(* transicion por otro parametro.                                     *)
(*                                                                    *)
(* ALCANCE, dicho con cuidado: la comparacion con el margen intrinseco *)
(* es una LECTURA en prosa, no un teorema — dyn_margin vive en la rama *)
(* de AgreementCeiling y no se importa aca, justamente para no cruzar  *)
(* cadenas sin necesidad. Lo mecanizado es la cota exponencial y su    *)
(* instancia de claves-cubo. Ademas la cota es sobre el vertice "todo  *)
(* menos" con campos no negativos; otros vertices dan otras cotas.     *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)

Require Import Libertad.HopfieldResidualInstability.
Require Import Reals Lra.
Require Import Libertad.SaturationSetsSensitivity.
Require Import Libertad.ProductMeasureBridgesWeights.
Open Scope R_scope.

(* Producto sobre coordenadas. Se define aca para no depender de que
   prod_f_R0 este en este bundle.                                    *)
Fixpoint cprod (f : nat -> R) (n : nat) : R :=
  match n with
  | O => f O
  | S k => cprod f k * f (S k)
  end.

Lemma cprod_pos (f : nat -> R) (n : nat) :
  (forall i, 0 < f i) -> 0 < cprod f n.
Proof.
  intro Hf. induction n as [|k IH]; simpl.
  - apply Hf.
  - apply Rmult_lt_0_compat; [exact IH | apply Hf].
Qed.

(* El producto de n+1 factores acotados por c esta acotado por c^(n+1). *)
Lemma cprod_le_pow (f : nat -> R) (c : R) (n : nat)
  (Hc : 0 < c) (Hf : forall i, 0 < f i <= c) :
  cprod f n <= c ^ (S n).
Proof.
  induction n as [|k IH]; simpl.
  - destruct (Hf O). lra.
  - assert (Hp : 0 < cprod f k) by (apply cprod_pos; intro i; destruct (Hf i); lra).
    assert (Hck : 0 < c ^ (S k)) by (apply pow_lt; exact Hc).
    destruct (Hf (S k)) as [Hlo Hhi].
    assert (H1 : cprod f k * f (S k) <= c ^ (S k) * f (S k)) by nra.
    assert (H2 : c ^ (S k) * f (S k) <= c ^ (S k) * c) by nra.
    simpl in *. lra.
Qed.

(* ================================================================== *)
(*  LA CONTENCION ES EXPONENCIAL EN EL NUMERO DE COORDENADAS          *)
(* ================================================================== *)
Theorem containment_is_exponential_in_coordinates
  (f : nat -> R) (c : R) (n : nat)
  (Hc : 0 < c) (Hf : forall i, 0 < f i <= c) :
  / c ^ (S n) <= / cprod f n.
Proof.
  assert (Hp : 0 < cprod f n) by (apply cprod_pos; intro i; destruct (Hf i); lra).
  assert (Hck : 0 < c ^ (S n)) by (apply pow_lt; exact Hc).
  assert (Hle : cprod f n <= c ^ (S n)) by (apply cprod_le_pow; assumption).
  apply Rle_Rinv; assumption.
Qed.

(* --- INSTANCIA CONCRETA SOBRE CLAVES-CUBO ---
   Con todos los campos no negativos, cada marginal negativa es <= 1/2,
   luego el factor de contencion del vertice "todo menos" es >= 2^(n+1). *)
Theorem cube_marginal_le_half (a : R) (Ha : 0 <= a) : marg_m a <= 1 / 2.
Proof.
  rewrite marg_m_is_saturation_gap.
  destruct (Rle_lt_or_eq_dec 0 a Ha) as [Hlt | Heq].
  - assert (H : mytanh a > 0) by (apply tanh_pos; lra). lra.
  - subst. rewrite tanh_zero. lra.
Qed.

Theorem all_minus_vertex_containment_at_least_two_pow
  (a : nat -> R) (n : nat) (Ha : forall i, 0 <= a i) :
  / (1 / 2) ^ (S n) <= / cprod (fun i => marg_m (a i)) n.
Proof.
  apply containment_is_exponential_in_coordinates; [lra|].
  intro i. split.
  - rewrite marg_m_is_saturation_gap.
    assert (H : mytanh (a i) < 1) by apply mytanh_lt_one. lra.
  - apply cube_marginal_le_half; apply Ha.
Qed.
