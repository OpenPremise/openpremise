import grammar.VocabSyntax

/-! The binding count as a function of the facts: a file of the tree, built by the tree's Lean job with the rest of
`grammar/`. Over the binding facts of a finished document (each by its scope and name, known or not known) and the
gaps that withhold bindings (each by its scope, and by one name where its extent is a name in a scope), the count
fact or nothing. Nothing here models the source. Its `constructs` list below was written by a program outside the
tree, `lean_list.py` of the binding count's builder (kept with that builder's runs), from the words of
`syn.binding`'s operand `construct` in `kernel/vocab/SYN-KINDS.json`; no gate holds the list equal to that file. -/

namespace VocabBindingCount

/-- A binding fact as the count reads it: its key and whether it is known. -/
structure Binding where
  scope : String
  name : String
  known : Bool
  deriving DecidableEq, Repr

/-- A gap that withholds bindings: its scope, and its one name where the extent is a name in a scope. -/
structure Gap where
  scope : String
  name : Option String
  deriving DecidableEq, Repr

/-- Whether a gap withholds the bindings of the name at the scope. -/
def withheld (gs : List Gap) (s n : String) : Bool :=
  gs.any fun g => g.scope == s && (g.name == none || g.name == some n)

/-- The binding facts of one key. -/
def entries (bs : List Binding) (s n : String) : List Binding :=
  bs.filter fun b => b.scope == s && b.name == n

/-- The count: `none` is no count fact; `some none` a count fact written not known; `some (some k)` the number. -/
def count (bs : List Binding) (gs : List Gap) (s n : String) : Option (Option Nat) :=
  if withheld gs s n then none
  else if entries bs s n = [] then none
  else if (entries bs s n).all (fun b => b.known) then some (some (entries bs s n).length)
  else some none

/-- Never both: where a gap withholds the key, there is no count fact. -/
theorem never_both (bs : List Binding) (gs : List Gap) (s n : String) (h : withheld gs s n = true) :
    count bs gs s n = none := by
  simp [count, h]

/-- Never neither: where the key has a binding fact and no gap withholds it, there is a count fact. -/
theorem never_neither (bs : List Binding) (gs : List Gap) (s n : String) (h : withheld gs s n = false)
    (e : entries bs s n ≠ []) : (count bs gs s n).isSome = true := by
  cases hall : (entries bs s n).all (fun b => b.known) <;> simp [count, h, e, hall]

/-- The number: a known count is the number of the binding facts of that key. -/
theorem is_number (bs : List Binding) (gs : List Gap) (s n : String) (k : Nat)
    (h : count bs gs s n = some (some k)) : k = (entries bs s n).length := by
  unfold count at h
  split at h
  · cases h
  · split at h
    · cases h
    · split at h
      · cases h; rfl
      · cases h

/-- Not known where an entry is not known. -/
theorem not_known (bs : List Binding) (gs : List Gap) (s n : String) (h : withheld gs s n = false)
    (b : Binding) (hb : b ∈ entries bs s n) (hk : b.known = false) : count bs gs s n = some none := by
  have e : entries bs s n ≠ [] := fun he => by simp [he] at hb
  have a : (entries bs s n).all (fun b => b.known) = false := by
    rw [List.all_eq_false]; exact ⟨b, hb, by simp [hk]⟩
  simp [count, h, e, a]

/-- The binding kind's closed list of constructs, in the order of the vocabulary file that declares the kind
(kernel/vocab/SYN-KINDS.json, the words of `syn.binding`'s operand `construct`), made by program from that file. -/
def constructs : List String :=
  ["assign", "augmented_assign", "annotated_assign", "for_target", "with_target", "delete", "named_expression",
   "comprehension_target", "function_def", "class_def", "parameter", "import", "import_dotted_head", "import_from",
   "except_name", "match_capture", "match_star", "match_rest", "type_parameter", "type_alias",
   "import_submodule_side"]

end VocabBindingCount
