import CSLIB.FMT.UnguardedFO.RankBoundedEF
import CSLIB.FMT.UnguardedFO.CyclePartitionNeighborhood

namespace CSLIB.FMT.UnguardedFO.FO3Bridge

inductive NamedFormula where
  | equal : Fin 3 → Fin 3 → NamedFormula
  | adjacent : Fin 3 → Fin 3 → NamedFormula
  | conj : NamedFormula → NamedFormula → NamedFormula
  | disj : NamedFormula → NamedFormula → NamedFormula
  | ex : Fin 3 → NamedFormula → NamedFormula
  | all : Fin 3 → NamedFormula → NamedFormula

abbrev graphLanguage : RelLanguage := ⟨Unit, fun _ => 2⟩

def rebind {n : Nat} (η : Fin 3 → Fin n) (i : Fin 3) :
    Fin 3 → Fin (n+1) :=
  fun j => if j = i then 0 else (η j).succ

def assign {V : Type} (ρ : Fin 3 → V) (i : Fin 3) (x : V) :
    Fin 3 → V := fun j => if j = i then x else ρ j

theorem rebind_assignment {V : Type} {n : Nat}
    (ρ : Fin n → V) (η : Fin 3 → Fin n) (i : Fin 3) (x : V) :
    (fun j => extendAssignment ρ x (rebind η i j)) =
      assign (fun j => ρ (η j)) i x := by
  funext j
  by_cases h : j = i
  · simp only [rebind, assign, if_pos h]
    change extendAssignment ρ x ⟨0, Nat.zero_lt_succ n⟩ = x
    rfl
  · simp [rebind, assign, h, extendAssignment, Fin.succ]

def translate : {n : Nat} → (Fin 3 → Fin n) → NamedFormula → Formula graphLanguage n
  | _, η, .equal i j => .eq (η i) (η j)
  | _, η, .adjacent i j => .rel () (fun k => if k = 0 then η i else η j)
  | _, η, .conj f g => .conj (translate η f) (translate η g)
  | _, η, .disj f g => .disj (translate η f) (translate η g)
  | _, η, .ex i f => .ex (translate (rebind η i) f)
  | _, η, .all i f => .neg (.ex (.neg (translate (rebind η i) f)))

def namedRank : NamedFormula → Nat
  | .equal _ _ | .adjacent _ _ => 0
  | .conj f g | .disj f g => max (namedRank f) (namedRank g)
  | .ex _ f | .all _ f => namedRank f + 1

theorem translate_rank {n : Nat} (η : Fin 3 → Fin n) (f : NamedFormula) :
    quantifierRank (translate η f) = namedRank f := by
  induction f generalizing n with
  | equal i j => rfl
  | adjacent i j => rfl
  | conj f g ihf ihg => simp [translate, quantifierRank, namedRank, ihf, ihg]
  | disj f g ihf ihg => simp [translate, quantifierRank, namedRank, ihf, ihg]
  | ex i f ih => simp [translate, quantifierRank, namedRank, ih]
  | all i f ih => simp [translate, quantifierRank, namedRank, ih]

#print axioms rebind_assignment
#print axioms translate_rank

def graphModel {V : Type} (E : V → V → Prop) : RelStructure graphLanguage :=
  ⟨V, fun _ args => E (args 0) (args 1)⟩

def namedHolds {V : Type} (E : V → V → Prop) (ρ : Fin 3 → V) :
    NamedFormula → Prop
  | .equal i j => ρ i = ρ j
  | .adjacent i j => E (ρ i) (ρ j)
  | .conj f g => namedHolds E ρ f ∧ namedHolds E ρ g
  | .disj f g => namedHolds E ρ f ∨ namedHolds E ρ g
  | .ex i f => ∃ x, namedHolds E (assign ρ i x) f
  | .all i f => ∀ x, namedHolds E (assign ρ i x) f

theorem translate_semantics {V : Type} (E : V → V → Prop)
    {n : Nat} (η : Fin 3 → Fin n) (ρ : Fin n → V) (f : NamedFormula) :
    Holds (graphModel E) ρ (translate η f) ↔
      namedHolds E (fun j => ρ (η j)) f := by
  classical
  induction f generalizing n with
  | equal i j => rfl
  | adjacent i j => rfl
  | conj f g ihf ihg =>
    exact and_congr (ihf η ρ) (ihg η ρ)
  | disj f g ihf ihg =>
    exact or_congr (ihf η ρ) (ihg η ρ)
  | ex i f ih =>
    change (∃ x : V, Holds (graphModel E) (extendAssignment ρ x)
      (translate (rebind η i) f)) ↔
      ∃ x : V, namedHolds E (assign (fun j => ρ (η j)) i x) f
    have step (x : V) := ih (rebind η i) (extendAssignment ρ x)
    constructor
    · rintro ⟨x, hx⟩
      exact ⟨x, by simpa only [rebind_assignment] using (step x).mp hx⟩
    · rintro ⟨x, hx⟩
      exact ⟨x, (step x).mpr (by simpa only [rebind_assignment] using hx)⟩
  | all i f ih =>
    change (¬ ∃ x : V, ¬ Holds (graphModel E) (extendAssignment ρ x)
      (translate (rebind η i) f)) ↔
      ∀ x : V, namedHolds E (assign (fun j => ρ (η j)) i x) f
    have step (x : V) := ih (rebind η i) (extendAssignment ρ x)
    constructor
    · intro h x
      apply Classical.byContradiction
      intro hn
      apply h
      refine ⟨x, ?_⟩
      intro hx
      apply hn
      simpa only [rebind_assignment] using (step x).mp hx
    · rintro h ⟨x, hx⟩
      apply hx
      apply (step x).mpr
      simpa only [rebind_assignment] using h x

#print axioms translate_semantics

def distanceFormula : Nat → Fin 3 → Fin 3 → Fin 3 → NamedFormula
  | 0, a, b, _ => .disj (.equal a b) (.adjacent a b)
  | k+1, a, b, c =>
    .ex c (.conj (distanceFormula k a c b) (distanceFormula k c b a))

def Reach {V : Type} (E : V → V → Prop) : Nat → V → V → Prop
  | 0, x, y => x = y ∨ E x y
  | k+1, x, y => ∃ z, Reach E k x z ∧ Reach E k z y

theorem distance_rank (k : Nat) (a b c : Fin 3) :
    namedRank (distanceFormula k a b c) = k := by
  induction k generalizing a b c with
  | zero => rfl
  | succ k ih => simp [distanceFormula, namedRank, ih]

theorem distance_semantics {V : Type} (E : V → V → Prop)
    (k : Nat) (a b c : Fin 3) (hab : a ≠ b) (hac : a ≠ c)
    (hbc : b ≠ c) (ρ : Fin 3 → V) :
    namedHolds E ρ (distanceFormula k a b c) ↔ Reach E k (ρ a) (ρ b) := by
  induction k generalizing a b c ρ with
  | zero => rfl
  | succ k ih =>
    simp only [distanceFormula, namedHolds, Reach]
    constructor
    · rintro ⟨z, hl, hr⟩
      have l := (ih a c b hac hab hbc.symm (assign ρ c z)).mp hl
      have r := (ih c b a hbc.symm hac.symm hab.symm (assign ρ c z)).mp hr
      exact ⟨z, by simpa [assign, hac] using l, by simpa [assign, hbc] using r⟩
    · rintro ⟨z, hl, hr⟩
      refine ⟨z, ?_, ?_⟩
      · apply (ih a c b hac hab hbc.symm (assign ρ c z)).mpr
        simpa [assign, hac] using hl
      · apply (ih c b a hbc.symm hac.symm hab.symm (assign ρ c z)).mpr
        simpa [assign, hbc] using hr

-- Port of the distance recursion from fo4-constraint-isolation,
-- revision 72015d9afef0298fbd9e2985e1d98ca49b19b5fa.
#print axioms distance_rank
#print axioms distance_semantics

-- Under the two outer binders, variable 0 is index 1 and variable 1
-- is index 0. Variable 2 is overwritten before its first use.
def closedEnv (j : Fin 3) : Fin 2 := if j = 0 then 1 else 0

def connectedSentence (k : Nat) : Sentence graphLanguage :=
  .neg (.ex (.neg (.neg (.ex (.neg
    (translate closedEnv (distanceFormula k 0 1 2)))))))

theorem connectedSentence_rank (k : Nat) :
    quantifierRank (connectedSentence k) = k + 2 := by
  simp [connectedSentence, quantifierRank, translate_rank, distance_rank, Nat.add_assoc]

theorem connectedSentence_semantics {V : Type} (E : V → V → Prop) (k : Nat) :
    Satisfies (graphModel E) (connectedSentence k) ↔
      ∀ x y : V, Reach E k x y := by
  classical
  have step (x y : V) :
      Holds (graphModel E) (extendAssignment (extendAssignment emptyAssignment x) y)
        (translate closedEnv (distanceFormula k 0 1 2)) ↔ Reach E k x y := by
    rw [translate_semantics]
    have h := distance_semantics E k 0 1 2 (by decide) (by decide) (by decide)
      (fun j => extendAssignment (extendAssignment emptyAssignment x) y (closedEnv j))
    change namedHolds E
      (fun j => extendAssignment (extendAssignment emptyAssignment x) y (closedEnv j))
      (distanceFormula k 0 1 2) ↔ Reach E k x y
    exact h
  change (¬ ∃ x : V, ¬ (¬ ∃ y : V, ¬ Holds (graphModel E)
    (extendAssignment (extendAssignment emptyAssignment x) y)
    (translate closedEnv (distanceFormula k 0 1 2)))) ↔ _
  constructor
  · intro h x y
    apply Classical.byContradiction
    intro hn
    exact h ⟨x, fun hy => hy ⟨y, fun hp => hn ((step x y).mp hp)⟩⟩
  · rintro h ⟨x, hx⟩
    apply hx
    rintro ⟨y, hy⟩
    exact hy ((step x y).mpr (h x y))

#print axioms connectedSentence_rank
#print axioms connectedSentence_semantics

def cycle8 (i j : Fin 8) : Prop :=
  (i.val + 1) % 8 = j.val ∨ (j.val + 1) % 8 = i.val

def twoCycle4 (i j : Fin 8) : Prop :=
  i.val / 4 = j.val / 4 ∧
    ((i.val + 1) % 4 = j.val % 4 ∨ (j.val + 1) % 4 = i.val % 4)

instance (i j : Fin 8) : Decidable (cycle8 i j) := by
  unfold cycle8
  infer_instance

instance (i j : Fin 8) : Decidable (twoCycle4 i j) := by
  unfold twoCycle4
  infer_instance

instance {m : Nat} (E : Fin m → Fin m → Prop) [∀ i j, Decidable (E i j)]
    (k : Nat) (x y : Fin m) : Decidable (Reach E k x y) := by
  induction k generalizing x y with
  | zero => change Decidable (x = y ∨ E x y); infer_instance
  | succ k ih =>
    letI (a b : Fin m) : Decidable (Reach E k a b) := ih a b
    change Decidable (∃ z, Reach E k x z ∧ Reach E k z y)
    infer_instance

set_option maxRecDepth 8192 in
set_option maxHeartbeats 8000000 in
theorem cycle8_reach_two : ∀ x y : Fin 8, Reach cycle8 2 x y := by decide

set_option maxRecDepth 8192 in
set_option maxHeartbeats 8000000 in
theorem twoCycle4_cross_not_reached : ¬ Reach twoCycle4 2 0 4 := by decide

theorem concrete_rank_four_separation :
    quantifierRank (connectedSentence 2) = 4 ∧
    Satisfies (graphModel cycle8) (connectedSentence 2) ∧
    ¬ Satisfies (graphModel twoCycle4) (connectedSentence 2) := by
  refine ⟨connectedSentence_rank 2, (connectedSentence_semantics cycle8 2).mpr
    cycle8_reach_two, ?_⟩
  intro h
  exact twoCycle4_cross_not_reached ((connectedSentence_semantics twoCycle4 2).mp h 0 4)

#print axioms cycle8_reach_two
#print axioms twoCycle4_cross_not_reached
#print axioms concrete_rank_four_separation

theorem cycle_partition_observation_equal :
    rootedNeighborhoodObservation (cyclePartitionSimpleGraph [8]) 1 =
      rootedNeighborhoodObservation (cyclePartitionSimpleGraph [4, 4]) 1 := by
  rw [cyclePartition_neighborhoodObservation_eq_replicate
    (sizes := [8]) 1 (by decide) (by decide),
    cyclePartition_neighborhoodObservation_eq_replicate
    (sizes := [4, 4]) 1 (by decide) (by decide)]
  have h : Fintype.card (CyclePartitionVertex [8]) =
      Fintype.card (CyclePartitionVertex [4, 4]) := by
    rw [cyclePartition_vertices_card, cyclePartition_vertices_card]
    decide
  rw [h]

#print axioms cycle_partition_observation_equal

-- Explicit coordinates on the dependent cycle-partition carriers.
def encodeEight (v : CyclePartitionVertex [8]) : Fin 8 :=
  ⟨v.2.val, by
    have hs : ∀ i : Fin ([8] : List Nat).length, ([8] : List Nat).get i = 8 := by decide
    exact Nat.lt_of_lt_of_le v.2.isLt (Nat.le_of_eq (hs v.1))⟩

def encodeFourFour (v : CyclePartitionVertex [4, 4]) : Fin 8 :=
  ⟨4 * v.1.val + v.2.val, by
    have hi := v.1.isLt
    have hj := v.2.isLt
    have hs : ∀ i : Fin ([4, 4] : List Nat).length, ([4, 4] : List Nat).get i = 4 := by decide
    have hj' : v.2.val < 4 := Nat.lt_of_lt_of_le hj (Nat.le_of_eq (hs v.1))
    change v.1.val < 2 at hi
    omega⟩

theorem encodeEight_adj (u v : CyclePartitionVertex [8]) :
    (cyclePartitionSimpleGraph [8]).Adj u v ↔ cycle8 (encodeEight u) (encodeEight v) := by
  change (u ≠ v ∧ (cyclePartitionSuccessorRel [8] u v ∨ cyclePartitionSuccessorRel [8] v u)) ↔ _
  obtain ⟨i, x⟩ := u
  obtain ⟨j, y⟩ := v
  fin_cases i
  fin_cases j
  fin_cases x <;> fin_cases y <;> unfold cyclePartitionSuccessorRel cycle8 <;> decide

theorem encodeFourFour_adj (u v : CyclePartitionVertex [4, 4]) :
    (cyclePartitionSimpleGraph [4, 4]).Adj u v ↔ twoCycle4 (encodeFourFour u) (encodeFourFour v) := by
  change (u ≠ v ∧ (cyclePartitionSuccessorRel [4, 4] u v ∨ cyclePartitionSuccessorRel [4, 4] v u)) ↔ _
  obtain ⟨i, x⟩ := u
  obtain ⟨j, y⟩ := v
  fin_cases i <;> fin_cases j <;> fin_cases x <;> fin_cases y <;> unfold cyclePartitionSuccessorRel twoCycle4 <;> decide

#print axioms encodeEight_adj
#print axioms encodeFourFour_adj

theorem encodeEight_injective : Function.Injective encodeEight := by
  intro u v h
  obtain ⟨i, x⟩ := u
  obtain ⟨j, y⟩ := v
  fin_cases i
  fin_cases j
  fin_cases x <;> fin_cases y <;> first | rfl | exact False.elim (by revert h; decide)

theorem encodeEight_surjective : Function.Surjective encodeEight := by
  intro x
  exact ⟨⟨0, x⟩, rfl⟩

#print axioms encodeEight_injective
#print axioms encodeEight_surjective

theorem encodeFourFour_injective : Function.Injective encodeFourFour := by
  intro u v h
  obtain ⟨i, x⟩ := u
  obtain ⟨j, y⟩ := v
  fin_cases i <;> fin_cases j <;> fin_cases x <;> fin_cases y <;>
    first | rfl | exact False.elim (by revert h; decide)

theorem encodeFourFour_surjective : Function.Surjective encodeFourFour := by
  intro x
  fin_cases x
  · exact ⟨⟨⟨0, by decide⟩, ⟨0, by decide⟩⟩, rfl⟩
  · exact ⟨⟨⟨0, by decide⟩, ⟨1, by decide⟩⟩, rfl⟩
  · exact ⟨⟨⟨0, by decide⟩, ⟨2, by decide⟩⟩, rfl⟩
  · exact ⟨⟨⟨0, by decide⟩, ⟨3, by decide⟩⟩, rfl⟩
  · exact ⟨⟨⟨1, by decide⟩, ⟨0, by decide⟩⟩, rfl⟩
  · exact ⟨⟨⟨1, by decide⟩, ⟨1, by decide⟩⟩, rfl⟩
  · exact ⟨⟨⟨1, by decide⟩, ⟨2, by decide⟩⟩, rfl⟩
  · exact ⟨⟨⟨1, by decide⟩, ⟨3, by decide⟩⟩, rfl⟩

#print axioms encodeFourFour_injective
#print axioms encodeFourFour_surjective

theorem reach_transport {V W : Type} (E : V → V → Prop)
    (F : W → W → Prop) (e : V → W)
    (hi : Function.Injective e) (hs : Function.Surjective e)
    (ha : ∀ x y, E x y ↔ F (e x) (e y))
    (k : Nat) (x y : V) :
    Reach E k x y ↔ Reach F k (e x) (e y) := by
  induction k generalizing x y with
  | zero =>
    change (x = y ∨ E x y) ↔ (e x = e y ∨ F (e x) (e y))
    exact or_congr ⟨congrArg e, fun h => hi h⟩ (ha x y)
  | succ k ih =>
    change (∃ z, Reach E k x z ∧ Reach E k z y) ↔
      (∃ z, Reach F k (e x) z ∧ Reach F k z (e y))
    constructor
    · rintro ⟨z, hx, hy⟩
      exact ⟨e z, (ih x z).mp hx, (ih z y).mp hy⟩
    · rintro ⟨z, hx, hy⟩
      obtain ⟨w, rfl⟩ := hs z
      exact ⟨w, (ih x w).mpr hx, (ih w y).mpr hy⟩

#print axioms reach_transport

theorem radius_one_rank_four_counterexample :
    rootedNeighborhoodObservation (cyclePartitionSimpleGraph [8]) 1 =
      rootedNeighborhoodObservation (cyclePartitionSimpleGraph [4, 4]) 1 ∧
    quantifierRank (connectedSentence 2) = 4 ∧
    Satisfies (graphModel (cyclePartitionSimpleGraph [8]).Adj) (connectedSentence 2) ∧
    ¬ Satisfies (graphModel (cyclePartitionSimpleGraph [4, 4]).Adj) (connectedSentence 2) := by
  refine ⟨cycle_partition_observation_equal, connectedSentence_rank 2, ?_, ?_⟩
  · apply (connectedSentence_semantics _ 2).mpr
    intro x y
    exact (reach_transport _ cycle8 encodeEight encodeEight_injective
      encodeEight_surjective encodeEight_adj 2 x y).mpr
      (cycle8_reach_two (encodeEight x) (encodeEight y))
  · intro h
    obtain ⟨x, hx⟩ := encodeFourFour_surjective 0
    obtain ⟨y, hy⟩ := encodeFourFour_surjective 4
    have hr := (connectedSentence_semantics _ 2).mp h x y
    have ht := (reach_transport _ twoCycle4 encodeFourFour encodeFourFour_injective
      encodeFourFour_surjective encodeFourFour_adj 2 x y).mp hr
    exact twoCycle4_cross_not_reached (by simpa only [hx, hy] using ht)

#print axioms radius_one_rank_four_counterexample

end CSLIB.FMT.UnguardedFO.FO3Bridge
