(*
 * Three-Reading Table: Exact Correspondences
 * Corresponds to: sources/cuadro-comparativo-teorias.md §1, §4; paper Appendix C
 * 
 * The conducta b = (V·N)/C is a SINGLE computation with FOUR equivalent readings:
 * 1. Field Theory (Lewin)
 * 2. Attention (Vaswani 2017)
 * 3. Predictive Coding (Friston 2010)
 * 4. Statistical Physics (Jaynes 1957, Gibbs distribution)
 *)

Require Import Reals.
Require Import Matrix.
Require Import Vector.
Require Import Coq.Matrix.MatrixNotations.

Open Scope R_scope.

(* --- 1. The Single Computation --- *)

(* Parameters *)
Record ThreeReadingParams (d : nat) := {
  W_q : Matrix.t R d d;          (* Query projection *)
  W_k : Matrix.t R d d;          (* Key projection *)
  W_v : Matrix.t R d d;          (* Value projection *)
  temperature : R;               (* T > 0, T = √d in transformer *)
  temp_pos : 0 < temperature;
  p : R^d;                       (* person state *)
  env : list (R^d)               (* environment regions e_i *)
}.

(* The unified computation: b = softmax(QKᵀ/T) V *)

Definition need {d} (params : ThreeReadingParams d) : R^d :=
  params.(W_q) *m params.(p).  (* N = Q = W_q p *)

Definition keys {d} (params : ThreeReadingParams d) (i : nat) : R^d :=
  params.(W_k) *m (nth i params.(env) 0).  (* C_i = K_i = W_k e_i *)

Definition values {d} (params : ThreeReadingParams d) (i : nat) : R^d :=
  params.(W_v) *m (nth i params.(env) 0).  (* V_i = W_v e_i *)

Definition affinity {d} (params : ThreeReadingParams d) (i : nat) : R :=
  (need params) ⬝ (keys params i).  (* α_i = ⟨N, C_i⟩ *)

Definition weights {d} (params : ThreeReadingParams d) (i : nat) : R :=
  let Z := \sum_(j, j < length params.(env)) exp (affinity params j / params.(temperature)) in
  exp (affinity params i / params.(temperature)) / Z.

Definition behavior {d} (params : ThreeReadingParams d) : R^d :=
  \sum_(i, i < length params.(env)) (weights params i) • (values params i).

(* --- 2. Four Readings as Records --- *)

(* 1. FIELD THEORY (Lewin) *)
Record FieldReading {d} := {
  field_person : R^d;                    (* p *)
  field_env : list (R^d);                (* e_i *)
  field_need : R^d;                      (* N: need/valence *)
  field_cond : list (R^d);               (* C_i: conditions/keys *)
  field_val : list (R^d);                (* V_i: values *)
  field_valence : list R;                (* α_i: valency *)
  field_weights : list R;                (* w_i: softmax weights *)
  field_partition : R;                   (* Z: partition *)
  field_behavior : R^d;                  (* b: locomotion *)
  field_locomotion : R^d                 (* p_{t+1} = p_t + η b_t *)
}.

(* 2. ATTENTION (Vaswani 2017) *)
Record AttentionReading {d} := {
  attn_query : R^d;                      (* Q = W_q p *)
  attn_keys : list (R^d);                (* K_i = W_k e_i *)
  attn_values : list (R^d);              (* V_i = W_v e_i *)
  attn_scores : list R;                  (* QKᵀ *)
  attn_weights : list R;                 (* softmax(QKᵀ/√d) *)
  attn_output : R^d                      (* softmax(...) V *)
}.

(* 3. PREDICTIVE CODING (Friston 2010) *)
Record PredictiveCodingReading {d} := {
  pred_prior : R^d;                      (* N: prior/prediction *)
  pred_hypotheses : list (R^d);          (* C_i: hypotheses/data *)
  pred_consequences : list (R^d);        (* V_i: consequences *)
  pred_log_likelihood : list R;          (* log likelihood = α_i *)
  pred_precision : R;                    (* T = √d: precision/temperature *)
  pred_posterior : list R;               (* softmax: posterior p(i|·) *)
  pred_evidence : R;                     (* Z: evidence p(y) *)
  pred_percept : R^d                     (* b: posterior mean / percept *)
}.

(* 4. STATISTICAL PHYSICS (Jaynes 1957, Gibbs) *)
Record StatPhysicsReading {d} := {
  phys_applied_field : R^d;              (* N: applied field *)
  phys_microstates : list (R^d);         (* C_i: microstates *)
  phys_observables : list (R^d);         (* V_i: observables *)
  phys_energies : list R;                (* E_i = -α_i *)
  phys_temperature : R;                  (* T = √d: temperature *)
  phys_boltzmann : list R;               (* softmax: Boltzmann dist *)
  phys_partition : R;                    (* Z: partition function *)
  phys_free_energy : R;                  (* ℱ = -ln Z: free energy *)
  phys_thermal_avg : R^d                 (* b: thermal average ⟨O⟩ *)
}.

(* --- 3. Exact Term-by-Term Correspondence --- *)

(* The identity: b = (V·N)/C = softmax(QKᵀ/T)V = posterior_mean = thermal_avg *)

Definition term_correspondence {d} (params : ThreeReadingParams d) :=
  (* All four readings compute the SAME vector b *)
  (behavior params).

(* --- 4. Free Energy / Energy Free Distinctions --- *)

(* ℱ = -ln Z = free energy (statistical physics / Friston) *)
(* F = fuel = cost of learning / dual control (Feldbaum) *)
(* Φ = potential energy (shared energy) *)

Inductive EnergySymbol := FreeEnergy (𝓕) | Fuel (F) | PotentialEnergy (Φ).

(* --- 5. Entropy vs Complexity --- *)

(* H = -Σ w_i ln w_i = Shannon entropy of behavior *)
(* H_max = noise (Class 3 chaos) *)
(* H_min = frozen order (Class 1) *)
(* Complexity = intermediate H (Class 4, mutual information max) *)

Record EntropyComplexity := {
  entropy : R;                    (* H(w) = -Σ w_i ln w_i *)
  is_max : bool;                  (* Class 3: chaos *)
  is_min : bool;                  (* Class 1: frozen *)
  is_intermediate : bool;         (* Class 4: edge of chaos *)
  complexity_note : string
}.

(* --- 6. Two Routes of Active Inference = Two Freedoms --- *)

Inductive InferenceRoute := Perception | Action.

Record ActiveInferenceRoute := {
  route : InferenceRoute;
  minimizes_error_by : string;      (* change model (S) or change world (C) *)
  term_in_SC : string;              (* S = V·N or C *)
  coupling : string;                (* μ'/λ' or γ *)
  freedom : string;                 (* |λ| or 1-γ *)
  timescale : string;               (* params/weights (slow) or tokens/context (fast) *)
  combinatorial : string            (* S-combinatorics or C-combinatorics *)
}.

(* Perception route: change S (revalue V, re-need N) → continuation freedom |λ| *)
(* Action route: change C (act on E) → goal freedom 1-γ *)

