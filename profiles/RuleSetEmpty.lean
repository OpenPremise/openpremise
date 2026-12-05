import profiles.FactsWordCopies
import grammar.OpsFoldPart

/-! WHOLE-AND-EMPTY RELATIONS IN THE MODEL'S RUN: a kind's `empty` declaration (`EmptyForm`, `EmptyDecl`), the read's
test of whether an empty relation is whole (`wholeEmpty`) or withheld by its named fact (`listWithheld`), the run's
composition over the widened operator `decideEachE` (`ProgressE`, `EachRule.answersE`, `stepE`, `composeE`), and the
widened run, check and word (`modelRunE`, `checkRunFilledE`, `modelRunAtE`, `factsWordE`).

WHAT THE COMMENTS ARE. A comment of this file that describes the Rust is a description held by the paths, lines and
sums it names and is no proof, and no theorem of this file is about that code unless its statement says so. A citation
is a path, a colon and lines; a file named without its folder is under kernel/src/eval. The lines are those of the
files whose bytes have these sums:
  kernel/src/eval/lookup.rs  sha256 1aa822ed1b0b42dcdc659688d3651f6ae9ebd0c7fa58a245c3dc8a24a8cda480
  kernel/src/eval/run.rs     sha256 906614b281df5e651ce89008432546a92c9fdad1fadbbba053faaaaad0b395c2
  kernel/src/eval/each.rs    sha256 e2690e89749c1afe90de6cbdc0564e9abc174bc5c5c952e6c3f3ca7c01a9f41b
  kernel/src/eval/words.rs   sha256 edd60f94f71b30738af057207c43574f336dd1d45342b18641eecd7e1e71dd05

WHAT IS MODELLED. In the evaluator's run (run.rs:701-764), after gap and withheld-list coverage (`covering`,
`withheld_through`, run.rs:436-450), a row of the fourteenth operator whose relation holds no fact asks two functions
of the written document (`&document`, before lookup fills):
- `whole_empty` (lookup.rs:1213-1229): true where the kind declares `empty` as `always`, as `gaps` with no kind-wide
  gap withholding the kind (`withholding`, lookup.rs:1188-1201), or as a named fact (`Empty::At`) with at least one
  fact of that named kind in the document and every fact of it known with the named operand holding the named text
  value. Where true, the row's `rule_id` is added to `empty_rows` (run.rs:732-738), and later rows expecting it pass
  `empty_rows` to `decide_each_over` (each.rs:348-358), which transcribes grammar/OpsFoldPart.lean's `decideEachE` at
  the tree-wide no-case word `"no_case"` (words.rs:65, `NO_CASE`; each.rs:24, 283).
- `withheld` (lookup.rs:1260-1293): non-empty exactly where the kind declares `Empty::At` and `whole_empty` is false.
  Where non-empty, the row is withheld (not run) and its emit kind is added to `covered` (run.rs:741-763), so every
  later row reading that emit kind is also covered and not run (`withheld_through`, run.rs:436-450, 703-725).

AT NO EMPTY DECLARATIONS (`empties = []`), `wholeEmpty` and `listWithheld` are false (`wholeEmpty_nil`,
`listWithheld_nil`), `composeE` is `compose` (`composeE_nil`, via `decideEachE_nil`), `modelRunE` is `modelRunC`
(`modelRunE_nil`), `checkRunFilledE` is `checkRunFilledC` (`checkRunFilledE_nil`), `modelRunAtE` is `modelRunAtC`
(`modelRunAtE_nil`), and `factsWordE` is `factsWordC` (`factsWordE_nil`). So every standing entry with no empty
declaration runs unchanged and keeps every standing theorem.

WHAT `EmptyDecl.DeclaredIn` DOES NOT HOLD TO THE KERNEL's `check_empty` (lookup.rs:467-537), because `KindDecl`
(grammar/Ops.lean) does not carry a kind's `writer`, gap-kind flag, `listing`, `omit`, `work` table, or `Empty::At.none`
work_kind id, and the consequences of each omission:
1. the listing fit of each `EmptyForm` (`gaps` on `Listing::Source`, `always` on `Declared { omit_may: false }`,
   `at` on `Document` or `Declared { omit_may: true }`, lookup.rs:490-497). Consequence: beside hand-typed `empties`,
   an entry can assign `.always` or `.gaps` to a kind whose real `KINDS.maker.json` listing is `Document` or
   `Declared { omit_may: true }` (or whose real declaration is `Empty::At`), which `check_empty` refuses or the
   evaluator withholds at run time while the model calls the empty relation whole and can answer `holds`
   (uncertain -> holds);
2. `EmptyWorkNotWorkKind` over every operand's `o.work` across all kinds (lookup.rs:470-478, whether or not any `empty`
   names the operand). Consequence: `check_empty` refuses the vocabulary list while the model still runs and can decide
   a word;
3. `writer` and gap-kind flags: `d.kind ≠ r.row.emit`, `byKind ≠ r.row.emit`, and `g.kind ≠ byKind` check only against
   the handed `rules` and hand-typed `gaps`, so `DeclaredIn` does not hold `EmptyOnEmitted` (lookup.rs:487-489) or
   `EmptyKindNotListedMaker` (lookup.rs:506-508) for an evaluator-written kind that no row of `rules` emits, or for a
   gap kind omitted from hand-typed `gaps`. Consequence: `check_empty` refuses the vocabulary list while the model
   still runs and can decide a word;
4. that the named kind of `.at` declares a non-source listing (lookup.rs:506-508; `EmptyKindOpenIdentity` on its
   identity operands IS held via `OperandDecl.enum`, lookup.rs:509-511). Consequence: `check_empty` refuses the
   vocabulary list while the model still runs and can decide a word;
5. that every word of the named operand's closed list other than the named word maps to a `work_kinds` id in `o.work`,
   and that `Empty::At.none` is a `work_kinds` id (lookup.rs:522-533; `o.copy_of.isNone` and `word ∈ o.enum` ARE held
   via `emptyAtOperandOk`, lookup.rs:512-518). Consequence: `check_empty` refuses the vocabulary list while the model
   still runs and can decide a word.

NOT ESTABLISHED HERE: that an evaluator's run is `modelRunE` or `modelRunAtE`; that the entries' hand-carried
`EmptyDecl` lists equal the `empty` members of the groups' `KINDS.maker.json` files (as `tools/profile_rules_lean.py`
prints `emptyKinds` alone); that the kernel's `check_empty` admits a term's kinds files; and everything
profiles/RuleSetCopy.lean and profiles/FactsWordCopies.lean name as not established. -/

namespace Assure.RuleSet

open Assure.Vocab Assure.Ops

/-! ## Empty declarations -/

/-- THE NO-CASE WORD: the one word of the fifth case of `decideEachE` across every profile
(kernel/src/eval/words.rs:65, `NO_CASE`; kernel/src/eval/each.rs:24, 283). -/
def noCaseWord : String := "no_case"

/-- THE THREE FORMS OF A KIND's `empty` DECLARATION (kernel/src/eval/lookup.rs:418-424, `Empty`): whole when no
kind-wide gap withholds the kind (`gaps`), always whole (`always`), or whole when at least one fact of `byKind` stands
in the written document and every fact of `byKind` is known with `operand` holding the text `word` (`at`). -/
inductive EmptyForm where
  | gaps
  | always
  | at (byKind operand word : String)
  deriving DecidableEq, Repr

/-- One kind's `empty` declaration: the kind's id and its empty form. -/
structure EmptyDecl where
  kind : String
  form : EmptyForm
  deriving DecidableEq, Repr

/-- Whether `byKind` is declared in `decls`, every identity operand of `byKind` has a closed word list
(kernel/src/eval/lookup.rs:509-511, `EmptyKindOpenIdentity`), and its first operand named `operand` is a non-note
string operand with no `copy_of` whose closed word list contains `word` (kernel/src/eval/lookup.rs:512-518,
`EmptyOperandUndeclared` and `EmptyWordOutside`). -/
def emptyAtOperandOk (decls : List KindDecl) (byKind operand word : String) : Bool :=
  match decls.find? (fun k => k.kind == byKind) with
  | some nk =>
    nk.operands.all (fun o => o.sort != .identity || o.enum.isSome) &&
      match nk.operands.find? (fun o => o.name == operand) with
      | some o =>
        o.type == .string && o.sort != .note && o.copy_of.isNone &&
          match o.enum with
          | some ws => ws.contains word
          | none => false
      | none => false
  | none => false

/-- AN EMPTY DECLARATION IS DECLARED AGAINST THE KINDS, GAPS AND RUN: `d.kind` is declared in `decls` and no row of
`rules` emits it; and where its form is `.at byKind operand word`, `byKind` is not `d.kind` (lookup.rs:503-505), no
row of `rules` emits `byKind` and no gap kind in `gaps` is `byKind`, and `byKind` passes `emptyAtOperandOk`
(lookup.rs:499-518). Because `KindDecl` carries no `writer` or gap-kind flag, these checks against `rules` and
hand-typed `gaps` do not hold `EmptyOnEmitted` (lookup.rs:487-489) or `EmptyKindNotListedMaker` (lookup.rs:506-508)
for an evaluator-written kind that no row of `rules` emits or a gap kind omitted from `gaps`. -/
def EmptyDecl.DeclaredIn (decls : List KindDecl) (gaps : List GapKind) (rules : List EachRule) (d : EmptyDecl) :
    Prop :=
  (decls.find? (fun k => k.kind == d.kind)).isSome = true ∧
    (∀ r ∈ rules, d.kind ≠ r.row.emit) ∧
    match d.form with
    | .gaps => True
    | .always => True
    | .at byKind operand word =>
      byKind ≠ d.kind ∧ (∀ r ∈ rules, byKind ≠ r.row.emit) ∧ (∀ g ∈ gaps, g.kind ≠ byKind) ∧
        emptyAtOperandOk decls byKind operand word = true

/-- Whether an empty declaration is declared against the kinds, gaps and run is decided from them. -/
instance instDecidableEmptyDeclDeclaredIn (decls : List KindDecl) (gaps : List GapKind) (rules : List EachRule)
    (d : EmptyDecl) : Decidable (d.DeclaredIn decls gaps rules) := by
  unfold EmptyDecl.DeclaredIn
  cases d.form with
  | gaps =>
    exact inferInstanceAs (Decidable ((decls.find? (fun k => k.kind == d.kind)).isSome = true ∧
      (∀ r ∈ rules, d.kind ≠ r.row.emit) ∧ True))
  | always =>
    exact inferInstanceAs (Decidable ((decls.find? (fun k => k.kind == d.kind)).isSome = true ∧
      (∀ r ∈ rules, d.kind ≠ r.row.emit) ∧ True))
  | «at» byKind operand word =>
    exact inferInstanceAs (Decidable ((decls.find? (fun k => k.kind == d.kind)).isSome = true ∧
      (∀ r ∈ rules, d.kind ≠ r.row.emit) ∧
      (byKind ≠ d.kind ∧ (∀ r ∈ rules, byKind ≠ r.row.emit) ∧ (∀ g ∈ gaps, g.kind ≠ byKind) ∧
        emptyAtOperandOk decls byKind operand word = true)))

/-! ## Whole-when-empty and list-withheld tests -/

/-- Whether a named-fact empty condition holds over the written document: at least one fact of `byKind` stands in
`written`, and every fact of `byKind` in `written` is known and holds the text value `word` on `operand`
(kernel/src/eval/lookup.rs:1223-1227, reading `value?` against `.str word`, as Rust reads `value_of` against
`FactValue::Str`). -/
def atWhole (byKind operand word : String) (written : List Fact) : Bool :=
  let of := written.filter (fun f => f.kind == byKind)
  !of.isEmpty && of.all (fun f => f.status == .known && f.value? operand == some (.str word))

/-- CHARACTERISATION OF `atWhole`: `atWhole` is true if and only if some fact of `byKind` stands in `written` and
every fact of `byKind` in `written` is known with `value? operand = some (.str word)`. -/
theorem atWhole_true_iff (byKind operand word : String) (written : List Fact) :
    atWhole byKind operand word written = true ↔
      (∃ f ∈ written, f.kind = byKind) ∧
        ∀ f ∈ written, f.kind = byKind → f.status = .known ∧ f.value? operand = some (.str word) := by
  unfold atWhole
  cases hof : written.filter (fun f => f.kind == byKind) with
  | nil =>
    simp only [List.isEmpty_nil, Bool.not_true, Bool.false_and, Bool.false_eq_true, false_iff]
    intro ⟨⟨f, hf, hfk⟩, _⟩
    have hmem : f ∈ written.filter (fun x => x.kind == byKind) := List.mem_filter.mpr ⟨hf, by simp [hfk]⟩
    rw [hof] at hmem
    exact List.not_mem_nil hmem
  | cons f0 rest =>
    simp only [List.isEmpty_cons, Bool.not_false, Bool.true_and, List.all_eq_true, Bool.and_eq_true, beq_iff_eq]
    constructor
    · intro hall
      have hf0 : f0 ∈ written.filter (fun x => x.kind == byKind) := by
        rw [hof]
        exact List.Mem.head _
      obtain ⟨hf0w, hf0k⟩ := List.mem_filter.mp hf0
      refine ⟨⟨f0, hf0w, by simpa using hf0k⟩, fun f hf hfk => ?_⟩
      have hfm : f ∈ f0 :: rest := by
        rw [← hof]
        exact List.mem_filter.mpr ⟨hf, by simp [hfk]⟩
      exact hall f hfm
    · intro ⟨_, hall⟩ f hfm
      have hf : f ∈ written.filter (fun x => x.kind == byKind) := by
        rw [hof]
        exact hfm
      obtain ⟨hfw, hfk⟩ := List.mem_filter.mp hf
      exact hall f hfw (by simpa using hfk)

/-- WHETHER AN EMPTY RELATION OF `kind` IS WHOLE OVER THE WRITTEN DOCUMENT (kernel/src/eval/lookup.rs:1213-1229,
`whole_empty`): false where `kind` holds no empty declaration; for `.gaps`, true where no kind-wide gap withholds
`kind` (`withholding`); for `.always`, true; for `.at`, `atWhole`. -/
def wholeEmpty (gaps : List GapKind) (empties : List EmptyDecl) (kind : String) (written : List Fact) : Bool :=
  match empties.find? (fun d => d.kind == kind) with
  | none => false
  | some ⟨_, .gaps⟩ => (withholding gaps kind written).isEmpty
  | some ⟨_, .always⟩ => true
  | some ⟨_, .at byKind operand word⟩ => atWhole byKind operand word written

/-- WHETHER AN EMPTY RELATION OF `kind` IS WITHHELD BY ITS NAMED FACT (kernel/src/eval/lookup.rs:1260-1293,
`withheld(kinds, kind, facts).is_some()`, which returns a non-empty list of entries whenever `kind` declares
`Empty::At` and `whole_empty` is false, and `None` otherwise). -/
def listWithheld (empties : List EmptyDecl) (kind : String) (written : List Fact) : Bool :=
  match empties.find? (fun d => d.kind == kind) with
  | some ⟨_, .at byKind operand word⟩ => !atWhole byKind operand word written
  | _ => false

/-- With no empty declarations, no relation is read whole and empty. -/
theorem wholeEmpty_nil (gaps : List GapKind) (kind : String) (written : List Fact) :
    wholeEmpty gaps [] kind written = false := rfl

/-- With no empty declarations, no empty relation is withheld by a named fact. -/
theorem listWithheld_nil (kind : String) (written : List Fact) :
    listWithheld [] kind written = false := rfl

/-- DISJOINTNESS: on any written document, an empty relation of `kind` is never both whole (`wholeEmpty`) and withheld
by its named fact (`listWithheld`). -/
theorem wholeEmpty_and_listWithheld_disjoint (gaps : List GapKind) (empties : List EmptyDecl) (kind : String)
    (written : List Fact) :
    ¬ (wholeEmpty gaps empties kind written = true ∧ listWithheld empties kind written = true) := by
  unfold wholeEmpty listWithheld
  cases empties.find? (fun d => d.kind == kind) with
  | none => simp
  | some d =>
    cases d with
    | mk _ form =>
      cases form with
      | gaps => simp
      | always => simp
      | «at» byKind operand word =>
        cases atWhole byKind operand word written <;> simp

/-- CHARACTERISATION OF `listWithheld`: an empty relation is withheld if and only if its first empty declaration has
form `.at` and `wholeEmpty` is false. -/
theorem listWithheld_eq_true_iff (gaps : List GapKind) (empties : List EmptyDecl) (kind : String)
    (written : List Fact) :
    listWithheld empties kind written = true ↔
      ∃ k byKind operand word,
        empties.find? (fun d => d.kind == kind) = some ⟨k, .at byKind operand word⟩ ∧
          wholeEmpty gaps empties kind written = false := by
  unfold listWithheld wholeEmpty
  cases empties.find? (fun d => d.kind == kind) with
  | none => simp
  | some d =>
    cases d with
    | mk k form =>
      cases form with
      | gaps => simp
      | always => simp
      | «at» byKind operand word =>
        cases atWhole byKind operand word written <;> simp

/-! ## Composition with whole-and-empty relations -/

/-- The run's state with whole-and-empty rows tracked: its facts, the withheld emit kinds (from covering gaps and
withheld empty lists), and the rule ids of the rows read whole and empty, in run order
(kernel/src/eval/run.rs:688-692). -/
structure ProgressE where
  facts : List Fact
  withheld : List String
  empty : List String

/-- A row's answers over the run's facts with the empty-row list `empty`: grammar/OpsFoldPart.lean's `decideEachE` at
`noCaseWord` (kernel/src/eval/each.rs:348-358, `decide_each_over`). -/
def EachRule.answersE (r : EachRule) (empty : List String) (facts : List Fact) : List Fact :=
  (decideEachE r.row ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.table r.stamp r.expects
    noCaseWord empty r.cap).facts

/-- At no empty rows, `answersE` is `answers` (`decideEachE_nil`). -/
theorem answersE_nil (r : EachRule) (facts : List Fact) :
    r.answersE [] facts = r.answers facts := by
  unfold EachRule.answersE EachRule.answers
  rw [decideEachE_nil]

/-- ONE ROW's STEP WITH WHOLE-AND-EMPTY RELATIONS (kernel/src/eval/run.rs:701-764):
1. if the row reads any withheld kind (`r.covered p.withheld`), it writes no answer and adds its emit kind to
   `p.withheld` (run.rs:702-725);
2. else if its relation in `p.facts` is empty and `listWithheld` holds on the written document, it is withheld (writes
   no answer, adds its emit kind to `p.withheld`, leaves `p.empty` unchanged, run.rs:741-763);
3. else if its relation in `p.facts` is empty and `wholeEmpty` holds on the written document, `r.row.rule_id` joins
   `p.empty` (run.rs:732-738) and the row runs `answersE` with that list; otherwise it runs `answersE` with `p.empty`
   (run.rs:764). -/
def stepE (gaps : List GapKind) (empties : List EmptyDecl) (written : List Fact) (p : ProgressE) (r : EachRule) :
    ProgressE :=
  if r.covered p.withheld then
    ⟨p.facts, p.withheld ++ [r.row.emit], p.empty⟩
  else
    let relEmpty := (p.facts.filter (fun f => f.kind == r.relation)).isEmpty
    if relEmpty && listWithheld empties r.relation written then
      ⟨p.facts, p.withheld ++ [r.row.emit], p.empty⟩
    else
      let empty' :=
        if relEmpty && wholeEmpty gaps empties r.relation written
        then p.empty ++ [r.row.rule_id]
        else p.empty
      ⟨p.facts ++ r.answersE empty' p.facts, p.withheld, empty'⟩

/-- THE COMPOSITION WITH WHOLE-AND-EMPTY RELATIONS: the rows in order over `doc` (the document as the rows see it,
with lookup fills), asking `wholeEmpty` and `listWithheld` of the original written document `written`
(kernel/src/eval/run.rs:733, 743). -/
def composeE (gaps : List GapKind) (empties : List EmptyDecl) (written : List Fact) (rules : List EachRule)
    (withheld : List String) (doc : List Fact) : List Fact :=
  (rules.foldl (stepE gaps empties written) ⟨doc, withheld, []⟩).facts

/-- At no empty declarations, folding `stepE` agrees with folding `step` on `facts` and `withheld` and keeps `empty`
nil. -/
theorem foldl_stepE_nil (gaps : List GapKind) (written : List Fact) :
    ∀ (rules : List EachRule) (facts : List Fact) (withheld : List String),
      rules.foldl (stepE gaps [] written) ⟨facts, withheld, []⟩ =
        ⟨(rules.foldl step ⟨facts, withheld⟩).facts, (rules.foldl step ⟨facts, withheld⟩).withheld, []⟩
  | [], _, _ => rfl
  | r :: rs, facts, withheld => by
    simp only [List.foldl_cons, stepE, step]
    cases r.covered withheld with
    | true =>
      simp only [↓reduceIte]
      exact foldl_stepE_nil gaps written rs facts (withheld ++ [r.row.emit])
    | false =>
      simp only [Bool.false_eq_true, ↓reduceIte, listWithheld_nil, wholeEmpty_nil, Bool.and_false, answersE_nil]
      exact foldl_stepE_nil gaps written rs (facts ++ r.answers facts) withheld

/-- AT NO EMPTY DECLARATIONS THE COMPOSITION IS THE TREE's: with `empties = []`, `composeE` is `compose`; if this were
false, a standing entry with no empty declaration would run over another composition than before. -/
theorem composeE_nil (gaps : List GapKind) (written : List Fact) (rules : List EachRule) (withheld : List String)
    (doc : List Fact) :
    composeE gaps [] written rules withheld doc = compose rules withheld doc := by
  unfold composeE compose
  rw [foldl_stepE_nil]

/-! ## The model's run, check and word with copies and whole-and-empty relations -/

/-- THE MODEL's RUN WITH COPIES AND EMPTY RELATIONS: the written document followed by the answers `composeE` appends
to the document as `seenByModelC` gives it. -/
def modelRunE (rules : List EachRule) (gaps : List GapKind) (members : List Member) (copies : List WordCopy)
    (empties : List EmptyDecl) (cap : Nat) (withheld : List String) (written : List Fact) : List Fact :=
  written ++ (composeE gaps empties written rules withheld (seenByModelC gaps members copies cap written)).drop
    (seenByModelC gaps members copies cap written).length

/-- AT NO EMPTY DECLARATIONS THE MODEL's RUN IS `modelRunC`. -/
theorem modelRunE_nil (rules : List EachRule) (gaps : List GapKind) (members : List Member) (copies : List WordCopy)
    (cap : Nat) (withheld : List String) (written : List Fact) :
    modelRunE rules gaps members copies [] cap withheld written =
      modelRunC rules gaps members copies cap withheld written := by
  unfold modelRunE modelRunC
  rw [composeE_nil]

/-- THE CHECK WITH COPIES AND EMPTY RELATIONS: `checkRunFilledC` with `modelRunE` in place of `modelRunC`. -/
def checkRunFilledE (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (empties : List EmptyDecl) (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (withheld : List String)
    (written run : List Fact) : Bool :=
  decide (WrittenValid decls written) && decide (DocumentCondition rules members written) &&
    decide (CopiesOnce decls copies written) &&
    decide (run = modelRunE rules gaps members copies empties cap withheld written)

/-- AT NO EMPTY DECLARATIONS THE CHECK IS `checkRunFilledC`. -/
theorem checkRunFilledE_nil (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (withheld : List String) (written run : List Fact) :
    checkRunFilledE rules members copies [] decls gaps cap withheld written run =
      checkRunFilledC rules members copies decls gaps cap withheld written run := by
  unfold checkRunFilledE checkRunFilledC
  rw [modelRunE_nil]

/-- THE MODEL's OWN RUN WITH COPIES AND EMPTY RELATIONS at the handed gap kinds and cap and at `withheldOf`. -/
def modelRunAtE (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (empties : List EmptyDecl) (gaps : List GapKind) (cap : Nat) (written : List Fact) : List Fact :=
  modelRunE rules gaps members copies empties cap (withheldOf gaps written) written

/-- AT NO EMPTY DECLARATIONS THE MODEL's OWN RUN IS `modelRunAtC`. -/
theorem modelRunAtE_nil (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (gaps : List GapKind) (cap : Nat) (written : List Fact) :
    modelRunAtE rules members copies [] gaps cap written =
      modelRunAtC rules members copies gaps cap written := by
  unfold modelRunAtE modelRunAtC
  exact modelRunE_nil rules gaps members copies cap (withheldOf gaps written) written

/-- THE WIDENED WORD OF A FACTS FILE WITH COPIES AND EMPTY RELATIONS among the decided words handed in: `wordOfRun`
over `modelRunAtE`; none where the bytes give no written document or where `CopiesOnce` fails. -/
def factsWordE (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (empties : List EmptyDecl) (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (kind req : String)
    (factsBytes : ByteArray) (decided : List String) : Option String :=
  match writtenOfFacts? rules members decls factsBytes with
  | some written =>
    if CopiesOnce decls copies written
    then some (wordOfRun kind req (modelRunAtE rules members copies empties gaps cap written) decided) else none
  | none => none

/-- AT NO EMPTY DECLARATIONS THE WIDENED WORD IS `factsWordC`. -/
theorem factsWordE_nil (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (kind req : String) (factsBytes : ByteArray)
    (decided : List String) :
    factsWordE rules members copies [] decls gaps cap kind req factsBytes decided =
      factsWordC rules members copies decls gaps cap kind req factsBytes decided := by
  unfold factsWordE factsWordC
  cases writtenOfFacts? rules members decls factsBytes with
  | none => rfl
  | some _ =>
    simp only [modelRunAtE_nil]

/-- Where `factsWordE` gives a word, the bytes give a written document that meets `CopiesOnce`, and the word is
`wordOfRun` over `modelRunAtE`. -/
theorem factsWordE_some {rules : List EachRule} {members : List Member} {copies : List WordCopy}
    {empties : List EmptyDecl} {decls : List KindDecl} {gaps : List GapKind} {cap : Nat} {kind req : String}
    {factsBytes : ByteArray} {decided : List String} {w : String}
    (h : factsWordE rules members copies empties decls gaps cap kind req factsBytes decided = some w) :
    ∃ written : List Fact,
      writtenOfFacts? rules members decls factsBytes = some written ∧ CopiesOnce decls copies written ∧
        w = wordOfRun kind req (modelRunAtE rules members copies empties gaps cap written) decided := by
  unfold factsWordE at h
  split at h
  · rename_i written hw
    split at h
    · rename_i hc
      exact ⟨written, hw, hc, (Option.some.inj h).symm⟩
    · exact absurd h (by simp)
  · exact absurd h (by simp)

/-- `factsWordE` answers a decided word or `neither`. -/
theorem factsWordE_words (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (empties : List EmptyDecl) (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (kind req : String)
    (factsBytes : ByteArray) (decided : List String) {v : String}
    (h : factsWordE rules members copies empties decls gaps cap kind req factsBytes decided = some v) :
    v ∈ decided ∨ v = "neither" := by
  obtain ⟨written, _, _, hv⟩ := factsWordE_some h
  by_cases hn : v = "neither"
  · exact Or.inr hn
  · exact Or.inl (answersFor_of_wordOfRun hv.symm hn).1

/-- THE SOUNDNESS OF THE WIDENED WORD WITH EMPTY RELATIONS: parallel to `factsWordC_word_sound`
(profiles/FactsWordCopies.lean), with `checkRunFilledE`, `modelRunE` and `modelRunAtE`. -/
theorem factsWordE_word_sound (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (empties : List EmptyDecl) (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (kind req : String)
    (decided : List String) (factsBytes : ByteArray) (w : String)
    (hword : factsWordE rules members copies empties decls gaps cap kind req factsBytes decided = some w)
    (hw : w ≠ "neither")
    (written : List Fact) (hreadable : WrittenReadable written) (hfile : factsBytes = factsFileBytes written) :
    (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
        checkRunFilledE rules members copies empties decls gaps' cap' withheld' written
          (modelRunE rules gaps' members copies empties cap' withheld' written) = true) ∧
      w ∈ decided ∧ AnswersFor kind req (modelRunAtE rules members copies empties gaps cap written) w ∧
        ∀ v ∈ decided, v ≠ w →
          ¬ AnswersFor kind req (modelRunAtE rules members copies empties gaps cap written) v := by
  obtain ⟨own, hown, honce, hdoc⟩ := factsWordE_some hword
  obtain ⟨hbytes, hread, hcheck⟩ := writtenOfFacts?_sound hown
  have hsame : written = own := factsFile_names_one hreadable hread (hfile.symm.trans hbytes)
  subst hsame
  refine ⟨fun gaps' cap' withheld' => ?_, answersFor_of_wordOfRun hdoc.symm hw⟩
  obtain ⟨hvalid, hcond, _⟩ := (checkRunFilled_iff rules members decls gaps' cap' withheld' written
    (modelRun rules gaps' members cap' withheld' written)).mp (hcheck gaps' cap' withheld')
  unfold checkRunFilledE
  simp [hvalid, hcond, honce]

/-- `factsWordE_word_sound` at `["holds", "fails"]` and `"holds"`. -/
theorem factsWordE_holds_sound (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (empties : List EmptyDecl) (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (kind req : String)
    (factsBytes : ByteArray)
    (hword : factsWordE rules members copies empties decls gaps cap kind req factsBytes ["holds", "fails"] =
      some "holds")
    (written : List Fact) (hreadable : WrittenReadable written) (hfile : factsBytes = factsFileBytes written) :
    (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
        checkRunFilledE rules members copies empties decls gaps' cap' withheld' written
          (modelRunE rules gaps' members copies empties cap' withheld' written) = true) ∧
      AnswersFor kind req (modelRunAtE rules members copies empties gaps cap written) "holds" ∧
        ¬ AnswersFor kind req (modelRunAtE rules members copies empties gaps cap written) "fails" := by
  obtain ⟨hcheck, _, ha, hother⟩ := factsWordE_word_sound rules members copies empties decls gaps cap kind req
    ["holds", "fails"] factsBytes "holds" hword (by decide) written hreadable hfile
  exact ⟨hcheck, ha, hother "fails" (by decide) (by decide)⟩

/-- `factsWordE_word_sound` at `["holds", "fails"]` and `"fails"`. -/
theorem factsWordE_fails_sound (rules : List EachRule) (members : List Member) (copies : List WordCopy)
    (empties : List EmptyDecl) (decls : List KindDecl) (gaps : List GapKind) (cap : Nat) (kind req : String)
    (factsBytes : ByteArray)
    (hword : factsWordE rules members copies empties decls gaps cap kind req factsBytes ["holds", "fails"] =
      some "fails")
    (written : List Fact) (hreadable : WrittenReadable written) (hfile : factsBytes = factsFileBytes written) :
    (∀ (gaps' : List GapKind) (cap' : Nat) (withheld' : List String),
        checkRunFilledE rules members copies empties decls gaps' cap' withheld' written
          (modelRunE rules gaps' members copies empties cap' withheld' written) = true) ∧
      AnswersFor kind req (modelRunAtE rules members copies empties gaps cap written) "fails" ∧
        ¬ AnswersFor kind req (modelRunAtE rules members copies empties gaps cap written) "holds" := by
  obtain ⟨hcheck, _, ha, hother⟩ := factsWordE_word_sound rules members copies empties decls gaps cap kind req
    ["holds", "fails"] factsBytes "fails" hword (by decide) written hreadable hfile
  exact ⟨hcheck, ha, hother "holds" (by decide) (by decide)⟩

end Assure.RuleSet
