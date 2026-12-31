(**********************************************************************)
(* VectorGiniIdentity.v                                               *)
(*                                                                    *)
(* THE GINI IDENTITY FOR VECTORS. For weights w summing to 1 and      *)
(* vectors V_i with mean b = sum_i w_i V_i, in any dimension:         *)
(*  - sum_i w_i |V_i - b|^2 = tr Cov_w(V, V)   (vg_var_is_trace_cov)  *)
(*  - = 1/2 sum_i sum_j w_i w_j |V_i - V_j|^2   (vg_gini_identity)    *)
(* The vector case is the scalar identity (vg_scalar_gini) summed     *)
(* over coordinates, with one exchange of two finite sums             *)
(* (vg_sum_swap). Induction on the sums; no linear algebra.           *)
(*                                                                    *)
(* 4 Qed, 0 Admitted; coqc and ./coq/check.sh exit 0.                 *)
(**********************************************************************)

Require Import Reals Lra Lia.
Require Import Libertad.GibbsVariationalGeneralR.
Open Scope R_scope.

Lemma vg_sum_swap (f : nat -> nat -> R) (N K : nat) :
  sum_f_R0 (fun i => sum_f_R0 (fun k => f i k) K) N
  = sum_f_R0 (fun k => sum_f_R0 (fun i => f i k) N) K.
Proof.
  induction N as [| N IH]; simpl.
  - reflexivity.
  - rewrite IH. rewrite <- gv_sum_add. reflexivity.
Qed.

(* scalar Gini: sum_i w_i (x_i - b)^2 = 1/2 sum_i sum_j w_i w_j (x_i - x_j)^2 *)
Lemma vg_scalar_gini (n : nat) (w x : nat -> R) :
  sum_f_R0 w n = 1 ->
  sum_f_R0 (fun i => w i * ((x i - sum_f_R0 (fun j => w j * x j) n)
                            * (x i - sum_f_R0 (fun j => w j * x j) n))) n
  = / 2 * sum_f_R0 (fun i => sum_f_R0 (fun j => w i * w j * ((x i - x j) * (x i - x j))) n) n.
Proof.
  intro Hs.
  set (b := sum_f_R0 (fun j => w j * x j) n).
  set (s2 := sum_f_R0 (fun j => w j * (x j * x j)) n).
  assert (L : sum_f_R0 (fun i => w i * ((x i - b) * (x i - b))) n = s2 - b * b).
  { rewrite (gv_sum_ext _ (fun i => w i * (x i * x i) + (- 2 * b) * (w i * x i) + (b * b) * w i))
      by (intros i _; ring).
    rewrite gv_sum_add, gv_sum_add, gv_sum_scal, gv_sum_scal, Hs. fold b s2. ring. }
  assert (Inner : forall i, sum_f_R0 (fun j => w i * w j * ((x i - x j) * (x i - x j))) n
                  = w i * (x i * x i) - 2 * (w i * x i) * b + w i * s2).
  { intro i.
    rewrite (gv_sum_ext _ (fun j => (w i * (x i * x i)) * w j + (- 2 * (w i * x i)) * (w j * x j)
                                    + w i * (w j * (x j * x j))))
      by (intros j _; ring).
    rewrite gv_sum_add, gv_sum_add, gv_sum_scal, gv_sum_scal, gv_sum_scal, Hs. fold b s2. ring. }
  rewrite L. rewrite (gv_sum_ext _ _ n (fun i _ => Inner i)).
  rewrite (gv_sum_ext _ (fun i => w i * (x i * x i) + (- 2 * b) * (w i * x i) + s2 * w i))
    by (intros i _; ring).
  rewrite gv_sum_add, gv_sum_add, gv_sum_scal, gv_sum_scal, Hs. fold b s2. field.
Qed.

Section VectorGini.

(* n+1 virtues V_i in R^(dd+1), V i k its k-th coordinate; attention weights w, summing to 1 *)
Variables n dd : nat.
Variable V : nat -> nat -> R.
Variable w : nat -> R.
Hypothesis Hs : sum_f_R0 w n = 1.

Definition vg_b (k : nat) : R := sum_f_R0 (fun i => w i * V i k) n.
Definition vg_sq (u : nat -> R) : R := sum_f_R0 (fun k => u k * u k) dd.

(* Var_w(V) = sum_i w_i |V_i - b|^2, which is also tr Cov_w(V, V) *)
Definition vg_var : R := sum_f_R0 (fun i => w i * vg_sq (fun k => V i k - vg_b k)) n.
Definition vg_trace_cov : R :=
  sum_f_R0 (fun k => sum_f_R0 (fun i => w i * ((V i k - vg_b k) * (V i k - vg_b k))) n) dd.
Definition vg_gini : R :=
  / 2 * sum_f_R0 (fun i => sum_f_R0 (fun j => w i * w j * vg_sq (fun k => V i k - V j k)) n) n.

Theorem vg_var_is_trace_cov : vg_var = vg_trace_cov.
Proof.
  unfold vg_var, vg_trace_cov, vg_sq.
  rewrite (gv_sum_ext _ (fun i => sum_f_R0 (fun k => w i * ((V i k - vg_b k) * (V i k - vg_b k))) dd))
    by (intros i _; rewrite <- gv_sum_scal; reflexivity).
  apply vg_sum_swap.
Qed.

Theorem vg_gini_identity : vg_var = vg_gini.
Proof.
  rewrite vg_var_is_trace_cov. unfold vg_trace_cov, vg_gini, vg_sq, vg_b.
  rewrite (gv_sum_ext _ (fun k => / 2 * sum_f_R0 (fun i => sum_f_R0
             (fun j => w i * w j * ((V i k - V j k) * (V i k - V j k))) n) n))
    by (intros k _; apply (vg_scalar_gini n w (fun i => V i k) Hs)).
  rewrite gv_sum_scal. f_equal.
  rewrite (gv_sum_ext (fun i => sum_f_R0 (fun j => w i * w j *
              sum_f_R0 (fun k => (V i k - V j k) * (V i k - V j k)) dd) n)
           (fun i => sum_f_R0 (fun k => sum_f_R0 (fun j =>
              w i * w j * ((V i k - V j k) * (V i k - V j k))) n) dd) n).
  2: { intros i _.
       rewrite (gv_sum_ext _ (fun j => sum_f_R0 (fun k =>
                  w i * w j * ((V i k - V j k) * (V i k - V j k))) dd))
         by (intros j _; rewrite <- gv_sum_scal; reflexivity).
       apply vg_sum_swap. }
  symmetry. apply vg_sum_swap.
Qed.

End VectorGini.
