import profiles.RuleSetCheck
import grammar.OpsJson

/-! A run's facts file as a written document: the bytes a facts file has that writes a document, and the reading of
a byte string as the written document of a facts file where that document is valid for its kinds and meets the
document's condition. Of any rule set and any member lookups; it changes nothing in any other file.

THE FACTS FILE is the written document: the ordered print of a JSON list of facts, then one line feed
(kernel/src/trunk/driver.rs, the last lines of the function that returns the document).

WHAT `writtenOfFacts?` COMPUTES. It reads the byte string with the JSON reader (grammar/K1Json.lean,
`parseUnique`), reads the value back as a list of facts (grammar/OpsJson.lean, `docOf?`), and gives that list only
where all four hold: the byte string is the bytes a facts file has that writes that list (`factsFileBytes`); the
list is readable (`WrittenReadable`: in each fact the values' names are distinct, and each integer is of at most
4,300 decimal digits: what the reader of the file's JSON asks of a rendering, and less than the kernel's reader of
facts asks); the list is valid for its kinds (`WrittenValid`); and it meets the document's condition
(`DocumentCondition`).

WHAT IS TRUSTED FOR NOTHING. The JSON reader and the reading back of facts from a JSON value: neither appears in
the theorem. A reading that errs gives a list whose rendering is not the file's bytes, and no list is given.

WHAT THE THEOREM GIVES (`writtenOfFacts?_sound`): the byte string is the facts file that writes the list, the list
is readable, and the
check of profiles/RuleSetCheck.lean (`checkRunFilled`) is true of the list and the model's own run of it
(`modelRun`), at every list of gap kinds, every cap and every list of withheld kinds. The run there is the model's
by construction: nothing is said of any run of the evaluator.

NOT ESTABLISHED HERE: that the kernel's writer prints as grammar/K1Json.lean's `ordered` does, and that the driver
writes a fact as grammar/OpsJson.lean renders it; that the kernel's reader of facts takes the document (a readable
document need not be one: see `WrittenReadable`); and that a program built from this definition computes it (a
program's output is evidence and no theorem, as profiles/RuleSetCheck.lean says of its own check). -/

namespace Assure.RuleSet

open Assure.Ops Assure.OpsJson
open Assure.K1Json (ordered parseUnique)

/-- THE BYTES OF A FACTS FILE that writes a document: the ordered print of the document's rendering, then one line
feed. -/
def factsFileBytes (written : List Fact) : ByteArray := (ordered (docJson written)).push 10

/-- Two byte arrays with the same data are the same byte array. -/
theorem byteArray_eq_of_data {a b : ByteArray} (h : a.data = b.data) : a = b := by
  cases a with
  | mk da =>
    cases b with
    | mk db =>
      have h' : da = db := h
      rw [h']

/-- A list of withheld kinds to hand to the model's run: the texts the document's gap facts carry under their gap
kind's withheld-kind operand, each once, in the document's order. No theorem rests on it: every theorem that takes a
run of the model holds at every list of withheld kinds. The program's word does rest on it: that word is read from
the model's run at this list (profiles/FactsWord.lean, `modelRunAt`; profiles/FactsWordCopies.lean, `modelRunAtC`),
and the list takes a gap's kind whatever the gap's extent. -/
def withheldOf (gaps : List GapKind) (written : List Fact) : List String :=
  (written.filterMap (fun f => (gaps.find? (fun g => g.kind == f.kind)).bind (fun g => f.getV g.withheld))).eraseDups

/-- One value of a fact is within the JSON reader's bound: an integer of at most 4,300 decimal digits
(grammar/K1Json.lean, `maxIntDigits`); every other value is. -/
def valueReadable : Ops.Value → Bool
  | .int n => decide ((Nat.toDigits 10 n.natAbs).length ≤ K1Json.maxIntDigits)
  | _ => true

/-- A READABLE DOCUMENT: in each fact the values' names are distinct and each value is within the JSON reader's
bound. These are the two things the reader of the facts file's JSON asks of a rendering: it refuses an object that
holds a key twice and an integer of more digits (kernel/src/json.rs, `parse_unique`, which grammar/K1Json.lean
models). THE KERNEL'S READER OF FACTS ASKS MORE, and none of it is tested or said here: a fact's kind declared by a
kinds file of its list, a reason on an uncertain fact, a certificate on an absent one, each id in its form
(kernel/src/eval/run.rs, `read_facts`; kernel/src/eval/types.rs, `Fact::from_json`). So a readable document need not
be one the evaluator takes. -/
def WrittenReadable (written : List Fact) : Prop :=
  ∀ f ∈ written, (f.values.map Prod.fst).Nodup ∧ ∀ p ∈ f.values, valueReadable p.2 = true

/-- `WrittenReadable` is decided of a document given as a term. -/
instance instDecidableWrittenReadable (written : List Fact) : Decidable (WrittenReadable written) :=
  inferInstanceAs (Decidable (∀ f ∈ written,
    (f.values.map Prod.fst).Nodup ∧ ∀ p ∈ f.values, valueReadable p.2 = true))

/-- THE WRITTEN DOCUMENT OF A FACTS FILE: the list of facts a byte string writes as a facts file, where that list
is readable, valid for its kinds and meets the document's condition; none for any other byte string. -/
def writtenOfFacts? (rules : List EachRule) (members : List Member) (decls : List KindDecl)
    (factsBytes : ByteArray) : Option (List Fact) :=
  match parseUnique factsBytes with
  | .ok fv =>
    match docOf? fv with
    | some written =>
      if factsBytes.data = (factsFileBytes written).data ∧ WrittenReadable written ∧
          WrittenValid decls written ∧ DocumentCondition rules members written then some written else none
    | none => none
  | .error _ => none

/-- THE THEOREM: where a byte string gives a written document, the byte string is the facts file that writes it,
the document is readable (`WrittenReadable`), and the check of profiles/RuleSetCheck.lean is true of the document
and the model's own run of it, at every list of gap kinds, every cap and every list of withheld kinds. -/
theorem writtenOfFacts?_sound {rules : List EachRule} {members : List Member} {decls : List KindDecl}
    {factsBytes : ByteArray} {written : List Fact}
    (h : writtenOfFacts? rules members decls factsBytes = some written) :
    factsBytes = factsFileBytes written ∧ WrittenReadable written ∧
      ∀ (gaps : List GapKind) (cap : Nat) (withheld : List String),
        checkRunFilled rules members decls gaps cap withheld written
          (modelRun rules gaps members cap withheld written) = true := by
  unfold writtenOfFacts? at h
  split at h
  · split at h
    · split at h
      · rename_i hcond
        cases h
        exact ⟨byteArray_eq_of_data hcond.1, hcond.2.1, fun gaps cap withheld =>
          (checkRunFilled_iff rules members decls gaps cap withheld _ _).mpr ⟨hcond.2.2.1, hcond.2.2.2, rfl⟩⟩
      · exact absurd h (by simp)
    · exact absurd h (by simp)
  · exact absurd h (by simp)

end Assure.RuleSet
