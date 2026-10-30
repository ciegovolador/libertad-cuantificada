(**********************************************************************)
(* EulerTruncationFromLipschitz.v                                     *)
(*                                                                    *)
(* EL HUECO QUE CIERRA. `ConstantStepTrackingLemma.v` mecaniza los    *)
(* Pasos (i) y (iii) del teorema de tracking a pasos constantes del   *)
(* Apendice K.14, y la mitad Lipschitz del Paso (ii). Su propia nota  *)
(* de alcance declara lo que quedaba afuera:                          *)
(*                                                                    *)
(*   «What is STILL an imported hypothesis, not mechanized: the Euler *)
(*    truncation-error bound tau_k=O(eta_s^2) itself (Taylor's        *)
(*    theorem for the C^2 slow flow -- la Lipschitz uniforme en K's own M2 bound stands in  *)
(*    for its conclusion, not its derivation).»                       *)
(*                                                                    *)
(* Es el unico ∅ que le quedaba a la fila «Apendice K.14» de §6.4, y  *)
(* la ultima pieza del Teorema-meta 1 de P1 (las otras dos —Lambda =  *)
(* ln rho(J) en hiperbolicos y la alineacion— ya estan ⊢).            *)
(*                                                                    *)
(* QUE SE PRUEBA ACA, Y POR QUE ES MAS QUE MECANIZAR LO DECLARADO.    *)
(* El paper pide M2 como cota de ||D gbar(theta(t)) gbar(theta(t))||  *)
(* a lo largo del flujo, es decir de la segunda derivada de la        *)
(* trayectoria: la ruta de Taylor, que necesita gbar DERIVABLE. Esa   *)
(* hipotesis es innecesaria. El error de truncacion local sale de la  *)
(* constante de Lipschitz que la Lipschitz uniforme en K YA supone:                         *)
(*                                                                    *)
(*   euler_local_truncation: si gbar es L-Lipschitz, ||gbar|| <= G    *)
(*     sobre la trayectoria y theta' = -gbar(theta), entonces para    *)
(*     todo paso eta >= 0                                            *)
(*                                                                    *)
(*       |theta(t+eta) - theta(t) + eta gbar(theta(t))| <= L G eta^2/2*)
(*                                                                    *)
(*   M2_is_not_an_extra_hypothesis: de ahi, M2 := L*G sirve. La       *)
(*     clausula extra de la Lipschitz uniforme en K no es una hipotesis independiente sino  *)
(*     una CONSECUENCIA de las dos que la propia la Lipschitz uniforme en K ya declara.     *)
(*                                                                    *)
(* LA PRUEBA NO USA INTEGRALES NI TAYLOR, y esa es la razon de que    *)
(* pida menos. Se compara la trayectoria contra la parabola de la     *)
(* cota: con phi(s) := theta(s) - theta(t) + (s-t) gbar(theta(t)), la *)
(* funcion (L G/2)(s-t)^2 +- phi(s) tiene derivada                    *)
(* L G (s-t) -+ (gbar(theta(s)) - gbar(theta(t))), que es >= 0 por    *)
(* Lipschitz mas trajectory_lipschitz; MVT_cor1 la hace no            *)
(* decreciente y las dos ramas dan las dos desigualdades. (Nota de    *)
(* tactica: NO sirve derive_increasing_interv, porque la derivada se  *)
(* ANULA en el extremo izquierdo s=t — el caso exacto que la nota de  *)
(* CLAUDE.md sobre ese lema describe.)                                *)
(*                                                                    *)
(* EL ALCANCE MAS DEBIL, DENTRO DEL ARCHIVO. Que la hipotesis sea     *)
(* estrictamente mas debil no es retorica: Rabs es 1-Lipschitz        *)
(* (Rabs_is_one_lipschitz) y NO es derivable en 0                     *)
(* (Rabs_not_derivable_at_0, probado a mano con los cocientes         *)
(* incrementales +1 y -1). Para un campo asi la ruta de Taylor no     *)
(* puede siquiera ENUNCIAR M2, y esta si. Los dos lemas viven aca     *)
(* adentro para que podar la distincion rompa la compilacion.         *)
(*                                                                    *)
(* LO QUE NO SE PRUEBA. (a) Que L*G sea la constante OPTIMA: domina   *)
(* a la clasica sup||D gbar . gbar|| pero puede ser estrictamente     *)
(* mayor (gbar = sin: L*G = 1 contra un sup de 1/2). Es un resultado  *)
(* de REDUNDANCIA de la hipotesis, no de finura de la constante.      *)
(* (b) Existencia/unicidad/regularidad de theta, que las tres hipotesis uniformes        *)
(* importan al mismo nivel al que este proyecto ya importa            *)
(* Brouwer/Opial/Baillon-Haddad. (c) El caso vectorial: todo esto es  *)
(* escalar, como el resto de la cadena WASM del proyecto.             *)
(*                                                                    *)
(* Y LA COMPOSICION, QUE ES LO QUE EVITA EL SOBRE-RECLAMO. Cerrar la   *)
(* cota y dejarla en otro archivo no cierra K.14: `M2` seguiria siendo *)
(* un parametro del ensamblaje, con la instanciacion afirmada en prosa *)
(* y ejecutada en ningun lado. Por eso este archivo importa            *)
(* `Libertad.ConstantStepTrackingLemma` y hace las dos uniones:        *)
(*                                                                    *)
(*   slow_step_recursion: del iterado lento real                      *)
(*     thk(j+1) = thk(j) - eta_s gbar(thk j) + eta_s rho(j)            *)
(*     sale la recursion de error del Paso (ii) con la constante YA    *)
(*     instanciada, |e(k+1)| <= (1+eta_s L)|e k| + eta_s Mrho          *)
(*     + (L G/2) eta_s^2 -- exactamente la forma que                   *)
(*     `slow_tracking_bound` consume.                                  *)
(*                                                                    *)
(*   tracking_bound_with_derived_euler_constant: la cota del Teorema   *)
(*     de K.14, `exp(L T) (Mrho/L + G eta_s/2)`, SIN ningun parametro  *)
(*     `M2` en toda la cadena.                                         *)
(*                                                                    *)
(* Verificacion: `./coq/check.sh theories/EulerTruncationFromLipschitz.v` *)
(**********************************************************************)

Require Import Reals Lra.
Require Import Libertad.ConstantStepTrackingLemma.
Open Scope R_scope.

Section EulerTruncation.

Variable gbar : R -> R.
Variable theta : R -> R.
Variable L G : R.

Hypothesis HLpos : 0 <= L.
Hypothesis Hlip : forall x y, Rabs (gbar x - gbar y) <= L * Rabs (x - y).
Hypothesis HG : forall t, Rabs (gbar (theta t)) <= G.
Hypothesis Hode : forall t, derivable_pt_lim theta t (- gbar (theta t)).

Lemma G_nonneg : 0 <= G.
Proof.
  apply Rle_trans with (Rabs (gbar (theta 0))).
  - apply Rabs_pos.
  - apply HG.
Qed.

Lemma theta_derivable : derivable theta.
Proof.
  intro t. exists (- gbar (theta t)). apply Hode.
Qed.

Lemma theta_derive_pt (t : R) (pr : derivable theta) :
  derive_pt theta t (pr t) = - gbar (theta t).
Proof.
  apply derive_pt_eq_0. apply Hode.
Qed.

Lemma trajectory_lipschitz (a b : R) (Hab : a <= b) :
  Rabs (theta b - theta a) <= G * (b - a).
Proof.
  destruct (Rle_lt_or_eq_dec a b Hab) as [Hlt | Heq].
  - destruct (MVT_cor1 theta a b theta_derivable Hlt) as [c [Hval Hc]].
    rewrite (theta_derive_pt c theta_derivable) in Hval.
    rewrite Hval, Rabs_mult.
    rewrite (Rabs_right (b - a)) by lra.
    apply Rmult_le_compat_r; [lra |].
    rewrite Rabs_Ropp. apply HG.
  - subst b. rewrite Rminus_diag_eq by reflexivity.
    rewrite Rabs_R0. pose proof G_nonneg. lra.
Qed.

(* --- derivative helpers, built from the definition to dodge the
   mult_real_fct / fct_cte wrapper unification failures --- *)

Lemma deriv_scal (f : R -> R) (a x l : R) :
  derivable_pt_lim f x l -> derivable_pt_lim (fun u => a * f u) x (a * l).
Proof.
  intros H eps Heps.
  assert (Hden : 0 < Rabs a + 1) by (pose proof (Rabs_pos a); lra).
  assert (Heps' : 0 < eps / (Rabs a + 1)).
  { unfold Rdiv. apply Rmult_lt_0_compat; [lra |].
    apply Rinv_0_lt_compat; lra. }
  destruct (H (eps / (Rabs a + 1)) Heps') as [delta Hdelta].
  exists delta. intros h Hh Hlt.
  replace ((a * f (x + h) - a * f x) / h - a * l)
    with (a * ((f (x + h) - f x) / h - l)) by (field; try assumption).
  rewrite Rabs_mult.
  apply Rle_lt_trans with (Rabs a * (eps / (Rabs a + 1))).
  - apply Rmult_le_compat_l; [apply Rabs_pos |].
    left. apply Hdelta; assumption.
  - set (q := eps / (Rabs a + 1)) in *.
    assert (Heq : eps = (Rabs a + 1) * q) by (unfold q; field; lra).
    pose proof (Rabs_pos a). rewrite Heq. nra.
Qed.

Lemma affine_deriv (c x : R) : derivable_pt_lim (fun u => u * c) x c.
Proof.
  intros eps Heps. exists (mkposreal 1 Rlt_0_1). intros h Hh Hlt.
  replace (((x + h) * c - x * c) / h - c) with 0 by (field; try assumption).
  rewrite Rabs_R0. assumption.
Qed.

Lemma quad_deriv (t x : R) :
  derivable_pt_lim (fun u => (u - t) * (u - t)) x (2 * (x - t)).
Proof.
  intros eps Heps. exists (mkposreal eps Heps). intros h Hh Hlt.
  replace ((((x + h) - t) * ((x + h) - t) - (x - t) * (x - t)) / h - 2 * (x - t))
    with h by (field; try assumption).
  assumption.
Qed.

(* --- the comparison argument --- *)

Lemma K_nonneg : 0 <= L * G.
Proof. apply Rmult_le_pos; [exact HLpos | apply G_nonneg]. Qed.

Lemma gbar_gap_bound (t s : R) (Hts : t <= s) :
  Rabs (gbar (theta s) - gbar (theta t)) <= L * G * (s - t).
Proof.
  eapply Rle_trans; [apply Hlip |].
  replace (L * G * (s - t)) with (L * (G * (s - t))) by ring.
  apply Rmult_le_compat_l; [exact HLpos |].
  apply trajectory_lipschitz; assumption.
Qed.

Lemma psi_plus_deriv (t s : R) :
  derivable_pt_lim
    (fun u => L * G / 2 * ((u - t) * (u - t)) + (theta u + u * gbar (theta t)))
    s (L * G / 2 * (2 * (s - t)) + (- gbar (theta s) + gbar (theta t))).
Proof.
  apply derivable_pt_lim_plus.
  - apply deriv_scal. apply quad_deriv.
  - apply derivable_pt_lim_plus; [apply Hode | apply affine_deriv].
Qed.

Lemma psi_minus_deriv (t s : R) :
  derivable_pt_lim
    (fun u => L * G / 2 * ((u - t) * (u - t)) - (theta u + u * gbar (theta t)))
    s (L * G / 2 * (2 * (s - t)) - (- gbar (theta s) + gbar (theta t))).
Proof.
  apply derivable_pt_lim_minus.
  - apply deriv_scal. apply quad_deriv.
  - apply derivable_pt_lim_plus; [apply Hode | apply affine_deriv].
Qed.

Lemma psi_plus_derivable (t : R) :
  derivable (fun u => L * G / 2 * ((u - t) * (u - t)) + (theta u + u * gbar (theta t))).
Proof.
  intro s.
  exists (L * G / 2 * (2 * (s - t)) + (- gbar (theta s) + gbar (theta t))).
  apply psi_plus_deriv.
Qed.

Lemma psi_minus_derivable (t : R) :
  derivable (fun u => L * G / 2 * ((u - t) * (u - t)) - (theta u + u * gbar (theta t))).
Proof.
  intro s.
  exists (L * G / 2 * (2 * (s - t)) - (- gbar (theta s) + gbar (theta t))).
  apply psi_minus_deriv.
Qed.

Lemma psi_plus_derive_pt (t s : R)
  (pr : derivable (fun u => L * G / 2 * ((u - t) * (u - t)) + (theta u + u * gbar (theta t)))) :
  derive_pt (fun u => L * G / 2 * ((u - t) * (u - t)) + (theta u + u * gbar (theta t))) s (pr s)
  = L * G / 2 * (2 * (s - t)) + (- gbar (theta s) + gbar (theta t)).
Proof. apply derive_pt_eq_0. apply psi_plus_deriv. Qed.

Lemma psi_minus_derive_pt (t s : R)
  (pr : derivable (fun u => L * G / 2 * ((u - t) * (u - t)) - (theta u + u * gbar (theta t)))) :
  derive_pt (fun u => L * G / 2 * ((u - t) * (u - t)) - (theta u + u * gbar (theta t))) s (pr s)
  = L * G / 2 * (2 * (s - t)) - (- gbar (theta s) + gbar (theta t)).
Proof. apply derive_pt_eq_0. apply psi_minus_deriv. Qed.

Lemma gap_two_sided (t c : R) (Htc : t <= c) :
  - (L * G * (c - t)) <= gbar (theta c) - gbar (theta t) <= L * G * (c - t).
Proof.
  pose proof (gbar_gap_bound t c Htc) as HB.
  unfold Rabs in HB. destruct (Rcase_abs (gbar (theta c) - gbar (theta t))); lra.
Qed.

Theorem euler_local_truncation (t eta : R) (Heta : 0 <= eta) :
  Rabs (theta (t + eta) - theta t + eta * gbar (theta t))
  <= / 2 * (L * G) * (eta * eta).
Proof.
  destruct (Rle_lt_or_eq_dec 0 eta Heta) as [Hpos | Hzero].
  - assert (Hlt : t < t + eta) by lra.
    (* lower bound: the comparison function with +phi is nondecreasing *)
    assert (Hlow : - (/ 2 * (L * G) * (eta * eta))
                   <= theta (t + eta) - theta t + eta * gbar (theta t)).
    { destruct (MVT_cor1
        (fun u => L * G / 2 * ((u - t) * (u - t)) + (theta u + u * gbar (theta t)))
        t (t + eta) (psi_plus_derivable t) Hlt) as [c [Hval [Hc1 Hc2]]].
      rewrite (psi_plus_derive_pt t c (psi_plus_derivable t)) in Hval.
      assert (Htc : t <= c) by lra.
      pose proof (gap_two_sided t c Htc) as [Hg1 Hg2].
      assert (Heq2 : L * G / 2 * (2 * (c - t)) = L * G * (c - t)) by field.
      assert (Hd : 0 <= L * G / 2 * (2 * (c - t))
                        + (- gbar (theta c) + gbar (theta t))) by (rewrite Heq2; lra).
      assert (Hprod : 0 <= (L * G / 2 * (2 * (c - t))
                        + (- gbar (theta c) + gbar (theta t))) * (t + eta - t))
        by (apply Rmult_le_pos; [exact Hd | lra]).
      rewrite <- Hval in Hprod.
      assert (Hexp :
        (L * G / 2 * ((t + eta - t) * (t + eta - t))
           + (theta (t + eta) + (t + eta) * gbar (theta t)))
        - (L * G / 2 * ((t - t) * (t - t)) + (theta t + t * gbar (theta t)))
        = / 2 * (L * G) * (eta * eta)
          + (theta (t + eta) - theta t + eta * gbar (theta t))) by field.
      rewrite Hexp in Hprod. lra. }
    (* upper bound: the comparison function with -phi is nondecreasing *)
    assert (Hup : theta (t + eta) - theta t + eta * gbar (theta t)
                  <= / 2 * (L * G) * (eta * eta)).
    { destruct (MVT_cor1
        (fun u => L * G / 2 * ((u - t) * (u - t)) - (theta u + u * gbar (theta t)))
        t (t + eta) (psi_minus_derivable t) Hlt) as [c [Hval [Hc1 Hc2]]].
      rewrite (psi_minus_derive_pt t c (psi_minus_derivable t)) in Hval.
      assert (Htc : t <= c) by lra.
      pose proof (gap_two_sided t c Htc) as [Hg1 Hg2].
      assert (Heq2 : L * G / 2 * (2 * (c - t)) = L * G * (c - t)) by field.
      assert (Hd : 0 <= L * G / 2 * (2 * (c - t))
                        - (- gbar (theta c) + gbar (theta t))) by (rewrite Heq2; lra).
      assert (Hprod : 0 <= (L * G / 2 * (2 * (c - t))
                        - (- gbar (theta c) + gbar (theta t))) * (t + eta - t))
        by (apply Rmult_le_pos; [exact Hd | lra]).
      rewrite <- Hval in Hprod.
      assert (Hexp :
        (L * G / 2 * ((t + eta - t) * (t + eta - t))
           - (theta (t + eta) + (t + eta) * gbar (theta t)))
        - (L * G / 2 * ((t - t) * (t - t)) - (theta t + t * gbar (theta t)))
        = / 2 * (L * G) * (eta * eta)
          - (theta (t + eta) - theta t + eta * gbar (theta t))) by field.
      rewrite Hexp in Hprod. lra. }
    unfold Rabs.
    destruct (Rcase_abs (theta (t + eta) - theta t + eta * gbar (theta t))); lra.
  - rewrite <- Hzero.
    replace (t + 0) with t by ring.
    replace (theta t - theta t + 0 * gbar (theta t)) with 0 by ring.
    rewrite Rabs_R0.
    replace (/ 2 * (L * G) * (0 * 0)) with 0 by ring.
    apply Rle_refl.
Qed.

Lemma abs4 (a b c d : R) :
  Rabs (a - b + c - d) <= Rabs a + Rabs b + Rabs c + Rabs d.
Proof.
  unfold Rabs; repeat destruct (Rcase_abs _); lra.
Qed.

(* Step (ii) of K.14, assembled: the slow iterate's error recursion, with the
   Euler constant INSTANTIATED rather than taken as a parameter. *)
Theorem slow_step_recursion (eta_s Mrho : R) (thk rho : nat -> R) (k : nat)
    (Heta : 0 <= eta_s)
    (HMrho : forall j : nat, Rabs (rho j) <= Mrho)
    (Hrec : forall j : nat,
        thk (S j) = thk j - eta_s * gbar (thk j) + eta_s * rho j) :
  Rabs (thk (S k) - theta (INR (S k) * eta_s))
  <= (1 + eta_s * L) * Rabs (thk k - theta (INR k * eta_s))
     + eta_s * Mrho + / 2 * (L * G) * (eta_s * eta_s).
Proof.
  assert (HS : INR (S k) * eta_s = INR k * eta_s + eta_s) by (rewrite S_INR; ring).
  rewrite HS, (Hrec k).
  assert (Hid :
    thk k - eta_s * gbar (thk k) + eta_s * rho k
      - theta (INR k * eta_s + eta_s)
    = (thk k - theta (INR k * eta_s))
      - eta_s * (gbar (thk k) - gbar (theta (INR k * eta_s)))
      + eta_s * rho k
      - (theta (INR k * eta_s + eta_s) - theta (INR k * eta_s)
         + eta_s * gbar (theta (INR k * eta_s)))) by ring.
  rewrite Hid.
  eapply Rle_trans; [apply abs4 |].
  rewrite (Rabs_mult eta_s (gbar (thk k) - gbar (theta (INR k * eta_s)))).
  rewrite (Rabs_mult eta_s (rho k)).
  rewrite (Rabs_right eta_s) by lra.
  pose proof (Hlip (thk k) (theta (INR k * eta_s))) as Hg.
  pose proof (HMrho k) as Hr.
  pose proof (euler_local_truncation (INR k * eta_s) eta_s Heta) as Ht.
  pose proof (Rabs_pos (thk k - theta (INR k * eta_s))) as Hp.
  assert (Hscaled : eta_s * Rabs (gbar (thk k) - gbar (theta (INR k * eta_s)))
                    <= eta_s * (L * Rabs (thk k - theta (INR k * eta_s))))
    by (apply Rmult_le_compat_l; assumption).
  assert (Hrs : eta_s * Rabs (rho k) <= eta_s * Mrho)
    by (apply Rmult_le_compat_l; assumption).
  assert (Hexp : eta_s * (L * Rabs (thk k - theta (INR k * eta_s)))
                 = eta_s * L * Rabs (thk k - theta (INR k * eta_s))) by ring.
  assert (Hgoal : (1 + eta_s * L) * Rabs (thk k - theta (INR k * eta_s))
                  = Rabs (thk k - theta (INR k * eta_s))
                    + eta_s * L * Rabs (thk k - theta (INR k * eta_s))) by ring.
  rewrite Hgoal. lra.
Qed.

Corollary M2_is_not_an_extra_hypothesis :
  exists M2 : R, 0 <= M2 /\
    forall t eta : R, 0 <= eta ->
      Rabs (theta (t + eta) - theta t + eta * gbar (theta t))
      <= / 2 * M2 * (eta * eta).
Proof.
  exists (L * G). split.
  - apply K_nonneg.
  - intros t eta Heta. apply euler_local_truncation. assumption.
Qed.

(* End to end: K.14's own bound, with NO M2 parameter anywhere in the chain. *)
Theorem tracking_bound_with_derived_euler_constant
    (eta_s Mrho T : R) (thk rho : nat -> R) (k : nat)
    (HL : 0 < L) (HMrho : 0 <= Mrho) (Heta_s : 0 < eta_s)
    (Hrho : forall j : nat, Rabs (rho j) <= Mrho)
    (Hrec : forall j : nat,
        thk (S j) = thk j - eta_s * gbar (thk j) + eta_s * rho j)
    (Hinit : thk 0%nat = theta 0)
    (Hhorizon : INR k * eta_s <= T) (HT : 0 <= T) :
  Rabs (thk k - theta (INR k * eta_s))
  <= exp (L * T) * (Mrho / L + G * eta_s / 2).
Proof.
  assert (HGnn := G_nonneg).
  assert (HM2 : 0 <= L * G) by (apply Rmult_le_pos; lra).
  assert (He0 : Rabs (thk 0%nat - theta (INR 0%nat * eta_s)) = 0).
  { replace (INR 0%nat * eta_s) with 0 by (simpl; ring).
    rewrite Hinit. replace (theta 0 - theta 0) with 0 by ring.
    apply Rabs_R0. }
  assert (Hstep : forall j : nat,
    0 <= Rabs (thk (S j) - theta (INR (S j) * eta_s))
      <= (1 + eta_s * L) * Rabs (thk j - theta (INR j * eta_s))
         + (eta_s * Mrho + L * G * eta_s * eta_s / 2)).
  { intro j. split; [apply Rabs_pos |].
    assert (Hsr := slow_step_recursion eta_s Mrho thk rho j
                     (Rlt_le 0 eta_s Heta_s) Hrho Hrec).
    assert (Hconv : / 2 * (L * G) * (eta_s * eta_s)
                    = L * G * eta_s * eta_s / 2) by field.
    lra. }
  assert (Hmain := slow_tracking_bound L Mrho (L * G) eta_s T
                     (fun j => Rabs (thk j - theta (INR j * eta_s))) k
                     HL HMrho HM2 Heta_s He0 Hstep Hhorizon HT).
  assert (Hsimp : Mrho / L + L * G * eta_s / (2 * L)
                  = Mrho / L + G * eta_s / 2) by (field; lra).
  rewrite Hsimp in Hmain. exact Hmain.
Qed.

End EulerTruncation.

(* --- the hypothesis set is STRICTLY weaker than the C^2 one --- *)

Lemma Rabs_is_one_lipschitz : forall x y : R,
  Rabs (Rabs x - Rabs y) <= 1 * Rabs (x - y).
Proof.
  intros x y. rewrite Rmult_1_l. apply Rabs_triang_inv2.
Qed.

Lemma Rabs_not_derivable_at_0 : ~ (exists l : R, derivable_pt_lim Rabs 0 l).
Proof.
  intros [l H].
  destruct (H 1 Rlt_0_1) as [delta Hdelta].
  destruct delta as [d Hd]. simpl in Hdelta.
  assert (H1 : Rabs ((Rabs (0 + d / 2) - Rabs 0) / (d / 2) - l) < 1).
  { apply Hdelta; [lra | rewrite Rabs_right by lra; lra]. }
  assert (H2 : Rabs ((Rabs (0 + - (d / 2)) - Rabs 0) / (- (d / 2)) - l) < 1).
  { apply Hdelta; [lra | rewrite Rabs_left by lra; lra]. }
  rewrite Rabs_R0 in H1, H2.
  rewrite (Rabs_right (0 + d / 2)) in H1 by lra.
  rewrite (Rabs_left (0 + - (d / 2))) in H2 by lra.
  replace ((0 + d / 2 - 0) / (d / 2) - l) with (1 - l) in H1 by (field; lra).
  replace ((- (0 + - (d / 2)) - 0) / (- (d / 2)) - l) with (-1 - l) in H2
    by (field; lra).
  unfold Rabs in H1, H2.
  destruct (Rcase_abs (1 - l)); destruct (Rcase_abs (-1 - l)); lra.
Qed.
