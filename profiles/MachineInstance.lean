import profiles.Machine

/-! Two instances of the cache key.

The M1 slice is seeded from the PostgreSQL declared model's M1 MACHINE.json: two of its invariants and two of its
premise pins, values as recorded there (the model's Lean files did not survive, its statements did), and a hand rule
table. It is bound as data. Its one theorem, that the key ignores the order its pins are listed in, follows from
`keyInput_eq_of_canonical` and the pins' order, which compares their ids only, so the kernel never reduces its
digests or statements.

The small instance has one-letter ids, short statements and short digests. Over it the kernel decides the key's other
properties: it moves when the machine, the rules or any premise moves, it tells every pair of the instance's triples
apart, each premise id is framed on its own, and two pins that differ only in their majors still have one order. The
properties are of `keyInput`'s definition, not of the strings' length, so short strings lose nothing and keep each
check small. -/

namespace Assure.MachineInstance

open Assure.Premise Assure.Machine

/-- PG-M1-1 as M1's MACHINE.json pins it. -/
def pg1 : Pin :=
  { id := "PG-M1-1", rowSha256 := "10bd64757f6b539b5e86c90f03a845d1edf1818dc220367d392ce0062641f9be",
    majors := [14, 15, 16, 17, 18] }

/-- PG-M1-18 as M1's MACHINE.json pins it. -/
def pg18 : Pin :=
  { id := "PG-M1-18", rowSha256 := "f0c1f21578e8138f069664d2d7a1e12f3bda88bb3eb9f78c4b31224a70ae6087",
    majors := [14, 15, 16, 17, 18] }

/-- M1's PRIV-1, statement as recorded. -/
def priv1 : Invariant :=
  { id := "PRIV-1",
    statement := "Compute declared ordinary ACL queries as direct/inherited/after_set/not_held with derived path; explicit broad-role/RLS uncertainty is missing_method.",
    premises := ["PG-M1-1", "PG-M1-18"] }

/-- M1's PRIV-5, statement as recorded. -/
def priv5 : Invariant :=
  { id := "PRIV-5",
    statement := "For each declared future creator/schema query, resolved global ACL union additive schema ACL equals declared expected ACL; existing objects remain separate.",
    premises := ["PG-M1-1"] }

/-- The M1 slice. -/
def m1 : Machine := { id := "M1", invariants := [priv1, priv5], pins := [pg1, pg18] }

/-- A hand rule table. -/
def rules : Rules := { id := "hand-instance", sha256 := String.ofList (List.replicate 64 '0') }

/-- The slice's pins have one canonical order, whichever is listed first (the ids decide it). -/
theorem m1_canonical_order : canonical [pg1, pg18] = canonical [pg18, pg1] := by decide +kernel

/-- The slice's key ignores the order its premises are listed in. -/
theorem key_premise_order : keyInput m1 rules [pg1, pg18] = keyInput m1 rules [pg18, pg1] :=
  keyInput_eq_of_canonical m1 rules m1_canonical_order rfl

/-! The small instance. -/

/-- Pin "a". -/
def a : Pin := { id := "a", rowSha256 := "0", majors := [1] }

/-- Pin "b". -/
def b : Pin := { id := "b", rowSha256 := "1", majors := [1] }

/-- Pin "a" re-pinned: its row digest moved. -/
def aRepinned : Pin := { a with rowSha256 := "2" }

/-- Pin "a" recorded with other majors: the same id and row digest, a different pin. -/
def aMajors : Pin := { a with majors := [1, 2] }

/-- Invariant "i" resting on "a" and "b". -/
def i : Invariant := { id := "i", statement := "s", premises := ["a", "b"] }

/-- Invariant "j" resting on "a". -/
def j : Invariant := { id := "j", statement := "t", premises := ["a"] }

/-- The small machine. -/
def mach : Machine := { id := "m", invariants := [i, j], pins := [a, b] }

/-- The machine with j's statement changed: a different machine. -/
def machEdited : Machine := { mach with invariants := [i, { j with statement := "u" }] }

/-- j resting on one premise whose id holds ", ". -/
def machJoined : Machine := { mach with invariants := [i, { j with premises := ["a, b"] }] }

/-- j resting on two premises, "a" and "b". -/
def machSplit : Machine := { mach with invariants := [i, { j with premises := ["a", "b"] }] }

/-- A small rule table. -/
def rl : Rules := { id := "r", sha256 := "0" }

/-- The table re-pinned. -/
def rlRepinned : Rules := { rl with sha256 := "1" }

/-- The key ignores the order the premises are listed in. -/
theorem small_key_premise_order : keyInput mach rl [a, b] = keyInput mach rl [b, a] := by decide +kernel

/-- The key moves when the machine moves. -/
theorem key_moves_with_machine : keyInput mach rl [a, b] ≠ keyInput machEdited rl [a, b] := by decide +kernel

/-- The key moves when the rules move. -/
theorem key_moves_with_rules : keyInput mach rl [a, b] ≠ keyInput mach rlRepinned [a, b] := by decide +kernel

/-- The key moves when a premise's row digest moves. -/
theorem key_moves_with_premise : keyInput mach rl [a, b] ≠ keyInput mach rl [aRepinned, b] := by decide +kernel

/-- The key moves when a premise is dropped. -/
theorem key_moves_with_premise_set : keyInput mach rl [a, b] ≠ keyInput mach rl [a] := by decide +kernel

/-- Each premise id is framed on its own, so one id holding ", " is not two ids. -/
theorem key_frames_premise_ids : keyInput machJoined rl [a, b] ≠ keyInput machSplit rl [a, b] := by decide +kernel

/-- Two pins that differ only in their majors have one canonical order, whichever is listed first. -/
theorem canonical_orders_on_majors : canonical [a, aMajors] = canonical [aMajors, a] := by decide +kernel

/-- So the key ignores their listed order too. -/
theorem key_premise_order_on_majors : keyInput mach rl [a, aMajors] = keyInput mach rl [aMajors, a] :=
  keyInput_eq_of_canonical mach rl canonical_orders_on_majors rfl

/-- The instance's triples: the small machine and each one-part change of it. -/
def triples : List (Machine × Rules × List Pin) :=
  [(mach, rl, [a, b]), (machEdited, rl, [a, b]), (mach, rlRepinned, [a, b]), (mach, rl, [aRepinned, b]),
   (mach, rl, [a]), (mach, rl, []), (machJoined, rl, [a, b]), (machSplit, rl, [a, b]), (mach, rl, [a, aMajors])]

/-- Over the instance, distinct triples have distinct keys: the key tells every pair apart. -/
theorem key_injective_on_instance :
    triples.Nodup ∧ (triples.map (fun t => keyInput t.1 t.2.1 t.2.2)).Nodup := by decide +kernel

end Assure.MachineInstance
