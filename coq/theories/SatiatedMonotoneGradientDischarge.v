(**********************************************************************)
(* SatiatedMonotoneGradientDischarge.v                                 *)
(*                                                                      *)
(* The wiring step flagged as the remaining gap when                    *)
(* `SatiatedGradientMonotone.v` closed: that file proves the            *)
(* MATHEMATICAL CONTENT of `monotone_gradient`                          *)
(* (`BaillonHaddadSatiatedConvergence.v`'s `Hypothesis` for Observacion  *)
(* 11's `c>0` branch) for the real field, but in this project's own      *)
(* `nat -> R`/`dotv`/`fdg_mv` convention, not that file's `Vec`/`sdotp`/      *)
(* `svsub` one. This file builds `grad` EXPLICITLY (as a genuine          *)
(* `Vec -> Vec` function, `grad p := fdg_mv Wq^T (Cbar p) / T`, matching      *)
(* Lemma 1/Lemma 4 of sources/umbral-rapido-lento-cierre-regimen-        *)
(* saciado.md exactly, transpose and all) and discharges                 *)
(* `monotone_gradient`'s EXACT statement shape for it --                 *)
(* `sdotp n (svsub (grad x) (grad y)) (svsub x y) >= 0` for genuinely ANY    *)
(* x, y (not the one-parameter `alongu` family `SatiatedGradientMonotone *)
(* .v` states it for) -- as a real theorem, not an imported fact.        *)
(*                                                                       *)
(* THE ADJOINT STEP, new here: `SatiatedGradientMonotone.v`'s own        *)
(* theorem is stated via `fdg_mv Wq u` (Wq applied directly, not Wq^T) --    *)
(* that is exactly right there because it works with `Cbar`'s OWN        *)
(* directional derivative directly, sidestepping needing a transpose     *)
(* at all (see that file's header). To recover `grad`'s literal formula  *)
(* `Wq^T * Cbar(p) / T` as a genuine `Vec -> Vec` function (needed to     *)
(* match `BaillonHaddadSatiatedConvergence.v`'s abstract interface,       *)
(* which takes `grad` itself as the Variable, not a derived quantity),   *)
(* the adjoint identity `<M u, v> = <u, M^T v>` converts between the two  *)
(* forms -- `dotv_adjoint` below, proved from scratch (double-sum swap,  *)
(* same technique as `sgm_sum_swap` elsewhere in this project).         *)
(*                                                                       *)
(* Verification: run                                                    *)
(* `./coq/check.sh theories/SatiatedMonotoneGradientDischarge.v`.        *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Require Import Libertad.SatiatedGradientMonotone.
Open Scope R_scope.

Section SatiatedMonotoneGradientDischarge.

Variable nR : nat.
Variable d : nat.
Variable Ccal : nat -> nat -> R.
Variable Wq : nat -> nat -> R.
Variable T : R.
Hypothesis HT : T > 0.

(* Same local convention as BaillonHaddadSatiatedConvergence.v's own
   ExpansiveBranch section (re-derived, not imported -- same cross-file
   collision-avoidance convention as elsewhere in this project). *)
Definition Vec := nat -> R.
(* Named sdotp/svsub, not dotp/vsub (renamed 2026-10-29): check.sh inlines every dependency
   into one file, and BendixsonGeneralDim.v/BanachContractionDecay.v define dotp/vsub, so a
   file needing this chain AND the Banach chain (Observacion11FixedPointExists.v) could not
   be checked in WASM while the names coincided. *)
Definition sdotp (n : nat) (u v : Vec) : R := sum_f_R0 (fun i => u i * v i) n.
Definition svsub (u v : Vec) : Vec := fun i => u i - v i.

Definition WqT (k l : nat) : R := Wq l k.

(* The adjoint identity: <M u, v> = <u, M^T v>, general M, dimension d. *)
Lemma dotv_adjoint (M : nat -> nat -> R) (MT : nat -> nat -> R)
    (HMT : forall k l, MT k l = M l k) (u v : nat -> R) :
  dotv d (fdg_mv d M u) v = dotv d u (fdg_mv d MT v).
Proof.
  unfold dotv, fdg_mv.
  rewrite (fdg_sum_f_R0_ext
             (fun k => sum_f_R0 (fun l => M k l * u l) d * v k)
             (fun k => sum_f_R0 (fun l => v k * (M k l * u l)) d) d)
    by (intros k0 _; rewrite fdg_sum_f_R0_scal; ring).
  rewrite (fdg_sum_f_R0_ext
             (fun k => sum_f_R0 (fun l => v k * (M k l * u l)) d)
             (fun k => sum_f_R0 (fun l => M k l * u l * v k) d) d)
    by (intros k0 _; apply fdg_sum_f_R0_ext; intros l0 _; ring).
  rewrite (sgm_sum_swap (fun k l => M k l * u l * v k) d d).
  apply fdg_sum_f_R0_ext. intros l _.
  rewrite (fdg_sum_f_R0_ext (fun k => M k l * u l * v k) (fun k => u l * (M k l * v k)) d)
    by (intros k0 _; ring).
  rewrite (fdg_sum_f_R0_scal (fun k => M k l * v k) (u l) d).
  rewrite (fdg_sum_f_R0_ext (fun k => M k l * v k) (fun k => MT l k * v k) d)
    by (intros k0 _; rewrite (HMT l k0); reflexivity).
  reflexivity.
Qed.

Definition grad (p : nat -> R) (k : nat) : R :=
  fdg_mv d WqT (behaviorvec nR d Ccal Ccal Wq T p) k / T.

Lemma alongu_endpoint (y x : nat -> R) (m : nat) :
  alongu y (svsub x y) 1 m = x m.
Proof. unfold alongu, svsub. ring. Qed.

Lemma dotv_comm (u v : nat -> R) : dotv d u v = dotv d v u.
Proof. unfold dotv. apply fdg_sum_f_R0_ext. intros i _. ring. Qed.

Lemma vsub_grad_pointwise (x y : Vec) (k : nat) :
  svsub (grad x) (grad y) k
  = fdg_mv d WqT (fun j => (behaviorvec nR d Ccal Ccal Wq T x j
                         - behaviorvec nR d Ccal Ccal Wq T y j) / T) k.
Proof.
  unfold svsub, grad, fdg_mv.
  rewrite (fdg_sum_f_R0_ext
             (fun j => WqT k j * ((behaviorvec nR d Ccal Ccal Wq T x j
                                    - behaviorvec nR d Ccal Ccal Wq T y j) / T))
             (fun j => WqT k j * behaviorvec nR d Ccal Ccal Wq T x j / T
                       - WqT k j * behaviorvec nR d Ccal Ccal Wq T y j / T) d)
    by (intros j _; unfold Rdiv; ring).
  rewrite fdg_sum_f_R0_minus.
  rewrite (fdg_sum_f_R0_ext
             (fun j => WqT k j * behaviorvec nR d Ccal Ccal Wq T x j / T)
             (fun j => / T * (WqT k j * behaviorvec nR d Ccal Ccal Wq T x j)) d)
    by (intros j _; unfold Rdiv; ring).
  rewrite (fdg_sum_f_R0_ext
             (fun j => WqT k j * behaviorvec nR d Ccal Ccal Wq T y j / T)
             (fun j => / T * (WqT k j * behaviorvec nR d Ccal Ccal Wq T y j)) d)
    by (intros j _; unfold Rdiv; ring).
  rewrite !fdg_sum_f_R0_scal. unfold Rdiv. ring.
Qed.

Theorem monotone_gradient_discharged :
  forall x y : Vec, sdotp d (svsub (grad x) (grad y)) (svsub x y) >= 0.
Proof.
  intros x y.
  assert (Hmain := satiated_gradient_monotone nR d Ccal Wq T HT y (svsub x y)).
  assert (Hcollapse : dotv d (fdg_mv d Wq (svsub x y))
                       (fun k => (behaviorvec nR d Ccal Ccal Wq T (alongu y (svsub x y) 1) k
                                  - behaviorvec nR d Ccal Ccal Wq T y k) / T)
                     = dotv d (fdg_mv d Wq (svsub x y))
                       (fun k => (behaviorvec nR d Ccal Ccal Wq T x k
                                  - behaviorvec nR d Ccal Ccal Wq T y k) / T)).
  { unfold dotv. apply fdg_sum_f_R0_ext. intros k0 _.
    rewrite (behaviorvec_pointwise_eq nR d Ccal Wq T Ccal (alongu y (svsub x y) 1) x
               (alongu_endpoint y x) k0).
    reflexivity. }
  rewrite Hcollapse in Hmain.
  assert (Hadj := dotv_adjoint WqT Wq
                    (fun k l => eq_refl (Wq k l)) (* Wq k l = WqT l k, definitionally *)
                    (fun j => (behaviorvec nR d Ccal Ccal Wq T x j
                                - behaviorvec nR d Ccal Ccal Wq T y j) / T)
                    (svsub x y)).
  assert (Hgoal : sdotp d (svsub (grad x) (grad y)) (svsub x y)
                = dotv d (fdg_mv d WqT (fun j => (behaviorvec nR d Ccal Ccal Wq T x j
                                               - behaviorvec nR d Ccal Ccal Wq T y j) / T))
                        (svsub x y)).
  { unfold sdotp, dotv. apply fdg_sum_f_R0_ext. intros k0 _.
    rewrite (vsub_grad_pointwise x y k0). reflexivity. }
  rewrite Hgoal, Hadj.
  rewrite (dotv_comm (fun j => (behaviorvec nR d Ccal Ccal Wq T x j
                                 - behaviorvec nR d Ccal Ccal Wq T y j) / T)
                      (fdg_mv d Wq (svsub x y))).
  exact Hmain.
Qed.

End SatiatedMonotoneGradientDischarge.
