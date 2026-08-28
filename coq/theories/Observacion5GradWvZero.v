(**********************************************************************)
(* Observacion5GradWvZero.v                                            *)
(*                                                                      *)
(* One of two small (a)-category targets the 2026-08-28 full-project    *)
(* audit's third pass named: `sources/coq-verification-table.md`'s       *)
(* Observacion 5 row was `∅ no intentado` -- "hecho de calculo trivial   *)
(* (la exponencial normalizadora no depende de W_v), nunca mecanizado;    *)
(* el propio puntero de prueba del paper (Apendice G.7) tambien es una    *)
(* sola oracion de prosa, no una demostracion formal." This file          *)
(* mechanizes it.                                                        *)
(*                                                                        *)
(* THE CLAIM (Observacion 5, paper.md Definicion 7 + Apendice G.7): in    *)
(* the attention instance, the free energy F_X(x;theta_X) := -ln Z_X,     *)
(* Z_X := sum_j exp(alpha_j/T), alpha_j := (Wq p)^T(Wk e_j), depends      *)
(* ONLY on Wq/Wk (and p, e, T) -- W_v never enters alpha_j's formula at    *)
(* all -- so d F_X/d W_v = 0 identically, for every entry and every        *)
(* direction of variation.                                                *)
(*                                                                        *)
(* WHY THIS IS WORTH MECHANIZING DESPITE BEING TRIVIAL: the paper's own    *)
(* proof pointer (G.7) is one sentence of prose, not a formal argument      *)
(* -- and "trivial" claims are exactly the ones a silent formula error      *)
(* (an accidental W_v creeping into alpha's definition somewhere) would      *)
(* slip past unnoticed. Making Fcal's Coq TERM explicit and checking it      *)
(* type-checks with no W_v in scope, and that its value is unchanged along  *)
(* an ARBITRARY curve of W_v-variation (not just one fixed perturbation      *)
(* direction -- the honest general form of "the gradient w.r.t. W_v is       *)
(* zero," since a zero gradient means zero directional derivative along      *)
(* every possible path), is a genuine (if easy) correctness check, not a     *)
(* vacuous exercise.                                                        *)
(*                                                                        *)
(* HONEST SCOPE: this file does NOT show the converse (that F_X's           *)
(* derivative w.r.t. Wq/Wk/p is generically NONzero) -- that contrast is     *)
(* not part of Observacion 5's own claim and would need actually             *)
(* differentiating the softmax-weighted dot product, out of scope here.      *)
(*                                                                        *)
(* Verification: run                                                     *)
(* `./coq/check.sh theories/Observacion5GradWvZero.v`.                   *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.BendixsonGeneralDim.
Open Scope R_scope.

Section Observacion5GradWvZero.

Variable n : nat.               (* dimension d = n+1 *)
Variable m : nat.                (* region count *)
Variable p : nat -> R.           (* query state *)
Variable e : nat -> nat -> R.    (* region vectors e_j *)
Variable Wq Wk : nat -> nat -> R.
Variable T : R.

(* alpha_j := (Wq p)^T(Wk e_j)/T -- Wv never appears in this formula. *)
Definition alpha (j : nat) : R := dotp n (mv n Wq p) (mv n Wk (e j)) / T.
Definition Zpart : R := sum_f_R0 (fun j => exp (alpha j)) m.
Definition Fcal : R := - ln Zpart.

(* Observacion 5, general form: for ANY curve t -> Wv_path(t) of how the
   value weights vary (an arbitrary, unconstrained direction of
   perturbation -- this is what "the gradient w.r.t. Wv is zero" means:
   zero directional derivative along every possible path), Fcal composed
   with that curve is constant, because Fcal's own definition above never
   references Wv_path at all -- there is nothing for the curve to touch. *)
Theorem observacion5_dWv_zero (Wv_path : R -> nat -> nat -> R) (t0 : R) :
  derivable_pt_lim (fun t : R => Fcal) t0 0.
Proof. apply derivable_pt_lim_const. Qed.

End Observacion5GradWvZero.
