(**********************************************************************)
(* FreeEnergyUnboundedBelow.v                                          *)
(*                                                                     *)
(* la acotacion casi segura para la instancia softmax no es una conjetura abierta: es       *)
(* FALSA, y por una razon de una linea.                                *)
(*                                                                     *)
(* POR QUE ESTO IMPORTA. El Hecho 5 exige la acotacion casi segura   *)
(* de sup_k (||x_k|| + ||theta_k||). El paper la marca "conjeturada"    *)
(* para softmax y teorema solo en el caso lineal-cuadratico. Este       *)
(* archivo muestra que para la energia libre F = -ln Z de la            *)
(* Definicion 7, tal como esta escrita y sin regularizacion, la mitad   *)
(* LENTA de la acotacion casi segura falla siempre que alguna valencia sea positiva -- que  *)
(* es el caso generico.                                                *)
(*                                                                     *)
(* EL MECANISMO. Escalar la regla, W_q -> c W_q, escala todas las       *)
(* valencias: alpha_j -> c alpha_j. Entonces                            *)
(*                                                                     *)
(*     Z(c) = sum_j exp(c alpha_j / T)  >=  exp(c alpha_max / T),       *)
(*     F(c) = -ln Z(c)                  <=  -c alpha_max / T,           *)
(*                                                                     *)
(* de modo que con alpha_max > 0 la energia libre NO ESTA ACOTADA POR   *)
(* ABAJO a lo largo del rayo, y el descenso de gradiente empuja c hacia *)
(* arriba sin cota: ||theta|| diverge. La derivada radial es            *)
(* dF/dc = -<alpha>_w / T, que tiende a -alpha_max/T < 0, asi que el    *)
(* empuje no se agota.                                                  *)
(*                                                                     *)
(* En el vocabulario del marco: si el entorno es en promedio ATRACTIVO  *)
(* (valencia media positiva), el jugador afila su atencion sin limite y *)
(* sus reglas divergen. No es una patologia numerica -- es lo que el    *)
(* objetivo pide.                                                      *)
(*                                                                     *)
(* ALCANCE, declarado. Es sobre la mitad LENTA de la acotacion casi segura (el ||theta_k||),*)
(* sobre la energia libre EXACTAMENTE como la Definicion 7 la escribe   *)
(* (sin termino de regularizacion, que es lo que el algoritmo real      *)
(* hace), y a lo largo del rayo de escala. No dice nada sobre la mitad  *)
(* rapida, que la contraccion small-gain sí acota                       *)
(* (CoupledSmallGainGlobalDecay.v).                                     *)
(*                                                                     *)
(* Verificacion: `./coq/check.sh theories/FreeEnergyUnboundedBelow.v`.  *)
(**********************************************************************)

Require Import Reals Lra Lia.
Open Scope R_scope.

(* La particion y la energia libre, en el caso de dos regiones -- el
   mismo testigo escalar que usan la Observacion 7 y el Apendice C. *)
Definition Zscaled (T a1 a2 c : R) : R := exp (c * a1 / T) + exp (c * a2 / T).
Definition Fenergy (T a1 a2 c : R) : R := - ln (Zscaled T a1 a2 c).

(* Esta stdlib trae `ln_increasing` (estricta) y no `ln_le`. Se arma. *)
Lemma ln_le_of_le (x y : R) (Hx : 0 < x) (Hxy : x <= y) : ln x <= ln y.
Proof.
  destruct (Rle_lt_or_eq_dec x y Hxy) as [Hlt | Heq].
  - left. apply ln_increasing; assumption.
  - right. rewrite Heq. reflexivity.
Qed.

(* Escalar hacia arriba aumenta la valencia, cuando la valencia es positiva. *)
Lemma scale_lt (T a c c' : R) (HT : 0 < T) (Ha : 0 < a) (H : c < c') :
  c * a / T < c' * a / T.
Proof.
  unfold Rdiv. apply Rmult_lt_compat_r.
  - apply Rinv_0_lt_compat; exact HT.
  - apply Rmult_lt_compat_r; assumption.
Qed.

Lemma Zscaled_pos (T a1 a2 c : R) : 0 < Zscaled T a1 a2 c.
Proof. unfold Zscaled. pose proof (exp_pos (c*a1/T)); pose proof (exp_pos (c*a2/T)); lra. Qed.

(* ================================================================== *)
(* 1. La cota: F(c) <= -c*a1/T. Un solo termino de la suma alcanza.    *)
(* ================================================================== *)

Theorem free_energy_le_linear (T a1 a2 c : R) (HT : 0 < T) :
  Fenergy T a1 a2 c <= - (c * a1 / T).
Proof.
  unfold Fenergy.
  assert (Hge : exp (c * a1 / T) <= Zscaled T a1 a2 c).
  { unfold Zscaled. pose proof (exp_pos (c*a2/T)). lra. }
  assert (Hln : c * a1 / T <= ln (Zscaled T a1 a2 c)).
  { rewrite <- (ln_exp (c * a1 / T)).
    apply ln_le_of_le; [apply exp_pos | exact Hge]. }
  lra.
Qed.

(* ================================================================== *)
(* 2. NO ESTA ACOTADA POR ABAJO: para cualquier cota B hay un c que la *)
(*    perfora. Es la negacion literal de la mitad lenta de la acotacion casi segura.       *)
(* ================================================================== *)

Theorem free_energy_unbounded_below (T a1 a2 : R) (HT : 0 < T) (Ha1 : 0 < a1) :
  forall B : R, exists c : R, 0 < c /\ Fenergy T a1 a2 c < B.
Proof.
  intro B.
  (* basta c > (-B) * T / a1, y ademas c > 0 *)
  set (c := Rmax 1 ((Rabs B + 1) * T / a1)).
  assert (Hc1 : 1 <= c) by apply Rmax_l.
  assert (Hc2 : (Rabs B + 1) * T / a1 <= c) by apply Rmax_r.
  assert (Hcpos : 0 < c) by lra.
  exists c. split; [exact Hcpos |].
  pose proof (free_energy_le_linear T a1 a2 c HT) as Hle.
  (* de Hc2: c * a1 / T >= Rabs B + 1 > B *)
  assert (Hkey : Rabs B + 1 <= c * a1 / T).
  { apply (Rmult_le_reg_r (T / a1)).
    - apply Rdiv_lt_0_compat; lra.
    - replace (c * a1 / T * (T / a1)) with c by (field; lra).
      replace ((Rabs B + 1) * (T / a1)) with ((Rabs B + 1) * T / a1)
        by (unfold Rdiv; ring).
      exact Hc2. }
  (* lra necesita AMBAS cotas de Rabs: B <= |B| y -|B| <= B. La segunda
     sale de Rle_abs aplicado a -B mas Rabs_Ropp. *)
  pose proof (Rle_abs B) as Hup.
  pose proof (Rle_abs (- B)) as Hlow. rewrite Rabs_Ropp in Hlow.
  lra.
Qed.

(* ================================================================== *)
(* 3. Y no hay minimizador: el descenso no puede detenerse.             *)
(* ================================================================== *)

Theorem free_energy_has_no_minimizer (T a1 a2 : R) (HT : 0 < T) (Ha1 : 0 < a1) :
  forall c0 : R, exists c : R, Fenergy T a1 a2 c < Fenergy T a1 a2 c0.
Proof.
  intro c0.
  destruct (free_energy_unbounded_below T a1 a2 HT Ha1 (Fenergy T a1 a2 c0))
    as [c [_ Hlt]].
  exists c. exact Hlt.
Qed.

(* ================================================================== *)
(* 4. La lectura en el vocabulario del marco.                          *)
(*                                                                     *)
(*    Con AMBAS valencias positivas -- entorno atractivo en las dos     *)
(*    regiones -- la energia es estrictamente decreciente en la escala: *)
(*    afilar la atencion siempre paga, y por eso no se detiene.         *)
(* ================================================================== *)

Theorem sharpening_always_pays (T a1 a2 c c' : R)
  (HT : 0 < T) (Ha1 : 0 < a1) (Ha2 : 0 < a2) (Hcc : c < c') :
  Fenergy T a1 a2 c' < Fenergy T a1 a2 c.
Proof.
  unfold Fenergy.
  assert (HZ : Zscaled T a1 a2 c < Zscaled T a1 a2 c').
  { unfold Zscaled. apply Rplus_lt_compat; apply exp_increasing;
      apply scale_lt; assumption. }
  assert (Hln : ln (Zscaled T a1 a2 c) < ln (Zscaled T a1 a2 c')).
  { apply ln_increasing; [apply Zscaled_pos | exact HZ]. }
  lra.
Qed.

(**********************************************************************)
(* 5. QUE LO ARREGLA: un regularizador, y no es un detalle de           *)
(*    implementacion.                                                  *)
(*                                                                     *)
(* Lo de arriba rompe el PUENTE, no el Teorema 1. El Teorema 1 es un    *)
(* enunciado sobre la EDO lenta y solo necesita la estabilidad rapida via el Lema 2. Lo  *)
(* que necesita la acotacion casi segura es el Hecho 5, la reduccion del algoritmo discreto *)
(* a esa EDO. Sin la acotacion casi segura, la EDO lenta NO es el limite del algoritmo      *)
(* real: el Teorema 1 sigue siendo cierto de la EDO y deja de hablar    *)
(* del sistema que se corre.                                           *)
(*                                                                     *)
(* Y hay una sola cosa que lo repara, que es la que todo el mundo pone  *)
(* por costumbre sin saber que la necesita para esto: agregar un        *)
(* termino cuadratico (mu/2)||theta||^2 -- weight decay. Con el, la     *)
(* energia pasa a ser COERCIVA: el cuadratico le gana al lineal, la     *)
(* energia tiende a +infinito, los conjuntos de subnivel son acotados y *)
(* la acotacion casi segura vale.                                                          *)
(*                                                                     *)
(* Enunciado asi, el weight decay deja de ser higiene de entrenamiento  *)
(* y pasa a ser LA CONDICION QUE HACE LEGITIMA LA REDUCCION A DOS       *)
(* ESCALAS. Es la clase de cosa que un marco que dice cuantificar       *)
(* deberia poder decir, y este puede.                                   *)
(**********************************************************************)

Definition Freg (T a1 a2 mu c : R) : R :=
  Fenergy T a1 a2 c + mu / 2 * (c * c).

(* La particion esta acotada por arriba por dos veces su termino mayor. *)
Lemma Zscaled_le_twice_max (T a1 a2 c M : R) (HT : 0 < T)
  (H1 : c * a1 / T <= c * M / T) (H2 : c * a2 / T <= c * M / T) :
  Zscaled T a1 a2 c <= 2 * exp (c * M / T).
Proof.
  unfold Zscaled.
  assert (E1 : exp (c * a1 / T) <= exp (c * M / T))
    by (destruct (Rle_lt_or_eq_dec _ _ H1) as [Hlt | Heq];
        [left; apply exp_increasing; exact Hlt | rewrite Heq; right; reflexivity]).
  assert (E2 : exp (c * a2 / T) <= exp (c * M / T))
    by (destruct (Rle_lt_or_eq_dec _ _ H2) as [Hlt | Heq];
        [left; apply exp_increasing; exact Hlt | rewrite Heq; right; reflexivity]).
  lra.
Qed.

(* Cota inferior cuadratica: el regularizador domina. *)
Theorem regularized_energy_lower_bound (T a1 a2 mu c M : R) (HT : 0 < T)
  (H1 : c * a1 / T <= c * M / T) (H2 : c * a2 / T <= c * M / T) :
  Freg T a1 a2 mu c >= mu / 2 * (c * c) - c * M / T - ln 2.
Proof.
  unfold Freg, Fenergy.
  pose proof (Zscaled_le_twice_max T a1 a2 c M HT H1 H2) as Hz.
  pose proof (Zscaled_pos T a1 a2 c) as Hpos.
  assert (Hln : ln (Zscaled T a1 a2 c) <= ln (2 * exp (c * M / T)))
    by (apply ln_le_of_le; assumption).
  rewrite ln_mult in Hln; [| lra | apply exp_pos].
  rewrite ln_exp in Hln.
  lra.
Qed.

(* COERCIVIDAD: pasado un umbral explicito, la energia regularizada
   supera cualquier cota. Los conjuntos de subnivel son acotados, que es
   lo que la acotacion casi segura pide. *)
Theorem regularized_energy_coercive (T a1 a2 mu M : R)
  (HT : 0 < T) (Hmu : 0 < mu) :
  forall B : R, exists C : R, 0 < C /\
    forall c : R, C <= c ->
      c * a1 / T <= c * M / T -> c * a2 / T <= c * M / T ->
      Freg T a1 a2 mu c > B.
Proof.
  intro B.
  set (C := Rmax 1 (Rmax (2 / mu * (M / T + 1)) (B + ln 2 + 1))).
  assert (HC1 : 1 <= C) by apply Rmax_l.
  assert (HCrest : Rmax (2 / mu * (M / T + 1)) (B + ln 2 + 1) <= C) by apply Rmax_r.
  assert (HC2 : 2 / mu * (M / T + 1) <= C)
    by (eapply Rle_trans; [apply Rmax_l | exact HCrest]).
  assert (HC3 : B + ln 2 + 1 <= C)
    by (eapply Rle_trans; [apply Rmax_r | exact HCrest]).
  exists C. split; [lra |].
  intros c Hc Ha1 Ha2.
  pose proof (regularized_energy_lower_bound T a1 a2 mu c M HT Ha1 Ha2) as Hlb.
  (* de HC2: mu/2 * c >= M/T + 1, luego mu/2*c^2 - c*M/T >= c *)
  assert (Hcpos : 0 < c) by lra.
  assert (Hmid : M / T + 1 <= mu / 2 * c).
  { apply (Rmult_le_reg_l (2 / mu)); [apply Rdiv_lt_0_compat; lra |].
    replace (2 / mu * (mu / 2 * c)) with c by (field; lra).
    lra. }
  assert (Hquad : c <= mu / 2 * (c * c) - c * M / T) by nra.
  lra.
Qed.
