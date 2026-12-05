import profiles.RuleSet
import grammar.OpsLookup

/-! The records of a copy and of a count that a kind declares among its lookups, beside the record of a membership
(profiles/RuleSet.lean, `Member`), the one type that holds any of the three (`Lookup`), and the memberships of a
kind's lookups in their declared order (`memberships`).

These are records of what a kinds file declares, as a printed rule-set term carries them: the declaration's fields
and nothing of what the read writes. They follow kernel/src/eval/lookup.rs, its opening text and its items `Way`
(the three ways: `Member`, `Copy` with its `take`, and `Count`), `Left` (the asker's side of a pair, here
grammar/OpsLookup.lean's `KeySide`), `Whole` and `Member` (the Rust's record of any lookup a kind declares).

NO FILL OF A COPY OR OF A COUNT IS MODELLED HERE: grammar/OpsLookup.lean models a membership's fill alone
(kernel/src/eval/lookup.rs, `fill`, at the way `Member`). TWO FORMS OF A COPY ARE MODELLED, in
profiles/RuleSetCopy.lean: a copy whose key is one pair with either a text literal or a declared operand of the asking
kind on the asker's side (reading no lookup of that kind) and no `whole` (`WordCopy`), with its value on an asker fact
and the document as the rows see it with such copies filled; every other copy, and every count, is refused by that
file's closed line (`Lookup.Carried`) and filled by no model. So no statement may take from this file that a copy or a
count was written from the document; these records say what was declared, never what was read. The work that would
model the rest: the operator model's fill of every copy and of a count, and then a statement at this layer of what that
fill wrote, as `Member.Written` says it of a membership. -/

namespace Assure.RuleSet

open Assure.Vocab Assure.Ops

/-- A copy a kind declares: the kind that asks, the copy's name on the asker's fact, the kind looked in, its key (one
to four pairs: the asker's side, an operand or a literal, against an operand of the kind looked in), the operand of
the kind looked in that it copies (`take`), and what the declaration says makes the list looked in whole, where it
names one. -/
structure Copy where
  asker : String
  name : String
  inKind : String
  key : List (KeySide × String)
  take : String
  whole : Option Whole
  deriving DecidableEq, Repr

/-- A count a kind declares: the kind that asks, the count's name (an integer operand of the asker that the maker
writes), the kind counted (`in`), and its key (none to four pairs: the asker's side, an operand or a literal,
against an operand of the kind counted). -/
structure Count where
  asker : String
  name : String
  inKind : String
  key : List (KeySide × String)
  deriving DecidableEq, Repr

/-- A lookup a kind declares, one of the three: a membership, a copy or a count; a kind's lookups are filled in
declared order, and the key of a later membership or copy may read, as an operand, one earlier copy of the same kind
by its name, where that copy is itself keyed on operands and literals only; a count's key may not read a copy, and
no key reads an earlier membership (kernel/src/eval/lookup.rs, its opening text and the load's check of a key). -/
inductive Lookup where
  | member (m : Member)
  | copy (c : Copy)
  | count (c : Count)
  deriving DecidableEq, Repr

/-- The memberships of a list of lookups, in the list's order. -/
def memberships (ls : List Lookup) : List Member :=
  ls.filterMap fun
    | .member m => some m
    | _ => none

/-- A list of no lookups has no memberships. -/
theorem memberships_nil : memberships [] = [] := rfl

/-- A membership in front of a list of lookups stands first among its memberships. -/
theorem memberships_cons_member (m : Member) (ls : List Lookup) :
    memberships (.member m :: ls) = m :: memberships ls := rfl

/-- A list of memberships only gives its members back, in their order. -/
theorem memberships_map_member (ms : List Member) : memberships (ms.map .member) = ms := by
  induction ms <;> simp_all [memberships]

end Assure.RuleSet
