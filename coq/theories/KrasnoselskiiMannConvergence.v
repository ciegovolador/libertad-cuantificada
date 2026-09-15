(* KrasnoselskiiMannConvergence.v

   Formalizes the paper's "Lema (cierre vía Krasnoselskii-Mann)" (Apéndice
   K.3): for K a nonempty closed bounded convex subset of R^{n+1} and
   b : K -> K nonexpansive, (i) b has a fixed point (Brouwer, 1911), and
   (ii) the Krasnoselskii-Mann iteration p_{t+1} = (1-alpha) p_t + alpha
   b(p_t), alpha in (0,1], converges from any p0 in K to a fixed point of b
   (Opial, 1967).

   This is the single piece the 2026-08-20 vectorization audit identified as
   blocking four separate rows of sources/coq-verification-table.md (Apéndice
   K.3's general-N convergence, Apéndice K.13's satiated-convexity
   convergence, and two related packaging rows): each of them already has
   nonexpansiveness proved by other means (PopoviciuVarianceBound.v +
   OperatorNormAttention.v for K.3; SatiatedConvexity.v's Baillon-Haddad
   algebra for K.13) but stopped short of the nonexpansive -> convergent
   step.

   Brouwer's fixed-point theorem and Opial's convergence theorem are
   imported here as explicit hypotheses, not re-derived: this project has no
   general topology/compactness library (Coq.Reals only, no mathcomp
   analysis), matching the standing convention for genuinely out-of-scope
   classical machinery (Hecho 5/Borkar in TwoTimescaleTracking.v; the P≻0
   Lyapunov-certificate existence hypothesis in
   Teorema1LocalStabilityAssembled.v). What IS proved here, from those two
   hypotheses, is the assembled Lemma exactly as the paper states it —
   matching the pattern the paper's own text already uses to combine them
   (Apéndice K.3, "Lema (cierre vía Krasnoselskii-Mann)").
*)
Require Import Reals.
Require Import Rseries.
Open Scope R_scope.

Section KrasnoselskiiMann.

(* Points of R^{n+1}, represented as functions nat -> R restricted to
   coordinates 0..n — same convention as BendixsonGeneralDim.v,
   LyapunovQuadraticDerivative.v, and the rest of this project's
   finite-dimensional Coq.Reals machinery. *)
Variable n : nat.

Definition Vec := nat -> R.

Definition dotp (x y : Vec) : R := sum_f_R0 (fun i => x i * y i) n.
Definition nsq (x : Vec) : R := dotp x x.
Definition vsub (x y : Vec) : Vec := fun i => x i - y i.
Definition vadd (x y : Vec) : Vec := fun i => x i + y i.
Definition vscal (c : R) (x : Vec) : Vec := fun i => c * x i.

(* Squared distance — used instead of the norm itself throughout, matching
   this project's existing convention of working with squared quantities
   (nsq, qform) to avoid square roots. *)
Definition dist2 (x y : Vec) : R := nsq (vsub x y).

Variable K : Vec -> Prop.
Variable b : Vec -> Vec.

Definition maps_into : Prop := forall x, K x -> K (b x).

Definition nonexpansive : Prop :=
  forall x y, K x -> K y -> dist2 (b x) (b y) <= dist2 x y.

Fixpoint km_iter (alpha : R) (p0 : Vec) (t : nat) : Vec :=
  match t with
  | O => p0
  | S t' => vadd (vscal (1 - alpha) (km_iter alpha p0 t'))
                 (vscal alpha (b (km_iter alpha p0 t')))
  end.

Definition km_converges_to (alpha : R) (p0 xstar : Vec) : Prop :=
  Un_cv (fun t => dist2 (km_iter alpha p0 t) xstar) 0.

(* -------------------------------------------------------------------
   Imported classical facts, matching the paper's own citations
   (Apéndice K.3): Brouwer 1911 for existence, Opial 1967 for
   Krasnoselskii-Mann convergence. `WellPosed` bundles the topological
   hypotheses Brouwer's theorem needs on K and on b's continuity — left
   abstract since verifying continuity of a specific b (e.g. softmax
   attention) is application-specific, not part of this generic lemma. *)

Variable WellPosed : Prop.
(* K nonempty, closed, bounded, convex; b continuous on K — abstracted
   into a single marker Prop, discharged at the instantiation site. *)

Hypothesis brouwer_fixed_point :
  WellPosed -> maps_into ->
  exists xstar, K xstar /\ b xstar = xstar.

(* alpha strictly in (0,1): the alpha=1 endpoint is not classical
   Krasnoselskii-Mann and genuinely fails (Picard iteration — e.g. a
   rotation of the unit disk is nonexpansive, has a fixed point, and its
   Picard iterates never converge). Caught in the 2026-08-21 deep audit
   (M3) against the paper's own Apéndice K.3 statement, which originally
   over-claimed alpha in (0,1]; corrected there and here together. *)
Hypothesis opial_km_convergence :
  forall alpha p0,
    0 < alpha < 1 -> K p0 -> maps_into -> nonexpansive ->
    (exists xstar, K xstar /\ b xstar = xstar) ->
    exists xstar, K xstar /\ b xstar = xstar /\ km_converges_to alpha p0 xstar.

(* -------------------------------------------------------------------
   The assembled lemma, exactly as Apéndice K.3 states it: nonexpansive
   b : K -> K on a well-posed K has a fixed point, and every
   Krasnoselskii-Mann iteration from any p0 in K converges to one. *)

Theorem km_existence_and_convergence :
  WellPosed -> maps_into -> nonexpansive ->
  forall alpha p0,
    0 < alpha < 1 -> K p0 ->
    exists xstar, K xstar /\ b xstar = xstar /\ km_converges_to alpha p0 xstar.
Proof.
  intros Hwp Hmaps Hne alpha p0 Halpha Hp0.
  assert (Hex : exists xstar, K xstar /\ b xstar = xstar).
  { apply brouwer_fixed_point; assumption. }
  apply (opial_km_convergence alpha p0 Halpha Hp0 Hmaps Hne Hex).
Qed.

End KrasnoselskiiMann.
