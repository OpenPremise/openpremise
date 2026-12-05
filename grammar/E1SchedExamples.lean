import grammar.E1SchedLoad

/-! M-E1-SCHED conformance examples. ROW-SCHEMA.json and STRATA.json publish no test vectors, so these are rows
written for this file from the files' own sentences (a row read, an edge running a reader after its writer, a cycle,
a coverage-requiring row before the closure stratum, the reader's first failing column, a cap carried). They are
evidence that the definitions say what the theorems are about, not certificates; each is evaluated by the kernel. -/

namespace Assure.E1Sched

open Assure.K1Json (Value)

/-- A row of the profile document with every column, in ROW-SCHEMA.json's order: an O03 PROJECT row. -/
def exRow (id phase inKind emit prio so : String) : RawRow :=
  [("rule_id", .str id), ("profile", .str "p"), ("schema_version", .int "1"), ("phase", .str phase),
   ("priority", .int prio), ("source_order", .int so), ("input_kind", .arr [.str inKind]), ("bindings", .arr []),
   ("selector", .arr []), ("operation", .str "O03"),
   ("parameters", .obj [("facts", .str "x"), ("mapping", .str "y")]), ("domain", .null), ("cap", .null),
   ("coverage_required", .bool false), ("question", .str "other"), ("unknown", .str "unread"),
   ("refusal", .null), ("scope", .str "scoped"), ("emit", .str emit), ("evidence", .arr []), ("order", .arr []),
   ("literal_refs", .arr []), ("policy_refs", .arr [])]

/-- The row with one cell replaced. -/
def withCell (raw : RawRow) (k : String) (v : Value) : RawRow := raw.map (fun e => if e.1 == k then (k, v) else e)

/-- A load's outcome as a sum (decidable equality): the refusal, or the run order as places. -/
def runOrder (rs : List RawRow) : Refusal ⊕ List Nat :=
  match load Vocabulary.pinned rs with
  | .error e => .inl e
  | .ok out => .inr (out.map (·.pos))

/-- A load's outcome, the caps of the rows in run order. -/
def runCaps (rs : List RawRow) : Refusal ⊕ List (Option Nat) :=
  match load Vocabulary.pinned rs with
  | .error e => .inl e
  | .ok out => .inr (out.map (·.v.cap))

/-- One valid row loads. -/
example : runOrder [exRow "a" "parse_binding" "f1.parse" "f4.routes" "0" "0"] = .inr [0] := by decide +kernel

/-- STRATA rank first: a closure-stratum row written first runs after a parse-and-binding row. -/
example : runOrder [exRow "a" "closure" "f1.parse" "f4.routes" "0" "0",
    exRow "b" "parse_binding" "f1.parse" "f4.scopes" "5" "5"] = .inr [1, 0] := by decide +kernel

/-- Then priority, then source_order. -/
example : runOrder [exRow "a" "parse_binding" "f1.parse" "f4.routes" "1" "0",
    exRow "b" "parse_binding" "f1.parse" "f4.scopes" "0" "9",
    exRow "c" "parse_binding" "f1.parse" "f4.app_objects" "0" "3"] = .inr [2, 1, 0] := by decide +kernel

/-- An intra-stratum emit→read edge overrides the key: `a` (priority 0) reads f4.routes, which `b` (priority 1)
emits, so `b` runs first. -/
example : runOrder [exRow "a" "parse_binding" "f4.routes" "f4.scopes" "0" "0",
    exRow "b" "parse_binding" "f1.parse" "f4.routes" "1" "1"] = .inr [1, 0] := by decide +kernel

/-- Across strata a fact kind read is no edge: rank decides. -/
example : runOrder [exRow "a" "parse_binding" "f4.routes" "f4.scopes" "0" "0",
    exRow "b" "guard_credential_control" "f1.parse" "f4.routes" "0" "1"] = .inr [0, 1] := by decide +kernel

/-- A cycle is refused, naming the rows on it (rule_id order), not the row that only waits on it. -/
example : runOrder [exRow "b" "parse_binding" "f4.routes" "f4.scopes" "0" "0",
    exRow "a" "parse_binding" "f4.scopes" "f4.routes" "0" "1",
    exRow "c" "parse_binding" "f4.scopes" "f5.guards" "0" "2"] =
    .inl (.cycle [(1, "a"), (0, "b")]) := by decide +kernel

/-- A coverage_required row before the closure stratum is refused at `phase`. -/
example : runOrder [exRow "a" "parse_binding" "f1.parse" "f4.routes" "0" "0",
    withCell (withCell (exRow "b" "guard_credential_control" "f1.parse" "f4.scopes" "0" "1")
      "coverage_required" (.bool true)) "domain" (.str "routes")] = .inl (.row 1 "phase") := by decide +kernel

/-- The same row at the closure stratum loads. -/
example : runOrder [withCell (withCell (exRow "b" "closure" "f1.parse" "f4.scopes" "0" "1")
      "coverage_required" (.bool true)) "domain" (.str "routes")] = .inr [0] := by decide +kernel

/-- coverage_required true with a null domain is refused by the reader at `domain` (its required_when). -/
example : runOrder [withCell (exRow "b" "closure" "f1.parse" "f4.scopes" "0" "1")
      "coverage_required" (.bool true)] = .inl (.row 0 "domain") := by decide +kernel

/-- The reader names the first failing row and its first failing column. -/
example : runOrder [exRow "a" "parse_binding" "f1.parse" "f4.routes" "0" "0",
    withCell (exRow "B" "parse_binding" "f1.parse" "f9.nope" "-1" "0") "phase" (.str "nowhere")] =
    .inl (.row 1 "rule_id") := by decide +kernel

example : runOrder [withCell (exRow "a" "parse_binding" "f1.parse" "f4.routes" "-1" "0") "emit" (.str "f9.x")] =
    .inl (.row 0 "priority") := by decide +kernel

/-- An emit that is no FACT-KINDS.json id. -/
example : runOrder [exRow "a" "parse_binding" "f1.parse" "f9.nope" "0" "0"] = .inl (.row 0 "emit") := by
  decide +kernel

/-- A missing column is a shape refusal at that column, before any constraint. -/
example : runOrder [(exRow "A" "parse_binding" "f1.parse" "f4.routes" "0" "0").filter (·.1 != "scope")] =
    .inl (.row 0 "scope") := by decide +kernel

/-- A key that is no schema column is named itself. -/
example : runOrder [(exRow "a" "parse_binding" "f1.parse" "f4.routes" "0" "0").map
    (fun e => if e.1 == "scope" then ("reach", e.2) else e)] = .inl (.row 0 "reach") := by decide +kernel

/-- rule_id unique within its profile: the second row is refused. -/
example : runOrder [exRow "a" "parse_binding" "f1.parse" "f4.routes" "0" "0",
    exRow "a" "parse_binding" "f1.parse" "f4.scopes" "0" "1"] = .inl (.row 1 "rule_id") := by decide +kernel

/-- An O08 row needs its cap (the cap column's required_when). -/
example : runOrder [withCell (withCell (exRow "a" "parse_binding" "f1.parse" "f4.routes" "0" "0") "operation"
      (.str "O08")) "parameters" (.obj [("graph", .str "g"), ("seeds", .str "s"), ("edge_kinds", .str "e"),
        ("purpose", .str "p"), ("termination", .str "t")])] = .inl (.row 0 "cap") := by decide +kernel

/-- With its cap, it loads and the cap is carried as written. -/
example : runCaps [withCell (withCell (withCell
      (exRow "a" "parse_binding" "f1.parse" "f4.routes" "0" "0") "operation" (.str "O08")) "parameters"
      (.obj [("graph", .str "g"), ("seeds", .str "s"), ("edge_kinds", .str "e"), ("purpose", .str "p"),
        ("termination", .str "t")])) "cap" (.int "4")] = .inr [some 4] := by decide +kernel

/-- Why `schedule_cycle_complete` assumes distinct places (a load's rows always have them, `readRows_pos`): rows given
to the scheduler directly, two of them (`a`, `b`) at the same place, hold the cycle v → u → a → w → v; the search
from `v` meets `b` first at place 1 and so never adds `a`, and `v` goes unnamed. -/
def samePlaceRow (pos : Nat) (id inK emit : String) : Row :=
  let raw := exRow id "parse_binding" inK emit "0" "0"
  ⟨pos, decode raw, raw⟩

/-- The cycle refusal's names for those rows. -/
def samePlaceNames : List (Nat × String) :=
  match scheduleRows [samePlaceRow 0 "v" "f1.parse" "f4.routes", samePlaceRow 2 "u" "f4.routes" "f4.scopes",
      samePlaceRow 1 "a" "f4.scopes" "f5.guards", samePlaceRow 1 "b" "f4.routes" "f5.writes",
      samePlaceRow 3 "w" "f5.guards" "f1.parse"] with
  | .error (.cycle ns) => ns
  | _ => []

example : samePlaceNames ≠ [] ∧ (samePlaceNames.map (·.1)).contains 0 = false := by decide +kernel

end Assure.E1Sched
