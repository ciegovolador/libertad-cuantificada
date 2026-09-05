(**********************************************************************)
(* Closing the derivative-bound -> global-Lipschitz gap for the        *)
(* relaxation ("Opción C") map, for the paper's own N=2 worked example.*)
(*                                                                     *)
(* Corresponds to:                                                     *)
(*   sources/puente-energia-hopfield-inestabilidad-punto-fijo.md, §5,   *)
(*   "Opción C: relajación, no reemplazo ni residual crudo" and the     *)
(* companion file RelaxationContraction.v (2026-07-26).                *)
(*                                                                     *)
(* Context / the gap this file closes. RelaxationContraction.v proves  *)
(* a DERIVATIVE-LEVEL bound only: dG(p) := (1-eta) + eta*dbattn(p)     *)
(* satisfies |dG(p)| <= 1 - eta*(1 - |V+-V-|/(2T)) < 1 for every p,     *)
(* where dbattn is GIVEN as a closed-form expression, not connected to *)
(* Coq's differentiability machinery -- explicitly disclosed there as  *)
(* "not mechanized in Coq in this file". That leaves open whether the  *)
(* pointwise derivative bound actually forces G itself to be a global  *)
(* Lipschitz contraction, |G(p)-G(q)| <= k*|p-q| for the SAME constant *)
(* k, for ALL p,q -- the fact Banach's fixed-point theorem needs.      *)
(*                                                                     *)
(* PATH TAKEN: Path A (mechanize differentiability), not Path B        *)
(* (algebraic sinh/cosh bound). An algebraic route was investigated    *)
(* first: |tanh a - tanh b| <= |a-b| reduces, via the tanh subtraction *)
(* formula, to sinh(z) <= |z|*cosh(a)*cosh(b) (verified numerically    *)
(* True), which itself reduces via the half-angle identity to          *)
(* tanh(x) <= x for x >= 0, which in turn reduces to                   *)
(* exp(2x) <= (1+x)/(1-x) on [0,1) -- a genuine transcendental          *)
(* inequality with no shortcut found that avoids either calculus or a  *)
(* logarithm (and this project's stdlib is missing `ln_le`, per        *)
(* existing project memory). Path A turned out to be the SHORTER route *)
(* once it was confirmed that Coq.Reals ships every needed primitive:  *)
(* `derivable_pt_lim_exp`, `_comp`, `_plus`, `_minus`, `_div`, `_scal`, *)
(* `_const`, `_id`, `_ext`, and the Lagrange-form mean value theorem    *)
(* `MVT_cor2` (confirmed present via `Check` against the compiled      *)
(* coq-reals.vo files under jsCoq's package, since no native coqc/opam *)
(* is installed in this environment to grep .v source directly).       *)
(*                                                                     *)
(* What is proved:                                                     *)
(*  - `mytanh_derivable`: mytanh IS differentiable at every point, with*)
(*    derivative EXACTLY `1 - mytanh y * mytanh y` -- derived from      *)
(*    scratch via the exp chain rule (derivable_pt_lim_exp composed     *)
(*    through negation, then the quotient rule). This is the first     *)
(*    place in this codebase mytanh's derivative is connected to real  *)
(*    differentiability, rather than taken as a given closed form      *)
(*    (contrast AttentionNonExpansive.v and RelaxationContraction.v's   *)
(*    own headers, which both disclose NOT doing this).                *)
(*  - `battn_derivable`, `G_derivable`: chain/sum/scal rules lifting    *)
(*    that fact through p/T, through battn, and through the relaxation  *)
(*    map G, landing EXACTLY on the closed forms `dbattn` and `dG`      *)
(*    already defined in RelaxationContraction.v (reused unchanged,    *)
(*    not redefined) -- i.e. this file proves those closed forms really*)
(*    ARE the derivatives, not just plausible-looking expressions.      *)
(*  - `G_lipschitz_ordered` / `G_global_lipschitz`: applying MVT_cor2   *)
(*    to G with the now-verified derivative dG, then invoking the       *)
(*    already-proved uniform bound `dG_contraction` (RelaxationContrac- *)
(*    tion.v) at the MVT witness point, gives                           *)
(*      |G(p) - G(q)| <= (1 - eta*(1 - |V+-V-|/(2T))) * |p - q|         *)
(*    for ALL p, q : R (not just infinitesimally) -- the exact SAME     *)
(*    constant as `dG_contraction`, now a genuine global Lipschitz      *)
(*    bound. This is precisely what Banach's fixed-point theorem needs.*)
(*  - `G_iterate_geometric_bound`: rather than invoke a generic Banach  *)
(*    fixed-point theorem (not present in this project's Coq base), the*)
(*    geometric convergence of the iteration G^n(p0) -> 0 is proved     *)
(*    directly by induction on n, using `G_global_lipschitz` plus the   *)
(*    centered fixed point `G(0) = 0` (`G_fixed_point_at_zero`, reused  *)
(*    from RelaxationContraction.v): |G^n(p0)| <= k^n * |p0| for every  *)
(*    n, where k = 1 - eta*(1 - |V+-V-|/(2T)) < 1. This is the concrete *)
(*    "the iteration converges geometrically to the unique fixed point" *)
(*    conclusion the paper's Opción C candidate needed -- now fully     *)
(*    machine-checked, no remaining calculus taken as given for this    *)
(*    specific N=2 instance.                                            *)
(*                                                                     *)
(* What is still NOT mechanized: existence/uniqueness of the fixed      *)
(* point via a fully generic Banach fixed-point theorem over an         *)
(* arbitrary complete metric space (this file only needs, and only      *)
(* proves, the R, centered-at-0 instance actually used by the paper's   *)
(* worked example -- a generic Banach theorem is not present in this    *)
(* project's Coq base and was out of scope here). Uniqueness of the     *)
(* fixed point itself (not just convergence to 0) is an easy corollary  *)
(* of `G_global_lipschitz` (any two fixed points p1=G p1, p2=G p2 give  *)
(* |p1-p2| <= k*|p1-p2| with k<1, forcing p1=p2) but is not separately  *)
(* stated as a theorem here since it was not requested and G_iterate_   *)
(* geometric_bound already gives the sharper, constructive statement.  *)
(*                                                                     *)
(* Verification status: COMPILES CLEAN via ./check.sh, 0 Admitted,     *)
(* 2026-07-26.                                                          *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.RelaxationContraction.
Open Scope R_scope.

Section RelaxationGlobalContraction.

Variable Vplus Vminus T eta : R.
Hypothesis HT : T > 0.
Hypothesis Heta_lo : eta > 0.
Hypothesis Heta_hi : eta <= 1.
Hypothesis Hstrict : Rabs (Vplus - Vminus) < 2 * T.

Lemma denom_pos (y : R) : exp y + exp (-y) > 0.
Proof.
  pose proof (exp_pos y) as H1. pose proof (exp_pos (-y)) as H2. lra.
Qed.

(* mytanh IS differentiable at every point, with derivative exactly    *)
(* 1 - mytanh y * mytanh y -- derived from scratch via the exp chain   *)
(* rule (not taken as given, unlike every other file in this codebase  *)
(* that uses mytanh/battn's derivative). *)
Lemma mytanh_derivable (y : R) :
  derivable_pt_lim mytanh y (1 - mytanh y * mytanh y).
Proof.
  assert (Hexp_neg : derivable_pt_lim (fun x => exp (-x)) y (- exp (-y))).
  { assert (H1 : derivable_pt_lim (fun x => -x) y (-1)).
    { apply derivable_pt_lim_opp. apply derivable_pt_lim_id. }
    pose proof (derivable_pt_lim_comp (fun x => -x) exp y (-1) (exp (-y))
                  H1 (derivable_pt_lim_exp (-y))) as Hc.
    assert (Heq : exp (-y) * -1 = - exp (-y)) by ring.
    rewrite Heq in Hc. exact Hc. }
  assert (HN : derivable_pt_lim (fun x => exp x - exp (-x)) y (exp y + exp (-y))).
  { pose proof (derivable_pt_lim_minus exp (fun x => exp (-x)) y (exp y) (- exp (-y))
                  (derivable_pt_lim_exp y) Hexp_neg) as H.
    assert (Heq : exp y - - exp (-y) = exp y + exp (-y)) by ring.
    rewrite Heq in H. exact H. }
  assert (HD : derivable_pt_lim (fun x => exp x + exp (-x)) y (exp y - exp (-y))).
  { pose proof (derivable_pt_lim_plus exp (fun x => exp (-x)) y (exp y) (- exp (-y))
                  (derivable_pt_lim_exp y) Hexp_neg) as H.
    assert (Heq : exp y + - exp (-y) = exp y - exp (-y)) by ring.
    rewrite Heq in H. exact H. }
  assert (Hnz : exp y + exp (-y) <> 0) by (pose proof (denom_pos y); lra).
  pose proof (derivable_pt_lim_div (fun x => exp x - exp (-x)) (fun x => exp x + exp (-x))
                y (exp y + exp (-y)) (exp y - exp (-y)) HN HD Hnz) as Hdiv.
  cbv beta in Hdiv.
  assert (Heq2 :
    ((exp y + exp (-y)) * (exp y + exp (-y)) - (exp y - exp (-y)) * (exp y - exp (-y)))
      / Rsqr (exp y + exp (-y))
    = 1 - mytanh y * mytanh y).
  { unfold Rsqr, mytanh. field. exact Hnz. }
  rewrite Heq2 in Hdiv.
  exact Hdiv.
Qed.

(* battn's derivative (chain rule through p/T) lands exactly on the    *)
(* closed form `dbattn` already defined in RelaxationContraction.v --  *)
(* i.e. dbattn REALLY IS battn's derivative, not just a plausible bound.*)
Lemma battn_derivable (p : R) :
  derivable_pt_lim (battn Vplus Vminus T) p (dbattn Vplus Vminus T p).
Proof.
  assert (Hinner : derivable_pt_lim (fun x => x / T) p (1 / T)).
  { assert (H1 : derivable_pt_lim (fun x => (1/T) * x) p (1/T * 1)).
    { apply derivable_pt_lim_scal. apply derivable_pt_lim_id. }
    assert (Heq1 : 1/T * 1 = 1/T) by ring.
    rewrite Heq1 in H1.
    apply derivable_pt_lim_ext with (f := fun x => (1/T) * x).
    - intro z. unfold Rdiv. ring.
    - exact H1. }
  pose proof (derivable_pt_lim_comp (fun x => x/T) mytanh p (1/T)
                (1 - mytanh (p/T) * mytanh (p/T)) Hinner (mytanh_derivable (p/T))) as Hcomp.
  assert (Hscal : derivable_pt_lim (fun x => (Vplus-Vminus)/2 * mytanh (x/T)) p
                    ((Vplus-Vminus)/2 * ((1 - mytanh (p/T) * mytanh (p/T)) * (1/T)))).
  { apply derivable_pt_lim_scal. exact Hcomp. }
  assert (Hconst : derivable_pt_lim (fun _ : R => (Vplus+Vminus)/2) p 0).
  { apply derivable_pt_lim_const. }
  pose proof (derivable_pt_lim_plus (fun _ : R => (Vplus+Vminus)/2)
                (fun x => (Vplus-Vminus)/2 * mytanh (x/T)) p 0
                ((Vplus-Vminus)/2 * ((1 - mytanh (p/T) * mytanh (p/T)) * (1/T)))
                Hconst Hscal) as Hsum.
  assert (Heq2 : 0 + (Vplus-Vminus)/2 * ((1 - mytanh (p/T) * mytanh (p/T)) * (1/T))
               = dbattn Vplus Vminus T p).
  { unfold dbattn. field. lra. }
  rewrite Heq2 in Hsum.
  unfold battn.
  exact Hsum.
Qed.

(* G's derivative lands exactly on the closed form `dG` already defined*)
(* in RelaxationContraction.v -- so `dG_contraction` there really is a *)
(* bound on G's actual derivative. *)
Lemma G_derivable (p : R) :
  derivable_pt_lim (G Vplus Vminus T eta) p (dG Vplus Vminus T eta p).
Proof.
  assert (Hid : derivable_pt_lim (fun x : R => (1-eta) * x) p ((1-eta) * 1)).
  { apply derivable_pt_lim_scal. apply derivable_pt_lim_id. }
  assert (Heq1 : (1-eta) * 1 = 1 - eta) by ring.
  rewrite Heq1 in Hid.
  assert (Hb : derivable_pt_lim (fun x => eta * battn Vplus Vminus T x) p
                 (eta * dbattn Vplus Vminus T p)).
  { apply derivable_pt_lim_scal. apply battn_derivable. }
  pose proof (derivable_pt_lim_plus (fun x : R => (1-eta) * x)
                (fun x => eta * battn Vplus Vminus T x) p (1-eta)
                (eta * dbattn Vplus Vminus T p) Hid Hb) as Hsum.
  unfold G, dG.
  exact Hsum.
Qed.

(* Ordered Lagrange-form Lipschitz bound: MVT_cor2 applied to G with   *)
(* its now-verified derivative dG, then dG_contraction (already proved *)
(* in RelaxationContraction.v) bounding the MVT witness point. *)
Lemma G_lipschitz_ordered (a b : R) (Hab : a < b) :
  Rabs (G Vplus Vminus T eta b - G Vplus Vminus T eta a)
    <= (1 - eta * (1 - Rabs (Vplus - Vminus) / (2 * T))) * (b - a).
Proof.
  destruct (MVT_cor2 (G Vplus Vminus T eta) (dG Vplus Vminus T eta) a b Hab
              (fun c _ => G_derivable c)) as [c [Hval Hrange]].
  rewrite Hval, Rabs_mult.
  pose proof (dG_contraction Vplus Vminus T eta HT Heta_lo Heta_hi c) as Hb.
  rewrite (Rabs_right (b - a)) by lra.
  apply Rmult_le_compat_r; [lra | exact Hb].
Qed.

(* Headline: the pointwise derivative bound from RelaxationContraction.v*)
(* really does force G to be a GLOBAL Lipschitz contraction, for the    *)
(* SAME constant, for all p, q -- not just infinitesimally. This is     *)
(* exactly the fact Banach's fixed-point theorem needs, and it was NOT  *)
(* previously established (RelaxationContraction.v explicitly disclosed*)
(* leaving this step "not mechanized"). *)
Theorem G_global_lipschitz (p q : R) :
  Rabs (G Vplus Vminus T eta p - G Vplus Vminus T eta q)
    <= (1 - eta * (1 - Rabs (Vplus - Vminus) / (2 * T))) * Rabs (p - q).
Proof.
  destruct (Rtotal_order p q) as [Hlt | [Heqpq | Hgt]].
  - assert (Hb := G_lipschitz_ordered p q Hlt).
    assert (Hs1 : Rabs (G Vplus Vminus T eta p - G Vplus Vminus T eta q)
                = Rabs (G Vplus Vminus T eta q - G Vplus Vminus T eta p)).
    { rewrite <- Rabs_Ropp. f_equal. ring. }
    assert (Hs2 : Rabs (p - q) = q - p).
    { rewrite <- Rabs_Ropp. assert (He : -(p - q) = q - p) by ring.
      rewrite He. apply Rabs_right. lra. }
    rewrite Hs1, Hs2. exact Hb.
  - subst q.
    assert (Hpp : G Vplus Vminus T eta p - G Vplus Vminus T eta p = 0) by ring.
    assert (Hqq : p - p = 0) by ring.
    rewrite Hpp, Hqq, Rabs_R0. lra.
  - assert (Hb := G_lipschitz_ordered q p Hgt).
    assert (Hs2 : Rabs (p - q) = p - q) by (apply Rabs_right; lra).
    rewrite Hs2. exact Hb.
Qed.

(* Bonus: the concrete conclusion the paper's Opción C candidate needed*)
(* -- geometric convergence of the iteration to the centered fixed     *)
(* point, proved directly by induction (no generic Banach fixed-point  *)
(* theorem is available in this project's Coq base, so this is proved  *)
(* from scratch for the R / centered-at-0 instance actually in use,    *)
(* rather than invoked from a general theorem). *)
Fixpoint Giter (n : nat) (p : R) : R :=
  match n with
  | O => p
  | S n' => G Vplus Vminus T eta (Giter n' p)
  end.

Theorem G_iterate_geometric_bound (Hcenter : Vplus = - Vminus) (p0 : R) (n : nat) :
  Rabs (Giter n p0) <= (1 - eta * (1 - Rabs (Vplus - Vminus) / (2 * T))) ^ n * Rabs p0.
Proof.
  induction n as [| n IH].
  - simpl. lra.
  - simpl. rewrite Rmult_assoc.
    assert (Hfix : G Vplus Vminus T eta 0 = 0)
      by (apply G_fixed_point_at_zero; [exact HT | exact Heta_hi | exact Hcenter]).
    assert (Hstep : Rabs (G Vplus Vminus T eta (Giter n p0))
                  <= (1 - eta * (1 - Rabs (Vplus - Vminus) / (2 * T))) * Rabs (Giter n p0)).
    { assert (H := G_global_lipschitz (Giter n p0) 0).
      rewrite Hfix in H.
      assert (Heq : Giter n p0 - 0 = Giter n p0) by ring.
      rewrite Heq in H.
      assert (Heq2 : G Vplus Vminus T eta (Giter n p0) - 0
                    = G Vplus Vminus T eta (Giter n p0)) by ring.
      rewrite Heq2 in H.
      exact H. }
    assert (Hk_nonneg : 0 <= 1 - eta * (1 - Rabs (Vplus - Vminus) / (2 * T))).
    { assert (Hle1 : Rabs (Vplus - Vminus) / (2*T) < 1).
      { assert (Hinv2T : 0 < / (2*T)) by (apply Rinv_0_lt_compat; lra).
        assert (Hmul : Rabs (Vplus - Vminus) * / (2*T) < (2*T) * / (2*T)).
        { apply Rmult_lt_compat_r; [exact Hinv2T | exact Hstrict]. }
        assert (Hrr : (2*T) * / (2*T) = 1) by (apply Rinv_r; lra).
        unfold Rdiv. rewrite Hrr in Hmul. exact Hmul. }
      assert (HB_nonneg : 0 <= Rabs (Vplus - Vminus) / (2*T)).
      { unfold Rdiv. apply Rmult_le_pos; [apply Rabs_pos | left; apply Rinv_0_lt_compat; lra]. }
      assert (Hstep1 : eta * (1 - Rabs (Vplus - Vminus) / (2*T))
                      <= 1 * (1 - Rabs (Vplus - Vminus) / (2*T))).
      { apply Rmult_le_compat_r; [lra | exact Heta_hi]. }
      assert (Hstep2 : 1 * (1 - Rabs (Vplus - Vminus) / (2*T))
                      = 1 - Rabs (Vplus - Vminus) / (2*T)) by ring.
      rewrite Hstep2 in Hstep1.
      lra. }
    apply Rle_trans with
      ((1 - eta * (1 - Rabs (Vplus - Vminus) / (2 * T))) * Rabs (Giter n p0)).
    + exact Hstep.
    + apply Rmult_le_compat_l; [exact Hk_nonneg |].
      apply IH.
Qed.

End RelaxationGlobalContraction.
