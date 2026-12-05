import premises.Premise

/-! A machine: one model a profile reads with, as its MACHINE.json records it (its id, the invariants it states and
the premise pins it cites), and the cache key of a reading: `sha256(machine, rules, premises)`. The digest itself is the
runtime's; this module fixes what it is a digest of, `keyInput`, and its properties are decided over a small instance
(profiles/MachineInstance.lean). -/

namespace Assure.Machine

open Assure.Premise

/-- One invariant a machine states, with the ids of the premises its statement rests on. -/
structure Invariant where
  id : String
  statement : String
  premises : List String
  deriving DecidableEq, Repr

/-- A machine: its id, its invariants in the order recorded, and its premise pins. -/
structure Machine where
  id : String
  invariants : List Invariant
  pins : List Pin
  deriving DecidableEq, Repr

/-- The rule table a reading evaluates the machine with, named by id and the sha256 of its bytes. -/
structure Rules where
  id : String
  sha256 : String
  deriving DecidableEq, Repr

/-- One invariant's encoding: id, statement, then its premise ids with their count first, each id framed on its own.
A premise id may hold any character, ", " included, so the list is never printed as one string. -/
def Invariant.encode (i : Invariant) : String :=
  field i.id ++ field i.statement ++ field (toString i.premises.length) ++ String.join (i.premises.map field)

/-- A machine's encoding: id, then its invariants with their count first. Its own pins are not part of it; the
premises a reading rests on enter the key once, through `keyInput`'s premise list. -/
def Machine.encode (m : Machine) : String :=
  field m.id ++ field (toString m.invariants.length) ++ String.join (m.invariants.map Invariant.encode)

/-- What the cache key is a digest of: the machine, the rules and the premises, each tagged and length-framed, the
premises in canonical order. The runtime's key is `sha256 (keyInput m r ps)` over its UTF-8 bytes. -/
def keyInput (m : Machine) (r : Rules) (ps : List Pin) : String :=
  field "machine" ++ field m.encode ++ field "rules" ++ field (field r.id ++ field r.sha256) ++
    field "premises" ++ field (Assure.Premise.encode ps)

/-- So the key sees the premises only through their canonical order and count. -/
theorem keyInput_eq_of_canonical (m : Machine) (r : Rules) {ps qs : List Pin} (hc : canonical ps = canonical qs)
    (hl : ps.length = qs.length) : keyInput m r ps = keyInput m r qs := by
  unfold keyInput
  rw [encode_eq_of_canonical hc hl]

end Assure.Machine
