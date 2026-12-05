import profiles.RuleSet
import profiles.RuleSetCopy
import profiles.RuleSetCount
import profiles.ModelWordProfiles
import profiles.GapAdmissionFiles

/-! One entry of the table of profiles/ModelWordTable.lean, and everything that table says of ONE entry: the
structure (`Entry`, with the entry's decided words), the ids an entry's own rules stamp (`stampedIds`, `idsOf`), the
closed check every entry of
the table passes (`RowNamesOne`, `inOwn`, `EntryOk`, each decided from the entry), the two lemmas about one entry
(`answer_row_is_own`, `own_rows_in_run`), the closed line on an entry's lookups (`LookupLines`) with the lemma that
ties it to a row's read under a copy's name (`LookupLines.copy_read`), the one predicate of a row that gathers the
per-row lines (`RowLines`) with its lift to the run (`rowLines_run`), and the one proposition that gathers the lines
the table proves of every entry (`EntryLines`).

WHY IT STANDS IN A FILE OF ITS OWN: so that later entries can be built side by side, each in a file of its own that
imports this one and proves its own `EntryLines`, while profiles/ModelWordTable.lean only lists them. Nothing here
names an entry of the table.

THE KIND OF AN ANSWER IS THE ENTRY'S OWN (`Entry.answer`): it is not typed once for every entry, because each
profile answers with a kind of its own (the first profile `pda.obligation`; the tree's group folders write
`poa.obligation`, `mya.obligation`, `hoa.obligation`, `stdhttpa.obligation` and `fastapia.obligation`). Every
definition and lemma here that speaks of the answer kind speaks of the entry's own. An entry's `answer` is its
profile's answer kind taken by name from profiles/ModelWordProfiles.lean, which this file imports so that every
entry's file has the profiles' constants.

NOT ESTABLISHED HERE: anything of the table (its ids, its function or its theorems: profiles/ModelWordTable.lean);
that an entry's `run` is the scheduler model's schedule of its printed terms (profiles/ModelWordScheduled.lean);
that an entry's `empties` equal the `empty` members of its group's `KINDS.maker.json` files unless the entry binds
`empties` to the `empties` term printed by tools/profile_rules_lean.py via profiles/RULE-TERMS-WIDE.json (see
profiles/RuleSetEmpty.lean for what `EmptyDecl.DeclaredIn` does not hold to `check_empty`); that an entry's
`listedKinds` equal the non-source maker kinds of its group's `KINDS.maker.json` files unless the entry binds
`listedKinds` to the `listedKinds` term printed by tools/profile_rules_lean.py via profiles/RULE-TERMS-WIDE.json
(`CountLines.listed` holds every `WordCount.inListed` to `listedKinds`; see profiles/RuleSetCount.lean); and anything
of a run. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-! ## An entry and its ids -/

/-- AN ENTRY OF THE TABLE: the rule set the model runs, in the order it runs it (`run`); the entry's own printed
term (`own`), the rows whose stamped ids the entry answers for; the member lookups, every lookup its terms declare
(`lookups`: memberships, copies and counts, in declared order; its copies in the two forms the model carries,
`Entry.copies`, are computed from it and never typed), and the kinds' declarations, gap kinds and cap the model's run
is taken at. Its answer kind (`answer`) is the kind of the fact that carries a
requirement's id under `obligation` and its word under `word` (profiles/FactsWord.lean, `AnswersFor`), for this
entry: it is the entry's own, as each profile answers with a kind of its own. Its decided words (`decided`) are
the words of its profile that the table's word may be: its holds words and its disproven words
(profiles/ModelWordProfiles.lean), joined by name. Its `emptyKinds` are the kinds the printed terms report as declaring
`empty`, and `empties` are their `EmptyDecl` records (profiles/RuleSetEmpty.lean), both defaulting to `[]` for entries
whose terms declare no `empty`. Its `listedKinds` are the maker kinds whose `listing` is `document` or `declared`
(printed by tools/profile_rules_lean.py for groups in profiles/RULE-TERMS-WIDE.json), and `counts` are its zero-key
count records (profiles/RuleSetCount.lean), both defaulting to `[]` for entries with no zero-key count. No id stands
in an entry: an entry's
ids are computed from `own` (`idsOf`). That the rows of `own` are rows of `run` is no part of the structure: it is
proved of every entry of the table (`entries_own`). -/
structure Entry where
  run : List EachRule
  own : List EachRule
  members : List Member
  lookups : List Lookup
  decls : List KindDecl
  gaps : List GapKind
  cap : Nat
  answer : String
  decided : List String
  emptyKinds : List String := []
  empties : List EmptyDecl := []
  listedKinds : List String := []
  counts : List WordCount := []

/-- The ordered kind files of the loader for each registered answer kind. An unknown
answer kind has no files and the byte-level evaluator refuses it. -/
def Entry.files (e : Entry) : GapAdmission.Files :=
  match e.answer with
  | "pda.obligation" => GapAdmission.Declarations.PgDeclared
  | "mya.obligation" => GapAdmission.Declarations.MysqlDeclared
  | "hoa.obligation" => GapAdmission.Declarations.HttpObserved
  | "fastapia.obligation" => GapAdmission.Declarations.PythonFastapi
  | "djangoa.obligation" | "djangoa.second_factor_obligation"
  | "djangoa.signout_obligation" | "djangoa.ident5_obligation"
  | "djangoa.principal_read" | "djangoa.chain10_obligation"
  | "djangoa.opt11_obligation" | "djangoa.role_obligation"
  | "djangoa.token_obligation" => GapAdmission.Declarations.PythonDjango
  | "flaska.obligation" | "flaska.second_factor_obligation"
  | "flaska.signout_obligation" | "flaska.auth5_obligation"
  | "flaska.bearer_obligation" | "flaska.principal_read"
  | "flaska.ident8_obligation" => GapAdmission.Declarations.PythonFlask
  | "stdhttpa.obligation" | "stdhttpa.selected_entry" => GapAdmission.Declarations.PythonStdlibHttp
  | "poa.obligation" => GapAdmission.Declarations.PgObserved
  | "nextjsa.guard" => GapAdmission.Declarations.JavascriptNextjs
  | "expressa.guard" => GapAdmission.Declarations.JavascriptExpress
  | _ => []

/-- THE IDS A RULE STAMPS: the literals the rule's stamp gives the field named `obligation`, in the stamp's order.
An entry of a stamp (grammar/Ops.lean, `FieldMapEntry`) is taken where its field's name is `obligation` and it
carries a literal. The operator model takes a stamp's entries that carry a literal in the same way
(grammar/OpsEach.lean, `stampValues`). -/
def stampedIds (r : EachRule) : List String :=
  r.stamp.entries.filterMap
    (fun (en : FieldMapEntry) => if en.out.name = "obligation" then en.literal else none)

/-- THE IDS OF AN ENTRY, COMPUTED FROM ITS OWN RULES: the ids stamped by the rules of `own` whose row emits the
entry's own answer kind, in the rules' order. -/
def idsOf (e : Entry) : List String :=
  (e.own.filter (fun (r : EachRule) => r.row.emit == e.answer)).flatMap stampedIds

/-! ## The check every entry passes -/

/-- A ROW NAMES ITS ANSWER BY ONE LITERAL: the row's stamp has exactly one entry whose field is named `obligation`;
every entry of the stamp whose field is named `obligation` carries a literal and no `from_field`; and no key of the
row is named `obligation`. The check is read against the operator model's own building of an answer
(grammar/OpsEach.lean, `answerOf`): an answer's values are the copied keys (the key's fields that are no stamp
fields and no reserved names, `copiedKeys`), then the stamp's literal entries (`stampValues`), then `word` and
`missing`. So `obligation` can stand in an answer from a stamp literal or from a key of that name, and a row that
passes has the one stamp literal and no such key. -/
def RowNamesOne (r : EachRule) : Prop :=
  (r.stamp.entries.filter (fun (en : FieldMapEntry) => en.out.name == "obligation")).length = 1 ∧
    (∀ en ∈ r.stamp.entries, en.out.name = "obligation" →
      en.literal.isSome = true ∧ en.from_field.isNone = true) ∧
    ∀ ik ∈ r.keys, ik.field.name ≠ "obligation"

/-- Whether a row names its answer by one literal is decided from the row. -/
instance instDecidableRowNamesOne (r : EachRule) : Decidable (RowNamesOne r) :=
  inferInstanceAs (Decidable (
    (r.stamp.entries.filter (fun (en : FieldMapEntry) => en.out.name == "obligation")).length = 1 ∧
      (∀ en ∈ r.stamp.entries, en.out.name = "obligation" →
        en.literal.isSome = true ∧ en.from_field.isNone = true) ∧
      ∀ ik ∈ r.keys, ik.field.name ≠ "obligation"))

/-- A row bears the rule id of a row of an entry's `own`. Rows are compared by their rule id: a rule has no decided
equality. -/
def inOwn (e : Entry) (r : EachRule) : Bool :=
  (e.own.map (fun (a : EachRule) => a.row.rule_id)).contains r.row.rule_id

/-- AN ENTRY PASSES THE CHECK where (A) every row of its run that emits the entry's own answer kind names its
answer by one literal (`RowNamesOne`); (B) every row of its run that emits the entry's own answer kind and stamps
an id the entry answers for (an id of `idsOf`) bears the rule id of a row of `own` (`inOwn`); and (C) the rule ids
of its run hold no repeat. -/
def EntryOk (e : Entry) : Prop :=
  (∀ r ∈ e.run, r.row.emit = e.answer → RowNamesOne r) ∧
    (∀ r ∈ e.run, r.row.emit = e.answer → ∀ req ∈ stampedIds r, req ∈ idsOf e → inOwn e r = true) ∧
    (e.run.map (fun (r : EachRule) => r.row.rule_id)).Nodup

/-- Whether an entry passes the check is decided from the entry. -/
instance instDecidableEntryOk (e : Entry) : Decidable (EntryOk e) :=
  inferInstanceAs (Decidable (
    (∀ r ∈ e.run, r.row.emit = e.answer → RowNamesOne r) ∧
      (∀ r ∈ e.run, r.row.emit = e.answer → ∀ req ∈ stampedIds r, req ∈ idsOf e → inOwn e r = true) ∧
      (e.run.map (fun (r : EachRule) => r.row.rule_id)).Nodup))

/-- THE ROWS OF AN ENTRY'S RUN THAT WRITE AN ANSWER AND STAMP ONE OF THE ENTRY'S IDS ARE ROWS OF `own`: for an entry
that passes the check and whose own rows are the rows of its run that bear their rule ids, a row of its run that
emits the entry's own answer kind, and an id the entry answers for that the row stamps, the row is a row of
`own`. -/
theorem answer_row_is_own {e : Entry} (hok : EntryOk e) (hown : e.run.filter (inOwn e) = e.own)
    {r : EachRule} (hr : r ∈ e.run) (hemit : r.row.emit = e.answer) {req : String} (hid : req ∈ idsOf e)
    (hstamp : req ∈ stampedIds r) : r ∈ e.own := by
  unfold EntryOk at hok
  have hin : inOwn e r = true := hok.2.1 r hr hemit req hstamp hid
  have hf : r ∈ e.run.filter (inOwn e) := List.mem_filter.mpr ⟨hr, hin⟩
  rw [hown] at hf
  exact hf

/-- EVERY ROW OF `own` IS A ROW OF THE RUN: for an entry whose own rows are the rows of its run that bear their
rule ids, a row of `own` is a row of `run`. -/
theorem own_rows_in_run {e : Entry} (hown : e.run.filter (inOwn e) = e.own) {r : EachRule} (hr : r ∈ e.own) :
    r ∈ e.run := by
  have hf : r ∈ e.run.filter (inOwn e) := by
    rw [hown]
    exact hr
  exact (List.mem_filter.mp hf).1

/-! ## The lookups of an entry -/

/-- THE COPIES OF AN ENTRY, computed from its lookups: those in the two forms the model carries
(profiles/RuleSetCopy.lean, `wordCopies`), in declared order. Never typed. -/
def Entry.copies (e : Entry) : List WordCopy :=
  wordCopies e.lookups

/-- The operand names of a kind's declarations among those handed in, every declaration of the kind, in order. -/
def operandNames (decls : List KindDecl) (kind : String) : List String :=
  (decls.filter (fun d => d.kind == kind)).flatMap (fun d => d.operands.map (fun o => o.name))

/-- THE NAMES A ROW KEYS ON, on the facts of its relation: the fields of its keys, in order. -/
def keyNames (r : EachRule) : List String :=
  r.keys.map (fun k => k.field.name)

/-- THE NAMES A ROW TESTS on the facts of its relation, its keys apart (`keyNames`): the field of every test of its
table's rows, then the fields its expected entries stamp, in that order. -/
def readNames (r : EachRule) : List String :=
  r.table.rows.flatMap (fun pr => pr.«when».map (fun p => p.field.name)) ++
    r.expects.flatMap (fun x => x.stamp.map (fun p => p.1))

/-- The operand names a row may key on at a kind's FIRST declaration among those handed in, as the kernel's load
reads the relation's kind at its first declaration: every operand of it that is no note, in order; none where the
kind is not declared. -/
def keyOperandNames (decls : List KindDecl) (kind : String) : List String :=
  match decls.find? (fun d => d.kind == kind) with
  | some k => (k.operands.filter (fun o => o.sort != .note)).map (fun o => o.name)
  | none => []

/-- A NAME A ROW MAY KEY ON, on the facts of its relation's kind: a fixed name or an operand of that kind that is no
note (`keyOperandNames`), never a lookup's name, and never `id` where a row of the entry's run emits that kind, as the
kernel's load refuses a key that is no reserved name and no operand of the relation's kind, a note's, and `id` on a
kind the evaluator writes. The native evaluator checks these restrictions during rule admission. -/
def KeyTaken (e : Entry) (kind n : String) : Prop :=
  (n ∈ fixedNames ∨ n ∈ keyOperandNames e.decls kind) ∧ (n = "id" → ∀ r ∈ e.run, r.row.emit ≠ kind)

/-- Whether a row may key on a name is decided from the entry. -/
instance instDecidableKeyTaken (e : Entry) (kind n : String) : Decidable (KeyTaken e kind n) :=
  inferInstanceAs (Decidable (
    (n ∈ fixedNames ∨ n ∈ keyOperandNames e.decls kind) ∧ (n = "id" → ∀ r ∈ e.run, r.row.emit ≠ kind)))

/-- A NAME A ROW TESTS IS WRITTEN on the facts of its relation's kind: it is a fixed name, an operand name of a
declaration of that kind, or the name of a lookup that kind asks, a lookup's name being taken for a table's test and a
stamp alone and never for a key (`KeyTaken`), and the kernel's load refusing tests this takes (a reserved name, a
note, what the values code's check of a predicate refuses: profiles/RuleSetCopy.lean, the not-held list, 8). -/
def NameWritten (e : Entry) (kind n : String) : Prop :=
  n ∈ fixedNames ∨ n ∈ operandNames e.decls kind ∨ n ∈ lookupNames e.lookups kind

/-- Whether a name a row reads is written on its relation's facts is decided from the entry. -/
instance instDecidableNameWritten (e : Entry) (kind n : String) : Decidable (NameWritten e kind n) :=
  inferInstanceAs (Decidable (n ∈ fixedNames ∨ n ∈ operandNames e.decls kind ∨ n ∈ lookupNames e.lookups kind))

/-- THE CLOSED LINE ON AN ENTRY'S LOOKUPS, seven lines, each decided from the entry:
- `carried`: every lookup is one the model carries (`Lookup.Carried`): a membership keyed on literals, non-lookup
  operands, or earlier carried depth-1 copies of its asker; a depth-1 copy in one of the two forms; or a zero-key
  count;
- `members`: the member lookups are the memberships of the lookups, in order;
- `declared`: every copy is declared in the kinds' declarations (`WordCopy.DeclaredIn`);
- `names`: two lookups of one asker under one name are ONE lookup;
- `unasked`: no lookup is asked by, or looks in, a kind a row of the run emits; the line reads the kinds the run's
  rows emit, and the kernel's load reads a kind's declared writer, in the form profiles/RuleSetCopy.lean's not-held
  list names (9);
- `reads`: every name a row of the run keys on is taken for a key (`KeyTaken`: a fixed name or an operand of its
  relation's kind that is no note, never a lookup's name, and never `id` on a kind a row of the run emits), and every
  name it tests is written on its relation's facts (`NameWritten`): THE HOLE ITSELF, a row that tests a field no
  declaration, fixed name or lookup of its relation's kind writes, or keys on a copy; the kernel's load refuses keys
  the line takes, and tests, in the forms profiles/RuleSetCopy.lean's not-held list names (7 and 8);
- `memberCopyKeys`: every earlier-copy key pair of every member lookup is declared and type-fit against the kinds'
  declarations (`Member.CopyKeysDeclaredIn`), defaulted by `decide`;
if it were absent and an entry were listed, the model could run rows that test a field only a lookup writes while the
model writes no such field, so the program would be silent or wrong where the kernel decides and nothing would
refuse to compile. -/
structure LookupLines (e : Entry) : Prop where
  carried : ∀ l ∈ e.lookups, l.Carried e.lookups
  members : memberships e.lookups = e.members
  declared : ∀ c ∈ e.copies, c.DeclaredIn e.decls
  names : ∀ l ∈ e.lookups, ∀ l' ∈ e.lookups, l.asker = l'.asker → l.name = l'.name → l = l'
  unasked : ∀ l ∈ e.lookups, ∀ r ∈ e.run, l.asker ≠ r.row.emit ∧ l.inKind ≠ r.row.emit
  reads : ∀ r ∈ e.run,
    (∀ n ∈ keyNames r, KeyTaken e r.relation n) ∧ ∀ n ∈ readNames r, NameWritten e r.relation n
  memberCopyKeys : ∀ m ∈ e.members, m.CopyKeysDeclaredIn e.lookups e.decls := by decide

/-- A copy of an entry is read off a declared copy of its lookups in one of the two carried forms. -/
theorem mem_copies {e : Entry} {c : WordCopy} (hc : c ∈ e.copies) :
    ∃ cc : Copy, Lookup.copy cc ∈ e.lookups ∧ cc.wordCopy? = some c := by
  obtain ⟨l, hl, hf⟩ := List.mem_filterMap.mp hc
  cases l with
  | member m => exact absurd hf (by simp)
  | copy cc => exact ⟨cc, hl, hf⟩
  | count k => exact absurd hf (by simp)

/-- A copy in one of the two carried forms keeps the declared copy's asker and name. -/
theorem wordCopy?_names {cc : Copy} {c : WordCopy} (h : cc.wordCopy? = some c) :
    c.asker = cc.asker ∧ c.name = cc.name := by
  unfold Copy.wordCopy? at h
  split at h
  · cases h
    exact ⟨rfl, rfl⟩
  · cases h
    exact ⟨rfl, rfl⟩
  · exact absurd h (by simp)

/-- A member lookup of an entry whose lookups' memberships are its members is one of its lookups. -/
theorem member_mem_lookups {e : Entry} (hm : memberships e.lookups = e.members) {m : Member} (hmem : m ∈ e.members) :
    Lookup.member m ∈ e.lookups := by
  rw [← hm] at hmem
  obtain ⟨l, hl, hf⟩ := List.mem_filterMap.mp hmem
  cases l with
  | member m' =>
    have hsame : m' = m := Option.some.inj hf
    subst hsame
    exact hl
  | copy cc => exact absurd hf (by simp)
  | count k => exact absurd hf (by simp)

/-- THE CLOSED LINES GIVE A ROW's READ UNDER A COPY's NAME: for an entry whose lookups meet `LookupLines`, a valid
written document, a fact of it of a copy's asking kind and a copy of the entry, the fact as the rows see it with the
entry's copies reads under the copy's name the copy's value, rendered; if this were false, the lines `declared` and
`names` would hold while a row reads under a copy's name something other than the copy's value. -/
theorem LookupLines.copy_read {e : Entry} (h : LookupLines e) {written : List Fact}
    (hvalid : WrittenValid e.decls written) {w : Fact} (hw : w ∈ written) {c : WordCopy} (hc : c ∈ e.copies)
    (hk : w.kind = c.asker) :
    (copiedFact e.gaps e.members e.copies e.cap written w).getV c.name = (c.value e.gaps e.cap written w).render := by
  obtain ⟨cc, hcc, hwc⟩ := mem_copies hc
  obtain ⟨ha, hn⟩ := wordCopy?_names hwc
  refine seenC_getV_copy e.gaps e.members e.copies e.decls e.cap written w hvalid hw hc hk (h.declared c hc)
    ⟨fun m hm hma hmn => ?_, fun x hx hxa hxn => ?_⟩
  · have hml := member_mem_lookups h.members hm
    have heq := h.names (Lookup.member m) hml (Lookup.copy cc) hcc
      (by simp only [Lookup.asker]; rw [hma, ha]) (by simp only [Lookup.name]; rw [hmn, hn])
    cases heq
  · obtain ⟨cx, hcx, hwx⟩ := mem_copies hx
    obtain ⟨hxa', hxn'⟩ := wordCopy?_names hwx
    have heq := h.names (Lookup.copy cx) hcx (Lookup.copy cc) hcc
      (by simp only [Lookup.asker]; rw [← hxa', hxa, ha]) (by simp only [Lookup.name]; rw [← hxn', hxn, hn])
    cases heq
    exact Option.some.inj (hwx.symm.trans hwc)

/-- THE CLOSED LINES GIVE A ROW's READ UNDER A MEMBERSHIP's NAME WITH COPIES FILLED FIRST: for an entry whose lookups
meet `LookupLines`, a written fact `w` of a membership's asking kind carrying no written value under `m.name` (where
`m.name` is no fixed name), the fact as the rows see it with the entry's copies reads under `m.name` the rendered word
of `m.membership` evaluated over `w` with its copies' fills appended; if this were false, a row reading a membership
keyed on an earlier copy would not see the word computed from that copy's fill. -/
theorem LookupLines.member_read {e : Entry} (h : LookupLines e) {written : List Fact} {w : Fact}
    {m : Member} (hm : m ∈ e.members) (hk : w.kind = m.asker)
    (hown : w.value? m.name = none) (hfix : m.name ∉ fixedNames) :
    (copiedFact e.gaps e.members e.copies e.cap written w).getV m.name =
      (m.membership.word e.gaps e.cap written
        { w with values := w.values ++ copyFills e.gaps e.copies e.cap written w }).render := by
  have hml := member_mem_lookups h.members hm
  refine seenC_getV_member e.gaps e.members e.copies e.cap written w hm hk hown hfix
    (fun c hc hca hcn => ?_) (fun x hx hxa hxn => ?_)
  · obtain ⟨cc, hcc, hwc⟩ := mem_copies hc
    obtain ⟨ha, hn⟩ := wordCopy?_names hwc
    have heq := h.names (Lookup.copy cc) hcc (Lookup.member m) hml
      (by simp only [Lookup.asker]; rw [← ha, hca]) (by simp only [Lookup.name]; rw [← hn, hcn])
    cases heq
  · have hxl := member_mem_lookups h.members hx
    have heq := h.names (Lookup.member x) hxl (Lookup.member m) hml
      (by simp only [Lookup.asker]; exact hxa) (by simp only [Lookup.name]; exact hxn)
    cases heq
    rfl

/-- The lookups of a list the model does not carry, for a scratch print: the ones `LookupLines.carried` refuses. -/
def uncarried (ls : List Lookup) : List Lookup :=
  ls.filter (fun l => !decide (l.Carried ls))

/-- The names rows of an entry's run key on that `KeyTaken` does not take, then the names they test that no
declaration, fixed name or lookup writes, each with the row's rule id, for a scratch print: the ones
`LookupLines.reads` refuses. -/
def unwritten (e : Entry) : List (String × String) :=
  e.run.flatMap (fun r =>
    ((keyNames r).filter (fun n => !decide (KeyTaken e r.relation n))).map (fun n => (r.row.rule_id, n)) ++
      ((readNames r).filter (fun n => !decide (NameWritten e r.relation n))).map (fun n => (r.row.rule_id, n)))

/-! ## One predicate of a row -/

/-- THE LINES OF ONE ROW of an entry's run, gathered so that a long run can be decided chunk by chunk
(profiles/DecideChunks.lean): where it emits the entry's answer kind it names its answer by one literal and each id
it stamps is in the list handed in; its answer names are apart (no copied key or stamp field `word` or `missing`);
no lookup of the entry is asked by, or looks in, the kind it emits; and every name it keys on is taken for a key
(`KeyTaken`), and every name it tests is written on its relation's facts (`NameWritten`). -/
def RowLines (e : Entry) (ids : List String) (r : EachRule) : Prop :=
  (r.row.emit = e.answer → RowNamesOne r ∧ ∀ req ∈ stampedIds r, req ∈ ids) ∧
    ("word" ∉ answerLeadNames r.keys r.stamp r.expects ∧ "missing" ∉ answerLeadNames r.keys r.stamp r.expects) ∧
    (∀ l ∈ e.lookups, l.asker ≠ r.row.emit ∧ l.inKind ≠ r.row.emit) ∧
    (∀ n ∈ keyNames r, KeyTaken e r.relation n) ∧ ∀ n ∈ readNames r, NameWritten e r.relation n

/-- Whether a row meets its lines is decided from the entry and the row. -/
instance instDecidableRowLines (e : Entry) (ids : List String) (r : EachRule) : Decidable (RowLines e ids r) :=
  inferInstanceAs (Decidable (
    (r.row.emit = e.answer → RowNamesOne r ∧ ∀ req ∈ stampedIds r, req ∈ ids) ∧
      ("word" ∉ answerLeadNames r.keys r.stamp r.expects ∧ "missing" ∉ answerLeadNames r.keys r.stamp r.expects) ∧
      (∀ l ∈ e.lookups, l.asker ≠ r.row.emit ∧ l.inKind ≠ r.row.emit) ∧
      (∀ n ∈ keyNames r, KeyTaken e r.relation n) ∧ ∀ n ∈ readNames r, NameWritten e r.relation n))

/-- THE ROW PREDICATE LIFTED TO THE RUN: where every row of an entry's run meets its lines, every row that emits the
answer kind names its answer by one literal, no row names a copied key or stamp field `word` or `missing`, no lookup
is on a row's emitted kind, and every name a row keys on is taken for a key and every name it tests is written; if
this were false, a line decided by rows would
not give the lines of the entry it stands for. -/
theorem rowLines_run {e : Entry} {ids : List String} (h : ∀ r ∈ e.run, RowLines e ids r) :
    (∀ r ∈ e.run, r.row.emit = e.answer → RowNamesOne r) ∧
      (∀ r ∈ e.run, AnswerNamesDistinct r.keys r.stamp r.expects) ∧
      (∀ l ∈ e.lookups, ∀ r ∈ e.run, l.asker ≠ r.row.emit ∧ l.inKind ≠ r.row.emit) ∧
      (∀ r ∈ e.run, (∀ n ∈ keyNames r, KeyTaken e r.relation n) ∧ ∀ n ∈ readNames r, NameWritten e r.relation n) :=
  ⟨fun r hr he => ((h r hr).1 he).1, fun r hr => (h r hr).2.1, fun l hl r hr => (h r hr).2.2.1 l hl,
    fun r hr => (h r hr).2.2.2⟩

/-! ## The closed line on an entry's empty declarations -/

/-- THE CLOSED LINE ON AN ENTRY's EMPTY DECLARATIONS, four lines, each decided from the entry:
- `cover`: every kind the entry's printed terms list in `emptyKinds` has an `EmptyDecl` in `empties`;
- `subset`: every `EmptyDecl` in `empties` names a kind listed in `emptyKinds` (preventing a phantom `EmptyDecl` for a
  kind whose printed term declares no `empty`);
- `nodup`: no kind stands twice in `empties`;
- `declared`: every declaration in `empties` meets `EmptyDecl.DeclaredIn` (profiles/RuleSetEmpty.lean) against the
  entry's kinds' declarations, gap kinds and run.
`EmptyLines` does not itself prove `empties` equal to `KINDS.maker.json`'s `empty` members; an entry whose group is in
profiles/RULE-TERMS-WIDE.json binds `empties` to its printed `empties` term by `rfl` (see profiles/RuleSetEmpty.lean
for what `EmptyDecl.DeclaredIn` does not hold to `check_empty`). -/
structure EmptyLines (e : Entry) : Prop where
  cover : ∀ k ∈ e.emptyKinds, ∃ d ∈ e.empties, d.kind = k
  subset : ∀ d ∈ e.empties, d.kind ∈ e.emptyKinds
  nodup : (e.empties.map (fun d => d.kind)).Nodup
  declared : ∀ d ∈ e.empties, d.DeclaredIn e.decls e.gaps e.run

/-- An entry with no `emptyKinds` and no `empties` meets `EmptyLines`. -/
theorem EmptyLines.of_nil {e : Entry} (hk : e.emptyKinds = []) (he : e.empties = []) : EmptyLines e where
  cover := fun _ hm => by rw [hk] at hm; exact absurd hm List.not_mem_nil
  subset := fun _ hm => by rw [he] at hm; exact absurd hm List.not_mem_nil
  nodup := by rw [he]; exact List.nodup_nil
  declared := fun _ hm => by rw [he] at hm; exact absurd hm List.not_mem_nil

/-! ## The closed line on an entry's zero-key counts -/

/-- THE CLOSED LINE ON AN ENTRY's ZERO-KEY COUNTS, five lines, each decided from the entry:
- `cover`: every zero-key count in `e.lookups` (`zeroCounts e.lookups`) has a `WordCount` in `e.counts` with the same
  `asker`, `name` and `inKind`;
- `subset`: every `WordCount` in `e.counts` matches a zero-key count in `zeroCounts e.lookups` (preventing a phantom
  `WordCount` for a count not declared in `e.lookups`);
- `nodup`: no `(asker, name)` pair stands twice in `e.counts`;
- `declared`: every count in `e.counts` meets `WordCount.DeclaredIn` (profiles/RuleSetCount.lean) against the entry's
  kinds' declarations, gap kinds and run;
- `listed`: every count's `inListed` equals `decide (w.inKind ∈ e.listedKinds)`, holding `inListed` to the entry's
  `listedKinds` (which an entry opted into profiles/RULE-TERMS-WIDE.json binds to its printed `listedKinds` term by
  `rfl`). -/
structure CountLines (e : Entry) : Prop where
  cover : ∀ c ∈ zeroCounts e.lookups, ∃ w ∈ e.counts, w.asker = c.asker ∧ w.name = c.name ∧ w.inKind = c.inKind
  subset : ∀ w ∈ e.counts, ∃ c ∈ zeroCounts e.lookups, c.asker = w.asker ∧ c.name = w.name ∧ c.inKind = w.inKind
  nodup : (e.counts.map (fun w => (w.asker, w.name))).Nodup
  declared : ∀ w ∈ e.counts, w.DeclaredIn e.decls e.gaps e.run
  listed : ∀ w ∈ e.counts, w.inListed = decide (w.inKind ∈ e.listedKinds)

/-- An entry with no zero-key counts in `lookups` and no `counts` meets `CountLines`. -/
theorem CountLines.of_nil {e : Entry} (hz : zeroCounts e.lookups = []) (hc : e.counts = []) : CountLines e where
  cover := fun _ hm => by rw [hz] at hm; exact absurd hm List.not_mem_nil
  subset := fun _ hm => by rw [hc] at hm; exact absurd hm List.not_mem_nil
  nodup := by rw [hc]; exact List.nodup_nil
  declared := fun _ hm => by rw [hc] at hm; exact absurd hm List.not_mem_nil
  listed := fun _ hm => by rw [hc] at hm; exact absurd hm List.not_mem_nil

/-! ## The lines of one entry -/

/-- THE LINES OF ONE ENTRY, gathered: what profiles/ModelWordTable.lean proves of every entry of its table, said of
one entry, so that each entry proves its own lines (by `decide` over that one entry) and the table's lemmas over
every entry follow from them by cases on the table's list.
- `ok`: the entry passes the check (`EntryOk`).
- `own`: the rows of its run that bear the rule id of a row of `own` are the list `own`, row for row.
- `answer_names`: no row of its run names a copied key or a stamp field `word` or `missing`
  (grammar/OpsEach.lean, `AnswerNamesDistinct`).
- `answers_unasked`: no member lookup of the entry is asked by, or looks in, the kind a row of its run emits.
- `answer_stamped`: every id a row of `own` stamps is stamped by some row of `own` that emits the entry's own
  answer kind. It catches an answer kind that no own row writes; it does not single the kind out.
- `decided_closed`: the entry's decided words hold no repeat, and `neither` is none of them. Without the first
  the word would be `neither` where the run answers one decided word (profiles/FactsWord.lean,
  `word_of_answersFor_one`); without the second a word `neither` could be a decided word, and its record would read
  as no decided word.
- `lookups`: the closed line on the entry's lookups (`LookupLines`).
- `empties`: the closed line on the entry's empty declarations (`EmptyLines`), defaulted for entries with no empty
  declarations (`EmptyLines.of_nil`).
- `counts`: the closed line on the entry's zero-key counts (`CountLines`), defaulted for entries with no zero-key
  counts (`CountLines.of_nil`). -/
structure EntryLines (e : Entry) : Prop where
  ok : EntryOk e
  own : e.run.filter (inOwn e) = e.own
  answer_names : ∀ r ∈ e.run, AnswerNamesDistinct r.keys r.stamp r.expects
  answers_unasked : ∀ m ∈ e.members, ∀ r ∈ e.run, m.asker ≠ r.row.emit ∧ m.inKind ≠ r.row.emit
  answer_stamped : ∀ r ∈ e.own, ∀ req ∈ stampedIds r, ∃ a ∈ e.own, a.row.emit = e.answer ∧ req ∈ stampedIds a
  decided_closed : e.decided.Nodup ∧ "neither" ∉ e.decided
  lookups : LookupLines e
  empties : EmptyLines e := by exact EmptyLines.of_nil rfl rfl
  counts : CountLines e := by exact CountLines.of_nil (by decide) rfl

end Assure.ModelWord
