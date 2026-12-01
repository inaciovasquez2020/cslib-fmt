import Mathlib.Order.UpperLower.CompleteLattice
import Mathlib.Order.Interval.Set.Defs

/-!
# Lower-set deletion fibers

Research candidate. No physics or probability assumptions.
-/

namespace FMT.Order.LowerSetDeletion

universe u

variable {α : Type u} [PartialOrder α]

abbrev Deleted (b : α) := {x : α // x ≠ b}
abbrev Transverse (b : α) := {x : α // ¬ x ≤ b ∧ ¬ b ≤ x}

def restrict (b : α) (I : LowerSet α) : LowerSet (Deleted b) :=
  ⟨{x | x.val ∈ I}, fun _ _ hxy hy => I.lower hxy hy⟩

def lowerBound (b : α) : LowerSet (Deleted b) :=
  ⟨{x | x.val ≤ b}, fun _ _ hxy hy => le_trans hxy hy⟩

def upperBound (b : α) : LowerSet (Deleted b) :=
  ⟨{x | ¬ b ≤ x.val}, fun _ _ hxy hy hbx => hy (le_trans hbx hxy)⟩

def omitPivot (b : α) (J : LowerSet (Deleted b)) : Set α :=
  {x | ∃ h : x ≠ b, (⟨x, h⟩ : Deleted b) ∈ J}

def insertPivot (b : α) (J : LowerSet (Deleted b)) : Set α :=
  {x | x = b ∨ x ∈ omitPivot b J}

/-- The extension omitting the pivot is valid precisely below the upper bound. -/
theorem isLowerSet_omitPivot_iff (b : α) (J : LowerSet (Deleted b)) :
    IsLowerSet (omitPivot b J) ↔ J ≤ upperBound b := by
  constructor
  · intro h x hx hbx
    have hb : b ∈ omitPivot b J := h hbx ⟨x.property, hx⟩
    obtain ⟨hn, _⟩ := hb
    exact hn rfl
  · intro h y x hxy hy
    obtain ⟨hyb, hyJ⟩ := hy
    by_cases hxb : x = b
    · subst x
      exact False.elim (h hyJ hxy)
    · exact ⟨hxb, J.lower
        (show (⟨x, hxb⟩ : Deleted b) ≤ ⟨y, hyb⟩ from hxy) hyJ⟩


#print axioms isLowerSet_omitPivot_iff

end FMT.Order.LowerSetDeletion
