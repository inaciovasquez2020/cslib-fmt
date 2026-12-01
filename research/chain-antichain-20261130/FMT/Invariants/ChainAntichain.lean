import Lean

namespace FMT.Invariants.ChainAntichain

universe u v
variable {α : Type u} {β : Type v}

def Strict (R : α → α → Prop) (x y : α) : Prop :=
  R x y ∧ ¬ R y x

def Comparable (R : α → α → Prop) (x y : α) : Prop :=
  R x y ∨ R y x

def Nonmaximal (R : α → α → Prop) (x : α) : Prop :=
  ∃ y, Strict R x y

def LowerComparable (R : α → α → Prop) : Prop :=
  ∀ x y z, Strict R x y → Comparable R x z

def IsolatedEdge (R : α → α → Prop) : Prop :=
  ∃ x y z, Strict R x y ∧ ¬ Comparable R x z ∧ ¬ Comparable R y z

def Fork (R : α → α → Prop) : Prop :=
  ∃ x y z, Strict R x y ∧ Strict R z y ∧ ¬ Comparable R x z

/-- Nonmaximal elements form a chain, lie strictly below every maximal
    element, and the maximal elements are pairwise incomparable. -/
def ChainAntichainPartition (R : α → α → Prop) : Prop :=
  (∀ x y, Nonmaximal R x → Nonmaximal R y → Comparable R x y) ∧
  (∀ x y, Nonmaximal R x → ¬ Nonmaximal R y → Strict R x y) ∧
  (∀ x y, ¬ Nonmaximal R x → ¬ Nonmaximal R y → x ≠ y →
    ¬ Comparable R x y)

theorem forbiddenPatterns_iff_lowerComparable
    (R : α → α → Prop)
    (htrans : ∀ x y z, R x y → R y z → R x z) :
    (¬ IsolatedEdge R ∧ ¬ Fork R) ↔ LowerComparable R := by
  classical
  constructor
  · intro h x y z hxy
    apply Classical.byContradiction
    intro hxz
    by_cases hzy : R z y
    · have hyz : ¬ R y z := fun hyz => hxz (Or.inl (htrans x y z hxy.1 hyz))
      exact h.2 ⟨x, y, z, hxy, ⟨hzy, hyz⟩, hxz⟩
    · have hyz : ¬ R y z := fun hyz => hxz (Or.inl (htrans x y z hxy.1 hyz))
      exact h.1 ⟨x, y, z, hxy, hxz, fun h' => h'.elim hyz hzy⟩
  · intro h
    constructor
    · intro he
      obtain ⟨x, y, z, hxy, hxz, _⟩ := he
      exact hxz (h x y z hxy)
    · intro he
      obtain ⟨x, y, z, hxy, _, hxz⟩ := he
      exact hxz (h x y z hxy)

theorem lowerComparable_iff_partition
    (R : α → α → Prop)
    (hanti : ∀ x y, R x y → R y x → x = y) :
    LowerComparable R ↔ ChainAntichainPartition R := by
  classical
  constructor
  · intro h
    refine ⟨?_, ?_, ?_⟩
    · intro x y hx _
      obtain ⟨z, hz⟩ := hx
      exact h x z y hz
    · intro x y hx hy
      obtain ⟨z, hz⟩ := hx
      have hnot : ¬ R y x := by
        intro hyx
        by_cases hxy : R x y
        · have he := hanti x y hxy hyx
          apply hy
          rw [← he]
          exact ⟨z, hz⟩
        · exact hy ⟨x, hyx, hxy⟩
      rcases h x z y hz with hxy | hyx
      · exact ⟨hxy, hnot⟩
      · exact False.elim (hnot hyx)
    · intro x y hx hy hne hcomp
      rcases hcomp with hxy | hyx
      · have hn : ¬ R y x := fun hr => hne (hanti x y hxy hr)
        exact hx ⟨y, hxy, hn⟩
      · have hn : ¬ R x y := fun hr => hne (hanti x y hr hyx)
        exact hy ⟨x, hyx, hn⟩
  · intro h x y z hxy
    have hx : Nonmaximal R x := ⟨y, hxy⟩
    by_cases hz : Nonmaximal R z
    · exact h.1 x z hx hz
    · exact Or.inl (h.2.1 x z hx hz).1

theorem forbiddenPatterns_iff_chainAntichain
    (R : α → α → Prop)
    (htrans : ∀ x y z, R x y → R y z → R x z)
    (hanti : ∀ x y, R x y → R y x → x = y) :
    (¬ IsolatedEdge R ∧ ¬ Fork R) ↔ ChainAntichainPartition R :=
  (forbiddenPatterns_iff_lowerComparable R htrans).trans
    (lowerComparable_iff_partition R hanti)

/-- Restriction to an induced substructure preserves the universal sentence. -/
theorem lowerComparable_pullback
    (R : β → β → Prop) (f : α → β)
    (h : LowerComparable R) :
    LowerComparable (fun x y => R (f x) (f y)) := by
  intro x y z hxy
  exact h (f x) (f y) (f z) hxy

/-- A surjective relabeling reflects the universal sentence. -/
theorem lowerComparable_reflect
    (R : β → β → Prop) (f : α → β)
    (hf : ∀ y : β, ∃ x : α, f x = y)
    (h : LowerComparable (fun x y => R (f x) (f y))) :
    LowerComparable R := by
  intro x y z hxy
  obtain ⟨a, rfl⟩ := hf x
  obtain ⟨b, rfl⟩ := hf y
  obtain ⟨c, rfl⟩ := hf z
  exact h a b c hxy

#print axioms forbiddenPatterns_iff_lowerComparable
#print axioms lowerComparable_iff_partition
#print axioms forbiddenPatterns_iff_chainAntichain
#print axioms lowerComparable_pullback
#print axioms lowerComparable_reflect

end FMT.Invariants.ChainAntichain
