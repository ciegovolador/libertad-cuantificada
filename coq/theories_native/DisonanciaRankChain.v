(** * La cadena de rango de la disonancia: rango(A_PE) <= 1 bajo S_J = 0

    Cierra los dos eslabones que [sources/disonancia-rango-ape-demostrado.md]
    dejaba explícitamente **no mecanizados** (su §7, "Qué NO se afirma"):

    - §3: [rango(XY) <= rango(X)] y su propagación al bloque cruzado
      ([rank_JPE_le1] acá), y
    - §4: la sustitución final [A_PE = J_PE] bajo [S_J = 0]
      ([APE_eq_JPE] acá).

    Además reprueba el §2 (el paso difícil, ya en Coq WASM como
    [coq/theories/CongruenceForcesSingular.v] para 2x2 vía tres identidades
    [ring]) en una forma **general en la dimensión y sin hipótesis de simetría
    sobre Q**: [congruence_zero_forces_Q_zero].

    El resultado final, [rank_APE_le1], es la cadena completa §2-§5 en un solo
    enunciado mecanizado.

    REQUIERE el toolchain nativo Coq + mathcomp (opam switch [libertad-coq]).
    No compila bajo [coq/check.sh] (bundle jsCoq/WASM). *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop tuple.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals.

Set Implicit Arguments.
Unset Strict Implicit.
Unset Printing Implicit Defensive.

Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

(** ** Paso 1 (§2): la congruencia nula fuerza singularidad

    Versión general en [n], y sin pedir [Q] simétrica — estrictamente más fuerte
    que la instancia 2x2 de [CongruenceForcesSingular.v]. *)

Section CongruenceForcesSingular.

Variable n : nat.

Theorem congruence_zero_forces_Q_zero (D Q : 'M[R]_n) :
  D \in unitmx -> D^T *m Q *m D = 0 -> Q = 0.
Proof.
move=> Du H.
have DTu : D^T \in unitmx by rewrite unitmx_tr.
have h1 : D^T *m Q = 0.
  by rewrite -(mulmxK Du (D^T *m Q)) H mul0mx.
by rewrite -[LHS](mulKmx DTu Q) h1 mulmx0.
Qed.

(** La contrapositiva, que es la forma usada en la cadena. *)
Corollary Q_nonzero_forces_D_singular (D Q : 'M[R]_n) :
  Q != 0 -> D^T *m Q *m D = 0 -> D \notin unitmx.
Proof.
move=> Qn0 H; apply/negP => Du.
by move/eqP: Qn0; apply; apply: congruence_zero_forces_Q_zero H.
Qed.

(** Y su lectura en términos de rango. *)
Lemma not_unitmx_rank_lt (D : 'M[R]_n) : D \notin unitmx -> (\rank D < n)%nat.
Proof.
move=> Dn; rewrite ltn_neqAle rank_leq_col andbT.
by move: Dn; rewrite -row_full_unit /row_full.
Qed.

(** Equivalencia con la formulación por determinante de la fuente. *)
Lemma unitmx_detE (D : 'M[R]_n) : (D \in unitmx) = (\det D != 0).
Proof. by rewrite unitmxE unitfE. Qed.

Corollary det0_rank_lt (D : 'M[R]_n) : \det D = 0 -> (\rank D < n)%nat.
Proof.
move=> D0; apply: not_unitmx_rank_lt.
by rewrite unitmx_detE D0 eqxx.
Qed.

End CongruenceForcesSingular.

(** ** Paso 2 (§3): el rango bajo se propaga al bloque cruzado

    [rango(XY) <= rango(X)] es [mxrankM_maxl] de [mxalgebra]; lo que sigue es su
    aplicación a [J_PE = -D_P^T Q_P D_E]. *)

Section RankPropagation.

Variable n : nat.

Lemma rank_mulmx_le_l (X Y : 'M[R]_n) : (\rank (X *m Y) <= \rank X)%nat.
Proof. exact: mxrankM_maxl. Qed.

Lemma rank_mulmx_le_r (X Y : 'M[R]_n) : (\rank (X *m Y) <= \rank Y)%nat.
Proof. exact: mxrankM_maxr. Qed.

(** El enunciado que la fuente necesita: cualquier producto que empiece por
    [D^T] hereda el rango de [D]. *)
Lemma rank_congr_block (D Q E : 'M[R]_n) :
  (\rank (- (D^T *m Q *m E)) <= \rank D)%nat.
Proof.
rewrite mxrank_opp.
apply: (leq_trans (mxrankM_maxl _ _)).
by apply: (leq_trans (mxrankM_maxl _ _)); rewrite mxrank_tr.
Qed.

End RankPropagation.

(** ** La cadena completa, sobre los bloques 2x2 de la fuente *)

Section DisonanciaChain.

Variables DP DE QP JEP : 'M[R]_2.

(** Los bloques del Jacobiano, tal como en §1 de la fuente. *)
Definition JPP := - (DP^T *m QP *m DP).
Definition JPE := - (DP^T *m QP *m DE).

(** La parte antisimétrica del bloque cruzado. *)
Definition APE := (2%:R)^-1 *: (JPE - JEP^T).

(** Las hipótesis que [S_J = 0] impone (§1, §4 de la fuente). *)
Hypothesis QP_neq0 : QP != 0.
Hypothesis SJ_PP : JPP = 0.
Hypothesis SJ_cross : JEP = - JPE^T.

(** Paso 1-2: [rango(J_PE) <= 1]. *)
Theorem rank_JPE_le1 : (\rank JPE <= 1)%nat.
Proof.
have H : DP^T *m QP *m DP = 0 by apply/eqP; rewrite -oppr_eq0; apply/eqP.
have Dsing := Q_nonzero_forces_D_singular QP_neq0 H.
have r1 : (\rank DP <= 1)%nat by rewrite -ltnS; exact: not_unitmx_rank_lt.
exact: leq_trans (rank_congr_block _ _ _) r1.
Qed.

(** Paso 3 (§4): bajo [S_J = 0] completo, [A_PE] *es* [J_PE], exactamente. *)
Theorem APE_eq_JPE : APE = JPE.
Proof.
rewrite /APE SJ_cross linearN /= trmxK opprK -mulr2n -scaler_nat scalerA.
by rewrite mulVf ?scale1r // pnatr_eq0.
Qed.

(** Conclusión (§5): [rango(A_PE) <= 1], demostrado de punta a punta. *)
Theorem rank_APE_le1 : (\rank APE <= 1)%nat.
Proof. by rewrite APE_eq_JPE; exact: rank_JPE_le1. Qed.

End DisonanciaChain.
