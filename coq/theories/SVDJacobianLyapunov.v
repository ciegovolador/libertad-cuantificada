(*
 * SVD / Jacobian / Lyapunov -- The Three-Scale Ladder
 * Corresponds to: sources/svd-jacobiano-lyapunov.md; paper Apendice B.
 *
 * This file is descriptive vocabulary, not theorems: it records the
 * three-scale correspondence (gamma=1 scalar / |lambda|=1 operator /
 * Lambda=0 nonlinear flow) that Apendice B discusses. Proposicion 4
 * itself (the general n x n linearized continuation criterion) is
 * NOT formalized anywhere in this Coq development -- see
 * Continuation.v's header, which states this explicitly and gives the
 * reason (no linear-algebra/operator-norm library in this toolchain).
 * `rrp_forward_real` in SlowRuleGameLQ.v is unrelated: it is the 2x2
 * Routh-Hurwitz root-sign lemma feeding Proposicion 8/13, not
 * Proposicion 4. What is NOT provable here, and why:
 *   - "Lambda = ln|lambda| at a hyperbolic fixed point" needs Oseledets'
 *     multiplicative ergodic theorem (1968), a measure-theoretic result
 *     about products of Jacobians along a.e. trajectory; this is cited
 *     as an imported fact in the paper (Apendice B) and not re-derived
 *     there either.
 *   - The two counterexamples at the edge (x -> x -/+ x^3) are stated
 *     descriptively only, here and in the paper's Proposicion 4 remark
 *     (paper.md, criterio general linealizado): neither is formalized
 *     in this Coq development.
 *   - The general SVD of an n x n Jacobian needs a linear-algebra
 *     library (singular values, orthogonal factors) beyond Coq.Reals;
 *     not available in the jsCoq/WASM toolchain this project checks
 *     against (coq/README.md).
 * A prior version of this file declared Matrix/SVD/Lyapunov records
 * with `True` standing in for every field (svd_eq, oseledets_holds,
 * hyperbolic_case, ...) and a `Theorem three_ones_same_boundary : True`
 * -- that is not a formalization, it is a list of field names. Removed.
 *)

Require Import Reals.
Open Scope R_scope.

(* --- Las tres escalas (Apendice B) --- *)

Inductive Scale := ScalarScale | OperatorScale | NonlinearScale.

Record ScaleThreshold := {
  scale : Scale;
  quantity_name : Scale -> R  (* gamma, |lambda|, o Lambda, segun la escala *)
}.

(* El umbral critico en cada escala es "uno" (para gamma, |lambda|) o
   "cero" (para Lambda) -- la misma frontera critica a tres escalas
   distintas (contraer vs expandir). Ver Apendice B del paper. *)

(* --- Donde Lambda = ln|lambda| vale, y donde no (Apendice B) --- *)

Inductive HyperbolicStatus :=
| Hyperbolic     (* |lambda| <> 1: Lambda = ln|lambda|, linealizacion concluyente *)
| EdgeInconclusive (* |lambda| = 1: deciden los terminos no lineales *).

(* Los dos contraejemplos del filo (mismo lambda=1, destinos opuestos):
   x_{t+1} = x_t - x_t^3   -->  estable, Lambda = 0 (convergencia polinomica)
   x_{t+1} = x_t + x_t^3   -->  inestable
   Ambos tienen el mismo lambda=1 en la linealizacion: por eso el caso
   |lambda|=1 se marca EdgeInconclusive, no Hyperbolic. *)

(* --- Alineacion con las clases de Wolfram (heuristica, no equivalencia) --- *)

Inductive WolframClassLambda := Class1 | Class2 | Class3 | Class4.

Inductive LambdaSignSVD := LambdaNegInf | LambdaNonPos | LambdaPos | LambdaNearZero.

Definition wolfram_lambda_alignment (c : WolframClassLambda) : LambdaSignSVD :=
  match c with
  | Class1 => LambdaNegInf     (* se apaga *)
  | Class2 => LambdaNonPos     (* fijo o periodico *)
  | Class3 => LambdaPos        (* caos acotado *)
  | Class4 => LambdaNearZero   (* borde del caos *)
  end.

(* Aviso (paper Apendice B, Apendice I.3): esta alineacion es heuristica, no una
   equivalencia -- los osciladores neutros de Clase 2 tambien tienen
   |lambda|=1, igual que el borde de Clase 4; Lambda por si solo no
   distingue "periodico" de "borde". *)
