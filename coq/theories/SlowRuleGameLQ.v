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
Require Import Libertad.RouthHurwitzLQ.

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

(* El regimen de escape, ESPECTRALMENTE. Cerrado 2026-09-24.
   El ledger de §6.4 registraba la brecha exacta: "el lema de escape prueba
   tr J < 0, NO que ambos autovalores tengan parte real negativa". Con
   det J > 0 (detJ_pos) el signo de la parte real es el signo de la traza,
   y eso es el mismo argumento 2x2 que root_real_part_pos ya hace para el
   caso positivo, espejado. Con esto los TRES regimenes del trilema son
   enunciados espectrales, no dos espectrales y uno de traza. *)
Theorem regime_escape_spectral (H : c0 - a0 > 2) :
  Cre (root1 trJ detJ) < 0 /\ Cre (root2 trJ detJ) < 0.
Proof.
  assert (Htr : trJ < 0) by (apply regime_escape; exact H).
  assert (Hdet : detJ > 0) by apply detJ_pos.
  unfold Cre, root1, root2.
  destruct (Rle_dec 0 (disc trJ detJ)) as [Hd | Hd]; simpl.
  - assert (Hs2 : sqrt (disc trJ detJ) * sqrt (disc trJ detJ) = disc trJ detJ)
      by (apply sqrt_sqrt; lra).
    assert (Hsd : sqrt (disc trJ detJ) < - trJ).
    { apply Rsqr_incrst_0.
      - unfold Rsqr. rewrite Hs2. unfold disc.
        assert (Hid : (- trJ) * (- trJ) = trJ * trJ) by ring.
        rewrite Hid. lra.
      - apply sqrt_pos.
      - lra. }
    assert (Hsp : sqrt (disc trJ detJ) >= 0) by (apply Rle_ge, sqrt_pos).
    split; lra.
  - unfold disc in Hd. split; lra.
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
    - apply Rmult_le_pos; [lra | apply Rlt_le, detJ_pos].
    - apply Rmult_le_pos; [lra | apply sqrt_pos].
    - simpl. ring_simplify. simpl.
      replace (sqrt detJ * (sqrt detJ * 1))
         with (sqrt detJ * sqrt detJ) by ring.
      rewrite (sqrt_sqrt detJ (Rlt_le 0 detJ detJ_pos)). ring. }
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
   downstream fact used elsewhere (that 1 > 0, i.e. strict convexity).
   RENAMED (contrarian audit 2026-09-05): it used to be called
   `hessians_are_one`, which the 2026-07-10 note itself described as "a
   name that suggests more than it proves" -- the name is now what the
   statement is. The Hessian value 1 still comes from inspection, not
   from Coq. *)
Theorem strict_convexity_constant_positive : (1 : R) > 0.
Proof. lra. Qed.

End Proposicion8.
