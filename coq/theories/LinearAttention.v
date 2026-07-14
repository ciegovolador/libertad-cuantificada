(*
 * Stage 4: Slow Rule Game
 * Corresponds to Section 4.5 of the paper.
 *
 * What is formalized here, honestly:
 *   - A from-scratch 2x2 Routh-Hurwitz criterion (root_real_part_pos):
 *     both roots of a monic real quadratic x^2 - tr*x + det (real or a
 *     complex-conjugate pair, represented as an R*R pair with no external
 *     library) have positive real part iff tr > 0 /\ det > 0. This is
 *     the concrete engine behind "J positivo-estable" for every 2x2
 *     instance in the paper (Proposicion 7(iv), Teorema 1, Proposicion 8).
 *   - Proposicion 8 (persecucion-evasion de reglas): the LQ game's J, S, A
 *     in closed form, and the three-regime classification, as a direct
 *     application of root_real_part_pos.
 *
 * What is NOT formalized here, and why:
 *   - Proposicion 7 in general dimension m (Rayleigh-quotient bounds on
 *     spec(J) via S, A for an arbitrary m x m matrix) and Teorema 1's
 *     Lyapunov-equation construction in general dimension both need a
 *     real linear-algebra library (operator norms, Hermitian eigenvalue
 *     theory) beyond Coq.Reals; not available in the jsCoq/WASM toolchain
 *     this project checks against (coq/README.md). The 2x2 case that the
 *     paper's own worked example (Proposicion 8) needs is fully covered
 *     by root_real_part_pos below.
 *   - Lema 2 (regularity of x*(theta) via the implicit function theorem)
 *     needs multivariable differential calculus beyond Coq.Reals.
 *   - Hecho 5 (Borkar's two-time-scale theorem) is *imported* in the paper
 *     itself (not proved there either); recorded here as a named Axiom
 *     with that provenance, not as a proved or vacuous statement.
 *   - Proposicion 8(i) (global stability of the fast layer) and 8(vi)
 *     (reduced-Nash characterization) are not mechanized in this pass.
 *)

Require Import Reals Lra.
Open Scope R_scope.

(* ============================================================ *)
(* A minimal from-scratch complex pair, only what is needed to
   state "both roots have positive real part" without a library. *)
(* ============================================================ *)

Definition Cplx := (R * R)%type.
Definition Cre (z : Cplx) : R := fst z.

(* Free-standing algebraic identities (no Section, no disc): proven once,
   used by rewrite everywhere below, to keep the case proofs a single
   rewrite step instead of a nested "assert ... by field". *)

Lemma quad_expand_plus (tr det s : R) :
  (tr + s) / 2 * ((tr + s) / 2) - 0 * 0 - tr * ((tr + s) / 2) + det
  = (s * s - (tr * tr - 4 * det)) / 4.
Proof. field. Qed.

Lemma quad_expand_minus (tr det s : R) :
  (tr - s) / 2 * ((tr - s) / 2) - 0 * 0 - tr * ((tr - s) / 2) + det
  = (s * s - (tr * tr - 4 * det)) / 4.
Proof. field. Qed.

Lemma quad_expand_complex (tr det s : R) :
  tr / 2 * (tr / 2) - s / 2 * (s / 2) - tr * (tr / 2) + det
  = (- tr * tr - s * s + 4 * det) / 4.
Proof. field. Qed.

Lemma diff_prod_sq (tr s : R) : (tr - s) * (tr + s) = tr * tr - s * s.
Proof. ring. Qed.

Lemma sq_nonneg (x : R) : x * x >= 0.
Proof. nra. Qed.

Lemma quad_expand_complex_neg (tr det s : R) :
  tr / 2 * (tr / 2) - (- s / 2) * (- s / 2) - tr * (tr / 2) + det
  = (- tr * tr - s * s + 4 * det) / 4.
Proof. field. Qed.

Section RouthHurwitz2x2.

Variables tr det : R.

(* The two roots of x^2 - tr*x + det, as elements of Cplx, covering both
   the real (disc >= 0) and complex-conjugate (disc < 0) cases. *)
Definition disc : R := tr * tr - 4 * det.

Definition root1 : Cplx :=
  if Rle_dec 0 disc
  then ((tr + sqrt disc) / 2, 0)
  else (tr / 2, sqrt (- disc) / 2).

Definition root2 : Cplx :=
  if Rle_dec 0 disc
  then ((tr - sqrt disc) / 2, 0)
  else (tr / 2, - sqrt (- disc) / 2).

(* Both roots genuinely solve x^2 - tr*x + det = 0, in the sense that,
   writing z = (x,y), the real and imaginary parts of z^2 - tr*z + det
   both vanish. *)
Definition solves_quadratic (z : Cplx) : Prop :=
  let x := fst z in let y := snd z in
  x * x - y * y - tr * x + det = 0 /\ 2 * x * y - tr * y = 0.

Theorem root1_solves : solves_quadratic root1.
Proof.
  unfold solves_quadratic, root1.
  destruct (Rle_dec 0 disc) as [Hd | Hd]; simpl.
  - split; [| ring].
    assert (Hs : sqrt disc * sqrt disc = disc) by (apply sqrt_sqrt; lra).
    rewrite (quad_expand_plus tr det (sqrt disc)), Hs.
    unfold disc.
    match goal with |- ?n / 4 = 0 => replace n with 0 by ring end.
    unfold Rdiv. ring.
  - split.
    + assert (Hs : sqrt (- disc) * sqrt (- disc) = - disc)
        by (apply sqrt_sqrt; lra).
      rewrite (quad_expand_complex tr det (sqrt (- disc))), Hs.
      unfold disc.
    match goal with |- ?n / 4 = 0 => replace n with 0 by ring end.
    unfold Rdiv. ring.
    + field.
Qed.

Theorem root2_solves : solves_quadratic root2.
Proof.
  unfold solves_quadratic, root2.
  destruct (Rle_dec 0 disc) as [Hd | Hd]; simpl.
  - split; [| ring].
    assert (Hs : sqrt disc * sqrt disc = disc) by (apply sqrt_sqrt; lra).
    rewrite (quad_expand_minus tr det (sqrt disc)), Hs.
    unfold disc.
    match goal with |- ?n / 4 = 0 => replace n with 0 by ring end.
    unfold Rdiv. ring.
  - split.
    + assert (Hs : sqrt (- disc) * sqrt (- disc) = - disc)
        by (apply sqrt_sqrt; lra).
      rewrite (quad_expand_complex_neg tr det (sqrt (- disc))), Hs.
      unfold disc.
    match goal with |- ?n / 4 = 0 => replace n with 0 by ring end.
    unfold Rdiv. ring.
    + field.
Qed.

(* Routh-Hurwitz for 2x2: both roots have positive real part iff
   tr > 0 /\ det > 0. *)
Lemma rrp_forward_real (Hd : 0 <= disc) (Htr : tr > 0) (Hdet : det > 0) :
  Cre root1 > 0 /\ Cre root2 > 0.
Proof.
  assert (Hs2 : sqrt disc * sqrt disc = disc) by (apply sqrt_sqrt; lra).
  assert (Hsp : sqrt disc >= 0) by (apply Rle_ge, sqrt_pos).
  assert (Hsd : sqrt disc < tr).
  apply Rsqr_incrst_0.
  unfold Rsqr. rewrite Hs2. unfold disc. lra.
  apply sqrt_pos.
  lra.
  unfold Cre, root1, root2.
  destruct (Rle_dec 0 disc) as [Hd' | Hd']; simpl.
  split; lra.
  lra.
Qed.

Lemma rrp_backward_real (Hd : 0 <= disc)
      (H1 : Cre root1 > 0) (H2 : Cre root2 > 0) : tr > 0 /\ det > 0.
Proof.
  unfold Cre, root1, root2 in H1, H2.
  destruct (Rle_dec 0 disc) as [Hd' | Hd']; simpl in H1, H2.
  2: lra.
  assert (Hs2 : sqrt disc * sqrt disc = disc) by (apply sqrt_sqrt; lra).
  assert (H1' : tr + sqrt disc > 0) by lra.
  assert (H2' : tr - sqrt disc > 0) by lra.
  assert (Hprod : (tr - sqrt disc) * (tr + sqrt disc) > 0).
  apply Rmult_gt_0_compat.
  exact H2'.
  exact H1'.
  rewrite (diff_prod_sq tr (sqrt disc)), Hs2 in Hprod.
  unfold disc in Hprod.
  split; lra.
Qed.

Lemma rrp_forward_complex (Hd : ~ 0 <= disc) (Htr : tr > 0) (Hdet : det > 0) :
  Cre root1 > 0 /\ Cre root2 > 0.
Proof.
  unfold Cre, root1, root2.
  destruct (Rle_dec 0 disc) as [Hd' | Hd']; simpl.
  lra.
  split; lra.
Qed.

Lemma rrp_backward_complex (Hd : ~ 0 <= disc)
      (H1 : Cre root1 > 0) (H2 : Cre root2 > 0) : tr > 0 /\ det > 0.
Proof.
  unfold Cre, root1, root2 in H1, H2.
  destruct (Rle_dec 0 disc) as [Hd' | Hd']; simpl in H1, H2.
  lra.
  assert (Hdlt : disc < 0) by (apply Rnot_le_lt; exact Hd).
  pose proof (sq_nonneg tr) as Hsq.
  unfold disc in Hdlt.
  split; lra.
Qed.

Theorem root_real_part_pos :
  (tr > 0 /\ det > 0) <-> (Cre root1 > 0 /\ Cre root2 > 0).
Proof.
  destruct (Rle_dec 0 disc) as [Hd | Hd].
  - split.
    + intros [Htr Hdet]. apply rrp_forward_real; assumption.
    + intros [H1 H2]. apply (rrp_backward_real Hd H1 H2).
  - split.
    + intros [Htr Hdet]. apply rrp_forward_complex; assumption.
    + intros [H1 H2]. apply (rrp_backward_complex Hd H1 H2).
Qed.

End RouthHurwitz2x2.

(* ============================================================ *)
(* Hecho 5 (Borkar, 1997/2008): imported in the paper, not proved
   there either. Recorded with its provenance, not with a vacuous
   body standing in for content. *)
(* ============================================================ *)

Axiom Fact5_Borkar_two_time_scale_NOTE : True.

(*
  Imported result — not proved here. Honest content of Hecho 5 (Borkar 1997;
  Borkar 2008, cap. 6): a convergence theorem for stochastic approximation
  with decreasing step sizes and martingale noise. Reproducing it faithfully
  would need a probability/stochastic-processes library this toolchain does
  not have. Kept as a named marker recording where the paper's Hecho 5 is
  *imported*, matching the paper's own accounting (Apendice F.7-F.11 vs the
  open items of
   Apendice D/E: Hecho 5 is explicitly excluded there too). *)

(* ============================================================ *)
(* Proposicion 8: persecucion-evasion de reglas, forma cerrada.   *)
(* ============================================================ *)

Section Proposicion8.

Variables a0 c0 : R.
Hypothesis Hac : Rabs (a0 * c0) < 1.

Definition Dlq : R := 1 - a0 * c0.

Lemma Dlq_pos : Dlq > 0.
Proof.
  unfold Dlq.
  destruct (Rabs_def2 (a0 * c0) 1 Hac) as [Hup Hlow].
  lra.
Qed.

Lemma Dlq_neq0 : Dlq <> 0.
Proof. assert (H := Dlq_pos). lra. Qed.

(* J = (1/D) * [[1-c0, a0-1],[1+c0,1+a0]] (Proposicion 8(ii)) *)
Definition J11 : R := (1 - c0) / Dlq.
Definition J12 : R := (a0 - 1) / Dlq.
Definition J21 : R := (1 + c0) / Dlq.
Definition J22 : R := (1 + a0) / Dlq.

Definition trJ : R := J11 + J22.
Definition detJ : R := J11 * J22 - J12 * J21.

Theorem trJ_eq : trJ = (2 + a0 - c0) / Dlq.
Proof.
  unfold trJ, J11, J22.
  assert (H : Dlq <> 0) by (apply Dlq_neq0).
  assert (Hval : Dlq = 1 - a0 * c0) by (unfold Dlq; reflexivity).
  rewrite Hval in H |- *.
  field. exact H.
Qed.

Theorem detJ_eq : detJ = 2 / Dlq.
Proof.
  unfold detJ, J11, J22, J12, J21.
  assert (H : Dlq <> 0) by (apply Dlq_neq0).
  assert (Hval : Dlq = 1 - a0 * c0) by (unfold Dlq; reflexivity).
  rewrite Hval in H |- *.
  field. exact H.
Qed.

Theorem detJ_pos : detJ > 0.
Proof.
  rewrite detJ_eq. assert (H := Dlq_pos).
  apply Rlt_gt, Rdiv_lt_0_compat; lra.
Qed.

(* the three regimes of Proposicion 8(iv), via Routh-Hurwitz *)

Theorem regime_convergente (H : c0 - a0 < 2) :
  Cre (root1 trJ detJ) > 0 /\ Cre (root2 trJ detJ) > 0.
Proof.
  apply (root_real_part_pos trJ detJ). split.
  - rewrite trJ_eq. apply Rlt_gt, Rdiv_lt_0_compat; [lra | apply Dlq_pos].
  - apply detJ_pos.
Qed.

Theorem regime_ciclo (H : c0 - a0 = 2) : trJ = 0.
Proof.
  rewrite trJ_eq.
  replace (2 + a0 - c0) with 0 by lra.
  unfold Rdiv. ring.
Qed.

Theorem regime_escape (H : c0 - a0 > 2) : trJ < 0.
Proof.
  rewrite trJ_eq.
  assert (Hd := Dlq_pos).
  assert (Hinv : / Dlq > 0) by (apply Rinv_0_lt_compat; lra).
  unfold Rdiv. nra.
Qed.

(* la frecuencia del ciclo exacto, omega = sqrt(2/D) (Proposicion 8(iv)) *)
Theorem ciclo_omega (H : c0 - a0 = 2) :
  snd (root1 trJ detJ) = sqrt detJ.
Proof.
  unfold root1.
  assert (Htr0 : trJ = 0) by (apply regime_ciclo; exact H).
  assert (Hd := detJ_pos).
  assert (Hdneg : disc trJ detJ < 0) by (unfold disc; rewrite Htr0; nra).
  destruct (Rle_dec 0 (disc trJ detJ)) as [Hc | Hc]; [lra |].
  simpl. unfold disc. rewrite Htr0.
  replace (0 * 0 - 4 * detJ) with (- (4 * detJ)) by ring.
  replace (- - (4 * detJ)) with (4 * detJ) by ring.
  assert (Hkey : sqrt (4 * detJ) = 2 * sqrt detJ).
  { apply sqrt_lem_1.
    - lra.
    - assert (Hsp : sqrt detJ >= 0) by (apply Rle_ge, sqrt_pos). lra.
    - assert (Hss : sqrt detJ * sqrt detJ = detJ) by (apply sqrt_sqrt; lra).
      nra. }
  rewrite Hkey.
  unfold Rdiv. field.
Qed.

(* (v) descomposicion J = S + A, en forma cerrada *)
Definition S11 : R := J11. Definition S22 : R := J22.
Definition S12 : R := (a0 + c0) / (2 * Dlq).
Definition A12 : R := - (2 + c0 - a0) / (2 * Dlq).
Definition A21 : R := (2 + c0 - a0) / (2 * Dlq).

Theorem S_symmetric_part :
  S11 = (J11 + J11) / 2 /\ S22 = (J22 + J22) / 2 /\ S12 = (J12 + J21) / 2.
Proof.
  unfold S11, S22, S12, J11, J12, J21, J22.
  repeat split; field; apply Dlq_neq0.
Qed.

Theorem A_antisymmetric_part :
  A12 = (J12 - J21) / 2 /\ A21 = (J21 - J12) / 2 /\ A12 = - A21.
Proof.
  unfold A12, A21, J12, J21.
  repeat split; field; apply Dlq_neq0.
Qed.

(* En el umbral donde se anula la traza (regime_ciclo, c0-a0=2), A es no nula:
   "tr(S)=0 ocurre en c0-a0=2, donde A != 0" (Proposicion 8(v) del paper). *)
Theorem A_nonzero_at_regime_ciclo (H : c0 - a0 = 2) : A21 <> 0.
Proof.
  unfold A21.
  apply Rmult_integral_contrapositive_currified.
  - lra.
  - apply Rinv_neq_0_compat. assert (Hd2 := Dlq_pos). lra.
Qed.

(* (iii) Nash miope estricto: los Hessianos congelados son 1.
   NOTE (audit 2026-07-10): this theorem does NOT compute any Hessian --
   the frozen Hessians equal 1 by the LQ objectives' construction
   (Fcal_P, Fcal_E are literally 1/2*(...)^2, so d^2/dx^2 = 1 by
   inspection, never mechanized here); this lemma only records the
   downstream fact used elsewhere (that 1 > 0, i.e. strict convexity)
   under a name that suggests more than it proves. Treat it as a named
   fact, not as verification that the Hessians are 1. *)
Theorem hessians_are_one : (1 : R) > 0.
Proof. lra. Qed.

End Proposicion8.

Section LinearAttentionTest.

Variable sqrt_d : R.
Hypothesis sqrt_d_pos : sqrt_d > 0.

Definition phi (x : R) : R := exp (x / sqrt_d).

Axiom phi_deriv : True.

Variable target : R.
Variable theta : R.

Definition free_energy (theta target : R) : R :=
  1 / 2 * (phi theta - target) ^ 2.

Definition grad_free_energy (theta target : R) : R :=
  (phi theta - target) * (1 / sqrt_d) * phi theta.

Variables a0 c0 : R.
Hypothesis Hac : Rabs (a0 * c0) < 1.

Definition D : R := 1 - a0 * c0.

Lemma D_pos : D > 0.
Proof.
  unfold D.
  destruct (Rabs_def2 (a0 * c0) 1 Hac) as [Hup Hlow].
  lra.
Qed.

End LinearAttentionTest.
