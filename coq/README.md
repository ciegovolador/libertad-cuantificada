# Coq Formalization: *Libertad cuantificada y reglas de autómatas*

This directory formalizes the elementary, self-contained results of the paper
("Libertad cuantificada y reglas de autómatas", `manuscript/paper.md`) in Coq, using only
`Coq.Reals` (the standard library) — no MathComp, no Coquelicot. That is a
deliberate scope decision, not an oversight: see "Why no MathComp/Coquelicot"
below.

## Structure

```
coq/
├── _CoqProject
├── dune
├── check.sh              # headless verifier (see "How to check" below)
├── theories/
│   ├── FieldTheory.v      # Observacion 1 (b = S/Z), real proof
│   ├── Pursuit.v          # Observacion 2, Proposicion 2 (real MVT), real proofs
│   ├── Continuation.v     # Proposicion 3(i,iii,iv), Corolario 1, real proofs;
│   │                      # Proposicion 4 (general n) explicitly out of scope
│   ├── SlowRuleGameLQ.v           # 2x2 Routh-Hurwitz (from scratch; feeds Proposicion 14/
│   │                      # the 2x2 instance of Teorema 1, NOT Proposicion 9 --
│   │                      # Proposicion 9's own general-dimension Bendixson
│   │                      # bounds are out of scope, see SlowRuleGameLQ.v's header),
│   │                      # Proposicion 10 (LQ case, closed form), real proofs;
│   │                      # Lema 1 / Teorema 1 (general n) / Hecho 5 (Borkar)
│   │                      # explicitly out of scope
│   ├── Bisimulation.v     # Lema 2, a real from-scratch pigeonhole proof
│   ├── Classification.v   # Taxonomy types (Destiny, EpistemicStatus, F1-F8):
│   ├── PeriodicTable.v    # data, not theorems (reuses Classification's types)
│   ├── ThreeReadingTable.v   # vocabulary correspondence table: data
│   ├── SVDJacobianLyapunov.v # three-scale-ladder vocabulary: data
│   ├── BivectorLagrange.v # Proposicion 19, Proposicion 20 (general d;
│   │                      # corrected 2026-08-20, said "10, 11" -- stale
│   │                      # pre-2026-08-07-renumbering labels, collided
│   │                      # with the CURRENT Proposicion 11/12, which is
│   │                      # different content -- see BendixsonGeneralDim.v),
│   │                      # Lema 3 coefficient side, GENERAL dimension m
│   │                      # (Parte 2.5: lift/lift_restore/lift_restrict,
│   │                      # wcoef_*), Corolario 2 (LQ case) + action m=2
│   │                      # (iota_*), real proofs, 0 admits; action side
│   │                      # of Lema 3 at general m (Cl(m,0)) out of scope
│   ├── RedQueenIndependence.v    # Two Red Queens independence (RR1 ∧ ¬RR2
│   │                            # and RR2 ∧ ¬RR1 in LQ model, verified
│   │                            # with explicit witnesses)
│   ├── AntisymmetricFD_Bivector.v # Observacion 8: antisymmetric part of
│   │                              # the fluctuation-dissipation Jacobian
│   │                              # is nonzero in the free field (added
│   │                              # to _CoqProject 2026-08-20, missing
│   │                              # since its original commit 60b23ed)
│   ├── BendixsonGeneralDim.v # Proposicion 7 (Bendixson, general dim,
│   │                         # was 2x2-only) + Proposicion 11 complete
│   │                         # (i)/(ii)/(iii), was EMPTY -- no mathcomp,
│   │                         # sqrt-free throughout
│   ├── CliffordActionGeneralM.v # Lema 3 action side, general dimension m
│   │                             # -- CLOSED (2026-08-20): Cl(m,0)
│   │                             # axiomatized via its defining relations
│   │                             # (existence as hypothesis), full 3-case
│   │                             # commutator computation, extended by
│   │                             # induction on an explicit bound to a
│   │                             # GENERAL multi-coefficient bivector
│   │                             # against a general vector, any m
│   │                             # (lema3_action_general)
│   ├── BivectorE2GeneralDim.v # Proposicion 14(i) general m
│   │        # (e2(J)=e2(S_J)+||B_A||^2, pure trace algebra, no
│   │        # eigenvalues needed), 13(ii) m=3 concrete cross-product
│   │        # identity, 13(iii) m=3 cubic Routh-Hurwitz criterion --
│   │        # closed by degree reduction (hypothesize one real root,
│   │        # factor via a pure polynomial identity, reduce the
│   │        # quadratic factor to RouthHurwitzLQ.v's already-general
│   │        # 2x2 engine -- no new root machinery), 13(v) m=3 numeric
│   │        # refutation of Proposicion 12(a)'s slogan (added
│   │        # 2026-08-20); 13(iv) (eigenvalues of an antisymmetric
│   │        # matrix in S_J's metric) not attempted
│   ├── Corolario4TreeM2.v # Corolario 4 (arbol de decision, m=2), added
│   │        # 2026-08-20: exhaustive/exclusive 5-way split on
│   │        # (trSJ,detSJ,omega) + each branch's spectral content
│   │        # (real/complex eigenvalues, sign of real part), reusing
│   │        # Proposicion 12's det/trace split and RouthHurwitzLQ.v's
│   │        # already-general 2x2 quadratic root engine -- no new
│   │        # eigenvalue machinery built; the ODE phase-portrait names
│   │        # (nodo/espiral/etc. as literal orbit shapes) are Teorema
│   │        # 1's own vocabulary, not re-derived here
│   ├── GronwallExponentialDecay.v # Teorema 1(i), general n, item (c) of
│   │        # theories_native/SlowGameStability.v's own scope note
│   │        # (added 2026-08-20): the Gronwall step, V'(t)<=-kappa*V(t)
│   │        # => V(t)<=V(0)*exp(-kappa*t), general/standalone, WASM-
│   │        # compatible (Coq.Reals only). See LyapunovQuadraticDerivative.v
│   │        # below for item (b), also closed the same day
│   ├── LyapunovQuadraticDerivative.v # Teorema 1(i), general n, item (b)
│   │        # -- CLOSED (2026-08-20), and it turns out mathcomp-analysis
│   │        # was never needed: a curve into R^{n+1} is just n+1 ordinary
│   │        # real coordinate functions, so d/dt[theta(t)^T P theta(t)]
│   │        # along the linearized ODE delta-theta'=-J delta-theta
│   │        # reduces to finite-sum product/sum rules in plain Coq.Reals
│   │        # (V_deriv: the derivative equals -theta(t)^T Q theta(t),
│   │        # given the Lyapunov equation J^T P + P J = Q)
│   ├── LyapunovRayleighSandwich.v # the Rayleigh-sandwich rate certificate
│   │        # -- ported to WASM-compatible Coq.Reals (added 2026-08-20).
│   │        # theories_native/SlowGameStability.v has this same fact
│   │        # (pure algebra, no eigenvalues) but in native mathcomp,
│   │        # incompatible with the WASM track; without this port,
│   │        # GronwallExponentialDecay.v and LyapunovQuadraticDerivative.v
│   │        # sat in a different framework from the Rayleigh sandwich and
│   │        # could not actually be composed into one Coq proof
│   ├── Teorema1LocalStabilityAssembled.v # the full assembly (added
│   │        # 2026-08-20): given a Lyapunov certificate and a curve
│   │        # solving the linearized slow-game ODE, the curve's
│   │        # P-quadratic-form size decays exponentially -- chaining
│   │        # LyapunovRayleighSandwich.v + LyapunovQuadraticDerivative.v +
│   │        # GronwallExponentialDecay.v into one theorem. This IS
│   │        # Teorema 1(i) in general dimension, modulo (a) existence of
│   │        # P and (d) the Lyapunov linearization reduction, both still
│   │        # open (imported / classical, not narrowed by this file)
│   ├── PerturbationMeasurementVectorGamma.v # Proposicion 5 / the general "Principio
│   │        # (medicion por perturbacion)", part (d) only (added
│   │        # 2026-08-20): Gamma:=Du(v) (vectorized libertad-de-meta,
│   │        # Definicion 4 generalized) split as S+A -- margin identity
│   │        # w^T(I-Gamma)w=1-w^T S w (qform_antisym_zero, cited), the
│   │        # 3-regime classification via Rayleigh bounds on S (quad_ub/
│   │        # quad_lb, matching LyapunovRayleighSandwich.v's convention),
│   │        # and the eigenvalue real/imaginary-part bounds themselves --
│   │        # a direct instantiation of BendixsonGeneralDim.v's
│   │        # bendixson_real_part/bendixson_imag_part with Gamma's own
│   │        # S, A, not re-proved. Parts (a)/(b)/(c) of the Principio --
│   │        # including Proposicion 5's own headline vector-TFC identity
│   │        # -- are NOT covered: (b)/(c) need multivariate Frechet
│   │        # differentiability and a matrix-path Riemann integral, both
│   │        # unbuilt in this project; (a) is a one-line remark not worth
│   │        # a formal theorem on its own. Paper's own text still reads
│   │        # "No formalizado en Coq en este pase" for the parts not here
│   ├── Teorema1NonlinearPerturbation.v # Teorema 1(i), item (d) -- CLOSED
│   │        # (added 2026-08-21): the last honest gap flagged across
│   │        # GronwallExponentialDecay.v, LyapunovQuadraticDerivative.v,
│   │        # LyapunovRayleighSandwich.v, Teorema1LocalStabilityAssembled.v
│   │        # -- the Lyapunov linearization reduction, "a separate,
│   │        # classical, unmechanized step". Proved via the standard
│   │        # Lyapunov-indirect-method route: for the PERTURBED ODE
│   │        # theta'=-J theta+R(theta), if R's contribution to V' is a
│   │        # bounded fraction mu<1 of the dissipation (Hcross, the usual
│   │        # way to state "R is a small enough nonlinear remainder"
│   │        # without constructing Frechet differentiability from
│   │        # scratch), V still decays exponentially, at rate
│   │        # (1-mu)*lyap_rate (`theorema1d_nonlinear_decay`). Key reuse:
│   │        # LyapunovQuadraticDerivative.v's BigA/BigB/BigA_eq_BigB/
│   │        # inner_deriv turn out to be ODE-INDEPENDENT (only need P
│   │        # symmetric + theta differentiable); splitting
│   │        # thetaprime=thetaprime_lin+R(theta) lets BigA_after_ODE
│   │        # apply to thetaprime_lin VERBATIM, imported not re-derived.
│   ├── Teorema1InstabilityGrowth.v # Teorema 1(ii) -- CLOSED (added
│   │        # 2026-08-21): coq-verification-table.md had flagged this as
│   │        # "no intentado -- necesitaria un argumento de subespacio
│   │        # expansivo". Turns out not needed: V_deriv
│   │        # (LyapunovQuadraticDerivative.v) never assumed P positive
│   │        # definite -- only symmetry (HPsym) and the algebraic
│   │        # Lyapunov relation (HLyap). Specializing instead to P
│   │        # upper-Rayleigh-bounded and Q bounded ABOVE by a NEGATIVE
│   │        # multiple of the identity (`quad_ub n Q (-c)`, the exact
│   │        # same predicate from LyapunovRayleighSandwich.v, just a
│   │        # negative value -- no new definition) makes V grow at least
│   │        # exponentially whenever V(0)>0: an unbounded trajectory,
│   │        # i.e. instability, via an INDEFINITE quadratic Lyapunov
│   │        # function -- the standard Chetaev-style route to the
│   │        # linearization instability theorem (Khalil 2002 ch. 4, the
│   │        # same text paper.md already cites for Teorema 1(ii)), not
│   │        # an invariant-subspace construction. `gronwall_exp_growth`
│   │        # and `lyap_rayleigh_sandwich_growth` are literal sign-mirrors
│   │        # of GronwallExponentialDecay.v/LyapunovRayleighSandwich.v's
│   │        # own theorems (same MVT_cor3/Rayleigh-cross-bound technique);
│   │        # `exp_kt_deriv` is imported and reused verbatim -- it never
│   │        # depended on kappa's sign. Compiled clean first attempt.
│   ├── PerturbationMeasurementAxisProbe.v # Principio part (b), "sondeo eje por
│   │        # eje" (added 2026-08-21): Gamma's entries defined as
│   │        # per-axis derivable_pt_lim limits (`along`, direct reuse of
│   │        # Ranalysis1/Pursuit.v's own scalar machinery, one axis at a
│   │        # time -- no new differentiability primitive). Content is
│   │        # intentionally thin (close to definitional once Gamma is
│   │        # defined this way) but sets up exactly the representation
│   │        # PrincipioC.v needs for the segment restriction.
│   ├── PerturbationMeasurementSegmentTFC.v # Principio part (c), the vector TFC --
│   │        # Proposicion 5's own headline claim (added 2026-08-21):
│   │        # u(v2)-u(v1) = Gammabar(v2-v1), Gammabar := int_0^1
│   │        # Gamma(seg t) dt (`vector_TFC`). CLOSED, 0 admits -- the
│   │        # RiemannInt risk flagged in the part-(d)-only pass turned
│   │        # out not to apply: Coq.Reals.RiemannInt (RiemannInt_P20/29,
│   │        # FTC_P1, primitive, antiderivative_Ucte, RiemannInt_P10/13,
│   │        # Riemann_integrable_ext, RiemannInt_const_bound) is fully
│   │        # present in the coq-reals.coq-pkg bundle check.sh loads.
│   │        # g_k(t):=u_k(seg t) is an antiderivative of the chain-rule
│   │        # expression Dg_k (Hchain -- "u is C^1" mechanized through
│   │        # its consequence, same import-not-rederive convention as
│   │        # Pursuit.v's Hderiv); Coq's own canonical antiderivative
│   │        # (RiemannInt_P29, from continuity) differs from g_k by a
│   │        # constant that cancels at the endpoints
│   │        # (antiderivative_Ucte); RiemannInt_P20 relates that to
│   │        # RiemannInt itself; RiemannInt_P10/P13 pull the entrywise
│   │        # sum out of the integral by induction (`sum_integrable`,
│   │        # transparent Fixpoint, same technique as
│   │        # BendixsonGeneralDim.v's sum_f_R0_plus/scal). First integral
│   │        # construction anywhere in this project's Coq.
│   ├── FixedPointUniquenessOrbit.v # punto fijo UNICO + la orbita
│   ├── UniformDecreaseRate.v      # tasa uniforme fuera de la bola
│   ├── CoupledSmallGain.v         # small-gain, mapa de DOS jugadores
│   ├── ValueChannelCriterion.v    # no vacuidad: el canal de valor manda
│   ├── ValueChannelCoherentLocal.v # cV derivado: coherente vs localizado
│   ├── WeightedSmallGainEMA.v     # small-gain ponderado; la obstruccion EMA
│   ├── ConsensusLineEMA.v         # la recta de consenso: no hay ponderado
│   ├── SelfDistillationSpectrum.v # espectro {1, 1-(lam+beta)}; Obs 5ter
│   ├── SlowFlowCannotLearnStability.v # Obs 5 + criterio: no se aprende
│   ├── LyapunovGlobalStability.v  # estabilidad rápida, pieza 2: certificado V=||x-x*||^2
│   ├── PredictionErrorMovesWv.v   # que objetivo mueve Wv, y hacia donde
│   ├── AgreementCeiling.v        # el techo del acuerdo; el minimo lo pone
│   │                      # el mas fragil; la EMA colapsa la banda
│   ├── ContainmentAsymmetry.v    # P esta DENTRO de E: la ganancia cruzada
│   │                      # no es simetrica; el contenido es el que liga
│   ├── CeilingSpectralGap.v      # el techo del acuerdo ES el hueco espectral
│   │                      # a teacher congelado; beta compra velocidad
│   ├── SeparabilityFromCubeKeys.v # bsep NO es eleccion de modelo; el
│   │                      # acoplamiento ES el termino fuera de diagonal
│   ├── ContainmentForcesRotation.v # magnitudes cruzadas distintas ==>
│   │                      # antisimetria no nula; fraccion (R-1)/(R+1)
│   ├── RotationRequiresOppositeSigns.v # el discriminante: rotacion pide
│   │                      # b*c<0; la contencion sola NUNCA rota
│   ├── PursuitGivesOppositeSigns.v # persecucion-huida da el signo; y la
│   │                      # contencion APAGA la rotacion (presupuesto 1/R)
│   ├── PursuitMarginBridge.v     # el coeficiente del hueco ES el margen
│   │                      # de Pursuit.v; tricotomia exacta; RR1 vs RR2
│   ├── MonotonePursuitSigns.v    # el signo sale de MONOTONIA sola: el eje
│   │                      # de signo es de ORDEN, el de magnitud metrico
│   ├── ValueChannelNormDependence.v # cV es |Wv| en max-norm y |Wv|/R en
│   │                      # L1; el factor R ES la razon entre normas
│   ├── EffortReadingAmbiguity.v  # un evento, dos constantes: que cuenta
│   │                      # la coordenada del entorno NO esta decidido
│   ├── AttentionWeightedContainment.v # el factor de contencion es 1/w_j,
│   │                      # no R; el R tipico es el numero efectivo
│   ├── PositionalFreedomZeroSum.v # la atencion suma 1 ==> la libertad
│   │                      # POSICIONAL es de suma cero; la intrinseca no
│   ├── TippingBreaksPositionalDestiny.v # Schelling: la sensibilidad NO
│   │                      # se conserva; contencion = posicion x sensibilidad
│   ├── SaturationSetsSensitivity.v # la sensibilidad ES la distancia a la
│   │                      # saturacion; el compromiso cuesta libertad
│   ├── ProductMeasureBridgesWeights.v # el puente atencion<->coordenadas;
│   │                      # la contencion compone multiplicativamente
│   ├── ContainmentExponentialInDimension.v # la contencion crece como 2^n;
│   │                      # quien sos pesa exponencialmente menos que donde estas
│   ├── AttentionMultipliesActionAdds.v # el porque: el peso es PRODUCTO y
│   │                      # la conducta es SUMA sobre coordenadas
│   ├── SaturationKillsRotation.v # dos jugadores saturados no pueden
│   │                      # perseguirse: compromiso = quieto y agarrado
│   ├── SymmetricPairsAlwaysRotate.v # ...pero SOLO con asimetria diagonal:
│   │                      # entre iguales la saturacion no frena nada
│   ├── AsymmetryThresholdIsGeometricMean.v # |a-d| >= 2*sqrt(gP*gE); basta
│   │                      # volver rigido a UN jugador para poder frenar
│   │                      # decrece estrictamente en modulo
│   ├── TanhBoundGlobalContraction.v # tanh(x)<=x via MVT; contraccion
│   │                      # global |F(p)|<|p| con paso acotado
│   ├── TransportSignDichotomy.v  # el signo del transporte decide
│   │                      # acercarse vs alejarse del punto fijo
│   ├── ProductMeasureCubeKeysN2.v  # softmax sobre claves de cubo =
│   │                      # medida producto (n=2); conducta = tanh
│   ├── Proposicion21RuidoPositividad.v # Proposicion 21(ii) positivity
│   │        # half: rho^s > 0 for every T>0, rho := tanh(1/(n*T))
│   │        # (Apendice L.4, the CA-bridge kernel as the Bonami-Beckner
│   │        # noise operator). Reuses HopfieldResidualInstability.v's
│   │        # mytanh + tanh_pos (mytanh x > 0 for x > 0) -- the first
│   │        # reuse of tanh_pos itself, not just mytanh_derivable, in
│   │        # this codebase. Mechanizes the CONCLUSION of (ii) given
│   │        # (i)'s factorization identity as a prose-level fact, same
│   │        # import-not-rederive convention as Teorema 1's P>-0. (i)
│   │        # itself and (iii) remain unmechanized.
│   ├── Proposicion21iInstanciaRegla30.v # Proposicion 21(i), concrete
│   │        # instance: the factorization identity b=rho(3,2)*B_g,
│   │        # PROVEN (not assumed) for Rule 30, T=2 -- a pure algebraic
│   │        # identity in x:=exp(1/6), no numeric inequality needed
│   │        # anywhere. Closes what Corolario6InstanciaRegla30.v used
│   │        # to take as an assumed hypothesis.
│   ├── Corolario6InstanciaRegla30.v # Corolario 6, concrete instance:
│   │        # Rule 30, T=2, the coordinate-1 separation with subfunction
│   │        # g(0,0)=1, g(rest)=-1 otherwise (bias -1/2). Now fully
│   │        # hypothesis-free -- proves the sign flip (b<0 while
│   │        # phi(istar)=+1) for the actual attention value, not "given
│   │        # an assumed factorization" -- at this one witness, not the
│   │        # general n-case (still unmechanized, same as (i)/(iii)).
│   │        # Reuses Proposicion21RuidoPositividad.v's rho_pos (first
│   │        # cross-file reuse of that theorem) plus a from-scratch cube-
│   │        # monotonicity lemma and the stdlib's exp_le_3 (exp 1 <= 3,
│   │        # confirmed present via check.sh before trusting the name)
│   │        # to bound exp(1/3)<2 via cubing.
│   ├── LayerNormBound.v # two survivors of the retracted fast-stability/global-Lipschitz/a.s.-boundedness
│   │        # LayerNorm+spectral-norm investigation (registered here
│   │        # 2026-08-21 -- the file existed and compiled already, but
│   │        # was never added to this list or TEST_SUMMARY.md, an
│   │        # orphaned-registration gap caught by the project audit):
│   │        # `z_score_sum_sq_eq_n` (the z-score identity underlying
│   │        # "LayerNorm output has fixed norm sqrt(n)") and
│   │        # `residual_growth_bound` (self-distillation accumulation is
│   │        # linear, not exponential, in t -- confirming lambda' alone
│   │        # does NOT close a.s. boundedness). Both are exactly what the source
│   │        # file's own independent adversarial check names as
│   │        # surviving clean ("lo unico que sobrevive limpio para
│   │        # Coq"); everything else in that investigation (the Banach
│   │        # self-map argument, T-regime disjointness, Theta_0
│   │        # openness under spectral norm) has real, adversarially
│   │        # confirmed gaps and is NOT formalized here or anywhere.
│   │        # Fixed this pass (was never actually run before): a
│   │        # `Variable R : nat -> R.` shadowing bug that broke every
│   │        # later use of R as the reals type, an INR/simpl
│   │        # over-reduction, and one `nra` goal too complex for this
│   │        # jsCoq build's solver (replaced with an explicit
│   │        # Rle_0_sqr-based proof).
│   ├── RankOnePrimitives.v # Vec/Mat/bil/mvec/outer/vzero/vnonzero primitives
│   │        # plus the rank-1 algebra (sym_span_rank1, rank1_sym_parallel,
│   │        # all_vectors_eigen_scalar, rank_le_1_mmul_right/left) --
│   │        # foundational, imported by DisonanciaRankChain.v,
│   │        # GradientTiedReadUniqueness.v and PsdRepeller.v below.
│   │        # Registered here 2026-08-21 -- was in `_CoqProject` under
│   │        # neither this file nor README.md/TEST_SUMMARY.md despite
│   │        # being a load-bearing dependency of three other files
│   │        # already in the project, an orphaned-registration gap
│   │        # matching the one LayerNormBound.v had (see below).
│   ├── SlowRuleGameFrozenAtFastEquilibrium.v # the slow rule game has NO
│   │        # dynamics on the coupled map F of 2.2: at ANY fixed point of F
│   │        # with W_v injective, gbar == 0.  Free field, any lambda'.
│   │        # Chain: teacher_equals_player (p'=p at a fixed point) ->
│   │        # residual_fixed_point_forces_zero_behaviour (the self-
│   │        # distillation term cancels EXACTLY, so b=0 for every lambda')
│   │        # -> freeb_is_Wv_of_centroid (b = W_v <e>_w) ->
│   │        # free_slow_field_vanishes (both slow gradients are multiples
│   │        # of the same <e>_w); assembled in
│   │        # fixed_point_of_F_freezes_the_slow_game.  Hence J = D gbar = 0,
│   │        # so the Hopf crossing of Apendice K.1 (det J > 0) and
│   │        # Definicion 8 (0 not in spec J) have no instance on F.
│   │        # Built on RankOnePrimitives.v's delta/sum_delta.  Carries its
│   │        # own counterexample (w_slow_field_nonzero), so pruning the
│   │        # injectivity hypothesis breaks the build.  Added 2026-09-24.
│   ├── FourierWalshGeneralN.v # the finite Fourier-Walsh library the
│   │        # project declared it did not have, and with it Proposicion 21
│   │        # (i)/(ii)/(iii) at GENERAL n instead of one instance.
│   │        # The missing piece was a single step: the cube sum of a
│   │        # coordinatewise product FACTORIZES (fwcube_fubini).  The
│   │        # per-coordinate atoms were already in
│   │        # FourierWalshAtomosCoordenada.v; the product over the n
│   │        # coordinates was not.  prop21i_general_n gives the noise
│   │        # operator rho^|U| chi_U(istar) for every n/U/sign vector;
│   │        # prop21ii_* the threshold-free linear case;
│   │        # prop21iii_mean_dominates_general_n a QUANTITATIVE minority
│   │        # bound (stronger than the paper's limit argument).
│   │        # Not in ALL_THEORIES: its dependency isn't shipped either.
│   │        # Added 2026-09-24.
│   ├── FastEquilibriumNeedsOriginInHull.v # the EXISTENCE clause of fast
│   │        # stability, on F itself, general d and region count.  At a
│   │        # fixed point b = W_v <e>_w = 0, and <e>_w is a convex
│   │        # combination with STRICTLY POSITIVE softmax weights -- so an
│   │        # equilibrium exhibits the origin inside the regions' convex
│   │        # hull.  separated_regions_have_no_fast_equilibrium is a
│   │        # checkable NON-EXISTENCE certificate: exhibit one direction u
│   │        # seeing every region positively.  A third failure mode for
│   │        # fast stability, distinct from the repeller (R=2) and the
│   │        # multistability (satiated branch): failure by ABSENCE.
│   │        # The general converse needs coercive-minimum/compactness and
│   │        # is NOT proved; a witness shows it is not vacuous.
│   │        # Added 2026-09-24.
│   ├── DisonanciaRankChain.v # WASM port of rank(A_PE)<=1 under S_J=0
│   │        # (`rank_JPE_le1`, `APE_eq_JPE`, `rank_APE_le1`) -- registered
│   │        # here 2026-08-21, same orphaned-registration gap as
│   │        # RankOnePrimitives.v above.
│   ├── GradientTiedReadUniqueness.v # WASM port of the rank-one
│   │        # gradient-tied-read uniqueness chain (Observacion 10):
│   │        # `gradient_forces_scalar_transport`/`scalar_transport_gives_symmetry`/
│   │        # `obs6bis_iff`/`obs6bis_c_unique` -- registered here 2026-08-21,
│   │        # same orphaned-registration gap.
│   ├── SatiatedConvexity.v # `wcov_psd`/`wcov_pd_of_span` -- the satiated-branch
│   │        # convexity algebra behind Observacion 11 -- registered here
│   │        # 2026-08-21, same orphaned-registration gap.
│   ├── PsdRepeller.v # `expansive_of_psd_quad`/`strict_expansive_of_psd_quad`
│   │        # (Observacion 8's core norm-growth mechanism, general dimension)
│   │        # plus, added 2026-08-21 ("simplify by generalising"):
│   │        # `open_ball_repeller`, an ABSTRACT combinator -- any PSD-coercive
│   │        # M1 plus any not-too-large perturbation M2 (bounded via
│   │        # Cauchy-Schwarz + AM-GM, no eigenvalues, no Weyl import) stays
│   │        # PSD and strictly expansive. `outer_perturbation_bound`/
│   │        # `sigmaC_psd`/`bil_region_sum_eq` show how to build such an
│   │        # M1/M2 from region data for a SINGLE region; assembling the
│   │        # genuine multi-region average the source doc's own Sigma_C/
│   │        # E(Delta) use was attempted and deliberately backed out after
│   │        # finding a real bug (an unnormalized bound that doesn't scale
│   │        # with region count), not silently shipped. Also registered
│   │        # here 2026-08-21 -- same pre-existing orphaned-registration gap
│   │        # (this file dates to 2026-08-06).
│   ├── KrasnoselskiiMannConvergence.v # generic "nonexpansive b:K->K on a
│   │        # well-posed K has a fixed point (Brouwer, 1911) and its
│   │        # Krasnoselskii-Mann iterates converge to one (Opial, 1967)"
│   │        # combinator (added 2026-08-21) -- the single primitive the
│   │        # 2026-08-20 vectorization audit flagged as blocking Apendice
│   │        # K.3's general-N convergence, Apendice K.13/Observacion 11's
│   │        # satiated-convexity convergence, and the K.3 operator-norm-
│   │        # packaging row: each already has nonexpansiveness proved by
│   │        # other means but stopped short of this step. Brouwer's and
│   │        # Opial's theorems are IMPORTED as explicit hypotheses (this
│   │        # project has no general topology library), matching the
│   │        # Hecho 5/Borkar and Lyapunov-certificate-existence convention
│   │        # elsewhere; `km_existence_and_convergence` assembles them
│   │        # into exactly the paper's own "Lema (cierre via
│   │        # Krasnoselskii-Mann)" (Apendice K.3) -- corrected in the same
│   │        # pass per the 2026-08-21 deep audit (M2/M3): K must be
│   │        # BOUNDED for Brouwer (not just closed), and alpha must be
│   │        # strictly in (0,1), not (0,1] (alpha=1 is plain Picard
│   │        # iteration and provably fails to converge in general). The
│   │        # bridge to the concrete attention map b's non-expansivity
│   │        # (formerly native mathcomp only) is now ported and assembled
│   │        # -- see AttentionNonExpansiveGeneralDim.v/
│   │        # DampedWiringKMConvergence.v below (2026-08-24), for the
│   │        # ABSTRACT threshold; the paper's literal Wq/Wk/Wv/RE threshold
│   │        # still needs its own port.
│   ├── BaillonHaddadSatiatedConvergence.v # closes Observacion 11's
│   │        # remaining gap: shows the satiated branch's gradient step
│   │        # S(x):=x-(2/L)grad(phi(x)) satisfies KrasnoselskiiMannConvergence.v's
│   │        # `nonexpansive` hypothesis, via Baillon-Haddad (1977)
│   │        # cocoercivity. Baillon-Haddad's own content, and the
│   │        # existence of phi's unique minimizer, are IMPORTED as
│   │        # explicit hypotheses (same convention as Brouwer/Opial in
│   │        # KrasnoselskiiMannConvergence.v) -- what's newly proved is
│   │        # the algebraic reduction itself
│   │        # (`cocoercive_gradient_gives_nonexpansive`), which never
│   │        # existed in this project's Coq before 2026-08-21, plus the
│   │        # final assembly (`satiated_branch_converges`). Added
│   │        # 2026-08-21. Extended 2026-08-22 with the complementary
│   │        # c>0 branch (`monotone_gradient_gives_expansive`/
│   │        # `strict_monotone_gradient_gives_strictly_expansive`,
│   │        # section `ExpansiveBranch`) -- same technique, elementary
│   │        # gradient monotonicity imported instead of cocoercivity
│   │        # (weaker hypothesis, no L needed).
│   ├── FluctuationDissipationGeneralDim.v # Tier 0 of
│   │        # sources/campo-libre-ataque-plan-2026-08-22.md (attacking the
│   │        # free-field la estabilidad rápida problem): generalizes
│   │        # FluctuationDissipation.v's scalar (d=1) Jacobian identity to
│   │        # general dimension, entry by entry
│   │        # (`fluctuation_dissipation_general_dim`), for a genuinely FREE
│   │        # V (no tied-gradient assumption). Reuses PerturbationMeasurementAxisProbe.v's
│   │        # `along` coordinate-line-restriction idea; re-derives the
│   │        # chain rule locally since the restricted exponent is AFFINE
│   │        # in the line parameter (an extra per-region constant term
│   │        # FluctuationDissipation.v's own linear alpha doesn't have).
│   │        # Prerequisite for Tier 1 (not yet attempted). Added 2026-08-22.
│   ├── MonotoneForcesGradientTied.v # "full resolution" pass on the
│   │        # well-motivated SUB-problem: within the linear-tied family
│   │        # V_i:=A*C_i (Observacion 10's own object), is "monotone"
│   │        # a strictly bigger class than "gradient"? Answer: NO --
│   │        # `monotone_forces_scalar_transport` shows monotonicity
│   │        # required for every realizable rank-1 covariance forces
│   │        # A=c*Wq^T, c<=0, the exact tied-satiated line
│   │        # GradientTiedReadUniqueness.v already characterizes for the
│   │        # STRONGER gradient hypothesis. New algebra: the equality
│   │        # case of Cauchy-Schwarz, and "a quadratic nonpositive for
│   │        # every real t forces both coefficients pinned" -- neither
│   │        # needs eigenvalues, does not touch the deferred spectral
│   │        # wall. Reuses `all_vectors_eigen_scalar`/`Hchain` from
│   │        # GradientTiedReadUniqueness.v directly. Added 2026-08-22.
│   ├── NearTiedLineLocalStability.v # Tier 1 of the free-field attack --
│   │        # the piece that actually EXTENDS what's proven (not just
│   │        # confirms a boundary): generalizes Observacion 9's
│   │        # local-stability threshold (currently d=1 only) to general
│   │        # dimension, near the tied line. Avoids the spectral wall
│   │        # entirely by using an explicit Lyapunov/norm argument
│   │        # (same style Observacion 6/9 already use -- an explicit
│   │        # eta-threshold, never a bare eigenvalue claim) instead of
│   │        # computing eigenvalues of a non-symmetric Jacobian.
│   │        # `near_tied_line_local_stability`: M1 (tied-satiated part,
│   │        # r0-coercive) plus M2 (perturbation, bounded by DC<r0) plus
│   │        # a Lipschitz bound L on the sum gives strict contraction for
│   │        # eta below the explicit threshold 2(r0-DC)/L^2. Reuses
│   │        # PsdRepeller.v's `nsq_step_expand`/`bil_matadd` (built for
│   │        # the repelling case) sign-flipped. Added 2026-08-22.
│   ├── TiedLineMultiRegionInstance.v # Closes the "adjacent, not linked"
│   │        # gap between Tier 1's ABSTRACT combinator and the real
│   │        # multi-region Sigma_C/E(Delta) objects: instantiates
│   │        # NearTiedLineLocalStability.v's M1/M2/Hcoercive/HL against
│   │        # concrete region-indexed data. The crux fix:
│   │        # `Hpert_instance` derives the perturbation bound DC from
│   │        # elementary per-region Cauchy-Schwarz+AM-GM bounds, dividing
│   │        # the region SUM by INR(Rm+1) so the two factors of (Rm+1)
│   │        # -- one from summing Rm+1 per-region bounds, one from the
│   │        # averaging denominator -- cancel exactly, giving a bound
│   │        # genuinely independent of region count (the normalization
│   │        # PsdRepeller.v's own header flags as missing/unattempted).
│   │        # Hcoercive/HL stay explicit hypotheses on the concrete
│   │        # M1tied/M2pert objects (same convention as
│   │        # `open_ball_repeller`) -- turning "the C_i affinely span"
│   │        # into a numeric margin r0, or bounding an operator norm,
│   │        # needs eigenvalues/compactness this WASM build doesn't have.
│   │        # Added 2026-08-22.
│   ├── LinearizationImpliesLocalStability.v # The CORRECTED Tier 2: on
│   │        # closer reading, the original MVT+Banach sketch for Tier 2
│   │        # answered a harder question than what Tier 1 actually
│   │        # proves (a uniform-in-p Jacobian bound Tier 1 never
│   │        # established). What Tier 1 DOES give -- the linearization
│   │        # at a fixed point strictly contracts -- is exactly what the
│   │        # discrete-time indirect/Lyapunov method needs.
│   │        # `linearization_implies_local_stability`: given a linear
│   │        # part that contracts (`Hlinear_contraction`, feed it Tier
│   │        # 1's explicit ratio) plus an explicit o(|x|) remainder bound
│   │        # on how far the real nonlinear field deviates from its own
│   │        # linearization (`HRem_bound`, imported as a hypothesis --
│   │        # same convention as Baillon-Haddad/Brouwer/Opial elsewhere),
│   │        # the ACTUAL nonlinear discrete step strictly contracts too,
│   │        # on an explicit ball of radius rho -- genuine local
│   │        # asymptotic stability of the fixed point for the real
│   │        # dynamics, not just its linear approximation. Proof:
│   │        # `nsq_step_nl_expand` (same style as `nsq_step_expand`) plus
│   │        # a division-free Cauchy-Schwarz/AM-GM cross-term bound
│   │        # (`dot_young`, generalizing `dot_prod_upper_bound`/
│   │        # `outer_perturbation_bound` to unbounded vectors). Compiled
│   │        # clean on the first attempt. Added 2026-08-22.
│   ├── AttentionNonExpansiveGeneralDim.v # Ports OperatorNormAttention.v's
│   │        # (native mathcomp) general-dimension non-expansivity chain
│   │        # into THIS project's WASM Coq.Reals convention, re-derived
│   │        # (not imported -- toolchains are incompatible) against
│   │        # BendixsonGeneralDim.v's dotp/nsq/mv. New pieces the WASM side
│   │        # didn't have: weighted_cauchy_schwarz_uncentered (the
│   │        # UNcentered weighted Cauchy-Schwarz -- PopoviciuVarianceBound.v's
│   │        # own weighted_cauchy_schwarz is the centered version and
│   │        # doesn't fit here), covmat/varv/varc/cov_mul/opnorm2_le_cov
│   │        # (the covariance operator-norm bound, dimension d and region
│   │        # count m general), and mmul/mscale/opnorm2_le_mul/
│   │        # opnorm2_le_scale (matrix composition/scaling algebra --
│   │        # BendixsonGeneralDim.v only ever needed opnorm2_le for a
│   │        # single fixed matrix). `attention_nonexpansive`: the abstract
│   │        # threshold, given opnorm2_le d Wq bq and
│   │        # Var_w(V)Var_w(C)*bq<=T^2. 0 Admitted, coqc native code 0,
│   │        # ./coq/check.sh code 0. Added 2026-08-24.
│   ├── DampedWiringKMConvergence.v # The final assembled closure: composes
│   │        # attention_nonexpansive (above) with
│   │        # KrasnoselskiiMannConvergence.v's combinator into ONE theorem
│   │        # (damped_wiring_km_convergence) -- existence + KM convergence
│   │        # for the damped-wiring regime, general dimension, given the
│   │        # paper's K.3 threshold on T. Could not Require Import
│   │        # KrasnoselskiiMannConvergence.v directly: check.sh inlines
│   │        # dependencies as flat source (no module namespacing), and that
│   │        # file's own top-level dotp/nsq collide with
│   │        # BendixsonGeneralDim.v's ("dotp already exists") when both are
│   │        # combined. Resolved by re-deriving KM's small iteration/
│   │        # convergence machinery locally against the shared dotp d/
│   │        # nsq d, matching BaillonHaddadSatiatedConvergence.v's own
│   │        # documented choice to do the same for the same reason. Three
│   │        # hypotheses cited, not derived (Brouwer, Opial, and the MVT
│   │        # step "Jacobian operator-norm bound implies b itself is
│   │        # nonexpansive" -- general multivariate calculus this project's
│   │        # Coq.Reals-only toolchain doesn't have). 0 Admitted, coqc
│   │        # native code 0, ./coq/check.sh code 0. Added 2026-08-24.
│   │        # UPDATE 2026-08-24 (same day): the MVT step named above is no
│   │        # longer a structural wall -- see JacobianSegmentIntegralBound.v
│   │        # below, [nonexpansive_from_jacobian_bound]. Wiring THIS file's
│   │        # own [jacobian_bound_implies_nonexpansive] hypothesis to it
│   │        # needs a concrete Jacobian formula + differentiability proof
│   │        # for the actual softmax-attention map, which is a separate,
│   │        # still-open piece (same "differentiating softmax isn't
│   │        # mechanized" gap this project already flags elsewhere) -- not
│   │        # done in this pass.
│   ├── JacobianSegmentIntegralBound.v # Found via a missing-connections
│   │        # pass (sources/mvt-segmento-hueco-convergente-2026-08-24.md):
│   │        # three separate files cite the SAME mean-value-theorem/
│   │        # segment-integral gap almost verbatim as "out of scope, this
│   │        # WASM Coq.Reals build doesn't have this kind of calculus" --
│   │        # DampedWiringKMConvergence.v's own jacobian_bound_implies_
│   │        # nonexpansive (above), and BaillonHaddadSatiatedConvergence.v's
│   │        # cocoercive_gradient/monotone_gradient (both branches of
│   │        # Observacion 11). This file closes that gap GENERICALLY,
│   │        # reusing PerturbationMeasurementSegmentTFC.v's vector_TFC (b(v2)-b(v1) =
│   │        # Gammabar*(v2-v1), Gammabar := int_0^1 Jacobian(seg t) dt,
│   │        # Coq.Reals.RiemannInt, confirmed loading under check.sh) --
│   │        # nobody had connected it to these three structurally
│   │        # identical hypotheses before. Core new result:
│   │        # [gammabar_opnorm2_le]: pointwise opnorm2_le<=1 on the
│   │        # Jacobian along a segment implies opnorm2_le<=1 for the
│   │        # segment-AVERAGED Jacobian too -- proved via polarization
│   │        # (int_0^1 nsq(F(t)-w)dt = int nsq(F(t))dt - nsq(w) >= 0, same
│   │        # no-square-roots style as this project's other Cauchy-Schwarz
│   │        # arguments), needing a from-scratch generic "pull a finite
│   │        # sum through RiemannInt" combinator ([sum_integrable_gen]/
│   │        # [sum_integral_eq_gen], generalizing PrincipioC.v's own
│   │        # file-specific version). Composed with vector_TFC:
│   │        # [nonexpansive_from_jacobian_bound] -- given a map's Jacobian
│   │        # (Gamma) satisfies opnorm2_le<=1 at every point of a segment
│   │        # (Hbound) and the map is C^1 via that Jacobian (Hchain, same
│   │        # citation convention as vector_TFC's own), the map itself is
│   │        # nonexpansive between the segment's endpoints -- proved, not
│   │        # cited. HONEST SCOPE: this closes the segment-integral STEP
│   │        # itself; it does NOT derive Hchain/Hbound for any concrete b
│   │        # (differentiating softmax attention, or proving a concrete
│   │        # Jacobian's pointwise operator-norm bound) -- that stays a
│   │        # separate, still-open instantiation task per map, same
│   │        # already-flagged gap as "differentiating softmax isn't
│   │        # mechanized" elsewhere in this project. 0 Admitted, coqc
│   │        # native code 0, ./coq/check.sh code 0. Added 2026-08-24.
│   ├── AttentionNonExpansivePaperThreshold.v # Closes D3's last remaining
│   │        # piece: ports OperatorNormAttention.v's [var_le_second_moment]/
│   │        # [Vv]/[Cc]/[Vbar]/[Cbar]/[varv_bound]/[varc_bound]/
│   │        # [attention_nonexpansive_paper] (native mathcomm) to WASM, so
│   │        # the paper's LITERAL threshold T>=||Wq||||Wk||||Wv||R_E^2
│   │        # (not just AttentionNonExpansiveGeneralDim.v's abstract-bq
│   │        # form) is now Coq-verified in general dimension, both
│   │        # toolchains. Part 1: [var_le_second_moment] -- the weighted
│   │        # centered-variance <= second-moment bound (Var_w(u) <=
│   │        # E_w[u^2] when weights sum to 1), proved via polarization
│   │        # (same no-square-roots style as JacobianSegmentIntegralBound.v),
│   │        # not previously on the WASM side. Part 2: [Vv]/[Cc] :=
│   │        # Wv/Wk applied to basis vectors e_j; [Vbar]/[Cbar] their
│   │        # weighted means; [vC]/[cC] the centered versions fed into
│   │        # AttentionNonExpansiveGeneralDim.v's [covmat]/[varv]/[varc]/
│   │        # [attention_nonexpansive] directly (that file's "v/c already
│   │        # centered" convention is exactly what this section supplies).
│   │        # [varv_bound]/[varc_bound]: Var_w(V)<=||Wv||^2 R_E^2 and
│   │        # symmetrically for C, composing var_le_second_moment with the
│   │        # opnorm2_le hypotheses on Wv/Wk and the R_E bound on e_j.
│   │        # [attention_nonexpansive_paper]: the final assembly, exactly
│   │        # the paper's own K.3 threshold statement. Same honest scope as
│   │        # AttentionNonExpansiveGeneralDim.v (norm algebra given D_p b =
│   │        # (1/T)Cov_w(V,C)Wq; differentiating softmax itself still not
│   │        # mechanized). 0 Admitted, coqc native code 0, ./coq/check.sh
│   │        # code 0. Added 2026-08-25.
│   ├── BanachContractionDecay.v # a general-dimension Banach
│   │        # fixed-point theorem, closed in full (2026-08-31): given a
│   │        # c-contraction b (0<=c<1) and x0, the Picard sequence
│   │        # xseq k := b^k x0 -- Cauchy bound between ANY two iterates
│   │        # (nrm_xseq_dist_any, via nrm_triangle3 telescoping + the
│   │        # geometric partial-sum identity tech3), a limit pstar per
│   │        # coordinate (Coq.Reals' own R_complete), assembled into
│   │        # vector convergence (CV_plus/CV_mult over the finite sum of
│   │        # squared coordinates), b's Lipschitz property plus a squeeze
│   │        # argument giving pstar IS a fixed point
│   │        # (xseq_limit_is_fixed_point), and uniqueness direct from
│   │        # c<1 (banach_fixed_point_unique). Closes K.3's general-R
│   │        # row for real: existence+uniqueness, not just
│   │        # existence+convergence-to-SOME-fixed-point (Krasnoselskii-
│   │        # Mann/Opial, which never gave uniqueness). 0 Admitted,
│   │        # coqc native code 0, ./coq/check.sh code 0, 30 Qed.
│   ├── SatiatedCocoercivityDischarge.v # P1 from the 2026-08-28
│   │        # full-project audit: wires SatiatedDescentLemma.v's
│   │        # satiated_cocoercive into BaillonHaddadSatiatedConvergence.v's
│   │        # Section SatiatedBranch to literally discharge the
│   │        # cocoercive_gradient Hypothesis (rather than leave it as an
│   │        # abstract imported fact) -- mirrors SatiatedBranchExpansive.v's
│   │        # own precedent for the complementary c>0 branch: re-derives
│   │        # the short final assembly step locally (nsq/dist2/S/
│   │        # S_diff_pointwise/S_diff_nsq/dist2_gradient_step_expand/
│   │        # dotp_sym) to avoid the documented Vec/dotp/vsub collision,
│   │        # and applies it DIRECTLY to the concrete grad/
│   │        # satiated_cocoercive this project already has.
│   │        # [satiated_cocoercive_gives_nonexpansive]: S(x):=x-(2/Lc)*
│   │        # grad(x) is nonexpansive between any two points, real field,
│   │        # general dimension and region count -- Observacion 11's c<0
│   │        # branch nonexpansivity step, end to end, with NO Hypothesis
│   │        # left uninstantiated in this specific chain (Opial convergence
│   │        # and the fixed-point existence stay imported, as always --
│   │        # a separate, different piece). 0 Admitted, coqc native code 0,
│   │        # ./coq/check.sh code 0. Added 2026-08-28.
│   ├── AggregateWedgeNormObservacion12.v # third blocker the 2026-08-28
│   │        # full-project audit found: Observacion 12's row was marked
│   │        # unattempted, but it depends only on Proposicion 15(i)/(ii)
│   │        # (already closed in BivectorLagrange.v) -- "el ensamblaje no
│   │        # esta hecho." Simpler assembly than the paper's own
│   │        # "Pythagoras over the orthonormal Lambda^2 basis" proof:
│   │        # wedge bilinearity means the aggregate bivector
│   │        # sum_i w_i(delta_{i*}/\delta_i) IS the single wedge
│   │        # delta_{i*}/\w (already implicit in wcoef's component
│   │        # formula), so lagrange_identity applied to (delta i*, w)
│   │        # plus one new "picking" lemma (ip_delta_left, mirrors the
│   │        # file's own ip_delta_self) gives the whole identity in one
│   │        # step. [observacion12_aggregate_wedge_norm]: ||delta_{i*}/\
│   │        # w||^2 = ||w||^2 - w_{i*}^2, general dimension. Honest
│   │        # scope: proves the EQUALITY half only -- the paper's
│   │        # follow-on bound (<=1-w_{i*}) is a separate elementary
│   │        # probability-simplex fact, not attempted. 0 Admitted,
│   │        # ./coq/check.sh code 0. Added 2026-08-28.
│   ├── Observacion5GradWvZero.v # 2026-08-28, 3rd audit pass: mechanizes
│   │        # the "trivial calculus fact, never mechanized" the table
│   │        # flagged -- Z_X's formula (alpha_j from Wq/Wk only) never
│   │        # references Wv at all, so dF_X/dWv=0 for every entry/every
│   │        # direction. [observacion5_dWv_zero]: for an ARBITRARY curve
│   │        # of Wv-variation, Fcal composed with it is constant --
│   │        # derivable_pt_lim_const, one line, since Fcal's own Coq term
│   │        # never mentions the curve at all. 0 Admitted, check.sh code
│   │        # 0.
│   ├── Observacion14GenericIndependence.v # 2026-08-28, 3rd audit pass:
│   │        # builds the witness construction RedQueenIndependence.v's
│   │        # own comment (labelled "Observacion 4" pre-renumbering)
│   │        # argues FROM but never itself mechanizes. u(x):=gamma*x has
│   │        # u'(v)=gamma for every v (const_mul_deriv2-style, re-derived
│   │        # locally); one-hot-at-0 vectors give <V1P,V1E>=s for any
│   │        # target value s. [observacion14_independence]: for any
│   │        # gamma,s, both halves exist as visibly independent
│   │        # constructions sharing no data. 0 Admitted, check.sh code 0.
│   ├── CouplingNonMyopicLQ.v # 2026-08-28: attacks the top-ranked
│   │        # direction from sources/coupling-modification-exploration-
│   │        # 2026-08-28.md -- the myopic slow-game Jacobian J (Lema
│   │        # 2(ii)) freezes x; the non-myopic alternative differentiates
│   │        # each player's REDUCED objective through the fast
│   │        # equilibrium (Proposicion 6(iii)'s correction term). NOT
│   │        # Proposicion 9(vi) (checked first): (vi) only certifies
│   │        # differential-Nash AT theta*=0 via the diagonal Hessian
│   │        # entries; this file assembles the FULL non-myopic Jacobian
│   │        # J^full and compares its STABILITY to J's, which (vi) never
│   │        # does. Closed form: J^full = D*J, D:=diag(J11,J22), so
│   │        # det(J^full) = J11*J22*det(J) (pure ring identity). Since
│   │        # det(J) > 0 always (detJ_pos, already proved), sign(det
│   │        # J^full) = sign(J11*J22) -- NOT always positive.
│   │        # [nonmyopic_saddle_at_myopic_cycle_boundary]: at a0=0,c0=2
│   │        # (admissible, exactly Proposicion 9(iv)'s own "ciclo exacto"
│   │        # boundary, where the MYOPIC dynamics is a neutral center),
│   │        # the NON-MYOPIC dynamics is a genuine SADDLE (det=-2<0) --
│   │        # same fixed point, qualitatively different local stability
│   │        # depending on whether the correction term is used.
│   │        # EXTENDED same day: [detJfull_neg_iff_region] -- the FULL
│   │        # region, not just one witness: det(J^full) < 0 (a saddle)
│   │        # exactly when a0 < -1 or c0 > 1, within the admissible
│   │        # domain. An open region of parameter space, not a single
│   │        # point -- e.g. a0=-2 admits c0 in (-0.5,0.5), all of it in
│   │        # the disagreement region, most nowhere near the "ciclo
│   │        # exacto" boundary. Forward direction of the region
│   │        # characterization needs no admissibility hypothesis at all
│   │        # (a negative product forces one factor negative); backward
│   │        # needs it, to rule out the OTHER factor also flipping sign.
│   │        # 0 Admitted, check.sh code 0. Honest scope: LQ case
│   │        # only, general dimension not attempted (needs the
│   │        # linear-algebra library SlowRuleGameLQ.v's own header
│   │        # already flags as unavailable in this WASM toolchain).
│   │        # EXTENDED again same day: [unilateral_safety] -- the
│   │        # contrapositive read as a player-side rule (sources/
│   │        # player-agency-coupling-modification-2026-08-28.md): if P
│   │        # keeps a0>=-1 and E keeps c0<=1, NEITHER ONE ALONE can
│   │        # trigger the saddle -- no coordination, no knowledge of the
│   │        # other's parameter needed. A one-line consequence of
│   │        # detJfull_neg_iff_region, not new math -- a different,
│   │        # actionable reading of the same fact. 10 Qed total.
│   ├── DelayedCouplingLQ.v # 2026-08-28: attacks direction (c) from
│   │        # sources/coupling-modification-exploration-2026-08-28.md
│   │        # §2(c), the exploration's own highest-novelty/lowest-
│   │        # pedigree candidate -- no existing paper text names this
│   │        # direction at all (unlike the free-field fast-stability problem,
│   │        # checked first and confirmed the paper's own standing open
│   │        # question, referenced 8+ times). Answers the exploration's
│   │        # speculative question for k=1 (LQ case): does observing the
│   │        # other player with a delay induce a Hopf bifurcation, even
│   │        # where the undelayed system is stable? NO, for k=1: the
│   │        # 4-dimensional homogeneous matrix M1 (one extra delay step,
│   │        # a length-2 history buffer per channel) satisfies the clean
│   │        # REAL matrix identity M1^4 = alpha*beta*Id
│   │        # [Mstep1_fourth_eq] -- no complex numbers, no eigenvalue
│   │        # theory, pure `ring`, verified numerically before writing
│   │        # any Coq (matches Proposicion 9(i)'s own undelayed M0^2 =
│   │        # alpha*beta*Id exactly, k=0 case of the same pattern).
│   │        # Consequence [delayed_k1_generation_factor_to_zero]: the
│   │        # SAME admissibility threshold |alpha*beta|<1 as the
│   │        # undelayed case gives convergence -- delay slows the rate
│   │        # (the same alpha*beta factor now needs 4 steps instead of 2
│   │        # to apply once) but does not break stability. 0 Admitted,
│   │        # check.sh code 0, 4 Qed. Honest scope: k=1 only -- the
│   │        # pattern generalizes (verified numerically for k=0..3) but
│   │        # general-k is not mechanized (would need an indexed
│   │        # length-(k+1) history buffer and induction on k, real
│   │        # additional infrastructure, named as the natural next step
│   │        # not attempted here). Not yet integrated into the paper --
│   │        # exploratory research, same status as the exploration doc
│   │        # it answers a question from.
│   ├── GeneralPureDelayGeneration.v # 2026-08-28: "simplify by
│   │        # generalizing" (this project's own named pattern) applied to
│   │        # DelayedCouplingLQ.v's own honest-scope gap -- general-k was
│   │        # flagged as needing "an indexed history buffer type and
│   │        # induction on k, real additional infrastructure," not
│   │        # attempted. Turns out no such buffer is needed: for x : nat
│   │        # -> R satisfying a pure length-m delay recursion x(s+1) =
│   │        # b*x(s-m) (no self-term, exactly the crossing-channel shape
│   │        # DelayedCouplingLQ.v's Mstep0/Mstep1 already instantiate at
│   │        # m=0,1), sampling every (m+1) steps collapses it to a plain
│   │        # scalar geometric sequence: [pure_delay_generation] --
│   │        # x(n*(m+1)+r) = b^n * x(r), proved by induction on the
│   │        # GENERATION count n alone, not on m -- one clean argument
│   │        # covers every delay length at once, recovering
│   │        # DelayedCouplingLQ.v's k=1 case as a special instance instead
│   │        # of a separate proof. [pure_delay_generation_to_zero]: the
│   │        # admissibility threshold |b|<1 gives decay for EVERY m, proved
│   │        # once. 0 Admitted, check.sh code 0, 2 Qed. Honest scope:
│   │        # closes general-k for the PURE cross-coupling family only --
│   │        # checked by hand that `SatiatedDelayedCouplingLQ.v`'s own
│   │        # recursion (nonzero self-term) is NOT an instance of this
│   │        # abstract fact; its own general-k gap needs a different
│   │        # argument and stays open.
│   ├── SatiatedDelayedCouplingLQ.v # 2026-08-28: closes the SATIATED-branch
│   │        # half of direction (c) that DelayedCouplingLQ.v explicitly
│   │        # leaves open (its own scope line says it covers the crossing
│   │        # closure only). Faithful LQ reduction of Definicion 1's
│   │        # fast layer on the satiated branch (p' = p + eta*b,
│   │        # b = -grad phi): one region, rho := eta*slope, difference
│   │        # channel d = p - e. k=0: d' = (1-2rho)*d, stable iff
│   │        # 0<rho<1 [k0_stable_iff]. k=1 delayed read:
│   │        # d_{t+1} = (1-rho)d_t - rho*d_{t-1}, char poly
│   │        # lambda^2 - (1-rho)lambda + rho of the companion
│   │        # [[1-rho,-rho],[1,0]]; Schur-Cohn on the (tr,det) pair
# (1-rho,rho)
│   │        # -- real-inequality convention, BivectorDiscreteSchurCohn.v,
│   │        # no eigenvalue-existence import -- stable iff 0<rho<1
│   │        # [k1_stable_iff]. ANSWER: delay preserves the admissible
│   │        # region EXACTLY [satiated_delay_preserves_admissible_region,
│   │        # satiated_delay_threshold/_k1]; no delay-induced instability
│   │        # inside the admissible region. What changes is the TYPE of
│   │        # the marginal mode at the shared boundary rho=1: k=0 has the
│   │        # real eigenvalue -1 (period-2) [k0_marginal_at_one], k=1 has
│   │        # the complex-conjugate pair +-i of lambda^2+1 ON the unit
│   │        # circle [lambda2_one_pair_on_unit_circle] -- the linear
│   │        # Neimark-Sacker/discrete-Hopf signature, at the SAME rho=1,
│   │        # not earlier [satiated_delay_boundary]. Neutral "course" mode
# survives:
│   │        # p+e exactly invariant at k=0 [k0_sum_preserved], constant
# history fixed at k=1
│   │        # [k1_constant_history_fixed]. 0 Admitted, check.sh code 0,
# 16 Qed.
│   │        # Honest scope: k=1 mechanized + numeric k=1,2,3 (general
# k:
│   │        # indexed history buffer); linear/LQ level (Schur as working
│   │        # definition of stability, whole WASM track's convention);
# nonlinear
│   │        # cocoercivity re-derivation for the augmented delayed map
│   │        # still open (the exploration's own flag). Not integrated
# into
│   │        # the paper -- exploratory research, same status as its
│   │        # answer document.
│   ├── SatiatedDelayedGeneralK.v # 2026-08-28: closes the honest-scope
│   │        # gap (i) of the row above -- the satiated branch's OWN
│   │        # general-k, the genuinely different argument that
│   │        # `GeneralPureDelayGeneration.v`'s inter-generation sampling
│   │        # trick was verified (by hand, in that file's own note) NOT
│   │        # to cover: nonzero self-term (1-rho)d_t. Char poly
│   │        # lambda^(k+1)-(1-rho)lambda^k+rho; modulus chain gives the
│   │        # real sandwich (1-rho)t^k+rho <= t^(S k) <= (1-rho)t^k+rho
│   │        # at t:=|l|, t>=1 [tri_poly_bound; cabs2_delayed_satiated_
│   │        # bound + Rsqr_le_abs_0]; the equation forces equality, i.e.
│   │        # t=1 [tri_poly_eq_forces] -- a real possibility the chain
# admits.
│   │        # KEY structural decision: strict contradiction for the
# interior
│   │        # comes from COMPLEX arithmetic [root_unit_none]: at |l|=1
│   │        # the equation unfolds (Cauchy-Schwarz via cabs2_delayed_
│   │        # expand) to force l^k=-1, then l=1, then l^k=1,
# contradiction.
│   │        # Theorem satiated_delay_general_k_root_inside: every root
│   │        # lies STRICTLY inside the unit disk for 0<rho<1 -- NO Hopf
│   │        # crossing on the satiated branch at any k (generalizes the
│   │        # k=1 +-i pair). Boundary: satiated_delay_general_k_boundary
│   │        # _roots_unit, rho=1 (l^(k+1)=-1) -> |l|=1 via the
│   │        # Rabs/Rsqr chain -- marginal roots stay ON the circle at
# the
│   │        # SAME rho=1. Same dependency-free infrastructure as the
│   │        # rest of the LQ line (Reals+Lra only). 0 Admitted,
# check.sh
│   │        # code 0, 28 Lemma + 2 Theorem (30 Qed). K.1 verdict
# recorded
│   │        # in exploration doc section 9: the LQ map's cubic term is
│   │        # identically zero -- no shortcut to K.1's c_3; the
# certificate's
│   │        # genuine yield is the boundary certificate + sharpened
# continuous
│   │        # target. Not integrated into the paper -- same status.
│   ├── SatiatedDelayLyapunovK1.v # 2026-08-28: the k=1 satiated-branch
│   │        # delayed channel's descent certificate -- the exploration's
│   │        # own named-open half of direction (c), "la cocoercividad
│   │        # habria que re-derivarla para el mapa aumentado", answered.
│   │        # By-hand first: the delay-augmented map (companion
│   │        # [[1-rho,-rho],[1,0]]) has Jacobian symmetric only if rho=-1,
│   │        # so it is NOT a gradient map and cocoercivity itself does not
│   │        # transfer [augmented_map_not_gradient] -- the correct analogue
│   │        # is a discrete Lyapunov certificate V(a,b) = (1+rho)a^2 +
│   │        # (1+rho)rho^2 b^2 - 2 rho (1-rho) a b (rescaled by 1+rho so
│   │        # the certificate is a division-free polynomial, the shape the
│   │        # WASM bundle -- no ring plugin -- can run; the clean form is
│   │        # a^2+rho^2 b^2 - [2rho(1-rho)/(1+rho)] a b). Exact decrement
│   │        # [delay_map_lyapunov_decrement]: V(d_{t+1},d_t) =
│   │        # V(d_t,d_{t-1}) - 4 rho (1-rho) d_t^2, coefficient > 0 for
│   │        # 0<rho<1 [delay_map_lyapunov_decreasing] -- strict energy
│   │        # decay per step, telescoping to Sum d_t^2 < oo and d_t -> 0
│   │        # (by-hand corollary, same style as Observacion 11's descent
│   │        # lemma). At rho=1 the coefficient vanishes and V is exactly
│   │        # CONSERVED [delay_map_lyapunov_conserved_rho_eq_one]:
│   │        # V = (1+rho)(d_t^2+d_{t-1}^2), the marginal 4-cycle of
│   │        # lambda2_one_pair_on_unit_circle. 0 Admitted, check.sh code
│   │        # 0 (18 Qed across the file; one rescale redesign: field/ring
│   │        # cannot load under the WASM bundle -- ring_plugin.cma missing
│   │        # -- so all proofs are nra-only). Two-step half added same
│   │        # day: the exact finite-horizon energy budget
│   │        # [delay_map_lyapunov_energy_telescoping]
│   │        #   4 rho (1-rho) * Sum_{t=0..N} d_{t+1}^2 = V(d_1,d_0) - V(d_{N+2},d_{N+1})
│   │        # -- an EQUALITY, so the monitored Sum d^2 <= V_0/(4 rho (1-rho))
│   │        # budget is a computed identity out of the box -- and the
│   │        # uniform two-step contraction
│   │        # [delay_map_lyapunov_two_step_contraction]
│   │        #   V(z,w) <= (1 - 2 rho^4 (1-rho)) * V(a,b)
│   │        # -- NOT a pointwise geometric rate per step (the per-step
│   │        # decrement only sees d_t^2, not V_t); uniform over pairs of
│   │        # steps, rate 2 rho^4 (1-rho). Built from square identities
│   │        # [two_variable_form_pow3_lower] a^2+map(a,b)^2 >= rho^3(a^2+b^2)
│   │        # and [lyapunov_state_upper] V <= 2(a^2+b^2) -- exact squares +
│   │        # Rmult_le_pos, nra-only. Follow-up pass, same day: the last
│   │        # by-hand step of the budget chain got closed --
│   │        # [lyapunov_state_lower_excess] (1+rho)V(a,b) =
│   │        # ((1+rho)a - rho(1-rho)b)^2 + 4 rho^3 b^2 (division-free
│   │        # square identity), [lyapunov_state_lower_nonneg] V >= 0
│   │        # (Rmult_le_reg_l, needs rho>0 only), and hence
│   │        # [delay_map_lyapunov_energy_budget]
│   │        #   4 rho (1-rho) * Sum_{t=0..N} d_{t+1}^2 <= V(d_1,d_0)
#   │        # -- the multiplied (no-division) finite-horizon budget as a
│   │        # theorem. The two-step rate is iterated into the geometric
│   │        # bound [delay_map_lyapunov_two_step_iterate]
│   │        #   V(state after 2n steps) <= (1 - 2 rho^4 (1-rho))^n V(a,b)
│   │        # via [delay_map_two_step_iter] (a Fixpoint on R*R, no nat
│   │        # arithmetic) and [delay_map_lyapunov_theta_nonneg]
│   │        # (0 <= 1 - 2 rho^4 (1-rho), the (2 rho - 1)^2 square +
│   │        # 4 rho (1-rho) <= 1 chain). Scope: k=1 closed-form; general-k
│   │        # root location in SatiatedDelayedGeneralK.v; the general-k
│   │        # closed-form Lyapunov stays open; the pointwise limit
│   │        # d_t -> 0 (Sum of squares converges => term -> 0) still
│   │        # stays by-hand/imported -- the finite-horizon budget is
│   │        # now fully mechanized (same style as Observacion 11's
│   │        # descent lemma). Not integrated into the paper -- same status.
│   ├── PlayerAgencyTwoChannels.v # 2026-08-28: attacks item 2 of
│   │        # sources/player-agency-coupling-modification-2026-08-28.md's
│   │        # own ranking ("tractable, no intentado") -- the paper's
│   │        # conducta formula b=sum_i w_i V_i couples to a region e_j
│   │        # through TWO structurally independent channels: (a)
│   │        # selective routing (weights w_i, via Wq/Wk/T), (b) direct
│   │        # value pass-through (V_j=Wv*e_j). Simpler than the source
│   │        # doc's own suggested approach (differentiate b w.r.t. e_j
│   │        # via FluctuationDissipationGeneralDirection.v's Susc
│   │        # machinery) -- turns out to be a structural-independence
│   │        # fact (w never mentions Wv, same style as Observacion 5)
│   │        # plus a limit-as-hypothesis argument (uniform weights =
│   │        # idealized T->infinity/Wk->0), no differentiation needed.
│   │        # [conducta_zero_if_Wv_zero]: Wv=0 kills the whole conducta
│   │        # for EVERY routing w. [conducta_uniform_eq]/
│   │        # [conducta_uniform_nonzero]: uniform weights preserve the
│   │        # value channel's contribution exactly, merely rescaled --
│   │        # not eliminated the way Wv=0 eliminates channel (a)'s
│   │        # target. 0 Admitted, check.sh code 0, 3 Qed. Honest scope:
│   │        # does not derive "T->infinity implies uniform weights"
│   │        # itself (a genuine epsilon-delta limit fact about softmax,
│   │        # taken as the standard fact it is, not re-proved here).
│   └── Libertad.v         # imports everything
└── tests/                 # smoke-test files per theory -- currently BROKEN,
                            # see warning below; not evidence of anything
```

**`tests/` does not currently compile.** All 9 files under `tests/` fail
`check.sh` (exit 1). `PursuitTests.v` in particular mixes non-Coq syntax
(`use`, `ring_simpl`, `Derivable pt` used as if it were a proposition) with
an `admit.`/`Admitted.` pair (the only `Admitted` anywhere in this repo).
`TEST_SUMMARY.md` already flags this plainly ("do not cite them as
evidence") — the same warning applies here: nothing under `tests/` should
be read as confirming or contradicting anything about `theories/`, which
is the actual, independently-checked formalization.

## What is proved, and what isn't

**Proved, zero admits, verified by an actual proof checker (see below):**
Observacion 1, Observacion 2, Proposicion 3, Proposicion 4(i,iii,iv),
Corolario 1 — but only the modulus column (`|lambda|=sqrt|gamma|` vs. 1); the
destiny column (which regime each modulus range maps to) depends on
Proposicion 4(ii), which is *not* formalized here (see "out of scope" below) —
a 2x2 Routh-Hurwitz engine built from scratch (a minimal `Cplx := R*R` pair
type, no external complex-number library; this feeds Proposicion 14 / the
2x2 instance of Teorema 1, not Proposicion 9 — see the SlowRuleGameLQ.v note above),
Proposicion 10 (the LQ closed form in full: J, trace, det, all
three regimes, the exact cycle frequency, the S+A decomposition — note `J`
enters as a `Definition`, not derived from the free energies; Proposicion
10(i)/(ii)/(vi) are not formalized), Lema 2
(finite + deterministic ⇒ eventually periodic, via a real pigeonhole
argument with no admitted lemmas), Proposicion 19 (corrected 2026-08-20,
said "Proposicion 10" -- stale pre-2026-08-07-renumbering label; all
three parts, in general dimension d: inner-product symmetry,
wedge-coefficient antisymmetry, and wedge-norm-zero ⟺ linear dependence,
both directions), Proposicion 20 (corrected 2026-08-20, said "Proposicion
11"; the Lagrange identity ⟨a,b⟩² + ‖a∧b‖² = ‖a‖²‖b‖², in
general dimension d, by induction on the dimension — vectors as `nat → R`
over `sum_f_R0` finite sums, the wedge norm via its component formula, no
Clifford structure needed), Lema 3 restricted to m=2 (the isomorphism
Λ²(ℝ²) ≅ so(2) done concretely with a 4-field matrix record: injective,
surjective onto antisymmetric matrices, linear, zero-preserving, plus the
m=2 matrix-action formula), **Lema 3's coefficient side in general
dimension m** (Parte 2.5: the bijection Λ²(ℝᵐ) ≅ 𝔰𝔬(m) — strict-pair
coefficient functions B_ij (i<j, m(m−1)/2 free) ↔ antisymmetric matrices
on indices 0..m — mechanized via `lift`/`lift_restore`/`lift_restrict`
plus the pure-wedge instance `wcoef_*`), **Lema 3's action side, general
dimension m, general bivector** (`CliffordActionGeneralM.v`: Cl(m,0)
axiomatized by its defining relations, existence as hypothesis; the
commutator identity ι(B)v=(Bv−vB)/2 for a GENERAL multi-coefficient
bivector B against a general vector v, `lema3_action_general`),
and Corolario 2 in the LQ case (the
antisymmetric part of SlowRuleGameLQ.v's Jacobian is `iota` of the single bivector
coefficient B_A = −(2+c0−a0)/(2D); B_A = 0 ⟺ c0−a0 = −2 under |a0·c0|<1)
— all in `BivectorLagrange.v`. **Lema 3's action side, general dimension m**
(closed 2026-08-20 -- previously ∅, see below): `CliffordActionGeneralM.v`
axiomatizes Cl(m,0) via its defining relations (existence as hypothesis, in the
same spirit as Hecho 5/Borkar) and mechanizes the full 3-case commutator
computation ι(e_i∧e_j)·e_k against every basis vector, extends it to a
general vector v (`comm_basis_vec`) — the direct generalization of
`BivectorLagrange.v`'s m=2-only `iota_action` — and assembles this by
induction on an explicit bound into the full closed-form statement for a
GENERAL multi-coefficient bivector B against a general v, any m
(`lema3_action_general`: ι(B)v matches `mv m (lift B) v` exactly).

**Explicitly out of scope, and why:** Proposicion 6 in general dimension n
(needs operator norms / Gelfand's formula), Lema 1 (needs the implicit
function theorem for several variables), Teorema 1 in general dimension
(needs Lyapunov-equation existence for general n), Hecho 5 / Borkar's
two-time-scale theorem (a stochastic-approximation convergence theorem —
the paper itself imports this without proving it; so does this
formalization), Proposicion 7's exact T→0 limit and the T>0 bisimulation
metric (need real-analysis limit machinery and a probabilistic
transition-system library). Lema 3 in general dimension m is no longer on
this list (closed 2026-08-20, see `CliffordActionGeneralM.v` above). All of
these still on the list need a linear-algebra and/or
real-analysis library well beyond `Coq.Reals` — MathComp/Coquelicot would
supply it, but are not available in the checking toolchain below (see
"Why no MathComp/Coquelicot"). Each file states its own scope explicitly
in a header comment; where something isn't proved, the file says so in
prose and stops — with one narrow, harmless exception: `RouthHurwitzLQ.v` has
`Axiom Fact5_Borkar_two_time_scale_NOTE : True`, a marker for the imported
Hecho 5 (Borkar's two-time-scale theorem, not re-derived by the paper
either). Its type is `True`, so it cannot smuggle in any actual content —
it documents an import, it doesn't stand in for a proof — but it is,
literally, an `Axiom foo : True`, so the stronger claim above ("nothing is
stubbed with...") was inaccurate and has been corrected here.

`Classification.v`, `PeriodicTable.v`, `ThreeReadingTable.v` and
`SVDJacobianLyapunov.v` are taxonomy/vocabulary, not theorems: Inductive
types and data tables (epistemic-status marks, the F1-F8 row types, the
term-by-term reading correspondence), matching the paper's own §5/§6/
Apendice B/C. They compile cleanly but do not claim to prove anything
beyond what the type definitions themselves state.

## How to check: `coq/check.sh` (no sudo, no system Coq)

This environment has no system Coq and no passwordless sudo, so `coqc` isn't
an option. `coq/check.sh` uses **jsCoq** (Coq compiled to WASM/JS,
`npm install jscoq` in `wasm/`) as a headless proof checker instead:

```bash
cd wasm && npm install        # once; installs jscoq into wasm/node_modules (gitignored)
../coq/check.sh theories/FieldTheory.v     # path relative to coq/, or absolute
```

`check.sh` loads the bundled `coq-base`/`coq-arith`/`coq-reals`/
`coq-collections` packages and runs the file through jsCoq's real Coq
kernel — genuine type-checking, not a syntax linter. Every file listed
above as "proved" was verified this way, standalone, with exit code 0.

### Cross-file `Require Import Libertad.X`

SlowRuleGameLQ.v and LinearAttention.v share a ~200-line preamble (Routh-Hurwitz
2×2 criterion) via `Require Import Libertad.RouthHurwitzLQ`.  jsCoq's CLI
cannot resolve logical-path imports without a compiled `.coq-pkg` bundle.

To build the package (needs native `coqc` matching Coq 8.17 — the same
version jsCoq uses):

```bash
python analysis/build_coq_pkg.py
```

This compiles `.v` → `.vo` with `coqc -Q theories Libertad`, zips them
into `libertad.coq-pkg`, and copies it to `wasm/` (for `check.sh`) and
`artifacts/web/coq/` (for the browser).  Once the package exists,
`check.sh` auto-detects and loads it with `--load`:

```bash
# self-contained file — works either way
../coq/check.sh theories/FieldTheory.v

# file with Require Import — needs the package built first
../coq/check.sh theories/SlowRuleGameLQ.v
```

Without `coqc`, `analysis/build_coq_web.py` falls back to embedding the
dependency source inline when generating the browser pages — so the web
version works regardless of build status.

If a real Coq toolchain becomes available (`apt-get install coq` + sudo,
or `opam`), the standard route also works:
```bash
coq_makefile -f _CoqProject -o Makefile && make
```

## Why no MathComp/Coquelicot

An earlier version of this formalization declared a dependency on
`coq-mathcomp-algebra`, `coq-mathcomp-field`, and `coq-coquelicot`, and
imported nonexistent modules (`Matrix`, `Coq.Matrix.MatrixNotations`, a
mix of Lean 4 tactic syntax inside `.v` files: `have`, `obtain ⟨...⟩`,
`<;>`) that do not compile under any Coq toolchain, this one or a real
`coqc`. Rather than chase a library this environment cannot install,
every proof above was rebuilt using only `Coq.Reals`, scoped to what that
actually supports (2×2 linear algebra done by hand, no general matrix
library; a from-scratch pigeonhole instead of a `Finite` typeclass). The
`dune`/`_CoqProject` files no longer declare the unused MathComp/
Coquelicot dependency.

See `TEST_SUMMARY.md` for the file-by-file proof status table.
