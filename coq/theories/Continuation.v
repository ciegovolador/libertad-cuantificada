(*
 * Continuation Freedom & Linear Theory
 * Corresponds to Section 4 of the paper: Proposicion 3, Corolario 1.
 *
 * Proposicion 4 (continuation at the level of a general n x n Jacobian,
 * spectral radius via Gelfand's formula) is NOT formalized here: it needs
 * a linear-algebra/operator-norm library (e.g. mathcomp-algebra +
 * Coquelicot) that is not available in the jsCoq/WASM toolchain this
 * project checks against (see coq/README.md). Stating it faithfully
 * without that library would mean re-deriving operator norms and
 * Gelfand's formula from scratch, which is out of scope for this pass.
 * What IS formalized below is the 2-dimensional case the paper resolves
 * completely (Proposicion 3), which is also the base case Proposicion 4
 * specializes to (Definicion 5).
 *)

Require Import Reals Lra.
Open Scope R_scope.

Section Continuation.

(* --- Proposicion 3: el caso lineal bilateral --- *)

Variables a c kv ku : R.

(* v_{t+1} = a*u_t + kv, u_{t+1} = c*v_t + ku, from initial (v0,u0) *)
Fixpoint vt (t : nat) (v0 u0 : R) : R :=
  match t with
  | O => v0
  | S t' => a * ut t' v0 u0 + kv
  end
with ut (t : nat) (v0 u0 : R) : R :=
  match t with
  | O => u0
  | S t' => c * vt t' v0 u0 + ku
  end.

(* (i) eigenvalues of M = [[0,a],[c,0]] satisfy lambda^2 = a*c.

   Two cases:
   - a*c >= 0: eigenvalues are real ±sqrt(ac).  Formalized here.
   - a*c < 0:  eigenvalues are purely imaginary; no real lambda satisfies
     lambda^2 = a*c (proved below).  The squared magnitude of either
     eigenvalue is |a*c|, and the spectral radius is sqrt(|ac|). *)
Theorem eigenvalue_squared (Hac : a * c >= 0) :
  (sqrt (a * c)) * (sqrt (a * c)) = a * c /\
  (- sqrt (a * c)) * (- sqrt (a * c)) = a * c.
Proof.
  assert (H : sqrt (a * c) * sqrt (a * c) = a * c)
    by (apply sqrt_sqrt; lra).
  split.
  - exact H.
  - replace (- sqrt (a * c) * - sqrt (a * c)) with (sqrt (a * c) * sqrt (a * c))
      by ring.
    exact H.
Qed.

Theorem no_real_eigenvalues_when_negative (Hac : a * c < 0) :
  forall lambda : R, lambda * lambda <> a * c.
Proof.
  intros lambda H.
  pose proof (Rle_0_sqr lambda) as Hsq.
  unfold Rsqr in Hsq.
  rewrite H in Hsq.
  lra.
Qed.

(* (iii) la pendiente de la reaccion compuesta v_t -> v_{t+2} es a*c *)
Theorem two_step_slope (t : nat) (v0 u0 : R) :
  vt (S (S t)) v0 u0 = a * c * vt t v0 u0 + (a * ku + kv).
Proof. simpl. ring. Qed.

(* (iv) si a = 1, gamma = c y |lambda| = sqrt(|gamma|) *)
Theorem gamma_axis_modulus (Ha : a = 1) :
  sqrt (Rabs (a * c)) = sqrt (Rabs c).
Proof. rewrite Ha. f_equal. f_equal. ring. Qed.

End Continuation.

(* --- Corolario 1: el eje gamma, con signo (a = 1) --- *)

Section Corolario1.

Variable gamma : R.

Theorem gamma_axis_table :
  (gamma < -1 -> sqrt (Rabs gamma) > 1) /\
  (gamma = -1 -> sqrt (Rabs gamma) = 1) /\
  (-1 < gamma < 0 -> sqrt (Rabs gamma) < 1) /\
  (0 <= gamma < 1 -> sqrt (Rabs gamma) < 1) /\
  (gamma = 1 -> sqrt (Rabs gamma) = 1) /\
  (gamma > 1 -> sqrt (Rabs gamma) > 1).
Proof.
  repeat split.
  - intro H.
    rewrite (Rabs_left gamma) by lra.
    rewrite <- sqrt_1.
    apply sqrt_lt_1_alt. lra.
  - intro H. rewrite H, (Rabs_left (-1)) by lra.
    replace (- -1) with 1 by ring. exact sqrt_1.
  - intros [H1 H2].
    rewrite (Rabs_left gamma) by lra.
    rewrite <- sqrt_1.
    apply sqrt_lt_1_alt. lra.
  - intros [H1 H2].
    rewrite (Rabs_pos_eq gamma) by lra.
    rewrite <- sqrt_1.
    apply sqrt_lt_1_alt. lra.
  - intro H. rewrite H, (Rabs_pos_eq 1) by lra. exact sqrt_1.
  - intro H.
    rewrite (Rabs_pos_eq gamma) by lra.
    rewrite <- sqrt_1.
    apply sqrt_lt_1_alt. lra.
Qed.

End Corolario1.
