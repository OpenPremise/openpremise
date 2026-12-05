import grammar.OpsEach

/-! Examples of the named form for a decision for each group of a key (grammar/OpsEach.lean). No file of the tree
gives test vectors for the form, so these are inputs written for this file from the form's own sentences: a fold keyed on one stamp field
over a kind one of whose emitters wrote nothing; a gap ruled out of an earlier row by its identity; a group whose
first member is a gap and whose closing row is met by a known member; a null key value; and the inputs on which three
sentences fail as worded, or need the load's refusals. They are evidence that the definitions say what the theorems are
about, not certificates; each is evaluated by the kernel. -/

namespace Assure.Ops

open Assure.Vocab

/-- The row that names the form, with every column. Its `operation` is a placeholder: the form's own place in the
closed list of operators is not in this file, and `decideEach` reads only `rule_id`, `emit` and `unknown`. -/
def exEachRow (rid : String) : Row :=
  { rule_id := rid, profile := "p", schema_version := 1, phase := .explorationGrading, priority := 0,
    source_order := 0, input_kind := ["f9.case"], bindings := [], selector := [], operation := .orderedDecide,
    parameters := [], domain := none, cap := some 8, coverage_required := false, question := .other,
    unknown := .unread, refusal := none, scope := .scoped, emit := "f9.fold", evidence := [], order := [],
    literal_refs := [], policy_refs := [] }

/-- A member: an answer of the kind the fold reads, with its values; uncertain `missing_input` where not known. -/
def exMember (id : String) (st : Status) (vals : List (String × Value)) : Fact :=
  ⟨id, "f9.case", st, if st = .known then none else some .missingInput, none, [], "evaluator", vals⟩

/-- A `literal` predicate on a field. -/
def exLit (n v : String) : Predicate := ⟨.literal, ⟨n⟩, v, [], none⟩

/-- A table row: its predicates and its word. -/
def exPRow (ps : List Predicate) (w : String) : PrecedenceRow := ⟨0, ps, .selection, some w⟩

/-- A key field. -/
def exKey (n : String) : IdentityKey := ⟨⟨n⟩, .string⟩

/-- What the examples compare: each answer's id, status, word and note. -/
def exSummary (r : Relation) : List (String × Status × Option Value × Option Value) :=
  r.facts.map (fun a => (a.id, a.status, a.value? "word", a.value? "missing"))

/-- The expected list of a fold keyed on the stamp field `area`: two emitting rows. -/
def exExpectsM : List Expected := [⟨"r1", [("area", "m1")]⟩, ⟨"r2", [("area", "m2")]⟩]

/-- A table: a breach row on `word`, then a closing row with no predicate. -/
def exTable : PrecedenceTable := ⟨[exPRow [exLit "word" "fails"] "fails", exPRow [] "holds"]⟩

/-- A fold keyed on one stamp field over a kind one of whose emitters (`r2`) wrote nothing: the area with no member
still has its group, and it reads uncertain with `missing` naming `r2`. -/
example : exSummary (decideEach (exEachRow "fm")
    ⟨[exMember "r1:m:e1" .known [("area", .str "m1"), ("word", .str "holds"), ("missing", .null)]], .source⟩
    [exKey "area"] exTable ⟨[]⟩ exExpectsM 8) =
  [("fm:m:r1:m:e1", .known, some (.str "holds"), some .null),
   ("fm:e:m2", .uncertain, some .null, some (.str "r2"))] := by decide +kernel

/-- Over no facts at all the same fold still answers for both areas, each uncertain with its missing row, where no row
read its relation whole and empty (an entry of a row that did is set aside: grammar/OpsFoldPart.lean, `eachCaseE`). -/
example : exSummary (decideEach (exEachRow "fm") ⟨[], .source⟩ [exKey "area"] exTable ⟨[]⟩ exExpectsM 8) =
  [("fm:e:m1", .uncertain, some .null, some (.str "r1")),
   ("fm:e:m2", .uncertain, some .null, some (.str "r2"))] := by decide +kernel

/-- Two members, one known (m1, holds) and one a gap (m2): the breach row for m1 rules the gap out by its identity
(`area`), the closing row fires, and the answer is known `holds`. -/
def exGapRel : Relation :=
  ⟨[exMember "x:m:1" .known [("area", .str "m1"), ("word", .str "holds")],
    exMember "x:m:2" .uncertain [("area", .str "m2"), ("word", .null)]], .source⟩

example : exSummary (decideEach (exEachRow "fu") exGapRel []
    ⟨[exPRow [exLit "area" "m1", exLit "word" "fails"] "fails", exPRow [] "holds"]⟩ ⟨[]⟩ [] 8) =
  [("fu:m:x:m:1", .known, some (.str "holds"), some .null)] := by decide +kernel

/-- The same members where the breach row tests `word` alone: the gap is not ruled out (its word is null, so the row
reads unknown on it), the first row not ruled out is left open, and the answer is uncertain with a null word. -/
example : exSummary (decideEach (exEachRow "fu") exGapRel [] exTable ⟨[]⟩ [] 8) =
  [("fu:m:x:m:1", .uncertain, some .null, some .null)] := by decide +kernel

/-- A group whose first member is a gap and whose closing row is met by a known member: the closing row's witness is
the gap, the member the answer rests on is the first known member, and the answer is known. -/
def exGapFirst : List Fact :=
  [exMember "y:m:2" .uncertain [("area", .str "m2"), ("word", .null)],
   exMember "y:m:1" .known [("area", .str "m1"), ("word", .str "holds")]]

example : (exPRow [] "holds").witness exGapFirst = exGapFirst.head? ∧
    restsOn (exPRow [] "holds") exGapFirst = exGapFirst[1]? ∧
    exSummary (decideEach (exEachRow "fu") ⟨exGapFirst, .source⟩ []
      ⟨[exPRow [exLit "area" "m9"] "fails", exPRow [] "holds"]⟩ ⟨[]⟩ [] 8) =
    [("fu:m:y:m:2", .known, some (.str "holds"), some .null)] := by decide +kernel

/-- A null key value: a fold keyed on the value `endpoint`; the member whose endpoint is null forms its own group,
whose answer is uncertain `missing_input`, its key copy null. -/
def exNullKey : Relation :=
  ⟨[exMember "z:m:1" .known [("endpoint", .str "/a"), ("word", .str "holds")],
    exMember "z:m:2" .known [("endpoint", .null), ("word", .str "holds")]], .source⟩

example : (decideEach (exEachRow "fe") exNullKey [exKey "endpoint"] exTable ⟨[]⟩ [] 8).facts.map
    (fun a => (a.id, a.status, a.reason, a.value? "endpoint")) =
  [("fe:m:z:m:1", .known, none, some (.str "/a")),
   ("fe:m:z:m:2", .uncertain, some .missingInput, some .null)] := by decide +kernel

/-- The cap: two groups over a cap of one give the one over-cap fact and nothing else. -/
example : (decideEach (exEachRow "fe") exNullKey [exKey "endpoint"] exTable ⟨[]⟩ [] 1).facts.map
    (fun a => (a.id, a.status, a.reason, a.evidence.length)) =
  [("fe:b", .uncertain, some .boundExhausted, 0)] := by decide +kernel

/-- WHERE THE `expects` SENTENCE FAILS AS WORDED ("else it is uncertain and its `missing` is the first unmatched
entry's `rule_id`"): a fold keyed on a value; the member's key value is null, and `r2` has no answer. Case 1 applies
before case 2, so the answer's note is null, not `r2`. -/
example : exSummary (decideEach (exEachRow "fe")
    ⟨[exMember "w:m:1" .known [("endpoint", .null), ("area", .str "m1"), ("word", .str "holds")]], .source⟩
    [exKey "endpoint"] exTable ⟨[]⟩ exExpectsM 8) =
  [("fe:m:w:m:1", .uncertain, some .null, some .null)] ∧
  firstUnmatched exExpectsM ((groupsOf
    ⟨[exMember "w:m:1" .known [("endpoint", .null), ("area", .str "m1"), ("word", .str "holds")]], .source⟩
    [exKey "endpoint"] exExpectsM).headD ⟨[], [], none, []⟩) = some ⟨"r2", [("area", "m2")]⟩ := by
  decide +kernel

/-- WHERE `decideEach_writes_no_new_value` FAILS AS WORDED ("every operand of every answer is a key value of a member
of its group"): a fold keyed on a value and a stamp field; the group (/a, m2) has no member, and its answer copies
the endpoint `/a` from the first member of its outer group. -/
example : (decideEach (exEachRow "fx")
    ⟨[exMember "v:m:1" .known [("endpoint", .str "/a"), ("area", .str "m1"), ("word", .str "holds")]], .source⟩
    [exKey "endpoint", exKey "area"] exTable ⟨[]⟩ exExpectsM 8).facts.map
    (fun a => (a.id, a.evidence.length, a.value? "endpoint")) =
  [("fx:m:v:m:1", 1, some (.str "/a")), ("fx:e:m2:v:m:1", 0, some (.str "/a"))] := by decide +kernel

/-- WHY `decideEach_writes_no_new_value` IS STATED FOR MEMBERS THE ENTRY ADMITS: the grouping agrees by rendering, so
a member whose endpoint is the integer 1 and one whose endpoint is the text "1" sit in one outer group; both answers
copy the integer 1 from its first member, and the second member carries the text "1". The theorem's condition is
there for this: over members the entry admits, one operand of one kind has one type, and the outer group's key value
is one value. -/
example :
    (outerGroups ⟨[exMember "k:m:1" .known [("endpoint", .int 1), ("area", .str "m1"), ("word", .str "holds")],
      exMember "k:m:2" .known [("endpoint", .str "1"), ("area", .str "m1"), ("word", .str "holds")]], .source⟩
      [exKey "endpoint", exKey "area"] exExpectsM).length = 1 ∧
    (decideEach (exEachRow "fk")
      ⟨[exMember "k:m:1" .known [("endpoint", .int 1), ("area", .str "m1"), ("word", .str "holds")],
        exMember "k:m:2" .known [("endpoint", .str "1"), ("area", .str "m1"), ("word", .str "holds")]], .source⟩
      [exKey "endpoint", exKey "area"] exTable ⟨[]⟩ exExpectsM 8).facts.map
      (fun a => (a.id, a.value? "endpoint")) =
    [("fk:m:k:m:1", some (.int 1)), ("fk:e:m2:k:m:1", some (.int 1))] := by decide +kernel

/-- WHY `known_rests_on_known` STANDS ON THE TABLE READING NO NOTE: a later row tests
the note `missing`; on the gap it reads no by that note, not by an identity operand, and the answer is known. The load
must refuse such a row; the model states the sentence of tables that read no note. -/
example : exSummary (decideEach (exEachRow "ff")
    ⟨[exMember "u:m:1" .known [("word", .str "holds"), ("missing", .null)],
      exMember "u:m:2" .uncertain [("word", .null), ("missing", .str "r9")]], .source⟩ []
    ⟨[exPRow [exLit "missing" "r2", exLit "word" "fails"] "fails", exPRow [exLit "word" "holds"] "holds"]⟩ ⟨[]⟩ [] 8) =
  [("ff:m:u:m:1", .known, some (.str "holds"), some .null)] := by decide +kernel

/-- WHY THE LOAD MUST REFUSE TWO ROWS WITH ONE WHOLE STAMP: `r17` stamps as `r13`
does and wrote nothing; `r13`'s answer matches `r17`'s entry, and the answer is known. The model matches by stamp;
the uniqueness of a whole stamp is the load's. -/
example : exSummary (decideEach (exEachRow "fo")
    ⟨[exMember "r13:m:e1" .known [("area", .str "m4"), ("word", .str "holds")]], .source⟩ []
    exTable ⟨[]⟩ [⟨"r13", [("area", "m4")]⟩, ⟨"r17", [("area", "m4")]⟩] 8) =
  [("fo:m:r13:m:e1", .known, some (.str "holds"), some .null)] := by decide +kernel

end Assure.Ops
