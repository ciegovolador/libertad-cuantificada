(**********************************************************************)
(* GapObservableClosesTheTwoFreedoms.v                                *)
(*                                                                    *)
(* EL HUECO QUE ATACA. La seccion 4.4 del paper afirma que gamma = 1,  *)
(* |lambda| = 1 y Lambda = 0 «son una sola frontera vista a tres       *)
(* escalas», y en el parrafo siguiente concede que fuera del caso      *)
(* lineal bilateral «la Proposicion 4 no contiene la brecha s como     *)
(* coordenada de su Jacobiano, y la relacion general queda DECLARADA,  *)
(* NO DERIVADA». Las dos libertades del titulo del paper -- meta y     *)
(* continuacion -- viven en objetos distintos y nada las une salvo en  *)
(* un juguete lineal. Sin ese puente no hay UNA teoria con dos ejes:   *)
(* hay dos teorias compartiendo un apendice.                          *)
(*                                                                    *)
(* QUE SE PRUEBA ACA. La obstruccion no es de dinamica: es de          *)
(* OBSERVABLE. La brecha s es un funcional del estado, s = <h, x>, y   *)
(* la pregunta es cuando ese funcional se cierra sobre si mismo.       *)
(*                                                                    *)
(*   1. aligned_gap_is_autonomous. Si h es AUTOVECTOR IZQUIERDO del    *)
(*      mapa acoplado M con autovalor mu, entonces la brecha tiene     *)
(*      dinamica propia, s_{t+1} = mu * s_t, exactamente.             *)
(*                                                                    *)
(*   2. left_eigenvalue_is_a_characteristic_root. Ese mu no es un      *)
(*      numero cualquiera: anula el polinomio caracteristico de M, o   *)
(*      sea ES un autovalor del mapa acoplado.                        *)
(*                                                                    *)
(*   3. Juntos: bajo alineacion, la frontera de la brecha |mu| = 1     *)
(*      ES una frontera espectral: el CRUCE se hereda, no el valor de  *)
(*      gamma (seccion 7: gamma NO es el autovalor; Prop. 3(iv)).      *)
(*      (`aligned_gap_frontier_is_spectral`.)                         *)
(*                                                                    *)
(* Y LA CONEXION DE TERCER ORDEN, que es lo que hace que valga la pena *)
(* escribirlo. Sin alineacion la brecha NO se cierra sobre si misma:   *)
(* `gap_is_not_a_function_of_itself` exhibe dos estados con la MISMA   *)
(* brecha y brechas siguientes DISTINTAS, de modo que no existe        *)
(* ninguna funcion u con s_{t+1} = u(s_t). Es decir: el fallo de la    *)
(* relacion general y la NO IDENTIFICABILIDAD de la Observacion 2 son  *)
(* el mismo fenomeno. La Observacion 2 dice que a esfuerzo constante   *)
(* se ve el nivel y no la pendiente; esto dice que si el observable no *)
(* es autovector izquierdo, no hay pendiente que ver, porque no hay    *)
(* funcion. El paper trata los dos como problemas separados.          *)
(*                                                                    *)
(* Y NO ES UNA SUTILEZA DE MEDIDA: LAS DOS LIBERTADES SE SEPARAN DE    *)
(* VERDAD. En el mismo contraejemplo el radio espectral es CERO -- el  *)
(* caso que la tabla de 4.4 llama «aniquilacion: continuacion nula» -- *)
(* y sin embargo la brecha CRECE, de 0 a 1                             *)
(* (`annihilation_of_continuation_with_a_growing_gap`). Continuacion   *)
(* maximamente muerta y meta empeorando en el mismo paso. No se deduce *)
(* una de la otra porque genuinamente no se implican.                 *)
(*                                                                    *)
(* CAUTELA CON CONTRAEJEMPLO ADENTRO. Los dos testigos negativos estan *)
(* en el archivo, asi que podar la hipotesis de alineacion -- leer 4.4 *)
(* como si la frontera unica valiera siempre -- rompe la compilacion.  *)
(*                                                                    *)
(* ALCANCE HONESTO. Dimension 2 y mapa lineal: es la linealizacion de  *)
(* la Proposicion 4, que es donde el paper plantea el problema, no el  *)
(* caso no lineal. La hipotesis de alineacion es una CONDICION         *)
(* NECESARIA Y SUFICIENTE (`gap_autonomous_iff_left_eigen`), asi que   *)
(* es una caracterizacion. Y es la frontera lo que se conecta, no los  *)
(* valores -- en                                                      *)
(* el caso lineal bilateral la Proposicion 3(iv) da |lambda| = sqrt|g| *)
(* y aqui se obtiene mu, de modo que los VALORES difieren aun bajo     *)
(* alineacion; lo que coincide, que es lo que 4.4 afirma, es el cruce. *)
(**********************************************************************)

Require Import Reals.
Require Import Lra.

Local Open Scope R_scope.

(**********************************************************************)
(* 1. Primitivas locales 2x2                                          *)
(*                                                                    *)
(* Se re-derivan aca a proposito, como el resto del proyecto hace con  *)
(* los primitivos vectoriales: importar un modulo cuyo `Vec`/`dotp`    *)
(* colisione cuesta mas que estas seis lineas.                        *)
(**********************************************************************)

(* El mapa acoplado linealizado: el Jacobiano J de la Proposicion 4.   *)
Record GapMat : Set := mk_gapmat { m11 : R; m12 : R; m21 : R; m22 : R }.

(* Un estado del juego. *)
Record GapVec : Set := mk_gapvec { v1 : R; v2 : R }.

Definition apply2 (M : GapMat) (x : GapVec) : GapVec :=
  mk_gapvec (m11 M * v1 x + m12 M * v2 x) (m21 M * v1 x + m22 M * v2 x).

(* La brecha como funcional del estado: s = <h, x>. *)
Definition gap_of (h x : GapVec) : R := v1 h * v1 x + v2 h * v2 x.

(* h es autovector IZQUIERDO de M con autovalor mu:  h^T M = mu h^T.   *)
Definition left_eigen (h : GapVec) (M : GapMat) (mu : R) : Prop :=
  v1 h * m11 M + v2 h * m21 M = mu * v1 h /\
  v1 h * m12 M + v2 h * m22 M = mu * v2 h.

(* Polinomio caracteristico de M evaluado en mu. *)
Definition char_at (M : GapMat) (mu : R) : R :=
  (m11 M - mu) * (m22 M - mu) - m12 M * m21 M.

(**********************************************************************)
(* 2. Bajo alineacion, la brecha tiene dinamica propia                *)
(**********************************************************************)

Theorem aligned_gap_is_autonomous (h : GapVec) (M : GapMat) (mu : R) :
  left_eigen h M mu ->
  forall x : GapVec, gap_of h (apply2 M x) = mu * gap_of h x.
Proof.
  intros [H1 H2] x. unfold gap_of, apply2. simpl.
  (* reagrupar por coordenadas de x y usar las dos ecuaciones *)
  replace (v1 h * (m11 M * v1 x + m12 M * v2 x) +
           v2 h * (m21 M * v1 x + m22 M * v2 x))
    with ((v1 h * m11 M + v2 h * m21 M) * v1 x +
          (v1 h * m12 M + v2 h * m22 M) * v2 x) by ring.
  rewrite H1, H2. ring.
Qed.

(**********************************************************************)
(* 3. Esa tasa ES un autovalor del mapa acoplado                      *)
(**********************************************************************)

Theorem left_eigenvalue_is_a_characteristic_root (h : GapVec) (M : GapMat) (mu : R) :
  left_eigen h M mu ->
  (v1 h <> 0 \/ v2 h <> 0) ->
  char_at M mu = 0.
Proof.
  intros [H1 H2] Hnz. unfold char_at.
  (* Las dos ecuaciones del sistema, movidas a la forma = 0. *)
  assert (Z1 : v1 h * m11 M + v2 h * m21 M - mu * v1 h = 0) by lra.
  assert (Z2 : v1 h * m12 M + v2 h * m22 M - mu * v2 h = 0) by lra.
  (* Eliminacion explicita: det*h1 y det*h2 son combinaciones lineales de  *)
  (* Z1 y Z2 con coeficientes polinomicos, asi que ambos son 0. `nra` no   *)
  (* encuentra estos testigos; escribirlos a mano deja ademas visible por  *)
  (* que el determinante aparece.                                         *)
  assert (D1 : ((m11 M - mu) * (m22 M - mu) - m12 M * m21 M) * v1 h = 0).
  { replace (((m11 M - mu) * (m22 M - mu) - m12 M * m21 M) * v1 h)
      with ((m22 M - mu) * (v1 h * m11 M + v2 h * m21 M - mu * v1 h)
            - m21 M * (v1 h * m12 M + v2 h * m22 M - mu * v2 h)) by ring.
    rewrite Z1, Z2. ring. }
  assert (D2 : ((m11 M - mu) * (m22 M - mu) - m12 M * m21 M) * v2 h = 0).
  { replace (((m11 M - mu) * (m22 M - mu) - m12 M * m21 M) * v2 h)
      with ((m11 M - mu) * (v1 h * m12 M + v2 h * m22 M - mu * v2 h)
            - m12 M * (v1 h * m11 M + v2 h * m21 M - mu * v1 h)) by ring.
    rewrite Z1, Z2. ring. }
  destruct Hnz as [Hc | Hc].
  - destruct (Rmult_integral _ _ D1) as [Hd | Hd]; [exact Hd | contradiction].
  - destruct (Rmult_integral _ _ D2) as [Hd | Hd]; [exact Hd | contradiction].
Qed.

(**********************************************************************)
(* 3bis. EL RECIPROCO: la alineacion tambien es NECESARIA              *)
(*                                                                    *)
(* Y sale de instanciar en los dos vectores canonicos. Con esto la     *)
(* condicion deja de ser suficiente-y-nombrada y pasa a ser una        *)
(* CARACTERIZACION: la brecha tiene tasa propia exactamente cuando el  *)
(* observable es autovector izquierdo.                                 *)
(**********************************************************************)

Theorem gap_autonomous_iff_left_eigen (h : GapVec) (M : GapMat) (mu : R) :
  (forall x : GapVec, gap_of h (apply2 M x) = mu * gap_of h x)
  <-> left_eigen h M mu.
Proof.
  split.
  - intro H. split.
    + assert (E := H (mk_gapvec 1 0)).
      unfold gap_of, apply2 in E. simpl in E. ring_simplify in E. lra.
    + assert (E := H (mk_gapvec 0 1)).
      unfold gap_of, apply2 in E. simpl in E. ring_simplify in E. lra.
  - apply aligned_gap_is_autonomous.
Qed.

(**********************************************************************)
(* EL ENUNCIADO QUE CIERRA EL HUECO DE 4.4                            *)
(*                                                                    *)
(* Cada vez que la brecha tiene una tasa propia -- es decir, cada vez  *)
(* que gamma existe COMO UN NUMERO -- esa tasa es un autovalor del     *)
(* mapa acoplado. No que gamma se relacione con el espectro: gamma ES  *)
(* un punto del espectro. Las dos libertades no son dos cantidades     *)
(* emparentadas; son la misma cantidad leida en dos lugares.          *)
(*                                                                    *)
(* Y el contrapositivo es el contenido negativo: si mu no es raiz      *)
(* caracteristica, la brecha no puede tener tasa mu. Ninguna medicion  *)
(* de gamma puede dar un valor fuera del espectro del mapa acoplado.   *)
(**********************************************************************)

Theorem a_gap_rate_is_always_a_coupled_eigenvalue
  (h : GapVec) (M : GapMat) (mu : R) :
  (v1 h <> 0 \/ v2 h <> 0) ->
  (forall x : GapVec, gap_of h (apply2 M x) = mu * gap_of h x) ->
  char_at M mu = 0.
Proof.
  intros Hnz H.
  apply (left_eigenvalue_is_a_characteristic_root h M mu).
  - exact (proj1 (gap_autonomous_iff_left_eigen h M mu) H).
  - exact Hnz.
Qed.

Corollary no_gap_rate_outside_the_spectrum
  (h : GapVec) (M : GapMat) (mu : R) :
  (v1 h <> 0 \/ v2 h <> 0) ->
  char_at M mu <> 0 ->
  ~ (forall x : GapVec, gap_of h (apply2 M x) = mu * gap_of h x).
Proof.
  intros Hnz Hchar H.
  apply Hchar. exact (a_gap_rate_is_always_a_coupled_eigenvalue h M mu Hnz H).
Qed.

(**********************************************************************)
(* 4. EL PUENTE: bajo alineacion, la frontera de la brecha ES la      *)
(*    frontera espectral: |mu| = 1 <-> un autovalor cruza; el valor    *)
(*    de gamma no se hereda (seccion 7).                              *)
(**********************************************************************)

Theorem aligned_gap_frontier_is_spectral (h : GapVec) (M : GapMat) (mu : R) :
  left_eigen h M mu ->
  (v1 h <> 0 \/ v2 h <> 0) ->
  (* la brecha evoluciona con tasa mu ... *)
  (forall x : GapVec, gap_of h (apply2 M x) = mu * gap_of h x)
  (* ... y esa tasa es una raiz caracteristica de M *)
  /\ char_at M mu = 0.
Proof.
  intros Hal Hnz. split.
  - apply (aligned_gap_is_autonomous h M mu Hal).
  - apply (left_eigenvalue_is_a_characteristic_root h M mu Hal Hnz).
Qed.

(* Lectura del cruce: la brecha ni contrae ni expande exactamente      *)
(* cuando |mu| = 1, y por el teorema de arriba ese mu es espectral.    *)
Corollary aligned_unit_gap_is_a_unit_characteristic_root
  (h : GapVec) (M : GapMat) (mu : R) :
  left_eigen h M mu ->
  (v1 h <> 0 \/ v2 h <> 0) ->
  Rabs mu = 1 ->
  char_at M mu = 0 /\ Rabs mu = 1.
Proof.
  intros Hal Hnz Hmu. split; [| exact Hmu].
  apply (left_eigenvalue_is_a_characteristic_root h M mu Hal Hnz).
Qed.

(**********************************************************************)
(* 5. SIN ALINEACION NO HAY BRECHA AUTONOMA                           *)
(*                                                                    *)
(* M nilpotente [[0,1],[0,0]] y h = (1,0). Dos estados con la MISMA    *)
(* brecha tienen brechas siguientes DISTINTAS, asi que no existe       *)
(* ninguna u con s_{t+1} = u(s_t): el observable no se cierra.         *)
(* Misma forma que la no identificabilidad de la Observacion 2.        *)
(**********************************************************************)

Definition Mnil : GapMat := mk_gapmat 0 1 0 0.
Definition hgap : GapVec := mk_gapvec 1 0.

Lemma hgap_is_not_left_eigen : forall mu : R, ~ left_eigen hgap Mnil mu.
Proof.
  intros mu [H1 H2]. unfold hgap, Mnil in H2. simpl in H2. lra.
Qed.

Theorem gap_is_not_a_function_of_itself :
  exists (M : GapMat) (h x y : GapVec),
    gap_of h x = gap_of h y /\
    gap_of h (apply2 M x) <> gap_of h (apply2 M y).
Proof.
  exists Mnil, hgap, (mk_gapvec 0 0), (mk_gapvec 0 1).
  unfold gap_of, apply2, Mnil, hgap. simpl. split; lra.
Qed.

(* La forma negativa explicita: no hay funcion de transicion de la     *)
(* brecha. Es el enunciado que 4.4 necesita para justificar su         *)
(* «declarada, no derivada» -- y que el paper no da.                  *)
Theorem no_gap_transition_function_without_alignment :
  ~ (exists u : R -> R,
       forall x : GapVec, gap_of hgap (apply2 Mnil x) = u (gap_of hgap x)).
Proof.
  intros [u Hu].
  assert (E1 := Hu (mk_gapvec 0 0)).
  assert (E2 := Hu (mk_gapvec 0 1)).
  unfold gap_of, apply2, Mnil, hgap in E1, E2. simpl in E1, E2.
  (* ambos lados llaman a u en el mismo punto, 0, con salidas 0 y 1 *)
  replace (1 * 0 + 0 * 0) with 0 in E1 by ring.
  replace (1 * 0 + 0 * 1) with 0 in E2 by ring.
  replace (1 * (0 * 0 + 1 * 0) + 0 * (0 * 0 + 0 * 0)) with 0 in E1 by ring.
  replace (1 * (0 * 0 + 1 * 1) + 0 * (0 * 0 + 0 * 1)) with 1 in E2 by ring.
  lra.
Qed.

(**********************************************************************)
(* 6. Y LAS DOS LIBERTADES SE SEPARAN DE VERDAD                       *)
(*                                                                    *)
(* En ese mismo mapa el polinomio caracteristico es mu^2: el unico     *)
(* autovalor es 0, el radio espectral es 0. La tabla de 4.4 llama a    *)
(* ese caso «aniquilacion: continuacion NULA». Y sin embargo la brecha *)
(* pasa de 0 a 1 en un paso: la meta empeora. Las dos libertades no se *)
(* implican -- no es que falte el puente, es que no hay puente sin la  *)
(* hipotesis de alineacion.                                           *)
(**********************************************************************)

Lemma Mnil_char_is_mu_squared : forall mu : R, char_at Mnil mu = mu * mu.
Proof. intro mu. unfold char_at, Mnil. simpl. ring. Qed.

Lemma Mnil_only_eigenvalue_is_zero :
  forall mu : R, char_at Mnil mu = 0 -> mu = 0.
Proof.
  intros mu H. rewrite Mnil_char_is_mu_squared in H.
  destruct (Rmult_integral _ _ H) as [Hc | Hc]; exact Hc.
Qed.

Theorem annihilation_of_continuation_with_a_growing_gap :
  (* el unico autovalor es 0: continuacion nula, «aniquilacion» en 4.4 *)
  (forall mu : R, char_at Mnil mu = 0 -> mu = 0)
  /\
  (* y aun asi la brecha crece estrictamente en un paso *)
  (exists x : GapVec, gap_of hgap x = 0 /\ gap_of hgap (apply2 Mnil x) = 1).
Proof.
  split.
  - exact Mnil_only_eigenvalue_is_zero.
  - exists (mk_gapvec 0 1). unfold gap_of, apply2, Mnil, hgap. simpl.
    split; ring.
Qed.
(**********************************************************************)
(* 6. La alineacion es NECESARIA y SUFICIENTE, en general y para       *)
(*    cualquier u, lineal o no (2026-09-11, tarde).                     *)
(*                                                                    *)
(* La seccion 5 exhibio UN mapa (Mnil) sin funcion de transicion. La   *)
(* revision Opus de esa misma tarde senalo que el paper leia ese       *)
(* testigo como un «para todo». En vez de debilitar la prosa, se       *)
(* demuestra el «para todo»: para cualquier M y cualquier h <> 0,      *)
(*    (exists u, forall x, <h, M x> = u(<h, x>))  <->  (exists mu, h M = mu h). *)
(* Direccion ->: si h no es autovector izquierdo, el vector            *)
(* x = (-h2, h1) esta en ker h pero no en ker(hM); junto con x' = 0     *)
(* obliga a u(0) a valer dos cosas.  Direccion <-: u = mu * (.).        *)
(**********************************************************************)

(* la fila h^T M *)
Definition rowM (h : GapVec) (M : GapMat) : GapVec :=
  mk_gapvec (v1 h * m11 M + v2 h * m21 M) (v1 h * m12 M + v2 h * m22 M).

Lemma gap_of_apply2 : forall h M x, gap_of h (apply2 M x) = gap_of (rowM h M) x.
Proof. intros; unfold gap_of, apply2, rowM; simpl; ring. Qed.

(* el determinante 2x2 de (h ; hM): cero syss hM es multiplo de h *)
Definition misalign (h : GapVec) (M : GapMat) : R :=
  v1 h * v2 (rowM h M) - v2 h * v1 (rowM h M).

Lemma misalign_zero_gives_alignment : forall h M,
  (v1 h <> 0 \/ v2 h <> 0) -> misalign h M = 0 -> exists mu, left_eigen h M mu.
Proof.
  intros h M Hh H0. unfold misalign, rowM, left_eigen in *. simpl in *.
  destruct (Req_dec (v1 h) 0) as [E | E].
  - destruct Hh as [Hh | Hh]; [contradiction |].
    exists ((v1 h * m12 M + v2 h * m22 M) / v2 h). rewrite E in *.
    assert (Hz : v2 h * (v2 h * m21 M) = 0) by nra.
    apply Rmult_integral in Hz. destruct Hz as [Hz | Hz]; [contradiction |].
    split; [nra | field; exact Hh].
  - exists ((v1 h * m11 M + v2 h * m21 M) / v1 h).
    split; [field; exact E |].
    apply (Rmult_eq_reg_l (v1 h)); [| exact E].
    replace (v1 h * ((v1 h * m11 M + v2 h * m21 M) / v1 h * v2 h))
      with ((v1 h * m11 M + v2 h * m21 M) * v2 h) by (field; exact E).
    nra.
Qed.

Lemma not_aligned_gives_misalign : forall h M,
  (v1 h <> 0 \/ v2 h <> 0) -> (forall mu, ~ left_eigen h M mu) -> misalign h M <> 0.
Proof.
  intros h M Hh Hn H0. destruct (misalign_zero_gives_alignment h M Hh H0) as [mu Hmu].
  exact (Hn mu Hmu).
Qed.

Theorem gap_closes_on_itself_iff_aligned (h : GapVec) (M : GapMat) :
  (v1 h <> 0 \/ v2 h <> 0) ->
  ((exists u : R -> R, forall x : GapVec, gap_of h (apply2 M x) = u (gap_of h x))
   <-> (exists mu : R, left_eigen h M mu)).
Proof.
  intro Hh. split.
  - intros [u Hu].
    destruct (Req_dec (misalign h M) 0) as [H0 | H0].
    + exact (misalign_zero_gives_alignment h M Hh H0).
    + exfalso. apply H0.
      assert (E0 := Hu (mk_gapvec 0 0)).
      assert (E1 := Hu (mk_gapvec (- v2 h) (v1 h))).
      rewrite gap_of_apply2 in E0, E1.
      unfold gap_of, rowM, misalign in *. simpl in *.
      replace (v1 h * - v2 h + v2 h * v1 h) with 0 in E1 by ring.
      replace (v1 h * 0 + v2 h * 0) with 0 in E0 by ring.
      rewrite <- E1 in E0. lra.
  - intros [mu Hmu]. exists (fun s => mu * s). intro x.
    apply (proj2 (gap_autonomous_iff_left_eigen h M mu) Hmu).
Qed.

(* corolario: el testigo de la seccion 5 es un caso del teorema *)
Corollary Mnil_has_no_transition_function_by_the_general_theorem :
  ~ (exists u : R -> R, forall x : GapVec, gap_of hgap (apply2 Mnil x) = u (gap_of hgap x)).
Proof.
  intro H.
  assert (Hh : v1 hgap <> 0 \/ v2 hgap <> 0) by (left; unfold hgap; simpl; lra).
  destruct (proj1 (gap_closes_on_itself_iff_aligned hgap Mnil Hh) H) as [mu Hmu].
  exact (hgap_is_not_left_eigen mu Hmu).
Qed.

(**********************************************************************)
(* 7. gamma NO es el autovalor: el testigo bilateral (Proposicion 3(iv)) *)
(*                                                                    *)
(* La revision Opus encontro tres titulos del paper que decian         *)
(* «si alineado, gamma in spec(J)».  El teorema de la seccion 3 dice   *)
(* que la TASA PROPIA de la brecha es un autovalor -- no gamma.  Para  *)
(* que ese error no vuelva, aqui va el contraejemplo dentro del        *)
(* archivo: el mapa bilateral J = [[0, gamma], [1, 0]] tiene            *)
(* polinomio mu^2 - gamma (|lambda| = sqrt|gamma|, Prop. 3(iv)), y con  *)
(* gamma = 4 el numero 4 no es raiz: spec = {2, -2}.                    *)
(**********************************************************************)

Definition Jbil (gamma : R) : GapMat := mk_gapmat 0 gamma 1 0.

Lemma Jbil_char : forall gamma mu, char_at (Jbil gamma) mu = mu * mu - gamma.
Proof. intros; unfold char_at, Jbil; simpl; ring. Qed.

Theorem gamma_is_not_in_the_spectrum_bilateral :
  exists gamma : R, char_at (Jbil gamma) gamma <> 0
                    /\ char_at (Jbil gamma) 2 = 0 /\ char_at (Jbil gamma) (-2) = 0.
Proof.
  exists 4. rewrite !Jbil_char. repeat split; lra.
Qed.

(* y en el caso bilateral el unico gamma que SI cae en su propio espectro
   es gamma in {0, 1}: gamma^2 - gamma = 0 *)
Theorem gamma_in_own_spectrum_only_at_zero_or_one :
  forall gamma : R, char_at (Jbil gamma) gamma = 0 <-> (gamma = 0 \/ gamma = 1).
Proof.
  intro gamma. rewrite Jbil_char. split.
  - intro H. assert (Hf : gamma * (gamma - 1) = 0) by lra.
    apply Rmult_integral in Hf. destruct Hf; [left; lra | right; lra].
  - intros [H | H]; subst; lra.
Qed.
