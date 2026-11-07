(**********************************************************************)
(* QuantitativeFrontier.v                                             *)
(*                                                                    *)
(* P1.1 DEL PLAN: el nucleo del Teorema-meta 1 de P1, mecanizado.     *)
(*                                                                    *)
(* El plan de trabajo enuncia el Teorema-meta 1 («frontera cuantitativa») *)
(* como                                                                *)
(*                                                                    *)
(*   sign(gamma-1) = sign(|lambda|-1) = sign(Lambda) = sign(kappa_0)  *)
(*                                                                    *)
(* y §5 item 7 del paper ya dice en PROSA que gamma=1, |lambda|=1 y   *)
(* Lambda=0 «leen la misma frontera a tres escalas». Lo que faltaba   *)
(* no era la afirmacion: era que estuviera numerada y que su nucleo   *)
(* estuviera probado en vez de asegurado.                             *)
(*                                                                    *)
(* QUE SE PRUEBA. Las tres lecturas coinciden en SIGNO, no solo en    *)
(* ubicacion: bajo |lambda| = sqrt(gamma) (Proposicion 3(iv), rama    *)
(* gamma >= 0) y Lambda = ln(rho(J)) (exacto en el regimen            *)
(* hiperbolico), los seis bicondicionales de three_thresholds_agree   *)
(* dan contraccion/filo/expansion leidos por cualquiera de los tres.  *)
(* Elemental —monotonia de sqrt y de ln— y por eso mismo el lugar     *)
(* donde el meta-teorema deja de ser una lista de piezas.             *)
(*                                                                    *)
(* LA CUARTA PATA NO ESTA, Y ES A PROPOSITO. El enunciado del plan    *)
(* incluye sign(kappa_0), pero §5 item 7 declara que kappa_0 = 0      *)
(* entrega la frontera a nivel de reglas SOLO en el limite            *)
(* eta_s -> 0+, y que a paso finito kappa_0 > 0 es necesario, NO      *)
(* suficiente. Meter esa igualdad aca convertiria un limite en una    *)
(* equivalencia, que es exactamente la clase de sobre-enunciado que   *)
(* este proyecto ya se corrigio dos veces. Queda como pata declarada  *)
(* y no probada.                                                      *)
(*                                                                    *)
(* LAS DOS HIPOTESIS SON LAS DE SUS PIEZAS, no comodidades:           *)
(*   - gamma >= 0: fuera de esa rama la Proposicion 3(iv) da          *)
(*     |lambda| = sqrt|gamma| y el Corolario 1 muestra que «mas       *)
(*     ayuda» (gamma < 0) rota en vez de contraer — otro regimen;     *)
(*   - 0 < lambda (hiperbolicidad): en la frontera no hiperbolica     *)
(*     Lambda = 0 NO separa destinos, deciden los terminos no         *)
(*     lineales, y el propio §4.4 lo dice.                            *)
(*                                                                    *)
(* ALCANCE. Esto es el nucleo de SIGNO del meta-teorema, no el        *)
(* meta-teorema con sus terminos de error O(||remanente no lineal||): *)
(* las cotas cuantitativas viven en sus piezas —la de Euler en        *)
(* K.14 (`EulerTruncationFromLipschitz.v`, ya sin M2 importada) y la  *)
(* de alineacion en B.4—, y ensamblarlas en una sola cota es trabajo  *)
(* aparte que este archivo no hace.                                   *)
(*                                                                    *)
(* Verificacion: `./coq/check.sh theories/QuantitativeFrontier.v`.    *)
(**********************************************************************)

Require Import Reals Lra.
Open Scope R_scope.

Section QuantitativeFrontier.

(* --- leg 1: the square-root link of Proposición 3(iv), |lambda| = sqrt|gamma| --- *)

Lemma sqrt_below_one (g : R) (Hg : 0 <= g) : sqrt g < 1 <-> g < 1.
Proof.
  split; intro H.
  - destruct (Rle_lt_dec 1 g) as [Hge | Hlt]; [| exact Hlt].
    assert (sqrt 1 <= sqrt g) by (apply sqrt_le_1; lra).
    rewrite sqrt_1 in *. lra.
  - rewrite <- sqrt_1. apply sqrt_lt_1; lra.
Qed.

Lemma sqrt_above_one (g : R) (Hg : 0 <= g) : 1 < sqrt g <-> 1 < g.
Proof.
  split; intro H.
  - destruct (Rle_lt_dec g 1) as [Hle | Hlt]; [| exact Hlt].
    assert (sqrt g <= sqrt 1) by (apply sqrt_le_1; lra).
    rewrite sqrt_1 in *. lra.
  - rewrite <- sqrt_1. apply sqrt_lt_1; lra.
Qed.

Lemma sqrt_at_one (g : R) (Hg : 0 <= g) : sqrt g = 1 <-> g = 1.
Proof.
  split; intro H.
  - destruct (Rtotal_order g 1) as [Hlt | [Heq | Hgt]].
    + apply (sqrt_below_one g Hg) in Hlt. lra.
    + exact Heq.
    + apply (sqrt_above_one g Hg) in Hgt. lra.
  - rewrite H. apply sqrt_1.
Qed.

(* --- leg 2: the logarithmic link, Lambda = ln rho(J) in the hyperbolic regime --- *)

Lemma ln_below_zero (r : R) (Hr : 0 < r) : ln r < 0 <-> r < 1.
Proof.
  split; intro H.
  - destruct (Rle_lt_dec 1 r) as [Hge | Hlt]; [| exact Hlt].
    destruct (Rle_lt_or_eq_dec 1 r Hge) as [Hgt | Heq].
    + assert (ln 1 < ln r) by (apply ln_increasing; lra).
      rewrite ln_1 in *. lra.
    + rewrite <- Heq, ln_1 in H. lra.
  - assert (ln r < ln 1) by (apply ln_increasing; lra).
    rewrite ln_1 in *. lra.
Qed.

Lemma ln_above_zero (r : R) (Hr : 0 < r) : 0 < ln r <-> 1 < r.
Proof.
  split; intro H.
  - destruct (Rle_lt_dec r 1) as [Hle | Hlt]; [| exact Hlt].
    destruct (Rle_lt_or_eq_dec r 1 Hle) as [Hlt1 | Heq].
    + assert (ln r < ln 1) by (apply ln_increasing; lra).
      rewrite ln_1 in *. lra.
    + rewrite Heq, ln_1 in H. lra.
  - assert (ln 1 < ln r) by (apply ln_increasing; lra).
    rewrite ln_1 in *. lra.
Qed.

(* --- THE ASSEMBLY: the three readings agree in SIGN, not merely in location --- *)

Theorem three_thresholds_agree (gamma lambda Lambda : R)
    (Hg : 0 <= gamma)
    (Hlam : lambda = sqrt gamma)          (* Proposición 3(iv), rama gamma >= 0 *)
    (Hpos : 0 < lambda)                   (* régimen hiperbólico: rho <> 0 *)
    (HL : Lambda = ln lambda) :           (* Lambda = ln rho(J), exacto si hiperbólico *)
  (gamma < 1 <-> lambda < 1) /\
  (gamma = 1 <-> lambda = 1) /\
  (1 < gamma <-> 1 < lambda) /\
  (Lambda < 0 <-> lambda < 1) /\
  (Lambda = 0 <-> lambda = 1) /\
  (0 < Lambda <-> 1 < lambda).
Proof.
  subst lambda Lambda.
  split; [symmetry; apply sqrt_below_one; exact Hg |].
  split; [symmetry; apply sqrt_at_one; exact Hg |].
  split; [symmetry; apply sqrt_above_one; exact Hg |].
  split; [apply ln_below_zero; exact Hpos |].
  split.
  - split; intro H.
    + destruct (Rtotal_order (sqrt gamma) 1) as [Hlt | [Heq | Hgt]].
      * apply (ln_below_zero _ Hpos) in Hlt. lra.
      * exact Heq.
      * apply (ln_above_zero _ Hpos) in Hgt. lra.
    + rewrite H. apply ln_1.
  - apply ln_above_zero; exact Hpos.
Qed.

End QuantitativeFrontier.
