(**********************************************************************)
(* tanh(x) <= x, y de ahi CONTRACCION GLOBAL para transporte negativo. *)
(*                                                                    *)
(* Contexto. ProductMeasureCubeKeysN2.v mostro que sobre claves de     *)
(* cubo con transporte diagonal la capa rapida se parte en             *)
(* coordenadas, cada una igual al sistema R=2 de la Observacion 7:     *)
(*     F(p) = p + eta*m*tanh(p/s).                                     *)
(* TransportSignDichotomy.v probo que el SIGNO de m decide la          *)
(* direccion (m<0 acerca, m>0 aleja), pero solo en la forma debil "se  *)
(* mueve hacia": sin cota de paso y sin tanh(x) <= x no se podia       *)
(* concluir que el iterado efectivamente contraiga.                    *)
(*                                                                    *)
(* Lo que se cierra aca.                                               *)
(*  - mytanh_le_id : 0 <= x -> mytanh x <= x. La ruta es g(x) := x -   *)
(*    mytanh x, con g(0)=0 y g'(x) = mytanh(x)^2 >= 0, cerrada por     *)
(*    MVT_cor1. Se evita a proposito la ruta algebraica directa        *)
(*    (e^y(2-y) <= 2+y), que pide una cota tipo Pade.                  *)
(*    NOTA: derive_increasing_interv NO sirve aqui -- exige derivada   *)
(*    ESTRICTAMENTE positiva, y g'(0) = 0.                             *)
(*  - mytanh_odd : mytanh(-x) = - mytanh x. Tampoco existia.           *)
(*  - Fc_global_contraction : para F(p) = p - eta*c*mytanh(p/s) con    *)
(*    eta,c,s > 0 y la cota de paso eta*c/s < 2,                       *)
(*        |F(p)| < |p|  para todo p <> 0,                              *)
(*    con F(0) = 0. Contraccion global hacia el punto fijo, no solo    *)
(*    "se mueve hacia".                                                *)
(*                                                                    *)
(* Es el espejo exacto de HopfieldResidualInstability.repels_from_zero *)
(* (que prueba |F(p)| > |p| en el caso de transporte positivo). Con    *)
(* los dos, el criterio de signo sobre esta familia queda cerrado en   *)
(* forma fuerte: transporte negativo con paso acotado contrae;         *)
(* transporte positivo repele.                                         *)
(*                                                                    *)
(* Sobre la cota de paso: eta*c/s < 2 es necesaria, no cosmetica. Con  *)
(* 1 < eta*c/s < 2 el mapa SOBREPASA el punto fijo (F(p) cambia de     *)
(* signo) y aun asi contrae en modulo -- por eso la prueba usa         *)
(* Rabs_def1 y no Rabs_right: suponer F(p) >= 0 es falso en ese rango, *)
(* y Coq lo rechazo hasta corregirlo.                                  *)
(*                                                                    *)
(* Alcance honesto. Una coordenada, transporte diagonal, capa rapida.  *)
(* NO prueba la estabilidad rapida: esta pide ademas unicidad del equilibrio y          *)
(* estabilidad global del mapa acoplado de DOS jugadores (K.4, aviso   *)
(* del mapa acoplado), y aca hay un solo jugador con el entorno        *)
(* congelado. Para M llena no hay desacople y esto no aplica.          *)
(*                                                                    *)
(* Verificacion: 0 Admitted, ./coq/check.sh codigo 0.                  *)
(**********************************************************************)
Require Import Reals Lra.
Require Import Libertad.HopfieldResidualInstability.
Require Import Libertad.RelaxationGlobalContraction.
Open Scope R_scope.

(* g(x) := x - mytanh x.  g(0)=0, g' = mytanh^2 >= 0, luego g >= 0 en x>=0. *)
Definition g (x : R) : R := x - mytanh x.

Lemma g_derivable_pt_lim (x : R) : derivable_pt_lim g x (mytanh x * mytanh x).
Proof.
  unfold g.
  pose proof (derivable_pt_lim_minus (fun t => t) mytanh x 1 (1 - mytanh x * mytanh x)
                (derivable_pt_lim_id x) (mytanh_derivable x)) as H.
  assert (Heq : 1 - (1 - mytanh x * mytanh x) = mytanh x * mytanh x) by ring.
  rewrite Heq in H. exact H.
Qed.

Lemma g_derivable : derivable g.
Proof.
  intro x. exists (mytanh x * mytanh x). apply g_derivable_pt_lim.
Qed.

Lemma g_zero : g 0 = 0.
Proof. unfold g. rewrite tanh_zero. ring. Qed.

(* derive_pt de g coincide con mytanh^2, para cualquier prueba de derivabilidad *)
Lemma g_derive_pt (x : R) (pr : derivable g) :
  derive_pt g x (pr x) = mytanh x * mytanh x.
Proof.
  apply derive_pt_eq_0. apply g_derivable_pt_lim.
Qed.

Theorem mytanh_le_id (x : R) (Hx : 0 <= x) : mytanh x <= x.
Proof.
  destruct (Rle_lt_or_eq_dec 0 x Hx) as [Hlt | Heq].
  - (* 0 < x : MVT sobre [0,x] *)
    destruct (MVT_cor1 g 0 x g_derivable Hlt) as [c [Hval Hc]].
    rewrite g_zero in Hval.
    rewrite (g_derive_pt c g_derivable) in Hval.
    assert (Hsq : 0 <= mytanh c * mytanh c) by (apply Rle_0_sqr_alt || nra).
    assert (0 <= mytanh c * mytanh c * (x - 0)) by nra.
    unfold g in Hval. lra.
  - subst. rewrite tanh_zero. lra.
Qed.

Lemma mytanh_odd (x : R) : mytanh (-x) = - mytanh x.
Proof.
  unfold mytanh.
  replace (- - x) with x by ring.
  pose proof (tanh_denom_pos x) as H1.
  pose proof (tanh_denom_pos (-x)) as H2.
  replace (- - x) with x in H2 by ring.
  field. lra.
Qed.

Section GlobalContraction.
Variable eta c s : R.
Hypothesis Heta : eta > 0.
Hypothesis Hc : c > 0.
Hypothesis Hs : s > 0.
Hypothesis Hstep : eta * c / s < 2.      (* cota de paso *)

Definition Fc (p : R) : R := p - eta * c * mytanh (p / s).

Lemma Fc_zero : Fc 0 = 0.
Proof.
  unfold Fc. replace (0 / s) with 0 by (field; lra).
  rewrite tanh_zero. ring.
Qed.

Lemma inv_s_pos : 0 < / s.
Proof. apply Rinv_0_lt_compat; lra. Qed.

(* CONTRACCION GLOBAL: |F(p)| < |p| para todo p distinto de 0. *)
Theorem Fc_global_contraction (p : R) (Hp : p <> 0) : Rabs (Fc p) < Rabs p.
Proof.
  pose proof inv_s_pos as Hinv.
  assert (Hec : 0 < eta * c) by (apply Rmult_lt_0_compat; lra).
  unfold Fc.
  destruct (Rtotal_order p 0) as [Hneg | [Heq | Hpos]]; [| lra |].
  - (* p < 0 : se trabaja con q := -p > 0 y la imparidad de mytanh *)
    assert (Hq : 0 <= (-p) / s) by (unfold Rdiv; nra).
    pose proof (mytanh_le_id ((-p)/s) Hq) as Hle.
    assert (Hodd : mytanh (p/s) = - mytanh ((-p)/s)).
    { replace (p/s) with (-((-p)/s)) by (field; lra).
      rewrite mytanh_odd. reflexivity. }
    assert (Ht : 0 < mytanh ((-p)/s)).
    { apply tanh_pos. unfold Rdiv. nra. }
    assert (Hgt0 : 0 < eta * c * mytanh ((-p)/s))
      by (apply Rmult_lt_0_compat; lra).
    assert (Hb : eta * c * mytanh ((-p)/s) <= eta * c * ((-p)/s))
      by (apply Rmult_le_compat_l; lra).
    assert (Hid : eta * c * ((-p)/s) = (eta * c / s) * (-p)) by (field; lra).
    assert (Hlt : (eta * c / s) * (-p) < 2 * (-p)) by nra.
    rewrite Hodd.
    rewrite (Rabs_left p) by lra.
    apply Rabs_def1; lra.
  - (* p > 0 *)
    assert (Hq : 0 <= p / s) by (unfold Rdiv; nra).
    pose proof (mytanh_le_id (p/s) Hq) as Hle.
    assert (Ht : 0 < mytanh (p/s)) by (apply tanh_pos; unfold Rdiv; nra).
    assert (Hgt0 : 0 < eta * c * mytanh (p/s))
      by (apply Rmult_lt_0_compat; lra).
    assert (Hb : eta * c * mytanh (p/s) <= eta * c * (p/s))
      by (apply Rmult_le_compat_l; lra).
    assert (Hid : eta * c * (p/s) = (eta * c / s) * p) by (field; lra).
    assert (Hlt : (eta * c / s) * p < 2 * p) by nra.
    rewrite (Rabs_right p) by lra.
    apply Rabs_def1; lra.
Qed.

End GlobalContraction.
