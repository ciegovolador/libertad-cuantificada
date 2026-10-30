(**********************************************************************)
(* Apendice K.3, N general, damped-wiring regime: the FINAL assembled  *)
(* closure of la estabilidad rapida for this regime, composing the two general-         *)
(* dimension pieces that previously sat in incompatible frameworks:    *)
(*                                                                      *)
(*   - AttentionNonExpansiveGeneralDim.v's [attention_nonexpansive]:   *)
(*     the operator-norm bound T >= ||Wq||||Cov_w(V,C)|| (in squared    *)
(*     form) on the softmax-attention Jacobian, general in d.          *)
(*   - KrasnoselskiiMannConvergence.v's [km_existence_and_convergence]: *)
(*     Brouwer existence + Opial KM-convergence for ANY nonexpansive    *)
(*     b : K -> K, general in dimension n.                              *)
(*                                                                       *)
(* Both are now in the SAME Coq.Reals/WASM vocabulary (the whole point  *)
(* of AttentionNonExpansiveGeneralDim.v's existence), so they compose   *)
(* directly here into ONE theorem: given the paper's K.3 threshold on   *)
(* T, the damped-wiring update b has a fixed point and its              *)
(* Krasnoselskii-Mann iteration converges to one, from any starting     *)
(* point in a well-posed K, for arbitrary dimension d.                  *)
(*                                                                       *)
(* HONEST SCOPE -- three hypotheses are cited, not derived, all matching *)
(* pre-existing project convention (same status as Hecho 5/Borkar, the  *)
(* P>-0 existence hypothesis in Teorema1LocalStabilityAssembled.v):      *)
(*   [brouwer_fixed_point], [opial_km_convergence] -- classical          *)
(*     topology/functional analysis, already cited exactly this way in  *)
(*     KrasnoselskiiMannConvergence.v itself. The KM iteration/          *)
(*     nonexpansive/convergence machinery itself is RE-DERIVED here      *)
(*     (not Require Import'd) in BendixsonGeneralDim.v's own [dotp d]/   *)
(*     [nsq d] vocabulary, matching BaillonHaddadSatiatedConvergence.v's *)
(*     own documented choice -- redefined locally rather than requiring *)
(*     cross-file -- to sidestep a real jsCoq/check.sh limitation:       *)
(*     KrasnoselskiiMannConvergence.v declares its OWN top-level [dotp]/ *)
(*     [nsq] (a second, independent pair with the same names), and       *)
(*     check.sh's flat source-inlining (no module namespacing, unlike    *)
(*     native coqc) rejects the resulting redefinition when both files   *)
(*     are combined. Same proof content, same citations, just restated   *)
(*     against ONE shared dotp/nsq instead of two independent ones.      *)
(*   [jacobian_bound_implies_nonexpansive] -- the mean-value-theorem     *)
(*     step -- Jacobian operator-norm <= 1 on K implies b itself is      *)
(*     nonexpansive on K -- general multivariate calculus this project's *)
(*     Coq.Reals-only toolchain does not have (no mathcomp-analysis).    *)
(*     AttentionNonExpansiveGeneralDim.v's own header already flags      *)
(*     this exact gap; this file is the site where it becomes an         *)
(*     explicit, named hypothesis rather than an unstated one.           *)
(*                                                                        *)
(* What IS proved: that these three hypotheses, plus the algebraic       *)
(* threshold condition on T (itself fully proved, not hypothesized, by   *)
(* [attention_nonexpansive]), together give existence + KM convergence   *)
(* -- the composition itself, which is where the two pieces previously   *)
(* stopped short.                                                        *)
(*                                                                        *)
(* Verification: `./coq/check.sh theories/DampedWiringKMConvergence.v`   *)
(**********************************************************************)

Require Import Reals.
Require Import Rseries.
Require Import Libertad.BendixsonGeneralDim.
Require Import Libertad.AttentionNonExpansiveGeneralDim.
Open Scope R_scope.

(* Re-derivation of KrasnoselskiiMannConvergence.v's iteration/convergence
   machinery against BendixsonGeneralDim.v's [dotp d]/[nsq d] instead of a
   second, independent [dotp]/[nsq] pair -- see header note above for why. *)
Section KMOnBendixson.

Variable d : nat.

Definition vsub (x y : nat -> R) : nat -> R := fun i => x i - y i.
Definition vadd (x y : nat -> R) : nat -> R := fun i => x i + y i.
Definition vscal (s : R) (x : nat -> R) : nat -> R := fun i => s * x i.

Definition dist2 (x y : nat -> R) : R := nsq d (vsub x y).

Variable K : (nat -> R) -> Prop.
Variable b : (nat -> R) -> (nat -> R).

Definition maps_into : Prop := forall x, K x -> K (b x).

Definition nonexpansive : Prop :=
  forall x y, K x -> K y -> dist2 (b x) (b y) <= dist2 x y.

Fixpoint km_iter (alpha : R) (p0 : nat -> R) (t : nat) : nat -> R :=
  match t with
  | O => p0
  | S t' => vadd (vscal (1 - alpha) (km_iter alpha p0 t'))
                 (vscal alpha (b (km_iter alpha p0 t')))
  end.

Definition km_converges_to (alpha : R) (p0 xstar : nat -> R) : Prop :=
  Un_cv (fun t => dist2 (km_iter alpha p0 t) xstar) 0.

Variable WellPosed : Prop.

Hypothesis brouwer_fixed_point :
  WellPosed -> maps_into ->
  exists xstar, K xstar /\ b xstar = xstar.

Hypothesis opial_km_convergence :
  forall alpha p0,
    0 < alpha < 1 -> K p0 -> maps_into -> nonexpansive ->
    (exists xstar, K xstar /\ b xstar = xstar) ->
    exists xstar, K xstar /\ b xstar = xstar /\ km_converges_to alpha p0 xstar.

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

End KMOnBendixson.

(* The final assembled theorem: attention_nonexpansive's algebraic          *)
(* threshold on T, composed with km_existence_and_convergence above,       *)
(* gives existence + KM convergence for the damped-wiring update b.         *)
Theorem damped_wiring_km_convergence
  (d m : nat) (w : nat -> R) (v c : nat -> nat -> R)
  (w0 : forall j, (j <= m)%nat -> 0 <= w j)
  (K : (nat -> R) -> Prop) (b : (nat -> R) -> (nat -> R)) (WellPosed : Prop)
  (T : R) (Wq : nat -> nat -> R) (bq : R)
  (brouwer_fixed_point :
     WellPosed -> maps_into K b -> exists xstar, K xstar /\ b xstar = xstar)
  (opial_km_convergence :
     forall alpha p0, 0 < alpha < 1 -> K p0 -> maps_into K b -> nonexpansive d K b ->
       (exists xstar, K xstar /\ b xstar = xstar) ->
       exists xstar, K xstar /\ b xstar = xstar /\ km_converges_to d b alpha p0 xstar)
  (jacobian_bound_implies_nonexpansive :
     opnorm2_le d (mscale (/ T) (mmul d (covmat m w v c) Wq)) 1 -> nonexpansive d K b)
  (Hwp : WellPosed) (Hmaps : maps_into K b)
  (T0 : 0 < T) (Hq : opnorm2_le d Wq bq)
  (HT : varv d m w v * varc d m w c * bq <= T * T) :
  forall alpha p0, 0 < alpha < 1 -> K p0 ->
    exists xstar, K xstar /\ b xstar = xstar /\ km_converges_to d b alpha p0 xstar.
Proof.
intros alpha p0 Halpha Hp0.
apply (km_existence_and_convergence d K b WellPosed brouwer_fixed_point opial_km_convergence
         Hwp Hmaps
         (jacobian_bound_implies_nonexpansive
            (attention_nonexpansive d m w v c w0 T Wq bq T0 Hq HT))
         alpha p0 Halpha Hp0).
Qed.
