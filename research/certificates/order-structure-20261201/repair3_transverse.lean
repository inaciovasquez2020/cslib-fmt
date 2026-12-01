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

/-- The extension containing the pivot is valid precisely above the lower bound. -/
theorem isLowerSet_insertPivot_iff (b : α) (J : LowerSet (Deleted b)) :
    IsLowerSet (insertPivot b J) ↔ lowerBound b ≤ J := by
  constructor
  · intro h x hx
    have hm : x.val ∈ insertPivot b J := h hx (Or.inl rfl)
    rcases hm with he | ⟨_, hj⟩
    · exact False.elim (x.property he)
    · exact hj
  · intro h y x hxy hy
    by_cases hxb : x = b
    · exact Or.inl hxb
    · right
      rcases hy with hyb | ⟨hyb, hyJ⟩
      · subst y
        exact ⟨hxb, h (show (⟨x, hxb⟩ : Deleted b) ∈ lowerBound b from hxy)⟩
      · exact ⟨hxb, J.lower
          (show (⟨x, hxb⟩ : Deleted b) ≤ ⟨y, hyb⟩ from hxy) hyJ⟩

def canonical (b : α) (J : LowerSet (Deleted b)) : LowerSet α :=
  ⟨{x | ∃ y : Deleted b, y ∈ J ∧ x ≤ y.val}, by
    intro x y hxy hy
    obtain ⟨z, hz, hyz⟩ := hy
    exact ⟨z, hz, le_trans hxy hyz⟩⟩

theorem restrict_canonical (b : α) (J : LowerSet (Deleted b)) :
    restrict b (canonical b J) = J := by
  apply LowerSet.ext
  apply Set.ext
  intro x
  change (∃ y : Deleted b, y ∈ J ∧ x.val ≤ y.val) ↔ x ∈ J
  constructor
  · rintro ⟨y, hy, hxy⟩
    exact J.lower (show x ≤ y from hxy) hy
  · intro hx
    exact ⟨x, hx, le_rfl⟩

theorem restrict_surjective (b : α) : Function.Surjective (restrict b) :=
  fun J => ⟨canonical b J, restrict_canonical b J⟩

private theorem mem_restrict_iff (b : α) (I : LowerSet α)
    (J : LowerSet (Deleted b)) (hr : restrict b I = J)
    (x : α) (hx : x ≠ b) :
    (⟨x, hx⟩ : Deleted b) ∈ J ↔ x ∈ I := by
  rw [← hr]
  rfl

/-- Every fiber consists only of the two possible extensions.
The two validity conditions are retained in the conclusion. -/
theorem restrict_fiber_cases (b : α) (I : LowerSet α)
    (J : LowerSet (Deleted b)) (hr : restrict b I = J) :
    ((I : Set α) = omitPivot b J ∧ IsLowerSet (omitPivot b J)) ∨
    ((I : Set α) = insertPivot b J ∧ IsLowerSet (insertPivot b J)) := by
  classical
  by_cases hb : b ∈ I
  · right
    have he : (I : Set α) = insertPivot b J := by
      apply Set.ext
      intro x
      change x ∈ I ↔ x = b ∨ x ∈ omitPivot b J
      constructor
      · intro hx
        by_cases hxb : x = b
        · exact Or.inl hxb
        · exact Or.inr ⟨hxb, (mem_restrict_iff b I J hr x hxb).mpr hx⟩
      · rintro (rfl | ⟨hxb, hx⟩)
        · exact hb
        · exact (mem_restrict_iff b I J hr x hxb).mp hx
    exact ⟨he, he ▸ I.lower⟩
  · left
    have he : (I : Set α) = omitPivot b J := by
      apply Set.ext
      intro x
      change x ∈ I ↔ ∃ h : x ≠ b, (⟨x, h⟩ : Deleted b) ∈ J
      constructor
      · intro hx
        have hxb : x ≠ b := by
          intro he
          subst x
          exact hb hx
        exact ⟨hxb, (mem_restrict_iff b I J hr x hxb).mpr hx⟩
      · rintro ⟨hxb, hx⟩
        exact (mem_restrict_iff b I J hr x hxb).mp hx
    exact ⟨he, he ▸ I.lower⟩

/-- Exactly the interval between the bounds admits two distinct extensions. -/
theorem restrict_two_fibers_iff (b : α) (J : LowerSet (Deleted b)) :
    (∃ I K : LowerSet α, I ≠ K ∧ restrict b I = J ∧ restrict b K = J) ↔
      lowerBound b ≤ J ∧ J ≤ upperBound b := by
  constructor
  · rintro ⟨I, K, hne, hi, hk⟩
    rcases restrict_fiber_cases b I J hi with hi' | hi'
    · rcases restrict_fiber_cases b K J hk with hk' | hk'
      · exact False.elim (hne (LowerSet.ext (hi'.1.trans hk'.1.symm)))
      · exact ⟨(isLowerSet_insertPivot_iff b J).mp hk'.2,
          (isLowerSet_omitPivot_iff b J).mp hi'.2⟩
    · rcases restrict_fiber_cases b K J hk with hk' | hk'
      · exact ⟨(isLowerSet_insertPivot_iff b J).mp hi'.2,
          (isLowerSet_omitPivot_iff b J).mp hk'.2⟩
      · exact False.elim (hne (LowerSet.ext (hi'.1.trans hk'.1.symm)))
  · rintro ⟨hl, hu⟩
    let I : LowerSet α := ⟨omitPivot b J, (isLowerSet_omitPivot_iff b J).mpr hu⟩
    let K : LowerSet α := ⟨insertPivot b J, (isLowerSet_insertPivot_iff b J).mpr hl⟩
    refine ⟨I, K, ?_, ?_, ?_⟩
    · intro he
      have hb : b ∈ K := Or.inl rfl
      rw [← he] at hb
      change ∃ h : b ≠ b, (⟨b, h⟩ : Deleted b) ∈ J at hb
      exact hb.choose rfl
    · apply LowerSet.ext
      apply Set.ext
      intro x
      change (∃ h : x.val ≠ b, (⟨x.val, h⟩ : Deleted b) ∈ J) ↔ x ∈ J
      exact ⟨fun ⟨_, hx⟩ => hx, fun hx => ⟨x.property, hx⟩⟩
    · apply LowerSet.ext
      apply Set.ext
      intro x
      change (x.val = b ∨ ∃ h : x.val ≠ b, (⟨x.val, h⟩ : Deleted b) ∈ J) ↔ x ∈ J
      constructor
      · rintro (he | ⟨_, hx⟩)
        · exact False.elim (x.property he)
        · exact hx
      · intro hx
        exact Or.inr ⟨x.property, hx⟩

def transverseEmbed (b : α) (x : Transverse b) : Deleted b :=
  ⟨x.val, fun he => x.property.1 (le_of_eq he)⟩

def toTransverse (b : α) (J : LowerSet (Deleted b)) :
    LowerSet (Transverse b) :=
  ⟨{x | transverseEmbed b x ∈ J}, fun _ _ hxy hy => J.lower hxy hy⟩

def fromTransverse (b : α) (A : LowerSet (Transverse b)) :
    LowerSet (Deleted b) :=
  ⟨{x | x.val ≤ b ∨
      ∃ h : ¬ x.val ≤ b ∧ ¬ b ≤ x.val, (⟨x.val, h⟩ : Transverse b) ∈ A}, by
    intro y x hxy hy
    rcases hy with hyb | ⟨hyT, hyA⟩
    · exact Or.inl (le_trans hxy hyb)
    · classical
      by_cases hxb : x.val ≤ b
      · exact Or.inl hxb
      · have hbx : ¬ b ≤ x.val := fun h => hyT.2 (le_trans h hxy)
        exact Or.inr ⟨⟨hxb, hbx⟩, A.lower
          (show (⟨x.val, ⟨hxb, hbx⟩⟩ : Transverse b) ≤ ⟨y.val, hyT⟩ from hxy) hyA⟩⟩


#print axioms isLowerSet_omitPivot_iff
#print axioms isLowerSet_insertPivot_iff
#print axioms restrict_canonical
#print axioms restrict_surjective
#print axioms restrict_fiber_cases
#print axioms restrict_two_fibers_iff
#print axioms fromTransverse

end FMT.Order.LowerSetDeletion
