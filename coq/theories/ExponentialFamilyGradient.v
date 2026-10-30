(* ====================================================================== *)
(* La identidad de familia exponencial: d/ds log Z ES un primer momento.   *)
(*                                                                        *)
(* POR QUE EXISTE.  El paper tiene tres piezas de una sola estructura y no *)
(* las ensambla: (1) el filtro rapido es KL-optimo, la solucion unica de   *)
(* F[q]-F[w] = T KL(q||w) >= 0 (par. 4, GibbsVariationalKL.v); (2) el      *)
(* objeto es una familia exponencial con parametro natural alpha/T --lo    *)
(* dice UNA vez en 6.500 lineas--; (3) la respuesta es un SEGUNDO momento, *)
(* db/dN = (1/T) Cov_w(V,C), por fluctuacion-disipacion.                   *)
(*                                                                        *)
(* Lo que las une es esto: el campo lento es una ESPERANZA bajo la propia  *)
(* medida de Gibbs.  La conducta b = Wv <e>_w es TAMBIEN un primer momento *)
(* del MISMO estadistico, asi que cuando el punto fijo residual fuerza     *)
(* b = 0 el campo lento muere con el -- no por casualidad de la            *)
(* parametrizacion de la atencion, sino porque es la estructura de una     *)
(* familia exponencial cuyo objetivo lento es la MISMA log Z que su capa   *)
(* rapida optimiza.  La curvatura no se entera, y por eso la estabilidad   *)
(* (segunda derivada) sobrevive.                                          *)
(*                                                                        *)
(*   logZ_derivative_is_a_first_moment          la identidad               *)
(*   logZ_derivative_vanishes_when_the_moment_does   el corolario          *)
(*                                                                        *)
(* Instanciada en g_j := alpha_j/T con alpha_j = (Wq p)^T (Wk e_j), da     *)
(* grad_{Wq} log Z = (1/T)(Wk <e>_w) p^T, que es EXACTAMENTE la formula    *)
(* que SlowRuleGameFrozenAtFastEquilibrium.v POSTULA como                  *)
(* `Definition freegradWq`.  La formula era correcta; faltaba la           *)
(* derivacion.  Verificado numericamente antes de mecanizar: 8,7e-11 sobre *)
(* g_j arbitrarias, 3,0e-9 en la instancia matricial.                      *)
(*                                                                        *)
(* ALCANCE.  Es la direccion ESCALAR.  El gradiente matricial se obtiene   *)
(* instanciando direccion por direccion y NO se mecaniza aca.  Sustituir   *)
(* la Definition freegradWq por esta identidad queda PENDIENTE y es el     *)
(* siguiente paso concreto.  No re-demuestra la optimalidad de Gibbs.      *)
(* Ver sources/identidad-de-familia-exponencial-2026-09-26.md              *)
(* ====================================================================== *)

Require Import Reals Lra Lia.

Local Open Scope R_scope.

(* --- Plomeria: una suma finita de positivos es positiva. --------------- *)

(* Nombre local a proposito: `sum_f_R0_zero` ya existe en RankOnePrimitives.v,
   pero importar ese modulo entero por un hecho de tres lineas agrega una
   dependencia cruzada (y es el modulo con mas lemas sin usar del arbol).
   Misma practica que el proyecto ya registra para los primitivos vectoriales. *)
Lemma expfam_sum_zero (h : nat -> R) (n : nat) :
  (forall k, (k <= n)%nat -> h k = 0) -> sum_f_R0 h n = 0.
Proof.
  induction n as [| m IH]; intros H.
  - simpl. apply H. lia.
  - rewrite tech5. rewrite IH by (intros k Hk; apply H; lia).
    rewrite H by lia. ring.
Qed.

(* `sum_f_R0_pos` generico ya existe en CINCO modulos (registrado en
   known-duplicate-names.txt con sus duenos); una sexta copia seria duplicar
   por accidente, que es lo que la regla prohibe.  Y para una suma de `exp` la
   positividad es INCONDICIONAL, asi que la version especializada es mas simple
   que la generica: no necesita hipotesis. *)
Lemma expfam_Z_pos (g : nat -> R -> R) (s0 : R) (n : nat) :
  0 < sum_f_R0 (fun j => exp (g j s0)) n.
Proof.
  induction n as [| m IH].
  - simpl. apply exp_pos.
  - rewrite tech5. pose proof (exp_pos (g (S m) s0)). lra.
Qed.

(* --- La derivada de exp(g s). ----------------------------------------- *)

Lemma dexp_comp (g : R -> R) (s0 l : R) :
  derivable_pt_lim g s0 l ->
  derivable_pt_lim (fun s => exp (g s)) s0 (exp (g s0) * l).
Proof.
  intros Hg.
  pose proof (derivable_pt_lim_comp g exp s0 l (exp (g s0)) Hg
                (derivable_pt_lim_exp (g s0))) as Hc.
  unfold comp in Hc. exact Hc.
Qed.

(* --- La derivada de la particion Z(s) = sum_j exp(g_j s). --------------
   NOTA DE DEPENDENCIA.  `LyapunovQuadraticDerivative.v:82` ya tiene
   `derivable_pt_lim_sum_f_R0`, que es esto mismo generalizado, y lo correcto
   seria importarlo.  No se hace, a proposito: ese modulo exporta `V`, que esta
   en known-stdlib-collisions.txt Y en known-duplicate-names.txt, y traer un
   nombre de una letra en colision conocida por una pieza de plomeria es
   exactamente el riesgo del incidente `disc`.  Se re-deriva local, con nombre
   propio y esta nota, que es la forma registrada del proyecto. *)

Lemma expfam_dZ (g : nat -> R -> R) (dg : nat -> R) (s0 : R) :
  forall n : nat,
  (forall j, (j <= n)%nat -> derivable_pt_lim (g j) s0 (dg j)) ->
  derivable_pt_lim (fun s => sum_f_R0 (fun j => exp (g j s)) n) s0
    (sum_f_R0 (fun j => exp (g j s0) * dg j) n).
Proof.
  induction n as [| m IH]; intros Hd.
  - simpl. apply dexp_comp. apply Hd. lia.
  - assert (Hm : derivable_pt_lim
                   (fun s => sum_f_R0 (fun j => exp (g j s)) m) s0
                   (sum_f_R0 (fun j => exp (g j s0) * dg j) m))
      by (apply IH; intros j Hj; apply Hd; lia).
    assert (Hs : derivable_pt_lim (fun s => exp (g (S m) s)) s0
                   (exp (g (S m) s0) * dg (S m)))
      by (apply dexp_comp; apply Hd; lia).
    (* sum_f_R0 _ (S m) es CONVERTIBLE con sum_f_R0 _ m + _ (S m): el
       Fixpoint reduce, asi que `exact` lo acepta por conversion y no hace
       falta reescribir bajo el binder (donde `rewrite` no entra). *)
    exact (derivable_pt_lim_plus _ _ s0 _ _ Hm Hs).
Qed.

(* --- LA IDENTIDAD.  d/ds log Z = suma_j w_j (dg_j): un PRIMER MOMENTO. - *)

Theorem logZ_derivative_is_a_first_moment
  (g : nat -> R -> R) (dg : nat -> R) (s0 : R) (n : nat)
  (Hd : forall j, (j <= n)%nat -> derivable_pt_lim (g j) s0 (dg j)) :
  derivable_pt_lim (fun s => ln (sum_f_R0 (fun j => exp (g j s)) n)) s0
    (sum_f_R0 (fun j => exp (g j s0) * dg j) n
     / sum_f_R0 (fun j => exp (g j s0)) n).
Proof.
  assert (HZ : 0 < sum_f_R0 (fun j => exp (g j s0)) n)
    by (apply expfam_Z_pos).
  pose proof (expfam_dZ g dg s0 n Hd) as HdZ.
  pose proof (derivable_pt_lim_comp
                (fun s => sum_f_R0 (fun j => exp (g j s)) n) ln s0
                (sum_f_R0 (fun j => exp (g j s0) * dg j) n)
                (/ sum_f_R0 (fun j => exp (g j s0)) n)
                HdZ (derivable_pt_lim_ln _ HZ)) as Hc.
  unfold comp in Hc.
  unfold Rdiv.
  replace (sum_f_R0 (fun j => exp (g j s0) * dg j) n
           * / sum_f_R0 (fun j => exp (g j s0)) n)
     with (/ sum_f_R0 (fun j => exp (g j s0)) n
           * sum_f_R0 (fun j => exp (g j s0) * dg j) n) by ring.
  exact Hc.
Qed.

(* --- Y el corolario que cierra el circulo: si TODOS los dg_j son la misma
       forma lineal en un objeto que se anula, la derivada se anula.  Es el
       paso que `SlowRuleGameFrozenAtFastEquilibrium.v` daba POSTULANDO la
       formula del gradiente. ---------------------------------------- *)

Corollary logZ_derivative_vanishes_when_the_moment_does
  (g : nat -> R -> R) (dg : nat -> R) (s0 : R) (n : nat)
  (Hd : forall j, (j <= n)%nat -> derivable_pt_lim (g j) s0 (dg j))
  (Hzero : forall j, (j <= n)%nat -> dg j = 0) :
  derivable_pt_lim (fun s => ln (sum_f_R0 (fun j => exp (g j s)) n)) s0 0.
Proof.
  pose proof (logZ_derivative_is_a_first_moment g dg s0 n Hd) as H.
  assert (Hnum : sum_f_R0 (fun j => exp (g j s0) * dg j) n = 0).
  { apply expfam_sum_zero. intros k Hk. rewrite Hzero by lia. ring. }
  rewrite Hnum in H. unfold Rdiv in H.
  rewrite Rmult_0_l in H. exact H.
Qed.
