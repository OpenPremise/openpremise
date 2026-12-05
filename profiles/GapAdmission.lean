import grammar.OpsLookup
import profiles.RuleSetGaps
import Init.Data.List.FinRange

/-! Admission reads the written facts before the cover drops their constructs and grounds. Each file contributes its
kind declarations, operand keys and constructs in loader order. A string ground addressed to the same gap kind
selects the first matching position of the full document. Each selected link must keep the construct and meet the
child's own kind and extent restrictions. The remaining positions can be removed only after their ground has been
removed or they are plain declaration-checked gaps. The proof relates that finite test to termination at a plain gap.
-/

namespace Assure.GapAdmission

open Assure.Ops Assure.Ops.Cover Assure.RuleSet

abbrev Doc := List Fact

/-- One handed kinds file in the evaluator's load order. -/
structure HandedFile where
  kinds : List KindDecl
  operands : List OperandKeys
  constructs : List GapConstruct
  deriving DecidableEq, Repr

abbrev Files := List HandedFile

inductive Ends {ι : Type} (root : ι → Prop) (edge : ι → ι → Prop) : ι → Prop where
  | base {i : ι} : root i → Ends root edge i
  | step {i j : ι} : edge i j → Ends root edge j → Ends root edge i

private def constructs (files : Files) : List GapConstruct :=
  files.flatMap (·.constructs)

private def kindAllowed (kinds : ConstructKinds) (kind : String) : Bool :=
  match kinds with
  | .list ks => ks.contains kind
  | .every => true

private structure Shape where
  construct : String
  withheld : String
  extent : String
  ground : Option String
  groundKind : Option String
  refs : List String

private def keysOf (file : HandedFile) (kind operand : String) : Option OperandKeys :=
  file.operands.find? (fun o => o.kind == kind && o.operand == operand)

private def declOf (files : Files) (kind : String) : Option (HandedFile × KindDecl) :=
  files.findSome? (fun file => (file.kinds.find? (fun k => k.kind == kind)).map (file, ·))

private def constructKeys (file : HandedFile) (decl : KindDecl) : Option OperandKeys :=
  decl.operands.findSome? (fun o => do
    let keys ← keysOf file decl.kind o.name
    if keys.constructKind.isSome && keys.constructExtent.isSome then some keys else none)

private def shapeOf (files : Files) (kind : String) : Option Shape := do
  let (file, decl) ← declOf files kind
  let keys ← constructKeys file decl
  let withheld ← keys.constructKind
  let extent ← keys.constructExtent
  let ground := keys.constructGround
  let groundKind := ground.bind (fun g => (keysOf file kind g).bind (·.kindOperand))
  let refs := decl.operands.filterMap (fun o =>
    if o.type == .reference && some o.name != ground &&
       (keysOf file kind o.name).bind (·.kindOperand) == some withheld then some o.name else none)
  return ⟨keys.operand, withheld, extent, ground, groundKind, refs⟩

private def textOf (f : Fact) (operand : String) : Option String :=
  match f.value? operand with
  | some (.str s) => some s
  | _ => none

private def referenceKind (ref : String) : Option String :=
  let chars := ref.toList
  if chars.contains ':' then some (String.ofList (chars.takeWhile (· != ':'))) else none

private def gapOperandsValid (kindIds : List String) (file : HandedFile) (decl : KindDecl) (f : Fact) : Bool :=
  f.status == .known && f.valid decl && decl.operands.all (fun o =>
    match o.type, f.value? o.name with
    | .kind, some (.str kind) => kindIds.contains kind
    | .reference, some (.str ref) =>
      let declaredKind := (keysOf file decl.kind o.name).bind (·.kindOperand) |>.bind (textOf f)
      match declaredKind, referenceKind ref with
      | some expected, some actual => expected == actual
      | _, _ => false
    | _, _ => true)

/-- Validate every gap fact against the first handed declaration of its kind, before reading chains. The ordinary
fact validator checks operand order, types and nullability. Kind and reference operands use the full handed
vocabulary. This pass leaves facts of other kinds to the ordinary document reader. -/
def validOperands (files : Files) (d : Doc) : Bool :=
  let kindIds := files.flatMap (fun file => file.kinds.map (·.kind))
  d.all (fun f =>
    match declOf files f.kind with
    | some (file, decl) =>
      if (constructKeys file decl).isSome then gapOperandsValid kindIds file decl f else true
    | none => true)

private def gapAt (files : Files) (f : Fact) : Option (Shape × String) := do
  let shape ← shapeOf files f.kind
  let construct ← textOf f shape.construct
  return (shape, construct)

private def parentId (shape : Shape) (f : Fact) : Option String := do
  let ground ← shape.ground
  let groundKind ← shape.groundKind
  let targetKind ← textOf f groundKind
  if targetKind == f.kind then textOf f ground else none

private def parentAt (d : Doc) (kind id : String) : Option (Fin d.length) :=
  d.findFinIdx? (fun f => f.kind == kind && f.id == id)

private def permitted (files : Files) (f : Fact) (shape : Shape) (construct : String) : Bool :=
  match (constructs files).find? (fun c => c.id == construct) with
  | none => false
  | some c =>
    (match textOf f shape.withheld with
     | some k => kindAllowed c.kinds k
     | none => true) &&
    (match textOf f shape.extent with
     | some e => c.extents.contains e
     | none => true)

private inductive Visit (ι : Type) where
  | inactive
  | plain
  | link (j : ι)
  | refused
  deriving DecidableEq

private def visitWith (files : Files) (d : Doc) (fact : Fin d.length → Fact)
    (i : Fin d.length) : Visit (Fin d.length) :=
  match gapAt files (fact i) with
  | none => .inactive
  | some (shape, construct) =>
    if permitted files (fact i) shape construct then
      match parentId shape (fact i) with
      | none => .plain
      | some id =>
        match parentAt d (fact i).kind id with
        | none => .refused
        | some j =>
          if (gapAt files (fact j)).map Prod.snd == some construct &&
             !(shape.refs.head?.any (fun r => (fact i).value? r == some .null)) then .link j
          else .refused
    else .refused

private def visit (files : Files) (d : Doc) : Fin d.length → Visit (Fin d.length) :=
  visitWith files d (fun i => d[i])

/-- Read each position once before removing ready gaps. Array indexing keeps the no-gap path linear in the document. -/
private def indexedVisit (files : Files) (d : Doc) : Fin d.length → Visit (Fin d.length) :=
  let facts := d.toArray
  let states := Array.ofFn (visitWith files d (fun i => facts[i.val]'(by simp [facts])))
  fun i => states[i.val]'(by simp [states])

private theorem indexedVisit_eq (files : Files) (d : Doc) : indexedVisit files d = visit files d := by
  funext i
  simp [indexedVisit, visit]

/-- The first construct-bearing operand holds a string at this position. -/
def active (files : Files) (d : Doc) (i : Fin d.length) : Prop :=
  visit files d i ≠ .inactive

/-- An ordinary declaration-checked gap ends the path. -/
def plain (files : Files) (d : Doc) (i : Fin d.length) : Prop :=
  visit files d i = .plain

/-- A declaration-checked child refers to this first parent and preserves the construct. -/
def link (files : Files) (d : Doc) (i j : Fin d.length) : Prop :=
  visit files d i = .link j

private theorem live_of_some {files : Files} {d : Doc} {fact : Fin d.length → Fact}
    {i : Fin d.length} {shape : Shape} {construct : String}
    (hg : gapAt files (fact i) = some (shape, construct)) :
    visitWith files d fact i ≠ .inactive := by
  simp only [visitWith, hg]
  repeat' split
  all_goals simp

private theorem refused_of_denied {files : Files} {d : Doc} {fact : Fin d.length → Fact}
    {i : Fin d.length} {shape : Shape} {construct : String}
    (hg : gapAt files (fact i) = some (shape, construct))
    (hp : ¬ permitted files (fact i) shape construct = true) :
    visitWith files d fact i = .refused := by
  simp only [visitWith, hg, ite_eq_right hp]

private theorem active_of_gap {files : Files} {d : Doc} {i : Fin d.length}
    {shape : Shape} {construct : String} (hg : gapAt files d[i] = some (shape, construct)) :
    active files d i :=
  live_of_some (files := files) (d := d) (fact := fun n => d[n]) (i := i) hg

private theorem parent_gap {files : Files} {d : Doc} {fact : Fin d.length → Fact}
    {i j : Fin d.length} (h : visitWith files d fact i = .link j) :
    ∃ shape construct, gapAt files (fact j) = some (shape, construct) := by
  cases hs : gapAt files (fact i) with
  | none => simp [visitWith, hs] at h
  | some pair =>
    obtain ⟨shape, construct⟩ := pair
    simp only [visitWith, hs] at h
    split at h <;> try contradiction
    cases hid : parentId shape (fact i) with
    | none => simp [hid] at h
    | some id =>
      cases hp : parentAt d (fact i).kind id with
      | none => simp [hid, hp] at h
      | some k =>
        simp only [hid, hp] at h
        split at h <;> try contradiction
        rename_i hcheck
        have hkj : k = j := by simpa only [Visit.link.injEq] using h
        subst j
        cases hg : gapAt files (fact k) with
        | none => simp [hg] at hcheck
        | some pair => exact ⟨pair.1, pair.2, rfl⟩

private theorem parent_active {files : Files} {d : Doc} {i j : Fin d.length}
    (h : link files d i j) : active files d j := by
  obtain ⟨shape, construct, hg⟩ := parent_gap (files := files) (d := d) (fact := fun n => d[n]) (i := i) (j := j) h
  exact active_of_gap hg

private def ready {ι : Type} [DecidableEq ι] (state : ι → Visit ι) (pending : List ι) (i : ι) : Bool :=
  match state i with
  | .plain => true
  | .link j => decide (j ∉ pending)
  | _ => false

private def settle {ι : Type} [DecidableEq ι] (state : ι → Visit ι) : Nat → List ι → Bool
  | 0, pending => pending.isEmpty
  | fuel + 1, pending =>
    match pending.find? (ready state pending) with
    | none => pending.isEmpty
    | some i => settle state fuel (pending.erase i)

private theorem ready_ends {ι : Type} [DecidableEq ι] (state : ι → Visit ι) (pending : List ι)
    (live : ∀ i j, state i = .link j → state j ≠ .inactive)
    (done : ∀ j, j ∉ pending → state j ≠ .inactive → Ends (fun i => state i = .plain)
      (fun i j => state i = .link j) j)
    {i : ι} (h : ready state pending i = true) :
    Ends (fun i => state i = .plain) (fun i j => state i = .link j) i := by
  cases hs : state i with
  | inactive => simp [ready, hs] at h
  | refused => simp [ready, hs] at h
  | plain => exact .base hs
  | link j =>
    have hj : j ∉ pending := by simpa [ready, hs] using h
    exact .step hs (done j hj (live i j hs))

private theorem ends_find_ready {ι : Type} [DecidableEq ι] (state : ι → Visit ι) (pending : List ι)
    {i : ι} (h : Ends (fun i => state i = .plain) (fun i j => state i = .link j) i)
    (hi : i ∈ pending) : ∃ j ∈ pending, ready state pending j = true := by
  induction h with
  | @base i hs => exact ⟨i, hi, by simp [ready, hs]⟩
  | @step i j hs _ ih =>
    by_cases hj : j ∈ pending
    · exact ih hj
    · exact ⟨i, hi, by simp [ready, hs, hj]⟩

private theorem settle_sound {ι : Type} [DecidableEq ι] (state : ι → Visit ι)
    (live : ∀ i j, state i = .link j → state j ≠ .inactive) (fuel : Nat) (pending : List ι)
    (h : settle state fuel pending = true)
    (done : ∀ j, j ∉ pending → state j ≠ .inactive → Ends (fun i => state i = .plain)
      (fun i j => state i = .link j) j) :
    ∀ i, state i ≠ .inactive → Ends (fun i => state i = .plain) (fun i j => state i = .link j) i := by
  induction fuel generalizing pending with
  | zero =>
    have hp : pending = [] := by simpa [settle, List.isEmpty_iff] using h
    exact fun i hs => done i (by simp [hp]) hs
  | succ fuel ih =>
    cases hp : pending.find? (ready state pending) with
    | none =>
      have hempty : pending = [] := by simpa [settle, hp, List.isEmpty_iff] using h
      exact fun i hs => done i (by simp [hempty]) hs
    | some i =>
      apply ih (pending.erase i) (by simpa [settle, hp] using h)
      intro j hj hs
      by_cases heq : j = i
      · subst j
        exact ready_ends state pending live done (List.find?_some hp)
      · exact done j (fun hm => hj ((List.mem_erase_of_ne heq).2 hm)) hs

private theorem settle_complete {ι : Type} [DecidableEq ι] (state : ι → Visit ι)
    (fuel : Nat) (pending : List ι) (bound : pending.length ≤ fuel)
    (ends : ∀ i ∈ pending, Ends (fun i => state i = .plain) (fun i j => state i = .link j) i) :
    settle state fuel pending = true := by
  induction fuel generalizing pending with
  | zero =>
    have hempty : pending = [] := List.length_eq_zero_iff.mp (Nat.eq_zero_of_le_zero bound)
    simp [settle, hempty]
  | succ fuel ih =>
    cases hp : pending.find? (ready state pending) with
    | none =>
      cases pending with
      | nil => rfl
      | cons i rest =>
        obtain ⟨j, hj, hr⟩ := ends_find_ready state (i :: rest) (ends i (by simp)) (by simp)
        exact False.elim ((List.find?_eq_none.mp hp j hj) hr)
    | some i =>
      have hi : i ∈ pending := List.mem_of_find?_eq_some hp
      have hnon : 0 < pending.length := List.length_pos_of_mem hi
      have hbound : (pending.erase i).length ≤ fuel := by
        rw [List.length_erase_of_mem hi]
        omega
      simpa [settle, hp] using ih (pending.erase i) hbound
        (fun j hj => ends j (List.mem_of_mem_erase hj))

private def pendingIndices {n : Nat} (state : Fin n → Visit (Fin n)) : List (Fin n) :=
  (List.finRange n).filter (fun i => decide (state i ≠ .inactive))

/-- Test all active positions. Each successful iteration removes one document position. -/
def accept (files : Files) (d : Doc) : Bool :=
  let state := indexedVisit files d
  let pending := pendingIndices state
  settle state pending.length pending

/-- The executable check accepts exactly the documents whose active paths end at plain gaps. -/
theorem admission_iff (files : Files) (d : Doc) :
    accept files d = true ↔ ∀ i, active files d i → Ends (plain files d) (link files d) i := by
  unfold accept
  simp only [indexedVisit_eq]
  have mem_pending (i : Fin d.length) : i ∈ pendingIndices (visit files d) ↔ active files d i := by
    simp [pendingIndices, active, List.mem_finRange]
  constructor
  · intro h
    exact settle_sound (visit files d) (fun _ _ => parent_active) _ _ h
      (fun i hi ha => False.elim (hi ((mem_pending i).2 ha)))
  · intro h
    exact settle_complete (visit files d) _ _ (Nat.le_refl _) (fun i hi => h i ((mem_pending i).1 hi))

private def compactGap (files : Files) (f : Fact) : Option Gap := do
  let (shape, _) ← gapAt files f
  let withheld ← textOf f shape.withheld
  let extent ← textOf f shape.extent
  let named := match shape.refs with
    | [r] => textOf f r
    | _ => none
  return ⟨withheld, extent, named⟩

/-- The document's gaps as the cover reads them, in written order. -/
def compactGaps (files : Files) (d : Doc) : List Gap :=
  d.filterMap (compactGap files)

def gaps (files : Files) (d : Doc) : List CGap :=
  (compactGaps files d).map (Gap.toCover d)

def MixedAt (rows : List CRow) (g : CGap) : Prop :=
  ∃ i j : Fin rows.length, i ≠ j ∧ g.covers rows[i] = true ∧
    g.reaches rows[j] = true ∧ g.leaves rows[j] = true

/-- No fact-extent construct admits a kind read at two distinct positions of the entire scheduled run. -/
def Guarded (files : Files) (rows : List CRow) : Prop :=
  ∀ c ∈ constructs files, factExtent ∈ c.extents →
    ∀ i ∈ List.finRange rows.length, ∀ j ∈ List.finRange rows.length, i ≠ j →
      ∀ k ∈ rows[i].reads, k ∈ rows[j].reads → kindAllowed c.kinds k = false

private def allGuarded (files : Files) (rows : List CRow) : Bool :=
  (constructs files).all fun c =>
    decide (factExtent ∈ c.extents →
      (List.finRange rows.length).all (fun i =>
        (List.finRange rows.length).all (fun j =>
          decide (i ≠ j →
            rows[i].reads.all (fun k =>
              decide (k ∈ rows[j].reads → kindAllowed c.kinds k = false)) = true))) = true)

instance (files : Files) (rows : List CRow) : Decidable (Guarded files rows) :=
  decidable_of_iff (allGuarded files rows = true)
    (by simp only [allGuarded, Guarded, List.all_eq_true, decide_eq_true_eq])

/-- Evaluate the guard only when a handed list is present. The table supplies the loader's exact list. -/
def guardOK (files : Files) (rows : List CRow) : Bool :=
  !files.isEmpty && decide (Guarded files rows)

theorem guardOK_iff (files : Files) (rows : List CRow) :
    guardOK files rows = true ↔ files ≠ [] ∧ Guarded files rows := by
  simp [guardOK]

private theorem admitted_permitted {files : Files} {d : Doc} {i : Fin d.length}
    {shape : Shape} {construct : String} (hg : gapAt files d[i] = some (shape, construct))
    (h : accept files d = true) : permitted files d[i] shape construct = true := by
  have ha : active files d i := active_of_gap hg
  by_cases hp : permitted files d[i] shape construct = true
  · exact hp
  · have hr : visit files d i = .refused :=
      refused_of_denied (files := files) (d := d) (fact := fun n => d[n]) (i := i) hg hp
    have he := (admission_iff files d).mp h i ha
    cases he with
    | base hb => simp [plain, hr] at hb
    | step hl _ => simp [link, hr] at hl

private theorem compact_permitted {files : Files} {d : Doc} {g : Gap}
    (h : accept files d = true) (hg : g ∈ compactGaps files d) :
    ∃ c ∈ constructs files, g.extent ∈ c.extents ∧ kindAllowed c.kinds g.withholds = true := by
  obtain ⟨f, hf, hi⟩ := List.mem_filterMap.mp hg
  obtain ⟨index, hi', rfl⟩ := List.mem_iff_getElem.mp hf
  let i : Fin d.length := ⟨index, hi'⟩
  change compactGap files d[i] = some g at hi
  generalize hfact : d[i] = fact at hi
  unfold compactGap at hi
  cases ha : gapAt files fact with
  | none => simp [ha] at hi
  | some pair =>
    obtain ⟨shape, construct⟩ := pair
    cases hw : textOf fact shape.withheld with
    | none => simp [ha, hw] at hi
    | some k =>
      cases ht : textOf fact shape.extent with
      | none => simp [ha, hw, ht] at hi
      | some extent =>
        have hex : extent = g.extent := by
          have hf := congrArg (Option.map Gap.extent) hi
          simpa [ha, hw, ht] using hf
        have hkind : k = g.withholds := by
          have hf := congrArg (Option.map Gap.withholds) hi
          simpa [ha, hw, ht] using hf
        have hgap : gapAt files d[i] = some (shape, construct) := by
          rw [hfact]
          exact ha
        have hpass := admitted_permitted (i := i) hgap h
        rw [hfact] at hpass
        unfold permitted at hpass
        cases hc : (constructs files).find? (fun c => c.id == construct) with
        | none => simp [hc] at hpass
        | some c =>
          simp [hc, hw, ht, hex, hkind, Bool.and_eq_true] at hpass
          exact ⟨c, List.mem_of_find?_eq_some hc, hpass.2, hpass.1⟩

/-- The guard excludes every direct mixed gap in the admitted document. -/
theorem guard_sound (files : Files) (rows : List CRow) (d : Doc) :
    guardOK files rows = true → accept files d = true → ∀ g ∈ gaps files d, ¬ MixedAt rows g := by
  intro hg ha g hm mixed
  obtain ⟨raw, hraw, rfl⟩ := List.mem_map.mp hm
  obtain ⟨i, j, hij, hcov, hreach, hleave⟩ := mixed
  have hkindWide := ((doc_leaves_iff d raw rows[j]).mp hleave).1
  have he := ((kindWide_false_iff d raw).mp hkindWide).1
  obtain ⟨c, hc, hce, hck⟩ := compact_permitted ha hraw
  have hi : raw.withholds ∈ rows[i].reads := by
    simp only [CGap.covers, CGap.reaches, Gap.toCover, Bool.and_eq_true, List.contains_iff_mem] at hcov
    exact hcov.1
  have hj : raw.withholds ∈ rows[j].reads := by
    simpa [CGap.reaches, Gap.toCover, List.contains_iff_mem] using hreach
  have guarded := (guardOK_iff files rows).mp hg
  have hno := guarded.2 c hc (he ▸ hce) i (List.mem_finRange i) j (List.mem_finRange j) hij raw.withholds hi hj
  rw [hck] at hno
  contradiction

section OperandCases

private def fixture : Files := [
  { kinds := [⟨"toy.source", [], none⟩,
      ⟨"toy.derived", [⟨"key", .string, true, none, .value, none, none⟩], none⟩,
      ⟨"toy.gap", [⟨"construct", .string, false, none, .identity, none, none⟩,
        ⟨"extent", .string, false, none, .value, none, none⟩,
        ⟨"withheld", .kind, false, none, .value, none, none⟩,
        ⟨"withheld_fact", .reference, true, none, .value, none, none⟩,
        ⟨"ground_kind", .kind, true, none, .value, none, none⟩,
        ⟨"ground", .reference, true, none, .value, none, none⟩], none⟩]
    operands := [⟨"toy.gap", "construct", none, some "withheld", some "extent", some "ground"⟩,
      ⟨"toy.gap", "withheld_fact", some "withheld", none, none, none⟩,
      ⟨"toy.gap", "ground", some "ground_kind", none, none, none⟩]
    constructs := [⟨"toy.unread", [], .list ["toy.source", "toy.derived"], ["input", "fact"]⟩] }]

private def fixtureGap (id extent withheld : String) (named groundKind ground : Value) : Fact :=
  ⟨id, "toy.gap", .known, none, none, [], "fixture",
    [("construct", .str "toy.unread"), ("extent", .str extent), ("withheld", .str withheld),
      ("withheld_fact", named), ("ground_kind", groundKind), ("ground", ground)]⟩

private def rootGap : Fact := fixtureGap "toy.gap:root" "input" "toy.source" .null .null .null

private def childGap (named : Value) : Fact :=
  fixtureGap "toy.gap:child" "fact" "toy.derived" named (.str "toy.gap") (.str "toy.gap:root")

private def derivedFact : Fact :=
  ⟨"toy.derived:item", "toy.derived", .known, none, none, [], "fixture", [("key", .null)]⟩

example : validOperands fixture [rootGap] = true := by decide

example : validOperands fixture [{ rootGap with values := rootGap.values.dropLast }] = false := by decide

example : validOperands fixture
    [fixtureGap "toy.gap:root" "input" "toy.source" .null .null (.int 0)] = false := by decide

example : validOperands fixture [{ rootGap with status := .uncertain }] = false := by decide

example : validOperands fixture [childGap (.str "toy.source:item"), rootGap] = false := by decide +kernel

example : validOperands fixture [childGap .null, rootGap] = true ∧
    accept fixture [childGap .null, rootGap] = false := by
  simp only [accept, indexedVisit_eq]
  decide +kernel

example : validOperands fixture [childGap (.str "toy.derived:item"), rootGap, derivedFact] = true ∧
    accept fixture [childGap (.str "toy.derived:item"), rootGap, derivedFact] = true := by
  simp only [accept, indexedVisit_eq]
  decide +kernel

end OperandCases

end Assure.GapAdmission
