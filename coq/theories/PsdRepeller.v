(**********************************************************************)
(* PsdRepeller.v                                                      *)
(*                                                                     *)
(* WASM-portable (no mathcomp) mechanization of the core mechanism     *)
(* behind Observacion 5bis                                              *)
(* (sources/umbral-rapido-lento-obstruccion-bola-abierta.md Corolario 0 *)
(* and Teorema 1): if the quadratic form of a real matrix M is         *)
(* nonnegative, then Id + eta*M never shrinks any vector's norm --     *)
(* the fixed point 0 of F(x) = x + eta*M*x repels along every          *)
(* direction, for every eta > 0.                                       *)
(*                                                                     *)
(* Scope decision, stated up front: this proves the NORM-GROWTH form   *)
(* of the repeller fact, |F(x)| >= |x| strict when the quadratic form  *)
(* is, not the spectral-radius form, rho(Id+eta*M) >= 1,               *)
(* Observacion 5bis states in the paper's prose. The two are           *)
(* equivalent in content for this purpose (both certify that nearby    *)
(* points move away from the fixed point), but the norm form needs     *)
(* only real vector algebra -- the spectral form needs the Bendixson   *)
(* bound Re(lambda) in [lambda_min(sym M), lambda_max(sym M)], which   *)
(* requires COMPLEX eigenvalues/eigenvectors of a general real         *)
(* d x d matrix and is out of reach of this project's WASM toolchain   *)
(* (Coq.Reals only, no complex numbers) without new infrastructure --  *)
(* the same gap that keeps Teorema 1's own general-dimension case at   *)
(* "2x2 Routh-Hurwitz only" elsewhere in this project.                 *)
(*                                                                     *)
(* Also NOT mechanized here (stated explicitly, matching the source    *)
(* file's own scope note): the Weyl-perturbation radius r* construction*)
(* and the regular-simplex existence argument that make the open-ball  *)
(* statement of Observacion 5bis explicit -- those need lambda_min of  *)
(* a general d x d symmetric matrix, again general-dimension spectral  *)
(* theory this project's WASM build does not have. What IS mechanized  *)
(* is the mechanism that does all the actual work once sym(M) is known *)
(* PSD at a specific instance -- reusable at any concrete (C,Delta).   *)
(*                                                                     *)
(* Verification: run                                                  *)
(* `./coq/check.sh theories/PsdRepeller.v`.                            *)
(**********************************************************************)

Require Import Reals Lra Lia Arith.
Require Import Libertad.RankOnePrimitives.
Open Scope R_scope.

(* ================================================================== *)
(* 1. Dot product / squared norm, and the quadratic form via mvec      *)
(*    (bil n M u u already IS the quadratic form <u, Mu>: reused       *)
(*    directly from RankOnePrimitives.v, not redefined).               *)
(* ================================================================== *)

Definition dot (n : nat) (u v : Vec) : R := sum_f_R0 (fun i => u i * v i) n.
Definition nsq (n : nat) (u : Vec) : R := dot n u u.

Lemma sum_f_R0_ge0 (f : nat -> R) (k : nat) :
  (forall i, (i <= k)%nat -> f i >= 0) -> sum_f_R0 f k >= 0.
Proof.
  induction k as [|k IH]; intro H.
  - simpl. apply H, le_n.
  - simpl.
    assert (Hs : sum_f_R0 f k >= 0) by (apply IH; intros i Hi; apply H, le_S, Hi).
    assert (Hk1 := H (S k) (le_n _)). lra.
Qed.

Lemma nsq_nonneg (n : nat) (u : Vec) : nsq n u >= 0.
Proof. unfold nsq, dot. apply sum_f_R0_ge0. intros i _. nra. Qed.

Lemma dot_eq_bil (n : nat) (M : Mat) (x : Vec) :
  dot n x (mvec n M x) = bil n M x x.
Proof.
  unfold dot, bil, mvec.
  transitivity (sum_f_R0 (fun i => sum_f_R0 (fun j => x i * (M i j * x j)) n) n).
  - apply sum_f_R0_ext. intros i _. symmetry. apply sum_f_R0_scal_l.
  - apply sum_f_R0_ext. intros i _. apply sum_f_R0_ext. intros j _. ring.
Qed.

(* ================================================================== *)
(* 2. The mechanism: PSD quadratic form => Id + eta*M never shrinks    *)
(*    any vector, for any eta > 0.  General n (dimension d = n+1),     *)
(*    general M -- this is exactly Corolario 0 of                     *)
(*    sources/umbral-rapido-lento-obstruccion-bola-abierta.md, in norm  *)
(*    form.                                                             *)
(* ================================================================== *)

Definition step (n : nat) (M : Mat) (eta : R) (x : Vec) : Vec :=
  fun i => x i + eta * mvec n M x i.

Lemma nsq_step_expand (n : nat) (M : Mat) (eta : R) (x : Vec) :
  nsq n (step n M eta x)
  = nsq n x + 2 * eta * dot n x (mvec n M x) + eta * eta * nsq n (mvec n M x).
Proof.
  unfold nsq, step, dot.
  assert (E1 : sum_f_R0 (fun i => (x i + eta * mvec n M x i) * (x i + eta * mvec n M x i)) n
             = sum_f_R0 (fun i => x i * x i + 2 * eta * (x i * mvec n M x i)
                                   + eta * eta * (mvec n M x i * mvec n M x i)) n).
  { apply sum_f_R0_ext. intros i _. ring. }
  rewrite E1.
  assert (E2 : sum_f_R0 (fun i => x i * x i + 2 * eta * (x i * mvec n M x i)
                                   + eta * eta * (mvec n M x i * mvec n M x i)) n
             = sum_f_R0 (fun i => x i * x i) n
               + sum_f_R0 (fun i => 2 * eta * (x i * mvec n M x i)) n
               + sum_f_R0 (fun i => eta * eta * (mvec n M x i * mvec n M x i)) n).
  { transitivity (sum_f_R0 (fun i => x i * x i + 2 * eta * (x i * mvec n M x i)) n
                  + sum_f_R0 (fun i => eta * eta * (mvec n M x i * mvec n M x i)) n).
    - apply sum_f_R0_plus.
    - f_equal. apply sum_f_R0_plus. }
  rewrite E2.
  assert (E3 : sum_f_R0 (fun i => 2 * eta * (x i * mvec n M x i)) n
             = 2 * eta * sum_f_R0 (fun i => x i * mvec n M x i) n)
    by apply sum_f_R0_scal_l.
  assert (E4 : sum_f_R0 (fun i => eta * eta * (mvec n M x i * mvec n M x i)) n
             = eta * eta * sum_f_R0 (fun i => mvec n M x i * mvec n M x i) n)
    by apply sum_f_R0_scal_l.
  rewrite E3, E4. ring.
Qed.

Theorem expansive_of_psd_quad (n : nat) (M : Mat) (eta : R) (x : Vec)
    (Heta : eta > 0) (Hpsd : forall u : Vec, bil n M u u >= 0) :
  nsq n (step n M eta x) >= nsq n x.
Proof.
  rewrite nsq_step_expand, dot_eq_bil.
  assert (H1 := Hpsd x). assert (H2 := nsq_nonneg n (mvec n M x)).
  nra.
Qed.

Theorem strict_expansive_of_psd_quad (n : nat) (M : Mat) (eta : R) (x : Vec)
    (Heta : eta > 0) (Hpos : bil n M x x > 0) :
  nsq n (step n M eta x) > nsq n x.
Proof.
  rewrite nsq_step_expand, dot_eq_bil.
  assert (H2 := nsq_nonneg n (mvec n M x)).
  nra.
Qed.

(* ================================================================== *)
(* 3. Concrete non-vacuous instance: R=3, d=1 (n=2 regions, 0-indexed  *)
(*    state), C=(-1,0,1), the perturbation Delta=(0.5,-0.5,0) of       *)
(*    sources/umbral-rapido-lento-obstruccion-bola-abierta.md's own     *)
(*    worked numeric check. At p=0 (uniform weights 1/3), M :=          *)
(*    Cov_w(V,C)(0) is a 1x1 "matrix",                                  *)
(*    i.e. just the scalar 0.5 computed there. This is the same        *)
(*    mechanism Observacion 5 / HopfieldResidualInstability.v already  *)
(*    use for the R=2 case, now stated as an instance of the general   *)
(*    lemma above instead of a bespoke tanh computation.               *)
(* ================================================================== *)

Definition M_instance : Mat := fun _ _ => 1/2.

Corollary repels_at_R3_instance (eta : R) (x : Vec) (Heta : eta > 0) (Hx : x 0%nat <> 0) :
  nsq 0%nat (step 0%nat M_instance eta x) > nsq 0%nat x.
Proof.
  apply strict_expansive_of_psd_quad; [exact Heta |].
  unfold bil, M_instance. simpl. nra.
Qed.
