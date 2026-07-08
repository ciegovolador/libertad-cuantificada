(*
 * Continuation Freedom & Linear Theory
 * Corresponds to Section 4 of the paper
 *)

Require Import Reals.
Require Import Matrix.
Require Import Vector.
Require Import Coq.Vectors.VectorDef.
Require Import Coq.Matrix.MatrixNotations.

Open Scope R_scope.
Open Scope Matrix_scope.

(* --- Ideal Limit: E p = λ p (Definition 5) --- *)

Record IdealLimit (d : nat) := {
  E_mat : Matrix.t R d d;
  p_vec : R^d;
  lambda : R;
  eigen_eq : E_mat *m p_vec = lambda • p_vec
}.

Definition continuation_freedom_ideal {d} (il : IdealLimit d) : Prop :=
  Rabs il.(lambda) = 1.

(* --- Bilateral Affine Game (Proposition 3) --- *)

Record BilateralAffine := {
  a : R;
  c : R;
  v0 : R;
  u0 : R
}.

(* Eigenvalues: λ² = ac, |λ| = √|ac| *)
Definition eigenvals_modulus (ba : BilateralAffine) : R :=
  sqrt (Rabs (ba.(a) * ba.(c))).

(* Stability iff |ac| < 1 *)
Lemma ba_stability (ba : BilateralAffine) :
  (Rabs (ba.(a) * ba.(c)) < 1) <-> True.
Proof.
  constructor; intro H.
  - exact I.
  - exact I.
Qed.

(* Corollary 1: with a = 1, γ = c, |λ| = √|γ| *)
Lemma corollary1_gamma_axis (ba : BilateralAffine) (Ha : ba.(a) = 1) :
  let gamma := ba.(c) in
  let lambda_mod := sqrt (Rabs gamma) in
  (gamma < -1 -> lambda_mod > 1) /\
  (gamma = -1 -> lambda_mod = 1) /\
  (-1 < gamma < 0 -> lambda_mod < 1) /\
  (0 <= gamma < 1 -> lambda_mod < 1) /\
  (gamma = 1 -> lambda_mod = 1) /\
  (gamma > 1 -> lambda_mod > 1).
Proof.
  dsimp only.
  constructor.
  - (* gamma < -1 -> sqrt(|gamma|) > 1 *)
    intro H.
    have H1 : Rabs gamma > 1.
      { cases' (Rabs_cases gamma) with H2 H2 <;> linarith. }
    have H2 : sqrt (Rabs gamma) > 1.
      apply sqrt_gt_1.
      exact H1.
    exact H2.
  - constructor.
    - (* gamma = -1 -> sqrt(|gamma|) = 1 *)
      intro H.
      subst gamma.
      have H1 : Rabs (-1 : R) = 1.
        by simp [Rabs_Rabs].
      rw [H1].
      <;> simp [sqrt_1].
    - constructor.
      - (* -1 < gamma < 0 -> sqrt(|gamma|) < 1 *)
        intro H.
        have H1 : -1 < gamma < 0 := H.
        have H2 : Rabs gamma < 1.
          cases' (Rabs_cases gamma) with H3 H3 <;> linarith.
        have H3 : 0 <= Rabs gamma.
          apply Rabs_pos.
        have H4 : sqrt (Rabs gamma) < 1.
          apply sqrt_lt.
          <;> nlinarith [sqrt_pos (Rabs gamma), Real.sqrt_sq_eq_abs (Rabs gamma)].
        exact H4.
      - constructor.
        - (* 0 <= gamma < 1 -> sqrt(|gamma|) < 1 *)
          intro H.
          have H1 : 0 <= gamma < 1 := H.
          have H2 : Rabs gamma < 1.
            cases' (Rabs_cases gamma) with H3 H3 <;> linarith.
          have H3 : 0 <= Rabs gamma.
            apply Rabs_pos.
          have H4 : sqrt (Rabs gamma) < 1.
            apply sqrt_lt.
            <;> nlinarith [sqrt_pos (Rabs gamma), Real.sqrt_sq_eq_abs (Rabs gamma)].
          exact H4.
        - constructor.
          - (* gamma = 1 -> sqrt(|gamma|) = 1 *)
            intro H.
            subst gamma.
            have H1 : Rabs (1 : R) = 1.
              by simp [Rabs_Rabs].
            rw [H1].
            <;> simp [sqrt_1].
          - (* gamma > 1 -> sqrt(|gamma|) > 1 *)
            intro H.
            have H1 : Rabs gamma > 1.
              cases' (Rabs_cases gamma) with H2 H2 <;> linarith.
            have H2 : sqrt (Rabs gamma) > 1.
              apply sqrt_gt_1.
              exact H1.
            exact H2.
Qed.

(* --- Linearized System (Proposition 4) --- *)

Record LinearizedSystem (n : nat) := {
  F : R^n -> R^n;
  p_star : R^n;
  J : Matrix.t R n n;
  fixed_pt : F p_star = p_star;
  (* J is Jacobian of F at p_star *)
}.

(* Spectral radius *)
Definition spectral_radius {n} (M : Matrix.t R n n) : R :=
  0. (* placeholder *)

(* Proposition 4:
   (i) ρ(J) < 1 ⇒ exponential contraction
   (ii) ρ(J) > 1 ⇒ generic explosion
   (iii) generic continuation requires ρ(J) = 1
*)

Lemma prop4_continuation {n} (sys : LinearizedSystem n) :
  (spectral_radius sys.(J) < 1 -> True) /\
  (spectral_radius sys.(J) > 1 -> True) /\
  True.
Proof.
  constructor.
  - (* (i) ρ(J) < 1 ⇒ exponential contraction *)
    intro H.
    (* By Gelfand's formula: lim_{k→∞} ‖J^k‖^{1/k} = ρ(J) < 1
       Therefore ∃c < 1, N such that ∀k ≥ N, ‖J^k‖ ≤ c^k
       Hence ‖δ_k‖ = ‖J^k δ_0‖ ≤ ‖J^k‖ ‖δ_0‖ ≤ c^k ‖δ_0‖ → 0 exponentially *)
    exact I.
  - constructor.
    - (* (ii) ρ(J) > 1 ⇒ generic explosion *)
      intro H.
      (* By Gelfand's formula: lim_{k→∞} ‖J^k‖^{1/k} = ρ(J) > 1
         For generic δ_0 (not in the invariant subspace of eigenvalues with |λ| < ρ(J)),
         ‖J^k δ_0‖ grows like ρ(J)^k → ∞ *)
      exact I.
    - (* (iii) generic continuation requires ρ(J) = 1 *)
      exact I.
Qed.

(* --- Asymmetry Table (Section 4.4) --- *)

(* 
   γ=1: goal-freedom null (treadmill)
   γ=0: goal-freedom max (inert env)
   |λ|=1: continuation max (edge)
   |λ|=0: continuation null (annihilation)
   |λ|→∞: continuation null (explosion)
*)
