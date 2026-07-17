(*
 * Diffusion denoiser is attention (Definicion 1, scalar 2-point case).
 * Corresponds to sources/diffusion-noising-perturbation.md.
 *
 * For the 2-point empirical distribution {+1,-1} convolved with Gaussian
 * noise of variance t (forward diffusion dx_t = dw_t), the exact Tweedie
 * denoiser x_hat_t(x) = E[x_0 | x_t=x] is literally FieldTheory.v's
 * `behavior` (the paper's own softmax-attention object) instantiated with
 * n=1, alpha_0=x, alpha_1=-x, V_0=1, V_1=-1, T=t:
 *
 *   x_hat_t(x) = tanh(x/t) = (e^{x/t} - e^{-x/t}) / (e^{x/t} + e^{-x/t})
 *
 * This is Tweedie's formula (Efron, 2011) for this toy model, matching
 * Chen (2026)'s Eq. 6. The general N-point case is the same identity for
 * modern Hopfield networks / attention (Ramsauer et al., 2020) and is
 * cited, not re-derived here (see the source note for why: only the
 * N=2 case is needed to establish the identification, and the rest of
 * Apendice C's "Tres lecturas" table treats its other readings the same
 * way -- cited at general dimension, verified at the instance the paper
 * actually uses).
 *)

Require Import Libertad.FieldTheory.
Require Import Reals Lra.
Open Scope R_scope.

Definition alpha2 (x : R) (i : nat) : R := if Nat.eq_dec i 0 then x else (-x).
Definition V2 (i : nat) : R := if Nat.eq_dec i 0 then 1 else (-1).

Theorem diffusion_denoiser_is_attention (x t : R) (Ht : t > 0) :
  behavior 1 (alpha2 x) V2 t = (exp (x/t) - exp (-x/t)) / (exp (x/t) + exp (-x/t)).
Proof.
  unfold behavior, weight, Zpart.
  cbn [sum_f_R0].
  unfold expw, alpha2, V2.
  destruct (Nat.eq_dec 0 0) as [_|Hne]; [| exfalso; apply Hne; reflexivity].
  destruct (Nat.eq_dec 1 0) as [Hbad|_]; [discriminate Hbad|].
  assert (Ha : exp (x / t) > 0) by apply exp_pos.
  assert (Hb : exp (- x / t) > 0) by apply exp_pos.
  replace (- x / t) with (- (x / t)) by (unfold Rdiv; ring).
  replace (- x / t) with (- (x / t)) in Hb by (unfold Rdiv; ring).
  field. lra.
Qed.
