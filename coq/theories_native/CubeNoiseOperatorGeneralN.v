From mathcomp Require Import ssreflect ssrfun ssrbool eqtype ssrnat seq choice.
From mathcomp Require Import fintype finfun bigop order.
From mathcomp Require Import ssralg ssrnum.
From mathcomp.reals_stdlib Require Import Rstruct.
Require Import Reals Lra.
Import GRing.Theory Num.Theory.
Local Open Scope ring_scope.

Definition signo (b : bool) : R := if b then 1 else - 1.
Lemma signo_true : signo true = 1. Proof. by rewrite /signo. Qed.
Lemma signo_false : signo false = - 1. Proof. by rewrite /signo. Qed.

Definition mytanh (x : R) : R := (exp x - exp (- x)) / (exp x + exp (- x)).

(* exp convierte la suma finita en producto (mismas identidades exp_plus/exp_0). *)
Lemma exp_big_sum (m : nat) (a : 'I_m -> R) :
  exp (\sum_(i : 'I_m) a i) = \prod_(i : 'I_m) exp (a i).
Proof.
apply: (big_morph (fun x : R => exp x) (fun x y => exp_plus x y) (exp_0 : exp 0 = 1)).
Qed.

(* Fubini del cubo: el peso producto sobre coordenadas es la sumatoria sobre
   todas las asignaciones bool. Es exactamente bigA_distr_bigA + simetria. *)
Lemma fubini_cubo (m : nat) (F : 'I_m -> bool -> R) :
  \sum_(f : {ffun 'I_m -> bool}) \prod_(i : 'I_m) F i (f i)
  = \prod_(i : 'I_m) \sum_(b : bool) F i b.
Proof.
symmetry.
exact: (bigA_distr_bigA F).
Qed.

(* Marginales por coordenada: la sumatoria sobre b del exponente (fuera de S)
   y del exponente por signo de b (dentro de S). *)

Lemma sum_exp_sgn (t : R) :
  \sum_(b : bool) exp (t * signo b) = exp t + exp (- t).
Proof.
rewrite big_bool /=.
rewrite Ropp_mult_distr_r_reverse Rmult_1_r.
reflexivity.
Qed.

Lemma sum_exp_sgn_sgn (t : R) :
  \sum_(b : bool) (exp (t * signo b) * signo b) = exp t - exp (- t).
Proof.
rewrite big_bool /=.
rewrite Ropp_mult_distr_r_reverse Rmult_1_r.
rewrite mulrN mulr1 mulr1.
reflexivity.
Qed.
Lemma denom_nz (t : R) : exp t + exp (- t) <> 0.
Proof.
pose proof (exp_pos t) as H1. pose proof (exp_pos (-t)) as H2.
change (not (Rplus (exp t) (exp (Ropp t)) = R0)). lra. Qed.
Lemma atomo_par (a t : R) (Ha : a = 1 \/ a = -1) :
  exp (t * a) + exp (- (t * a)) = exp t + exp (- t).
Proof.
destruct Ha as [Ha | Ha].
- rewrite Ha. rewrite Rmult_1_r. reflexivity.
- rewrite Ha. rewrite Ropp_mult_distr_r_reverse.
  rewrite Rmult_1_r. rewrite Ropp_involutive.
  change (Rplus (exp (Ropp t)) (exp t) = Rplus (exp t) (exp (Ropp t))).
  apply Rplus_comm.
Qed.
Lemma atomo_impar (a t : R) (Ha : a = 1 \/ a = -1) :
  exp (t * a) - exp (- (t * a)) = a * (exp t - exp (- t)).
Proof.
destruct Ha as [Ha | Ha].
- rewrite Ha. rewrite Rmult_1_r.
  change (Rminus (exp t) (exp (Ropp t)) = Rmult R1 (Rminus (exp t) (exp (Ropp t)))).
  rewrite Rmult_1_l. reflexivity.
- rewrite Ha. rewrite Ropp_mult_distr_r_reverse.
  rewrite Rmult_1_r. rewrite Ropp_involutive.
  change (Rminus (exp (Ropp t)) (exp t) = Rmult (Ropp R1) (Rminus (exp t) (exp (Ropp t)))).
  rewrite Ropp_mult_distr_l_reverse. rewrite Rmult_1_l. rewrite Ropp_minus_distr. reflexivity.
Qed.
Lemma atomo_factor (t a : R) (Ha : a = 1 \/ a = -1) (c : bool) :
  (if c then exp (t * a) - exp (- (t * a)) else exp (t * a) + exp (- (t * a)))
  = (exp t + exp (- t)) * (if c then a * mytanh t else 1).
Proof.
destruct c.
- rewrite /=.
  rewrite (atomo_impar a t Ha).
  unfold mytanh.
  change (Rmult a (Rminus (exp t) (exp (Ropp t))) =
          Rmult (Rplus (exp t) (exp (Ropp t)))
                (Rmult a (Rmult (Rminus (exp t) (exp (Ropp t))) (Rinv (Rplus (exp t) (exp (Ropp t))))))).
  field.
  apply Rgt_not_eq. pose proof (exp_pos t). pose proof (exp_pos (-t)). lra.
- rewrite /=.
  change (exp (t * a) + exp (- (t * a)) = Rmult (Rplus (exp t) (exp (Ropp t))) R1).
  rewrite Rmult_1_r.
  exact: (atomo_par a t Ha).
Qed.
Lemma marginal (t a : R) (c : bool) :
  \sum_(b : bool) (exp (t * a * signo b) * (if c then signo b else 1))
  = if c then exp (t * a) - exp (- (t * a)) else exp (t * a) + exp (- (t * a)).
Proof.
destruct c.
- rewrite /= sum_exp_sgn_sgn. reflexivity.
- rewrite /=.
  transitivity (\sum_(b : bool) exp (t * a * signo b)).
  + apply: eq_bigr => b _. change (Rmult (exp (t * a * signo b)) R1 = exp (t * a * signo b)). rewrite Rmult_1_r. reflexivity.
  + rewrite sum_exp_sgn. reflexivity.
Qed.
Lemma big_mkcond_S (m : nat) (S : 'I_m -> bool) (B : 'I_m -> R) :
  \prod_(i | S i) B i = \prod_(i : 'I_m) (if S i then B i else 1).
Proof. by rewrite big_mkcond. Qed.
Lemma big_mul_cond (m : nat) (S : 'I_m -> bool) (A B : 'I_m -> R) :
  (\prod_(i : 'I_m) A i) * (\prod_(i | S i) B i)
  = \prod_(i : 'I_m) (A i * (if S i then B i else 1)).
Proof. rewrite big_mkcond_S. by rewrite big_split. Qed.
Lemma eq_bigr_cube (n : nat) (a : 'I_n -> R) (S : 'I_n -> bool) (t : R) :
  \sum_(f : {ffun 'I_n -> bool})
     (\prod_(i : 'I_n) exp (t * a i * signo (f i))) * (\prod_(i | S i) signo (f i))
  = \prod_(i : 'I_n)
      (if S i then exp (t * a i) - exp (- (t * a i)) else exp (t * a i) + exp (- (t * a i))).
Proof.
  under eq_bigr => f _ do rewrite big_mul_cond.
  rewrite (fubini_cubo n (fun i b => exp (t * a i * signo b) * (if S i then signo b else 1))).
  apply: eq_bigr => i _.
  by rewrite marginal.
Qed.

(* denominator factorizes to D^n *)
Lemma denom_factor (n : nat) (a : 'I_n -> R) (Ha : forall i, a i = 1 \/ a i = -1) (t : R) :
  \prod_(i : 'I_n) (exp (t * a i) + exp (- (t * a i))) = (exp t + exp (- t)) ^+ n.
Proof.
  transitivity (\prod_(i : 'I_n) (exp t + exp (- t))).
  - apply: eq_bigr => i _. by rewrite (atomo_par (a i) t (Ha i)).
  - by rewrite (prodr_const predT (exp t + exp (- t))) card_ord.
Qed.
Theorem proposicion21i_general (n : nat) (a : 'I_n -> R)
    (Ha : forall i, a i = 1 \/ a i = -1)
    (S : 'I_n -> bool) (t : R) :
  (\sum_(f : {ffun 'I_n -> bool})
      (\prod_(i : 'I_n) exp (t * a i * signo (f i))) * (\prod_(i | S i) signo (f i)))
  / (\prod_(i : 'I_n) (exp (t * a i) + exp (- (t * a i))))
  = (\prod_(i | S i) a i) * mytanh t ^+ (\sum_(i | S i) 1).
Proof.
rewrite eq_bigr_cube.
rewrite (denom_factor n a Ha t).
have Hnum : \prod_(i : 'I_n)
      (if S i then exp (t * a i) - exp (- (t * a i)) else exp (t * a i) + exp (- (t * a i)))
    = \prod_(i : 'I_n) ((exp t + exp (- t)) * (if S i then a i * mytanh t else 1)).
  by apply: eq_bigr => i _; rewrite (atomo_factor t (a i) (Ha i) (S i)).
rewrite Hnum.
rewrite big_split.
rewrite (prodr_const predT (exp t + exp (- t))) card_ord.
rewrite [X in X / _ = _]mulrC.
rewrite -mulrA.
have Hd0 : exp t + exp (- t) != 0 by apply/eqP; exact: denom_nz.
have Hd : (exp t + exp (- t)) ^+ n != 0 by apply: expf_neq0; exact: Hd0.
rewrite (mulfV Hd).
rewrite mulr1.
rewrite -big_mkcond_S.
rewrite big_split.
rewrite (prodr_const (fun i => S i) (mytanh t)).
rewrite -sum1_card.
reflexivity.
Qed.
