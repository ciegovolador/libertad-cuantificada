(**********************************************************************)
(* GradientTiedReadUniqueness.v                                       *)
(*                                                                     *)
(* WASM-portable (no mathcomp) port of                                *)
(* coq/theories_native/SymmetricRankOneSpan.v, which mechanizes        *)
(* Observacion 6bis of manuscript/paper.md (Sec 4.5.10): the fast      *)
(* layer b is a gradient field (for every realizable environment) iff  *)
(* A = c * Wq^T for a unique scalar c.                                 *)
(*                                                                     *)
(* Scope decision, stated up front: the invertibility of Wq is taken   *)
(* as an explicit two-sided-inverse WITNESS on transp(Wq) (WqTinv,     *)
(* with transp(Wq) * WqTinv = Id and WqTinv * transp(Wq) = Id) rather  *)
(* than derived from a rank hypothesis.  For a square matrix these are *)
(* exactly equivalent -- no generality is lost -- but deriving rank = n *)
(* implies invertible from scratch needs a rank/SVD library this       *)
(* project's WASM build does not have (same gap RankOnePrimitives.v's  *)
(* own header documents for rank).  Concretely: rank(Wq) = n gives     *)
(* such a WqTinv by the usual linear-algebra fact; that step is left   *)
(* to the reader / to theories_native's mathcomp version, exactly as   *)
(* theories_native/SymmetricRankOneSpan.v itself documents for its own *)
(* rank hypothesis.                                                    *)
(*                                                                     *)
(* Everything else -- the u u^T spans Sym(d) step (reused directly     *)
(* from RankOnePrimitives.v's outer_squares_span_sym), the parallel-   *)
(* factors step (RankOnePrimitives.v's outer_sym_parallel), and the    *)
(* all-eigenvectors-implies-scalar step -- is proved from scratch here,*)
(* mirroring theories_native/SymmetricRankOneSpan.v's argument shape,  *)
(* re-derived in the sum_f_R0 idiom instead of mathcomp's bigop/matrix *)
(* algebra.                                                            *)
(*                                                                     *)
(* Verification: run                                                  *)
(* `./coq/check.sh theories/GradientTiedReadUniqueness.v`.             *)
(**********************************************************************)

Require Import Reals Lra Lia Arith.
Require Import Libertad.RankOnePrimitives.
Open Scope R_scope.

(* ================================================================== *)
(* 0. Helpers built on RankOnePrimitives: identity matrix, matrix-     *)
(*    matrix / matrix-vector composition, and small transport lemmas.  *)
(*    Kept local to this file so RankOnePrimitives.v itself stays      *)
(*    exactly the targeted kit its own header describes.               *)
(* ================================================================== *)

Lemma sum_f_R0_minus (f g : nat -> R) (k : nat) :
  sum_f_R0 (fun i => f i - g i) k = sum_f_R0 f k - sum_f_R0 g k.
Proof.
  induction k as [|k IH]; simpl; [ring | rewrite IH; ring].
Qed.

Lemma delta_sym (i k : nat) : delta i k = delta k i.
Proof.
  unfold delta.
  destruct (Nat.eq_dec k i) as [Heq1 | Hne1]; destruct (Nat.eq_dec i k) as [Heq2 | Hne2];
    try reflexivity; exfalso; lia.
Qed.

Lemma mmul_id_l (n : nat) (M : Mat) : Meq n (mmul n delta M) M.
Proof.
  intros i j Hi Hj. unfold mmul.
  apply (sum_delta (fun k => M k j) i n Hi).
Qed.

Lemma mmul_id_r (n : nat) (M : Mat) : Meq n (mmul n M delta) M.
Proof.
  intros i j Hi Hj. unfold mmul.
  transitivity (sum_f_R0 (fun k => delta j k * M i k) n).
  - apply sum_f_R0_ext. intros k _. rewrite (delta_sym k j). ring.
  - apply sum_delta. exact Hj.
Qed.

Lemma mmul_assoc (n : nat) (M P Q : Mat) :
  Meq n (mmul n (mmul n M P) Q) (mmul n M (mmul n P Q)).
Proof.
  intros i j Hi Hj. unfold mmul.
  transitivity (sum_f_R0 (fun k => sum_f_R0 (fun l => M i l * P l k) n * Q k j) n).
  - apply sum_f_R0_ext. intros k _. reflexivity.
  - transitivity (sum_f_R0 (fun k => sum_f_R0 (fun l => M i l * P l k * Q k j) n) n).
    + apply sum_f_R0_ext. intros k _. symmetry. apply sum_f_R0_scal_r.
    + transitivity (sum_f_R0 (fun l => sum_f_R0 (fun k => M i l * P l k * Q k j) n) n).
      * apply sum_f_R0_swap.
      * apply sum_f_R0_ext. intros l _.
        transitivity (sum_f_R0 (fun k => M i l * (P l k * Q k j)) n).
        -- apply sum_f_R0_ext. intros k _. ring.
        -- apply sum_f_R0_scal_l.
Qed.

Lemma mvec_compose (n : nat) (M P : Mat) (u : Vec) (i : nat) :
  mvec n M (mvec n P u) i = mvec n (mmul n M P) u i.
Proof.
  unfold mvec, mmul.
  transitivity (sum_f_R0 (fun k => sum_f_R0 (fun l => M i k * (P k l * u l)) n) n).
  - apply sum_f_R0_ext. intros k _. symmetry. apply sum_f_R0_scal_l.
  - transitivity (sum_f_R0 (fun l => sum_f_R0 (fun k => M i k * (P k l * u l)) n) n).
    + apply sum_f_R0_swap.
    + apply sum_f_R0_ext. intros l _.
      transitivity (sum_f_R0 (fun k => M i k * P k l * u l) n).
      * apply sum_f_R0_ext. intros k _. ring.
      * apply sum_f_R0_scal_r.
Qed.

Lemma mvec_ext (n : nat) (M M' : Mat) (H : Meq n M M') (u : Vec) (i : nat) :
  (i <= n)%nat -> mvec n M u i = mvec n M' u i.
Proof.
  intro Hi. unfold mvec. apply sum_f_R0_ext. intros k Hk. rewrite (H i k Hi Hk). reflexivity.
Qed.

Lemma mvec_id (n : nat) (v : Vec) (i : nat) : (i <= n)%nat -> mvec n delta v i = v i.
Proof. intro Hi. unfold mvec. apply sum_delta. exact Hi. Qed.

Lemma mvec_delta (n : nat) (M : Mat) (i j : nat) :
  (j <= n)%nat -> mvec n M (delta j) i = M i j.
Proof.
  intro Hj. unfold mvec.
  transitivity (sum_f_R0 (fun k => delta j k * M i k) n).
  - apply sum_f_R0_ext. intros k _. ring.
  - apply sum_delta. exact Hj.
Qed.

Lemma mvec_mscale (n : nat) (c : R) (M : Mat) (u : Vec) (i : nat) :
  mvec n (mscale c M) u i = c * mvec n M u i.
Proof.
  unfold mvec, mscale.
  transitivity (sum_f_R0 (fun k => c * (M i k * u k)) n).
  - apply sum_f_R0_ext. intros k _. ring.
  - apply sum_f_R0_scal_l.
Qed.

Lemma delta_nonzero (n j : nat) : (j <= n)%nat -> vnonzero n (delta j).
Proof.
  intro Hj. exists j. split; [exact Hj |].
  rewrite delta_diag. intro Heq. lra.
Qed.

Lemma delta_pair_nonzero (n i j : nat) :
  (i <= n)%nat -> i <> j -> vnonzero n (fun k => delta i k + delta j k).
Proof.
  intros Hi Hne. exists i. split; [exact Hi |].
  rewrite delta_diag, (delta_offdiag j i Hne). intro Heq. lra.
Qed.

Lemma mmul_scale_delta_l (n : nat) (c : R) (M : Mat) :
  Meq n (mmul n (mscale c delta) M) (mscale c M).
Proof.
  intros i j Hi Hj. unfold mmul, mscale.
  transitivity (sum_f_R0 (fun k => c * (delta i k * M k j)) n).
  - apply sum_f_R0_ext. intros k _. ring.
  - rewrite sum_f_R0_scal_l. rewrite (sum_delta (fun k => M k j) i n Hi). reflexivity.
Qed.

Lemma mmul_mscale_l (n : nat) (c : R) (M P : Mat) :
  Meq n (mmul n (mscale c M) P) (mscale c (mmul n M P)).
Proof.
  intros i j Hi Hj. unfold mmul, mscale.
  transitivity (sum_f_R0 (fun k => c * (M i k * P k j)) n).
  - apply sum_f_R0_ext. intros k _. ring.
  - apply sum_f_R0_scal_l.
Qed.

Lemma outer_ext_r (n : nat) (x y y' : Vec) (H : forall j, (j <= n)%nat -> y j = y' j) :
  Meq n (outer x y) (outer x y').
Proof. intros i j Hi Hj. unfold outer. rewrite (H j Hj). reflexivity. Qed.

Lemma Msym_transport (n : nat) (M M' : Mat) (H : Meq n M M') (Hs : Msym n M) :
  Msym n M'.
Proof.
  intros i j Hi Hj.
  rewrite <- (H i j Hi Hj), <- (H j i Hj Hi). apply Hs; assumption.
Qed.

(* ================================================================== *)
(* 1. All vectors eigen ==> scalar multiple of the identity            *)
(*    (the "standard linearity-over-independent-pairs argument" of     *)
(*    virtud-condiciones-como-capacidad.md 1.3;                        *)
(*    theories_native/SymmetricRankOneSpan.v:156-206)                  *)
(* ================================================================== *)

Theorem all_vectors_eigen_scalar (n : nat) (P : Mat)
  (H : forall v : Vec, vnonzero n v ->
         exists c : R, forall i, (i <= n)%nat -> mvec n P v i = c * v i) :
  exists c : R, Meq n P (mscale c delta).
Proof.
  assert (off : forall i j, (i <= n)%nat -> (j <= n)%nat -> i <> j -> P i j = 0).
  { intros i j Hi Hj Hne.
    destruct (H (delta j) (delta_nonzero n j Hj)) as [c Hc].
    specialize (Hc i Hi). rewrite (mvec_delta n P i j Hj) in Hc.
    rewrite Hc, (delta_offdiag j i Hne). ring. }
  assert (diag_eq : forall i j, (i <= n)%nat -> (j <= n)%nat -> i <> j ->
            P i i = P j j).
  { intros i j Hi Hj Hne.
    assert (Hne' : j <> i) by (intro Heq; apply Hne; symmetry; exact Heq).
    destruct (H (fun k => delta i k + delta j k) (delta_pair_nonzero n i j Hi Hne))
      as [c Hc].
    assert (Hci := Hc i Hi). assert (Hcj := Hc j Hj).
    rewrite (mvec_add n P (delta i) (delta j) i),
            (mvec_delta n P i i Hi), (mvec_delta n P i j Hj), (off i j Hi Hj Hne),
            delta_diag, (delta_offdiag j i Hne)
      in Hci.
    rewrite (mvec_add n P (delta i) (delta j) j),
            (mvec_delta n P j i Hi), (mvec_delta n P j j Hj), (off j i Hj Hi Hne'),
            delta_diag, (delta_offdiag i j Hne')
      in Hcj.
    lra. }
  exists (P 0%nat 0%nat).
  intros i j Hi Hj. unfold mscale.
  destruct (Nat.eq_dec i j) as [Heq | Hne].
  - subst j. rewrite delta_diag, Rmult_1_r.
    destruct (Nat.eq_dec i 0%nat) as [Hi0 | Hi0].
    + subst i. reflexivity.
    + apply diag_eq; [exact Hi | exact (Nat.le_0_l n) | exact Hi0].
  - rewrite (delta_offdiag i j (fun Heq => Hne (eq_sym Heq))), Rmult_0_r.
    apply off; assumption.
Qed.

(* ================================================================== *)
(* 2. Observacion 6bis: the bi-conditional and the uniqueness of c     *)
(*    (theories_native/SymmetricRankOneSpan.v:210-338)                 *)
(* ================================================================== *)

Section Obs6bis.

Variable n : nat.
Variable A Wq WqTinv : Mat.

(* Scope decision from the header: WqTinv is a two-sided inverse of    *)
(* transp Wq, taken as a hypothesis rather than derived from rank.     *)
Hypothesis WqTinv_l : Meq n (mmul n (transp Wq) WqTinv) delta.
Hypothesis WqTinv_r : Meq n (mmul n WqTinv (transp Wq)) delta.

Definition Kdiff (p q : nat) : Mat := fun r s => A p r * Wq s q - A q r * Wq s p.

Lemma pairing_Kdiff (p q : nat) (X : Mat) :
  pairing n (Kdiff p q) X
  = mmul n (mmul n A X) Wq p q - mmul n (mmul n A X) Wq q p.
Proof.
  unfold pairing, Kdiff, mmul.
  transitivity
    ( sum_f_R0 (fun r => sum_f_R0 (fun s => A p r * Wq s q * X r s) n) n
    - sum_f_R0 (fun r => sum_f_R0 (fun s => A q r * Wq s p * X r s) n) n ).
  - rewrite <- sum_f_R0_minus.
    apply sum_f_R0_ext. intros r _.
    rewrite <- sum_f_R0_minus.
    apply sum_f_R0_ext. intros s _. ring.
  - assert (E1 : sum_f_R0 (fun r => sum_f_R0 (fun s => A p r * Wq s q * X r s) n) n
                 = sum_f_R0 (fun s => sum_f_R0 (fun r => A p r * X r s) n * Wq s q) n).
    { rewrite (sum_f_R0_swap (fun r s => A p r * Wq s q * X r s) n n).
      apply sum_f_R0_ext. intros s _.
      transitivity (sum_f_R0 (fun r => A p r * X r s * Wq s q) n).
      - apply sum_f_R0_ext. intros r _. ring.
      - apply sum_f_R0_scal_r. }
    assert (E2 : sum_f_R0 (fun r => sum_f_R0 (fun s => A q r * Wq s p * X r s) n) n
                 = sum_f_R0 (fun s => sum_f_R0 (fun r => A q r * X r s) n * Wq s p) n).
    { rewrite (sum_f_R0_swap (fun r s => A q r * Wq s p * X r s) n n).
      apply sum_f_R0_ext. intros s _.
      transitivity (sum_f_R0 (fun r => A q r * X r s * Wq s p) n).
      - apply sum_f_R0_ext. intros r _. ring.
      - apply sum_f_R0_scal_r. }
    rewrite E1, E2. reflexivity.
Qed.

(* The spanning payoff, independent of any invertibility of Wq: the    *)
(* symmetry of A (u u^T) Wq for every u extends, on its own, to every   *)
(* symmetric Sigma -- exactly the basta que las Sigma_C realizables     *)
(* generen Sym(d) condition from the adversarial check cited in the     *)
(* paper.                                                                *)
Theorem rank1_symmetry_extends_via_span
  (H : forall u : Vec,
         Meq n (transp (mmul n (mmul n A (outer u u)) Wq))
               (mmul n (mmul n A (outer u u)) Wq)) :
  forall Sigma : Mat, Msym n Sigma ->
    Meq n (transp (mmul n (mmul n A Sigma) Wq)) (mmul n (mmul n A Sigma) Wq).
Proof.
  intros Sigma Hsig i j Hi Hj.
  assert (Hrank1 : forall u : Vec, pairing n (Kdiff i j) (outer u u) = 0).
  { intro u.
    rewrite (pairing_Kdiff i j (outer u u)).
    assert (Hu := H u i j Hi Hj). unfold transp in Hu.
    lra. }
  assert (Hz := outer_squares_span_sym n (Kdiff i j) Sigma Hrank1 Hsig).
  rewrite (pairing_Kdiff i j Sigma) in Hz.
  unfold transp. lra.
Qed.

Lemma Hchain (u : Vec) :
  Meq n (mmul n (mmul n A (outer u u)) Wq)
        (outer (mvec n A u) (mvec n (transp Wq) u)).
Proof.
  apply (Meq_trans n (mmul n (mmul n A (outer u u)) Wq)
                      (mmul n (outer (mvec n A u) u) Wq)
                      (outer (mvec n A u) (mvec n (transp Wq) u))).
  - apply mmul_ext_l. apply mmul_outer_l.
  - apply mmul_outer_r.
Qed.

(* (i) => (ii): the hypothesis is symmetry of A (u u^T) Wq for every u, *)
(* i.e. every rank-1 covariance u u^T (the realizable ones, varying     *)
(* the regions {e_i}, per the paper's Observacion 6bis). *)
Theorem gradient_forces_scalar_transport
  (Hsym : forall u : Vec,
            Meq n (transp (mmul n (mmul n A (outer u u)) Wq))
                  (mmul n (mmul n A (outer u u)) Wq)) :
  exists c : R, Meq n A (mscale c (transp Wq)).
Proof.
  assert (PWq : Meq n (mmul n (mmul n A WqTinv) (transp Wq)) A).
  { apply (Meq_trans n (mmul n (mmul n A WqTinv) (transp Wq))
                        (mmul n A (mmul n WqTinv (transp Wq))) A).
    - apply mmul_assoc.
    - apply (Meq_trans n (mmul n A (mmul n WqTinv (transp Wq)))
                          (mmul n A delta) A).
      + apply mmul_ext_r. exact WqTinv_r.
      + apply mmul_id_r. }
  assert (hsym_to_msym : forall u : Vec,
            Msym n (mmul n (mmul n A (outer u u)) Wq)).
  { intros u i j Hi Hj.
    assert (H := Hsym u i j Hi Hj).
    unfold transp in H. symmetry. exact H. }
  assert (key : forall v : Vec, vnonzero n v ->
                  exists c : R, forall i, (i <= n)%nat ->
                    mvec n (mmul n A WqTinv) v i = c * v i).
  { intros v Hv.
    assert (yv : forall i, (i <= n)%nat ->
                   mvec n (transp Wq) (mvec n WqTinv v) i = v i).
    { intros i Hi.
      rewrite (mvec_compose n (transp Wq) WqTinv v i).
      rewrite (mvec_ext n (mmul n (transp Wq) WqTinv) delta WqTinv_l v i Hi).
      apply mvec_id. exact Hi. }
    assert (Hs1 : Msym n (outer (mvec n A (mvec n WqTinv v))
                                 (mvec n (transp Wq) (mvec n WqTinv v)))).
    { apply (Msym_transport n
               (mmul n (mmul n A (outer (mvec n WqTinv v) (mvec n WqTinv v))) Wq)
               (outer (mvec n A (mvec n WqTinv v))
                      (mvec n (transp Wq) (mvec n WqTinv v)))
               (Hchain (mvec n WqTinv v)) (hsym_to_msym (mvec n WqTinv v))). }
    assert (Hs : Msym n (outer (mvec n A (mvec n WqTinv v)) v)).
    { apply (Msym_transport n
               (outer (mvec n A (mvec n WqTinv v))
                      (mvec n (transp Wq) (mvec n WqTinv v)))
               (outer (mvec n A (mvec n WqTinv v)) v)
               (outer_ext_r n (mvec n A (mvec n WqTinv v))
                              (mvec n (transp Wq) (mvec n WqTinv v)) v yv)
               Hs1). }
    destruct (outer_sym_parallel n (mvec n A (mvec n WqTinv v)) v Hs Hv) as [c Hc].
    exists c. intros i Hi.
    rewrite <- (mvec_compose n A WqTinv v i).
    apply (Hc i Hi). }
  destruct (all_vectors_eigen_scalar n (mmul n A WqTinv) key) as [c Hc].
  exists c.
  apply (Meq_trans n A (mmul n (mmul n A WqTinv) (transp Wq)) (mscale c (transp Wq))).
  - apply Meq_sym. exact PWq.
  - apply (Meq_trans n (mmul n (mmul n A WqTinv) (transp Wq))
                        (mmul n (mscale c delta) (transp Wq))
                        (mscale c (transp Wq))).
    + apply mmul_ext_l. exact Hc.
    + apply mmul_scale_delta_l.
Qed.

(* (ii) => (i), via the spanning corollary above: no need to redo the  *)
(* general-Sigma algebra, only the rank-1 base case. *)
Theorem scalar_transport_gives_symmetry (c : R)
  (HA : Meq n A (mscale c (transp Wq))) :
  forall Sigma : Mat, Msym n Sigma ->
    Meq n (transp (mmul n (mmul n A Sigma) Wq)) (mmul n (mmul n A Sigma) Wq).
Proof.
  apply rank1_symmetry_extends_via_span.
  intros u i j Hi Hj.
  assert (Hchu := Hchain u).
  unfold transp.
  rewrite (Hchu j i Hj Hi), (Hchu i j Hi Hj).
  unfold outer.
  assert (Hai : mvec n A u i = c * mvec n (transp Wq) u i).
  { rewrite (mvec_ext n A (mscale c (transp Wq)) HA u i Hi). apply mvec_mscale. }
  assert (Haj : mvec n A u j = c * mvec n (transp Wq) u j).
  { rewrite (mvec_ext n A (mscale c (transp Wq)) HA u j Hj). apply mvec_mscale. }
  rewrite Hai, Haj. ring.
Qed.

(* The bi-conditional of the Observacion 6bis. *)
Theorem obs6bis_iff :
  (forall u : Vec,
     Meq n (transp (mmul n (mmul n A (outer u u)) Wq))
           (mmul n (mmul n A (outer u u)) Wq))
  <-> exists c : R, Meq n A (mscale c (transp Wq)).
Proof.
  split.
  - exact gradient_forces_scalar_transport.
  - intros [c HA] u.
    apply (scalar_transport_gives_symmetry c HA (outer u u)).
    intros i j Hi Hj. unfold outer. ring.
Qed.

(* Uniqueness of the scalar c ("para un unico escalar c"). *)
Theorem obs6bis_c_unique (c1 c2 : R) :
  Meq n (mscale c1 (transp Wq)) (mscale c2 (transp Wq)) -> c1 = c2.
Proof.
  intro Heq.
  assert (H1 : Meq n (mscale c1 delta) (mscale c2 delta)).
  { apply (Meq_trans n (mscale c1 delta) (mmul n (mscale c1 (transp Wq)) WqTinv)
                        (mscale c2 delta)).
    - apply Meq_sym.
      apply (Meq_trans n (mmul n (mscale c1 (transp Wq)) WqTinv)
                          (mscale c1 (mmul n (transp Wq) WqTinv))
                          (mscale c1 delta)).
      + apply mmul_mscale_l.
      + intros i j Hi Hj. unfold mscale. rewrite (WqTinv_l i j Hi Hj). reflexivity.
    - apply (Meq_trans n (mmul n (mscale c1 (transp Wq)) WqTinv)
                          (mmul n (mscale c2 (transp Wq)) WqTinv)
                          (mscale c2 delta)).
      + apply mmul_ext_l. exact Heq.
      + apply (Meq_trans n (mmul n (mscale c2 (transp Wq)) WqTinv)
                            (mscale c2 (mmul n (transp Wq) WqTinv))
                            (mscale c2 delta)).
        * apply mmul_mscale_l.
        * intros i j Hi Hj. unfold mscale. rewrite (WqTinv_l i j Hi Hj). reflexivity.
  }
  assert (H2 := H1 0%nat 0%nat (Nat.le_0_l n) (Nat.le_0_l n)).
  unfold mscale in H2. rewrite delta_diag in H2. lra.
Qed.

End Obs6bis.
