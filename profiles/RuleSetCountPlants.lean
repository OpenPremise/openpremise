import profiles.ModelWordEntry
import profiles.PgDeclaredHostAccessRules

/-! PLANTED ENTRIES AND PLANTED DOCUMENTS FOR ZERO-KEY COUNTS (profiles/RuleSetCount.lean) AND CHAINED COPY-KEYED
MEMBERSHIPS (profiles/RuleSetCopy.lean): not imported by profiles/ModelWordMain.lean or profiles/ModelWordTable.lean,
and holds no entry of the table.

1. `CountLines` entry plants (profiles/ModelWordEntry.lean, five lines: `cover`, `subset`, `nodup`, `declared`,
   `listed`): positive entries (`inListed = true`, `inListed = false`, and no counts), plus seventeen negative entry
   plants that each fail one line while the remaining lines hold (missing count failing `cover`, mismatched `inKind`,
   phantom count failing `subset`, duplicate `(asker, name)` failing `nodup`, undeclared/non-integer/note/`copy_of`/
   reserved count operand, undeclared/emitted/gap `asker`, undeclared/emitted/gap `inKind`, and both `listed`
   mismatches: `inListed = true` absent from `listedKinds` and `inListed = false` present in `listedKinds`).
2. Real `PgDeclaredHostAccessRules` lookup shell: decides over the printed `pg-declared/host-access` lookups and
   declarations (including all seven chained copy-keyed memberships `hba_pin3`, `hba_pin1`, `hba_pin4`,
   `hba_forb_excl`, `hba_forb_incl`, `hba_pin5`, `hba_pin2`) that `Lookup.Carried`, `memberships`,
   `WordCopy.DeclaredIn`, `Member.CopyKeysDeclaredIn`, and `zeroCounts = []` hold.
3. Planted-document `CountsOk` and `factsWordK` theorems by `decide` covering every refusal and admission branch of
   kernel/src/eval/lookup.rs:1013-1047, 1359-1392: `CountsOnce` (duplicate asker identity, duplicate counted identity,
   no-identity counted kind), `CountBelowZero` (known and uncertain asker), non-known asker with positive count
   admitted, null/absent count admitted, `CountOverNotKnown` (both `inListed = false` and `inListed = true` under a
   kind-wide gap), `CountOverGap` (refused at `inListed = false`, admitted at `inListed = true`, unrelated gap
   admitted, safe fact-extent gap admitted), `CountAboveBound` (refused above bound, admitted at or below bound), and
   end-to-end `checkRunFilledK`/`factsWordK` (with `WrittenReadable`, `WrittenValid`, `DocumentCondition`,
   `checkRunFilledE`, and `factsWordE` confirmed on refusal documents).
4. Planted-document chained copy-keyed membership theorems by `decide` covering Form-1 and Form-2 earlier copies
   feeding a later membership (`holds`, `fails`, miss/null copy -> `neither`, gap on copy's `inKind` -> `neither`,
   withheld text U+00A0 copied into membership -> `leftNull` -> `neither`, and plain twin U+200B -> `holds`).

NOT ESTABLISHED HERE: that any planted document is read by the evaluator as this model reads it; that any planted
entry's `listedKinds` matches a real group's `KINDS.maker.json`; or anything about a real profile's runs beyond the
decided lookup shell on `PgDeclaredHostAccessRules`. -/

namespace Assure.RuleSetCountPlants

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.ModelWord

/-! ## The five lines of `CountLines`, one proposition each -/

/-- The line `cover` of `CountLines`. -/
def LineCountCover (e : Entry) : Prop :=
  ∀ c ∈ zeroCounts e.lookups, ∃ w ∈ e.counts, w.asker = c.asker ∧ w.name = c.name ∧ w.inKind = c.inKind

/-- The line `subset` of `CountLines`. -/
def LineCountSubset (e : Entry) : Prop :=
  ∀ w ∈ e.counts, ∃ c ∈ zeroCounts e.lookups, c.asker = w.asker ∧ c.name = w.name ∧ c.inKind = w.inKind

/-- The line `nodup` of `CountLines`. -/
def LineCountNodup (e : Entry) : Prop := (e.counts.map (fun w => (w.asker, w.name))).Nodup

/-- The line `declared` of `CountLines`. -/
def LineCountDeclared (e : Entry) : Prop := ∀ w ∈ e.counts, w.DeclaredIn e.decls e.gaps e.run

/-- The line `listed` of `CountLines`. -/
def LineCountListed (e : Entry) : Prop := ∀ w ∈ e.counts, w.inListed = decide (w.inKind ∈ e.listedKinds)

/-- `LineCountCover` is decided from the entry. -/
instance (e : Entry) : Decidable (LineCountCover e) :=
  inferInstanceAs (Decidable (
    ∀ c ∈ zeroCounts e.lookups, ∃ w ∈ e.counts, w.asker = c.asker ∧ w.name = c.name ∧ w.inKind = c.inKind))

/-- `LineCountSubset` is decided from the entry. -/
instance (e : Entry) : Decidable (LineCountSubset e) :=
  inferInstanceAs (Decidable (
    ∀ w ∈ e.counts, ∃ c ∈ zeroCounts e.lookups, c.asker = w.asker ∧ c.name = w.name ∧ c.inKind = w.inKind))

/-- `LineCountNodup` is decided from the entry. -/
instance (e : Entry) : Decidable (LineCountNodup e) :=
  inferInstanceAs (Decidable ((e.counts.map (fun w => (w.asker, w.name))).Nodup))

/-- `LineCountDeclared` is decided from the entry. -/
instance (e : Entry) : Decidable (LineCountDeclared e) :=
  inferInstanceAs (Decidable (∀ w ∈ e.counts, w.DeclaredIn e.decls e.gaps e.run))

/-- `LineCountListed` is decided from the entry. -/
instance (e : Entry) : Decidable (LineCountListed e) :=
  inferInstanceAs (Decidable (∀ w ∈ e.counts, w.inListed = decide (w.inKind ∈ e.listedKinds)))

/-- THE FIVE PROPOSITIONS ARE `CountLines`. -/
theorem countLines_iff (e : Entry) :
    CountLines e ↔
      LineCountCover e ∧ LineCountSubset e ∧ LineCountNodup e ∧ LineCountDeclared e ∧ LineCountListed e :=
  ⟨fun h => ⟨h.cover, h.subset, h.nodup, h.declared, h.listed⟩, fun ⟨a, b, c, d, l⟩ => ⟨a, b, c, d, l⟩⟩

/-! ## Planted kinds, gap kind, rule, and entry helpers -/

/-- Planted gap kind for count and chained-membership tests. -/
def plGap : GapKind where
  kind := "pl.c_gap"
  withheld := "withheld_kind"
  extent := "extent"
  refs := ["target"]
  ground := none

/-- Planted kinds' declarations for `CountLines` entry plants (holding test operands for negative declaration
plants). -/
def plEntryDecls : List KindDecl :=
  [⟨"pl.c_ask",
      [⟨"doc", .string, false, none, .identity, none, none⟩,
       ⟨"n_items", .integer, true, none, .value, none, none⟩,
       ⟨"s_val", .string, false, none, .value, none, none⟩,
       ⟨"note_n", .integer, true, none, .note, none, none⟩,
       ⟨"copy_n", .integer, true, none, .value, some "n_items", none⟩,
       ⟨"evidence", .integer, true, none, .value, none, none⟩], none⟩,
   ⟨"pl.c_item",
      [⟨"iid", .string, false, none, .identity, none, none⟩,
       ⟨"ok", .string, false, some ["good", "bad"], .value, none, none⟩,
       ⟨"opt_tag", .string, true, none, .value, none, none⟩], none⟩,
   ⟨"pl.c_gap",
      [⟨"extent", .string, false, some ["kind", "fact"], .value, none, none⟩,
       ⟨"gid", .string, false, none, .identity, none, none⟩,
       ⟨"n_items", .integer, true, none, .value, none, none⟩,
       ⟨"target", .reference, true, none, .value, none, none⟩,
       ⟨"withheld_kind", .string, false, none, .value, none, none⟩], none⟩,
   ⟨"pla.c_part",
      [⟨"doc", .string, false, none, .identity, none, none⟩,
       ⟨"n_items", .integer, true, none, .value, none, none⟩], none⟩,
   ⟨"pla.c_obligation",
      [⟨"obligation", .string, false, none, .value, none, none⟩,
       ⟨"word", .string, false, some ["holds", "fails"], .value, none, none⟩], none⟩]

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

/-- Planted rule over `pl.c_ask` testing the maker's own written integer operand `n_items` (`>= 1` -> `holds`,
`= 0` -> `fails`), emitting `pla.c_obligation`. -/
def plCountRule : EachRule where
  row := mkPlRow "pl-cnt-0" 0 "pl.c_ask" "pla.c_obligation"
  reads := ["pl.c_ask"]
  relation := "pl.c_ask"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table :=
    ⟨[⟨1, [⟨.cmp, ⟨"n_items"⟩, "1", [], some .ge⟩], .selection, some "holds"⟩,
      ⟨2, [⟨.cmp, ⟨"n_items"⟩, "0", [], some .eq⟩], .selection, some "fails"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PL-CNT"⟩]⟩
  expects := []
  cap := 64

/-- Second planted rule emitting `pla.c_part` (used to test emitted-kind refusals in `WordCount.DeclaredIn`). -/
def plEmitPartRule : EachRule where
  row := mkPlRow "pl-cnt-part" 1 "pl.c_ask" "pla.c_part"
  reads := ["pl.c_ask"]
  relation := "pl.c_ask"
  order := .source
  keys := [⟨⟨"doc"⟩, .string⟩]
  table := ⟨[⟨1, [], .selection, some "ok"⟩]⟩
  stamp := ⟨[]⟩
  expects := []
  cap := 64

/-- Helper to build a planted `Entry` for `CountLines` tests. -/
def mkCntEntry (lookups : List Lookup) (counts : List WordCount)
    (listedKinds : List String := ["pl.c_item"]) : Entry where
  run := [plCountRule, plEmitPartRule]
  own := [plCountRule]
  members := memberships lookups
  lookups := lookups
  decls := plEntryDecls
  gaps := [plGap]
  cap := 64
  answer := "pla.c_obligation"
  decided := ["holds", "fails"]
  listedKinds := listedKinds
  counts := counts

/-- The well-formed zero-key count lookup on `pl.c_ask` counting `pl.c_item`. -/
def plZeroCount : Count := ⟨"pl.c_ask", "n_items", "pl.c_item", []⟩

/-- The well-formed `WordCount` with `inListed = true`. -/
def plWordCountListed : WordCount := ⟨"pl.c_ask", "n_items", "pl.c_item", true⟩

/-- The well-formed `WordCount` with `inListed = false`. -/
def plWordCountSource : WordCount := ⟨"pl.c_ask", "n_items", "pl.c_item", false⟩

/-! ## Positive `CountLines` entry plants -/

/-- POSITIVE: a well-formed zero-key count (`inListed = true`) passes `CountLines`. -/
theorem plantCountListedGood_lines : CountLines (mkCntEntry [.count plZeroCount] [plWordCountListed]) :=
  (countLines_iff _).mpr (by decide)

/-- POSITIVE: a well-formed zero-key count (`inListed = false`, absent from `listedKinds`) passes `CountLines`. -/
theorem plantCountSourceGood_lines : CountLines (mkCntEntry [.count plZeroCount] [plWordCountSource] []) :=
  (countLines_iff _).mpr (by decide)

/-- POSITIVE: an entry with no zero-key counts passes `CountLines`. -/
theorem plantCountNilGood_lines : CountLines (mkCntEntry [] [] []) :=
  (countLines_iff _).mpr (by decide)

/-! ## Negative `CountLines` entry plants (with 4-of-5 isolation) -/

/-- Missing count from `counts`: fails `cover`, other four hold. -/
def plCntMissingCover : Entry := mkCntEntry [.count plZeroCount] []
/-- `plCntMissingCover` fails `CountLines` by `cover`. -/
theorem plCntMissingCover_refused : ¬ CountLines plCntMissingCover :=
  fun h => (by decide : ¬ LineCountCover plCntMissingCover) h.cover
/-- `plCntMissingCover` meets the other four lines. -/
theorem plCntMissingCover_others :
    LineCountSubset plCntMissingCover ∧ LineCountNodup plCntMissingCover ∧
      LineCountDeclared plCntMissingCover ∧ LineCountListed plCntMissingCover := by decide

/-- Wrong `inKind` on `WordCount`: fails `cover` and `subset`; `nodup`, `declared` and `listed` hold. -/
def plCntWrongInKind : Entry :=
  mkCntEntry [.count plZeroCount] [⟨"pl.c_ask", "n_items", "pl.c_ask", true⟩] ["pl.c_ask"]
/-- `plCntWrongInKind` fails `CountLines` by `cover`. -/
theorem plCntWrongInKind_refused : ¬ CountLines plCntWrongInKind :=
  fun h => (by decide : ¬ LineCountCover plCntWrongInKind) h.cover
/-- `plCntWrongInKind` also fails `subset`, while `nodup`, `declared` and `listed` hold. -/
theorem plCntWrongInKind_others :
    ¬ LineCountSubset plCntWrongInKind ∧ LineCountNodup plCntWrongInKind ∧
      LineCountDeclared plCntWrongInKind ∧ LineCountListed plCntWrongInKind := by decide

/-- Phantom `WordCount` not in `lookups`: fails `subset`, other four hold. -/
def plCntExtraSubset : Entry := mkCntEntry [] [plWordCountListed]
/-- `plCntExtraSubset` fails `CountLines` by `subset`. -/
theorem plCntExtraSubset_refused : ¬ CountLines plCntExtraSubset :=
  fun h => (by decide : ¬ LineCountSubset plCntExtraSubset) h.subset
/-- `plCntExtraSubset` meets the other four lines. -/
theorem plCntExtraSubset_others :
    LineCountCover plCntExtraSubset ∧ LineCountNodup plCntExtraSubset ∧
      LineCountDeclared plCntExtraSubset ∧ LineCountListed plCntExtraSubset := by decide

/-- Duplicate `(asker, name)` in `counts`: fails `nodup`, other four hold. -/
def plCntDupPair : Entry := mkCntEntry [.count plZeroCount] [plWordCountListed, plWordCountListed]
/-- `plCntDupPair` fails `CountLines` by `nodup`. -/
theorem plCntDupPair_refused : ¬ CountLines plCntDupPair :=
  fun h => (by decide : ¬ LineCountNodup plCntDupPair) h.nodup
/-- `plCntDupPair` meets the other four lines. -/
theorem plCntDupPair_others :
    LineCountCover plCntDupPair ∧ LineCountSubset plCntDupPair ∧
      LineCountDeclared plCntDupPair ∧ LineCountListed plCntDupPair := by decide

/-- Undeclared count operand `no_such`: fails `declared`, other four hold. -/
def plCntUndeclaredName : Entry :=
  mkCntEntry [.count ⟨"pl.c_ask", "no_such", "pl.c_item", []⟩] [⟨"pl.c_ask", "no_such", "pl.c_item", true⟩]
/-- `plCntUndeclaredName` fails `CountLines` by `declared`. -/
theorem plCntUndeclaredName_refused : ¬ CountLines plCntUndeclaredName :=
  fun h => (by decide : ¬ LineCountDeclared plCntUndeclaredName) h.declared
/-- `plCntUndeclaredName` meets the other four lines. -/
theorem plCntUndeclaredName_others :
    LineCountCover plCntUndeclaredName ∧ LineCountSubset plCntUndeclaredName ∧
      LineCountNodup plCntUndeclaredName ∧ LineCountListed plCntUndeclaredName := by decide

/-- Non-integer count operand `s_val`: fails `declared`, other four hold. -/
def plCntNonIntName : Entry :=
  mkCntEntry [.count ⟨"pl.c_ask", "s_val", "pl.c_item", []⟩] [⟨"pl.c_ask", "s_val", "pl.c_item", true⟩]
/-- `plCntNonIntName` fails `CountLines` by `declared`. -/
theorem plCntNonIntName_refused : ¬ CountLines plCntNonIntName :=
  fun h => (by decide : ¬ LineCountDeclared plCntNonIntName) h.declared
/-- `plCntNonIntName` meets the other four lines. -/
theorem plCntNonIntName_others :
    LineCountCover plCntNonIntName ∧ LineCountSubset plCntNonIntName ∧
      LineCountNodup plCntNonIntName ∧ LineCountListed plCntNonIntName := by decide

/-- Integer note count operand `note_n`: fails `declared`, other four hold. -/
def plCntNoteName : Entry :=
  mkCntEntry [.count ⟨"pl.c_ask", "note_n", "pl.c_item", []⟩] [⟨"pl.c_ask", "note_n", "pl.c_item", true⟩]
/-- `plCntNoteName` fails `CountLines` by `declared`. -/
theorem plCntNoteName_refused : ¬ CountLines plCntNoteName :=
  fun h => (by decide : ¬ LineCountDeclared plCntNoteName) h.declared
/-- `plCntNoteName` meets the other four lines. -/
theorem plCntNoteName_others :
    LineCountCover plCntNoteName ∧ LineCountSubset plCntNoteName ∧
      LineCountNodup plCntNoteName ∧ LineCountListed plCntNoteName := by decide

/-- `copy_of` integer count operand `copy_n`: fails `declared`, other four hold. -/
def plCntCopyOfName : Entry :=
  mkCntEntry [.count ⟨"pl.c_ask", "copy_n", "pl.c_item", []⟩] [⟨"pl.c_ask", "copy_n", "pl.c_item", true⟩]
/-- `plCntCopyOfName` fails `CountLines` by `declared`. -/
theorem plCntCopyOfName_refused : ¬ CountLines plCntCopyOfName :=
  fun h => (by decide : ¬ LineCountDeclared plCntCopyOfName) h.declared
/-- `plCntCopyOfName` meets the other four lines. -/
theorem plCntCopyOfName_others :
    LineCountCover plCntCopyOfName ∧ LineCountSubset plCntCopyOfName ∧
      LineCountNodup plCntCopyOfName ∧ LineCountListed plCntCopyOfName := by decide

/-- Reserved count operand name `evidence`: fails `declared`, other four hold. -/
def plCntReservedName : Entry :=
  mkCntEntry [.count ⟨"pl.c_ask", "evidence", "pl.c_item", []⟩] [⟨"pl.c_ask", "evidence", "pl.c_item", true⟩]
/-- `plCntReservedName` fails `CountLines` by `declared`. -/
theorem plCntReservedName_refused : ¬ CountLines plCntReservedName :=
  fun h => (by decide : ¬ LineCountDeclared plCntReservedName) h.declared
/-- `plCntReservedName` meets the other four lines. -/
theorem plCntReservedName_others :
    LineCountCover plCntReservedName ∧ LineCountSubset plCntReservedName ∧
      LineCountNodup plCntReservedName ∧ LineCountListed plCntReservedName := by decide

/-- Undeclared asking kind `pl.ghost`: fails `declared`, other four hold. -/
def plCntUndeclaredAsker : Entry :=
  mkCntEntry [.count ⟨"pl.ghost", "n_items", "pl.c_item", []⟩] [⟨"pl.ghost", "n_items", "pl.c_item", true⟩]
/-- `plCntUndeclaredAsker` fails `CountLines` by `declared`. -/
theorem plCntUndeclaredAsker_refused : ¬ CountLines plCntUndeclaredAsker :=
  fun h => (by decide : ¬ LineCountDeclared plCntUndeclaredAsker) h.declared
/-- `plCntUndeclaredAsker` meets the other four lines. -/
theorem plCntUndeclaredAsker_others :
    LineCountCover plCntUndeclaredAsker ∧ LineCountSubset plCntUndeclaredAsker ∧
      LineCountNodup plCntUndeclaredAsker ∧ LineCountListed plCntUndeclaredAsker := by decide

/-- Undeclared counted kind `pl.ghost`: fails `declared`, other four hold. -/
def plCntUndeclaredInKind : Entry :=
  mkCntEntry [.count ⟨"pl.c_ask", "n_items", "pl.ghost", []⟩] [⟨"pl.c_ask", "n_items", "pl.ghost", true⟩] ["pl.ghost"]
/-- `plCntUndeclaredInKind` fails `CountLines` by `declared`. -/
theorem plCntUndeclaredInKind_refused : ¬ CountLines plCntUndeclaredInKind :=
  fun h => (by decide : ¬ LineCountDeclared plCntUndeclaredInKind) h.declared
/-- `plCntUndeclaredInKind` meets the other four lines. -/
theorem plCntUndeclaredInKind_others :
    LineCountCover plCntUndeclaredInKind ∧ LineCountSubset plCntUndeclaredInKind ∧
      LineCountNodup plCntUndeclaredInKind ∧ LineCountListed plCntUndeclaredInKind := by decide

/-- Emitted asking kind `pla.c_part`: fails `declared`, other four hold. -/
def plCntEmittedAsker : Entry :=
  mkCntEntry [.count ⟨"pla.c_part", "n_items", "pl.c_item", []⟩] [⟨"pla.c_part", "n_items", "pl.c_item", true⟩]
/-- `plCntEmittedAsker` fails `CountLines` by `declared`. -/
theorem plCntEmittedAsker_refused : ¬ CountLines plCntEmittedAsker :=
  fun h => (by decide : ¬ LineCountDeclared plCntEmittedAsker) h.declared
/-- `plCntEmittedAsker` meets the other four lines. -/
theorem plCntEmittedAsker_others :
    LineCountCover plCntEmittedAsker ∧ LineCountSubset plCntEmittedAsker ∧
      LineCountNodup plCntEmittedAsker ∧ LineCountListed plCntEmittedAsker := by decide

/-- Emitted counted kind `pla.c_part`: fails `declared`, other four hold. -/
def plCntEmittedInKind : Entry :=
  mkCntEntry [.count ⟨"pl.c_ask", "n_items", "pla.c_part", []⟩] [⟨"pl.c_ask", "n_items", "pla.c_part", true⟩]
    ["pla.c_part"]
/-- `plCntEmittedInKind` fails `CountLines` by `declared`. -/
theorem plCntEmittedInKind_refused : ¬ CountLines plCntEmittedInKind :=
  fun h => (by decide : ¬ LineCountDeclared plCntEmittedInKind) h.declared
/-- `plCntEmittedInKind` meets the other four lines. -/
theorem plCntEmittedInKind_others :
    LineCountCover plCntEmittedInKind ∧ LineCountSubset plCntEmittedInKind ∧
      LineCountNodup plCntEmittedInKind ∧ LineCountListed plCntEmittedInKind := by decide

/-- Gap kind as asking kind `pl.c_gap`: fails `declared`, other four hold. -/
def plCntGapAsker : Entry :=
  mkCntEntry [.count ⟨"pl.c_gap", "n_items", "pl.c_item", []⟩] [⟨"pl.c_gap", "n_items", "pl.c_item", true⟩]
/-- `plCntGapAsker` fails `CountLines` by `declared`. -/
theorem plCntGapAsker_refused : ¬ CountLines plCntGapAsker :=
  fun h => (by decide : ¬ LineCountDeclared plCntGapAsker) h.declared
/-- `plCntGapAsker` meets the other four lines. -/
theorem plCntGapAsker_others :
    LineCountCover plCntGapAsker ∧ LineCountSubset plCntGapAsker ∧
      LineCountNodup plCntGapAsker ∧ LineCountListed plCntGapAsker := by decide

/-- Gap kind as counted kind `pl.c_gap`: fails `declared`, other four hold. -/
def plCntGapInKind : Entry :=
  mkCntEntry [.count ⟨"pl.c_ask", "n_items", "pl.c_gap", []⟩] [⟨"pl.c_ask", "n_items", "pl.c_gap", true⟩] ["pl.c_gap"]
/-- `plCntGapInKind` fails `CountLines` by `declared`. -/
theorem plCntGapInKind_refused : ¬ CountLines plCntGapInKind :=
  fun h => (by decide : ¬ LineCountDeclared plCntGapInKind) h.declared
/-- `plCntGapInKind` meets the other four lines. -/
theorem plCntGapInKind_others :
    LineCountCover plCntGapInKind ∧ LineCountSubset plCntGapInKind ∧
      LineCountNodup plCntGapInKind ∧ LineCountListed plCntGapInKind := by decide

/-- `inListed = true` while `inKind` is absent from `listedKinds` (source kind): fails `listed`, other four hold. -/
def plCntListedTrueOnSource : Entry := mkCntEntry [.count plZeroCount] [plWordCountListed] []
/-- `plCntListedTrueOnSource` fails `CountLines` by `listed`. -/
theorem plCntListedTrueOnSource_refused : ¬ CountLines plCntListedTrueOnSource :=
  fun h => (by decide : ¬ LineCountListed plCntListedTrueOnSource) h.listed
/-- `plCntListedTrueOnSource` meets the other four lines. -/
theorem plCntListedTrueOnSource_others :
    LineCountCover plCntListedTrueOnSource ∧ LineCountSubset plCntListedTrueOnSource ∧
      LineCountNodup plCntListedTrueOnSource ∧ LineCountDeclared plCntListedTrueOnSource := by decide

/-- `inListed = false` while `inKind` is present in `listedKinds`: fails `listed`, other four hold. -/
def plCntListedFalseOnListed : Entry := mkCntEntry [.count plZeroCount] [plWordCountSource] ["pl.c_item"]
/-- `plCntListedFalseOnListed` fails `CountLines` by `listed`. -/
theorem plCntListedFalseOnListed_refused : ¬ CountLines plCntListedFalseOnListed :=
  fun h => (by decide : ¬ LineCountListed plCntListedFalseOnListed) h.listed
/-- `plCntListedFalseOnListed` meets the other four lines. -/
theorem plCntListedFalseOnListed_others :
    LineCountCover plCntListedFalseOnListed ∧ LineCountSubset plCntListedFalseOnListed ∧
      LineCountNodup plCntListedFalseOnListed ∧ LineCountDeclared plCntListedFalseOnListed := by decide

/-! ## Real `PgDeclaredHostAccessRules` lookup shell (all seven chained copy-keyed memberships) -/

/-- The kinds' declarations of the printed `pg-declared/host-access` group. -/
def hbaDecls : List KindDecl :=
  PgDeclaredHostAccessRules.makerKinds ++ PgDeclaredHostAccessRules.answerKinds

/-- REAL GROUP LOOKUP SHELL: every lookup of `PgDeclaredHostAccessRules` (including all seven chained copy-keyed
memberships) is carried by `Lookup.Carried`. -/
theorem hba_lookups_carried :
    ∀ l ∈ PgDeclaredHostAccessRules.lookups, l.Carried PgDeclaredHostAccessRules.lookups := by decide

/-- REAL GROUP LOOKUP SHELL: `memberships` matches `PgDeclaredHostAccessRules.members`, every carried copy meets
`WordCopy.DeclaredIn`, every membership meets `Member.CopyKeysDeclaredIn`, and `zeroCounts` is empty. -/
theorem hba_lookups_declared :
    memberships PgDeclaredHostAccessRules.lookups = PgDeclaredHostAccessRules.members ∧
      (∀ c ∈ wordCopies PgDeclaredHostAccessRules.lookups, c.DeclaredIn hbaDecls) ∧
      (∀ m ∈ PgDeclaredHostAccessRules.members,
        m.CopyKeysDeclaredIn PgDeclaredHostAccessRules.lookups hbaDecls) ∧
      zeroCounts PgDeclaredHostAccessRules.lookups = [] := by decide

/-! ## Planted-document `CountsOk` and `factsWordK` theorems -/

/-- Minimal declarations (alphabetical operand order) for planted `factsWordK` document tests. -/
def plDocDecls : List KindDecl :=
  [⟨"pl.c_ask",
      [⟨"doc", .string, false, none, .identity, none, none⟩,
       ⟨"n_items", .integer, true, none, .value, none, none⟩], none⟩,
   ⟨"pl.c_item",
      [⟨"iid", .string, false, none, .identity, none, none⟩,
       ⟨"ok", .string, false, some ["good", "bad"], .value, none, none⟩,
       ⟨"opt_tag", .string, true, none, .value, none, none⟩], none⟩,
   ⟨"pl.c_noid",
      [⟨"ok", .string, false, some ["good", "bad"], .value, none, none⟩], none⟩,
   ⟨"pl.c_gap",
      [⟨"extent", .string, false, some ["kind", "fact"], .value, none, none⟩,
       ⟨"gid", .string, false, none, .identity, none, none⟩,
       ⟨"target", .reference, true, none, .value, none, none⟩,
       ⟨"withheld_kind", .string, false, none, .value, none, none⟩], none⟩]

/-- Helper to construct a planted fact. -/
def plFact (id kind : String) (status : Status) (values : List (String × Value)) : Fact :=
  ⟨id, kind, status, none, none, [], "pl", values⟩

/-- Helper to construct a `pl.c_ask` fact with alphabetical operands. -/
def plAsk (id doc : String) (status : Status) (n : Value) : Fact :=
  plFact id "pl.c_ask" status [("doc", .str doc), ("n_items", n)]

/-- Helper to construct a `pl.c_item` fact with alphabetical operands. -/
def plItem (id iid : String) (status : Status) (tag : Value := .str "t") : Fact :=
  plFact id "pl.c_item" status [("iid", .str iid), ("ok", .str "good"), ("opt_tag", tag)]

/-- A kind-wide gap withholding `kind`. -/
def plKindGap (id kind : String) : Fact :=
  plFact id "pl.c_gap" .known
    [("extent", .str "kind"), ("gid", .str id), ("target", .null), ("withheld_kind", .str kind)]

/-- A fact-extent gap naming fact `targetId` of `kind`. -/
def plFactGap (id kind targetId : String) : Fact :=
  plFact id "pl.c_gap" .known
    [("extent", .str "fact"), ("gid", .str id), ("target", .str targetId), ("withheld_kind", .str kind)]

/-- `CountsOnce`: two asker facts sharing identity fail `CountsOk`. -/
theorem plant_cnt_once_asker_twice :
    ¬ CountsOk plDocDecls [plGap] [plWordCountListed]
        [plAsk "a1" "d1" .known (.int 1), plAsk "a2" "d1" .known (.int 1), plItem "i1" "k1" .known] := by decide

/-- `CountsOnce`: two counted facts sharing identity fail `CountsOk`. -/
theorem plant_cnt_once_in_twice :
    ¬ CountsOk plDocDecls [plGap] [plWordCountListed]
        [plAsk "a1" "d1" .known (.int 1), plItem "i1" "k1" .known, plItem "i2" "k1" .known] := by decide

/-- `CountsOnce` edge: two facts of a counted kind with no identity operand fail `CountsOk`. -/
theorem plant_cnt_once_no_identity :
    ¬ CountsOk plDocDecls [plGap] [⟨"pl.c_ask", "n_items", "pl.c_noid", false⟩]
        [plAsk "a1" "d1" .known (.int 1),
         plFact "n1" "pl.c_noid" .known [("ok", .str "good")],
         plFact "n2" "pl.c_noid" .known [("ok", .str "bad")]] := by decide

/-- `CountBelowZero`: a known asker with negative count `-1` fails `CountsOk`. -/
theorem plant_cnt_below_zero_known :
    ¬ CountsOk plDocDecls [plGap] [plWordCountListed] [plAsk "a1" "d1" .known (.int (-1))] := by decide

/-- `CountBelowZero`: an UNCERTAIN asker with negative count `-1` also fails `CountsOk` (lookup.rs:1034-1047). -/
theorem plant_cnt_below_zero_uncertain :
    ¬ CountsOk plDocDecls [plGap] [plWordCountListed] [plAsk "a1" "d1" .uncertain (.int (-1))] := by decide

/-- Non-known asker with non-negative count above bound (even with uncertain item and gap) is admitted
(lookup.rs:1361-1363). -/
theorem plant_cnt_uncertain_asker_admitted :
    CountsOk plDocDecls [plGap] [plWordCountSource]
      [plAsk "a1" "d1" .uncertain (.int 5), plItem "i1" "k1" .uncertain, plKindGap "g1" "pl.c_item"] := by decide

/-- Known asker with null count (even with uncertain item and gap) is admitted (lookup.rs:1367). -/
theorem plant_cnt_null_admitted :
    CountsOk plDocDecls [plGap] [plWordCountSource]
      [plAsk "a1" "d1" .known .null, plItem "i1" "k1" .uncertain, plKindGap "g1" "pl.c_item"] := by decide

/-- Known asker with absent count operand is admitted (lookup.rs:1366-1367). -/
theorem plant_cnt_absent_admitted :
    CountsOk plDocDecls [plGap] [plWordCountSource]
      [plFact "a1" "pl.c_ask" .known [("doc", .str "d1")], plItem "i1" "k1" .uncertain] := by decide

/-- `CountOverNotKnown`: known asker with count `0` and an uncertain counted item fails `CountsOk` at
`inListed = false`. -/
theorem plant_cnt_not_known_source :
    ¬ CountsOk plDocDecls [plGap] [plWordCountSource]
        [plAsk "a1" "d1" .known (.int 0), plItem "i1" "k1" .uncertain] := by decide

/-- `CountOverNotKnown` precedes `if !withheld` (lookup.rs:1375-1383): even with `inListed = true` AND a kind-wide
gap withholding `pl.c_item`, an uncertain counted item still fails `CountsOk`. -/
theorem plant_cnt_not_known_listed_gap :
    ¬ CountsOk plDocDecls [plGap] [plWordCountListed]
        [plAsk "a1" "d1" .known (.int 0), plItem "i1" "k1" .uncertain, plKindGap "g1" "pl.c_item"] := by decide

/-- `CountOverGap`: at `inListed = false`, a kind-wide gap on `pl.c_item` fails `CountsOk` even at count `0`. -/
theorem plant_cnt_gap_source_refused :
    ¬ CountsOk plDocDecls [plGap] [plWordCountSource]
        [plAsk "a1" "d1" .known (.int 0), plKindGap "g1" "pl.c_item"] := by decide

/-- `listed_withheld` (lookup.rs:1205-1207, 1383): at `inListed = true`, a kind-wide gap on `pl.c_item` skips
`CountOverGap` and `CountAboveBound`, admitting count `5` even with zero `pl.c_item` facts. -/
theorem plant_cnt_gap_listed_admitted :
    CountsOk plDocDecls [plGap] [plWordCountListed]
      [plAsk "a1" "d1" .known (.int 5), plKindGap "g1" "pl.c_item"] := by decide

/-- A kind-wide gap on an unrelated kind does not withhold `pl.c_item`. -/
theorem plant_cnt_gap_unrelated_admitted :
    CountsOk plDocDecls [plGap] [plWordCountSource]
      [plAsk "a1" "d1" .known (.int 1), plItem "i1" "k1" .known, plKindGap "g1" "pl.c_other"] := by decide

/-- A fact-extent gap naming a safe known fact (carrying null on `opt_tag`) is NOT kind-wide (`Cover.kindWide = false`)
and therefore does not trigger `CountOverGap` at `inListed = false`. -/
theorem plant_cnt_fact_extent_gap_admitted :
    CountsOk plDocDecls [plGap] [plWordCountSource]
      [plAsk "a1" "d1" .known (.int 1), plItem "i1" "k1" .known .null, plFactGap "g1" "pl.c_item" "i1"] := by decide

/-- `CountAboveBound`: count `2` with one known item and no gap fails `CountsOk` at `inListed = false`. -/
theorem plant_cnt_above_source_refused :
    ¬ CountsOk plDocDecls [plGap] [plWordCountSource]
        [plAsk "a1" "d1" .known (.int 2), plItem "i1" "k1" .known] := by decide

/-- `CountAboveBound`: count `2` with one known item and no gap fails `CountsOk` at `inListed = true`. -/
theorem plant_cnt_above_listed_refused :
    ¬ CountsOk plDocDecls [plGap] [plWordCountListed]
        [plAsk "a1" "d1" .known (.int 2), plItem "i1" "k1" .known] := by decide

/-- Count equal to the number of known items (`1 ≤ 1`) is admitted. -/
theorem plant_cnt_exact_admitted :
    CountsOk plDocDecls [plGap] [plWordCountListed]
      [plAsk "a1" "d1" .known (.int 1), plItem "i1" "k1" .known] := by decide

/-- Count strictly below the number of known items (`0 ≤ 1`) is admitted. -/
theorem plant_cnt_below_bound_admitted :
    CountsOk plDocDecls [plGap] [plWordCountListed]
      [plAsk "a1" "d1" .known (.int 0), plItem "i1" "k1" .known] := by decide

/-- Helper evaluating the planted count rule's model word over `modelRunAtE`. -/
def plCountRunWord (doc : List Fact) : String :=
  wordOfRun "pla.c_obligation" "PL-CNT" (modelRunAtE [plCountRule] [] [] [] [plGap] 64 doc) ["holds", "fails"]

/-- Helper evaluating `checkRunFilledK` against `modelRunAtE` at `withheldOf`. -/
def plCountCheckK (counts : List WordCount) (doc : List Fact) : Bool :=
  checkRunFilledK [plCountRule] [] [] [] counts plDocDecls [plGap] 64 (withheldOf [plGap] doc) doc
    (modelRunAtE [plCountRule] [] [] [] [plGap] 64 doc)

/-- Helper evaluating `checkRunFilledE` against `modelRunAtE` at `withheldOf`. -/
def plCountCheckE (doc : List Fact) : Bool :=
  checkRunFilledE [plCountRule] [] [] [] plDocDecls [plGap] 64 (withheldOf [plGap] doc) doc
    (modelRunAtE [plCountRule] [] [] [] [plGap] 64 doc)

/-- Planted valid document with `n_items = 1` and one known item. -/
def plCntDocHolds : List Fact := [plAsk "a1" "d1" .known (.int 1), plItem "i1" "k1" .known]

/-- Planted valid document with `n_items = 0` and zero items. -/
def plCntDocFails : List Fact := [plAsk "a1" "d1" .known (.int 0)]

/-- Planted valid document with `n_items = 1` and zero items (over-bound). -/
def plCntDocOver : List Fact := [plAsk "a1" "d1" .known (.int 1)]

/-- Planted valid document with `n_items = 1`, zero items, and a kind-wide gap on `pl.c_item`. -/
def plCntDocListedGap : List Fact := [plAsk "a1" "d1" .known (.int 1), plKindGap "g1" "pl.c_item"]

/-- Planted valid document with `n_items = 1`, one known item, and a kind-wide gap on `pl.c_item`. -/
def plCntDocSourceGap : List Fact :=
  [plAsk "a1" "d1" .known (.int 1), plItem "i1" "k1" .known, plKindGap "g1" "pl.c_item"]

/-- END-TO-END `checkRunFilledK` AND `factsWordK`, `holds`: `plCntDocHolds` passes `WrittenReadable`, `WrittenValid`,
`DocumentCondition`, and `checkRunFilledK`, decides `"holds"`, and gives `some "holds"` from `factsWordK` for any facts
bytes that read to it (`decide_cbv` reduces `.cmp`'s `Predicate.bound?` without extra axioms). -/
theorem plant_cnt_word_holds :
    WrittenReadable plCntDocHolds ∧ WrittenValid plDocDecls plCntDocHolds ∧
      DocumentCondition [plCountRule] [] plCntDocHolds ∧
      plCountCheckK [plWordCountListed] plCntDocHolds = true ∧ plCountRunWord plCntDocHolds = "holds" ∧
      ∀ factsBytes : ByteArray, writtenOfFacts? [plCountRule] [] plDocDecls factsBytes = some plCntDocHolds →
        factsWordK [plCountRule] [] [] [] [plWordCountListed] plDocDecls [plGap] 64 "pla.c_obligation" "PL-CNT"
          factsBytes ["holds", "fails"] = some "holds" := by
  refine ⟨by decide, by decide, by decide, by decide_cbv, by decide_cbv, ?_⟩
  intro factsBytes h
  unfold factsWordK
  rw [h]
  decide_cbv

/-- END-TO-END `checkRunFilledK` AND `factsWordK`, `fails`: `plCntDocFails` passes `checkRunFilledK`, decides `"fails"`,
and gives `some "fails"` from `factsWordK`. -/
theorem plant_cnt_word_fails :
    WrittenReadable plCntDocFails ∧ WrittenValid plDocDecls plCntDocFails ∧
      DocumentCondition [plCountRule] [] plCntDocFails ∧
      plCountCheckK [plWordCountListed] plCntDocFails = true ∧ plCountRunWord plCntDocFails = "fails" ∧
      ∀ factsBytes : ByteArray, writtenOfFacts? [plCountRule] [] plDocDecls factsBytes = some plCntDocFails →
        factsWordK [plCountRule] [] [] [] [plWordCountListed] plDocDecls [plGap] 64 "pla.c_obligation" "PL-CNT"
          factsBytes ["holds", "fails"] = some "fails" := by
  refine ⟨by decide, by decide, by decide, by decide_cbv, by decide_cbv, ?_⟩
  intro factsBytes h
  unfold factsWordK
  rw [h]
  decide_cbv

/-- END-TO-END `checkRunFilledK` AND `factsWordK`, over-bound refused: `plCntDocOver` (`n_items = 1 > 0`) passes
`WrittenReadable`, `WrittenValid`, `DocumentCondition`, `checkRunFilledE`, and `factsWordE` (`some "holds"`), while
`checkRunFilledK` returns `false` and `factsWordK` returns `none` because `CountsOk` refuses it. -/
theorem plant_cnt_word_over_bound_none :
    WrittenReadable plCntDocOver ∧ WrittenValid plDocDecls plCntDocOver ∧
      DocumentCondition [plCountRule] [] plCntDocOver ∧
      plCountCheckE plCntDocOver = true ∧ plCountCheckK [plWordCountListed] plCntDocOver = false ∧
      ∀ factsBytes : ByteArray, writtenOfFacts? [plCountRule] [] plDocDecls factsBytes = some plCntDocOver →
        factsWordE [plCountRule] [] [] [] plDocDecls [plGap] 64 "pla.c_obligation" "PL-CNT"
            factsBytes ["holds", "fails"] = some "holds" ∧
          factsWordK [plCountRule] [] [] [] [plWordCountListed] plDocDecls [plGap] 64 "pla.c_obligation" "PL-CNT"
            factsBytes ["holds", "fails"] = none := by
  refine ⟨by decide, by decide, by decide, by decide_cbv, by decide_cbv, ?_⟩
  intro factsBytes h
  unfold factsWordE factsWordK
  rw [h]
  decide_cbv

/-- END-TO-END `checkRunFilledK` AND `factsWordK`, `inListed = true` under kind-wide gap: `CountsOk` admits
`plCntDocListedGap` (`n_items = 1` with zero items under a gap on `pl.c_item`), and `plCountRule` tests the maker's own
written `n_items = 1` to answer `some "holds"`. -/
theorem plant_cnt_word_listed_gap_holds :
    WrittenReadable plCntDocListedGap ∧ WrittenValid plDocDecls plCntDocListedGap ∧
      DocumentCondition [plCountRule] [] plCntDocListedGap ∧
      plCountCheckK [plWordCountListed] plCntDocListedGap = true ∧ plCountRunWord plCntDocListedGap = "holds" ∧
      ∀ factsBytes : ByteArray, writtenOfFacts? [plCountRule] [] plDocDecls factsBytes = some plCntDocListedGap →
        factsWordK [plCountRule] [] [] [] [plWordCountListed] plDocDecls [plGap] 64 "pla.c_obligation" "PL-CNT"
          factsBytes ["holds", "fails"] = some "holds" := by
  refine ⟨by decide, by decide, by decide, by decide_cbv, by decide_cbv, ?_⟩
  intro factsBytes h
  unfold factsWordK
  rw [h]
  decide_cbv

/-- END-TO-END `checkRunFilledK` AND `factsWordK`, `inListed = false` under kind-wide gap: `plCntDocSourceGap` passes
`checkRunFilledE` and `factsWordE` (`some "holds"`), while `checkRunFilledK` returns `false` and `factsWordK` returns
`none` by `CountOverGap`. -/
theorem plant_cnt_word_source_gap_none :
    WrittenReadable plCntDocSourceGap ∧ WrittenValid plDocDecls plCntDocSourceGap ∧
      DocumentCondition [plCountRule] [] plCntDocSourceGap ∧
      plCountCheckE plCntDocSourceGap = true ∧ plCountCheckK [plWordCountSource] plCntDocSourceGap = false ∧
      ∀ factsBytes : ByteArray, writtenOfFacts? [plCountRule] [] plDocDecls factsBytes = some plCntDocSourceGap →
        factsWordE [plCountRule] [] [] [] plDocDecls [plGap] 64 "pla.c_obligation" "PL-CNT"
            factsBytes ["holds", "fails"] = some "holds" ∧
          factsWordK [plCountRule] [] [] [] [plWordCountSource] plDocDecls [plGap] 64 "pla.c_obligation" "PL-CNT"
            factsBytes ["holds", "fails"] = none := by
  refine ⟨by decide, by decide, by decide, by decide_cbv, by decide_cbv, ?_⟩
  intro factsBytes h
  unfold factsWordE factsWordK
  rw [h]
  decide_cbv

/-! ## Planted-document chained copy-keyed membership theorems -/

/-- Planted Form-1 copy: `pl.ch_ask` copies `pin_val` from `pl.ch_src.val` keyed on literal `"m2"`. -/
def plChainCopy1 : WordCopy := ⟨"pl.ch_ask", "pin_val", "pl.ch_src", .literal "m2", "doc", "val"⟩

/-- Planted Form-2 copy: `pl.ch_ask` copies `pin_val` from `pl.ch_src.val` keyed on asker operand `ref`. -/
def plChainCopy2 : WordCopy := ⟨"pl.ch_ask", "pin_val", "pl.ch_src", .operand "ref", "doc", "val"⟩

/-- Planted chained membership: `pl.ch_ask` looks up the earlier copy `pin_val` in `pl.ch_set.val`. -/
def plChainMember : Member :=
  ⟨"pl.ch_ask", ["aid"], "pin_mem", "pl.ch_set", [(.operand "pin_val", "val")], "pinned", "unpinned", .unsaid⟩

/-- Planted rule over `pl.ch_ask` testing the chained membership `pin_mem`: `pinned` -> `holds`,
`unpinned` -> `fails`. -/
def plChainRule : EachRule where
  row := mkPlRow "pl-ch-0" 0 "pl.ch_ask" "pla.ch_obligation"
  reads := ["pl.ch_ask"]
  relation := "pl.ch_ask"
  order := .source
  keys := [⟨⟨"aid"⟩, .string⟩]
  table :=
    ⟨[⟨1, [⟨.literal, ⟨"pin_mem"⟩, "pinned", [], none⟩], .selection, some "holds"⟩,
      ⟨2, [⟨.literal, ⟨"pin_mem"⟩, "unpinned", [], none⟩], .selection, some "fails"⟩]⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "PL-CH"⟩]⟩
  expects := []
  cap := 64

/-- Helper evaluating the chained rule over `modelRunAtE` with one earlier copy and `plChainMember`. -/
def plChainWord (copy : WordCopy) (doc : List Fact) : String :=
  wordOfRun "pla.ch_obligation" "PL-CH"
    (modelRunAtE [plChainRule] [plChainMember] [copy] [] [plGap] 64 doc) ["holds", "fails"]

/-- CHAINED FORM 1, `holds`: copy reads `"18"`, chained membership finds `"18"` in `pl.ch_set` -> `"holds"`. -/
theorem plant_chain_form1_holds :
    plChainWord plChainCopy1
      [plFact "a1" "pl.ch_ask" .known [("aid", .str "1")],
       plFact "s1" "pl.ch_src" .known [("doc", .str "m2"), ("val", .str "18")],
       plFact "p1" "pl.ch_set" .known [("val", .str "18")]] = "holds" := by decide

/-- CHAINED FORM 1, `fails`: copy reads `"17"`, chained membership finds no `"17"` in `pl.ch_set` -> `"fails"`. -/
theorem plant_chain_form1_fails :
    plChainWord plChainCopy1
      [plFact "a1" "pl.ch_ask" .known [("aid", .str "1")],
       plFact "s1" "pl.ch_src" .known [("doc", .str "m2"), ("val", .str "17")],
       plFact "p1" "pl.ch_set" .known [("val", .str "18")]] = "fails" := by decide

/-- CHAINED FORM 1, null copy (miss): no `pl.ch_src` fact -> copy reads `.null` -> chained membership reads `.null`
-> `"neither"`. -/
theorem plant_chain_form1_copy_null_miss :
    plChainWord plChainCopy1
      [plFact "a1" "pl.ch_ask" .known [("aid", .str "1")],
       plFact "p1" "pl.ch_set" .known [("val", .str "18")]] = "neither" := by decide

/-- CHAINED FORM 1, gap on copy's `inKind`: gap withholds `pl.ch_src` -> copy reads `.null` -> chained membership
reads `.null` -> `"neither"`. -/
theorem plant_chain_form1_copy_gap :
    plChainWord plChainCopy1
      [plFact "a1" "pl.ch_ask" .known [("aid", .str "1")],
       plFact "s1" "pl.ch_src" .known [("doc", .str "m2"), ("val", .str "18")],
       plFact "p1" "pl.ch_set" .known [("val", .str "18")],
       plKindGap "g1" "pl.ch_src"] = "neither" := by decide

/-- CHAINED FORM 1, withheld text propagated through copy: copy takes U+00A0 + `<withheld: path>`, chained membership
sees `leftNull = true` -> `.null` -> `"neither"`, even against a target carrying the same text. -/
theorem plant_chain_form1_copy_withheld_text :
    plChainWord plChainCopy1
      [plFact "a1" "pl.ch_ask" .known [("aid", .str "1")],
       plFact "s1" "pl.ch_src" .known [("doc", .str "m2"), ("val", .str "\u00a0<withheld: path>")],
       plFact "p1" "pl.ch_set" .known [("val", .str "\u00a0<withheld: path>")]] = "neither" := by decide

/-- CHAINED FORM 1, plain twin (U+200B outside `withheldTrimSet`): copy takes U+200B + `<withheld: path>`, chained
membership agrees with target -> `"holds"`. -/
theorem plant_chain_form1_copy_zwsp_plain :
    plChainWord plChainCopy1
      [plFact "a1" "pl.ch_ask" .known [("aid", .str "1")],
       plFact "s1" "pl.ch_src" .known [("doc", .str "m2"), ("val", .str "\u200b<withheld: path>")],
       plFact "p1" "pl.ch_set" .known [("val", .str "\u200b<withheld: path>")]] = "holds" := by decide

/-- CHAINED FORM 2, `holds`: asker operand `ref = "r1"` copies `"md5"`, chained membership finds `"md5"` in
`pl.ch_set` -> `"holds"`. -/
theorem plant_chain_form2_holds :
    plChainWord plChainCopy2
      [plFact "a1" "pl.ch_ask" .known [("aid", .str "1"), ("ref", .str "r1")],
       plFact "s1" "pl.ch_src" .known [("doc", .str "r1"), ("val", .str "md5")],
       plFact "s2" "pl.ch_src" .known [("doc", .str "r2"), ("val", .str "scram")],
       plFact "p1" "pl.ch_set" .known [("val", .str "md5")]] = "holds" := by decide

/-- CHAINED FORM 2, `fails`: asker operand `ref = "r2"` copies `"scram"`, chained membership finds no `"scram"` in
`pl.ch_set` -> `"fails"`. -/
theorem plant_chain_form2_fails :
    plChainWord plChainCopy2
      [plFact "a1" "pl.ch_ask" .known [("aid", .str "1"), ("ref", .str "r2")],
       plFact "s1" "pl.ch_src" .known [("doc", .str "r1"), ("val", .str "md5")],
       plFact "s2" "pl.ch_src" .known [("doc", .str "r2"), ("val", .str "scram")],
       plFact "p1" "pl.ch_set" .known [("val", .str "md5")]] = "fails" := by decide

/-- CHAINED FORM 2, null `ref`: asker operand `ref = null` -> Form-2 copy reads `.null` -> chained membership reads
`.null` -> `"neither"`. -/
theorem plant_chain_form2_null_ref :
    plChainWord plChainCopy2
      [plFact "a1" "pl.ch_ask" .known [("aid", .str "1"), ("ref", .null)],
       plFact "s1" "pl.ch_src" .known [("doc", .str "r1"), ("val", .str "md5")],
       plFact "p1" "pl.ch_set" .known [("val", .str "md5")]] = "neither" := by decide

end Assure.RuleSetCountPlants
