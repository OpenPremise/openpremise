import grammar.OpsCoverExtent
import grammar.OpsEach

/-! Examples of the cover's read of a gap's extent (grammar/OpsCover.lean, grammar/OpsCoverExtent.lean) and of the
decision for each group beside the fact a gap names (grammar/OpsEach.lean). No file of the tree gives test vectors for
them, so these are inputs written for this file from the rule's own sentences: a document of routes, one of each
shape the rule names; rows of the fourteenth operator that read the routes as their relation, with no key or keyed
on one field; folds of the fourteenth operator over their answers; a row of the fifth and one of the twelfth; and
gaps of each shape. The right side of each statement is the expected outcome, written from the rule before Lean
decided it. They are evidence that the definitions say what the theorems are about, not certificates; each is
decided by the kernel. -/

namespace Assure.Ops.Cover

open Assure.Vocab

/-- A fact of the document: its id, kind, status and values. -/
def exFact (id kind : String) (st : Status) (vals : List (String × Value)) : Fact :=
  ⟨id, kind, st, if st = .known then none else some .missingInput, none, [], "reader", vals⟩

/-- The document: a route that is not known, its path written and its guard null; a known route with every value
written; a known route with a null guard; a known fact of another kind; and a route that is not known with its path
null. -/
def exDoc : List Fact :=
  [exFact "r1" "x.route" .uncertain [("path", .str "/a"), ("guard", .null)],
   exFact "r2" "x.route" .known [("path", .str "/b"), ("guard", .str "login")],
   exFact "r3" "x.route" .known [("path", .str "/c"), ("guard", .null)],
   exFact "m1" "x.module" .uncertain [("name", .str "app")],
   exFact "r4" "x.route" .uncertain [("path", .null), ("guard", .str "login")]]

/-- The same document with a second fact of the id `r1`. -/
def exDocTwice : List Fact := exDoc ++ [exFact "r1" "x.route" .uncertain [("path", .str "/d"), ("guard", .null)]]

/-- A gap at the extent of one fact over the routes, naming an id. -/
def exGap (id : String) : Gap := ⟨"x.route", "fact", some id⟩

/-- A row of the fourteenth operator that reads the routes as its relation, with no key. -/
def exRow : CRow := { reads := ["x.route"], emit := "x.answer", op := 14, rel := "x.route" }

/-- The same row keyed on the field `path`, and keyed on the field `guard`. -/
def exRowPath : CRow := { exRow with key := ["path"] }
def exRowGuard : CRow := { exRow with key := ["guard"] }

/-- A fold: a row of the fourteenth operator over the answers, with no key; and one keyed on the field `for`. -/
def exFold : CRow := { reads := ["x.answer"], emit := "x.fold", op := 14, rel := "x.answer" }
def exFoldFor : CRow := { exFold with key := ["for"] }

/-- A row of the fifth operator over the answers. -/
def exGroup : CRow := { reads := ["x.answer"], emit := "x.group", op := 5, rel := "x.answer" }

/-- A row of the twelfth operator that reads the routes. -/
def exDecide : CRow := { reads := ["x.route"], emit := "x.decision", op := 12, rel := "x.route" }

/-- An answer of the row over the routes that is not known: with its field `for` written, or null. -/
def exAnsFor : Fact := exFact "a1" "x.answer" .uncertain [("for", .str "routes"), ("word", .null)]
def exAnsNoFor : Fact := exFact "a1" "x.answer" .uncertain [("for", .null), ("word", .null)]

/-- The answers each row writes when it runs: the row over the routes writes the one answer given. -/
def exAnswers (a : Fact) (r : CRow) : List Fact := if r.emit = "x.answer" then [a] else []

/-- The run over a document, no row withheld: each row's outcome named by its emit kind where it runs. -/
def exRunA (a : Fact) (doc : List Fact) (gaps : List Gap) (rows : List CRow) : List (Option String) :=
  ((runDoc doc gaps (fun _ => false) (exAnswers a) rows).zip rows).map (fun p => p.1.map (fun _ => p.2.emit))

/-- The run with the answer whose `for` is written. -/
def exRun (doc : List Fact) (gaps : List Gap) (rows : List CRow) : List (Option String) := exRunA exAnsFor doc gaps rows

/-- The gaps' test of a row over a document, before any kind is reached. -/
def exCovers (doc : List Fact) (gaps : List Gap) (r : CRow) : Bool := docGapCovers doc gaps [] [] r

/-! ## The examples asked -/

/-- A keyed row whose key is null on the named fact: COVERED, and the fold above it with it (R2 (c)). -/
theorem ex_key_null_on_named_covered :
    exCovers exDoc [exGap "r1"] exRowGuard = true ∧
    exRun exDoc [exGap "r1"] [exRowGuard, exFold] = [none, none] := by decide +kernel

/-- A row with no key: it RUNS (R2 (c) met), and the fold with no key above it runs (R4's list, its key test met). -/
theorem ex_no_key_runs :
    exCovers exDoc [exGap "r1"] exRow = false ∧
    exRun exDoc [exGap "r1"] [exRow, exFold] = [some "x.answer", some "x.fold"] := by decide +kernel

/-- The table of the groups: a breach line on `word`, then a closing line with no test. -/
def exTable : PrecedenceTable :=
  ⟨[⟨0, [⟨.literal, ⟨"word"⟩, "fails", [], none⟩], .selection, some "fails"⟩, ⟨0, [], .selection, some "holds"⟩]⟩

/-- A row of the fourteenth operator, as the decision for each group reads it. -/
def exEachRow : Row :=
  { rule_id := "fr", profile := "p", schema_version := 1, phase := .explorationGrading, priority := 0,
    source_order := 0, input_kind := ["x.route"], bindings := [], selector := [], operation := .orderedDecide,
    parameters := [], domain := none, cap := some 8, coverage_required := false, question := .other,
    unknown := .unread, refusal := none, scope := .scoped, emit := "x.answer", evidence := [], order := [],
    literal_refs := [], policy_refs := [] }

/-- The named fact as a member of the group: not known, its word null. -/
def exNamed : Fact := exFact "r1" "x.route" .uncertain [("path", .str "/a"), ("word", .null)]

/-- Each group's answer, its status and word, of the row with no key over the members given. -/
def exDecideGroup (members : List Fact) : List (Status × Option Value) :=
  (decideEach exEachRow ⟨members, .source⟩ [] exTable ⟨[]⟩ [] 8).facts.map (fun a => (a.status, a.value? "word"))

/-- A group that holds the named fact and a known breach: the breach decides, KNOWN, at the first line's word. -/
theorem ex_group_named_and_breach :
    exDecideGroup [exNamed, exFact "r5" "x.route" .known [("path", .str "/e"), ("word", .str "fails")]] =
      [(.known, some (.str "fails"))] := by decide +kernel

/-- A group that holds the named fact and no known breach: NOT KNOWN, its word null; it never holds. -/
theorem ex_group_named_no_breach :
    exDecideGroup [exNamed, exFact "r6" "x.route" .known [("path", .str "/f"), ("word", .str "holds")]] =
      [(.uncertain, some .null)] := by decide +kernel

/-- Two one-fact gaps over the kind, of which one fails R2 (c): the row keyed on `path` is left by the gap naming
`r1` (its path written) and not by the one naming `r4` (its path null), so it is COVERED (R2 (d)). -/
theorem ex_two_gaps_one_fails :
    exRun exDoc [exGap "r1"] [exRowPath, exFold] = [some "x.answer", some "x.fold"] ∧
    exRun exDoc [exGap "r1", exGap "r4"] [exRowPath, exFold] = [none, none] := by decide +kernel

/-- A row of a listed operator keyed on a field that is null on a not-known answer it reads: COVERED (R4); where the
field is written on it, the row runs. -/
theorem ex_listed_key_null_on_unknown_answer :
    exRunA exAnsNoFor exDoc [exGap "r1"] [exRow, exFoldFor] = [some "x.answer", none] ∧
    exRunA exAnsFor exDoc [exGap "r1"] [exRow, exFoldFor] = [some "x.answer", some "x.fold"] := by decide +kernel

/-! ## The other shapes and operators -/

/-- A row of the fifth operator over the answers of a row of R2 is off the list: COVERED as at the base (R4). -/
theorem ex_unlisted_above_r2_covered :
    exRun exDoc [exGap "r1"] [exRow, exGroup] = [some "x.answer", none] := by decide +kernel

/-- A row of the twelfth operator is covered by the gap that leaves the row with no key; that row runs beside it. -/
theorem ex_decide_covered :
    exCovers exDoc [exGap "r1"] exDecide = true ∧
    exRun exDoc [exGap "r1"] [exDecide, exRow, exFold] = [none, some "x.answer", some "x.fold"] := by decide +kernel

/-- A row of the fourteenth operator over the modules that binds the routes. -/
def exRowBinds : CRow :=
  { reads := ["x.module", "x.route"], emit := "x.answer", op := 14, rel := "x.module", binds := ["x.route"] }

/-- A row that reads the routes through a binding is no row of R2: COVERED. -/
theorem ex_binding_covered :
    exRun exDoc [exGap "r1"] [exRowBinds] = [none] := by decide +kernel

/-- A gap at the extent of one fact that names a fact that is not known: not kind-wide; the row with no key runs. -/
theorem ex_fact_not_known :
    kindWide exDoc (exGap "r1") = false ∧
    exRun exDoc [exGap "r1"] [exRow, exFold] = [some "x.answer", some "x.fold"] := by decide +kernel

/-- One that names no fact covers the row: it is not run, nor the row that reads it. -/
theorem ex_fact_names_none :
    kindWide exDoc ⟨"x.route", "fact", none⟩ = true ∧
    exRun exDoc [⟨"x.route", "fact", none⟩] [exRow, exFold] = [none, none] := by decide +kernel

/-- A gap at a wider extent covers the row, though it names the fact that is not known. -/
theorem ex_wider_extent :
    kindWide exDoc ⟨"x.route", "module", some "r1"⟩ = true ∧
    exRun exDoc [⟨"x.route", "module", some "r1"⟩] [exRow, exFold] = [none, none] := by decide +kernel

/-- Naming a known fact with a null on one value: not kind-wide; the row with no key runs. -/
theorem ex_fact_known_with_null :
    kindWide exDoc (exGap "r3") = false ∧
    exRun exDoc [exGap "r3"] [exRow, exFold] = [some "x.answer", some "x.fold"] := by decide +kernel

/-- Naming a known fact with every value written, an id no fact has, an id two facts have, a fact of another kind:
each kind-wide, the row covered. -/
theorem ex_fact_kind_wide_shapes :
    exRun exDoc [exGap "r2"] [exRow, exFold] = [none, none] ∧
    exRun exDoc [exGap "r9"] [exRow, exFold] = [none, none] ∧
    exRun exDocTwice [exGap "r1"] [exRow, exFold] = [none, none] ∧
    exRun exDoc [⟨"x.route", "fact", some "m1"⟩] [exRow, exFold] = [none, none] := by decide +kernel

/-- Two gaps, one not kind-wide and one kind-wide: the kind-wide one covers. -/
theorem ex_two_gaps :
    exRun exDoc [exGap "r1", ⟨"x.route", "file", none⟩] [exRow, exFold] = [none, none] := by decide +kernel

/-! ## Revision 7: a key that holds a field the withholding writes (written before Lean decided any of them) -/

/-- The row over the routes keyed on the fixed field `status`, on `reason`, and on `id`. -/
def exRowStatus : CRow := { exRow with key := ["status"] }
def exRowReason : CRow := { exRow with key := ["reason"] }
def exRowId : CRow := { exRow with key := ["id"] }

/-- A fold keyed on the fixed field `status`. -/
def exFoldStatus : CRow := { exFold with key := ["status"] }

/-- A known answer of the row over the routes. -/
def exAnsKnown : Fact := exFact "a1" "x.answer" .known [("for", .str "routes"), ("word", .str "holds")]

/-- R2 (c), revision 7: a row keyed on `status` or on `reason` is COVERED by the gap naming `r1`, though both are
written on `r1` (it is not known, its reason written), and the fold above it with it; keyed on `id`, the row is
left uncovered, `id` being met as any written field. -/
theorem ex_key_on_withheld_field_covered :
    exCovers exDoc [exGap "r1"] exRowStatus = true ∧
    exCovers exDoc [exGap "r1"] exRowReason = true ∧
    exRun exDoc [exGap "r1"] [exRowStatus, exFold] = [none, none] ∧
    exCovers exDoc [exGap "r1"] exRowId = false := by decide +kernel

/-- R4, revision 7: a fold keyed on `status` above a row of R2 is COVERED, beside an answer that is not known and
beside a known one alike. -/
theorem ex_fold_on_withheld_field_covered :
    exRunA exAnsFor exDoc [exGap "r1"] [exRow, exFoldStatus] = [some "x.answer", none] ∧
    exRunA exAnsKnown exDoc [exGap "r1"] [exRow, exFoldStatus] = [some "x.answer", none] := by decide +kernel

/-- R4's test is not met by default: with the fifth put on the list, a row of it whose key the cover does not read
is not cut (covered); the fold with no key is. -/
theorem ex_unkeyed_listed_not_cut :
    chainCutOn [14, 5] factView [] exGroup = false ∧
    chainCutOn [14, 5] factView [] exFold = true := by decide +kernel

end Assure.Ops.Cover
