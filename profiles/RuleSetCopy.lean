import profiles.RuleSetLookups
import profiles.RuleSetCheck

/-! THE TWO FORMS OF A COPY LOOKUP THE MODEL CARRIES, and the model's fill of them: a copy whose key is one pair, its
asker's side either a text literal (Form 1) or a declared operand of the asking kind (Form 2, reading no lookup of
that kind), with no `whole` (`CopyKey`, `WordCopy`, read off a declared `Copy` by `Copy.wordCopy?`); the line that
refuses every lookup the model does not know (`Lookup.Carried`: depth-1 copies in the two forms, memberships keyed on
literals, non-lookup operands, or earlier carried depth-1 copies of the same asker via `earlierCopies`, and zero-key
counts whose document-refusal lines stand in profiles/RuleSetCount.lean); what is decided of a carried copy and of a
membership's earlier-copy key pairs against the kinds' declarations (`WordCopy.DeclaredIn`,
`Member.CopyKeysDeclaredIn`); the condition on the document that the read's refusal of two facts of one kind gives
(`CopiesOnce`); the value a copy hands the rows (`WordCopy.value`); and the document as the rows see it with the
copies filled before the memberships so a membership keyed on an earlier copy reads its fill (`copiedFact`,
`seenByModelC`), the model's run over it (`modelRunC`) and the check of that run (`checkRunFilledC`). At no copies
each is the tree's own (`seenByModelC_nil`, `modelRunC_nil`, `checkRunFilledC_nil`).

WHAT THE COMMENTS ARE. A comment of this file that describes the Rust is a description held by the paths, lines and
sums it names and is no proof (as profiles/RuleSetFill.lean's). A citation is a path, a colon and lines; `lookup.rs`,
`run.rs`, `kinds.rs` and `admit.rs` are under kernel/src/eval, and their lines are those of the files whose bytes have
these sums:
  kernel/src/eval/lookup.rs  sha256 1aa822ed1b0b42dcdc659688d3651f6ae9ebd0c7fa58a245c3dc8a24a8cda480
  kernel/src/eval/run.rs     sha256 906614b281df5e651ce89008432546a92c9fdad1fadbbba053faaaaad0b395c2
  kernel/src/eval/kinds.rs   sha256 4a7f2879037eb1d564fd7a935a85d3f4e32394df6aee9d47f6f24b6142f6efea
  kernel/src/eval/admit.rs   sha256 73cfd1b8cb482d1c4097db8decb2e49073d83502215ed7a8ab86e9e0e4217021

THE KERNEL'S ACCOUNT OF A COPY, by reading. A copy is filled once, on the facts document as read, after its checks
and before any row (lookup.rs:1007-1069; run.rs:683-685): facts in document order, a kind's lookups in declared
order, a copy's value pushed onto a clone of the asker so a later lookup of that kind keyed on it reads it
(lookup.rs:1049-1067). Rows of the fourteenth operator alone read the run's facts with every fill after the fact's
own values (run.rs:468-478, 726). A pair differs where both values are present, not null, not a withheld text
(`is_withheld_text`, lookup.rs:979-982) and unequal, and is unknown where either side is absent, null or a withheld
text; a literal is never null and reads withheld only where written as a withheld text (lookup.rs:954-992,
1295-1304). The taken value is copied as it stands (lookup.rs:829-835, 1345). The cases:
  1  the name is a fixed field's, an operand's of the asking kind, or another lookup's: list refused (598-603)
  2  a `none` or `some` key; `take` no operand of the kind looked in, or a note: list refused (581-592, 829-835)
  3  a literal against a note or an integer, of another type, outside a closed list: list refused (635-640, 800-816)
  4  the asking kind or the kind looked in is a kind the kinds' declarations give to the evaluator (its declared
     writer, kinds.rs:490-494), or is the gap kind: list refused (730-731, 733-734, 740-741, 743-744)
  5  `whole` owed and absent, or written unowed: list refused (837-849)
  6  two facts of one such kind (asking, or looked in) agree on the whole identity by `same_identity` (997-999,
     kept separate from `pair` so two facts holding one withheld text on every identity operand still refuse):
     document refused (1010-1032)
  7  the asker is not known, or a key's asker side is absent, null or a withheld text (`left_null`, 1295-1304):
     null (1331-1333)
  8  MET: the facts looked in of which no pair differs; AGREE: met, known, agreeing; MAY: the rest (984-992, 1095-1108)
  9  GAPS: the kind-wide gaps that withhold the kind looked in (1109, 1188-1201)
  10 agree, may and gaps above the cap (64): null, the cap passed (76, 1335-1338)
  11 one agrees, none may, no gap: the value under `take`; null where there is none or it is null (1343-1347)
  12 none agrees; two or more agree; one agrees and another may: null (1343, 1348)
  13 as 11 but a gap stands, the kind looked in listed or the key part of its identity: null (1205-1207, 1339-1343)
  14 as 13, the key the whole identity and the kind read from source: THE VALUE (891-895, 1339-1343)
  15 a null value: pushed like any value (1062-1065; run.rs:472-475)
  16 a row of the fourteenth operator keys on a name that is no reserved name (kinds.rs:67) and no operand of its
     relation's kind, a copy's name among them; or on a note, or on `id` of a kind the evaluator writes: rule set
     refused, `each_key_undeclared` and `each_reads_id_or_note` (admit.rs:486-494). A row may TEST a copy in its
     table; it may not key on one.
`WordCopy.value` is rows 7 to 13 and 15 (including `left_null` at row 7, lookup.rs:1295-1304, 1331-1333, where an
asker side is absent, null or a withheld text); `CopiesOnce` is row 6; row 14 is the model's null (THE NOT-HELD LIST,
2). Of the
closed lines of an entry (profiles/ModelWordEntry.lean, `LookupLines`): `declared`, `names` and `unasked` hold row 1,
row 3's type and row 4 (`unasked` holds row 4 for the kinds a row of the entry's run emits, and no more: THE NOT-HELD
LIST, 9), and `declared` holds row 2's `take` a note and the key's types (`keyPairDeclared`): for a text literal the
key field is an operand of type string and no note (`keyTextOperand`; lookup.rs:758-761, 800-815, where a text literal
against a kind, a reference, an integer or a note is refused); for an asker operand both sides are declared operands
of their kinds, neither a note, neither of type integer (`NotBuiltIntegerKey`, lookup.rs:795), and both of one type
(`KeyTypesDiffer`, lookup.rs:792); the taken field is any operand of the kind looked in that is no note
(`takeOperand`; lookup.rs:829-835, taking string, kind, reference, integer or boolean, each rendered by `Value.render`
in grammar/Ops.lean and integer values tested directly by `.cmp` in `Predicate.holds`); `reads` holds row 16, the
kernel's rule for keys alone, but for a key `id` on a kind the evaluator writes that no row of the entry emits (THE
NOT-HELD LIST, 7; what a row tests, 8). The rest of rows 1 to 5 (a closed list, the gap kind, `whole`) is the load's.
Of the six lines, `members`, `declared` and `names` are premises of a theorem (`LookupLines.copy_read`), and
`carried`, `unasked` and `reads` of none: they are held by being decided for every entry and by the plants of
profiles/RuleSetCopyPlants.lean alone, so nothing stated says, for one, that every copy an entry lists is among its
copies.

THE EDGE, A KIND WITH NO IDENTITY OPERAND: as `CopiesOnce` is written, any two facts of such a kind fail it. That is
the kernel's read too: lookup.rs:1026-1027 asks `ident.iter().all(..)` (by `same_identity`, 997-999) over the kind's
identity operands, which is true over none, so a second fact of the kind refuses the document (lookup.rs:1029-1030).

THE NOT-HELD LIST.
1. THAT THE MODEL OF A COPY AGREES WITH THE KERNEL BEYOND THE CASES RUN. No statement ties `WordCopy.value` to
   lookup.rs:1330-1349. Held: the table above read against the definition row by row, `WordCopy.value_read`, and
   the decided lines over planted documents of profiles/RuleSetCopyPlants.lean for rows 6, 7, 10 (the cap 0
   against 1; and `value_cap_free`, proved: no cap of 1 or more decides a value), 11, 12, 13 and 15, and for the
   road a copy's value, a row's test of it and a decided word (`plant_word_holds`, `plant_word_fails`,
   `plant_word_neither`).
   For observed PostgreSQL no real input reaches rows 6, 7, 10, 12, 13 or 15 while its makers succeed, as these
   files of the tree read: of the asking kind, kernel/src/po/release_num.rs:1 ("one fact, always written"), `make`
   at 17, status known at 24; the profile's input and the kinds check, kernel/src/po/mod.rs:269-278 (`input`) and
   282-286 (`known`); of the kind looked in, kernel/src/po/cve_precondition.rs (a constant of four distinct ids at
   26-31, `make` at 33, status known at 43). The fifth copy's two makers: kernel/src/po/collection_privilege.rs
   (`make` at 260, status known at 270) and kernel/src/po/repl_doc.rs (`make` at 43, status known at 59).
2. ROW 14 of the cases: the kernel reads the value where the model reads null. Under the one shape it costs silence,
   never a second word: the row that tests the copy reads neither yes nor no (profiles/RuleSetRun.lean), so its answer
   is not known unless an earlier line decides. No planted line shows it; a gate row over the kinds file's
   listings is to hold it out.
3. Which gaps withhold a kind: the model's test and the kernel's are not proved one (profiles/RuleSetFill.lean).
   UNDER THE PREMISE THAT THE GAP KINDS ARE TYPED BY HAND: until they are held to the tree's printed vocabulary term,
   under that premise alone a copy gives the model a value where the kernel reads null, and the model's word is
   then a `fails` the kernel did not answer; it shows as a record that does not match, never as a served word.
4. The model pushes copies' fills onto the written fact, then evaluates and pushes memberships' fills, each copy read
   off the written fact alone; the kernel pushes in declared order, appending each copy's fill to the asker clone for
   later lookups (lookup.rs:1054-1066). Equal in every read by name while lookup names are apart (`LookupLines.names`),
   no copy name is an operand of its asker (`WordCopy.DeclaredIn`), every carried copy reads no lookup of its asker
   (depth 1), and every carried membership keys only on literals, non-lookup operands, or earlier carried depth-1
   copies (`Lookup.Carried`, `earlierCopies`): a later copy's fill on the asker clone cannot be read by an earlier
   membership or by any copy. A copy keyed on any lookup of the same asker, a membership keyed on a later copy, an
   earlier membership, a count, or an uncarried copy, and any keyed count (`key ≠ []`) are refused by `Lookup.Carried`
   and not modelled.
5. An entry's `lookups` is typed in the entry, as its members are: a list that leaves out a lookup no row reads is
   not refused.
6. `CopiesOnce` reads texts where the kernel compares values by `same_identity` (lookup.rs:997-999, 1025-1028); the
   fixed names are six (`fixedNames`) and the names an operand may not take seven (`reservedNames`, the kernel's), and
   a copy's name is held off the seven. A fill's record (lookup.rs:914-932) is not modelled. No requirement's sentence
   is stated of
   an entry's id over the widened run. What a null copy does to a row: the row's literal test reads neither yes nor
   no, and the line that tests it is the firing line with no member to rest on, so the answer is not known unless an
   earlier line decides (by reading).
7. A ROW's KEY, against row 16: `reads` takes for a key a fixed name or an operand of the relation's kind that is no
   note, never a lookup's name, and never `id` on a kind a row of the entry's run emits (`KeyTaken`,
   profiles/ModelWordEntry.lean), every such kind being the evaluator's in a rule set the load takes (a row of the
   fourteenth operator that emits a maker's kind is refused, admit.rs:257-263). Where the two differ the line is the
   narrower but once: the kernel takes a key `evidence` (seven reserved names, kinds.rs:67) and the line refuses it
   (six fixed names); and A FORM LEFT (item 9 is another, of the same cause): a key `id` on a kind the kinds'
   declarations give to the evaluator (kinds.rs:490-494) and no row of the entry emits, which the kernel refuses
   (admit.rs:488-490) and the line takes, as no declaration of the model types a kind's writer (`KindDecl` holds a
   kind, its operands and a count operand).
   What it costs, as a run of the model over rule sets of that form showed it: over three documents with no fact of
   that kind the model's word is `neither`, and over two that carry one it is `fails` and `holds`, where the
   kernel's load refuses the rule set (`each_reads_id_or_note`, admit.rs:374 and 488-490), so no kernel run writes a
   facts file. THE KERNEL's LOAD OF A RULE SET OF THAT FORM REFUSES IT, and the line it prints is
   `eval: refused: row <n> (<rule id>), column parameters: key <i>: ` and then the text of `each_reads_id_or_note`,
   `the row keys or tests the id of a kind the evaluator writes, or a note` (the line's form,
   kernel/src/eval/mod.rs:53-68; the column and the place, admit.rs:489 and 211-213; the text, admit.rs:168).
   No row of the tree's kernel groups (ci/spec/kernel_*/ROWS.json) holds that refusal on that form, and
   no row of ci/spec loads through the kernel every profile folder the table has an entry for: the rows the job
   `spec-kernel-rows` of .github/workflows/spec.yml runs load, through the kernel, frozen copies of the five rule
   sets under `pg-declared` (the groups kernel_pd_major and kernel_pd_tls, row `kernel_pd_major/MA-A1-v2`), and no
   row loads the folders of the entries under `mysql-declared` and `http-observed`. So the form is not held outside
   these lines by a row of this tree.
8. A ROW's TESTS, against the load: `reads` holds the kernel's rule for KEYS alone (row 16). What a row's table tests
   is held to `NameWritten` (profiles/ModelWordEntry.lean: a fixed name, an operand of the relation's kind, a note
   among them, or a lookup's name), and the load refuses three tests it takes: a test of a reserved name
   (`each_predicate_on_reserved`, admit.rs:475-477), a test of a note operand (`each_reads_id_or_note`,
   admit.rs:478-480), and whatever the values code's check of a predicate refuses (admit.rs:481-483). None of the
   three is held: the third is open-ended, and a line that held two of three would read as holding the load. What it
   costs: an entry listed with such a row has a rule set the kernel's load refuses, so no kernel run writes its facts
   file, while the model answers a decided word over a document. Each of the three is refused by the load alone, by
   the ids above; the cases of kernel/cases/admit-each show each refusal (`PLANT-BAR-FIXED` and `PLANT-BAR-EVIDENCE`,
   `PLANT-E-NOTE`, `PLANT-PREDICATE-CHECK`), and no row of the tree's kernel groups holds one. The line the load
   prints for each is `eval: refused: row <n> (<rule id>), column parameters: table row <i>, predicate <j>: ` and
   then the refusing way's text: for a reserved name, `each_predicate_on_reserved` (refused at admit.rs:475-477),
   `a predicate of the table is on a reserved name (a fixed field or evidence)` (admit.rs:167); for a note operand,
   `each_reads_id_or_note` (refused at admit.rs:478-480),
   `the row keys or tests the id of a kind the evaluator writes, or a note` (admit.rs:168); and for the third, the
   text of the way the values code's check returns (`check_predicate_in`, kernel/src/eval/values.rs:700), which
   admit.rs:481-483 prints as it stands (`w.text()`). As item 7 says, no row of ci/spec loads every listed profile's
   folder through the kernel, so none of the three is held so either.
   A row of the fourteenth operator over a kind the evaluator writes and no row emits, with no key `id`, is refused
   by the load for the fold's expected list, for the length of the answer's id, or, where the row keys on an operand
   of its relation's kind, for its emit kind (`each_emit_undeclared`, refused at admit.rs:637-639, its text at 175:
   `the row's emit kind does not declare exactly the answer's operands with their types and sorts`); the six lines
   claim none of the three.
9. A LOOKUP ON OR INTO A KIND OF THE EVALUATOR's THAT NO ROW EMITS, against row 4: a lookup, a copy or a membership,
   asked by, or looking in, a kind the kinds' declarations give to the evaluator (kinds.rs:490-494) and no row of the
   entry's run emits. `unasked` reads the kinds the rows of the run emit, so it is true of such a lookup; the kernel
   reads the kind's declared writer, and its load refuses the vocabulary list, by `lookup_on_emitted` for the asking
   kind (lookup.rs:730-731) and by `lookup_into_emitted` for the kind looked in (lookup.rs:743-744). The line it
   prints is `eval: refused: the vocabulary list: kind <kind>: lookup <name>: ` and then, for the asking kind,
   `lookup_on_emitted: a lookup on a kind a row emits`, and for the kind looked in,
   `lookup_into_emitted: a lookup into a kind a row emits` (the line's form, kernel/src/eval/mod.rs:53-68 and
   lookup.rs:722-723; the ids, lookup.rs:264-265; the texts, lookup.rs:340-341). No row of the tree's kernel groups
   holds either refusal: no rows file under ci/spec holds either id or either text.
   What it costs, as runs of the model and of the kernel showed it over three rule sets of that form, each written on
   the kernel's own copy case (kernel/cases/copy-rows) beside a fourth that declares the same evaluator's kind and
   asks no lookup on it or into it: of a copy asked by such a kind, of the case's copy pointed to look in such a kind,
   and of a membership asked by such a kind, the six lines are all true and decided, and `LookupLines` is proved of
   each by `decide`; the kernel's load refuses every document under each of the three; under the fourth the kernel
   takes four documents, and over two of them the model's words are `fails` and `holds` for the copy asked by such a
   kind and for the membership, the kernel's own words there under the fourth, while for the copy that looks in such
   a kind the model's word is `neither` over all four and decided only over documents that carry a fact of that kind,
   which the kernel refuses under the fourth (`fact <i>: its kind is one the evaluator writes`). So the model's
   decided words there stand over a rule set no kernel run takes.
   For a membership this is the standing line on answers that every entry carried before copies (`answers_unasked`
   of `EntryLines`, profiles/ModelWordEntry.lean), which reads the kinds the run's rows emit as `unasked` does: that
   half is older than the copies.
   An entry whose rule set has this form is an entry whose profile folder the kernel's load refuses, and, as item 7
   says, no row of ci/spec loads every listed profile's folder through the kernel, so today the form is held out of
   the table by a run of the built kernel over the entry's folder when the entry is listed, and by no gate. None of
   the fifteen entries of the table (`entries`, profiles/ModelWordTable.lean) has the form: every lookup of each is a
   membership, or for `pgObservedBaselineEntry` (five Form 1 copies) and `pgDeclaredTlsEntry` (thirty-two Form 1 and
   Form 2 copies) a copy in one of the two forms the model carries, whose asking kind and kind looked in are kinds that
   a kinds file of the profile or of the tree's vocabulary gives to fact makers.
   Two entries of the table carry copies: `pgObservedBaselineEntry`, five (`pgObservedBaselineEntry_copies`, and
   `entryFor_copies_of_pgObserved`), and `pgDeclaredTlsEntry`, thirty-two (`pgDeclaredTlsEntry_copies`). No other entry
   carries a copy: for each of the thirteen others the theorem `<entry>_copies`, `<entry>.copies = []`, is proved by
   `decide`, and of every entry an id is answered from outside `pg-observed` and `pg-declared`'s TLS ids the table's
   `entryFor_copies_of_copyless` says it; and `.copies` holds an entry's copies in the
   two forms the model carries, while that an entry holds no copy outside those forms is the line `carried` of
   `LookupLines`, which every entry proves, and every lookup of the thirteen others is a membership.
   An entry that carries a copy is to be listed in the
   table only once a row of the tree's kernel groups holds each of the two refusals, `lookup_on_emitted` and
   `lookup_into_emitted`: until then the refusal that stops a rule set of this form is the kernel's alone, and no row
   shows it.
   Its cause is item 7's: no declaration of the model types a kind's writer. The forms of items 7 and 9 were found by
   a search of rule sets written for the purpose; that they are the only ones is not said here. -/

namespace Assure.RuleSet

open Assure.Vocab Assure.Ops

/-! ## The forms carried -/

/-- THE ASKER's SIDE OF A CARRIED COPY's ONE PAIR: a text literal (Form 1) or an operand name of the asking kind
(Form 2). -/
inductive CopyKey where
  | literal (s : String)
  | operand (n : String)
  deriving DecidableEq, Repr

/-- The asker's side of a carried copy read on the asker fact: the text literal as a string value, or the fact's own
value under the operand's name (`none` where absent), matching kernel/src/eval/lookup.rs:958-963 (`left_of`). -/
def CopyKey.read (k : CopyKey) (f : Fact) : Option Value :=
  match k with
  | .literal s => some (.str s)
  | .operand n => f.value? n

/-- A carried copy's asker side names no fixed field of a fact (trivially true for a literal). -/
def CopyKey.notFixed : CopyKey → Prop
  | .literal _ => True
  | .operand a => a ∉ fixedNames

/-- Whether a carried copy's asker side names no fixed field is decided by cases. -/
instance instDecidableCopyKeyNotFixed (k : CopyKey) : Decidable k.notFixed :=
  match k with
  | .literal _ => isTrue trivial
  | .operand a => inferInstanceAs (Decidable (a ∉ fixedNames))

/-- THE TWO FORMS OF A COPY THE MODEL CARRIES: the kind that asks, the copy's name on the asker's fact, the kind
looked in, the asker's side of its one pair (`left`: a text literal or an operand of the asking kind), the operand of
the kind looked in that the pair reads (`keyField`) and the operand it copies (`take`). -/
structure WordCopy where
  asker : String
  name : String
  inKind : String
  left : CopyKey
  keyField : String
  take : String
  deriving DecidableEq, Repr

/-- A declared copy in one of the two forms, where it is in it: its key one pair whose asker's side is a text literal
or an operand name, and no `whole`; none for every other copy. -/
def Copy.wordCopy? (c : Copy) : Option WordCopy :=
  match c.key, c.whole with
  | [(.literal (.str s), r)], none => some ⟨c.asker, c.name, c.inKind, .literal s, r, c.take⟩
  | [(.operand a, r)], none => some ⟨c.asker, c.name, c.inKind, .operand a, r, c.take⟩
  | _, _ => none

/-- The kind that asks a lookup, one arm a way. -/
def Lookup.asker : Lookup → String
  | .member m => m.asker
  | .copy c => c.asker
  | .count c => c.asker

/-- A lookup's name on its asker's fact, one arm a way. -/
def Lookup.name : Lookup → String
  | .member m => m.name
  | .copy c => c.name
  | .count c => c.name

/-- The kind a lookup looks in, one arm a way. -/
def Lookup.inKind : Lookup → String
  | .member m => m.inKind
  | .copy c => c.inKind
  | .count c => c.inKind

/-- The names of the lookups of a list that a kind asks, in the list's order. -/
def lookupNames (ls : List Lookup) (kind : String) : List String :=
  (ls.filter (fun l => l.asker == kind)).map Lookup.name

/-- The copies of a list of lookups in the two carried forms, in the list's order: every other lookup is left out. -/
def wordCopies (ls : List Lookup) : List WordCopy :=
  ls.filterMap fun
    | .copy c => c.wordCopy?
    | _ => none

/-- An asker's side of a key that reads no lookup of a list of names: a literal, or an operand none of the names. -/
def sideUnlooked (names : List String) : KeySide → Prop
  | .operand n => n ∉ names
  | .literal _ => True

/-- Whether an asker's side reads no lookup of the names is decided by cases on the side. -/
instance instDecidableUnlooked (names : List String) (s : KeySide) : Decidable (sideUnlooked names s) :=
  match s with
  | .operand n => inferInstanceAs (Decidable (n ∉ names))
  | .literal _ => isTrue trivial

/-- A copy in one of the two carried forms keeps the declared copy's name. -/
theorem wordCopy?_name {c : Copy} {wc : WordCopy} (h : c.wordCopy? = some wc) : wc.name = c.name := by
  unfold Copy.wordCopy? at h
  split at h <;> cases h <;> rfl

/-- The carried depth-1 copies of a list of lookups that a kind asks STRICTLY BEFORE the lookup named `stop`, in
declared order (matching `k.lookups.iter().take_while(|e| e.name != m.name)` at kernel/src/eval/lookup.rs:766):
every earlier `.copy c` on `asker` in `ls` that is in one of the two carried forms (`Copy.wordCopy?`) and reads no
lookup of `asker` (`sideUnlooked`). -/
def earlierCopies (ls : List Lookup) (asker stop : String) : List WordCopy :=
  ((ls.filter (fun l => l.asker == asker)).takeWhile (fun l => l.name != stop)).filterMap fun
    | .copy c =>
      if decide (∀ p ∈ c.key, sideUnlooked (lookupNames ls c.asker) p.1) then c.wordCopy? else none
    | _ => none

/-- An asker's side of a membership's key: a literal, an operand that is no lookup's name of the asker, or an operand
naming an earlier carried depth-1 copy of the asker (`earlierCopies`). -/
def sideForMember (ls : List Lookup) (asker stop : String) : KeySide → Prop
  | .operand n => n ∉ lookupNames ls asker ∨ n ∈ (earlierCopies ls asker stop).map WordCopy.name
  | .literal _ => True

/-- Whether an asker's side of a membership's key is carried is decided by cases on the side. -/
instance instDecidableSideForMember (ls : List Lookup) (asker stop : String) (s : KeySide) :
    Decidable (sideForMember ls asker stop s) :=
  match s with
  | .operand n =>
    inferInstanceAs (Decidable (n ∉ lookupNames ls asker ∨ n ∈ (earlierCopies ls asker stop).map WordCopy.name))
  | .literal _ => isTrue trivial

/-- A LOOKUP THE MODEL CARRIES, among the lookups of a list. ONE ARM FOR EACH WAY AND NO OTHER: a fourth way does not
compile until it has an arm. A membership whose key reads no lookup of its asker other than an earlier carried
depth-1 copy of that asker (`sideForMember`); a copy in one of the two forms whose key reads no lookup of its asker
(`sideUnlooked`); a zero-key count (`c.key = []`, whose document-refusal lines stand in profiles/RuleSetCount.lean). -/
def Lookup.Carried (ls : List Lookup) : Lookup → Prop
  | .member m => ∀ p ∈ m.key, sideForMember ls m.asker m.name p.1
  | .copy c => c.wordCopy?.isSome = true ∧ ∀ p ∈ c.key, sideUnlooked (lookupNames ls c.asker) p.1
  | .count c => c.key = []

/-- Whether a lookup is carried is decided by cases on its way. -/
instance instDecidableCarried (ls : List Lookup) (l : Lookup) : Decidable (l.Carried ls) :=
  match l with
  | .member m => inferInstanceAs (Decidable (∀ p ∈ m.key, sideForMember ls m.asker m.name p.1))
  | .copy c => inferInstanceAs (Decidable (c.wordCopy?.isSome = true ∧
      ∀ p ∈ c.key, sideUnlooked (lookupNames ls c.asker) p.1))
  | .count c => inferInstanceAs (Decidable (c.key = []))

/-- THE CLOSED LINE REFUSES WHAT THE MODEL DOES NOT KNOW: a keyed count, a copy with no key, a copy keyed on a boolean
literal, a copy of two pairs and a copy that names a whole (whether literal- or operand-keyed) are not carried; if
this were false, such a lookup would pass the closed line while the model does not carry it. -/
theorem carried_refuses (ls : List Lookup) (a n k s r t x : String) (b : Bool) (w : Whole) (p : KeySide × String)
    (ps : List (KeySide × String)) :
    ¬ (Lookup.count ⟨a, n, k, p :: ps⟩).Carried ls ∧
    ¬ (Lookup.copy ⟨a, n, k, [], t, none⟩).Carried ls ∧
    ¬ (Lookup.copy ⟨a, n, k, [(.literal (.bool b), r)], t, none⟩).Carried ls ∧
    ¬ (Lookup.copy ⟨a, n, k, [(.literal (.str s), r), (.literal (.str s), x)], t, none⟩).Carried ls ∧
    ¬ (Lookup.copy ⟨a, n, k, [(.literal (.str s), r)], t, some w⟩).Carried ls ∧
    ¬ (Lookup.copy ⟨a, n, k, [(.operand x, r)], t, some w⟩).Carried ls := by
  refine ⟨by simp [Lookup.Carried], ?_, ?_, ?_, ?_, ?_⟩ <;> simp [Lookup.Carried, Copy.wordCopy?]

/-- A COUNT IS CARRIED EXACTLY WHEN ITS KEY IS EMPTY; if this were false, a keyed count would pass the closed line, or
a zero-key count would be refused. -/
theorem carried_count_iff (ls : List Lookup) (c : Count) :
    (Lookup.count c).Carried ls ↔ c.key = [] := Iff.rfl

/-- A MEMBERSHIP KEYED ON A LATER COPY IS NOT CARRIED: a membership of the copy's asker whose key reads a copy declared
after it is refused (matching kernel/src/eval/lookup.rs:766, `take_while`); if this were false, a forward reference
refused by the kernel's load would pass. -/
theorem carried_refuses_member_on_later_copy (m : Member) (c : Copy) (r : String) (h : m.asker = c.asker)
    (hk : (.operand c.name, r) ∈ m.key) : ¬ (Lookup.member m).Carried [.member m, .copy c] := by
  intro hc
  have hp := hc _ hk
  rcases hp with hnot | hin
  · exact hnot (List.mem_map.mpr ⟨.copy c, List.mem_filter.mpr ⟨by simp, by simp [Lookup.asker, h]⟩, rfl⟩)
  · simp [earlierCopies, Lookup.asker, Lookup.name] at hin

/-- A MEMBERSHIP KEYED ON AN EARLIER MEMBERSHIP IS NOT CARRIED (matching `KeyOnMembership`, lookup.rs:785); if this
were false, a membership keyed on a membership would pass while the model fills memberships in parallel off
`withCopies`. -/
theorem carried_refuses_member_on_member (m0 m : Member) (r : String) (h : m.asker = m0.asker)
    (hk : (.operand m0.name, r) ∈ m.key) : ¬ (Lookup.member m).Carried [.member m0, .member m] := by
  intro hc
  have hp := hc _ hk
  rcases hp with hnot | hin
  · exact hnot (List.mem_map.mpr ⟨.member m0, List.mem_filter.mpr ⟨by simp, by simp [Lookup.asker, h]⟩, rfl⟩)
  · by_cases hne : m0.name = m.name
    · simp [earlierCopies, Lookup.asker, Lookup.name, h, hne] at hin
    · have hne' : (m0.name != m.name) = true := bne_iff_ne.mpr hne
      simp [earlierCopies, Lookup.asker, Lookup.name, h, hne'] at hin

/-- A MEMBERSHIP KEYED ON AN EARLIER COUNT IS NOT CARRIED (matching `KeyOnMembership`, lookup.rs:785); if this were
false, a membership keyed on a count would pass. -/
theorem carried_refuses_member_on_count (k : Count) (m : Member) (r : String) (h : m.asker = k.asker)
    (hk : (.operand k.name, r) ∈ m.key) : ¬ (Lookup.member m).Carried [.count k, .member m] := by
  intro hc
  have hp := hc _ hk
  rcases hp with hnot | hin
  · exact hnot (List.mem_map.mpr ⟨.count k, List.mem_filter.mpr ⟨by simp, by simp [Lookup.asker, h]⟩, rfl⟩)
  · by_cases hne : k.name = m.name
    · simp [earlierCopies, Lookup.asker, Lookup.name, h, hne] at hin
    · have hne' : (k.name != m.name) = true := bne_iff_ne.mpr hne
      simp [earlierCopies, Lookup.asker, Lookup.name, h, hne'] at hin

/-- A MEMBERSHIP KEYED ON AN UNCARRIED COPY (outside the two carried forms, `c.wordCopy? = none`) IS NOT CARRIED; if
this were false, a membership could key on a copy that the model does not fill. -/
theorem carried_refuses_member_on_uncarried_copy (c : Copy) (m : Member) (r : String) (h : m.asker = c.asker)
    (hnc : c.wordCopy? = none) (hk : (.operand c.name, r) ∈ m.key) :
    ¬ (Lookup.member m).Carried [.copy c, .member m] := by
  intro hc
  have hp := hc _ hk
  rcases hp with hnot | hin
  · exact hnot (List.mem_map.mpr ⟨.copy c, List.mem_filter.mpr ⟨by simp, by simp [Lookup.asker, h]⟩, rfl⟩)
  · by_cases hne : c.name = m.name
    · simp [earlierCopies, Lookup.asker, Lookup.name, h, hne] at hin
    · have hne' : (c.name != m.name) = true := bne_iff_ne.mpr hne
      simp [earlierCopies, Lookup.asker, Lookup.name, h, hne', hnc] at hin

/-- A MEMBERSHIP KEYED ON AN EARLIER DEPTH-TWO COPY IS NOT CARRIED (matching `KeyCopyDepth`, lookup.rs:775-777); if
this were false, a depth-three lookup chain would pass. -/
theorem carried_refuses_member_on_depth_two_copy (c1 c2 : Copy) (m : Member) (r1 r2 : String)
    (h1 : c1.asker = m.asker) (h2 : c2.asker = m.asker) (hname : c1.name ≠ c2.name)
    (hk1 : (.operand c1.name, r1) ∈ c2.key) (hk2 : (.operand c2.name, r2) ∈ m.key) :
    ¬ (Lookup.member m).Carried [.copy c1, .copy c2, .member m] := by
  intro hc
  have hp := hc _ hk2
  rcases hp with hnot | hin
  · exact hnot (List.mem_map.mpr ⟨.copy c2, List.mem_filter.mpr ⟨by simp, by simp [Lookup.asker, h2]⟩, rfl⟩)
  · have hnot2 : ¬ ∀ p ∈ c2.key, sideUnlooked (lookupNames [.copy c1, .copy c2, .member m] c2.asker) p.1 := by
      intro hu
      exact hu _ hk1 (List.mem_map.mpr ⟨.copy c1, List.mem_filter.mpr ⟨by simp, by simp [Lookup.asker, h1, h2]⟩, rfl⟩)
    have hdec2 :
        decide (∀ p ∈ c2.key, sideUnlooked (lookupNames [.copy c1, .copy c2, .member m] c2.asker) p.1) = false :=
      decide_eq_false hnot2
    unfold earlierCopies at hin
    have hfil : ([.copy c1, .copy c2, .member m] : List Lookup).filter (fun l => l.asker == m.asker) =
        [.copy c1, .copy c2, .member m] := by
      simp [Lookup.asker, h1, h2]
    rw [hfil] at hin
    by_cases hm1 : c1.name = m.name
    · simp [Lookup.name, hm1] at hin
    · have hne1 : (c1.name != m.name) = true := bne_iff_ne.mpr hm1
      have hclose : ∀ wc : WordCopy,
          wc ∈ ([.copy c1] : List Lookup).filterMap (fun
            | .copy c =>
              if decide (∀ p ∈ c.key, sideUnlooked (lookupNames [.copy c1, .copy c2, .member m] c.asker) p.1)
              then c.wordCopy? else none
            | _ => none) →
          wc.name ≠ c2.name := by
        intro wc hwc hwcname
        simp only [List.filterMap_cons, List.filterMap_nil] at hwc
        cases hd1 : decide (∀ p ∈ c1.key, sideUnlooked (lookupNames [.copy c1, .copy c2, .member m] c1.asker) p.1)
          with
        | false => rw [hd1] at hwc; simp at hwc
        | true =>
          rw [hd1] at hwc
          cases hwc1 : c1.wordCopy? with
          | none => rw [hwc1] at hwc; simp at hwc
          | some wc1 =>
            rw [hwc1] at hwc
            have heq : wc = wc1 := by simpa using hwc
            subst heq
            exact hname ((wordCopy?_name hwc1).symm.trans hwcname)
      by_cases hm2 : c2.name = m.name
      · have htw : ([.copy c1, .copy c2, .member m] : List Lookup).takeWhile (fun l => l.name != m.name) =
            [.copy c1] := by
          simp [Lookup.name, hne1, hm2]
        rw [htw] at hin
        obtain ⟨wc, hwc, hwcname⟩ := List.mem_map.mp hin
        exact hclose wc hwc hwcname
      · have hne2 : (c2.name != m.name) = true := bne_iff_ne.mpr hm2
        have htw : ([.copy c1, .copy c2, .member m] : List Lookup).takeWhile (fun l => l.name != m.name) =
            [.copy c1, .copy c2] := by
          simp [Lookup.name, hne1, hne2]
        rw [htw] at hin
        obtain ⟨wc, hwc, hwcname⟩ := List.mem_map.mp hin
        have h2nil : ([.copy c2] : List Lookup).filterMap (fun
            | .copy c =>
              if decide (∀ p ∈ c.key, sideUnlooked (lookupNames [.copy c1, .copy c2, .member m] c.asker) p.1)
              then c.wordCopy? else none
            | _ => none) = [] := by
          simp [hdec2]
        have hsplit : ([.copy c1, .copy c2] : List Lookup) = [.copy c1] ++ [.copy c2] := rfl
        rw [hsplit, List.filterMap_append, h2nil, List.append_nil] at hwc
        exact hclose wc hwc hwcname

/-- A MEMBERSHIP KEYED ON AN EARLIER CARRIED DEPTH-ONE COPY IS CARRIED; if this were false, a carried chained
membership would be refused. -/
theorem carried_member_on_earlier_copy (c : Copy) (wc : WordCopy) (m : Member) (r : String)
    (h : m.asker = c.asker) (hne : c.name ≠ m.name) (hwc : c.wordCopy? = some wc)
    (hc1 : ∀ p ∈ c.key, sideUnlooked (lookupNames [.copy c, .member m] c.asker) p.1)
    (hk : m.key = [(.operand c.name, r)]) : (Lookup.member m).Carried [.copy c, .member m] := by
  intro p hp
  rw [hk] at hp
  rcases List.mem_singleton.mp hp with rfl
  right
  refine List.mem_map.mpr ⟨wc, ?_, wordCopy?_name hwc⟩
  unfold earlierCopies
  have hne' : (c.name != m.name) = true := bne_iff_ne.mpr hne
  have hfil : ([.copy c, .member m] : List Lookup).filter (fun l => l.asker == m.asker) = [.copy c, .member m] := by
    simp [Lookup.asker, h]
  have htw : ([.copy c, .member m] : List Lookup).takeWhile (fun l => l.name != m.name) = [.copy c] := by
    simp [Lookup.name, hne']
  rw [hfil, htw]
  simp [decide_eq_true hc1, hwc]

/-- A COPY KEYED ON ANOTHER LOOKUP IS NOT CARRIED: a copy whose key reads another lookup of the same asker (an earlier
copy or a membership) is not carried beside it; if this were false, a depth-two copy would pass while the model fills
every copy from the written fact alone. -/
theorem carried_refuses_copy_depth_two (l : Lookup) (c : Copy) (r : String) (h : c.asker = l.asker)
    (hk : (.operand l.name, r) ∈ c.key) : ¬ (Lookup.copy c).Carried [l, .copy c] := by
  intro ⟨_, hu⟩
  have hp := hu _ hk
  apply hp
  simp [lookupNames, h]

/-- A COPY IS CARRIED EXACTLY IN THE TWO FORMS: one pair, its asker's side a text literal or an operand that is no
lookup's name on the asker, and no `whole`; if this were false, a copy of another key (none, a boolean literal, an
earlier lookup's name, two pairs) or with a whole would pass the closed line, or a carried form would be refused. -/
theorem carried_copy_iff (ls : List Lookup) (c : Copy) :
    (Lookup.copy c).Carried ls ↔
      ((∃ s r, c.key = [(.literal (.str s), r)]) ∨
        (∃ a r, c.key = [(.operand a, r)] ∧ a ∉ lookupNames ls c.asker)) ∧
      c.whole = none := by
  constructor
  · intro ⟨hwc, hu⟩
    unfold Copy.wordCopy? at hwc
    split at hwc
    · rename_i s r hk hw
      exact ⟨Or.inl ⟨s, r, hk⟩, hw⟩
    · rename_i a r hk hw
      exact ⟨Or.inr ⟨a, r, hk, hu (.operand a, r) (by rw [hk]; exact List.Mem.head _)⟩, hw⟩
    · simp at hwc
  · rintro ⟨⟨s, r, hk⟩ | ⟨a, r, hk, hna⟩, hw⟩
    · refine ⟨by simp [Copy.wordCopy?, hk, hw], ?_⟩
      intro p hp
      rw [hk] at hp
      rcases List.mem_singleton.mp hp with rfl
      trivial
    · refine ⟨by simp [Copy.wordCopy?, hk, hw], ?_⟩
      intro p hp
      rw [hk] at hp
      rcases List.mem_singleton.mp hp with rfl
      exact hna

/-! ## What is decided of a carried copy -/

/-- Whether a declaration's operand of a name may be a copy's KEY FIELD against a text literal: the first operand
of the declaration that bears the name is of type string and no note, as the kernel's load takes a text literal
against an operand of type string alone and refuses a note (lookup.rs:758-761, 800-815); false where no operand
bears the name. -/
def keyTextOperand (k : KindDecl) (n : String) : Bool :=
  match k.operands.find? (fun o => o.name == n) with
  | some o => o.type == .string && o.sort != .note
  | none => false

/-- Whether a carried copy's key pair is declared by the asking kind and the kind looked in, matching
kernel/src/eval/lookup.rs:758-761, 768-769, 789-797, 800-808 on the model's narrower depth-1, string-literal fragment
(excluding depth-2 earlier-copy keys at lookup.rs:766-786, closed-list checks at 809-811, and boolean literals at
813): for a text literal, the kind looked in declares `keyField` of type string and no note (`keyTextOperand`); for an
asker operand `a`, the asking kind declares `a` and the kind looked in declares `keyField`, neither a note, neither of
type integer (`NotBuiltIntegerKey`, lookup.rs:795), and both of one type (`KeyTypesDiffer`, lookup.rs:792). -/
def keyPairDeclared (askDecl inDecl : KindDecl) (left : CopyKey) (keyField : String) : Bool :=
  match left with
  | .literal _ => keyTextOperand inDecl keyField
  | .operand a =>
    match askDecl.operands.find? (fun o => o.name == a), inDecl.operands.find? (fun o => o.name == keyField) with
    | some lo, some ro =>
      lo.sort != .note && ro.sort != .note && lo.type != .integer && lo.type == ro.type
    | _, _ => false

/-- Whether a declaration's operand of a name may be a copy's TAKEN FIELD: the first operand of the declaration that
bears the name is no note (matching kernel/src/eval/lookup.rs:829-835, which takes any non-note operand — string,
kind, reference, integer or boolean; grammar/Ops.lean renders each via `Value.render` and tests integer values
directly in `Predicate.holds` under `.cmp`); false where no operand bears the name. -/
def takeOperand (k : KindDecl) (n : String) : Bool :=
  match k.operands.find? (fun o => o.name == n) with
  | some o => o.sort != .note
  | none => false

/-- WHAT IS DECIDED OF A CARRIED COPY against the kinds' declarations, each read at a kind's FIRST declaration, as
`kindOf` reads a fact's: the asking kind is declared and the copy's name is no operand of it; the kind looked in is
declared, the key pair is declared (`keyPairDeclared`), and the taken field is a non-note operand of the kind looked
in (`takeOperand`); the copy's name is none of the seven names an operand may not take (`reservedNames`), and neither
key side nor the taken field is a fixed name, so that a valid fact carries no value of the copy's name, and the rows
read the fill under it. -/
def WordCopy.DeclaredIn (c : WordCopy) (decls : List KindDecl) : Prop :=
  (match decls.find? (fun d => d.kind == c.asker), decls.find? (fun d => d.kind == c.inKind) with
    | some askDecl, some inDecl =>
      !(askDecl.operands.map (fun o => o.name)).contains c.name &&
        keyPairDeclared askDecl inDecl c.left c.keyField &&
        takeOperand inDecl c.take
    | _, _ => false) = true ∧
    c.name ∉ reservedNames ∧ c.left.notFixed ∧ c.keyField ∉ fixedNames ∧ c.take ∉ fixedNames

/-- Whether a carried copy is declared in the declarations is decided from the two. -/
instance instDecidableDeclaredIn (c : WordCopy) (decls : List KindDecl) : Decidable (c.DeclaredIn decls) :=
  inferInstanceAs (Decidable (
    (match decls.find? (fun d => d.kind == c.asker), decls.find? (fun d => d.kind == c.inKind) with
      | some askDecl, some inDecl =>
        !(askDecl.operands.map (fun o => o.name)).contains c.name &&
          keyPairDeclared askDecl inDecl c.left c.keyField &&
          takeOperand inDecl c.take
      | _, _ => false) = true ∧
      c.name ∉ reservedNames ∧ c.left.notFixed ∧ c.keyField ∉ fixedNames ∧ c.take ∉ fixedNames))

/-- Whether a key pair of a membership whose asker side names an earlier carried copy `wc` is declared and type-fit
against the kinds' declarations, matching kernel/src/eval/lookup.rs:758-761, 778-797: `keyField` is no fixed name,
`wc.inKind` declares `wc.take` (no note, non-integer), and `inKind` declares `keyField` (no note, same type as
`wc.take`). -/
def memberCopyKeyPairOk (decls : List KindDecl) (wc : WordCopy) (inKind keyField : String) : Bool :=
  !fixedNames.contains keyField &&
    match decls.find? (fun d => d.kind == wc.inKind), decls.find? (fun d => d.kind == inKind) with
    | some cInDecl, some mInDecl =>
      match cInDecl.operands.find? (fun o => o.name == wc.take),
          mInDecl.operands.find? (fun o => o.name == keyField) with
      | some lo, some ro =>
        lo.sort != .note && ro.sort != .note && lo.type != .integer && lo.type == ro.type
      | _, _ => false
    | _, _ => false

/-- Whether one pair of a membership's key is declared for any earlier-copy asker side: trivially true for a literal or
an operand that names no earlier carried copy of `m.asker`; otherwise `memberCopyKeyPairOk`. -/
def memberCopyKeyPairDeclared (ls : List Lookup) (decls : List KindDecl) (m : Member)
    (p : KeySide × String) : Bool :=
  match p.1 with
  | .literal _ => true
  | .operand n =>
    match (earlierCopies ls m.asker m.name).find? (fun c => c.name == n) with
    | none => true
    | some wc => memberCopyKeyPairOk decls wc m.inKind p.2

/-- WHAT IS DECIDED OF A MEMBERSHIP's EARLIER-COPY KEY PAIRS against the kinds' declarations: for every pair of `m.key`
whose asker side names an earlier carried depth-1 copy `wc` of `m.asker` (`earlierCopies`), `wc.take` on `wc.inKind`
and the pair's right operand on `m.inKind` are declared non-note operands of one non-integer type, and the right
operand is no fixed name (matching kernel/src/eval/lookup.rs:758-761, 778-797). -/
def Member.CopyKeysDeclaredIn (m : Member) (ls : List Lookup) (decls : List KindDecl) : Prop :=
  ∀ p ∈ m.key, memberCopyKeyPairDeclared ls decls m p = true

/-- Whether a membership's earlier-copy key pairs are declared is decided from the membership, lookups and
declarations. -/
instance instDecidableMemberCopyKeysDeclaredIn (m : Member) (ls : List Lookup) (decls : List KindDecl) :
    Decidable (m.CopyKeysDeclaredIn ls decls) :=
  inferInstanceAs (Decidable (∀ p ∈ m.key, memberCopyKeyPairDeclared ls decls m p = true))

/-- The identity operands of a kind, at its first declaration: none where the kind is not declared. -/
def identityOf (decls : List KindDecl) (kind : String) : List String :=
  match decls.find? (fun d => d.kind == kind) with
  | some k => (k.operands.filter (fun o => o.sort == .identity)).map (fun o => o.name)
  | none => []

/-- THE READ's REFUSAL OF TWO FACTS, for copies: for every copy, of its asking kind and of the kind it looks in, no two
facts of the document read the same text on every identity operand of the kind (row 6 of the cases, over texts,
parallel to `same_identity` at lookup.rs:997-999, 1027). Of a kind with no identity operand any two facts fail it, as
the kernel's read refuses them (lookup.rs:1025-1030). -/
def CopiesOnce (decls : List KindDecl) (copies : List WordCopy) (doc : List Fact) : Prop :=
  ∀ c ∈ copies, ∀ kind ∈ [c.asker, c.inKind], (doc.filter (fun f => f.kind == kind)).Pairwise
    (fun f g => ¬ ∀ o ∈ identityOf decls kind, ∃ s : String, f.getV o = some s ∧ g.getV o = some s)

/-- Whether a document meets the read's refusal for copies is decided from its terms, as the document's condition
is (profiles/RuleSetCheck.lean). -/
instance instDecidableCopiesOnce (decls : List KindDecl) (copies : List WordCopy) (doc : List Fact) :
    Decidable (CopiesOnce decls copies doc) :=
  inferInstanceAs (Decidable (∀ c ∈ copies, ∀ kind ∈ [c.asker, c.inKind],
    (doc.filter (fun f => f.kind == kind)).Pairwise
      (fun f g => ¬ ∀ o ∈ identityOf decls kind, ∃ s : String, f.getV o = some s ∧ g.getV o = some s)))

/-! ## The value of a copy -/

/-- Whether a carried copy's asker side is null, absent, or a withheld text on the asker fact (matching
kernel/src/eval/lookup.rs:1295-1304, `left_null`, via `pairOf`, which reads withheld text as unknown). -/
def WordCopy.leftNull (c : WordCopy) (f : Fact) : Bool :=
  pairOf (c.left.read f) (c.left.read f) == .unknown

/-- A fact DIFFERS from a copy's key on an asker fact `f`: under the key field it carries a value that reads differ
against the asker's side via `pairOf`; a fact that carries no value, null, or a withheld text there (or an asker side
that is absent, null, or a withheld text) is unknown and does not differ (lookup.rs:984-992). -/
def WordCopy.differs (c : WordCopy) (f g : Fact) : Bool :=
  pairOf (c.left.read f) (g.value? c.keyField) == .differ

/-- A fact AGREES with a copy's key on an asker fact `f`: under the key field it carries a value that reads agree
against the asker's side via `pairOf`. -/
def WordCopy.agrees (c : WordCopy) (f g : Fact) : Bool :=
  pairOf (c.left.read f) (g.value? c.keyField) == .agree

/-- THE VALUE A COPY HANDS THE ROWS on one asker fact over the written document, at the gap kinds and the cap: where
the asker is known, its key side is not null, absent or a withheld text (`leftNull = false`), no gap withholds the kind
looked in and the facts met (of that kind, not differing on the key) with the gaps are within the cap, and exactly one
fact is met, which is known and agrees on the key (`agrees = true`): its value under `take`, null where it carries
none. Null in every other case (rows 7, 10, 12 and 13 of the cases). Total: no access can fail. -/
def WordCopy.value (c : WordCopy) (gaps : List GapKind) (cap : Nat) (doc : List Fact) (f : Fact) : Value :=
  if f.status = .known ∧ c.leftNull f = false then
    let met := doc.filter (fun g => g.kind == c.inKind && !c.differs f g)
    let held := withholding gaps c.inKind doc
    if held = [] ∧ met.length + held.length ≤ cap then
      match met with
      | [g] => if g.status = .known ∧ c.agrees f g = true
          then (g.value? c.take).getD .null else .null
      | _ => .null
    else .null
  else .null

/-- A VALUE OTHER THAN NULL IS READ: where a copy hands a value that is not null, the asker is known, its key side is
not null, absent or a withheld text (`leftNull = false`), no gap withholds the kind looked in, the cap is at least one,
and the facts of that kind that do not differ on the key are one known fact that agrees on the key and carries the
value under `take`; if this were false, a copy would hand the rows a value though the asker is not known, its key side
is null, absent or withheld, a gap withholds the kind looked in, the cap is passed, or the facts that do not differ on
the key are not one known agreeing fact. -/
theorem WordCopy.value_read {c : WordCopy} {gaps : List GapKind} {cap : Nat} {doc : List Fact} {f : Fact}
    {v : Value} (h : c.value gaps cap doc f = v) (hv : v ≠ .null) :
    f.status = .known ∧ c.leftNull f = false ∧ withholding gaps c.inKind doc = [] ∧ 1 ≤ cap ∧
      ∃ g, doc.filter (fun x => x.kind == c.inKind && !c.differs f x) = [g] ∧ g.status = .known ∧
        c.agrees f g = true ∧ g.value? c.take = some v := by
  unfold WordCopy.value at h
  split at h
  · rename_i hfl
    dsimp only at h
    split at h
    · rename_i hc
      obtain ⟨hheld, hcap⟩ := hc
      split at h
      · rename_i g hg
        split at h
        · rename_i hg2
          refine ⟨hfl.1, hfl.2, hheld, ?_, g, hg, hg2.1, hg2.2, ?_⟩
          · rw [hg, hheld] at hcap
            simpa using hcap
          · cases hval : g.value? c.take with
            | none => rw [hval] at h; exact absurd h.symm hv
            | some x => rw [hval] at h; exact congrArg some h
        · exact absurd h.symm hv
      · exact absurd h.symm hv
    · exact absurd h.symm hv
  · exact absurd h.symm hv

/-! ## The document as the rows see it, with copies -/

/-- A fact's copy fills: for each copy of the list that the fact's kind asks, in the list's order, the copy's name with
its value on the fact over the written document. -/
def copyFills (gaps : List GapKind) (copies : List WordCopy) (cap : Nat) (written : List Fact) (w : Fact) :
    List (String × Value) :=
  (copies.filter (fun c => c.asker == w.kind)).map (fun c => (c.name, c.value gaps cap written w))

/-- A FACT AS THE ROWS SEE IT WITH COPIES: the fact with its copies' fills (`copyFills`) appended first, then its
memberships' fills (`filledFact`) computed over that fact so a membership keyed on an earlier carried copy reads the
copy's fill (matching kernel/src/eval/lookup.rs:1054-1066 for depth-1 copies and memberships keyed on earlier
copies). -/
def copiedFact (gaps : List GapKind) (members : List Member) (copies : List WordCopy) (cap : Nat)
    (written : List Fact) (w : Fact) : Fact :=
  let withCopies : Fact := { w with values := w.values ++ copyFills gaps copies cap written w }
  filledFact gaps (lookupsOf members) cap written withCopies

/-- THE DOCUMENT AS THE ROWS SEE IT WITH COPIES: each fact of the written document as `copiedFact` gives it, in the
document's order. -/
def seenByModelC (gaps : List GapKind) (members : List Member) (copies : List WordCopy) (cap : Nat)
    (written : List Fact) : List Fact :=
  written.map (copiedFact gaps members copies cap written)

/-- THE MODEL'S RUN WITH COPIES: `modelRun` (profiles/RuleSetCheck.lean) over the document as `seenByModelC` gives
it. -/
def modelRunC (rules : List EachRule) (gaps : List GapKind) (members : List Member) (copies : List WordCopy)
    (cap : Nat) (withheld : List String) (written : List Fact) : List Fact :=
  written ++ (compose rules withheld (seenByModelC gaps members copies cap written)).drop
    (seenByModelC gaps members copies cap written).length

/-- THE CHECK WITH COPIES: `checkRunFilled` (profiles/RuleSetCheck.lean) with the read's refusal for copies
(`CopiesOnce`) as one conjunct more and the run the model's run with copies. -/
def checkRunFilledC (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (withheld : List String) (written run : List Fact) :
    Bool :=
  decide (WrittenValid decls written) && decide (DocumentCondition rules members written) &&
    decide (CopiesOnce decls copies written) &&
    decide (run = modelRunC rules gaps members copies cap withheld written)

/-! ## At no copies -/

/-- Two functions agreeing on every element of a list map it identically. -/
theorem map_congr_eq {α β : Type} (f g : α → β) :
    ∀ (l : List α), (∀ x ∈ l, f x = g x) → l.map f = l.map g
  | [], _ => rfl
  | x :: t, h => by
    simp only [List.map_cons, h x (List.Mem.head _)]
    rw [map_congr_eq f g t (fun y hy => h y (List.Mem.tail _ hy))]

/-- Two predicates agreeing on every element of a list filter it identically. -/
theorem filter_congr_eq {α : Type} (p q : α → Bool) :
    ∀ (l : List α), (∀ x ∈ l, p x = q x) → l.filter p = l.filter q
  | [], _ => rfl
  | x :: t, h => by
    simp only [List.filter_cons, h x (List.Mem.head _)]
    rw [filter_congr_eq p q t (fun y hy => h y (List.Mem.tail _ hy))]

/-- At no copies, `copiedFact` is `filledFact`. -/
theorem copiedFact_nil (gaps : List GapKind) (members : List Member) (cap : Nat) (written : List Fact) (w : Fact) :
    copiedFact gaps members [] cap written w = filledFact gaps (lookupsOf members) cap written w := by
  cases w
  simp [copiedFact, copyFills]

/-- AT NO COPIES THE DOCUMENT THE ROWS SEE IS THE TREE'S: with no copy, `seenByModelC` is `seenByModel`; if this were
false, an entry with no copy would run its rows over another document than before. -/
theorem seenByModelC_nil (gaps : List GapKind) (members : List Member) (cap : Nat) (written : List Fact) :
    seenByModelC gaps members [] cap written = seenByModel gaps members cap written := by
  unfold seenByModelC seenByModel filledDocument
  exact map_congr_eq _ _ written (fun w _ => copiedFact_nil gaps members cap written w)

/-- AT NO COPIES THE MODEL'S RUN IS THE TREE'S: with no copy, `modelRunC` is `modelRun`; if this were false, an entry
with no copy would have another run than before. -/
theorem modelRunC_nil (rules : List EachRule) (gaps : List GapKind) (members : List Member) (cap : Nat)
    (withheld : List String) (written : List Fact) :
    modelRunC rules gaps members [] cap withheld written = modelRun rules gaps members cap withheld written := by
  unfold modelRunC modelRun
  rw [seenByModelC_nil]

/-- AT NO COPIES THE CHECK IS THE TREE'S: with no copy, `checkRunFilledC` is `checkRunFilled`; if this were false, an
entry with no copy would be held to another check than before. -/
theorem checkRunFilledC_nil (rules : List EachRule) (members : List Member) (decls : List KindDecl)
    (gaps : List GapKind) (cap : Nat) (withheld : List String) (written run : List Fact) :
    checkRunFilledC rules members [] decls gaps cap withheld written run =
      checkRunFilled rules members decls gaps cap withheld written run := by
  have hc : CopiesOnce decls [] written := fun c hc => absurd hc List.not_mem_nil
  unfold checkRunFilledC checkRunFilled
  rw [modelRunC_nil]
  simp [hc]

/-! ## A read under a copy's name -/

/-- Among members of a list no two of which share a name with one member `c`, the first value under `c`'s name, in
the list of each member's name with a value made from it, is the value made from `c`. -/
theorem lookup_map_named (F : WordCopy → Value) :
    ∀ (l : List WordCopy) (c : WordCopy), c ∈ l → (∀ x ∈ l, x.name = c.name → x = c) →
      (l.map (fun x => (x.name, F x))).lookup c.name = some (F c)
  | [], _, hc, _ => absurd hc List.not_mem_nil
  | x :: t, c, hc, hx => by
    by_cases hxc : x.name = c.name
    · have hsame : x = c := hx x (List.Mem.head _) hxc
      subst hsame
      simp
    · have hct : c ∈ t := by
        cases hc with
        | head => exact absurd rfl hxc
        | tail _ h => exact h
      have hne : (c.name == x.name) = false := beq_eq_false_iff_ne.mpr (fun h => hxc h.symm)
      simp only [List.map_cons, List.lookup, hne]
      exact lookup_map_named F t c hct (fun y hy => hx y (List.Mem.tail _ hy))

/-- THE ROWS READ A COPY'S VALUE UNDER ITS NAME: on a valid written document, for a fact of the copy's asking kind and
a copy declared in the declarations whose name is no membership's of the asker and no other copy's of the asker, the
value the fact as the rows see it reads under the copy's name is the copy's value, rendered; if this were false, a
row would read under a copy's name something other than the copy's value. -/
theorem seenC_getV_copy (gaps : List GapKind) (members : List Member) (copies : List WordCopy) (decls : List KindDecl)
    (cap : Nat) (written : List Fact) (w : Fact)
    (hvalid : WrittenValid decls written) (hw : w ∈ written) {c : WordCopy} (hc : c ∈ copies)
    (hk : w.kind = c.asker) (hdecl : c.DeclaredIn decls)
    (hnames : (∀ m ∈ members, m.asker = c.asker → m.name ≠ c.name) ∧
      ∀ x ∈ copies, x.asker = c.asker → x.name = c.name → x = c) :
    (copiedFact gaps members copies cap written w).getV c.name = (c.value gaps cap written w).render := by
  obtain ⟨hask, hres, _, _, _⟩ := hdecl
  have hfixed : fixedNames.contains c.name = false := by
    have hsub : ∀ x ∈ fixedNames, x ∈ reservedNames := by decide
    cases hcont : fixedNames.contains c.name with
    | false => rfl
    | true => exact absurd (hsub _ (List.contains_iff_mem.mp hcont)) hres
  have hown : w.value? c.name = none := by
    cases hfind : decls.find? (fun d => d.kind == c.asker) with
    | none => rw [hfind] at hask; simp at hask
    | some k =>
      cases hfindIn : decls.find? (fun d => d.kind == c.inKind) with
      | none => rw [hfind, hfindIn] at hask; simp at hask
      | some _ =>
        rw [hfind, hfindIn] at hask
        have hkd : k ∈ decls := List.mem_of_find?_eq_some hfind
        have hkind : kindOf decls w = some k := by
          unfold kindOf
          rw [hk]
          exact hfind
        have hval := hvalid w hw k hkd hkind
        refine valid_absent hval ?_
        intro hin
        simp only [Bool.and_eq_true, Bool.not_eq_true', List.contains_eq_mem, decide_eq_false_iff_not] at hask
        exact hask.1.1 hin
  have hcopy : (copyFills gaps copies cap written w).lookup c.name = some (c.value gaps cap written w) := by
    unfold copyFills
    refine lookup_map_named (fun x => x.value gaps cap written w) _ c ?_ ?_
    · exact List.mem_filter.mpr ⟨hc, by simp [hk]⟩
    · intro x hx hxn
      obtain ⟨hx1, hx2⟩ := List.mem_filter.mp hx
      have hxa : x.asker = c.asker := by
        have : x.asker = w.kind := by simpa using hx2
        rw [this, hk]
      exact hnames.2 x hx1 hxa hxn
  unfold Fact.getV
  rw [hfixed]
  simp only [Bool.false_eq_true, ↓reduceIte]
  have hv : (copiedFact gaps members copies cap written w).value? c.name = some (c.value gaps cap written w) := by
    change (filledFact gaps (lookupsOf members) cap written
      { w with values := w.values ++ copyFills gaps copies cap written w }).value? c.name = _
    rw [filledFact_value]
    simp only [Fact.value?, List.lookup_append]
    unfold Fact.value? at hown
    rw [hown, hcopy]
    rfl
  rw [hv]
  rfl

/-- Among members of a list no two of which share a name with one member `m`, the first value under `m`'s name, in
the list of each member's name with a value made from it, is the value made from `m`. -/
theorem lookup_map_member (F : Member → Value) :
    ∀ (l : List Member) (m : Member), m ∈ l → (∀ x ∈ l, x.name = m.name → x = m) →
      (l.map (fun x => (x.name, F x))).lookup m.name = some (F m)
  | [], _, hm, _ => absurd hm List.not_mem_nil
  | x :: t, m, hm, hx => by
    by_cases hxm : x.name = m.name
    · have hsame : x = m := hx x (List.Mem.head _) hxm
      subst hsame
      simp
    · have hmt : m ∈ t := by
        cases hm with
        | head => exact absurd rfl hxm
        | tail _ h => exact h
      have hne : (m.name == x.name) = false := beq_eq_false_iff_ne.mpr (fun h => hxm h.symm)
      simp only [List.map_cons, List.lookup, hne]
      exact lookup_map_member F t m hmt (fun y hy => hx y (List.Mem.tail _ hy))

/-- THE ROWS READ A MEMBERSHIP's WORD UNDER ITS NAME WITH COPIES FILLED FIRST: on a fact `w` of the membership's
asking kind that carries no written value under `m.name`, where `m.name` is no fixed name, no copy of `m.asker` bears
`m.name`, and no other membership of `m.asker` bears `m.name`, the fact as the rows see it with copies (`copiedFact`)
reads under `m.name` the rendered word of `m.membership` evaluated over `w` with its copies' fills appended; if this
were false, a row reading a membership keyed on an earlier copy would not see the word computed from that copy's
fill. -/
theorem seenC_getV_member (gaps : List GapKind) (members : List Member) (copies : List WordCopy) (cap : Nat)
    (written : List Fact) (w : Fact) {m : Member} (hm : m ∈ members) (hk : w.kind = m.asker)
    (hown : w.value? m.name = none) (hfix : m.name ∉ fixedNames)
    (hnc : ∀ c ∈ copies, c.asker = m.asker → c.name ≠ m.name)
    (hnm : ∀ x ∈ members, x.asker = m.asker → x.name = m.name → x = m) :
    (copiedFact gaps members copies cap written w).getV m.name =
      (m.membership.word gaps cap written
        { w with values := w.values ++ copyFills gaps copies cap written w }).render := by
  let w' : Fact := { w with values := w.values ++ copyFills gaps copies cap written w }
  have hfixed : fixedNames.contains m.name = false := by
    cases hcont : fixedNames.contains m.name with
    | false => rfl
    | true => exact absurd (List.contains_iff_mem.mp hcont) hfix
  have hcopyNone : (copyFills gaps copies cap written w).lookup m.name = none := by
    refine List.lookup_eq_none_iff.mpr (fun p hp => ?_)
    unfold copyFills at hp
    obtain ⟨c, hc, rfl⟩ := List.mem_map.mp hp
    obtain ⟨hc1, hc2⟩ := List.mem_filter.mp hc
    have hca : c.asker = m.asker := by
      have : c.asker = w.kind := by simpa using hc2
      rw [this, hk]
    simpa using Ne.symm (hnc c hc1 hca)
  have hw'None : w'.value? m.name = none := by
    simp only [w', Fact.value?, List.lookup_append]
    unfold Fact.value? at hown
    rw [hown, hcopyNone]
    rfl
  have hfill : (lookupFills gaps (lookupsOf members) cap written w').lookup m.name =
      some (m.membership.word gaps cap written w') := by
    unfold lookupFills
    rw [membershipsOf_lookupsOf, List.map_map]
    refine lookup_map_member (fun x => x.membership.word gaps cap written w')
      (members.filter (fun x => x.asker == w'.kind)) m ?_ ?_
    · exact List.mem_filter.mpr ⟨hm, by simp [w', hk]⟩
    · intro x hx hxn
      obtain ⟨hx1, hx2⟩ := List.mem_filter.mp hx
      have hxa : x.asker = m.asker := (beq_iff_eq.mp hx2).trans hk
      exact hnm x hx1 hxa hxn
  unfold Fact.getV
  rw [hfixed]
  simp only [Bool.false_eq_true, ↓reduceIte]
  have hv : (copiedFact gaps members copies cap written w).value? m.name =
      some (m.membership.word gaps cap written w') := by
    change (filledFact gaps (lookupsOf members) cap written w').value? m.name = _
    rw [filledFact_value, hw'None, hfill]
    rfl
  rw [hv]
  rfl

/-- Appending values whose names a membership's key does not read leaves `Membership.word` unchanged. -/
theorem membership_word_append_unlooked (gaps : List GapKind) (cap : Nat) (written : List Fact) (w : Fact)
    (extra : List (String × Value)) (m : Membership)
    (hu : ∀ p ∈ m.key, sideUnlooked (extra.map Prod.fst) p.1) :
    m.word gaps cap written { w with values := w.values ++ extra } = m.word gaps cap written w := by
  let w' : Fact := { w with values := w.values ++ extra }
  have hread : ∀ p ∈ m.key, p.1.read w' = p.1.read w := by
    intro ⟨side, r⟩ hp
    cases side with
    | literal _ => rfl
    | operand k =>
      have hnot : k ∉ extra.map Prod.fst := hu (.operand k, r) hp
      have hnone : extra.lookup k = none := by
        refine List.lookup_eq_none_iff.mpr (fun q hq => ?_)
        have hne : k ≠ q.1 := by
          intro heq
          apply hnot
          rw [heq]
          exact List.mem_map.mpr ⟨q, hq, rfl⟩
        simpa using hne
      simp only [KeySide.read, w', Fact.value?, List.lookup_append, hnone, Option.or_none]
  have hln : m.leftNull w' = m.leftNull w := by
    apply Bool.eq_iff_iff.mpr
    simp only [Membership.leftNull, List.any_eq_true]
    exact ⟨fun ⟨p, hp, h⟩ => ⟨p, hp, by rw [← hread p hp]; exact h⟩,
      fun ⟨p, hp, h⟩ => ⟨p, hp, by rw [hread p hp]; exact h⟩⟩
  have hreadings : ∀ g : Fact, m.readings w' g = m.readings w g := by
    intro g
    unfold Membership.readings
    exact map_congr_eq _ _ m.key (fun p hp => by rw [hread p hp])
  have hagrees : ∀ g : Fact, m.agrees w' g = m.agrees w g := by
    intro g
    unfold Membership.agrees
    rw [hreadings g]
  have hagreeing : m.agreeing written w' = m.agreeing written w := by
    unfold Membership.agreeing
    exact filter_congr_eq _ _ written (fun g _ => by rw [hreadings g, hagrees g])
  have hmay : m.mayAgree written w' = m.mayAgree written w := by
    unfold Membership.mayAgree
    exact filter_congr_eq _ _ written (fun g _ => by rw [hreadings g, hagrees g])
  have hmet : m.met gaps written w' = m.met gaps written w := by
    unfold Membership.met
    rw [hagreeing, hmay]
  show m.word gaps cap written w' = m.word gaps cap written w
  unfold Membership.word
  rw [hln, hmet, hagreeing]

/-- Two maps of a list to `(key x, F x)` agree on `lookup n` wherever `F1` and `F2` agree on items with `key x = n`. -/
theorem lookup_map_congr {α : Type} (key : α → String) (F1 F2 : α → Value) (n : String) :
    ∀ (l : List α), (∀ x ∈ l, key x = n → F1 x = F2 x) →
      (l.map (fun x => (key x, F1 x))).lookup n = (l.map (fun x => (key x, F2 x))).lookup n
  | [], _ => rfl
  | x :: t, h => by
    by_cases hkn : key x = n
    · have hbeq : (n == key x) = true := by simp [hkn]
      simp only [List.map_cons, List.lookup, hbeq, h x (List.Mem.head _) hkn]
    · have hbeq : (n == key x) = false := beq_eq_false_iff_ne.mpr (fun e => hkn e.symm)
      simp only [List.map_cons, List.lookup, hbeq]
      exact lookup_map_congr key F1 F2 n t (fun y hy => h y (List.Mem.tail _ hy))

/-- CARRYING COPIES CHANGES NO READ UNDER AN UNCHAINED OTHER NAME: where no copy that the fact's kind asks bears `n`,
and no membership that the fact's kind asks under `n` keys on a copy of that kind, the fact as the rows see it with
copies reads `n` as the fact with its memberships' fills alone does; if this were false, carrying copies would change a
read under an unrelated name. -/
theorem seenC_getV_other (gaps : List GapKind) (members : List Member) (copies : List WordCopy) (cap : Nat)
    (written : List Fact) (w : Fact) (n : String) (hn : ∀ c ∈ copies, c.asker = w.kind → c.name ≠ n)
    (hmu : ∀ m ∈ members, m.asker = w.kind → m.name = n →
      ∀ p ∈ m.key, sideUnlooked ((copies.filter (fun c => c.asker == w.kind)).map WordCopy.name) p.1) :
    (copiedFact gaps members copies cap written w).getV n =
      (filledFact gaps (lookupsOf members) cap written w).getV n := by
  let extra : List (String × Value) := copyFills gaps copies cap written w
  let w' : Fact := { w with values := w.values ++ extra }
  have hnone : extra.lookup n = none := by
    refine List.lookup_eq_none_iff.mpr (fun p hp => ?_)
    unfold extra copyFills at hp
    obtain ⟨c, hc, rfl⟩ := List.mem_map.mp hp
    obtain ⟨hc1, hc2⟩ := List.mem_filter.mp hc
    have hca : c.asker = w.kind := by simpa using hc2
    have hne := hn c hc1 hca
    simpa using Ne.symm hne
  have hextraNames : extra.map Prod.fst = (copies.filter (fun c => c.asker == w.kind)).map WordCopy.name := by
    unfold extra copyFills
    rw [List.map_map]
    rfl
  have hfills : (lookupFills gaps (lookupsOf members) cap written w').lookup n =
      (lookupFills gaps (lookupsOf members) cap written w).lookup n := by
    unfold lookupFills
    simp only [membershipsOf_lookupsOf]
    change (((members.filter (fun m => m.asker == w.kind)).map Member.membership).map
        (fun m => (m.name, m.word gaps cap written w'))).lookup n =
      (((members.filter (fun m => m.asker == w.kind)).map Member.membership).map
        (fun m => (m.name, m.word gaps cap written w))).lookup n
    simp only [List.map_map]
    refine lookup_map_congr (fun m : Member => m.name)
      (fun m => m.membership.word gaps cap written w') (fun m => m.membership.word gaps cap written w) n
      (members.filter (fun m => m.asker == w.kind)) (fun m hm hmn => ?_)
    obtain ⟨hm1, hm2⟩ := List.mem_filter.mp hm
    have hma : m.asker = w.kind := by simpa using hm2
    exact membership_word_append_unlooked gaps cap written w extra m.membership
      (by rw [hextraNames]; exact hmu m hm1 hma hmn)
  have hget : (copiedFact gaps members copies cap written w).get n =
      (filledFact gaps (lookupsOf members) cap written w).get n := by
    change (filledFact gaps (lookupsOf members) cap written w').get n = _
    simp only [filledFact_get]
    unfold Fact.get
    split <;> rfl
  have hv : (copiedFact gaps members copies cap written w).value? n =
      (filledFact gaps (lookupsOf members) cap written w).value? n := by
    change (filledFact gaps (lookupsOf members) cap written w').value? n = _
    simp only [filledFact_value]
    simp only [w', Fact.value?, List.lookup_append, hnone, Option.or_none]
    rw [hfills]
  unfold Fact.getV
  rw [hget, hv]

end Assure.RuleSet
