/-!
The least set of the dynamic sites' call forms, stated over data and not over the node form: the
candidates, the bindings the one function gives (seen here only through whether a candidate's lookup
answers declared by one definition), and each form's row and extent (seen here only through which gaps
cover which lookup). No model of the syntax.
-/
namespace DynamicLeastSet

/-- The data the maker holds. A candidate is a call of a form whose word ends `_call`, by its index. -/
structure Data where
  candidates : List Nat
  /-- Over the bindings the one function gives and no gap: the lookup answers declared by one definition. -/
  oneDefinition : Nat → Bool
  /-- A gap of a form made by spelling, at its row's extent, covers the candidate's lookup. -/
  coveredBySpelled : Nat → Bool
  /-- `coveredBy s c`: the gap of the call-form site `s`, at its row's extent, covers the lookup of `c`. -/
  coveredBy : Nat → Nat → Bool

/-- The rule: the candidate's lookup, read over the bindings and over the gaps of every site of `S` and of
every form made by spelling, answers other than declared by one definition. -/
def answersOther (d : Data) (S : List Nat) (c : Nat) : Bool :=
  !d.oneDefinition c || d.coveredBySpelled c || S.any (fun s => d.coveredBy s c)

/-- `S` is closed under the rule: a candidate is in it whenever the rule holds of it over `S`. -/
def Closed (d : Data) (S : List Nat) : Prop :=
  ∀ c, c ∈ d.candidates → answersOther d S c = true → c ∈ S

/-- `S` holds candidates only, is closed, and is contained in every closed set. -/
def IsLeast (d : Data) (S : List Nat) : Prop :=
  (∀ c, c ∈ S → c ∈ d.candidates) ∧ Closed d S ∧ ∀ T, Closed d T → ∀ c, c ∈ S → c ∈ T

/-- The statement: the set written is the least set closed under the rule, and it is unique. -/
def Statement (d : Data) (written : List Nat) : Prop :=
  IsLeast d written ∧ ∀ S, IsLeast d S → ∀ c, c ∈ S ↔ c ∈ written

end DynamicLeastSet
