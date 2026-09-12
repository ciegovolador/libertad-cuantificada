(** * The flip mode does not see the delay -- any dimension, any bipartite coupling.

    Generalizes item 1 of coq/theories/DelaySignAxis.v (two scalar players)
    to n coupled coordinates split into two sides by a sign vector s with
    s_i^2 = 1 (2026-09-11).  "Own" couplings A vanish ACROSS the sides
    (A i j = 0 when s i <> s j), "cross" couplings B vanish WITHIN a side
    (B i j = 0 when s i = s j) -- two players of dimensions n1, n2 are the
    case s = (+1,...,+1,-1,...,-1), and any bipartite multi-player game is
    covered too.  The sign matrix S = diag(s) satisfies S (A + B) S = A - B
    (conj_sum), so every scalar shift has det(c - (A + B)) = det(c - (A - B))
    (det_shift_flip_invariant).  The delayed system x_{t+1} = A x_t + B x_{t-k}
    has characteristic determinant det(l^(k+1) - l^k A - B); at the flip mode
    l = -1 it is det(-1 - A - B) for even k and (-1)^n det(-1 - A + B) for
    odd k (delayed_flip_det_even/odd) -- the same number up to a unit.  Hence
    flip_mode_delay_invariant: -1 is a root for delay k iff it is a root at
    k = 0, for any k and any dimension.

    This is the "same threshold" half of Apendice K.13's delay claim at the
    generality of the softmax game's d x d blocks, where it was only measured
    (analysis/delay_general_softmax.py: thresholds identical to 1e-5 for
    k <= 10 in 24 instances).  The "nothing crosses earlier" half remains
    scalar (DelaySignAxis.v, same-sign coupling) and measured for blocks. *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum matrix mxalgebra.
Set Implicit Arguments. Unset Strict Implicit. Unset Printing Implicit Defensive.
Import GRing.Theory Num.Theory. Local Open Scope ring_scope.
Section S.
Variable R : realFieldType. Variable n : nat.
Variable s : 'I_n -> R.
Hypothesis s_sign : forall i, s i * s i = 1.
Definition Sflip : 'M[R]_n := diag_mx (\row_i s i).
Lemma Sflip_invol : Sflip *m Sflip = 1%:M.
Proof.
rewrite /Sflip mul_diag_mx; apply/matrixP=> i j; rewrite !mxE.
by case: (i == j) => /=; rewrite ?mulr1 ?mulr0 // s_sign.
Qed.
Lemma conj_entry (M : 'M[R]_n) i j : (Sflip *m M *m Sflip) i j = s i * M i j * s j.
Proof. by rewrite /Sflip mul_mx_diag mul_diag_mx !mxE. Qed.
Lemma sign_cases i : s i = 1 \/ s i = -1.
Proof.
have := s_sign i.
move=> H. have: (s i - 1) * (s i + 1) = 0 by rewrite -subr_sqr expr1n expr2 H subrr.
by move/eqP; rewrite mulf_eq0 subr_eq0 addr_eq0 => /orP [/eqP -> | /eqP ->]; [left | right].
Qed.
Lemma same_sign_prod i j : s i = s j -> s i * s j = 1.
Proof. by move=> ->; exact: s_sign. Qed.
Lemma diff_sign_prod i j : s i <> s j -> s i * s j = -1.
Proof.
move=> Hne; case: (sign_cases i) => Hi; case: (sign_cases j) => Hj; rewrite Hi Hj in Hne *;
  by rewrite ?mulr1 ?mulrN1 ?opprK // in Hne *.
Qed.
End S.

Section Blocks.
Variable R : realFieldType. Variable n : nat.
Variable s : 'I_n -> R.
Hypothesis s_sign : forall i, s i * s i = 1.
Variables A B : 'M[R]_n.
(* own blocks: A vanishes across the partition; cross blocks: B vanishes within it *)
Hypothesis A_own : forall i j, s i <> s j -> A i j = 0.
Hypothesis B_cross : forall i j, s i = s j -> B i j = 0.

Lemma conj_A : Sflip s *m A *m Sflip s = A.
Proof.
apply/matrixP=> i j; rewrite conj_entry.
case: (eqVneq (s i) (s j)) => [Heq | /eqP Hne].
- by rewrite -mulrA [A i j * s j]mulrC mulrA (same_sign_prod s_sign Heq) mul1r.
- by rewrite (A_own Hne) mulr0 mul0r.
Qed.

Lemma conj_B : Sflip s *m B *m Sflip s = - B.
Proof.
apply/matrixP=> i j; rewrite conj_entry mxE.
case: (eqVneq (s i) (s j)) => [Heq | /eqP Hne].
- by rewrite (B_cross Heq) mulr0 mul0r oppr0.
- by rewrite -mulrA [B i j * s j]mulrC mulrA (diff_sign_prod s_sign Hne) mulN1r.
Qed.

Lemma conj_sum : Sflip s *m (A + B) *m Sflip s = A - B.
Proof. by rewrite mulmxDr mulmxDl conj_A conj_B. Qed.

Lemma det_Sflip_sq : \det (Sflip s) * \det (Sflip s) = 1.
Proof. by rewrite -det_mulmx (Sflip_invol s_sign) det1. Qed.

Theorem det_shift_flip_invariant (c : R) :
  \det (c%:M - (A + B)) = \det (c%:M - (A - B)).
Proof.
have Hc : Sflip s *m (c%:M - (A + B)) *m Sflip s = c%:M - (A - B).
  by rewrite mulmxBr mulmxBl conj_sum mul_mx_scalar -scalemxAl (Sflip_invol s_sign) scalemx1.
rewrite -Hc !det_mulmx mulrC mulrA -[\det (Sflip s) * \det (Sflip s)]/(_ * _).
by rewrite det_Sflip_sq mul1r.
Qed.
End Blocks.

Section Delay.
Variable R : realFieldType. Variable n : nat.
Variable s : 'I_n -> R.
Hypothesis s_sign : forall i, s i * s i = 1.
Variables A B : 'M[R]_n.
Hypothesis A_own : forall i j, s i <> s j -> A i j = 0.
Hypothesis B_cross : forall i j, s i = s j -> B i j = 0.

(* the delayed characteristic determinant at the flip mode lambda = -1:
   det(lambda^(k+1) I - lambda^k A - B) *)
Definition delayed_flip_det (k : nat) : R :=
  \det (((-1) ^+ k.+1) *: 1%:M - ((-1) ^+ k) *: A - B).

Lemma delayed_flip_det_even (k : nat) : ~~ odd k ->
  delayed_flip_det k = \det (- 1%:M - A - B).
Proof.
move=> Hk; rewrite /delayed_flip_det exprS -(signr_odd R k) (negbTE Hk) expr0.
by rewrite mulr1 scaleN1r scale1r.
Qed.

Lemma delayed_flip_det_odd (k : nat) : odd k ->
  delayed_flip_det k = (-1) ^+ n * \det (- 1%:M - A + B).
Proof.
move=> Hk; rewrite /delayed_flip_det exprS -(signr_odd R k) Hk expr1 mulrN1 opprK scale1r scaleN1r.
rewrite -detZ scaleN1r.
by congr (\det _); rewrite opprD opprB !opprK [A + 1%:M]addrC.
Qed.

Theorem flip_mode_delay_invariant (k : nat) :
  (delayed_flip_det k == 0) = (delayed_flip_det 0 == 0).
Proof.
have H0 : delayed_flip_det 0 = \det (- 1%:M - A - B).
  by rewrite (delayed_flip_det_even (k := 0)).
case: (boolP (odd k)) => Hk; last by rewrite (delayed_flip_det_even Hk) H0.
rewrite (delayed_flip_det_odd Hk) H0 mulf_eq0 signr_eq0 /=.
have e1 : - 1%:M - A + B = - 1%:M - (A - B) :> 'M[R]_n.
  by rewrite opprB -addrA [- A + B]addrC.
have e2 : - 1%:M - A - B = - 1%:M - (A + B) :> 'M[R]_n.
  by rewrite opprD addrA.
have := det_shift_flip_invariant s_sign A_own B_cross (-1).
rewrite raddfN /= => Hd.
by rewrite e1 e2 Hd.
Qed.
End Delay.
