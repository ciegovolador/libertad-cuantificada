(* ====================================================================== *)
(* La esperanza de cubo de una funcion ARBITRARIA, y su linealidad.        *)
(*                                                                        *)
(* Por que existe.  La revision independiente del 2026-09-25 observo que   *)
(* tres entradas del ledger acreditaban a un archivo un paso que el        *)
(* archivo hacia POR DEFINICION: `rule_cov` (Observacion 16) estaba        *)
(* definida como la suma termino a termino de covarianzas por caracter, y  *)
(* `fwbexp_list` (Proposicion 21(iii)) como la suma termino a termino de    *)
(* la expansion -- ninguna de las dos atada a la suma sobre el cubo.  La   *)
(* bilinealidad se cerro el mismo dia; lo que quedaba era el otro eslabon: *)
(* que la esperanza de cubo de la regla ENTERA, evaluada punto a punto,    *)
(* coincida con la combinacion lineal de las esperanzas por caracter.      *)
(*                                                                        *)
(* Ese eslabon no se podia enunciar contra `fwE`, que esta definida POR    *)
(* CARACTER (`u : list bool`).  Hacia falta primero una esperanza para     *)
(* funcion arbitraria sobre el cubo.  Eso es este archivo, y con el el     *)
(* paso queda demostrado contra el objeto real:                            *)
(*                                                                        *)
(*   fwprodl_gs_factor   el peso y el caracter se separan PUNTO A PUNTO    *)
(*   fwEf                la esperanza de cubo de una f arbitraria          *)
(*   fwEf_linear         es lineal (sin condicion de no nulidad: /D es un  *)
(*                       factor, no una division que haya que justificar)  *)
(*   fwE_is_fwEf         la E por caracter ES la E general en chi_u        *)
(*   fwEf_of_expansion   E[phi] = suma c_U E[chi_U], la regla entera       *)
(*                                                                        *)
(* Alcance: es la LINEALIDAD de la esperanza y su puente con la version    *)
(* por caracter.  No re-demuestra la identidad del operador de ruido       *)
(* (eso es prop21i_general_n) ni la forma cerrada de la Observacion 16.    *)
(* ====================================================================== *)

Require Import Reals Lra Lia.
Require Import Coq.Lists.List.
Import ListNotations.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.FourierWalshAtomosCoordenada.
Require Import Libertad.FourierWalshGeneralN.
Require Import Libertad.CharacterCovarianceUnderAttention.

Local Open Scope R_scope.

(* --- Paso 1: el peso y el caracter se separan PUNTO A PUNTO. --------- *)
(* fwgs pone exp(t*al*x) * (x si l en u, 1 si no) en cada coordenada;    *)
(* el peso es el mismo producto con u vacio, y lo que sobra es chi_u(x). *)

Lemma fwprodl_gs_factor (t : R) : forall (a : list R) (u : list bool) (x : list R),
  length u = length a -> length x = length a ->
  fwprodl (fwgs t a u) x
  = fwprodl (fwgs t a (fwallfalse (length a))) x * fwchi x u.
Proof.
  induction a as [| al a' IH]; intros u x Hu Hx.
  - destruct u as [| ul u']; [| simpl in Hu; lia].
    destruct x as [| xl x']; [| simpl in Hx; lia].
    simpl. ring.
  - destruct u as [| ul u']; [simpl in Hu; lia |].
    destruct x as [| xl x']; [simpl in Hx; lia |].
    simpl in Hu, Hx.
    simpl.
    rewrite (IH u' x') by lia.
    destruct ul; ring.
Qed.

(* --- Paso 2: plomeria de longitudes y de sumas. ---------------------- *)

Lemma fwgs_len (t : R) : forall (a : list R) (u : list bool),
  length u = length a -> length (fwgs t a u) = length a.
Proof.
  induction a as [| al a' IH]; intros u Hu.
  - reflexivity.
  - destruct u as [| ul u']; [simpl in Hu; lia |].
    simpl in Hu. simpl. f_equal. apply IH. lia.
Qed.

Lemma fwcube_len : forall (n : nat) (x : list R), In x (fwcube n) -> length x = n.
Proof.
  induction n as [| m IH]; intros x Hin.
  - simpl in Hin. destruct Hin as [He | []]. subst. reflexivity.
  - simpl in Hin. apply in_flat_map in Hin as [s [Hs Hx]].
    simpl in Hx. destruct Hx as [He | [He | []]]; subst; simpl; f_equal; apply IH; exact Hs.
Qed.

(* --- Paso 3: la esperanza de cubo de una funcion ARBITRARIA. ---------- *)

Definition fwweightl (t : R) (a : list R) : list (R -> R) :=
  fwgs t a (fwallfalse (length a)).

Definition fwEf (t : R) (a : list R) (f : list R -> R) : R :=
  fwRsum (map (fun x => fwprodl (fwweightl t a) x * f x) (fwcube (length a)))
  / fwcubesum (fwweightl t a).

(* Nota de higiene (2026-09-26): aca vivian `fwRsum_map_plus` y
   `fwRsum_map_scal`, andamio escrito pensando en armar `fwRsum_map_lin` a
   partir de ellos.  `fwRsum_map_lin` termino probandose por induccion directa
   (una linea), asi que los dos quedaron con CERO usos -- YAGNI -- y
   `fwRsum_map_scal` ademas duplicaba `fwRsum_scal` de FourierWalshGeneralN.v,
   que se compone con `map_map`: DRY.  Borrados.  Menos nombres de nivel
   superior es una ganancia real en este proyecto, que ya arrastra un registro
   de 82 identificadores definidos en mas de un modulo. *)

Lemma fwRsum_map_lin (A : Type) (c : R) (w f g : A -> R) (l : list A) :
  fwRsum (map (fun x => w x * (c * f x + g x)) l)
  = c * fwRsum (map (fun x => w x * f x) l)
    + fwRsum (map (fun x => w x * g x) l).
Proof.
  induction l as [| x xs IH]; unfold fwRsum in *; simpl; [ring | rewrite IH; ring].
Qed.

(* Linealidad. No pide denominador no nulo: /D es un factor, no una division
   que haya que justificar. *)
Theorem fwEf_linear (t : R) (a : list R) (c : R) (f g : list R -> R) :
  fwEf t a (fun x => c * f x + g x) = c * fwEf t a f + fwEf t a g.
Proof.
  unfold fwEf, Rdiv. rewrite fwRsum_map_lin. ring.
Qed.

(* --- Paso 4: el puente. La E por caracter ES la E general en chi_u. --- *)

Theorem fwE_is_fwEf (t : R) (a : list R) (u : list bool) :
  length u = length a ->
  fwE t a u = fwEf t a (fun x => fwchi x u).
Proof.
  intros Hu. unfold fwE, fwEf, fwweightl, fwcubesum.
  rewrite (fwgs_len t a u Hu).
  f_equal. f_equal.
  apply map_ext_in. intros x Hx.
  apply fwprodl_gs_factor.
  - exact Hu.
  - apply (fwcube_len (length a) x Hx).
Qed.

(* --- Paso 5: la regla ENTERA, evaluada punto a punto. ----------------- *)

Fixpoint fwphi_at (terms : list (R * list bool)) (x : list R) : R :=
  match terms with
  | [] => 0
  | q :: qs => fst q * fwchi x (snd q) + fwphi_at qs x
  end.

Lemma fwRsum_map_zero (A : Type) (l : list A) :
  fwRsum (map (fun _ : A => 0) l) = 0.
Proof.
  induction l as [| x xs IH]; unfold fwRsum in *; simpl; [reflexivity | rewrite IH; ring].
Qed.

Lemma fwEf_ext (t : R) (a : list R) (f g : list R -> R) :
  (forall x, f x = g x) -> fwEf t a f = fwEf t a g.
Proof.
  intros H. unfold fwEf. f_equal. f_equal.
  apply map_ext. intro x. rewrite H. reflexivity.
Qed.

Lemma fwEf_zero (t : R) (a : list R) : fwEf t a (fun _ => 0) = 0.
Proof.
  unfold fwEf.
  replace (map (fun x => fwprodl (fwweightl t a) x * 0) (fwcube (length a)))
     with (map (fun _ : list R => 0) (fwcube (length a)))
     by (apply map_ext; intro x; ring).
  rewrite fwRsum_map_zero. unfold Rdiv. ring.
Qed.

(* LO QUE FALTABA: la esperanza de cubo de la regla entera ES la
   combinacion lineal de las esperanzas por caracter.  Con esto, el paso
   que Observacion16ClosedForm.v y prop21iii tomaban por definicion queda
   demostrado contra el objeto real. *)
Theorem fwEf_of_expansion (t : R) : forall (a : list R) (terms : list (R * list bool)),
  Forall (fun q => length (snd q) = length a) terms ->
  fwEf t a (fwphi_at terms)
  = fwRsum (map (fun q => fst q * fwE t a (snd q)) terms).
Proof.
  intros a terms; induction terms as [| q qs IH]; intros Hlen.
  - rewrite (fwEf_ext t a (fwphi_at []) (fun _ => 0)) by (intro x; reflexivity).
    rewrite fwEf_zero. reflexivity.
  - pose proof (Forall_inv Hlen) as Hq.
    pose proof (Forall_inv_tail Hlen) as Hqs.
    rewrite (fwEf_ext t a (fwphi_at (q :: qs))
              (fun x => fst q * (fun y => fwchi y (snd q)) x + fwphi_at qs x))
      by (intro x; reflexivity).
    rewrite fwEf_linear.
    rewrite <- (fwE_is_fwEf t a (snd q) Hq).
    rewrite (IH Hqs).
    unfold fwRsum. simpl. reflexivity.
Qed.
