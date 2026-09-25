(**********************************************************************)
(* El espacio de reglas es una parametrizacion REDUNDANTE, y por eso  *)
(* fallan las hipotesis globales del puente.                          *)
(*                                                                    *)
(* ARTE PREVIO -- leer antes que el archivo. El contenido de aqui NO  *)
(* es nuevo. Marcotte, Gribonval y Peyre, "Transformative or          *)
(* Conservative? Conservation laws for ResNets and Transformers"      *)
(* (arXiv:2506.06194, ICML 2025), Corolario 3.9, dan la lista         *)
(* COMPLETA de leyes de conservacion de una capa de atencion: todas   *)
(* son funciones de Q Q^T - K K^T y V V^T - O O^T. El invariante de   *)
(* este archivo es el caso escalar de Q Q^T - K K^T. La familia mas   *)
(* amplia (redes lineales profundas) es Arora-Cohen-Hazan 2018 y      *)
(* Du-Hu-Lee 2018. Lo que sigue se mecaniza porque el puente de dos   *)
(* escalas de este proyecto necesita el hecho explicitamente, no      *)
(* porque el hecho sea un aporte.                                     *)
(*                                                                    *)
(* Que dice. La conducta depende de (W_q, W_k) SOLO por el producto   *)
(* W_q^T W_k, asi que un grupo actua sobre las reglas sin efecto      *)
(* observable. En escalar: (q,k) -> (c q, k/c) deja q*k fijo.         *)
(* Consecuencias, todas algebraicas:                                  *)
(*   - el campo lento es gauge-equivariante;                          *)
(*   - el generador (q,-k) va a menos el campo, luego en TODO         *)
(*     equilibrio esta en el nucleo del Jacobiano: ningun equilibrio  *)
(*     es hiperbolico, que es una hipotesis del Teorema 1;            *)
(*   - el weight decay lo elimina, pero OJO DONDE: la identidad de  *)
(*     abajo evalua en un equilibrio del campo SIN regularizar. En  *)
(*     el origen el Jacobiano decaido es -mu*I (kappa_0 = mu sobre  *)
(*     J, y ahi el Teorema 1(i) aplica); en el equilibrio NO        *)
(*     trivial u* es una SILLA: -2mu transversal, +2u*(1-mu^2)      *)
(*     sobre la rebanada. Fijado de gauge en el origen, frontera de *)
(*     cuenca en u*. Esos autovalores NO estan mecanizados. O sea   *)
(*     que el weight decay es FIJADO DE GAUGE, no solo coercividad.   *)
(*                                                                    *)
(* Lo que NO se afirma: que las entradas del Jacobiano se deriven     *)
(* aqui. Se escriben explicitas y las identidades son algebraicas en  *)
(* (m, mp); jac_qq_is_the_partial mecaniza una de ellas de verdad,    *)
(* las otras quedan como calculo de una linea del lector.             *)
(**********************************************************************)

Require Import Reals Lra.
Require Import FunctionalExtensionality.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.UniformDecreaseRate.
Open Scope R_scope.

Definition slow_q (m : R -> R) (q k : R) : R := k * m (q * k).
Definition slow_k (m : R -> R) (q k : R) : R := q * m (q * k).

(* 1. The rule space is a REDUNDANT parametrisation. *)
Theorem behaviour_sees_only_the_product :
  forall (m : R -> R) c q k, c <> 0 -> m ((c * q) * (k / c)) = m (q * k).
Proof. intros m c q k Hc. f_equal. field. exact Hc. Qed.

Theorem slow_field_is_gauge_equivariant :
  forall m c q k, c <> 0 ->
    slow_q m (c * q) (k / c) = slow_q m q k / c
    /\ slow_k m (c * q) (k / c) = c * slow_k m q k.
Proof.
  intros m c q k Hc. unfold slow_q, slow_k.
  rewrite (behaviour_sees_only_the_product m c q k Hc).
  split; field; exact Hc.
Qed.

(* 2. The Jacobian entries really are the partials. *)
Lemma jac_qq_is_the_partial :
  forall (m mp : R -> R) (q k : R),
    (forall x, derivable_pt_lim m x (mp x)) ->
    derivable_pt_lim (fun x => k * m (x * k)) q (k * k * mp (q * k)).
Proof.
  intros m mp q k Hd.
  assert (Hin : derivable_pt_lim (fun x => x * k) q k).
  { assert (H := derivable_pt_lim_id q).
    assert (Hs := derivable_pt_lim_scal (fun x => x) k q 1 H).
    unfold mult_real_fct in Hs.
    assert (He : forall f : R -> R, (forall x, f x = x * k) ->
                 derivable_pt_lim (fun x => k * x) q (k * 1) ->
                 derivable_pt_lim f q k).
    { intros f Hf Hk.
      assert (Hrw : (fun x : R => x * k) = (fun x : R => k * x))
        by (apply functional_extensionality; intro; ring).
      assert (Hc : k * 1 = k) by ring.
      rewrite <- Hc.
      assert (Hfe : f = (fun x : R => k * x))
        by (apply functional_extensionality; intro x; rewrite Hf; ring).
      rewrite Hfe. exact Hk. }
    apply (He (fun x => x * k)); [reflexivity | exact Hs]. }
  assert (Hcomp : derivable_pt_lim (comp m (fun x => x * k)) q (mp (q * k) * k))
    by (apply derivable_pt_lim_comp; [exact Hin | apply Hd]).
  assert (Hs := derivable_pt_lim_scal (comp m (fun x => x * k)) k q
                  (mp (q * k) * k) Hcomp).
  unfold mult_real_fct, comp in Hs.
  assert (Hval : k * (mp (q * k) * k) = k * k * mp (q * k)) by ring.
  rewrite Hval in Hs. exact Hs.
Qed.

(* 3. The gauge generator (q,-k) is sent to minus the field -- pure algebra. *)
Theorem jacobian_sends_gauge_direction_to_the_field :
  forall (m mp : R -> R) (q k : R),
    (k * k * mp (q * k)) * q + (m (q * k) + q * k * mp (q * k)) * (- k)
      = - slow_q m q k
    /\ (m (q * k) + q * k * mp (q * k)) * q + (q * q * mp (q * k)) * (- k)
      = slow_k m q k.
Proof. intros. unfold slow_q, slow_k. split; ring. Qed.

(* 4. Hence at EVERY equilibrium the gauge direction is a null direction:
      no equilibrium of the softmax slow game is hyperbolic. *)
Theorem no_equilibrium_is_hyperbolic :
  forall (m mp : R -> R) (q k : R),
    m (q * k) = 0 -> (q <> 0 \/ k <> 0) ->
    ((q, - k) <> (0, 0))
    /\ (k * k * mp (q * k)) * q + (m (q * k) + q * k * mp (q * k)) * (- k) = 0
    /\ (m (q * k) + q * k * mp (q * k)) * q + (q * q * mp (q * k)) * (- k) = 0.
Proof.
  intros m mp q k Hz Hnz. repeat split.
  - intro Hc. injection Hc as H1 H2. destruct Hnz as [H | H]; [apply H; exact H1 |].
    apply H. lra.
  - rewrite Hz. ring.
  - rewrite Hz. ring.
Qed.

(* 5. Weight decay is GAUGE FIXING: it turns that null direction into an
      eigendirection with eigenvalue exactly -mu AT AN EQUILIBRIUM OF THE
      UNDECAYED FIELD. That is not the decayed field's equilibrium -- see the
      header: there the gauge eigenvalue is -2mu. *)
Theorem weight_decay_moves_the_gauge_eigenvalue_to_minus_mu :
  forall (m mp : R -> R) (mu q k : R),
    m (q * k) = 0 ->
    (k * k * mp (q * k) - mu) * q + (m (q * k) + q * k * mp (q * k)) * (- k)
      = - mu * q
    /\ (m (q * k) + q * k * mp (q * k)) * q + (q * q * mp (q * k) - mu) * (- k)
      = - mu * (- k).
Proof. intros m mp mu q k Hz. rewrite Hz. split; ring. Qed.
