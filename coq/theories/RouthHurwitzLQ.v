(**********************************************************************)
(* Routh-Hurwitz 2x2 — shared preamble for SlowRuleGameLQ and           *)
(* LinearAttention                                                      *)
(*                                                                     *)
(* Extracted to its own file so both consumers share this ~200-line    *)
(* block of algebraic lemmas + the 2x2 Routh-Hurwitz criterion.        *)
(*                                                                     *)
(* jsCoq note: the WASM backend does not support -Q / Add LoadPath,    *)
(* so cross-file Require Import only works when a .coq-pkg bundle is   *)
(* loaded.  The build pipeline (analysis/build_coq_pkg.py) compiles    *)
(* this file with native coqc and packages the .vo into                *)
(* coq-pkgs/libertad.coq-pkg.  Without that bundle, the consumers      *)
(* are self-contained via fallback in build_coq_web.py.                *)
(**********************************************************************)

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

(* (Antes: `Axiom Fact5_Borkar_two_time_scale_NOTE : True.` -- un marcador no-op
   sin uso que aparecia en `Print Assumptions` como si fuera una suposicion.
   Degradado a comentario en la auditoria contraria del 2026-09-05; el contenido
   honesto de Hecho 5 es el parrafo de abajo, que no cambia.) *)

(*
  Imported result — not proved here. Honest content of Hecho 5 (Borkar 1997;
  Borkar 2008, cap. 6): a convergence theorem for stochastic approximation
  with decreasing step sizes and martingale noise. Reproducing it faithfully
  would need a probability/stochastic-processes library this toolchain does
  not have. Kept as a named marker recording where the paper's Hecho 5 is
  *imported*, matching the paper's own accounting (Apendice F.7-F.11 vs the
  open items of
   Apendice D/E: Hecho 5 is explicitly excluded there too). *)
