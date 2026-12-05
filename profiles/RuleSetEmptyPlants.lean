import profiles.ModelWordEntry
import profiles.PgDeclaredTlsRules
import profiles.PgDeclaredSu1Word

/-! PLANTED ENTRIES AND PLANTED DOCUMENTS FOR WHOLE-AND-EMPTY RELATIONS (profiles/RuleSetEmpty.lean): not imported by
profiles/ModelWordMain.lean or profiles/ModelWordTable.lean, and holds no entry of the table.

Each entry plant shows either that `EmptyLines` (profiles/ModelWordEntry.lean, four lines: `cover`, `subset`, `nodup`,
`declared`) holds of a well-formed entry (all three `EmptyForm` variants, plus a hand-transcribed shell for the six
`emptyKinds` of `PgDeclaredTlsRules`), or that it refuses one defect across fifteen negative entry plants while the
other three lines of `EmptyLines` hold (missing kind from `emptyKinds` failing `cover`; phantom `EmptyDecl` outside
`emptyKinds` failing `subset`; duplicate kind in `empties` failing `nodup`; `EmptyDecl` on an emitted or undeclared
kind; `.at` naming itself, a gap kind, or an emitted kind; `.at` naming an integer, note, undeclared, open-enum, or
`copy_of` operand; `.at` naming a word outside the closed list; or `.at` naming a kind with open identity).

Each document plant runs a planted two-hop fold rule set (`plEmptyRules`: two leaf rules `leaf_a`/`leaf_b`, two part
folds `fold_a`/`fold_b` under `Fold.partTable`, and one obligation fold `ob_fold`) through `modelRunAtE` and shows
what `wordOfRun` gives (and contrasts it with `modelRunAtC` where `empties = []`):
- `.always`: empty relation reads whole and empty (`no_case`) so obligation answers `"holds"` (while `modelRunAtC`
  gives `"neither"`); both relations empty and whole answers `"no_case"` (`"neither"` among decided words);
- `.gaps`: empty with no gap answers `"holds"`; with a kind-wide gap on the kind answers `"neither"`; with a gap on an
  unrelated kind answers `"holds"`;
- `.at`: empty with known `byKind` at the named word answers `"holds"` (or `"fails"` when part B fails); empty with
  wrong word, absent `byKind`, uncertain `byKind`, two `byKind` facts (one wrong), non-string `.int`, absent operand,
  or `.null` value is withheld by `listWithheld` and transitively covers `fold_a` and `ob_fold` (emitting no
  `pla.obligation` fact, word `"neither"`); non-empty relation ignores `wholeEmpty`/`listWithheld` and decides normally
  (`"fails"` / `"holds"`).

NOT ESTABLISHED HERE: that any planted document is read by the evaluator as this model reads it; that `plTlsEmpties`
(hand-transcribed from kernel/profiles/pg-declared/tls/KINDS.maker.json) equals the `empty` members of that JSON file;
or anything about a real profile's runs beyond the `EmptyLines` check on `plTlsEmptyShell`. -/

namespace Assure.RuleSetEmptyPlants

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.ModelWord

/-! ## Planted kinds, gap kind, and two-hop fold rule set -/

/-- Planted gap kind for empty-relation tests. -/
def plGap : GapKind where
  kind := "pl.gap"
  withheld := "withheld_kind"
  extent := "extent"
  refs := ["target"]
  ground := none

/-- Planted kinds' declarations for empty-relation tests. -/
def plDecls : List KindDecl :=
  [⟨"pl.decl",
      [⟨"doc", .string, false, some ["d1", "d2"], .identity, none, none⟩,
       ⟨"items_read", .string, false, some ["none_declared", "declared"], .value, none, none⟩,
       ⟨"open_val", .string, false, none, .value, none, none⟩,
       ⟨"copy_val", .string, false, some ["none_declared"], .value, some "other", none⟩,
       ⟨"count_val", .integer, false, none, .value, none, none⟩,
       ⟨"note_val", .string, false, some ["x"], .note, none, none⟩], none⟩,
   ⟨"pl.open_decl",
      [⟨"doc", .string, false, none, .identity, none, none⟩,
       ⟨"items_read", .string, false, some ["none_declared"], .value, none, none⟩], none⟩,
   ⟨"pl.item_a",
      [⟨"id_a", .string, false, none, .identity, none, none⟩,
       ⟨"ok", .string, false, some ["good", "bad"], .value, none, none⟩], none⟩,
   ⟨"pl.item_b",
      [⟨"id_b", .string, false, none, .identity, none, none⟩,
       ⟨"ok", .string, false, some ["good", "bad"], .value, none, none⟩], none⟩,
   ⟨"pl.gap",
      [⟨"gid", .string, false, some ["g1"], .identity, none, none⟩,
       ⟨"withheld_kind", .string, false, none, .value, none, none⟩,
       ⟨"extent", .string, false, some ["kind", "fact"], .value, none, none⟩,
       ⟨"target", .reference, true, none, .value, none, none⟩], none⟩,
   ⟨"pla.part_a",
      [⟨"obligation", .string, false, none, .value, none, none⟩,
       ⟨"word", .string, false, some ["holds", "fails"], .value, none, none⟩], none⟩,
   ⟨"pla.part_b",
      [⟨"obligation", .string, false, none, .value, none, none⟩,
       ⟨"word", .string, false, none, .value, none, none⟩], none⟩,
   ⟨"pla.part",
      [⟨"part", .string, false, none, .value, none, none⟩,
       ⟨"obligation", .string, false, none, .value, none, none⟩,
       ⟨"word", .string, false, none, .value, none, none⟩], none⟩,
   ⟨"pla.obligation",
      [⟨"obligation", .string, false, none, .value, none, none⟩,
       ⟨"word", .string, false, none, .value, none, none⟩], none⟩]

/-- Helper to build a planted O14 `Row`. -/
def mkPlRow (rid : String) (src : Nat) (inp emit : String) : Row where
  rule_id := rid
  profile := "plant"
  schema_version := 1
  phase := .parseBinding
  priority := 0
  source_order := src
  input_kind := [inp]
  bindings := ["over"]
  selector := []
  operation := .decideEach
  parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")]
  domain := none
  cap := some 64
  coverage_required := false
  question := .other
  unknown := .unread
  refusal := none
  scope := .scoped
  emit := emit
  evidence := []
  order := []
  literal_refs := []
  policy_refs := []

/-- Planted word order for the planted part and obligation folds. -/
def plOrder : List String := ["fails", "holds", "no_case"]

/-- Planted leaf table: `ok = "bad"` fails, `ok = "good"` holds. -/
def plLeafTable : PrecedenceTable :=
  ⟨[⟨1, [⟨.literal, ⟨"ok"⟩, "bad", [], none⟩], .selection, some "fails"⟩,
    ⟨2, [⟨.literal, ⟨"ok"⟩, "good", [], none⟩], .selection, some "holds"⟩]⟩

/-- Planted leaf rule A over `pl.item_a`. -/
def plLeafA : EachRule where
  row := mkPlRow "leaf_a" 1 "pl.item_a" "pla.part_a"
  reads := ["pl.item_a"]
  relation := "pl.item_a"
  order := .source
  keys := [⟨⟨"id_a"⟩, .string⟩]
  table := plLeafTable
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PL-EMPTY"⟩]⟩
  expects := []
  cap := 64

/-- Planted leaf rule B over `pl.item_b`. -/
def plLeafB : EachRule where
  row := mkPlRow "leaf_b" 2 "pl.item_b" "pla.part_b"
  reads := ["pl.item_b"]
  relation := "pl.item_b"
  order := .source
  keys := [⟨⟨"id_b"⟩, .string⟩]
  table := plLeafTable
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PL-EMPTY"⟩]⟩
  expects := []
  cap := 64

/-- Planted part fold A expecting `leaf_a`. -/
def plFoldA : EachRule where
  row := mkPlRow "fold_a" 3 "pla.part_a" "pla.part"
  reads := ["pla.part_a"]
  relation := "pla.part_a"
  order := .source
  keys := []
  table := Fold.partTable noCaseWord plOrder
  stamp := ⟨[⟨⟨"part"⟩, none, some "a"⟩, ⟨⟨"obligation"⟩, none, some "PL-EMPTY"⟩]⟩
  expects := [⟨"leaf_a", [("obligation", "PL-EMPTY")]⟩]
  cap := 64

/-- Planted part fold B expecting `leaf_b`. -/
def plFoldB : EachRule where
  row := mkPlRow "fold_b" 4 "pla.part_b" "pla.part"
  reads := ["pla.part_b"]
  relation := "pla.part_b"
  order := .source
  keys := []
  table := Fold.partTable noCaseWord plOrder
  stamp := ⟨[⟨⟨"part"⟩, none, some "b"⟩, ⟨⟨"obligation"⟩, none, some "PL-EMPTY"⟩]⟩
  expects := [⟨"leaf_b", [("obligation", "PL-EMPTY")]⟩]
  cap := 64

/-- Planted obligation fold expecting `fold_a` and `fold_b`, emitting `pla.obligation`. -/
def plObFold : EachRule where
  row := mkPlRow "ob_fold" 5 "pla.part" "pla.obligation"
  reads := ["pla.part"]
  relation := "pla.part"
  order := .source
  keys := []
  table := Fold.partTable noCaseWord plOrder
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PL-EMPTY"⟩]⟩
  expects := [⟨"fold_a", [("part", "a")]⟩, ⟨"fold_b", [("part", "b")]⟩]
  cap := 64

/-- The planted five-rule two-hop fold rule set. -/
def plEmptyRules : List EachRule := [plLeafA, plLeafB, plFoldA, plFoldB, plObFold]

/-- Helper to build a planted `Entry` with given `emptyKinds` and `empties`. -/
def mkPlEntry (eks : List String) (es : List EmptyDecl) : Entry where
  run := plEmptyRules
  own := plEmptyRules
  members := []
  lookups := []
  decls := plDecls
  gaps := [plGap]
  cap := 64
  answer := "pla.obligation"
  decided := ["holds", "fails"]
  emptyKinds := eks
  empties := es

/-! ## Positive `EmptyLines` plants (all three forms + real TLS six empty kinds) -/

/-- The `.at` empty declaration for `pl.item_a`. -/
def plAtDeclA : EmptyDecl := ⟨"pl.item_a", .at "pl.decl" "items_read" "none_declared"⟩

/-- The `.always` empty declaration for `pl.item_a`. -/
def plAlwaysDeclA : EmptyDecl := ⟨"pl.item_a", .always⟩

/-- The `.always` empty declaration for `pl.item_b`. -/
def plAlwaysDeclB : EmptyDecl := ⟨"pl.item_b", .always⟩

/-- The `.gaps` empty declaration for `pl.item_a`. -/
def plGapsDeclA : EmptyDecl := ⟨"pl.item_a", .gaps⟩

/-- Positive plant: `.at` empty declaration passes `EmptyLines`. -/
theorem plantAtGood_emptyLines : EmptyLines (mkPlEntry ["pl.item_a"] [plAtDeclA]) where
  cover := by decide
  subset := by decide
  nodup := by decide
  declared := by decide

/-- Positive plant: `.always` and `.gaps` empty declarations pass `EmptyLines`. -/
theorem plantAlwaysGapsGood_emptyLines :
    EmptyLines (mkPlEntry ["pl.item_a", "pl.item_b"] [plGapsDeclA, plAlwaysDeclB]) where
  cover := by decide
  subset := by decide
  nodup := by decide
  declared := by decide

/-- Hand-transcribed `.at` empty declarations for `plTlsEmptyShell` (transcribed by hand from
kernel/profiles/pg-declared/tls/KINDS.maker.json; equality with that file is not proved here). -/
def plTlsEmpties : List EmptyDecl :=
  [⟨"pd.tls_channel", .at "pd.tls_decl" "channels_declared" "none_declared"⟩,
   ⟨"pd.tls_case_sens", .at "pd.tls_decl" "sens_declared" "none_declared"⟩,
   ⟨"pd.tls_case_cert", .at "pd.tls_decl" "cert_declared" "none_declared"⟩,
   ⟨"pd.tlsp_record", .at "pd.tls_server" "records_read" "complete"⟩,
   ⟨"pd.tlsp_user_entry", .at "pd.tls_server" "records_read" "complete"⟩,
   ⟨"pd.tlsp_channel", .at "pd.tls_decl" "channels_declared" "none_declared"⟩]

/-- Planted entry shell for `PgDeclaredTlsRules`'s `EmptyLines` check. -/
def plTlsEmptyShell : Entry where
  run := PgDeclaredTlsRules.rules
  own := PgDeclaredTlsRules.rules
  members := PgDeclaredTlsRules.members
  lookups := PgDeclaredTlsRules.lookups
  decls := PgDeclaredTlsRules.makerKinds ++ PgDeclaredTlsRules.answerKinds
  gaps := PgDeclaredSu1.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := pgDeclaredAnswerKind
  decided := pgDeclaredHoldsWords ++ pgDeclaredDisprovenWords
  emptyKinds := PgDeclaredTlsRules.emptyKinds
  empties := plTlsEmpties

/-- POSITIVE REAL-GROUP PLANT: all six `emptyKinds` of `PgDeclaredTlsRules` meet `EmptyLines`. -/
theorem plantTls_emptyLines : EmptyLines plTlsEmptyShell where
  cover := by decide
  subset := by decide
  nodup := by decide
  declared := by decide +kernel

/-! ## Negative `EmptyLines` plants (each fails one line while the other three hold) -/

/-- Negative plant 1: missing kind from `emptyKinds` fails `cover`. -/
def plMissingCover : Entry := mkPlEntry ["pl.item_a"] []

/-- Missing `emptyKinds` coverage is refused by `EmptyLines`. -/
theorem plantMissingCover_refused : ¬ EmptyLines plMissingCover :=
  fun h => absurd h.cover (by decide)

/-- The other three lines (`subset`, `nodup`, `declared`) hold on `plMissingCover`. -/
theorem plantMissingCover_others :
    (∀ d ∈ plMissingCover.empties, d.kind ∈ plMissingCover.emptyKinds) ∧
      (plMissingCover.empties.map (fun d => d.kind)).Nodup ∧
      ∀ d ∈ plMissingCover.empties, d.DeclaredIn plMissingCover.decls plMissingCover.gaps plMissingCover.run := by
  decide

/-- Negative plant 1b: phantom `EmptyDecl` whose kind is absent from `emptyKinds` fails `subset` (closing the
uncertain-to-holds hole where a phantom `.always` on an unlisted kind would call the empty relation whole). -/
def plExtraDecl : Entry := mkPlEntry [] [plAlwaysDeclA]

/-- A phantom `EmptyDecl` outside `emptyKinds` is refused by `EmptyLines.subset`. -/
theorem plantExtraDecl_refused : ¬ EmptyLines plExtraDecl :=
  fun h => absurd h.subset (by decide)

/-- The other three lines (`cover`, `nodup`, `declared`) hold on `plExtraDecl`. -/
theorem plantExtraDecl_others :
    (∀ k ∈ plExtraDecl.emptyKinds, ∃ d ∈ plExtraDecl.empties, d.kind = k) ∧
      (plExtraDecl.empties.map (fun d => d.kind)).Nodup ∧
      ∀ d ∈ plExtraDecl.empties, d.DeclaredIn plExtraDecl.decls plExtraDecl.gaps plExtraDecl.run := by
  decide

/-- Negative plant 2: duplicate kind in `empties` fails `nodup`. -/
def plDupKind : Entry := mkPlEntry ["pl.item_a"] [plAtDeclA, plAlwaysDeclA]

/-- Duplicate kind in `empties` is refused by `EmptyLines`. -/
theorem plantDupKind_refused : ¬ EmptyLines plDupKind :=
  fun h => absurd h.nodup (by decide)

/-- The other three lines (`cover`, `subset`, `declared`) hold on `plDupKind`. -/
theorem plantDupKind_others :
    (∀ k ∈ plDupKind.emptyKinds, ∃ d ∈ plDupKind.empties, d.kind = k) ∧
      (∀ d ∈ plDupKind.empties, d.kind ∈ plDupKind.emptyKinds) ∧
      ∀ d ∈ plDupKind.empties, d.DeclaredIn plDupKind.decls plDupKind.gaps plDupKind.run := by
  decide

/-- Negative plant 3: `EmptyDecl` on an emitted kind fails `declared` (`EmptyOnEmitted`). -/
def plOnEmitted : Entry := mkPlEntry ["pla.part_a"] [⟨"pla.part_a", .always⟩]

/-- An empty declaration on an emitted kind is refused by `EmptyLines`. -/
theorem plantOnEmitted_refused : ¬ EmptyLines plOnEmitted :=
  fun h => absurd h.declared (by decide)

/-- The other three lines (`cover`, `subset`, `nodup`) hold on `plOnEmitted`. -/
theorem plantOnEmitted_others :
    (∀ k ∈ plOnEmitted.emptyKinds, ∃ d ∈ plOnEmitted.empties, d.kind = k) ∧
      (∀ d ∈ plOnEmitted.empties, d.kind ∈ plOnEmitted.emptyKinds) ∧
      (plOnEmitted.empties.map (fun d => d.kind)).Nodup := by
  decide

/-- Negative plant 4: `EmptyDecl` on an undeclared kind fails `declared`. -/
def plUndeclaredKind : Entry := mkPlEntry ["pl.ghost"] [⟨"pl.ghost", .always⟩]

/-- An empty declaration on an undeclared kind is refused by `EmptyLines`. -/
theorem plantUndeclaredKind_refused : ¬ EmptyLines plUndeclaredKind :=
  fun h => absurd h.declared (by decide)

/-- The other three lines (`cover`, `subset`, `nodup`) hold on `plUndeclaredKind`. -/
theorem plantUndeclaredKind_others :
    (∀ k ∈ plUndeclaredKind.emptyKinds, ∃ d ∈ plUndeclaredKind.empties, d.kind = k) ∧
      (∀ d ∈ plUndeclaredKind.empties, d.kind ∈ plUndeclaredKind.emptyKinds) ∧
      (plUndeclaredKind.empties.map (fun d => d.kind)).Nodup := by
  decide

/-- Negative plant 5: `.at` naming the kind itself fails `declared` (`EmptyKindItself`). -/
def plAtSelf : Entry := mkPlEntry ["pl.item_a"] [⟨"pl.item_a", .at "pl.item_a" "ok" "good"⟩]

/-- A self-naming `.at` empty declaration is refused by `EmptyLines`. -/
theorem plantAtSelf_refused : ¬ EmptyLines plAtSelf :=
  fun h => absurd h.declared (by decide)

/-- The other three lines (`cover`, `subset`, `nodup`) hold on `plAtSelf`. -/
theorem plantAtSelf_others :
    (∀ k ∈ plAtSelf.emptyKinds, ∃ d ∈ plAtSelf.empties, d.kind = k) ∧
      (∀ d ∈ plAtSelf.empties, d.kind ∈ plAtSelf.emptyKinds) ∧
      (plAtSelf.empties.map (fun d => d.kind)).Nodup := by
  decide

/-- Negative plant 6: `.at` naming a gap kind fails `declared` (`EmptyKindNotListedMaker`). -/
def plAtGapKind : Entry := mkPlEntry ["pl.item_a"] [⟨"pl.item_a", .at "pl.gap" "extent" "kind"⟩]

/-- An `.at` empty declaration naming a gap kind is refused by `EmptyLines`. -/
theorem plantAtGapKind_refused : ¬ EmptyLines plAtGapKind :=
  fun h => absurd h.declared (by decide)

/-- The other three lines (`cover`, `subset`, `nodup`) hold on `plAtGapKind`. -/
theorem plantAtGapKind_others :
    (∀ k ∈ plAtGapKind.emptyKinds, ∃ d ∈ plAtGapKind.empties, d.kind = k) ∧
      (∀ d ∈ plAtGapKind.empties, d.kind ∈ plAtGapKind.emptyKinds) ∧
      (plAtGapKind.empties.map (fun d => d.kind)).Nodup := by
  decide

/-- Negative plant 7: `.at` naming an emitted kind fails `declared` (`byKind ≠ r.row.emit`; `emptyAtOperandOk` passes
because `pla.part_a.word` has a closed enum). -/
def plAtEmittedKind : Entry := mkPlEntry ["pl.item_a"] [⟨"pl.item_a", .at "pla.part_a" "word" "holds"⟩]

/-- An `.at` empty declaration naming an emitted kind is refused by `EmptyLines`. -/
theorem plantAtEmittedKind_refused : ¬ EmptyLines plAtEmittedKind :=
  fun h => absurd h.declared (by decide)

/-- The other three lines (`cover`, `subset`, `nodup`) and `emptyAtOperandOk` hold on `plAtEmittedKind`, isolating
`byKind ≠ r.row.emit`. -/
theorem plantAtEmittedKind_others :
    (∀ k ∈ plAtEmittedKind.emptyKinds, ∃ d ∈ plAtEmittedKind.empties, d.kind = k) ∧
      (∀ d ∈ plAtEmittedKind.empties, d.kind ∈ plAtEmittedKind.emptyKinds) ∧
      (plAtEmittedKind.empties.map (fun d => d.kind)).Nodup ∧
      emptyAtOperandOk plAtEmittedKind.decls "pla.part_a" "word" "holds" = true := by
  decide

/-- Negative plant 8: `.at` naming an integer, note, or undeclared operand fails `declared`
(`EmptyOperandUndeclared`). -/
def plAtIntOperand : Entry := mkPlEntry ["pl.item_a"] [⟨"pl.item_a", .at "pl.decl" "count_val" "0"⟩]

/-- Negative plant 8b: `.at` naming a note operand fails `declared`. -/
def plAtNoteOperand : Entry := mkPlEntry ["pl.item_a"] [⟨"pl.item_a", .at "pl.decl" "note_val" "x"⟩]

/-- Negative plant 8c: `.at` naming an undeclared operand fails `declared`. -/
def plAtUndeclaredOperand : Entry := mkPlEntry ["pl.item_a"] [⟨"pl.item_a", .at "pl.decl" "no_such" "x"⟩]

/-- Negative plant 8d: `.at` naming an open-enum operand fails `declared` (`EmptyOperandUndeclared`). -/
def plAtOpenOperand : Entry := mkPlEntry ["pl.item_a"] [⟨"pl.item_a", .at "pl.decl" "open_val" "x"⟩]

/-- Negative plant 8e: `.at` naming a `copy_of` operand fails `declared` (`EmptyOperandUndeclared`). -/
def plAtCopyOfOperand : Entry := mkPlEntry ["pl.item_a"] [⟨"pl.item_a", .at "pl.decl" "copy_val" "none_declared"⟩]

/-- Negative plant 8f: `.at` naming a word outside the operand's closed list fails `declared`
(`EmptyWordOutside`). -/
def plAtWordOutside : Entry := mkPlEntry ["pl.item_a"] [⟨"pl.item_a", .at "pl.decl" "items_read" "outside"⟩]

/-- Negative plant 9: `.at` naming a kind with an open identity operand fails `declared`
(`EmptyKindOpenIdentity`). -/
def plAtOpenIdentity : Entry := mkPlEntry ["pl.item_a"] [⟨"pl.item_a", .at "pl.open_decl" "items_read" "none_declared"⟩]

/-- All seven bad-operand / word-outside / open-identity `.at` plants are refused by `EmptyLines`. -/
theorem plantAtBadOperands_refused :
    ¬ EmptyLines plAtIntOperand ∧ ¬ EmptyLines plAtNoteOperand ∧ ¬ EmptyLines plAtUndeclaredOperand ∧
      ¬ EmptyLines plAtOpenOperand ∧ ¬ EmptyLines plAtCopyOfOperand ∧ ¬ EmptyLines plAtWordOutside ∧
      ¬ EmptyLines plAtOpenIdentity :=
  ⟨fun h => absurd h.declared (by decide),
   fun h => absurd h.declared (by decide),
   fun h => absurd h.declared (by decide),
   fun h => absurd h.declared (by decide),
   fun h => absurd h.declared (by decide),
   fun h => absurd h.declared (by decide),
   fun h => absurd h.declared (by decide)⟩

/-- The other three lines (`cover`, `subset`, `nodup`) hold on all seven bad-operand / open-identity `.at` plants. -/
theorem plantAtBadOperands_others :
    ∀ e ∈ [plAtIntOperand, plAtNoteOperand, plAtUndeclaredOperand, plAtOpenOperand, plAtCopyOfOperand,
        plAtWordOutside, plAtOpenIdentity],
      (∀ k ∈ e.emptyKinds, ∃ d ∈ e.empties, d.kind = k) ∧
        (∀ d ∈ e.empties, d.kind ∈ e.emptyKinds) ∧
        (e.empties.map (fun d => d.kind)).Nodup := by
  decide

/-! ## Planted documents and runs through `modelRunAtE` -/

/-- Planted facts helper. -/
def mkPlFact (fid kind : String) (st : Status) (vals : List (String × Value)) : Fact where
  id := fid
  kind := kind
  status := st
  reason := if st = .known then none else some .unread
  certificate := none
  evidence := []
  producer := "maker"
  values := vals

/-- A holding item of `pl.item_b`. -/
def plItemBGood : Fact := mkPlFact "b1" "pl.item_b" .known [("id_b", .str "b1"), ("ok", .str "good")]

/-- A failing item of `pl.item_b`. -/
def plItemBBad : Fact := mkPlFact "b1" "pl.item_b" .known [("id_b", .str "b1"), ("ok", .str "bad")]

/-- A holding item of `pl.item_a`. -/
def plItemAGood : Fact := mkPlFact "a1" "pl.item_a" .known [("id_a", .str "a1"), ("ok", .str "good")]

/-- A failing item of `pl.item_a`. -/
def plItemABad : Fact := mkPlFact "a1" "pl.item_a" .known [("id_a", .str "a1"), ("ok", .str "bad")]

/-- A known `pl.decl` fact with `items_read = .str w`. -/
def plDeclFact (fid w : String) : Fact :=
  mkPlFact fid "pl.decl" .known
    [("doc", .str fid), ("items_read", .str w), ("count_val", .int 0), ("note_val", .str "n")]

/-- Run the planted five-rule set with `empties` and read the table word for `"PL-EMPTY"`. -/
def plWord (empties : List EmptyDecl) (doc : List Fact) : String :=
  wordOfRun "pla.obligation" "PL-EMPTY"
    (modelRunAtE plEmptyRules [] [] empties [plGap] 64 doc) ["holds", "fails"]

/-- Run the planted five-rule set with `empties` and return all emitted `pla.obligation` facts. -/
def plObligations (empties : List EmptyDecl) (doc : List Fact) : List Fact :=
  (modelRunAtE plEmptyRules [] [] empties [plGap] 64 doc).filter (fun f => f.kind == "pla.obligation")

/-- Plant 1 (`.always`): empty `pl.item_a` reads `no_case` so obligation answers `"holds"`, while without `empties`
(`modelRunAtC`) the missing expected answer yields `"neither"`. -/
theorem plant_always_empty_holds :
    plWord [plAlwaysDeclA] [plItemBGood] = "holds" ∧ plWord [] [plItemBGood] = "neither" := by
  decide

/-- Plant 2 (`.always`): both relations empty and whole yield a known `"no_case"` obligation answer (`"neither"` among
decided words). -/
theorem plant_always_both_empty_noCase :
    plWord [plAlwaysDeclA, plAlwaysDeclB] [] = "neither" ∧
      (plObligations [plAlwaysDeclA, plAlwaysDeclB] []).map (fun f => (f.status, f.getV "word")) =
        [(.known, some "no_case")] := by
  decide

/-- Plant 3 (`.gaps`): empty `pl.item_a` with no gap answers `"holds"`. -/
theorem plant_gaps_empty_no_gap_holds :
    plWord [plGapsDeclA] [plItemBGood] = "holds" := by
  decide

/-- Plant 4 (`.gaps`): empty `pl.item_a` with a kind-wide gap on `pl.item_a` has `wholeEmpty = false` and is covered
(no obligation fact emitted, word `"neither"`). -/
theorem plant_gaps_empty_with_gap_neither :
    let gapA := mkPlFact "g1" "pl.gap" .known
      [("gid", .str "g1"), ("withheld_kind", .str "pl.item_a"), ("extent", .str "kind"), ("target", .null)]
    wholeEmpty [plGap] [plGapsDeclA] "pl.item_a" [gapA, plItemBGood] = false ∧
      plObligations [plGapsDeclA] [gapA, plItemBGood] = [] ∧
      plWord [plGapsDeclA] [gapA, plItemBGood] = "neither" := by
  decide

/-- Plant 5 (`.gaps`): a gap on an unrelated kind leaves `pl.item_a` whole and empty (`"holds"`). -/
theorem plant_gaps_empty_other_gap_holds :
    let gapOther := mkPlFact "g1" "pl.gap" .known
      [("gid", .str "g1"), ("withheld_kind", .str "pl.other"), ("extent", .str "kind"), ("target", .null)]
    wholeEmpty [plGap] [plGapsDeclA] "pl.item_a" [gapOther, plItemBGood] = true ∧
      plWord [plGapsDeclA] [gapOther, plItemBGood] = "holds" := by
  decide

/-- Plant 6 (`.at`): empty `pl.item_a` with known `pl.decl` at `"none_declared"` reads whole and empty (`"holds"`),
while `empties = []` gives `"neither"`. -/
theorem plant_at_empty_whole_holds :
    let doc := [plDeclFact "d1" "none_declared", plItemBGood]
    wholeEmpty [plGap] [plAtDeclA] "pl.item_a" doc = true ∧
      listWithheld [plAtDeclA] "pl.item_a" doc = false ∧
      plWord [plAtDeclA] doc = "holds" ∧ plWord [] doc = "neither" := by
  decide

/-- Plant 7 (`.at`): empty whole `pl.item_a` (`no_case`) paired with failing `pl.item_b` gives `"fails"`. -/
theorem plant_at_empty_whole_part_b_fails :
    plWord [plAtDeclA] [plDeclFact "d1" "none_declared", plItemBBad] = "fails" := by
  decide

/-- Plant 8 (`.at`, `LIST_WITHHELD`): empty `pl.item_a` with known `pl.decl` holding `"declared"` is withheld,
transitively covering `fold_a` and `ob_fold` (no `pla.obligation` fact emitted, word `"neither"`). -/
theorem plant_at_empty_wrong_word_withheld :
    let doc := [plDeclFact "d1" "declared", plItemBGood]
    wholeEmpty [plGap] [plAtDeclA] "pl.item_a" doc = false ∧
      listWithheld [plAtDeclA] "pl.item_a" doc = true ∧
      plObligations [plAtDeclA] doc = [] ∧
      plWord [plAtDeclA] doc = "neither" := by
  decide

/-- Plant 9 (`.at`, `LIST_WITHHELD`): empty `pl.item_a` with NO `pl.decl` fact in document is withheld (`"neither"`,
no obligation emitted). -/
theorem plant_at_empty_no_bykind_withheld :
    listWithheld [plAtDeclA] "pl.item_a" [plItemBGood] = true ∧
      plObligations [plAtDeclA] [plItemBGood] = [] ∧
      plWord [plAtDeclA] [plItemBGood] = "neither" := by
  decide

/-- Plant 10 (`.at`, `LIST_WITHHELD`): empty `pl.item_a` with an uncertain `pl.decl` fact holding `"none_declared"` is
withheld (`"neither"`, no obligation emitted). -/
theorem plant_at_empty_uncertain_bykind_withheld :
    let uDecl := mkPlFact "d1" "pl.decl" .uncertain
      [("doc", .str "d1"), ("items_read", .str "none_declared"), ("count_val", .int 0), ("note_val", .str "n")]
    listWithheld [plAtDeclA] "pl.item_a" [uDecl, plItemBGood] = true ∧
      plObligations [plAtDeclA] [uDecl, plItemBGood] = [] ∧
      plWord [plAtDeclA] [uDecl, plItemBGood] = "neither" := by
  decide

/-- Plant 11 (`.at`, `LIST_WITHHELD`): empty `pl.item_a` with two `pl.decl` facts (one at `"none_declared"`, one at
`"declared"`) is withheld (`"neither"`). -/
theorem plant_at_empty_two_bykind_one_wrong_withheld :
    let doc := [plDeclFact "d1" "none_declared", plDeclFact "d2" "declared", plItemBGood]
    listWithheld [plAtDeclA] "pl.item_a" doc = true ∧
      plObligations [plAtDeclA] doc = [] ∧
      plWord [plAtDeclA] doc = "neither" := by
  decide

/-- Plant 12 (`.at`, `.str` check): a known `pl.decl` holding `.int 0` rather than `.str "0"` fails `atWhole` (matching
`lookup.rs:1226`, `FactValue::Str`) and is withheld. -/
theorem plant_at_empty_non_string_value_withheld :
    let dInt := mkPlFact "d1" "pl.decl" .known [("doc", .str "d1"), ("items_read", .int 0)]
    let declZero : EmptyDecl := ⟨"pl.item_a", .at "pl.decl" "items_read" "0"⟩
    atWhole "pl.decl" "items_read" "0" [dInt] = false ∧
      listWithheld [declZero] "pl.item_a" [dInt, plItemBGood] = true ∧
      plWord [declZero] [dInt, plItemBGood] = "neither" := by
  decide

/-- Plant 12b (`.at`, absent operand): a known `pl.decl` omitting `items_read` fails `atWhole` and is withheld. -/
theorem plant_at_empty_absent_operand_withheld :
    let dAbsent := mkPlFact "d1" "pl.decl" .known [("doc", .str "d1")]
    atWhole "pl.decl" "items_read" "none_declared" [dAbsent] = false ∧
      listWithheld [plAtDeclA] "pl.item_a" [dAbsent, plItemBGood] = true ∧
      plObligations [plAtDeclA] [dAbsent, plItemBGood] = [] ∧
      plWord [plAtDeclA] [dAbsent, plItemBGood] = "neither" := by
  decide

/-- Plant 12c (`.at`, `.null` value): a known `pl.decl` holding `.null` on `items_read` fails `atWhole` and is
withheld. -/
theorem plant_at_empty_null_value_withheld :
    let dNull := mkPlFact "d1" "pl.decl" .known [("doc", .str "d1"), ("items_read", .null)]
    atWhole "pl.decl" "items_read" "none_declared" [dNull] = false ∧
      listWithheld [plAtDeclA] "pl.item_a" [dNull, plItemBGood] = true ∧
      plObligations [plAtDeclA] [dNull, plItemBGood] = [] ∧
      plWord [plAtDeclA] [dNull, plItemBGood] = "neither" := by
  decide

/-- Plant 13 (`.at`, non-empty relation): when `pl.item_a` holds a failing fact and `pl.decl` holds `"declared"`,
neither `wholeEmpty` nor `listWithheld` fires and `leaf_a` runs normally (`"fails"`). -/
theorem plant_at_nonempty_runs_normal_fails :
    plWord [plAtDeclA] [plDeclFact "d1" "declared", plItemABad, plItemBGood] = "fails" := by
  decide

/-- Plant 14 (`.at`, non-empty relation): when `pl.item_a` and `pl.item_b` both hold, obligation answers `"holds"`. -/
theorem plant_at_nonempty_runs_normal_holds :
    plWord [plAtDeclA] [plDeclFact "d1" "declared", plItemAGood, plItemBGood] = "holds" := by
  decide

/-- Plant 15 (nil invariance): at `empties = []`, `modelRunAtE` agrees identically with `modelRunAtC`. -/
theorem plant_nil_eq_modelRunAtC :
    modelRunAtE plEmptyRules [] [] [] [plGap] 64 [plDeclFact "d1" "none_declared", plItemBGood] =
      modelRunAtC plEmptyRules [] [] [plGap] 64 [plDeclFact "d1" "none_declared", plItemBGood] := by
  decide

end Assure.RuleSetEmptyPlants
