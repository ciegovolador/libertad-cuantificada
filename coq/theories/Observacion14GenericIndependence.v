(**********************************************************************)
(* Observacion14GenericIndependence.v                                  *)
(*                                                                      *)
(* Second of the two small (a)-category targets the 2026-08-28 full-    *)
(* project audit's third pass named: `sources/coq-verification-table.md`*)
(* marked Observacion 14 `∅ no intentado` -- "RedQueenIndependence.v:    *)
(* 195-220 re-expone el mismo argumento en un comentario al explicar     *)
(* por que NO aplica al modelo LQ, pero nunca mecaniza la construccion   *)
(* en si." Checked: that comment (there labelled "Observacion 4", the    *)
(* pre-renumbering name for this same result) uses the independence      *)
(* claim ARGUMENTATIVELY, to explain why the LQ model of Proposicion 8    *)
(* is a special case where the two model layers happen to share          *)
(* parameters -- it never builds the actual witness construction the     *)
(* claim itself asserts. This file builds that witness.                  *)
(*                                                                        *)
(* THE CLAIM (Observacion 14, paper.md): the reaction curve u(.) of       *)
(* Definicion 3 and the read matrices Wq/Wk/Wv of Definicion 1 are FREE    *)
(* and INDEPENDENT data of the framework -- for ANY desired gamma:=u'(v)   *)
(* and ANY desired sign of <b^P,b^E>, there EXISTS a framework instance     *)
(* realizing both at once: fix u(.) for the desired gamma (no constraint    *)
(* on u from W anywhere in Sec. 2-3), and separately, with a single region   *)
(* (R=1, so b^X=V_1^X literally), pick V_1^P,V_1^E with the desired inner    *)
(* product sign.                                                          *)
(*                                                                        *)
(* THE CONSTRUCTION, general dimension n=d-1: u(x):=gamma*x has u'(v)=      *)
(* gamma for EVERY v (const_mul_deriv2-style, same pattern already          *)
(* verified in SatiatedDescentLemma.v, re-derived locally here to avoid      *)
(* pulling in that file's unrelated field machinery); the one-hot-at-0       *)
(* vectors V1P:=(s,0,...,0), V1E:=(1,0,...,0) give <V1P,V1E>=s for ANY        *)
(* target value s (which subsumes any desired SIGN, and is strictly           *)
(* stronger than the paper's own "sign" phrasing). Both halves are visibly    *)
(* independent constructions (one on R->R, the other on nat->R vectors)       *)
(* sharing no data -- exactly what "free and independent" means.              *)
(*                                                                        *)
(* Verification: run                                                     *)
(* `./coq/check.sh theories/Observacion14GenericIndependence.v`.         *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.BendixsonGeneralDim.
Open Scope R_scope.

(* one-hot-at-index-0 vector, general dimension n (state dim d = n+1) --
   kept local rather than importing BivectorLagrange.v's delta, to avoid
   pulling in unrelated machinery for one small helper. *)
Definition e0 (c : R) : nat -> R := fun i => if Nat.eq_dec i 0 then c else 0.

Theorem observacion14_independence (gamma s : R) (n : nat) :
  exists (u : R -> R) (V1P V1E : nat -> R),
    (forall v : R, derivable_pt_lim u v gamma)
    /\ dotp n V1P V1E = s.
Proof.
  exists (fun x => gamma * x), (e0 s), (e0 1).
  split.
  - intros v.
    assert (H : derivable_pt_lim (fun x => gamma * x) v (0 * v + gamma * 1)).
    { apply derivable_pt_lim_mult.
      - apply derivable_pt_lim_const.
      - apply derivable_pt_lim_id. }
    replace (0 * v + gamma * 1) with gamma in H by ring.
    exact H.
  - unfold dotp, e0.
    induction n as [| n IH]; simpl.
    + destruct (Nat.eq_dec 0 0); [ring | contradiction].
    + rewrite IH. destruct (Nat.eq_dec (S n) 0); [lia | ring].
Qed.
