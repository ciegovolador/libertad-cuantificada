(* ====================================================================== *)
(* La media no puede tener signo opuesto a TODOS los valores.              *)
(*                                                                        *)
(* Contra el objeto real: la esperanza de cubo `fwEf` de                   *)
(* CubeExpectationIsLinear.v, con los pesos de atencion, no una media      *)
(* abstracta.  La media uniforme es la instancia t = 0 (todos los exp      *)
(* valen 1), asi que el enunciado la cubre.                                *)
(*                                                                        *)
(*   fwweight_pos      el peso de cubo es ESTRICTAMENTE positivo           *)
(*   fwcube_nonempty   el cubo nunca es vacio (para el denominador)        *)
(*   fwEf_positive_has_a_positive_point   media > 0 => algun punto > 0     *)
(*   fwEf_negative_has_a_negative_point   la mitad dual, por linealidad    *)
(*   mean_cannot_oppose_every_value       la forma contrapositiva          *)
(*                                                                        *)
(* ALCANCE, Y LO QUE ESTO **NO** ES.  El paper glosa el paso combinatorio  *)
(* que le falta a la Proposicion 21(iii) como «la media no puede tener     *)
(* signo opuesto a todos los valores», que es literalmente lo de aca.      *)
(* Pero los CUANTIFICADORES no coinciden, y conviene decirlo antes de que  *)
(* alguien lea esto como el cierre de esa fila:                            *)
(*                                                                        *)
(*   - aca la media es sobre los PUNTOS DEL CUBO j, con `a` fijo;          *)
(*   - el enunciado de 21(iii) que falta es sobre los VECINDARIOS istar:      *)
(*     que existe un istar donde el redondeo falla, o sea con                 *)
(*     sign(b(istar)) <> phi(istar).                                             *)
(*                                                                        *)
(* Identificar los dos indexados es un paso que esta formalizacion NO da.  *)
(* Dicho de otro modo: esto demuestra el hecho NO trivial de la familia    *)
(* (que una media ponderada no puede oponerse a todo su soporte), mientras *)
(* que el paso que 21(iii) necesita es casi inmediato una vez enunciado    *)
(* (phi no unanime => existe un punto del signo minoritario) pero vive en  *)
(* el otro indice.  La fila de la Proposicion 21 sigue ◐ por eso, y no     *)
(* porque falte este lema.                                                 *)
(*                                                                        *)
(* Usa Classical_Prop.classic, que ya esta en la base de axiomas de        *)
(* Coq.Reals de este proyecto: no agrega supuestos nuevos.                 *)
(* ====================================================================== *)

Require Import Reals Lra Lia.
Require Import Coq.Lists.List.
Import ListNotations.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.FourierWalshAtomosCoordenada.
Require Import Libertad.FourierWalshGeneralN.
Require Import Libertad.CharacterCovarianceUnderAttention.
Require Import Libertad.CubeExpectationIsLinear.

Local Open Scope R_scope.

(* El peso de cubo es ESTRICTAMENTE positivo: es un producto de exp. *)
Lemma fwweight_pos (t : R) : forall (a : list R) (x : list R),
  length x = length a -> 0 < fwprodl (fwweightl t a) x.
Proof.
  unfold fwweightl.
  induction a as [| al a' IH]; intros x Hx.
  - destruct x as [| xl x']; [simpl; lra | simpl in Hx; lia].
  - destruct x as [| xl x']; [simpl in Hx; lia |].
    simpl in Hx. simpl.
    assert (Hr : 0 < fwprodl (fwgs t a' (fwallfalse (length a'))) x')
      by (apply IH; lia).
    assert (He : 0 < exp (t * al * xl)) by apply exp_pos.
    rewrite Rmult_1_r. apply Rmult_lt_0_compat; assumption.
Qed.

(* El cubo nunca es vacio. *)
Lemma fwcube_nonempty (n : nat) : fwcube n <> [].
Proof.
  induction n as [| m IH]; simpl; [discriminate |].
  destruct (fwcube m) as [| s ss] eqn:E; [contradiction | simpl; discriminate].
Qed.

(* Una suma de terminos no positivos es no positiva. *)
Lemma fwRsum_map_nonpos (A : Type) (h : A -> R) (l : list A) :
  (forall x, In x l -> h x <= 0) -> fwRsum (map h l) <= 0.
Proof.
  induction l as [| x xs IH]; intros H; unfold fwRsum in *; simpl; [lra |].
  assert (Hx : h x <= 0) by (apply H; left; reflexivity).
  assert (Hs : fold_right Rplus 0 (map h xs) <= 0)
    by (apply IH; intros y Hy; apply H; right; exact Hy).
  lra.
Qed.

(* Y una suma de terminos estrictamente positivos, sobre lista no vacia,
   es estrictamente positiva -- para el denominador. *)
Lemma fwRsum_map_pos (A : Type) (h : A -> R) (l : list A) :
  l <> [] -> (forall x, In x l -> 0 < h x) -> 0 < fwRsum (map h l).
Proof.
  induction l as [| x xs IH]; intros Hne H; [contradiction |].
  unfold fwRsum in *; simpl.
  assert (Hx : 0 < h x) by (apply H; left; reflexivity).
  destruct xs as [| y ys].
  - simpl. lra.
  - assert (Hs : 0 < fold_right Rplus 0 (map h (y :: ys))).
    { apply IH; [discriminate | intros z Hz; apply H; right; exact Hz]. }
    lra.
Qed.

(* EL PASO COMBINATORIO.  Si la media es positiva, algun punto del cubo
   tiene valor positivo: la media no puede oponerse a todos los valores. *)
Theorem fwEf_positive_has_a_positive_point (t : R) (a : list R) (f : list R -> R) :
  0 < fwEf t a f ->
  exists x, In x (fwcube (length a)) /\ 0 < f x.
Proof.
  intros Hpos.
  destruct (Classical_Prop.classic
              (exists x, In x (fwcube (length a)) /\ 0 < f x)) as [Hex | Hno];
    [exact Hex |].
  (* si no hay ninguno, todos los terminos del numerador son <= 0 *)
  assert (Hall : forall x, In x (fwcube (length a)) ->
                 fwprodl (fwweightl t a) x * f x <= 0).
  { intros x Hx.
    assert (Hfx : f x <= 0).
    { destruct (Rle_lt_dec (f x) 0) as [Hle | Hlt]; [exact Hle |].
      exfalso. apply Hno. exists x. split; assumption. }
    assert (Hw : 0 < fwprodl (fwweightl t a) x)
      by (apply fwweight_pos; apply (fwcube_len (length a) x Hx)).
    replace 0 with (fwprodl (fwweightl t a) x * 0) by ring.
    apply Rmult_le_compat_l; lra. }
  assert (Hnum : fwRsum (map (fun x => fwprodl (fwweightl t a) x * f x)
                              (fwcube (length a))) <= 0)
    by (apply fwRsum_map_nonpos; exact Hall).
  assert (Hden : 0 < fwcubesum (fwweightl t a)).
  { unfold fwcubesum, fwweightl.
    rewrite (fwgs_len t a (fwallfalse (length a)) (fwallfalse_len (length a))).
    apply fwRsum_map_pos; [apply fwcube_nonempty |].
    intros x Hx. apply (fwweight_pos t a x). apply (fwcube_len (length a) x Hx). }
  unfold fwEf in Hpos.
  assert (Hcontra : fwRsum (map (fun x => fwprodl (fwweightl t a) x * f x)
                                 (fwcube (length a))) / fwcubesum (fwweightl t a) <= 0).
  { unfold Rdiv.
    assert (Hinv : 0 < / fwcubesum (fwweightl t a))
      by (apply Rinv_0_lt_compat; exact Hden).
    nra. }
  lra.
Qed.

(* La otra mitad, por simetria: si la media es negativa, algun punto lo es. *)
Theorem fwEf_negative_has_a_negative_point (t : R) (a : list R) (f : list R -> R) :
  fwEf t a f < 0 ->
  exists x, In x (fwcube (length a)) /\ f x < 0.
Proof.
  intros Hneg.
  assert (Hpos : 0 < fwEf t a (fun x => - f x)).
  { rewrite (fwEf_ext t a (fun x => - f x)
               (fun x => (-1) * f x + (fun _ : list R => 0) x))
      by (intro x; ring).
    rewrite fwEf_linear, fwEf_zero. lra. }
  destruct (fwEf_positive_has_a_positive_point t a (fun x => - f x) Hpos)
    as [x [Hin Hx]].
  exists x. split; [exact Hin | lra].
Qed.

(* Enunciado en la forma en que lo pide el paper: la media no puede tener
   signo opuesto a TODOS los valores. *)
Corollary mean_cannot_oppose_every_value (t : R) (a : list R) (f : list R -> R) :
  (forall x, In x (fwcube (length a)) -> f x <= 0) -> fwEf t a f <= 0.
Proof.
  intros Hall.
  destruct (Rle_lt_dec (fwEf t a f) 0) as [Hle | Hlt]; [exact Hle |].
  exfalso.
  destruct (fwEf_positive_has_a_positive_point t a f Hlt) as [x [Hin Hx]].
  specialize (Hall x Hin). lra.
Qed.
