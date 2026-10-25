(**********************************************************************)
(* BaillonHaddadSatiatedConvergence.v                                  *)
(*                                                                      *)
(* Closes the remaining gap in Observacion 11's row of                 *)
(* sources/coq-verification-table.md: 'mostrar que la rama saciada     *)
(* satisface sus hipotesis concretas (no-expansividad via              *)
(* Baillon-Haddad, en vez de via Bendixson) no esta hecho aqui' -- the  *)
(* generic Krasnoselskii-Mann combinator (KrasnoselskiiMannConvergence.v) *)
(* is already proved, but nothing showed the satiated branch's         *)
(* gradient-descent step actually satisfies its 'nonexpansive'         *)
(* hypothesis.                                                          *)
(*                                                                      *)
(* Scope, stated plainly. Baillon-Haddad's own content -- a convex      *)
(* differentiable function with an L-Lipschitz gradient has a           *)
(* (1/L)-cocoercive gradient -- is a genuine real-analysis theorem      *)
(* (Baillon and Haddad, 1977, doi:10.1007/BF03007664; its classical     *)
(* proof integrates the Hessian bound along a line segment, machinery   *)
(* this project's WASM Coq.Reals-only build does not have for           *)
(* vector-valued functions). It is imported here as an explicit         *)
(* hypothesis, [cocoercive_gradient], matching this project's own       *)
(* standing convention for out-of-scope classical facts: Brouwer 1911   *)
(* and Opial 1967 are imported the exact same way, as Hypotheses, in    *)
(* KrasnoselskiiMannConvergence.v. Likewise the existence of phi's       *)
(* global minimizer (from strict convexity plus coercivity, a standard  *)
(* convex-optimization fact, sources/umbral-rapido-lento-cierre-regimen- *)
(* saciado.md Lemmas 2-3) is imported as                                *)
(* [unique_minimizer_is_fixed_point], not re-derived. Opial's theorem    *)
(* itself is restated locally as [opial_convergence] -- same content as *)
(* KrasnoselskiiMannConvergence.v's [opial_km_convergence] -- rather     *)
(* than imported, to avoid the cross-file [Vec] name collision already   *)
(* documented in PsdRepeller.v's own header (two files independently    *)
(* defining the same finite-dimensional vector convention cannot be     *)
(* [Require Import]-ed together).                                       *)
(*                                                                      *)
(* What IS newly proved here, from those imported facts plus pure       *)
(* algebra (general dimension n, general L>0): the reduction itself,     *)
(* [cocoercive_gradient_gives_nonexpansive] -- this exact step has       *)
(* never existed in this project's Coq before today. It is precisely    *)
(* the piece both sources/umbral-rapido-lento-cierre-regimen-saciado.md  *)
(* section 4 and manuscript/paper.md's Observacion 11 proof sketch      *)
(* state in prose without mechanizing (the source's own words: 'la      *)
(* invocacion de Baillon-Haddad/Opial del Teorema principal... no esta   *)
(* mecanizado; es analisis nuevo de esta sesion, no verificado en        *)
(* Coq'). [satiated_branch_converges] wires that fact together with the  *)
(* two imported classical hypotheses to produce the full assembled       *)
(* global-convergence conclusion Observacion 11 states.                  *)
(*                                                                      *)
(* Extended 2026-08-22 (section 3) with the complementary c>0 branch:   *)
(* sources/umbral-rapido-lento-cierre-regimen-saciado.md section 6's    *)
(* 'Proposicion (expansividad total de la rama c>0)', mechanized the    *)
(* same way -- elementary gradient monotonicity (weaker than            *)
(* cocoercivity, no L needed) imported as a hypothesis, pure algebra    *)
(* for the reduction.                                                    *)
(*                                                                      *)
(* Section 2b: the generic section 2 assumes cocoercivity; section 2b  *)
(* instantiates it with the REAL satiated field, whose cocoercivity    *)
(* `satiated_cocoercive` (SatiatedDescentLemma.v) proves. So          *)
(* [satiated_branch_converges_real_field] imports only Opial and the   *)
(* existence of the fixed point, not Baillon-Haddad. To make that      *)
(* composition possible this file takes `Vec`/`dotp`/`vsub`/`vscal`/    *)
(* `fdg_sum_f_R0_ext` from that chain instead of redefining them.          *)
(*                                                                      *)
(* Verification: run                                                    *)
(* `./coq/check.sh theories/BaillonHaddadSatiatedConvergence.v`.        *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.FluctuationDissipationGeneralDirection.
Require Import Libertad.SatiatedGradientMonotone.
Require Import Libertad.SatiatedHessianPointwiseBound.
Require Import Libertad.SatiatedMonotoneGradientDischarge.
Require Import Libertad.SatiatedDescentLemma.
Open Scope R_scope.

(* ================================================================== *)
(* 0. Vector algebra. `Vec`, `dotp`, `vsub`, `vscal` and `fdg_sum_f_R0_ext` *)
(*    come from the satiated-field chain imported above (the same       *)
(*    definitions, character for character), so that section 2b can    *)
(*    instantiate the convergence theorem with the concrete field. The  *)
(*    rest is local because the chain does not define it.              *)
(* ================================================================== *)

Definition nsq (n : nat) (u : Vec) : R := dotp n u u.
Definition vadd (u v : Vec) : Vec := fun i => u i + v i.
Definition dist2 (n : nat) (u v : Vec) : R := nsq n (vsub u v).
Definition vneq (n : nat) (u v : Vec) : Prop := exists k, (k <= n)%nat /\ u k <> v k.


Lemma dotp_sym (n : nat) (u v : Vec) : dotp n u v = dotp n v u.
Proof.
  unfold dotp. induction n as [|n IH]; simpl; [ring | rewrite IH; ring].
Qed.

Lemma nsq_nonneg (n : nat) (u : Vec) : nsq n u >= 0.
Proof.
  unfold nsq, dotp.
  induction n as [|n IH]; simpl.
  - pose proof (Rle_0_sqr (u 0%nat)) as H. unfold Rsqr in H. lra.
  - pose proof (Rle_0_sqr (u (S n))) as H. unfold Rsqr in H. lra.
Qed.

(* The one identity this whole file's algebra rests on: expanding
   ||d - c*g||^2 -- division-free, general c, safe to prove by direct
   induction (same technique as PsdRepeller.v's nsq_step_expand). *)
Lemma dist2_gradient_step_expand (n : nat) (d g : Vec) (c : R) :
  nsq n (vsub d (vscal c g)) = nsq n d - 2 * c * dotp n d g + c * c * nsq n g.
Proof.
  unfold nsq, dotp, vsub, vscal.
  induction n as [|n IH]; simpl; [ring | rewrite IH; ring].
Qed.

(* Same identity, additive form -- needed for the c>0 branch below, where
   F(x)-F(y) = (x-y) + eta_eff*(grad x - grad y) (a PLUS, not a minus). *)
Lemma dist2_gradient_step_expand_add (n : nat) (d g : Vec) (c : R) :
  nsq n (vadd d (vscal c g)) = nsq n d + 2 * c * dotp n d g + c * c * nsq n g.
Proof.
  unfold nsq, dotp, vadd, vscal.
  induction n as [|n IH]; simpl; [ring | rewrite IH; ring].
Qed.

(* ================================================================== *)
(* 1. Krasnoselskii-Mann vocabulary, restated locally (same content as *)
(*    KrasnoselskiiMannConvergence.v) so this file needs no cross-file *)
(*    import -- see header comment.                                    *)
(* ================================================================== *)

Definition maps_into (K : Vec -> Prop) (b : Vec -> Vec) : Prop :=
  forall x, K x -> K (b x).

Definition nonexpansive (n : nat) (K : Vec -> Prop) (b : Vec -> Vec) : Prop :=
  forall x y, K x -> K y -> dist2 n (b x) (b y) <= dist2 n x y.

Fixpoint km_iter (b : Vec -> Vec) (alpha : R) (p0 : Vec) (t : nat) : Vec :=
  match t with
  | O => p0
  | S t' => vadd (vscal (1 - alpha) (km_iter b alpha p0 t'))
                 (vscal alpha (b (km_iter b alpha p0 t')))
  end.

Definition km_converges_to (n : nat) (b : Vec -> Vec) (alpha : R) (p0 xstar : Vec) : Prop :=
  Un_cv (fun t => dist2 n (km_iter b alpha p0 t) xstar) 0.

(* Rocq 9 rechaza `Hypothesis` fuera de seccion; su propio mensaje dice que ahi se
   comporta como `#[local] Axiom`. Se escribe asi, explicito: es el teorema de Opial
   IMPORTADO, que el paper ya declara como hipotesis externa. El cambio es semantica
   identica y hace visible lo que era un axioma disfrazado de hipotesis. *)
#[local] Axiom opial_convergence :
  forall (n : nat) (K : Vec -> Prop) (b : Vec -> Vec) (alpha : R) (p0 : Vec),
    0 < alpha < 1 -> K p0 -> maps_into K b -> nonexpansive n K b ->
    (exists xstar, K xstar /\ b xstar = xstar) ->
    exists xstar, K xstar /\ b xstar = xstar /\ km_converges_to n b alpha p0 xstar.

(* ================================================================== *)
(* 2. The satiated branch: S(x) := x - (2/L) grad(x), Baillon-Haddad's  *)
(*    cocoercivity imported as a hypothesis, nonexpansiveness proved.   *)
(* ================================================================== *)

Section SatiatedBranch.

Variable n : nat.
Variable L : R.
Variable gf : Vec -> Vec.
Hypothesis HL : L > 0.

(* Baillon-Haddad (1977): imported, not re-derived -- see header. *)
Hypothesis cocoercive_gradient :
  forall x y, dotp n (vsub (gf x) (gf y)) (vsub x y)
              >= (1 / L) * nsq n (vsub (gf x) (gf y)).

Definition S (x : Vec) : Vec := vsub x (vscal (2 / L) (gf x)).

Lemma S_diff_pointwise (x y : Vec) (i : nat) :
  vsub (S x) (S y) i = vsub (vsub x y) (vscal (2 / L) (vsub (gf x) (gf y))) i.
Proof. unfold S, vsub, vscal. ring. Qed.

Lemma S_diff_nsq (x y : Vec) :
  nsq n (vsub (S x) (S y))
  = nsq n (vsub (vsub x y) (vscal (2 / L) (vsub (gf x) (gf y)))).
Proof.
  unfold nsq, dotp. apply fdg_sum_f_R0_ext. intros i _.
  rewrite (S_diff_pointwise x y i). reflexivity.
Qed.

(* The step that has never existed in this project's Coq before today:
   Baillon-Haddad cocoercivity (imported above) plus pure algebra gives
   nonexpansiveness of S, matching the source doc's own hand proof
   (section 4, the ||S(x)-S(y)||^2 <= ||x-y||^2 display) but mechanized. *)
Theorem cocoercive_gradient_gives_nonexpansive :
  forall x y, dist2 n (S x) (S y) <= dist2 n x y.
Proof.
  intros x y.
  unfold dist2 at 1. rewrite S_diff_nsq.
  rewrite (dist2_gradient_step_expand n (vsub x y) (vsub (gf x) (gf y)) (2 / L)).
  set (r := 1 / L).
  assert (Hr : 2 / L = 2 * r) by (unfold r; field; lra).
  rewrite Hr.
  assert (Hcc := cocoercive_gradient x y).
  fold r in Hcc.
  rewrite (dotp_sym n (vsub x y) (vsub (gf x) (gf y))).
  assert (Hrpos : r > 0) by (unfold r; apply Rlt_gt, Rdiv_lt_0_compat; lra).
  assert (Hmul :
    4 * r * dotp n (vsub (gf x) (gf y)) (vsub x y)
    >= 4 * r * (r * nsq n (vsub (gf x) (gf y)))).
  { apply Rmult_ge_compat_l; [lra | exact Hcc]. }
  unfold dist2. nra.
Qed.

(* Existence of the unique fixed point: from strict convexity + coercivity
   of phi (sources/umbral-rapido-lento-cierre-regimen-saciado.md Lemmas
   2-3, standard convex-optimization fact) -- imported, not re-derived. *)
Hypothesis unique_minimizer_is_fixed_point : exists xstar, S xstar = xstar.

(* The assembled theorem, exactly as Observacion 11 states it: from
   Baillon-Haddad's cocoercivity plus the existence of phi's minimizer,
   Krasnoselskii-Mann iteration of S converges to it from any start. *)
Theorem satiated_branch_converges :
  forall alpha p0, 0 < alpha < 1 ->
    exists xstar, S xstar = xstar /\ km_converges_to n S alpha p0 xstar.
Proof.
  intros alpha p0 Halpha.
  destruct unique_minimizer_is_fixed_point as [xstar Hxstar].
  assert (Hmaps : maps_into (fun _ => True) S) by (intros x _; exact I).
  assert (Hne : nonexpansive n (fun _ => True) S).
  { intros x y _ _. apply cocoercive_gradient_gives_nonexpansive. }
  assert (Hex : exists z, (fun _ => True) z /\ S z = z) by (exists xstar; split; [exact I | exact Hxstar]).
  destruct (opial_convergence n (fun _ => True) S alpha p0 Halpha I Hmaps Hne Hex)
    as [xstar' [_ [Heq Hconv]]].
  exists xstar'. split; [exact Heq | exact Hconv].
Qed.

End SatiatedBranch.

(* ================================================================== *)
(* 2b. The satiated branch of the REAL field, with no imported          *)
(*     cocoercivity. `satiated_cocoercive` (SatiatedDescentLemma.v)    *)
(*     proves, for the concrete gradient of phi = ln Z, exactly the     *)
(*     shape section 2 assumes as `cocoercive_gradient`, with L the     *)
(*     explicit constant `Lc T bq RE2`. Composing the two removes       *)
(*     Baillon-Haddad from the list of imported facts behind            *)
(*     Observacion 11's convergence: what remains imported is Opial     *)
(*     (`opial_convergence`) and the existence of the fixed point,      *)
(*     which the native block proves under the geometric hypotheses.    *)
(* ================================================================== *)

Section ConcreteSatiatedBranch.

Variable nR : nat.
Variable d : nat.
Variable Ccal : nat -> nat -> R.
Variable Wq : nat -> nat -> R.
Variable T : R.
Hypothesis HT : T > 0.
Variable bq RE2 : R.
Hypothesis hq : forall v : nat -> R, dotv d (fdg_mv d Wq v) (fdg_mv d Wq v) <= bq * dotv d v v.
Hypothesis hRE : forall j : nat, dotv d (Ccal j) (Ccal j) <= RE2.
Hypothesis bq0 : 0 <= bq.
Hypothesis HLc : 0 < Lc T bq RE2.

Definition S_real : Vec -> Vec := S (Lc T bq RE2) (grad nR d Ccal Wq T).

Hypothesis real_minimizer_is_fixed_point : exists xstar, S_real xstar = xstar.

Theorem satiated_branch_converges_real_field :
  forall alpha p0, 0 < alpha < 1 ->
    exists xstar, S_real xstar = xstar /\ km_converges_to d S_real alpha p0 xstar.
Proof.
  intros alpha p0 Halpha.
  exact (satiated_branch_converges d (Lc T bq RE2) (grad nR d Ccal Wq T) HLc
           (fun x y => satiated_cocoercive nR d Ccal Wq T HT bq RE2 hq hRE bq0 x y HLc)
           real_minimizer_is_fixed_point alpha p0 Halpha).
Qed.

End ConcreteSatiatedBranch.

(* ================================================================== *)
(* 3. The complementary branch, c>0: total expansivity. Mechanizes     *)
(*    sources/umbral-rapido-lento-cierre-regimen-saciado.md section 6, *)
(*    "Proposicion (expansividad total de la rama c>0)" -- the exact   *)
(*    generalization, to any R,d, of Observacion 5's Caso A. Needs     *)
(*    only elementary gradient monotonicity of a convex function       *)
(*    (weaker than Baillon-Haddad's cocoercivity above: no Lipschitz   *)
(*    constant L at all), imported the same way for the same reason    *)
(*    (its own proof needs an MVT/segment-integral argument, out of    *)
(*    this WASM Coq.Reals build's scope). Conceptually the same        *)
(*    "monotone/PSD generator forces the step to grow norms" mechanism *)
(*    as PsdRepeller.v's [expansive_of_psd_quad] -- here derived from   *)
(*    gradient monotonicity along a segment rather than a bare PSD     *)
(*    quadratic form; the two are not the same Coq object and this     *)
(*    file does not attempt to unify them.                             *)
(* ================================================================== *)

Section ExpansiveBranch.

Variable n : nat.
Variable gf : Vec -> Vec.

(* Elementary monotonicity of the gradient of a convex differentiable
   function -- a first-order convex-analysis fact, imported (see header
   above this section). *)
Hypothesis monotone_gradient :
  forall x y, dotp n (vsub (gf x) (gf y)) (vsub x y) >= 0.

Definition F (eta_eff : R) (x : Vec) : Vec := vadd x (vscal eta_eff (gf x)).

Lemma F_diff_nsq (eta_eff : R) (x y : Vec) :
  nsq n (vsub (F eta_eff x) (F eta_eff y))
  = nsq n (vadd (vsub x y) (vscal eta_eff (vsub (gf x) (gf y)))).
Proof.
  unfold nsq, dotp, F. apply fdg_sum_f_R0_ext. intros i _.
  unfold vsub, vadd, vscal. ring.
Qed.

Theorem monotone_gradient_gives_expansive :
  forall eta_eff x y, eta_eff >= 0 ->
    dist2 n (F eta_eff x) (F eta_eff y) >= dist2 n x y.
Proof.
  intros eta_eff x y Heta.
  unfold dist2. rewrite F_diff_nsq, dist2_gradient_step_expand_add.
  assert (Hm := monotone_gradient x y).
  assert (Hg := nsq_nonneg n (vsub (gf x) (gf y))).
  assert (Hcross : eta_eff * dotp n (vsub x y) (vsub (gf x) (gf y)) >= 0).
  { rewrite (dotp_sym n (vsub x y) (vsub (gf x) (gf y))). nra. }
  assert (Hquad : eta_eff * eta_eff * nsq n (vsub (gf x) (gf y)) >= 0) by nra.
  nra.
Qed.

(* Strict version: needs strict convexity (Lemma 3 of the source doc,
   already mechanized algebraically in SatiatedConvexity.v's
   [wcov_pd_of_span]; the step from "Hessian PD everywhere" to "gradient
   strictly monotone" is again the same MVT/segment-integral gap, so
   imported here directly). *)
Hypothesis strict_monotone_gradient :
  forall x y, vneq n x y ->
    dotp n (vsub (gf x) (gf y)) (vsub x y) > 0.

Theorem strict_monotone_gradient_gives_strictly_expansive :
  forall eta_eff x y, eta_eff > 0 -> vneq n x y ->
    dist2 n (F eta_eff x) (F eta_eff y) > dist2 n x y.
Proof.
  intros eta_eff x y Heta Hneq.
  unfold dist2. rewrite F_diff_nsq, dist2_gradient_step_expand_add.
  assert (Hm := strict_monotone_gradient x y Hneq).
  assert (Hg := nsq_nonneg n (vsub (gf x) (gf y))).
  assert (Hcross : eta_eff * dotp n (vsub x y) (vsub (gf x) (gf y)) > 0).
  { rewrite (dotp_sym n (vsub x y) (vsub (gf x) (gf y))). nra. }
  assert (Hquad : eta_eff * eta_eff * nsq n (vsub (gf x) (gf y)) >= 0) by nra.
  nra.
Qed.

End ExpansiveBranch.
