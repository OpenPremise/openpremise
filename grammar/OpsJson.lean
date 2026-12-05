import grammar.Ops
import grammar.G2Env

/-! A fact of the operator model (grammar/Ops.lean, `Fact`) as the JSON value the kernel writes for it, and a reading
back.

THE RENDERING (`factJson`, `docJson`) is stated from the kernel's own lines. A facts document is a JSON list of
facts (kernel/src/trunk/driver.rs, the list handed to `json::ordered`). One fact is an object of eight members in
the order the driver writes them, which is the order of their names: `certificate`, `evidence`, `id`, `kind`,
`producer`, `reason`, `status`, `values` (driver.rs `made_fact` and `gap`). A status is one of three words and a
reason one of seven (kernel/src/eval/types.rs, `Status`, `Reason`); a reason or a certificate a fact lacks is null;
`evidence` is a list of objects of one member `id` (types.rs `NodeRef::to_json`); `values` is an object with one
member for each value, in the fact's own order, a string, an integer, a boolean or null (types.rs
`FactValue::to_json`). The kernel holds an integer as its decimal text; here it is the canonical decimal of the
model's integer (grammar/Ops.lean, `intDigits`).

The evaluator writes a run's facts with `Fact::to_json`, whose members stand in another order, and prints them with
every object's keys sorted (kernel/src/eval/document.rs, `json::canonical`). The sorted print of this rendering is
the sorted print of that one: the two differ in the order of members alone.

THE READING BACK (`docOf?`) carries no statement. It is used where its result is rendered again and the rendering
held equal to what was read (profiles/FactsFile.lean), so nothing rests on it.

NOT ESTABLISHED HERE: that the kernel's writer prints these values as grammar/K1Json.lean's `ordered` and
`canonical` do (that file's own premise), and that the driver and the evaluator write a fact as this rendering has
it: the lines above are cited, not modelled. -/

namespace Assure.OpsJson

open Assure.Vocab Assure.Ops
open Assure.G2Env (getKey)

/-- A status's word (kernel/src/eval/types.rs, `Status`). -/
def statusText : Status → String
  | .known => "known"
  | .absent => "absent"
  | .uncertain => "uncertain"

/-- A reason's word (kernel/src/eval/types.rs, `Reason`). -/
def reasonText : Reason → String
  | .unread => "unread"
  | .ambiguous => "ambiguous"
  | .unsupported => "unsupported"
  | .parseFailed => "parse_failed"
  | .boundExhausted => "bound_exhausted"
  | .missingInput => "missing_input"
  | .incompleteTraversal => "incomplete_traversal"

/-- One value of a fact: a string, an integer as its canonical decimal text, a boolean, or null. -/
def valueJson : Ops.Value → K1Json.Value
  | .str s => .str s
  | .int n => .int (String.ofList (intDigits n))
  | .bool b => .bool b
  | .null => .null

/-- A text a fact may lack: the text, or null. -/
def optText : Option String → K1Json.Value
  | some s => .str s
  | none => .null

/-- One entry of a fact's evidence: an object of one member `id`. -/
def evidenceJson (e : NodeRef) : K1Json.Value := .obj [("id", .str e.id)]

/-- A fact's `values`: one member for each value, in the fact's own order. -/
def valuesJson (vs : List (String × Ops.Value)) : List (String × K1Json.Value) :=
  vs.map (fun p => (p.1, valueJson p.2))

/-- THE RENDERING OF A FACT: an object of eight members, in the order of their names. -/
def factJson (f : Fact) : K1Json.Value :=
  .obj [("certificate", optText f.certificate),
        ("evidence", .arr (f.evidence.map evidenceJson)),
        ("id", .str f.id),
        ("kind", .str f.kind),
        ("producer", .str f.producer),
        ("reason", optText (f.reason.map reasonText)),
        ("status", .str (statusText f.status)),
        ("values", .obj (valuesJson f.values))]

/-- THE RENDERING OF A DOCUMENT OR A RUN: the list of its facts' renderings, in order. -/
def docJson (d : List Fact) : K1Json.Value := .arr (d.map factJson)

/-! ## The reading back: no statement rests on it -/

/-- The status a word names. -/
def statusOf? : String → Option Status
  | "known" => some .known
  | "absent" => some .absent
  | "uncertain" => some .uncertain
  | _ => none

/-- The reason a word names. -/
def reasonOf? : String → Option Reason
  | "unread" => some .unread
  | "ambiguous" => some .ambiguous
  | "unsupported" => some .unsupported
  | "parse_failed" => some .parseFailed
  | "bound_exhausted" => some .boundExhausted
  | "missing_input" => some .missingInput
  | "incomplete_traversal" => some .incompleteTraversal
  | _ => none

/-- A JSON string's text. -/
def str? : K1Json.Value → Option String
  | .str s => some s
  | _ => none

/-- A JSON array's entries. -/
def arr? : K1Json.Value → Option (List K1Json.Value)
  | .arr a => some a
  | _ => none

/-- A JSON object's entries. -/
def obj? : K1Json.Value → Option (List (String × K1Json.Value))
  | .obj m => some m
  | _ => none

/-- A text or null. -/
def optStr? : K1Json.Value → Option (Option String)
  | .null => some none
  | .str s => some (some s)
  | _ => none

/-- One value of a fact. -/
def valueOf? : K1Json.Value → Option Ops.Value
  | .null => some .null
  | .bool b => some (.bool b)
  | .str s => some (.str s)
  | .int s => s.toInt?.map Ops.Value.int
  | _ => none

/-- One entry of a fact's evidence. -/
def evidenceOf? (v : K1Json.Value) : Option NodeRef :=
  ((getKey "id" v).bind str?).map NodeRef.mk

/-- One fact, its members taken by name. -/
def factOf? (v : K1Json.Value) : Option Fact := do
  let id ← (getKey "id" v).bind str?
  let kind ← (getKey "kind" v).bind str?
  let status ← ((getKey "status" v).bind str?).bind statusOf?
  let reasonWord ← (getKey "reason" v).bind optStr?
  let reason ← match reasonWord with
    | none => some none
    | some w => (reasonOf? w).map some
  let certificate ← (getKey "certificate" v).bind optStr?
  let evidence ← ((getKey "evidence" v).bind arr?).bind (fun a => a.mapM evidenceOf?)
  let producer ← (getKey "producer" v).bind str?
  let entries ← (getKey "values" v).bind obj?
  let values ← entries.mapM (fun p => (valueOf? p.2).map (fun x => (p.1, x)))
  pure ⟨id, kind, status, reason, certificate, evidence, producer, values⟩

/-- A document: a JSON list of facts. -/
def docOf? (v : K1Json.Value) : Option (List Fact) :=
  (arr? v).bind (fun a => a.mapM factOf?)

end Assure.OpsJson
