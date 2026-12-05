import profiles.FactsWordCopies
import profiles.ModelWordEntry

/-! PLANTED ENTRIES AND PLANTED DOCUMENTS, wrong or edged on purpose, for the closed line on an entry's lookups
(profiles/ModelWordEntry.lean, `LookupLines`) and the model of a copy (profiles/RuleSetCopy.lean). No module of the
pinned program's closure imports this file; no entry here is listed in the table.

THE CLOSED LINES CAN FAIL. Planted entries that meet every line (`plantGood` for Form 1, `plantForm2Good` for Form 2
operand-key copies, `plantTakeIntGood` for integer takes, `plantTakeBoolGood` for boolean takes, `plantMemberOnCopyGood`
for a membership keyed on an earlier carried copy, and `plantZeroCountGood` for a zero-key count), and planted
entries that each fail a specific line (`carried`, `members`, `declared`, `names`, `unasked`, `reads`,
`memberCopyKeys`), each with a theorem that it has no `LookupLines`, from the failing line, decided, and a theorem that
it meets the other lines, decided: so each line is needed. THE ROWS AGAINST THE KERNEL's LOAD. The planted row keys on
the asker's operand `doc` alone and TESTS the copy in its table, whose two lines decide a word (`plRule`); its rule id
is in lower case, as the column `rule_id` takes it (kernel/vocab/ROW-SCHEMA.json:14), and beside the planted kinds and
copy the load takes it (by run, under a words file that also names `no_case`, which no plant carries). The plants whose
run is that row alone and which are wrong in their lookups or declarations alone stand on a row the load takes:
`plantGood`, `plantForm2Good`, `plantTakeIntGood`, `plantTakeBoolGood`, `plantMemberOnCopyGood`, `plantZeroCountGood`,
`plantKeyedCount`, `plantBoolLiteralCopy`, `plantCopyOnCopy`, `plantTwoPairs`, `plantWhole`, `plantMemberOnLaterCopy`,
`plantMemberOnMember`, `plantMemberOnCount`, `plantMemberOnIntCopy`, `plantMemberOnCopyTypeDiffer`,
`plantMemberOnCopyKeyNote`, `plantMemberOnCopyKeyUndeclared`, `plantNameTwice`, `plantNameOperand`, `plantMembers`,
`plantKeyKind`, `plantForm2AskerUndeclared`, `plantForm2AskerNote`, `plantForm2KeyTypeDiffer`, `plantForm2KeyInt` and
`plantTakeNote`; and `plantIdOnAsker`, whose row also keys on `id` of the asking kind, a maker's kind (by run). Those
that do not: `plantNoLookups`, whose row tests `pl_word` where no lookup declares it (by reading: a test of a name the
relation's kind does not write, the values code's check of a predicate); `plantKeyedRow`, its row keyed on the copy's
name (`each_key_undeclared`); `plantKeyNote`, its row keyed on a note (`each_reads_id_or_note`); `plantIdOnEmitted`,
its second row keyed on `id` of a kind the evaluator writes, a row the load refuses before its key is read, for its emit
kind `pla.part`, which no kinds file of the plants declares (by run of the row as typed: `eval: refused: row 1 (pl-2),
column emit: column emit is not one of the FACT-KINDS.id ids`); and `plantEmitted`, its second row emitting a maker's
kind (`each_emit_not_evaluator`).
`carried`: a keyed count (`plantKeyedCount`), a copy keyed on a boolean literal (`plantBoolLiteralCopy`), a depth-two
copy keyed on an earlier copy (`plantCopyOnCopy`), a copy of two pairs (`plantTwoPairs`), a copy that names a whole
(`plantWhole`), a membership keyed on a later copy (`plantMemberOnLaterCopy`), a membership keyed on an earlier
membership (`plantMemberOnMember`), and a membership keyed on an earlier count (`plantMemberOnCount`); `memberCopyKeys`:
a membership keyed on an earlier integer-taking copy (`plantMemberOnIntCopy`), differing types
(`plantMemberOnCopyTypeDiffer`), a note target key (`plantMemberOnCopyKeyNote`), and an undeclared target key
(`plantMemberOnCopyKeyUndeclared`); `reads`: no lookups under a row that tests a copy's name (`plantNoLookups`), a row
keyed on the copy's name (`plantKeyedRow`), a row keyed on a note operand (`plantKeyNote`), and a row keyed on `id` of a
kind a row emits (`plantIdOnEmitted`), where a row keyed on `id` of a kind no row emits meets every line
(`plantIdOnAsker_lines`); `names`: one name on one asker by two copies (`plantNameTwice`); `unasked`: a copy that
looks in a kind a row emits (`plantEmitted`); `declared`: a copy's name that is an operand of the asker
(`plantNameOperand`), a key field of type kind against a text literal (`plantKeyKind`), an undeclared Form-2 asker
operand (`plantForm2AskerUndeclared`), a Form-2 asker note operand (`plantForm2AskerNote`), a Form-2 key type mismatch
(`plantForm2KeyTypeDiffer`), a Form-2 integer key (`plantForm2KeyInt`), and a note taken operand (`plantTakeNote`);
`members`: members that are not the lookups' memberships (`plantMembers`).

THE ROAD THE LAYER EXISTS FOR, decided over planted documents: Form 1 (`plant_word_holds`, `plant_word_fails`,
`plant_word_neither`), Form 2 operand-key (`plant_form2_word_holds`, `plant_form2_word_fails`,
`plant_form2_word_null_asker`, `plant_form2_word_absent_asker`, `plant_form2_word_withheld_asker`,
`plant_form2_word_withheld_target`, `plant_form2_word_zwsp_plain`, `plant_form2_word_miss`, `plant_form2_word_may`,
`plant_form2_row7_uncertain`, `plant_form2_row13_gap`, `plant_form2_row6_asker_twice`, `plant_form2_row6_in_twice`),
integer takes (`plant_int_value_neg`, `plant_int_render_neg`, and via `.cmp`: `plant_int_word_holds`,
`plant_int_word_fails`, `plant_int_word_neg_fails`, `plant_int_word_null`), and boolean takes via `.literal`
(`plant_bool_word_holds`, `plant_bool_word_fails`, `plant_bool_word_null`).

DECIDED LINES OVER PLANTED DOCUMENTS of two or three facts, one a row of the account of the kernel in
profiles/RuleSetCopy.lean: row 6 (two facts of the kind looked in agree on its identity: `CopiesOnce` fails); row 7
(the asker is not known: null); row 10 (the cap alone: one agreeing fact reads null at the cap 0 and its value at
the cap 1); row 11 (one agrees, none may, no gap: the
value under `take`); row 12 (one agrees and another may: null); row 13 (a gap withholds the kind looked in: null);
row 15 (a null value: pushed under the copy's name like any value). And the edge: two facts of a kind that
declares no identity operand fail `CopiesOnce`, as the kernel's read refuses them. Row 14 has no planted line here:
it stays on the not-held list of profiles/RuleSetCopy.lean (it costs silence, never a second
word). -/

namespace Assure.ModelWord

open Assure.Vocab Assure.Ops Assure.RuleSet

/-! ## The seven lines, one proposition each -/

/-- The line `carried` of an entry, as `LookupLines` states it. -/
def LineCarried (e : Entry) : Prop := ∀ l ∈ e.lookups, l.Carried e.lookups

/-- The line `members` of an entry, as `LookupLines` states it. -/
def LineMembers (e : Entry) : Prop := memberships e.lookups = e.members

/-- The line `declared` of an entry, as `LookupLines` states it. -/
def LineDeclared (e : Entry) : Prop := ∀ c ∈ e.copies, c.DeclaredIn e.decls

/-- The line `names` of an entry, as `LookupLines` states it. -/
def LineNames (e : Entry) : Prop :=
  ∀ l ∈ e.lookups, ∀ l' ∈ e.lookups, l.asker = l'.asker → l.name = l'.name → l = l'

/-- The line `unasked` of an entry, as `LookupLines` states it. -/
def LineUnasked (e : Entry) : Prop := ∀ l ∈ e.lookups, ∀ r ∈ e.run, l.asker ≠ r.row.emit ∧ l.inKind ≠ r.row.emit

/-- The line `reads` of an entry, as `LookupLines` states it. -/
def LineReads (e : Entry) : Prop :=
  ∀ r ∈ e.run, (∀ n ∈ keyNames r, KeyTaken e r.relation n) ∧ ∀ n ∈ readNames r, NameWritten e r.relation n

/-- The line `memberCopyKeys` of an entry, as `LookupLines` states it. -/
def LineMemberCopyKeys (e : Entry) : Prop := ∀ m ∈ e.members, m.CopyKeysDeclaredIn e.lookups e.decls

/-- `carried` is decided from the entry. -/
instance (e : Entry) : Decidable (LineCarried e) :=
  inferInstanceAs (Decidable (∀ l ∈ e.lookups, l.Carried e.lookups))
/-- `members` is decided from the entry. -/
instance (e : Entry) : Decidable (LineMembers e) := inferInstanceAs (Decidable (memberships e.lookups = e.members))
/-- `declared` is decided from the entry. -/
instance (e : Entry) : Decidable (LineDeclared e) := inferInstanceAs (Decidable (∀ c ∈ e.copies, c.DeclaredIn e.decls))
/-- `names` is decided from the entry. -/
instance (e : Entry) : Decidable (LineNames e) :=
  inferInstanceAs (Decidable (∀ l ∈ e.lookups, ∀ l' ∈ e.lookups, l.asker = l'.asker → l.name = l'.name → l = l'))
/-- `unasked` is decided from the entry. -/
instance (e : Entry) : Decidable (LineUnasked e) :=
  inferInstanceAs (Decidable (∀ l ∈ e.lookups, ∀ r ∈ e.run, l.asker ≠ r.row.emit ∧ l.inKind ≠ r.row.emit))
/-- `reads` is decided from the entry. -/
instance (e : Entry) : Decidable (LineReads e) :=
  inferInstanceAs (Decidable (
    ∀ r ∈ e.run, (∀ n ∈ keyNames r, KeyTaken e r.relation n) ∧ ∀ n ∈ readNames r, NameWritten e r.relation n))
/-- `memberCopyKeys` is decided from the entry. -/
instance (e : Entry) : Decidable (LineMemberCopyKeys e) :=
  inferInstanceAs (Decidable (∀ m ∈ e.members, m.CopyKeysDeclaredIn e.lookups e.decls))

/-- THE SEVEN PROPOSITIONS ARE THE CLOSED LINE: an entry meets `LookupLines` exactly where it meets each of the seven;
if this were false, a plant's failing line would not show that it has no `LookupLines`. -/
theorem lookupLines_iff (e : Entry) :
    LookupLines e ↔ LineCarried e ∧ LineMembers e ∧ LineDeclared e ∧ LineNames e ∧ LineUnasked e ∧ LineReads e ∧
      LineMemberCopyKeys e :=
  ⟨fun h => ⟨h.carried, h.members, h.declared, h.names, h.unasked, h.reads, h.memberCopyKeys⟩,
    fun ⟨a, b, c, d, f, g, h⟩ => ⟨a, b, c, d, f, g, h⟩⟩

/-! ## The planted kinds, copy and row -/

/-- A planted identity operand that holds strings. -/
def plIdent (n : String) : OperandDecl := ⟨n, .string, false, none, .identity, none, none⟩

/-- A planted identity operand that holds strings or null. -/
def plIdentNullable (n : String) : OperandDecl := ⟨n, .string, true, none, .identity, none, none⟩

/-- A planted value operand that holds strings. -/
def plValue (n : String) : OperandDecl := ⟨n, .string, false, none, .value, none, none⟩

/-- The planted asking kind: one identity operand `doc`. -/
def plAskDecl : KindDecl := ⟨"pl.ask", [plIdent "doc"], none⟩

/-- The planted kind looked in: an identity operand `cve` that may be null, so that a fact that may agree stands on a
document the kernel takes, and a value operand `word`. -/
def plInDecl : KindDecl := ⟨"pl.in", [plIdentNullable "cve", plValue "word"], none⟩

/-- The planted declarations. -/
def plDecls : List KindDecl := [plAskDecl, plInDecl]

/-- THE PLANTED COPY in Form 1 (literal key): `pl.ask` copies, under `pl_word`, the `word` of the `pl.in` fact whose
`cve` is `CVE-1`. -/
def plCopy : Copy := ⟨"pl.ask", "pl_word", "pl.in", [(.literal (.str "CVE-1"), "cve")], "word", none⟩

/-- The planted Form-1 copy in the model's form. -/
def plWordCopy : WordCopy := ⟨"pl.ask", "pl_word", "pl.in", .literal "CVE-1", "cve", "word"⟩

/-- A planted row of the column set the operator model's own planted group uses (grammar/OpsEach.lean), emitting a
kind handed in under a rule id handed in. -/
def plRow (ruleId emit : String) : Row := ⟨ruleId, "p", 1, .sourceSnapshot, 0, 0, ["pl.ask"], [], [], .decideEach, [],
  none, some 1, false, .other, .unread, none, .scoped, emit, [], [], [], []⟩

/-- The planted rule's stamp: the one id `PL-REQ` under `obligation`, a literal. -/
def plStamp : FieldMap := ⟨[⟨⟨"obligation"⟩, none, some "PL-REQ"⟩]⟩

/-- THE PLANTED TABLE, whose two lines test the copy's name `pl_word`: `present` reads `holds`, `absent` reads
`fails`. -/
def plTable : PrecedenceTable :=
  ⟨[⟨1, [⟨.literal, ⟨"pl_word"⟩, "present", [], none⟩], .selection, some "holds"⟩,
    ⟨2, [⟨.literal, ⟨"pl_word"⟩, "absent", [], none⟩], .selection, some "fails"⟩]⟩

/-- THE PLANTED RULE, a row the kernel's load takes beside the planted kinds and copy: over `pl.ask`, under the rule
id `pl-0`, it keys on the asker's operand `doc` alone, TESTS the copy's name `pl_word` in its table (`plTable`) and
stamps `PL-REQ` (`plStamp`). -/
def plRule : EachRule :=
  ⟨plRow "pl-0" "pla.obligation", ["pl.ask"], "pl.ask", .source, [⟨⟨"doc"⟩, .string⟩], plTable, plStamp, [], 1⟩

/-- A planted rule the kernel's load refuses (`each_key_undeclared`): the planted rule with the copy's name `pl_word`
as a second key. -/
def plRuleKeyed : EachRule :=
  ⟨plRow "pl-0" "pla.obligation", ["pl.ask"], "pl.ask", .source, [⟨⟨"doc"⟩, .string⟩, ⟨⟨"pl_word"⟩, .string⟩],
    plTable, plStamp, [], 1⟩

/-- A planted rule over `pl.ask` that emits the kind looked in, `pl.in`, and reads `doc` alone. -/
def plRuleEmitsIn : EachRule :=
  ⟨plRow "pl-1" "pl.in", ["pl.ask"], "pl.ask", .source, [⟨⟨"doc"⟩, .string⟩], ⟨[]⟩, ⟨[]⟩, [], 1⟩

/-- A planted row over the kind the planted rule emits, `pla.obligation`, emitting `pla.part`, under a rule id handed
in. -/
def plRowOnAnswer (ruleId : String) : Row := ⟨ruleId, "p", 1, .sourceSnapshot, 0, 0, ["pla.obligation"], [], [],
  .decideEach, [], none, some 1, false, .other, .unread, none, .scoped, "pla.part", [], [], [], []⟩

/-- A planted rule over the kind the planted rule emits, `pla.obligation`, keyed on `id` alone, with no table and no
stamp. -/
def plRuleIdOnEmitted : EachRule :=
  ⟨plRowOnAnswer "pl-2", ["pla.obligation"], "pla.obligation", .source, [⟨⟨"id"⟩, .string⟩], ⟨[]⟩, ⟨[]⟩, [], 1⟩

/-- The planted rule keyed on `doc` and on `id` of `pl.ask`, a kind no planted row emits. -/
def plRuleIdOnAsker : EachRule :=
  ⟨plRow "pl-0" "pla.obligation", ["pl.ask"], "pl.ask", .source, [⟨⟨"doc"⟩, .string⟩, ⟨⟨"id"⟩, .string⟩], plTable,
    plStamp, [], 1⟩

/-- The planted rule keyed on `doc` and on the asking kind's note operand `memo`. -/
def plRuleKeyNote : EachRule :=
  ⟨plRow "pl-0" "pla.obligation", ["pl.ask"], "pl.ask", .source, [⟨⟨"doc"⟩, .string⟩, ⟨⟨"memo"⟩, .string⟩], plTable,
    plStamp, [], 1⟩

/-- A planted entry of the run, lookups, members and declarations handed in, at no gap kind and the cap 64. -/
def plEntry (run : List EachRule) (lookups : List Lookup) (members : List Member) (decls : List KindDecl) : Entry :=
  ⟨run, run, members, lookups, decls, [], 64, "pla.obligation", ["holds", "fails"], [], [], [], []⟩

/-! ## The plants -/

/-- THE PLANTED ENTRY THAT MEETS EVERY LINE: one copy in Form 1 (literal key), one row that reads it. -/
def plantGood : Entry := plEntry [plRule] [.copy plCopy] [] plDecls

/-- The planted entry that meets every line has its `LookupLines`; if this were false, the lines would refuse Form 1
itself. -/
theorem plantGood_lines : LookupLines plantGood := (lookupLines_iff _).mpr (by decide)

/-- THE PLANTED ENTRY FOR FORM 2 (operand-key copy): `pl.ask` copies `pl_word` keyed on its own operand `doc` against
`pl.in`'s `cve`. -/
def plantForm2Good : Entry :=
  plEntry [plRule] [.copy ⟨"pl.ask", "pl_word", "pl.in", [(.operand "doc", "cve")], "word", none⟩] [] plDecls

/-- The Form-2 operand-key entry meets every line of `LookupLines`; if this were false, Form-2 copies would not be
carried. -/
theorem plantForm2Good_lines : LookupLines plantForm2Good := (lookupLines_iff _).mpr (by decide)

/-- THE PLANTED ENTRY FOR AN INTEGER TAKE: `pl.in` declares `word` as an integer value operand. -/
def plantTakeIntGood : Entry :=
  plEntry [plRule] [.copy plCopy] []
    [plAskDecl, ⟨"pl.in", [plIdentNullable "cve", ⟨"word", .integer, true, none, .value, none, none⟩], none⟩]

/-- A copy taking an integer operand meets every line of `LookupLines`; if this were false, integer takes would be
refused. -/
theorem plantTakeIntGood_lines : LookupLines plantTakeIntGood := (lookupLines_iff _).mpr (by decide)

/-- THE PLANTED ENTRY FOR A BOOLEAN TAKE: `pl.in` declares `word` as a boolean value operand. -/
def plantTakeBoolGood : Entry :=
  plEntry [plRule] [.copy plCopy] []
    [plAskDecl, ⟨"pl.in", [plIdentNullable "cve", ⟨"word", .boolean, true, none, .value, none, none⟩], none⟩]

/-- A copy taking a boolean operand meets every line of `LookupLines`; if this were false, boolean takes would be
refused. -/
theorem plantTakeBoolGood_lines : LookupLines plantTakeBoolGood := (lookupLines_iff _).mpr (by decide)

/-- The planted membership keyed on the earlier copy `pl_word`. -/
def plMemberOnCopy : Member :=
  ⟨"pl.ask", ["doc"], "pl_mem", "pl.in", [(.operand "pl_word", "word")], "found", "none_found", .unsaid⟩

/-- THE PLANTED ENTRY FOR A CHAINED MEMBERSHIP ON AN EARLIER COPY: `pl_mem` follows `plCopy` and keys on `pl_word`. -/
def plantMemberOnCopyGood : Entry := plEntry [plRule] [.copy plCopy, .member plMemberOnCopy] [plMemberOnCopy] plDecls

/-- A membership keyed on an earlier carried depth-1 copy meets every line of `LookupLines`; if this were false,
chained memberships on earlier copies would be refused. -/
theorem plantMemberOnCopyGood_lines : LookupLines plantMemberOnCopyGood := (lookupLines_iff _).mpr (by decide)

/-- THE PLANTED ENTRY FOR A ZERO-KEY COUNT beside the copy. -/
def plantZeroCountGood : Entry :=
  plEntry [plRule] [.copy plCopy, .count ⟨"pl.ask", "pl_n", "pl.in", []⟩] []
    [⟨"pl.ask", [plIdent "doc", ⟨"pl_n", .integer, true, none, .value, none, none⟩], none⟩, plInDecl]

/-- A zero-key count meets every line of `LookupLines`; if this were false, zero-key counts would be refused. -/
theorem plantZeroCountGood_lines : LookupLines plantZeroCountGood := (lookupLines_iff _).mpr (by decide)

/-- A KEYED COUNT beside the copy (`key ≠ []`). -/
def plantKeyedCount : Entry :=
  plEntry [plRule] [.copy plCopy, .count ⟨"pl.ask", "pl_n", "pl.in", [(.operand "doc", "cve")]⟩] [] plDecls

/-- A copy keyed on a boolean literal beside the copy. -/
def plantBoolLiteralCopy : Entry :=
  plEntry [plRule] [.copy plCopy, .copy ⟨"pl.ask", "pl_bl", "pl.in", [(.literal (.bool true), "cve")], "word", none⟩]
    [] plDecls

/-- A depth-two Form-2 copy keyed on the earlier copy's name `pl_word`, beside `plCopy`. -/
def plantCopyOnCopy : Entry :=
  plEntry [plRule] [.copy plCopy, .copy ⟨"pl.ask", "pl_c2", "pl.in", [(.operand "pl_word", "cve")], "word", none⟩] []
    plDecls

/-- A Form-2 copy whose asker operand is not declared on `pl.ask`. -/
def plantForm2AskerUndeclared : Entry :=
  plEntry [plRule] [.copy ⟨"pl.ask", "pl_word", "pl.in", [(.operand "no_such", "cve")], "word", none⟩] [] plDecls

/-- A Form-2 copy whose asker operand is a note on `pl.ask`. -/
def plantForm2AskerNote : Entry :=
  plEntry [plRule] [.copy ⟨"pl.ask", "pl_word", "pl.in", [(.operand "memo", "cve")], "word", none⟩] []
    [⟨"pl.ask", [plIdent "doc", ⟨"memo", .string, true, none, .note, none, none⟩], none⟩, plInDecl]

/-- A Form-2 copy whose asker operand is string while the looked-in key field is kind (`KeyTypesDiffer`). -/
def plantForm2KeyTypeDiffer : Entry :=
  plEntry [plRule] [.copy ⟨"pl.ask", "pl_word", "pl.in", [(.operand "doc", "cve")], "word", none⟩] []
    [plAskDecl, ⟨"pl.in", [⟨"cve", .kind, false, none, .identity, none, none⟩, plValue "word"], none⟩]

/-- A Form-2 copy whose key operands on both sides are integer (`NotBuiltIntegerKey`). -/
def plantForm2KeyInt : Entry :=
  plEntry [plRule] [.copy ⟨"pl.ask", "pl_word", "pl.in", [(.operand "num", "cve")], "word", none⟩] []
    [⟨"pl.ask", [plIdent "doc", ⟨"num", .integer, false, none, .value, none, none⟩], none⟩,
      ⟨"pl.in", [⟨"cve", .integer, false, none, .identity, none, none⟩, plValue "word"], none⟩]

/-- A copy whose `take` operand is a note on `pl.in` (`TakeUndeclared`). -/
def plantTakeNote : Entry :=
  plEntry [plRule] [.copy plCopy] []
    [plAskDecl, ⟨"pl.in", [plIdentNullable "cve", ⟨"word", .string, true, none, .note, none, none⟩], none⟩]

/-- A copy of two pairs beside the copy. -/
def plantTwoPairs : Entry :=
  plEntry [plRule] [.copy plCopy, .copy ⟨"pl.ask", "pl_two", "pl.in",
    [(.literal (.str "CVE-1"), "cve"), (.literal (.str "CVE-1"), "word")], "word", none⟩] [] plDecls

/-- A copy that names a whole beside the copy. -/
def plantWhole : Entry :=
  plEntry [plRule] [.copy plCopy, .copy ⟨"pl.ask", "pl_whole", "pl.in", [(.literal (.str "CVE-1"), "cve")], "word",
    some .always⟩] [] plDecls

/-- A membership declared BEFORE the copy it keys on (forward reference). -/
def plantMemberOnLaterCopy : Entry :=
  plEntry [plRule] [.member plMemberOnCopy, .copy plCopy] [plMemberOnCopy] plDecls

/-- A membership keyed on an earlier membership (`KeyOnMembership`). -/
def plantMemberOnMember : Entry :=
  let m0 : Member := ⟨"pl.ask", ["doc"], "pl_m0", "pl.in", [(.operand "doc", "cve")], "found", "none_found", .unsaid⟩
  let m1 : Member := ⟨"pl.ask", ["doc"], "pl_m1", "pl.in", [(.operand "pl_m0", "word")], "found", "none_found", .unsaid⟩
  plEntry [plRule] [.copy plCopy, .member m0, .member m1] [m0, m1] plDecls

/-- A membership keyed on an earlier count (`KeyOnMembership`). -/
def plantMemberOnCount : Entry :=
  let mc : Member := ⟨"pl.ask", ["doc"], "pl_mc", "pl.in", [(.operand "pl_n", "word")], "found", "none_found", .unsaid⟩
  plEntry [plRule] [.copy plCopy, .count ⟨"pl.ask", "pl_n", "pl.in", []⟩, .member mc] [mc] plDecls

/-- A membership keyed on an earlier integer-taking copy (`NotBuiltIntegerKey`, `memberCopyKeys`). -/
def plantMemberOnIntCopy : Entry :=
  plEntry [plRule] [.copy plCopy, .member plMemberOnCopy] [plMemberOnCopy]
    [plAskDecl, ⟨"pl.in", [plIdentNullable "cve", ⟨"word", .integer, true, none, .value, none, none⟩], none⟩]

/-- A membership keyed on an earlier string-taking copy against a kind key field (`KeyTypesDiffer`). -/
def plantMemberOnCopyTypeDiffer : Entry :=
  let m : Member := ⟨"pl.ask", ["doc"], "pl_mem", "pl.in", [(.operand "pl_word", "tag")], "found", "none_found",
    .unsaid⟩
  plEntry [plRule] [.copy plCopy, .member m] [m]
    [plAskDecl, ⟨"pl.in", [plIdentNullable "cve", plValue "word",
      ⟨"tag", .kind, false, none, .value, none, none⟩], none⟩]

/-- A membership keyed on an earlier copy against a note key field (`KeySideNote`). -/
def plantMemberOnCopyKeyNote : Entry :=
  let m : Member := ⟨"pl.ask", ["doc"], "pl_mem", "pl.in", [(.operand "pl_word", "memo")], "found", "none_found",
    .unsaid⟩
  plEntry [plRule] [.copy plCopy, .member m] [m]
    [plAskDecl, ⟨"pl.in", [plIdentNullable "cve", plValue "word",
      ⟨"memo", .string, true, none, .note, none, none⟩], none⟩]

/-- A membership keyed on an earlier copy against an undeclared target key field (`KeyInUndeclared`). -/
def plantMemberOnCopyKeyUndeclared : Entry :=
  let m : Member := ⟨"pl.ask", ["doc"], "pl_mem", "pl.in", [(.operand "pl_word", "no_such")], "found", "none_found",
    .unsaid⟩
  plEntry [plRule] [.copy plCopy, .member m] [m] plDecls

/-- No lookups, under a row that tests the copy's name. -/
def plantNoLookups : Entry := plEntry [plRule] [] [] plDecls

/-- Two copies of one asker under one name. -/
def plantNameTwice : Entry :=
  plEntry [plRule] [.copy plCopy, .copy ⟨"pl.ask", "pl_word", "pl.in", [(.literal (.str "CVE-2"), "cve")], "word",
    none⟩] [] plDecls

/-- The copy, under a run whose second row emits the kind the copy looks in. -/
def plantEmitted : Entry := plEntry [plRule, plRuleEmitsIn] [.copy plCopy] [] plDecls

/-- The copy, where the asking kind declares an operand of the copy's name. -/
def plantNameOperand : Entry :=
  plEntry [plRule] [.copy plCopy] [] [⟨"pl.ask", [plIdent "doc", plValue "pl_word"], none⟩, plInDecl]

/-- The copy, with a member list that is not the lookups' memberships. -/
def plantMembers : Entry := plEntry [plRule] [.copy plCopy] [plMemberOnCopy] plDecls

/-- The copy, where the kind looked in declares its key field `cve` of type kind. -/
def plantKeyKind : Entry :=
  plEntry [plRule] [.copy plCopy] []
    [plAskDecl, ⟨"pl.in", [⟨"cve", .kind, false, none, .identity, none, none⟩, plValue "word"], none⟩]

/-- The copy, under a row that keys on the copy's name (`plRuleKeyed`). -/
def plantKeyedRow : Entry := plEntry [plRuleKeyed] [.copy plCopy] [] plDecls

/-- The copy, under a run whose second row keys on `id` of the kind the first row emits (`plRuleIdOnEmitted`). -/
def plantIdOnEmitted : Entry := plEntry [plRule, plRuleIdOnEmitted] [.copy plCopy] [] plDecls

/-- The copy, under the planted rule keyed on `id` of the asking kind as well (`plRuleIdOnAsker`). -/
def plantIdOnAsker : Entry := plEntry [plRuleIdOnAsker] [.copy plCopy] [] plDecls

/-- The copy, under a row keyed on a note operand `memo` that the asking kind declares (`plRuleKeyNote`). -/
def plantKeyNote : Entry :=
  plEntry [plRuleKeyNote] [.copy plCopy] []
    [⟨"pl.ask", [plIdent "doc", ⟨"memo", .string, true, none, .note, none, none⟩], none⟩, plInDecl]

/-- A KEYED COUNT HAS NO `LookupLines`, by `carried`; if this were false, a keyed count would pass the closed line. -/
theorem plantKeyedCount_refused : ¬ LookupLines plantKeyedCount :=
  fun h => (by decide : ¬ LineCarried plantKeyedCount) h.carried
/-- The keyed-count plant meets the other six lines. -/
theorem plantKeyedCount_others : LineMembers plantKeyedCount ∧ LineDeclared plantKeyedCount ∧
    LineNames plantKeyedCount ∧ LineUnasked plantKeyedCount ∧ LineReads plantKeyedCount ∧
    LineMemberCopyKeys plantKeyedCount := by decide

/-- A COPY KEYED ON A BOOLEAN LITERAL HAS NO `LookupLines`, by `carried`; if this were false, it would pass the
line. -/
theorem plantBoolLiteralCopy_refused : ¬ LookupLines plantBoolLiteralCopy :=
  fun h => (by decide : ¬ LineCarried plantBoolLiteralCopy) h.carried
/-- The boolean-literal-copy plant meets the other six lines. -/
theorem plantBoolLiteralCopy_others : LineMembers plantBoolLiteralCopy ∧ LineDeclared plantBoolLiteralCopy ∧
    LineNames plantBoolLiteralCopy ∧ LineUnasked plantBoolLiteralCopy ∧ LineReads plantBoolLiteralCopy ∧
    LineMemberCopyKeys plantBoolLiteralCopy := by decide

/-- A DEPTH-TWO COPY KEYED ON AN EARLIER COPY HAS NO `LookupLines`, by `carried` (and `declared` refuses it too); if
this were false, a depth-two copy would pass the line. -/
theorem plantCopyOnCopy_refused : ¬ LookupLines plantCopyOnCopy :=
  fun h => (by decide : ¬ LineCarried plantCopyOnCopy) h.carried
/-- The depth-two copy plant meets the remaining five lines (`members`, `names`, `unasked`, `reads`,
`memberCopyKeys`). -/
theorem plantCopyOnCopy_others : LineMembers plantCopyOnCopy ∧ LineNames plantCopyOnCopy ∧
    LineUnasked plantCopyOnCopy ∧ LineReads plantCopyOnCopy ∧ LineMemberCopyKeys plantCopyOnCopy := by decide

/-- A FORM-2 COPY WITH AN UNDECLARED ASKER OPERAND HAS NO `LookupLines`, by `declared`. -/
theorem plantForm2AskerUndeclared_refused : ¬ LookupLines plantForm2AskerUndeclared :=
  fun h => (by decide : ¬ LineDeclared plantForm2AskerUndeclared) h.declared
/-- The undeclared-asker-operand plant meets the other six lines. -/
theorem plantForm2AskerUndeclared_others : LineCarried plantForm2AskerUndeclared ∧
    LineMembers plantForm2AskerUndeclared ∧ LineNames plantForm2AskerUndeclared ∧
    LineUnasked plantForm2AskerUndeclared ∧ LineReads plantForm2AskerUndeclared ∧
    LineMemberCopyKeys plantForm2AskerUndeclared := by decide

/-- A FORM-2 COPY WITH A NOTE ASKER OPERAND HAS NO `LookupLines`, by `declared`. -/
theorem plantForm2AskerNote_refused : ¬ LookupLines plantForm2AskerNote :=
  fun h => (by decide : ¬ LineDeclared plantForm2AskerNote) h.declared
/-- The note-asker-operand plant meets the other six lines. -/
theorem plantForm2AskerNote_others : LineCarried plantForm2AskerNote ∧ LineMembers plantForm2AskerNote ∧
    LineNames plantForm2AskerNote ∧ LineUnasked plantForm2AskerNote ∧ LineReads plantForm2AskerNote ∧
    LineMemberCopyKeys plantForm2AskerNote := by decide

/-- A FORM-2 COPY WITH DIFFERING KEY TYPES HAS NO `LookupLines`, by `declared`. -/
theorem plantForm2KeyTypeDiffer_refused : ¬ LookupLines plantForm2KeyTypeDiffer :=
  fun h => (by decide : ¬ LineDeclared plantForm2KeyTypeDiffer) h.declared
/-- The differing-key-types plant meets the other six lines. -/
theorem plantForm2KeyTypeDiffer_others : LineCarried plantForm2KeyTypeDiffer ∧ LineMembers plantForm2KeyTypeDiffer ∧
    LineNames plantForm2KeyTypeDiffer ∧ LineUnasked plantForm2KeyTypeDiffer ∧
    LineReads plantForm2KeyTypeDiffer ∧ LineMemberCopyKeys plantForm2KeyTypeDiffer := by decide

/-- A FORM-2 COPY WITH AN INTEGER KEY HAS NO `LookupLines`, by `declared` (`NotBuiltIntegerKey`). -/
theorem plantForm2KeyInt_refused : ¬ LookupLines plantForm2KeyInt :=
  fun h => (by decide : ¬ LineDeclared plantForm2KeyInt) h.declared
/-- The integer-key plant meets the other six lines. -/
theorem plantForm2KeyInt_others : LineCarried plantForm2KeyInt ∧ LineMembers plantForm2KeyInt ∧
    LineNames plantForm2KeyInt ∧ LineUnasked plantForm2KeyInt ∧ LineReads plantForm2KeyInt ∧
    LineMemberCopyKeys plantForm2KeyInt := by decide

/-- A COPY WHOSE TAKEN OPERAND IS A NOTE HAS NO `LookupLines`, by `declared`. -/
theorem plantTakeNote_refused : ¬ LookupLines plantTakeNote :=
  fun h => (by decide : ¬ LineDeclared plantTakeNote) h.declared
/-- The take-note plant meets the other six lines. -/
theorem plantTakeNote_others : LineCarried plantTakeNote ∧ LineMembers plantTakeNote ∧ LineNames plantTakeNote ∧
    LineUnasked plantTakeNote ∧ LineReads plantTakeNote ∧ LineMemberCopyKeys plantTakeNote := by decide

/-- A COPY OF TWO PAIRS HAS NO `LookupLines`, by `carried`; if this were false, it would pass the line. -/
theorem plantTwoPairs_refused : ¬ LookupLines plantTwoPairs :=
  fun h => (by decide : ¬ LineCarried plantTwoPairs) h.carried
/-- The two-pairs plant meets the other six lines. -/
theorem plantTwoPairs_others : LineMembers plantTwoPairs ∧ LineDeclared plantTwoPairs ∧ LineNames plantTwoPairs ∧
    LineUnasked plantTwoPairs ∧ LineReads plantTwoPairs ∧ LineMemberCopyKeys plantTwoPairs := by decide

/-- A COPY THAT NAMES A WHOLE HAS NO `LookupLines`, by `carried`; if this were false, it would pass the line. -/
theorem plantWhole_refused : ¬ LookupLines plantWhole :=
  fun h => (by decide : ¬ LineCarried plantWhole) h.carried
/-- The whole plant meets the other six lines. -/
theorem plantWhole_others : LineMembers plantWhole ∧ LineDeclared plantWhole ∧ LineNames plantWhole ∧
    LineUnasked plantWhole ∧ LineReads plantWhole ∧ LineMemberCopyKeys plantWhole := by decide

/-- A MEMBERSHIP KEYED ON A LATER COPY HAS NO `LookupLines`, by `carried`; if this were false, a forward reference
refused by the kernel's load would pass. -/
theorem plantMemberOnLaterCopy_refused : ¬ LookupLines plantMemberOnLaterCopy :=
  fun h => (by decide : ¬ LineCarried plantMemberOnLaterCopy) h.carried
/-- The later-copy plant meets the other six lines. -/
theorem plantMemberOnLaterCopy_others : LineMembers plantMemberOnLaterCopy ∧ LineDeclared plantMemberOnLaterCopy ∧
    LineNames plantMemberOnLaterCopy ∧ LineUnasked plantMemberOnLaterCopy ∧ LineReads plantMemberOnLaterCopy ∧
    LineMemberCopyKeys plantMemberOnLaterCopy := by decide

/-- A MEMBERSHIP KEYED ON AN EARLIER MEMBERSHIP HAS NO `LookupLines`, by `carried`. -/
theorem plantMemberOnMember_refused : ¬ LookupLines plantMemberOnMember :=
  fun h => (by decide : ¬ LineCarried plantMemberOnMember) h.carried
/-- The member-on-member plant meets the other six lines. -/
theorem plantMemberOnMember_others : LineMembers plantMemberOnMember ∧ LineDeclared plantMemberOnMember ∧
    LineNames plantMemberOnMember ∧ LineUnasked plantMemberOnMember ∧ LineReads plantMemberOnMember ∧
    LineMemberCopyKeys plantMemberOnMember := by decide

/-- A MEMBERSHIP KEYED ON AN EARLIER COUNT HAS NO `LookupLines`, by `carried`. -/
theorem plantMemberOnCount_refused : ¬ LookupLines plantMemberOnCount :=
  fun h => (by decide : ¬ LineCarried plantMemberOnCount) h.carried
/-- The member-on-count plant meets the other six lines. -/
theorem plantMemberOnCount_others : LineMembers plantMemberOnCount ∧ LineDeclared plantMemberOnCount ∧
    LineNames plantMemberOnCount ∧ LineUnasked plantMemberOnCount ∧ LineReads plantMemberOnCount ∧
    LineMemberCopyKeys plantMemberOnCount := by decide

/-- A MEMBERSHIP KEYED ON AN INTEGER-TAKING COPY HAS NO `LookupLines`, by `memberCopyKeys` (`NotBuiltIntegerKey`). -/
theorem plantMemberOnIntCopy_refused : ¬ LookupLines plantMemberOnIntCopy :=
  fun h => (by decide : ¬ LineMemberCopyKeys plantMemberOnIntCopy) h.memberCopyKeys
/-- The member-on-int-copy plant meets the other six lines. -/
theorem plantMemberOnIntCopy_others : LineCarried plantMemberOnIntCopy ∧ LineMembers plantMemberOnIntCopy ∧
    LineDeclared plantMemberOnIntCopy ∧ LineNames plantMemberOnIntCopy ∧ LineUnasked plantMemberOnIntCopy ∧
    LineReads plantMemberOnIntCopy := by decide

/-- A MEMBERSHIP KEYED ON A COPY WITH DIFFERING TARGET KEY TYPE HAS NO `LookupLines`, by `memberCopyKeys`. -/
theorem plantMemberOnCopyTypeDiffer_refused : ¬ LookupLines plantMemberOnCopyTypeDiffer :=
  fun h => (by decide : ¬ LineMemberCopyKeys plantMemberOnCopyTypeDiffer) h.memberCopyKeys
/-- The differing-type chained-member plant meets the other six lines. -/
theorem plantMemberOnCopyTypeDiffer_others : LineCarried plantMemberOnCopyTypeDiffer ∧
    LineMembers plantMemberOnCopyTypeDiffer ∧ LineDeclared plantMemberOnCopyTypeDiffer ∧
    LineNames plantMemberOnCopyTypeDiffer ∧ LineUnasked plantMemberOnCopyTypeDiffer ∧
    LineReads plantMemberOnCopyTypeDiffer := by decide

/-- A MEMBERSHIP KEYED ON A COPY AGAINST A NOTE TARGET KEY HAS NO `LookupLines`, by `memberCopyKeys`. -/
theorem plantMemberOnCopyKeyNote_refused : ¬ LookupLines plantMemberOnCopyKeyNote :=
  fun h => (by decide : ¬ LineMemberCopyKeys plantMemberOnCopyKeyNote) h.memberCopyKeys
/-- The note-target chained-member plant meets the other six lines. -/
theorem plantMemberOnCopyKeyNote_others : LineCarried plantMemberOnCopyKeyNote ∧
    LineMembers plantMemberOnCopyKeyNote ∧ LineDeclared plantMemberOnCopyKeyNote ∧
    LineNames plantMemberOnCopyKeyNote ∧ LineUnasked plantMemberOnCopyKeyNote ∧
    LineReads plantMemberOnCopyKeyNote := by decide

/-- A MEMBERSHIP KEYED ON A COPY AGAINST AN UNDECLARED TARGET KEY HAS NO `LookupLines`, by `memberCopyKeys`. -/
theorem plantMemberOnCopyKeyUndeclared_refused : ¬ LookupLines plantMemberOnCopyKeyUndeclared :=
  fun h => (by decide : ¬ LineMemberCopyKeys plantMemberOnCopyKeyUndeclared) h.memberCopyKeys
/-- The undeclared-target chained-member plant meets the other six lines. -/
theorem plantMemberOnCopyKeyUndeclared_others : LineCarried plantMemberOnCopyKeyUndeclared ∧
    LineMembers plantMemberOnCopyKeyUndeclared ∧ LineDeclared plantMemberOnCopyKeyUndeclared ∧
    LineNames plantMemberOnCopyKeyUndeclared ∧ LineUnasked plantMemberOnCopyKeyUndeclared ∧
    LineReads plantMemberOnCopyKeyUndeclared := by decide

/-- NO LOOKUPS UNDER A ROW THAT TESTS A COPY's NAME HAS NO `LookupLines`, by `reads`: THE HOLE ITSELF; if this were
false, a row that tests a field no lookup writes would pass. -/
theorem plantNoLookups_refused : ¬ LookupLines plantNoLookups :=
  fun h => (by decide : ¬ LineReads plantNoLookups) h.reads
/-- The no-lookups plant meets the other six lines. -/
theorem plantNoLookups_others : LineCarried plantNoLookups ∧ LineMembers plantNoLookups ∧
    LineDeclared plantNoLookups ∧ LineNames plantNoLookups ∧ LineUnasked plantNoLookups ∧
    LineMemberCopyKeys plantNoLookups := by decide

/-- ONE NAME ON ONE ASKER BY TWO COPIES HAS NO `LookupLines`, by `names`; if this were false, a row would read one of
two values under one name. -/
theorem plantNameTwice_refused : ¬ LookupLines plantNameTwice :=
  fun h => (by decide : ¬ LineNames plantNameTwice) h.names
/-- The name-twice plant meets the other six lines. -/
theorem plantNameTwice_others : LineCarried plantNameTwice ∧ LineMembers plantNameTwice ∧
    LineDeclared plantNameTwice ∧ LineUnasked plantNameTwice ∧ LineReads plantNameTwice ∧
    LineMemberCopyKeys plantNameTwice := by decide

/-- A COPY THAT LOOKS IN AN EMITTED KIND HAS NO `LookupLines`, by `unasked`; if this were false, a copy could read a
fact a row writes, which the kernel's load refuses. -/
theorem plantEmitted_refused : ¬ LookupLines plantEmitted :=
  fun h => (by decide : ¬ LineUnasked plantEmitted) h.unasked
/-- The emitted plant meets the other six lines. -/
theorem plantEmitted_others : LineCarried plantEmitted ∧ LineMembers plantEmitted ∧ LineDeclared plantEmitted ∧
    LineNames plantEmitted ∧ LineReads plantEmitted ∧ LineMemberCopyKeys plantEmitted := by decide

/-- A COPY's NAME THAT IS AN OPERAND OF THE ASKER HAS NO `LookupLines`, by `declared`; if this were false, a maker
could write the value a row reads under the copy's name. -/
theorem plantNameOperand_refused : ¬ LookupLines plantNameOperand :=
  fun h => (by decide : ¬ LineDeclared plantNameOperand) h.declared
/-- The name-operand plant meets the other six lines. -/
theorem plantNameOperand_others : LineCarried plantNameOperand ∧ LineMembers plantNameOperand ∧
    LineNames plantNameOperand ∧ LineUnasked plantNameOperand ∧ LineReads plantNameOperand ∧
    LineMemberCopyKeys plantNameOperand := by decide

/-- MEMBERS THAT ARE NOT THE LOOKUPS' MEMBERSHIPS HAVE NO `LookupLines`, by `members`; if this were false, the model
could fill a membership the entry's lookups do not declare. -/
theorem plantMembers_refused : ¬ LookupLines plantMembers :=
  fun h => (by decide : ¬ LineMembers plantMembers) h.members
/-- The members plant meets the other six lines. -/
theorem plantMembers_others : LineCarried plantMembers ∧ LineDeclared plantMembers ∧ LineNames plantMembers ∧
    LineUnasked plantMembers ∧ LineReads plantMembers ∧ LineMemberCopyKeys plantMembers := by decide

/-- A KEY FIELD OF TYPE KIND HAS NO `LookupLines`, by `declared`; if this were false, a copy whose list the kernel's
load refuses (a text literal against an operand of type kind, `lookup_key_literal_type`) would pass the line. -/
theorem plantKeyKind_refused : ¬ LookupLines plantKeyKind :=
  fun h => (by decide : ¬ LineDeclared plantKeyKind) h.declared
/-- The key-kind plant meets the other six lines. -/
theorem plantKeyKind_others : LineCarried plantKeyKind ∧ LineMembers plantKeyKind ∧ LineNames plantKeyKind ∧
    LineUnasked plantKeyKind ∧ LineReads plantKeyKind ∧ LineMemberCopyKeys plantKeyKind := by decide

/-- A ROW KEYED ON A COPY's NAME HAS NO `LookupLines`, by `reads`; if this were false, an entry whose rule set the
kernel's load refuses would pass the line, as it did before the line split keys from tests. -/
theorem plantKeyedRow_refused : ¬ LookupLines plantKeyedRow :=
  fun h => (by decide : ¬ LineReads plantKeyedRow) h.reads
/-- The keyed-row plant meets the other six lines. -/
theorem plantKeyedRow_others : LineCarried plantKeyedRow ∧ LineMembers plantKeyedRow ∧ LineDeclared plantKeyedRow ∧
    LineNames plantKeyedRow ∧ LineUnasked plantKeyedRow ∧ LineMemberCopyKeys plantKeyedRow := by decide

/-- A ROW KEYED ON `id` OF A KIND A ROW EMITS HAS NO `LookupLines`, by `reads`; if this were false, an entry whose
rule set the kernel's load refuses (`each_reads_id_or_note`, a key `id` on a kind the evaluator writes) would pass the
line. -/
theorem plantIdOnEmitted_refused : ¬ LookupLines plantIdOnEmitted :=
  fun h => (by decide : ¬ LineReads plantIdOnEmitted) h.reads
/-- The id-on-emitted plant meets the other six lines. -/
theorem plantIdOnEmitted_others : LineCarried plantIdOnEmitted ∧ LineMembers plantIdOnEmitted ∧
    LineDeclared plantIdOnEmitted ∧ LineNames plantIdOnEmitted ∧ LineUnasked plantIdOnEmitted ∧
    LineMemberCopyKeys plantIdOnEmitted := by decide

/-- A ROW KEYED ON `id` OF A KIND NO ROW EMITS MEETS EVERY LINE, the kind a fact-maker's in the planted kinds; if this
were false, the line would refuse the key `id` everywhere, where the kernel's load takes it on a maker's kind. -/
theorem plantIdOnAsker_lines : LookupLines plantIdOnAsker := (lookupLines_iff _).mpr (by decide)

/-- A ROW KEYED ON A NOTE OPERAND HAS NO `LookupLines`, by `reads`; if this were false, an entry whose rule set the
kernel's load refuses (`each_reads_id_or_note`, a key on a note) would pass the line. -/
theorem plantKeyNote_refused : ¬ LookupLines plantKeyNote :=
  fun h => (by decide : ¬ LineReads plantKeyNote) h.reads
/-- The key-note plant meets the other six lines. -/
theorem plantKeyNote_others : LineCarried plantKeyNote ∧ LineMembers plantKeyNote ∧ LineDeclared plantKeyNote ∧
    LineNames plantKeyNote ∧ LineUnasked plantKeyNote ∧ LineMemberCopyKeys plantKeyNote := by decide

/-! ## Planted documents -/

/-- A planted fact of a kind, a status and values handed in. -/
def plFact (id kind : String) (status : Status) (values : List (String × Value)) : Fact :=
  ⟨id, kind, status, none, none, [], "pl", values⟩

/-- The known asker. -/
def plAsker : Fact := plFact "a1" "pl.ask" .known [("doc", .str "d")]

/-- The fact looked in that agrees: `cve` CVE-1, `word` present. -/
def plAgree : Fact := plFact "g1" "pl.in" .known [("cve", .str "CVE-1"), ("word", .str "present")]

/-- A second fact of the kind looked in with the same identity. -/
def plAgreeTwice : Fact := plFact "g2" "pl.in" .known [("cve", .str "CVE-1"), ("word", .str "absent")]

/-- A fact of the kind looked in that may agree: its `cve` is null, as the planted kind looked in allows. -/
def plMay : Fact := plFact "g3" "pl.in" .known [("cve", .null), ("word", .str "absent")]

/-- The gap kind of the planted documents: `syn.gap`, its withheld kind under `withheld`, its extent under `extent`. -/
def plGaps : List GapKind := [⟨"syn.gap", "withheld", "extent", [], none⟩]

/-- A gap that withholds the kind looked in (it holds no extent, so it is kind-wide). -/
def plGap : Fact := plFact "x1" "syn.gap" .known [("withheld", .str "pl.in")]

/-- The fact looked in that agrees and reads `absent` under `word`. -/
def plAgreeAbsent : Fact := plFact "g1" "pl.in" .known [("cve", .str "CVE-1"), ("word", .str "absent")]

/-- The planted rule's word for `PL-REQ` over the model's run with the planted copy filled, at no gap kind and the cap
64, among the decided words `holds` and `fails`. -/
def plWord (doc : List Fact) : String :=
  wordOfRun "pla.obligation" "PL-REQ" (modelRunAtC [plRule] [] [plWordCopy] [] 64 doc) ["holds", "fails"]

/-- THE ROAD, `holds`: where the copy reads `present` the word is `holds`; if this were false, a copy's value would not
reach the row that tests it, and no decided word would rest on a copy. -/
theorem plant_word_holds : plWord [plAsker, plAgree] = "holds" := by decide

/-- THE ROAD, `fails`: where the copy reads `absent` the word is `fails`; if this were false, the row's second line
would not be reached by the copy's other value. -/
theorem plant_word_fails : plWord [plAsker, plAgreeAbsent] = "fails" := by decide

/-- THE ROAD, `neither`: where the copy reads null (one fact agrees and another may, over a document the kernel takes
with the planted identity nullable) the word is `neither`; if this were false, a null copy would decide a word. -/
theorem plant_word_neither : plWord [plAsker, plAgree, plMay] = "neither" := by decide

/-- ROW 6: two facts of the kind looked in that agree on its identity fail the read's refusal for copies; if this
were false, the model would give a word on a document the kernel refuses. -/
theorem plant_row6 : ¬ CopiesOnce plDecls [plWordCopy] [plAsker, plAgree, plAgreeTwice] := by decide

/-- THE EDGE: of a kind looked in that declares no identity operand, two facts with no null fail the read's refusal
for copies, as the kernel's read refuses them for that alone (kernel/src/eval/lookup.rs:1025-1030, `same_identity`
997-999); if this were false, the model and the kernel would part on such a document. -/
theorem plant_no_identity : ¬ CopiesOnce [plAskDecl, ⟨"pl.in", [plValue "cve", plValue "word"], none⟩] [plWordCopy]
    [plAsker, plAgree, plAgreeTwice] := by decide

/-- ROW 7: an asker that is not known reads null; if this were false, a copy would read for an asker not known. -/
theorem plant_row7 :
    plWordCopy.value [] 64 [plFact "a1" "pl.ask" .uncertain [("doc", .str "d")], plAgree]
      (plFact "a1" "pl.ask" .uncertain [("doc", .str "d")]) = .null := by decide

/-- ROW 10 AT THE CAP 0: one agreeing fact, no other met and no gap, reads null at the cap 0; with
`plant_cap_one` the cap alone decides it, and if this were false a copy would read past the cap. -/
theorem plant_cap_zero : plWordCopy.value [] 0 [plAsker, plAgree] plAsker = .null := by decide

/-- ROW 10 AT THE CAP 1: the same document reads the agreeing fact's value at the cap 1; if this were false, the cap 1
would withhold the one fact it admits. -/
theorem plant_cap_one : plWordCopy.value [] 1 [plAsker, plAgree] plAsker = .str "present" := by decide

/-- A COPY's VALUE WITH NO CAP: `WordCopy.value` with the cap's conjunct taken out. -/
def capFreeValue (c : WordCopy) (gaps : List GapKind) (doc : List Fact) (f : Fact) : Value :=
  if f.status = .known ∧ c.leftNull f = false then
    let met := doc.filter (fun g => g.kind == c.inKind && !c.differs f g)
    let held := withholding gaps c.inKind doc
    if held = [] then
      match met with
      | [g] => if g.status = .known ∧ c.agrees f g = true
          then (g.value? c.take).getD .null else .null
      | _ => .null
    else .null
  else .null

/-- THE CAP DECIDES 0 AGAINST 1 AND NOTHING AT 1 OR MORE: for every copy, gap kinds, document, fact and cap of 1 or
more, a copy's value is the capless one, as a value is read only where the facts met are one (`| [g]`) and no gap
withholds (`held = []`), so the facts met with the gaps are one and within every cap of 1 or more; if this were
false, a cap of 1 or more would withhold a value the model reads. -/
theorem value_cap_free (c : WordCopy) (gaps : List GapKind) (doc : List Fact) (f : Fact) {cap : Nat}
    (hcap : 1 ≤ cap) : c.value gaps cap doc f = capFreeValue c gaps doc f := by
  unfold WordCopy.value capFreeValue
  by_cases hk : f.status = .known
  · by_cases hl : c.leftNull f = false
    · simp only [hk, hl, and_self, ↓reduceIte]
      generalize doc.filter (fun g => g.kind == c.inKind && !c.differs f g) = met
      generalize withholding gaps c.inKind doc = held
      match met with
      | [] => simp
      | [g] =>
        by_cases hh : held = []
        · subst hh
          have h1 : [g].length + ([] : List Fact).length ≤ cap := by simpa using hcap
          simp only [h1, and_self, ↓reduceIte]
        · simp only [hh, false_and, ↓reduceIte]
      | _ :: _ :: _ => simp
    · simp [hl]
  · simp only [hk, false_and, ↓reduceIte]

/-- ROW 11: one fact agrees, none may, no gap: the value under `take`; if this were false, Form 1 would not
read its one agreeing fact. -/
theorem plant_row11 : plWordCopy.value [] 64 [plAsker, plAgree] plAsker = .str "present" := by decide

/-- ROW 12: one fact agrees and another may, over a document the kernel takes with the planted identity nullable:
null; if this were false, a copy would read where another fact may agree. -/
theorem plant_row12 : plWordCopy.value [] 64 [plAsker, plAgree, plMay] plAsker = .null := by decide

/-- ROW 13: a gap withholds the kind looked in: null; if this were false, a copy would read under a gap. -/
theorem plant_row13 : plWordCopy.value plGaps 64 [plAsker, plAgree, plGap] plAsker = .null := by decide

/-- ROW 15: a null value under `take` is pushed under the copy's name like any value; if this were false, a null
copy would be dropped and a row would read a name the fill did not write. -/
theorem plant_row15 :
    (copiedFact [] [] [plWordCopy] 64 [plAsker, plFact "g1" "pl.in" .known [("cve", .str "CVE-1"), ("word", .null)]]
      plAsker).value? "pl_word" = some .null := by decide

/-! ## Form-2 operand-key, integer-take and boolean-take planted documents -/

/-- A Form-2 planted asking kind: identity `doc` and nullable value operand `ref` (matching `host-access`'s nullable
`rule_excl`/`rule_incl` operand keys). -/
def plAsk2Decl : KindDecl :=
  ⟨"pl.ask", [plIdent "doc", ⟨"ref", .string, true, none, .value, none, none⟩], none⟩

/-- The Form-2 planted declarations. -/
def plForm2Decls : List KindDecl := [plAsk2Decl, plInDecl]

/-- A Form-2 copy in the model's form: `pl.ask` copies `pl_word` from `pl.in.word` keyed on `pl.ask.ref = pl.in.cve`. -/
def plForm2WordCopy : WordCopy := ⟨"pl.ask", "pl_word", "pl.in", .operand "ref", "cve", "word"⟩

/-- A second looked-in fact with a distinct key `CVE-2` and value `absent`. -/
def plAgree2Absent : Fact := plFact "g2" "pl.in" .known [("cve", .str "CVE-2"), ("word", .str "absent")]

/-- The planted rule's word for `PL-REQ` over the model's run with the Form-2 copy filled. -/
def plForm2Word (doc : List Fact) : String :=
  wordOfRun "pla.obligation" "PL-REQ" (modelRunAtC [plRule] [] [plForm2WordCopy] [] 64 doc) ["holds", "fails"]

/-- FORM 2 ROAD, `holds`: asker operand `ref` = `CVE-1` selects `plAgree` (`present`) and decides `holds`. -/
theorem plant_form2_word_holds :
    plForm2Word [plFact "a1" "pl.ask" .known [("doc", .str "d1"), ("ref", .str "CVE-1")], plAgree, plAgree2Absent]
      = "holds" := by decide

/-- FORM 2 ROAD, `fails`: asker operand `ref` = `CVE-2` selects `plAgree2Absent` (`absent`) and decides `fails`. -/
theorem plant_form2_word_fails :
    plForm2Word [plFact "a1" "pl.ask" .known [("doc", .str "d1"), ("ref", .str "CVE-2")], plAgree, plAgree2Absent]
      = "fails" := by decide

/-- FORM 2 `left_null` (null operand): asker operand `ref` = null reads null (`leftNull = true`) and decides
`neither`. -/
theorem plant_form2_word_null_asker :
    plForm2Word [plFact "a1" "pl.ask" .known [("doc", .str "d1"), ("ref", .null)], plAgree] = "neither" := by decide

/-- FORM 2 `left_null` (absent operand): asker without `ref` reads null (`leftNull = true`) and decides `neither`. -/
theorem plant_form2_word_absent_asker :
    plForm2Word [plFact "a1" "pl.ask" .known [("doc", .str "d1")], plAgree] = "neither" := by decide

/-- FORM 2 `left_null` (withheld asker text): asker operand `ref` carrying U+00A0 + `<withheld: path>` reads
`leftNull = true` via `pairOf` and decides `neither`, even against a target carrying the same text. -/
theorem plant_form2_word_withheld_asker :
    plForm2Word
      [plFact "a1" "pl.ask" .known [("doc", .str "d1"), ("ref", .str "\u00a0<withheld: path>")],
       plFact "g1" "pl.in" .known [("cve", .str "\u00a0<withheld: path>"), ("word", .str "present")]]
      = "neither" := by decide

/-- FORM 2 WITHHELD TARGET: a second `pl.in` fact carrying U+001C + `[collect_pg: withheld]` reads unknown via `pairOf`
(may agree alongside `plAgree`), so the Form-2 copy reads null and decides `neither`. -/
theorem plant_form2_word_withheld_target :
    plForm2Word
      [plFact "a1" "pl.ask" .known [("doc", .str "d1"), ("ref", .str "CVE-1")],
       plAgree,
       plFact "g2" "pl.in" .known [("cve", .str "\u001c[collect_pg: withheld]"), ("word", .str "absent")]]
      = "neither" := by decide

/-- FORM 2 PLAIN TWIN (U+200B outside `withheldTrimSet`): U+200B + `<withheld: path>` is an ordinary text on both sides
and agrees to decide `holds`. -/
theorem plant_form2_word_zwsp_plain :
    plForm2Word
      [plFact "a1" "pl.ask" .known [("doc", .str "d1"), ("ref", .str "\u200b<withheld: path>")],
       plFact "g1" "pl.in" .known [("cve", .str "\u200b<withheld: path>"), ("word", .str "present")]]
      = "holds" := by decide

/-- FORM 2 MISS: asker operand `ref` = `CVE-9` matches no `pl.in` fact and decides `neither`. -/
theorem plant_form2_word_miss :
    plForm2Word [plFact "a1" "pl.ask" .known [("doc", .str "d1"), ("ref", .str "CVE-9")], plAgree] = "neither" := by
  decide

/-- FORM 2 MAY AGREE: `plAgree` agrees and `plMay` (`cve = null`) may agree -> null, deciding `neither`. -/
theorem plant_form2_word_may :
    plForm2Word [plFact "a1" "pl.ask" .known [("doc", .str "d1"), ("ref", .str "CVE-1")], plAgree, plMay]
      = "neither" := by decide

/-- FORM 2 ROW 7: uncertain asker reads null even when `ref` matches `plAgree`. -/
theorem plant_form2_row7_uncertain :
    plForm2WordCopy.value [] 64
      [plFact "a1" "pl.ask" .uncertain [("doc", .str "d1"), ("ref", .str "CVE-1")], plAgree]
      (plFact "a1" "pl.ask" .uncertain [("doc", .str "d1"), ("ref", .str "CVE-1")]) = .null := by decide

/-- FORM 2 ROW 13: a kind-wide gap withholding `pl.in` makes the Form-2 copy read null. -/
theorem plant_form2_row13_gap :
    plForm2WordCopy.value plGaps 64
      [plFact "a1" "pl.ask" .known [("doc", .str "d1"), ("ref", .str "CVE-1")], plAgree, plGap]
      (plFact "a1" "pl.ask" .known [("doc", .str "d1"), ("ref", .str "CVE-1")]) = .null := by decide

/-- FORM 2 ROW 6 (asker identity twice): two `pl.ask` facts sharing identity `doc` fail `CopiesOnce`. -/
theorem plant_form2_row6_asker_twice :
    ¬ CopiesOnce plForm2Decls [plForm2WordCopy]
      [plFact "a1" "pl.ask" .known [("doc", .str "d1"), ("ref", .str "CVE-1")],
       plFact "a2" "pl.ask" .known [("doc", .str "d1"), ("ref", .str "CVE-2")], plAgree] := by decide

/-- FORM 2 ROW 6 (looked-in identity twice): two `pl.in` facts sharing identity `cve` fail `CopiesOnce`. -/
theorem plant_form2_row6_in_twice :
    ¬ CopiesOnce plForm2Decls [plForm2WordCopy]
      [plFact "a1" "pl.ask" .known [("doc", .str "d1"), ("ref", .str "CVE-1")], plAgree, plAgreeTwice] := by decide

/-- A planted table that tests an integer copy `pl_major` with `.cmp`: `>= 13` reads `holds`, `< 13` reads `fails`. -/
def plIntTable : PrecedenceTable :=
  ⟨[⟨1, [⟨.cmp, ⟨"pl_major"⟩, "13", [], some .ge⟩], .selection, some "holds"⟩,
    ⟨2, [⟨.cmp, ⟨"pl_major"⟩, "13", [], some .lt⟩], .selection, some "fails"⟩]⟩

/-- A planted rule over `pl.ask` testing `pl_major` via `.cmp` and stamping `PL-REQ`. -/
def plIntRule : EachRule :=
  ⟨plRow "pl-int" "pla.obligation", ["pl.ask"], "pl.ask", .source, [⟨⟨"doc"⟩, .string⟩], plIntTable, plStamp, [], 1⟩

/-- A copy taking an integer operand `major` from `pl.in`. -/
def plIntWordCopy : WordCopy := ⟨"pl.ask", "pl_major", "pl.in", .literal "declaration", "cve", "major"⟩

/-- The integer-take rule's word over the model's run with `plIntWordCopy` filled. -/
def plIntWord (doc : List Fact) : String :=
  wordOfRun "pla.obligation" "PL-REQ" (modelRunAtC [plIntRule] [] [plIntWordCopy] [] 64 doc) ["holds", "fails"]

/-- INTEGER TAKE VALUE (negative): `plIntWordCopy.value` preserves `.int (-5)` directly, proved by `decide`. -/
theorem plant_int_value_neg :
    plIntWordCopy.value [] 64
      [plAsker, plFact "g1" "pl.in" .known [("cve", .str "declaration"), ("major", .int (-5))]]
      plAsker = .int (-5) := by decide

/-- INTEGER TAKE RENDER (negative): `copiedFact` renders `.int (-5)` as `some "-5"` via `Value.render`, proved by
`decide`. -/
theorem plant_int_render_neg :
    (copiedFact [] [] [plIntWordCopy] 64
      [plAsker, plFact "g1" "pl.in" .known [("cve", .str "declaration"), ("major", .int (-5))]]
      plAsker).getV "pl_major" = some "-5" := by decide

/-- INTEGER TAKE ROAD, `holds`: `major = 16` satisfies `cmp >= 13` and decides `holds` (`decide_cbv` reduces
`Predicate.bound?`'s `String.toInt?` with a kernel-checked proof term, as in profiles/PgDeclaredSu1Witness.lean). -/
theorem plant_int_word_holds :
    plIntWord [plAsker, plFact "g1" "pl.in" .known [("cve", .str "declaration"), ("major", .int 16)]]
      = "holds" := by decide_cbv

/-- INTEGER TAKE ROAD, `fails`: `major = 12` satisfies `cmp < 13` and decides `fails` (via `decide_cbv`). -/
theorem plant_int_word_fails :
    plIntWord [plAsker, plFact "g1" "pl.in" .known [("cve", .str "declaration"), ("major", .int 12)]]
      = "fails" := by decide_cbv

/-- INTEGER TAKE ROAD, negative integer `fails`: `major = -5` satisfies `cmp < 13` and decides `fails` (via
`decide_cbv`). -/
theorem plant_int_word_neg_fails :
    plIntWord [plAsker, plFact "g1" "pl.in" .known [("cve", .str "declaration"), ("major", .int (-5))]]
      = "fails" := by decide_cbv

/-- INTEGER TAKE ROAD, null: `major = null` reads unknown under `cmp` and decides `neither` (via `decide_cbv`). -/
theorem plant_int_word_null :
    plIntWord [plAsker, plFact "g1" "pl.in" .known [("cve", .str "declaration"), ("major", .null)]]
      = "neither" := by decide_cbv

/-- A planted table that tests a boolean copy `pl_flag` via `.literal`: `"true"` reads `holds`, `"false"` reads
`fails`. -/
def plBoolTable : PrecedenceTable :=
  ⟨[⟨1, [⟨.literal, ⟨"pl_flag"⟩, "true", [], none⟩], .selection, some "holds"⟩,
    ⟨2, [⟨.literal, ⟨"pl_flag"⟩, "false", [], none⟩], .selection, some "fails"⟩]⟩

/-- A planted rule over `pl.ask` testing `pl_flag` via `.literal` and stamping `PL-REQ`. -/
def plBoolRule : EachRule :=
  ⟨plRow "pl-bool" "pla.obligation", ["pl.ask"], "pl.ask", .source, [⟨⟨"doc"⟩, .string⟩], plBoolTable, plStamp, [], 1⟩

/-- A Form-2 copy taking a boolean operand `flag` from `pl.in` keyed on `pl.ask.ref = pl.in.cve`. -/
def plBoolWordCopy : WordCopy := ⟨"pl.ask", "pl_flag", "pl.in", .operand "ref", "cve", "flag"⟩

/-- The boolean-take rule's word over the model's run with `plBoolWordCopy` filled. -/
def plBoolWord (doc : List Fact) : String :=
  wordOfRun "pla.obligation" "PL-REQ" (modelRunAtC [plBoolRule] [] [plBoolWordCopy] [] 64 doc) ["holds", "fails"]

/-- BOOLEAN TAKE ROAD, `holds`: `flag = true` renders `"true"` and decides `holds`. -/
theorem plant_bool_word_holds :
    plBoolWord [plFact "a1" "pl.ask" .known [("doc", .str "d1"), ("ref", .str "SELECT")],
      plFact "g1" "pl.in" .known [("cve", .str "SELECT"), ("flag", .bool true)]] = "holds" := by decide

/-- BOOLEAN TAKE ROAD, `fails`: `flag = false` renders `"false"` and decides `fails`. -/
theorem plant_bool_word_fails :
    plBoolWord [plFact "a1" "pl.ask" .known [("doc", .str "d1"), ("ref", .str "SELECT")],
      plFact "g1" "pl.in" .known [("cve", .str "SELECT"), ("flag", .bool false)]] = "fails" := by decide

/-- BOOLEAN TAKE ROAD, null: `flag = null` renders `none` and decides `neither`. -/
theorem plant_bool_word_null :
    plBoolWord [plFact "a1" "pl.ask" .known [("doc", .str "d1"), ("ref", .str "SELECT")],
      plFact "g1" "pl.in" .known [("cve", .str "SELECT"), ("flag", .null)]] = "neither" := by decide

end Assure.ModelWord
