(** * Definicion 6 (destinos cualitativos), entera, y su particion

    La fila del Apendice O la daba en parte: la clausula del caos-acotado que usa la
    Proposicion 13 estaba codificada (PlanarLinearNoBoundedChaos.v), «el resto de la taxonomia
    no». Aca estan los seis destinos para un mapa phi sobre un espacio con distancia (simetrica,
    triangular, separadora), y lo que la definicion afirma de ellos:

    - [vacio], [atractor_fijo], [ciclo], [complejidad_marginal], [caos_acotado], [escape], con
      la precedencia del enunciado: ciclo no converge a un punto (un punto fijo es una orbita de
      periodo 1 y su destino es vacio o atractor-fijo), y una orbita que cumple a la vez la
      condicion de complejidad-marginal (estructuras localizadas persistentes) y la del caos es
      complejidad-marginal.
    - [definicion6_exhaustive], [definicion6_exclusive]: «con esa precedencia los seis destinos
      parten las orbitas». La exhaustividad usa que el limite de una orbita es un punto fijo
      cuando phi es continua ([conv_fixed]); la exclusion, que los limites son unicos
      ([conv_unique]) y que las orbitas convergentes, eventualmente periodicas o atraidas por
      un ciclo son acotadas.
    - [no_escape_in_bounded_space], [definicion6_finite_board]: los dos destinos imposibles por
      construccion que nombra el texto: no hay escape en un espacio acotado, y en un espacio
      finito (un tablero finito) toda orbita es eventualmente periodica ([finite_evper], el
      Lema 1 por casilleros), asi que su destino es vacio, atractor-fijo o ciclo.

    El exponente de Lyapunov Lam y las «estructuras localizadas persistentes» entran como
    datos de la orbita: la definicion los usa como lecturas dadas (Apendice B para Lam), y la
    particion vale para cualesquiera. La complejidad-marginal sigue siendo, como dice la propia
    definicion, una etiqueta y no un invariante calculable; lo mecanizado es que esta bien
    definida y que con ella los seis destinos parten las orbitas.

    Axiomas: los clasicos de mathcomp (boolp), para la exhaustividad. *)

From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice fintype finfun bigop order ssralg ssrnum.
From mathcomp Require Import boolp classical_sets reals.
From mathcomp Require Import lra.
Import Order.TTheory GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Section Destinos.
Variable R : realType.
Variable X : Type.
Variable dist : X -> X -> R.
Hypotheses (dist_ge0 : forall x y, 0 <= dist x y) (dist_sym : forall x y, dist x y = dist y x)
  (dist_tri : forall x y z, dist x z <= dist x y + dist y z)
  (dist_eq0 : forall x y, dist x y = 0 -> x = y).
Variable phi : X -> X.
Variable D : X -> Prop.                  (* los estados degenerados designados *)
Variable Lam : X -> R.                   (* el exponente de Lyapunov de la orbita *)
Variable structured : X -> Prop.         (* estructuras localizadas persistentes *)

Definition orbit_at (x : X) (t : nat) : X := iter t phi x.

Definition conv (x p : X) : Prop :=
  forall e, 0 < e -> exists T, forall t, (T <= t)%N -> dist (orbit_at x t) p < e.
Definition orbit_converges (x : X) : Prop := exists p, conv x p.
Definition evper (x : X) : Prop :=
  exists t0 k, (0 < k)%N /\ forall t, (t0 <= t)%N -> orbit_at x (t + k) = orbit_at x t.
Definition per_pt (q : X) (k : nat) : Prop := (0 < k)%N /\ iter k phi q = q.
Definition attracted (x : X) : Prop :=
  exists q k, per_pt q k /\ forall e, 0 < e -> exists T, forall t, (T <= t)%N ->
    exists j, (j < k)%N /\ dist (orbit_at x t) (iter j phi q) < e.
Definition bounded (x : X) : Prop := exists M, forall t, dist x (orbit_at x t) <= M.
Definition omega (x y : X) : Prop :=
  forall e, 0 < e -> forall T, exists t, (T <= t)%N /\ dist (orbit_at x t) y < e.
Definition connecting (y : X) : Prop :=
  exists p q, [/\ phi p = p, phi q = q, conv y p &
    exists z : nat -> X, [/\ z 0%N = y, forall k, phi (z k.+1) = z k &
      forall e, 0 < e -> exists T, forall k, (T <= k)%N -> dist (z k) q < e]].
Definition simple_pt (y : X) : Prop := phi y = y \/ (exists k, per_pt y k) \/ connecting y.
Definition chaos_cond (x : X) : Prop := ~ (forall y, omega x y -> simple_pt y) /\ 0 < Lam x.

(* DEFINICION 6: los seis destinos, con la precedencia del enunciado. *)
Definition vacio (x : X) := exists2 p, D p & conv x p.
Definition atractor_fijo (x : X) := exists p, [/\ phi p = p, ~ D p & conv x p].
Definition ciclo (x : X) := ~ orbit_converges x /\ (evper x \/ attracted x).
Definition complejidad_marginal (x : X) :=
  [/\ bounded x, ~ orbit_converges x, ~ (evper x \/ attracted x) & (structured x \/ ~ chaos_cond x)].
Definition caos_acotado (x : X) :=
  [/\ bounded x, ~ orbit_converges x, ~ (evper x \/ attracted x) & (chaos_cond x /\ ~ structured x)].
Definition escape (x : X) := ~ bounded x.

Lemma conv_unique x p q : conv x p -> conv x q -> p = q.
Proof.
move=> Hp Hq; apply: dist_eq0; apply/eqP; rewrite eq_le dist_ge0 andbT.
apply/ler_addgt0Pr => e e0.
have e2 : 0 < e / 2 by apply: divr_gt0.
have [T1 H1] := Hp _ e2; have [T2 H2] := Hq _ e2.
have h1 := H1 (maxn T1 T2) (leq_maxl _ _); have h2 := H2 (maxn T1 T2) (leq_maxr _ _).
have T := dist_tri p (orbit_at x (maxn T1 T2)) q.
rewrite (dist_sym p (orbit_at x (maxn T1 T2))) in T.
rewrite add0r; lra.
Qed.

Lemma finite_bound (f : nat -> R) T : exists M, forall t, (t < T)%N -> f t <= M.
Proof.
elim: T => [|T [M HM]]; first by exists 0.
exists (Num.max M (f T)) => t; rewrite ltnS leq_eqVlt => /orP [/eqP ->|Ht].
  by rewrite le_max lexx orbT.
by rewrite le_max HM.
Qed.

Lemma orbit_atS x t : orbit_at x t.+1 = phi (orbit_at x t).
Proof. by rewrite /orbit_at iterS. Qed.

Lemma conv_bounded x p : conv x p -> bounded x.
Proof.
move=> Hp; have [T HT] := Hp 1 ltr01.
have [M HM] := finite_bound (fun t => dist x (orbit_at x t)) T.
exists (Num.max M (dist x p + 1)) => t.
case: (ltnP t T) => Ht; first by rewrite le_max HM.
have h1 := HT t Ht; have h2 := dist_tri x p (orbit_at x t); rewrite (dist_sym p) in h2.
by rewrite le_max; apply/orP; right; lra.
Qed.

Lemma evper_bounded x : evper x -> bounded x.
Proof.
move=> [t0 [k [k0 Hk]]].
have [M HM] := finite_bound (fun t => dist x (orbit_at x t)) (t0 + k).
exists M => t; elim/ltn_ind: t => t IH.
case: (ltnP t (t0 + k)) => Ht; first exact: HM.
have Hs : (t0 <= t - k)%N by rewrite leq_subRL ?(leq_trans (leq_addl t0 k)) // addnC.
have Et : orbit_at x t = orbit_at x (t - k) by rewrite -(Hk _ Hs) subnK // (leq_trans (leq_addl t0 k)).
rewrite Et; apply: IH; rewrite ltn_subrL k0 andTb.
exact: leq_trans k0 (leq_trans (leq_addl t0 k) Ht).
Qed.

Lemma attracted_bounded x : attracted x -> bounded x.
Proof.
move=> [q [k [[k0 _] Hq]]].
have [T HT] := Hq 1 ltr01.
have [Mq HMq] := finite_bound (fun j => dist x (iter j phi q)) k.
have [M HM] := finite_bound (fun t => dist x (orbit_at x t)) T.
exists (Num.max M (Mq + 1)) => t.
case: (ltnP t T) => Ht; first by rewrite le_max HM.
have [j [Hj hj]] := HT t Ht.
have h2 := dist_tri x (iter j phi q) (orbit_at x t); rewrite (dist_sym (iter j phi q)) in h2.
have h3 := HMq j Hj.
by rewrite le_max; apply/orP; right; lra.
Qed.

Hypothesis phi_cont : forall p e, 0 < e -> exists2 d, 0 < d & forall y, dist p y < d -> dist (phi p) (phi y) < e.

(* Con phi continua, el limite de una orbita es un punto fijo. *)
Lemma conv_fixed x p : conv x p -> phi p = p.
Proof.
move=> Hp; apply: (@conv_unique x); last exact: Hp.
move=> e e0; have [d d0 Hd] := phi_cont p e e0.
have [T HT] := Hp d d0.
exists T.+1 => t Ht; case: t Ht => // t; rewrite ltnS => Ht.
by rewrite orbit_atS dist_sym; apply: Hd; rewrite dist_sym; exact: HT.
Qed.

(* «Con esa precedencia los seis destinos parten las orbitas»: exhaustivos... *)
Theorem definicion6_exhaustive x :
  vacio x \/ atractor_fijo x \/ ciclo x \/ complejidad_marginal x \/ caos_acotado x \/ escape x.
Proof.
case: (pselect (orbit_converges x)) => [[p Hp]|Hnc].
  case: (pselect (D p)) => HD; first by left; exists p.
  by right; left; exists p; split => //; exact: (@conv_fixed x p Hp).
right; right.
case: (pselect (evper x \/ attracted x)) => Hea; first by left; split.
right.
case: (pselect (bounded x)) => Hb; last by right; right.
case: (pselect (chaos_cond x /\ ~ structured x)) => Hc; first by right; left; split.
left; split => //.
case: (pselect (structured x)) => Hs; first by left.
by right => Hcc; apply: Hc.
Qed.

Lemma ea_bounded x : evper x \/ attracted x -> bounded x.
Proof. by case=> [/evper_bounded|/attracted_bounded]. Qed.

(* ... y excluyentes. *)
Theorem definicion6_exclusive x :
  [/\ vacio x -> [/\ ~ atractor_fijo x, ~ ciclo x, ~ complejidad_marginal x, ~ caos_acotado x & ~ escape x],
      atractor_fijo x -> [/\ ~ ciclo x, ~ complejidad_marginal x, ~ caos_acotado x & ~ escape x],
      ciclo x -> [/\ ~ complejidad_marginal x, ~ caos_acotado x & ~ escape x],
      complejidad_marginal x -> ~ caos_acotado x /\ ~ escape x &
      caos_acotado x -> ~ escape x].
Proof.
split.
- move=> [p Dp cp]; split.
  + by move=> [q [_ nDq cq]]; apply: nDq; rewrite -(@conv_unique x p q cp cq).
  + by move=> [Hn _]; apply: Hn; exists p.
  + by move=> [_ Hn _ _]; apply: Hn; exists p.
  + by move=> [_ Hn _ _]; apply: Hn; exists p.
  + by apply; exact: (@conv_bounded x p cp).
- move=> [p [_ _ cp]]; split.
  + by move=> [Hn _]; apply: Hn; exists p.
  + by move=> [_ Hn _ _]; apply: Hn; exists p.
  + by move=> [_ Hn _ _]; apply: Hn; exists p.
  + by apply; exact: (@conv_bounded x p cp).
- move=> [_ Hea]; split.
  + by move=> [_ _ Hn _].
  + by move=> [_ _ Hn _].
  + by apply; exact: ea_bounded.
- move=> [Hb _ _ Hsc]; split; last by apply.
  by move=> [_ _ _ [Hcc Hns]]; case: Hsc.
- by move=> [Hb _ _ _]; apply.
Qed.

(* Imposible por construccion, primero: en un espacio acotado no hay escape. *)
Lemma no_escape_in_bounded_space : (exists M, forall x y, dist x y <= M) -> forall x, ~ escape x.
Proof. by move=> [M HM] x; apply; exists M => t; exact: HM. Qed.
End Destinos.

(* ... y segundo: en un espacio finito (un tablero finito) toda orbita es eventualmente
   periodica (el Lema 1), asi que su destino es vacio, atractor-fijo o ciclo. *)
Section Finito.
Variable R : realType.
Variable X : finType.
Variable dist : X -> X -> R.
Hypotheses (dist_ge0 : forall x y, 0 <= dist x y) (dist_sym : forall x y, dist x y = dist y x)
  (dist_tri : forall x y z, dist x z <= dist x y + dist y z)
  (dist_eq0 : forall x y, dist x y = 0 -> x = y).
Variables (phi : X -> X) (D : X -> Prop) (Lam : X -> R) (structured : X -> Prop).
Hypothesis phi_cont : forall p e, 0 < e -> exists2 d, 0 < d & forall y, dist p y < d -> dist (phi p) (phi y) < e.

Lemma finite_evper x : evper X phi x.
Proof.
pose f := fun i : 'I_#|X|.+1 => orbit_at X phi x i.
case: (pselect (injective f)) => Hinj.
  by have := leq_card f Hinj; rewrite card_ord ltnn.
have [i [j [Eij Nij]]] : exists i j, f i = f j /\ i <> j.
  apply: contrapT => H; apply: Hinj => i j Eij.
  by apply: contrapT => Nij; apply: H; exists i, j.
wlog lt_ij : i j Eij Nij / (i < j)%N.
  move=> Hw; case: (ltngtP i j) => h; first exact: (Hw i j).
    by apply: (Hw j i (esym Eij) (fun E => Nij (esym E)) h).
  by case: Nij; apply: val_inj.
exists i, (j - i)%N; split; first by rewrite subn_gt0.
move=> t Ht; rewrite /orbit_at.
have E1 : (t + (j - i) = (t - i) + j)%N by rewrite addnBA ?(ltnW lt_ij) // addnBAC.
rewrite E1 -{2}(subnK Ht) !iterD.
by move: Eij; rewrite /f /orbit_at => ->.
Qed.

Theorem definicion6_finite_board x :
  vacio R X dist phi D x \/ atractor_fijo R X dist phi D x \/ ciclo R X dist phi x.
Proof.
case: (pselect (orbit_converges R X dist phi x)) => [[p Hp]|Hnc].
  case: (pselect (D p)) => HD; first by left; exists p.
  right; left; exists p; split => //.
  exact: (@conv_fixed R X dist dist_ge0 dist_sym dist_tri dist_eq0 phi phi_cont x p Hp).
by right; right; split => //; left; exact: finite_evper.
Qed.
End Finito.
