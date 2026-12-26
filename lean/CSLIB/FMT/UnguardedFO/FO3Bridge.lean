import CSLIB.FMT.UnguardedFO.RankBoundedEF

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

end CSLIB.FMT.UnguardedFO.FO3Bridge
