/-! The run's cover of a row, with a list withheld by its named fact: a model of the loop of kernel/src/eval/run.rs.

A row reads kinds (`reads`: its input kinds and its bindings' kinds) and emits one kind (`emit`). Whether a gap of the
document covers it by a kind it reads (`gap`), and whether it is a row of the fourteenth operator whose relation holds
no fact and is not whole by its kind's named fact (`withheld`), are the run's tests over the facts document and are
handed in here, as the rows read whole and empty are handed in to the decision for each group (grammar/OpsFoldPart.lean,
`eachCaseE`); the answers a row writes when it runs (`answers`) are handed in too. The run goes over the rows in order
and keeps the emit kinds of the covered rows: a row is covered where a gap covers it, where it reads the emit kind of
an earlier covered row, or (`runW`, the run with the withholding) where it is withheld; a covered row writes no
answer, and its emit kind is covered for every later row. `runB` is the run without the withholding, the form before
it. Each row's outcome is `none` where it is covered and `some` of its answers where it runs.

The three statements: a withheld row writes no answer (`withheld_no_answer`); a row that reads the emit kind of an
earlier withheld row writes no answer, so never a known one (`reads_withheld_no_answer`); and where no row is withheld,
every outcome of the run is the run's without the withholding (`no_withheld_same`). The model is of the cover alone:
which covered row's reading names which gaps and which withheld entries, the withholding's test, and the tie of
run.rs's bytes to this model are not stated here.

The gap test is no longer only handed in: the last section defines it from the document's gaps (`gapCovers`), each
gap as the cover reads it (`CGap`: the kind it withholds, whether it is kind-wide and, where it is not, whether the fact
it names holds null on a field), from the row's operator, its relation, the kinds it binds and its key, and from the
closed list of operators of the cut through an emit kind (`listedOps`); `runGW` and `runGB` are the two runs that test
is asked in. Whether a gap is kind-wide is the test of its extent over the document's facts, defined once in
grammar/OpsCoverExtent.lean (`kindWide`). -/
namespace Assure.Ops.Cover

/-- A row as the cover reads it. -/
structure CRow where
  reads : List String
  emit : String
  /-- The row's operator, by its place among the fourteen (`12` the ordered decision, `14` the decision for each
  group of a key); `0` names none. -/
  op : Nat := 0
  /-- The kind the row reads ITSELF as its relation (one of `reads`). -/
  rel : String := ""
  /-- The kinds its bindings read (the rest of `reads`). -/
  binds : List String := []
  /-- The fields of the row's key. -/
  key : List String := []
  deriving DecidableEq, Repr

/-- The row is of the operator whose line the first fact that meets it decides, whatever that fact's status (the
twelfth, the ordered decision). -/
def CRow.byAnyFact (r : CRow) : Bool := r.op == 12

/-- Whether a row reads a kind of the list. -/
def readsAny (r : CRow) (ks : List String) : Bool := r.reads.any (fun k => ks.contains k)

/-- One step: covered where the gap covers it, it reads a covered emit kind, or `w` holds of it. -/
def stepCovered (gap w : CRow → Bool) (covered : List String) (r : CRow) : Bool :=
  gap r || readsAny r covered || w r

/-- The run from a list of covered emit kinds: each row's outcome in order. -/
def runFrom {α : Type} (gap w : CRow → Bool) (answers : CRow → α) : List String → List CRow → List (Option α)
  | _, [] => []
  | covered, r :: rs =>
    if stepCovered gap w covered r then none :: runFrom gap w answers (r.emit :: covered) rs
    else some (answers r) :: runFrom gap w answers covered rs

/-- The run with the withholding. -/
def runW {α : Type} (gap withheld : CRow → Bool) (answers : CRow → α) (rows : List CRow) : List (Option α) :=
  runFrom gap withheld answers [] rows

/-- The run without it: no row is withheld. -/
def runB {α : Type} (gap : CRow → Bool) (answers : CRow → α) (rows : List CRow) : List (Option α) :=
  runFrom gap (fun _ => false) answers [] rows

theorem runFrom_length {α : Type} (gap w : CRow → Bool) (answers : CRow → α) :
    ∀ (covered : List String) (rows : List CRow), (runFrom gap w answers covered rows).length = rows.length
  | _, [] => rfl
  | covered, r :: rs => by
    unfold runFrom
    split
    · simp [runFrom_length gap w answers (r.emit :: covered) rs]
    · simp [runFrom_length gap w answers covered rs]

/-- A row covered at a step writes no answer there, whatever the list of covered kinds. -/
theorem runFrom_covered_none {α : Type} (gap w : CRow → Bool) (answers : CRow → α) :
    ∀ (covered : List String) (rows : List CRow) (i : Nat) (hi : i < rows.length),
      (∀ c, w rows[i] = true → stepCovered gap w c rows[i] = true) →
      w rows[i] = true → (runFrom gap w answers covered rows)[i]? = some none
  | _, [], i, hi, _, _ => by simp at hi
  | covered, r :: rs, 0, _, hc, hw => by
    have h := hc covered hw
    simp only [List.getElem_cons_zero] at h
    simp [runFrom, h]
  | covered, r :: rs, i + 1, hi, hc, hw => by
    have hi' : i < rs.length := by simpa using hi
    have hc' : ∀ c, w rs[i] = true → stepCovered gap w c rs[i] = true := by simpa using hc
    have hw' : w rs[i] = true := by simpa using hw
    unfold runFrom
    split
    · simpa using runFrom_covered_none gap w answers (r.emit :: covered) rs i hi' hc' hw'
    · simpa using runFrom_covered_none gap w answers covered rs i hi' hc' hw'

/-- A withheld row writes no answer. -/
theorem withheld_no_answer {α : Type} (gap withheld : CRow → Bool) (answers : CRow → α) (rows : List CRow)
    (i : Nat) (hi : i < rows.length) (hw : withheld rows[i] = true) :
    (runW gap withheld answers rows)[i]? = some none := by
  apply runFrom_covered_none gap withheld answers [] rows i hi _ hw
  intro c h
  simp [stepCovered, h]

/-- Once covered, an emit kind stays in the list of covered kinds: a row at a later step that reads it is covered. -/
theorem runFrom_reads_covered {α : Type} (gap w : CRow → Bool) (answers : CRow → α) :
    ∀ (covered : List String) (rows : List CRow) (i : Nat) (hi : i < rows.length) (k : String),
      k ∈ covered → k ∈ rows[i].reads → (runFrom gap w answers covered rows)[i]? = some none
  | _, [], i, hi, _, _, _ => by simp at hi
  | covered, r :: rs, 0, _, k, hk, hr => by
    have h : readsAny r covered = true := by
      simp only [List.getElem_cons_zero] at hr
      simp only [readsAny, List.any_eq_true]
      exact ⟨k, hr, by simpa using hk⟩
    simp [runFrom, stepCovered, h]
  | covered, r :: rs, i + 1, hi, k, hk, hr => by
    have hi' : i < rs.length := by simpa using hi
    have hr' : k ∈ rs[i].reads := by simpa using hr
    unfold runFrom
    split
    · simpa using runFrom_reads_covered gap w answers (r.emit :: covered) rs i hi' k (List.mem_cons_of_mem _ hk) hr'
    · simpa using runFrom_reads_covered gap w answers covered rs i hi' k hk hr'

/-- A row covered at step `j` puts its emit kind in the list of covered kinds of every later step: a row at a later
step `i` that reads it writes no answer. -/
theorem runFrom_later_none {α : Type} (gap w : CRow → Bool) (answers : CRow → α) :
    ∀ (covered : List String) (rows : List CRow) (j i : Nat) (hj : j < rows.length) (hi : i < rows.length),
      j < i → (∀ c, stepCovered gap w c rows[j] = true) → rows[j].emit ∈ rows[i].reads →
      (runFrom gap w answers covered rows)[i]? = some none
  | _, [], j, _, hj, _, _, _, _ => by simp at hj
  | _, _ :: _, _, 0, _, _, hji, _, _ => by omega
  | covered, r :: rs, 0, i + 1, _, hi, _, hc, hr => by
    have hi' : i < rs.length := by simpa using hi
    have hc0 := hc covered
    simp only [List.getElem_cons_zero] at hc0
    have hr' : r.emit ∈ rs[i].reads := by simpa using hr
    simp only [runFrom, hc0, ite_true, List.getElem?_cons_succ]
    exact runFrom_reads_covered gap w answers (r.emit :: covered) rs i hi' r.emit (List.mem_cons_self) hr'
  | covered, r :: rs, j + 1, i + 1, hj, hi, hji, hc, hr => by
    have hj' : j < rs.length := by simpa using hj
    have hi' : i < rs.length := by simpa using hi
    have hc' : ∀ c, stepCovered gap w c rs[j] = true := by simpa using hc
    have hr' : rs[j].emit ∈ rs[i].reads := by simpa using hr
    unfold runFrom
    split
    · simpa using runFrom_later_none gap w answers (r.emit :: covered) rs j i hj' hi' (by omega) hc' hr'
    · simpa using runFrom_later_none gap w answers covered rs j i hj' hi' (by omega) hc' hr'

/-- A row that reads the emit kind of an earlier withheld row writes no answer, so never a known one. -/
theorem reads_withheld_no_answer {α : Type} (gap withheld : CRow → Bool) (answers : CRow → α) (rows : List CRow)
    (j i : Nat) (hj : j < rows.length) (hi : i < rows.length) (hji : j < i) (hw : withheld rows[j] = true)
    (hr : rows[j].emit ∈ rows[i].reads) : (runW gap withheld answers rows)[i]? = some none := by
  apply runFrom_later_none gap withheld answers [] rows j i hj hi hji _ hr
  intro c
  simp [stepCovered, hw]

/-- The runs agree from one list of covered kinds where `w` holds of no row. -/
theorem runFrom_no_w {α : Type} (gap w : CRow → Bool) (answers : CRow → α) :
    ∀ (covered : List String) (rows : List CRow), (∀ r ∈ rows, w r = false) →
      runFrom gap w answers covered rows = runFrom gap (fun _ => false) answers covered rows
  | _, [], _ => rfl
  | covered, r :: rs, h => by
    have hr : w r = false := h r List.mem_cons_self
    have hs : ∀ x ∈ rs, w x = false := fun x hx => h x (List.mem_cons_of_mem _ hx)
    have he : stepCovered gap w covered r = stepCovered gap (fun _ => false) covered r := by
      simp [stepCovered, hr]
    unfold runFrom
    rw [he]
    split
    · rw [runFrom_no_w gap w answers (r.emit :: covered) rs hs]
    · rw [runFrom_no_w gap w answers covered rs hs]

/-- Where no row is withheld, every outcome of the run is the run's without the withholding. -/
theorem no_withheld_same {α : Type} (gap withheld : CRow → Bool) (answers : CRow → α) (rows : List CRow)
    (h : ∀ r ∈ rows, withheld r = false) : runW gap withheld answers rows = runB gap answers rows :=
  runFrom_no_w gap withheld answers [] rows h

/-! ## The gap test, from the document's gaps (the rule's R2 to R4)

A gap that withholds a kind a row reads leaves that row uncovered ONLY where all of these stand (`CGap.leaves`): the
gap is not kind-wide, that is, it is at the extent of one fact, names it and that fact stands in the document
(grammar/OpsCoverExtent.lean, `kindWide`); the row is of the fourteenth operator and reads the withheld kind itself as
its relation and through no binding; and every field of the row's key is not null on the named fact as written, and
none is `status`, `reason` or `certificate` (`withheldFields`: those are written by the withholding, so a key on one
never meets the test, whatever the fact holds there; `id`, `kind` and `producer` are met as any field is). Every
gap that withholds a kind the row reads and does not leave it covers it, as a kind-wide gap does (`CGap.covers`); so
where several gaps stand over the kind, one that does not leave the row covers it. A row no gap covers that reads a
withheld kind is a row of R2 (`isR2`); it runs, and its emit kind is REACHED by the gap: a later row that reads a
reached kind is covered as at the base unless the cut holds of it (`chainCut`): its operator stands on the closed list
(`listedOps`, the fourteenth alone at this head), the cover reads its key (`keyedOps`, the fourteenth alone: the test is
not met by default, so a listed row whose key is not read is covered), no field of its key is one the withholding
writes, and every field of its own key is not null on every answer it reads that is not known (`chainCutOn`, the cut
over a list handed in, states the default for any list). A row the cut lets run puts its own emit kind among the
reached ones, so a chain is cut only where every row of it is of a listed operator. The run keeps, step by step, the
covered emit kinds, the reached ones and the answers each row that ran wrote (`CState`). -/

/-- A gap as the cover reads it: the kind it withholds, whether it is kind-wide, and, where it is not, whether the fact
it names holds null, as written, on a field (no value present: the operator's own read of a key field); a kind-wide gap
is asked nothing of its fact. -/
structure CGap where
  withholds : String
  kindWide : Bool
  nullOn : String → Bool

/-- The closed list of operators a chain through an emit kind may be cut at: the fourteenth alone at this head. -/
def listedOps : List Nat := [14]

/-- The fixed fields a key may name that the WITHHOLDING writes: a key that holds one never meets the cover's key
test, of R2 (c) or of the cut, whatever the fact or answer holds there. A fact that is not known stands, by its
status, in a group apart from every known fact, and every known group would decide without it. `id`, `kind` and
`producer` are not on it: they are of the fact and are tested as any field is. -/
def withheldFields : List String := ["status", "reason", "certificate"]

/-- The operators whose key the cover reads: the fourteenth alone at this head. -/
def keyedOps : List Nat := [14]

/-- The row's key can meet the cover's key test at all: the cover reads its key, and no field of it is one the
withholding writes. -/
def CRow.keyTestable (r : CRow) : Bool :=
  keyedOps.contains r.op && r.key.all (fun k => !withheldFields.contains k)

/-- The gap withholds a kind the row reads, as its relation or through a binding. -/
def CGap.reaches (g : CGap) (r : CRow) : Bool := r.reads.contains g.withholds

/-- R2 (a) to (c) of one gap: it is not kind-wide; the row is of the fourteenth operator and reads the withheld kind as
its relation and through no binding; and no field of its key is one the withholding writes or null on the named
fact. -/
def CGap.leaves (g : CGap) (r : CRow) : Bool :=
  !g.kindWide && r.op == 14 && r.rel == g.withholds && !r.binds.contains g.withholds &&
    r.key.all (fun k => !withheldFields.contains k && !g.nullOn k)

/-- One gap covers a row: it withholds a kind the row reads and does not leave the row. -/
def CGap.covers (g : CGap) (r : CRow) : Bool := g.reaches r && !g.leaves r

/-- R2 (d) and R3: some gap of the list covers the row. -/
def gapsCover (gaps : List CGap) (r : CRow) : Bool := gaps.any (fun g => g.covers r)

/-- A row of R2: it reads a kind a gap withholds, and no gap covers it. -/
def isR2 (gaps : List CGap) (r : CRow) : Bool := gaps.any (fun g => g.reaches r) && !gapsCover gaps r

/-- How the cut reads an answer: whether it is not known, and whether it holds null on a field. -/
structure AView (β : Type) where
  unknown : β → Bool
  nullOn : β → String → Bool

/-- R4's cut with the list of operators handed in, of a row over the answers it reads: its operator is on the list,
its key can meet the test (`CRow.keyTestable`: read, and holding no field the withholding writes), and no field of
it is null on any of those answers that is not known. Not met by default: a row whose key the cover does not read is
not cut, whatever the list holds. -/
def chainCutOn {β : Type} (ops : List Nat) (v : AView β) (read : List β) (r : CRow) : Bool :=
  ops.contains r.op && r.keyTestable && (read.filter v.unknown).all (fun a => r.key.all (fun k => !v.nullOn a k))

/-- R4's cut, over the closed list. -/
def chainCut {β : Type} (v : AView β) (read : List β) (r : CRow) : Bool := chainCutOn listedOps v read r

/-- The gap test of a row, given the reached emit kinds and the answers it reads: a gap covers it, or it reads a
reached kind and the cut does not hold of it. -/
def gapCovers {β : Type} (v : AView β) (gaps : List CGap) (reached : List String) (read : List β) (r : CRow) :
    Bool :=
  gapsCover gaps r || (readsAny r reached && !chainCut v read r)

/-- The gap test before the cover read the extent: some gap withholds a kind the row reads. -/
def gapCoversByKind (gaps : List CGap) (r : CRow) : Bool := gaps.any (fun g => r.reads.contains g.withholds)

/-- The run's state before a row: the covered emit kinds, the reached ones, and each row that ran with its answers. -/
structure CState (β : Type) where
  covered : List String
  reached : List String
  written : List (String × List β)

/-- The state before the first row. -/
def CState.init {β : Type} : CState β := ⟨[], [], []⟩

/-- The answers a row reads: those of each earlier row that ran whose emit kind it reads. -/
def CState.read {β : Type} (s : CState β) (r : CRow) : List β :=
  (s.written.filter (fun p => r.reads.contains p.1)).flatMap (·.2)

/-- A row is covered at its step: the gap test holds, it reads a covered emit kind, or it is withheld. -/
def coveredAt {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool) (s : CState β) (r : CRow) : Bool :=
  gapCovers v gaps s.reached (s.read r) r || readsAny r s.covered || w r

/-- The state after a row. -/
def CState.next {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool) (answers : CRow → List β)
    (s : CState β) (r : CRow) : CState β :=
  if coveredAt v gaps w s r then ⟨r.emit :: s.covered, s.reached, s.written⟩
  else
    ⟨s.covered, if gaps.any (fun g => g.reaches r) || readsAny r s.reached then r.emit :: s.reached else s.reached,
     (r.emit, answers r) :: s.written⟩

/-- The run from a state: each row's outcome in order, `none` where it is covered. -/
def runFromG {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool) (answers : CRow → List β) :
    CState β → List CRow → List (Option (List β))
  | _, [] => []
  | s, r :: rs =>
    (if coveredAt v gaps w s r then none else some (answers r)) :: runFromG v gaps w answers (s.next v gaps w answers r) rs

/-- The state before the row at place `n`. -/
def stateAt {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool) (answers : CRow → List β) :
    CState β → List CRow → Nat → CState β
  | s, [], _ => s
  | s, _ :: _, 0 => s
  | s, r :: rs, n + 1 => stateAt v gaps w answers (s.next v gaps w answers r) rs n

/-- The run with the withholding, the gap test asked of the gaps. -/
def runGW {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool) (answers : CRow → List β)
    (rows : List CRow) : List (Option (List β)) :=
  runFromG v gaps withheld answers CState.init rows

/-- The run without the withholding. -/
def runGB {β : Type} (v : AView β) (gaps : List CGap) (answers : CRow → List β) (rows : List CRow) :
    List (Option (List β)) :=
  runGW v gaps (fun _ => false) answers rows

/-- The state before row `i` of the run from the start. -/
def stAt {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool) (answers : CRow → List β)
    (rows : List CRow) (i : Nat) : CState β :=
  stateAt v gaps w answers CState.init rows i

/-! ### The run, step by step -/

/-- Each outcome of the run is the row's at the state before it. -/
theorem runFromG_getElem {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool) (answers : CRow → List β) :
    ∀ (s : CState β) (rows : List CRow) (i : Nat) (hi : i < rows.length),
      (runFromG v gaps w answers s rows)[i]? =
        some (if coveredAt v gaps w (stateAt v gaps w answers s rows i) rows[i] then none else some (answers rows[i]))
  | _, [], i, hi => by simp at hi
  | s, r :: rs, 0, _ => by simp [runFromG, stateAt] <;> rfl
  | s, r :: rs, i + 1, hi => by
    have hi' : i < rs.length := by simpa using hi
    simp only [runFromG, List.getElem?_cons_succ, stateAt, List.getElem_cons_succ]
    exact runFromG_getElem v gaps w answers (s.next v gaps w answers r) rs i hi'

/-- The state before `j + d` is the state `d` steps on from the state before `j`. -/
theorem stateAt_add {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool) (answers : CRow → List β) :
    ∀ (s : CState β) (rows : List CRow) (j d : Nat),
      stateAt v gaps w answers s rows (j + d) = stateAt v gaps w answers (stateAt v gaps w answers s rows j) (rows.drop j) d
  | s, [], j, d => by cases j <;> cases d <;> simp [stateAt]
  | s, r :: rs, 0, d => by simp [stateAt]
  | s, r :: rs, j + 1, d => by
    rw [show j + 1 + d = (j + d) + 1 by omega]
    simp only [stateAt, List.drop_succ_cons]
    exact stateAt_add v gaps w answers _ rs j d

/-- The state after row `j` is the next of the state before it. -/
theorem stateAt_succ {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool) (answers : CRow → List β) :
    ∀ (s : CState β) (rows : List CRow) (j : Nat) (hj : j < rows.length),
      stateAt v gaps w answers s rows (j + 1) = (stateAt v gaps w answers s rows j).next v gaps w answers rows[j]
  | _, [], j, hj => by simp at hj
  | s, r :: rs, 0, _ => by cases rs <;> rfl
  | s, r :: rs, j + 1, hj => by
    have hj' : j < rs.length := by simpa using hj
    simp only [stateAt, List.getElem_cons_succ]
    exact stateAt_succ v gaps w answers _ rs j hj'

theorem next_covered_mem {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool) (answers : CRow → List β)
    (s : CState β) (r : CRow) (k : String) (h : k ∈ s.covered) : k ∈ (s.next v gaps w answers r).covered := by
  unfold CState.next
  split
  · exact List.mem_cons_of_mem _ h
  · exact h

theorem next_reached_mem {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool) (answers : CRow → List β)
    (s : CState β) (r : CRow) (k : String) (h : k ∈ s.reached) : k ∈ (s.next v gaps w answers r).reached := by
  unfold CState.next
  split
  · exact h
  · dsimp only
    split
    · exact List.mem_cons_of_mem _ h
    · exact h

/-- A covered emit kind stays covered at every later step. -/
theorem stateAt_covered_of {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool) (answers : CRow → List β)
    (k : String) : ∀ (s : CState β) (rows : List CRow) (n : Nat), k ∈ s.covered →
      k ∈ (stateAt v gaps w answers s rows n).covered
  | s, [], n, h => by simpa [stateAt] using h
  | s, r :: rs, 0, h => by simpa [stateAt] using h
  | s, r :: rs, n + 1, h => by
    simp only [stateAt]
    exact stateAt_covered_of v gaps w answers k _ rs n (next_covered_mem v gaps w answers s r k h)

/-- A reached emit kind stays reached at every later step. -/
theorem stateAt_reached_of {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool) (answers : CRow → List β)
    (k : String) : ∀ (s : CState β) (rows : List CRow) (n : Nat), k ∈ s.reached →
      k ∈ (stateAt v gaps w answers s rows n).reached
  | s, [], n, h => by simpa [stateAt] using h
  | s, r :: rs, 0, h => by simpa [stateAt] using h
  | s, r :: rs, n + 1, h => by
    simp only [stateAt]
    exact stateAt_reached_of v gaps w answers k _ rs n (next_reached_mem v gaps w answers s r k h)

/-- A kind covered or reached after a step is the step's row's emit kind or was covered or reached before it. -/
theorem next_origin {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool) (answers : CRow → List β)
    (s : CState β) (r : CRow) (k : String)
    (h : k ∈ (s.next v gaps w answers r).covered ∨ k ∈ (s.next v gaps w answers r).reached) :
    k = r.emit ∨ k ∈ s.covered ∨ k ∈ s.reached := by
  unfold CState.next at h
  split at h
  · rcases h with h | h
    · rcases List.mem_cons.mp h with h | h
      · exact Or.inl h
      · exact Or.inr (Or.inl h)
    · exact Or.inr (Or.inr h)
  · dsimp only at h
    rcases h with h | h
    · exact Or.inr (Or.inl h)
    · split at h
      · rcases List.mem_cons.mp h with h | h
        · exact Or.inl h
        · exact Or.inr (Or.inr h)
      · exact Or.inr (Or.inr h)

/-- A kind covered or reached before row `n` was so from the start, or is the emit kind of an earlier row. -/
theorem stateAt_origin {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool) (answers : CRow → List β)
    (k : String) : ∀ (s : CState β) (rows : List CRow) (n : Nat),
      (k ∈ (stateAt v gaps w answers s rows n).covered ∨ k ∈ (stateAt v gaps w answers s rows n).reached) →
      (k ∈ s.covered ∨ k ∈ s.reached) ∨ ∃ (j : Nat) (hj : j < rows.length), j < n ∧ rows[j].emit = k
  | s, [], n, h => by left; simpa [stateAt] using h
  | s, r :: rs, 0, h => by left; simpa [stateAt] using h
  | s, r :: rs, n + 1, h => by
    simp only [stateAt] at h
    rcases stateAt_origin v gaps w answers k _ rs n h with h' | ⟨j, hj, hjn, he⟩
    · rcases next_origin v gaps w answers s r k h' with h'' | h''
      · exact Or.inr ⟨0, by simp, by omega, by simp [h'']⟩
      · exact Or.inl h''
    · exact Or.inr ⟨j + 1, by simpa using hj, by omega, by simpa using he⟩

theorem readsAny_false_of (r : CRow) (ks : List String) (h : ∀ k ∈ ks, k ∉ r.reads) : readsAny r ks = false := by
  cases hr : readsAny r ks with
  | false => rfl
  | true =>
    simp only [readsAny, List.any_eq_true] at hr
    obtain ⟨k, hk, hkc⟩ := hr
    exact absurd hk (h k (by simpa using hkc))

theorem readsAny_true_of (r : CRow) (ks : List String) (k : String) (hk : k ∈ ks) (hr : k ∈ r.reads) :
    readsAny r ks = true := by
  simp only [readsAny, List.any_eq_true]
  exact ⟨k, hr, by simpa using hk⟩

theorem gapsCover_false_of (gaps : List CGap) (r : CRow) (hl : ∀ g ∈ gaps, g.reaches r = true → g.leaves r = true) :
    gapsCover gaps r = false := by
  cases hc : gapsCover gaps r with
  | false => rfl
  | true =>
    simp only [gapsCover, List.any_eq_true, CGap.covers, Bool.and_eq_true, Bool.not_eq_true'] at hc
    obtain ⟨g, hg, hr, hl'⟩ := hc
    rw [hl g hg hr] at hl'
    cases hl'

theorem gapsCover_true_of (gaps : List CGap) (r : CRow) (g : CGap) (hg : g ∈ gaps) (hr : g.reaches r = true)
    (hl : g.leaves r = false) : gapsCover gaps r = true := by
  simp only [gapsCover, List.any_eq_true]
  exact ⟨g, hg, by simp [CGap.covers, hr, hl]⟩

/-- A row covered at its step writes no answer. -/
theorem covered_none {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool) (answers : CRow → List β)
    (rows : List CRow) (i : Nat) (hi : i < rows.length)
    (h : coveredAt v gaps withheld (stAt v gaps withheld answers rows i) rows[i] = true) :
    (runGW v gaps withheld answers rows)[i]? = some none := by
  unfold runGW
  rw [runFromG_getElem v gaps withheld answers CState.init rows i hi]
  unfold stAt at h
  simp [h]

/-- A row not covered at its step runs. -/
theorem uncovered_some {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (i : Nat) (hi : i < rows.length)
    (h : coveredAt v gaps withheld (stAt v gaps withheld answers rows i) rows[i] = false) :
    (runGW v gaps withheld answers rows)[i]? = some (some (answers rows[i])) := by
  unfold runGW
  rw [runFromG_getElem v gaps withheld answers CState.init rows i hi]
  unfold stAt at h
  simp [h]

/-! ### The six statements -/

/-- **(a) A row R2 leaves uncovered runs.** A row every gap that withholds a kind it reads leaves (R2), that reads no
covered emit kind and no reached one, and that is not withheld, runs: its outcome is its answers. -/
theorem r2_row_runs {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool) (answers : CRow → List β)
    (rows : List CRow) (i : Nat) (hi : i < rows.length)
    (hl : ∀ g ∈ gaps, g.reaches rows[i] = true → g.leaves rows[i] = true)
    (hc : ∀ k ∈ (stAt v gaps withheld answers rows i).covered, k ∉ rows[i].reads)
    (hr : ∀ k ∈ (stAt v gaps withheld answers rows i).reached, k ∉ rows[i].reads)
    (hw : withheld rows[i] = false) :
    (runGW v gaps withheld answers rows)[i]? = some (some (answers rows[i])) := by
  apply uncovered_some v gaps withheld answers rows i hi
  simp [coveredAt, gapCovers, gapsCover_false_of gaps rows[i] hl, readsAny_false_of _ _ hc,
    readsAny_false_of _ _ hr, hw]

/-- **(a), by the rows alone**: the same of a row that reads the emit kind of no earlier row. -/
theorem r2_row_runs_fresh {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (i : Nat) (hi : i < rows.length)
    (hl : ∀ g ∈ gaps, g.reaches rows[i] = true → g.leaves rows[i] = true)
    (he : ∀ (j : Nat) (hj : j < rows.length), j < i → rows[j].emit ∉ rows[i].reads)
    (hw : withheld rows[i] = false) :
    (runGW v gaps withheld answers rows)[i]? = some (some (answers rows[i])) := by
  have hor : ∀ k, (k ∈ (stAt v gaps withheld answers rows i).covered ∨
      k ∈ (stAt v gaps withheld answers rows i).reached) → k ∉ rows[i].reads := by
    intro k hk
    rcases stateAt_origin v gaps withheld answers k CState.init rows i hk with h | ⟨j, hj, hji, hje⟩
    · simp [CState.init] at h
    · rw [← hje]; exact he j hj hji
  exact r2_row_runs v gaps withheld answers rows i hi hl (fun k hk => hor k (Or.inl hk))
    (fun k hk => hor k (Or.inr hk)) hw

/-- **(b), itself (R3).** A row that reads a kind a gap withholds, that gap not leaving it, writes no answer. -/
theorem not_r2_covered {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (i : Nat) (hi : i < rows.length) (g : CGap) (hg : g ∈ gaps)
    (hr : g.reaches rows[i] = true) (hl : g.leaves rows[i] = false) :
    (runGW v gaps withheld answers rows)[i]? = some none := by
  apply covered_none v gaps withheld answers rows i hi
  simp [coveredAt, gapCovers, gapsCover_true_of gaps rows[i] g hg hr hl]

/-- **(b), as by a kind-wide one**: a gap that does not leave a row covers it exactly as the same gap kind-wide. -/
theorem covers_as_kindWide (g : CGap) (r : CRow) (hl : g.leaves r = false) :
    g.covers r = ({ g with kindWide := true } : CGap).covers r := by
  unfold CGap.covers
  rw [hl]
  simp [CGap.leaves, CGap.reaches]

/-- **(b), through the chain.** A row that ran and read a kind a gap withholds, or a reached kind, puts its emit kind
among the reached kinds of every later step. -/
theorem emit_reached {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool) (answers : CRow → List β)
    (rows : List CRow) (j i : Nat) (hj : j < rows.length) (hji : j < i)
    (hran : coveredAt v gaps withheld (stAt v gaps withheld answers rows j) rows[j] = false)
    (hreach : (gaps.any (fun g => g.reaches rows[j]) ||
      readsAny rows[j] (stAt v gaps withheld answers rows j).reached) = true) :
    rows[j].emit ∈ (stAt v gaps withheld answers rows i).reached := by
  have h1 : rows[j].emit ∈ (stAt v gaps withheld answers rows (j + 1)).reached := by
    unfold stAt at hran hreach ⊢
    rw [stateAt_succ v gaps withheld answers CState.init rows j hj]
    unfold CState.next
    rw [hran]
    simp only [Bool.false_eq_true, ite_false]
    simp only [hreach, ite_true]
    exact List.mem_cons_self
  obtain ⟨d, rfl⟩ : ∃ d, i = j + 1 + d := ⟨i - (j + 1), by omega⟩
  unfold stAt at h1 ⊢
  rw [stateAt_add]
  exact stateAt_reached_of v gaps withheld answers _ _ _ d h1

/-- **(b), through the chain R4 does not cut**: a row that reads a reached kind, the cut not holding of it over the
answers it reads, writes no answer. -/
theorem reached_uncut_covered {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (i : Nat) (hi : i < rows.length) (k : String)
    (hk : k ∈ (stAt v gaps withheld answers rows i).reached) (hr : k ∈ rows[i].reads)
    (hcut : chainCut v ((stAt v gaps withheld answers rows i).read rows[i]) rows[i] = false) :
    (runGW v gaps withheld answers rows)[i]? = some none := by
  apply covered_none v gaps withheld answers rows i hi
  simp [coveredAt, gapCovers, readsAny_true_of rows[i] _ k hk hr, hcut]

/-- **(c) R2 (d).** Where several gaps stand over the kind, one that does not leave the row covers it, whatever the
others. -/
theorem one_gap_fails_covers {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (i : Nat) (hi : i < rows.length) (g g' : CGap) (hg : g ∈ gaps)
    (hg' : g' ∈ gaps) (hl' : g'.leaves rows[i] = true) (hr : g.reaches rows[i] = true)
    (hl : g.leaves rows[i] = false) :
    (runGW v gaps withheld answers rows)[i]? = some none := by
  have _hother : g' ∈ gaps ∧ g'.leaves rows[i] = true := ⟨hg', hl'⟩
  exact not_r2_covered v gaps withheld answers rows i hi g hg hr hl

/-- **(d) A row with no key meets R2 (c).** -/
theorem leaves_no_key (g : CGap) (r : CRow) (hk : r.key = []) :
    g.leaves r = (!g.kindWide && r.op == 14 && r.rel == g.withholds && !r.binds.contains g.withholds) := by
  simp [CGap.leaves, hk]

/-- **(e) Where every gap is kind-wide, the gap test is the base's**, for every row, and the run is the base's run
handed it. -/
theorem gapsCover_all_kindWide (gaps : List CGap) (r : CRow) (h : ∀ g ∈ gaps, g.kindWide = true) :
    gapsCover gaps r = gapCoversByKind gaps r := by
  rw [Bool.eq_iff_iff]
  simp only [gapsCover, gapCoversByKind, List.any_eq_true]
  constructor
  · rintro ⟨g, hg, hc⟩
    exact ⟨g, hg, by simpa [CGap.covers, CGap.leaves, CGap.reaches, h g hg] using hc⟩
  · rintro ⟨g, hg, hc⟩
    exact ⟨g, hg, by simpa [CGap.covers, CGap.leaves, CGap.reaches, h g hg] using hc⟩

theorem runFromG_all_kindWide {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool)
    (answers : CRow → List β) (h : ∀ g ∈ gaps, g.kindWide = true) :
    ∀ (s : CState β) (rows : List CRow), s.reached = [] →
      runFromG v gaps w answers s rows = runFrom (gapCoversByKind gaps) w answers s.covered rows
  | s, [], _ => by simp [runFromG, runFrom]
  | s, r :: rs, hs => by
    have h0 : readsAny r [] = false := readsAny_false_of r [] (by simp)
    have hc : coveredAt v gaps w s r = stepCovered (gapCoversByKind gaps) w s.covered r := by
      simp [coveredAt, stepCovered, gapCovers, hs, h0, gapsCover_all_kindWide gaps r h]
    have hreach : gaps.any (fun g => g.reaches r) = gapCoversByKind gaps r := rfl
    by_cases hb : stepCovered (gapCoversByKind gaps) w s.covered r = true
    · have hn : s.next v gaps w answers r = ⟨r.emit :: s.covered, s.reached, s.written⟩ := by
        simp [CState.next, hc, hb]
      have ih := runFromG_all_kindWide v gaps w answers h ⟨r.emit :: s.covered, s.reached, s.written⟩ rs hs
      simp only [runFromG, runFrom, hc, hb, ite_true, hn, ih]
    · have hb' : stepCovered (gapCoversByKind gaps) w s.covered r = false := by simpa using hb
      have hk : gapCoversByKind gaps r = false := by
        simp only [stepCovered, Bool.or_eq_false_iff] at hb'
        exact hb'.1.1
      have hn : s.next v gaps w answers r = ⟨s.covered, s.reached, (r.emit, answers r) :: s.written⟩ := by
        simp [CState.next, hc, hb', hreach, hk, hs, h0]
      have ih := runFromG_all_kindWide v gaps w answers h ⟨s.covered, s.reached, (r.emit, answers r) :: s.written⟩
        rs hs
      simp only [runFromG, runFrom, hc, hb', Bool.false_eq_true, ite_false, hn, ih]

theorem run_all_kindWide {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (h : ∀ g ∈ gaps, g.kindWide = true) :
    runGW v gaps withheld answers rows = runW (gapCoversByKind gaps) withheld answers rows :=
  runFromG_all_kindWide v gaps withheld answers h CState.init rows rfl

/-- **(f) The base's statement for the twelfth operator, for every row that is not a row of R2**: the gaps' test is
the test before the cover read the extent. -/
theorem gapsCover_not_r2 (gaps : List CGap) (r : CRow) (h : isR2 gaps r = false) :
    gapsCover gaps r = gapCoversByKind gaps r := by
  cases hc : gapsCover gaps r with
  | false =>
    have : gaps.any (fun g => g.reaches r) = false := by simpa [isR2, hc] using h
    exact this.symm
  | true =>
    simp only [gapsCover, List.any_eq_true, CGap.covers, Bool.and_eq_true] at hc
    obtain ⟨g, hg, hr, -⟩ := hc
    exact (List.any_eq_true.mpr ⟨g, hg, hr⟩).symm

/-! ### R2 and R4 said of the tests, and the base's statements held against them -/

/-- A row of R2: it reads a kind a gap withholds, and every gap that withholds a kind it reads leaves it. -/
theorem isR2_iff (gaps : List CGap) (r : CRow) :
    isR2 gaps r = true ↔ (∃ g ∈ gaps, g.reaches r = true) ∧ ∀ g ∈ gaps, g.reaches r = true → g.leaves r = true := by
  constructor
  · intro h
    simp only [isR2, Bool.and_eq_true, Bool.not_eq_true', List.any_eq_true] at h
    obtain ⟨hex, hc⟩ := h
    refine ⟨hex, fun g hg hr => ?_⟩
    cases hl : g.leaves r with
    | true => rfl
    | false => rw [gapsCover_true_of gaps r g hg hr hl] at hc; cases hc
  · rintro ⟨hex, hl⟩
    simp only [isR2, Bool.and_eq_true, Bool.not_eq_true', List.any_eq_true]
    exact ⟨hex, gapsCover_false_of gaps r hl⟩

/-- The closed list holds the fourteenth alone. -/
theorem listedOps_iff (n : Nat) : listedOps.contains n = true ↔ n = 14 := by
  simp [listedOps]

/-- R4: the cut holds of no row of an operator off the list. -/
theorem chainCut_unlisted {β : Type} (v : AView β) (read : List β) (r : CRow)
    (h : listedOps.contains r.op = false) : chainCut v read r = false := by
  unfold chainCut chainCutOn
  rw [h, Bool.false_and, Bool.false_and]

/-- R4: a listed row with no key meets the cut's test of its key. -/
theorem chainCut_no_key {β : Type} (v : AView β) (read : List β) (r : CRow) (hk : r.key = []) :
    chainCut v read r = listedOps.contains r.op := by
  simp [chainCut, chainCutOn, CRow.keyTestable, keyedOps, listedOps, hk]

/-- R4: the cut holds exactly of a listed row no field of whose key is null on an answer it reads that is not known. -/
theorem chainCut_iff {β : Type} (v : AView β) (read : List β) (r : CRow) :
    chainCut v read r = true ↔
      r.op = 14 ∧ (∀ k ∈ r.key, k ∉ withheldFields) ∧
        ∀ a ∈ read, v.unknown a = true → ∀ k ∈ r.key, v.nullOn a k = false := by
  simp only [chainCut, chainCutOn, CRow.keyTestable, listedOps, keyedOps, Bool.and_eq_true,
    List.all_eq_true, List.mem_filter, Bool.not_eq_true', and_imp]
  constructor
  · rintro ⟨⟨hop, -, hw⟩, h⟩
    refine ⟨by simpa using hop, fun k hk => by simpa using hw k hk, fun a ha hu k hk => h a ha hu k hk⟩
  · rintro ⟨hop, hw, h⟩
    refine ⟨⟨by simp [hop], by simp [hop], fun k hk => by simpa using hw k hk⟩,
      fun a ha hu k hk => h a ha hu k hk⟩

/-- **R2 (c), revision 7**: a gap never leaves a row whose key holds a field the withholding writes, whatever the
named fact holds there. -/
theorem leaves_withheld_field (g : CGap) (r : CRow) (k : String) (hk : k ∈ r.key) (hw : k ∈ withheldFields) :
    g.leaves r = false := by
  cases h : g.leaves r with
  | false => rfl
  | true =>
    simp only [CGap.leaves, Bool.and_eq_true, List.all_eq_true, Bool.not_eq_true'] at h
    have := (h.2 k hk).1
    simp [hw] at this

/-- **R2 (c), revision 7, in the run**: a row whose key holds a field the withholding writes and that reads a kind a
gap withholds writes no answer, as by a kind-wide gap, whatever the gap's extent and whatever the fact holds. -/
theorem withheld_field_key_covered {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (i : Nat) (hi : i < rows.length) (g : CGap) (hg : g ∈ gaps)
    (hr : g.reaches rows[i] = true) (k : String) (hk : k ∈ rows[i].key) (hw : k ∈ withheldFields) :
    (runGW v gaps withheld answers rows)[i]? = some none :=
  not_r2_covered v gaps withheld answers rows i hi g hg hr (leaves_withheld_field g rows[i] k hk hw)

/-- **R4, revision 7**: the cut, over any list of operators, holds of no row whose key holds a field the withholding
writes, whatever the answers it reads. -/
theorem chainCutOn_withheld_field {β : Type} (ops : List Nat) (v : AView β) (read : List β) (r : CRow) (k : String)
    (hk : k ∈ r.key) (hw : k ∈ withheldFields) : chainCutOn ops v read r = false := by
  cases h : chainCutOn ops v read r with
  | false => rfl
  | true =>
    simp only [chainCutOn, CRow.keyTestable, Bool.and_eq_true, List.all_eq_true, Bool.not_eq_true'] at h
    have := h.1.2.2 k hk
    simp [hw] at this

/-- **R4, not met by default**: the cut, over any list of operators, holds of no row whose key the cover does not
read (`keyedOps`); so an operator put on the list is cut at only once its key is read. -/
theorem chainCutOn_unkeyed {β : Type} (ops : List Nat) (v : AView β) (read : List β) (r : CRow)
    (h : keyedOps.contains r.op = false) : chainCutOn ops v read r = false := by
  unfold chainCutOn CRow.keyTestable
  rw [h]
  simp

/-- **R4, revision 7, in the run**: a row that reads a reached kind and whose key holds a field the withholding
writes writes no answer, whatever the answers it reads. -/
theorem reached_withheld_field_covered {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (i : Nat) (hi : i < rows.length) (k : String)
    (hk : k ∈ (stAt v gaps withheld answers rows i).reached) (hr : k ∈ rows[i].reads) (f : String)
    (hf : f ∈ rows[i].key) (hw : f ∈ withheldFields) :
    (runGW v gaps withheld answers rows)[i]? = some none :=
  reached_uncut_covered v gaps withheld answers rows i hi k hk hr
    (chainCutOn_withheld_field listedOps v _ rows[i] f hf hw)

/-- **R4, where the cut holds**: a row no gap covers, that reads no covered emit kind and is not withheld, and of
which the cut holds over the answers it reads, runs, though it reads a reached kind. -/
theorem chain_cut_runs {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (i : Nat) (hi : i < rows.length)
    (hg : gapsCover gaps rows[i] = false)
    (hcut : chainCut v ((stAt v gaps withheld answers rows i).read rows[i]) rows[i] = true)
    (hc : ∀ k ∈ (stAt v gaps withheld answers rows i).covered, k ∉ rows[i].reads)
    (hw : withheld rows[i] = false) :
    (runGW v gaps withheld answers rows)[i]? = some (some (answers rows[i])) := by
  apply uncovered_some v gaps withheld answers rows i hi
  simp [coveredAt, gapCovers, hg, hcut, readsAny_false_of _ _ hc, hw]

/-- A covered row puts its emit kind among the covered kinds of every later step. -/
theorem emit_covered {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool) (answers : CRow → List β)
    (rows : List CRow) (j i : Nat) (hj : j < rows.length) (hji : j < i)
    (hcov : coveredAt v gaps withheld (stAt v gaps withheld answers rows j) rows[j] = true) :
    rows[j].emit ∈ (stAt v gaps withheld answers rows i).covered := by
  have h1 : rows[j].emit ∈ (stAt v gaps withheld answers rows (j + 1)).covered := by
    unfold stAt at hcov ⊢
    rw [stateAt_succ v gaps withheld answers CState.init rows j hj]
    unfold CState.next
    rw [hcov]
    exact List.mem_cons_self
  obtain ⟨d, rfl⟩ : ∃ d, i = j + 1 + d := ⟨i - (j + 1), by omega⟩
  unfold stAt at h1 ⊢
  rw [stateAt_add]
  exact stateAt_covered_of v gaps withheld answers _ _ _ d h1

/-- A row that reads a covered emit kind writes no answer. -/
theorem reads_covered_none {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (i : Nat) (hi : i < rows.length) (k : String)
    (hk : k ∈ (stAt v gaps withheld answers rows i).covered) (hr : k ∈ rows[i].reads) :
    (runGW v gaps withheld answers rows)[i]? = some none := by
  apply covered_none v gaps withheld answers rows i hi
  simp [coveredAt, readsAny_true_of rows[i] _ k hk hr]

/-- A row of the twelfth operator is no row of R2. -/
theorem byAnyFact_not_r2 (gaps : List CGap) (r : CRow) (hop : r.byAnyFact = true) : isR2 gaps r = false := by
  have hl : ∀ g : CGap, g.leaves r = false := by
    intro g
    have : r.op = 12 := by simpa [CRow.byAnyFact] using hop
    simp [CGap.leaves, this]
  cases h : isR2 gaps r with
  | false => rfl
  | true =>
    obtain ⟨⟨g, hg, hr⟩, hall⟩ := (isR2_iff gaps r).mp h
    have h1 := hall g hg hr
    rw [hl g] at h1
    cases h1

/-- **The base's statement for the twelfth operator**, as (f) gives it: for such a row the gaps' test is the test
before the cover read the extent. -/
theorem gapsCover_byAnyFact (gaps : List CGap) (r : CRow) (hop : r.byAnyFact = true) :
    gapsCover gaps r = gapCoversByKind gaps r :=
  gapsCover_not_r2 gaps r (byAnyFact_not_r2 gaps r hop)

/-- A row that reads a kind a kind-wide gap withholds writes no answer. -/
theorem kindWide_gap_no_answer {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (i : Nat) (hi : i < rows.length) (g : CGap) (hg : g ∈ gaps)
    (hk : g.kindWide = true) (hr : g.reaches rows[i] = true) :
    (runGW v gaps withheld answers rows)[i]? = some none :=
  not_r2_covered v gaps withheld answers rows i hi g hg hr (by simp [CGap.leaves, hk])

/-- **A row of the twelfth operator is covered as before**: such a row that reads a kind a gap withholds writes no
answer, whether or not the gap is kind-wide. -/
theorem byAnyFact_gap_no_answer {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (i : Nat) (hi : i < rows.length) (hop : rows[i].byAnyFact = true)
    (g : CGap) (hg : g ∈ gaps) (hr : g.reaches rows[i] = true) :
    (runGW v gaps withheld answers rows)[i]? = some none := by
  have : rows[i].op = 12 := by simpa [CRow.byAnyFact] using hop
  exact not_r2_covered v gaps withheld answers rows i hi g hg hr (by simp [CGap.leaves, this])

/-- A row that reads no kind any gap withholds, no covered emit kind and no reached one, and is not withheld, runs. -/
theorem ungapped_row_runs {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (i : Nat) (hi : i < rows.length)
    (hg : ∀ g ∈ gaps, g.reaches rows[i] = false)
    (hc : ∀ k ∈ (stAt v gaps withheld answers rows i).covered, k ∉ rows[i].reads)
    (hr : ∀ k ∈ (stAt v gaps withheld answers rows i).reached, k ∉ rows[i].reads)
    (hw : withheld rows[i] = false) :
    (runGW v gaps withheld answers rows)[i]? = some (some (answers rows[i])) :=
  r2_row_runs v gaps withheld answers rows i hi (fun g hm h => by rw [hg g hm] at h; cases h) hc hr hw

/-- The first standing statement, of the run the gap test is asked in: a withheld row writes no answer. -/
theorem gaps_withheld_no_answer {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (i : Nat) (hi : i < rows.length) (hw : withheld rows[i] = true) :
    (runGW v gaps withheld answers rows)[i]? = some none := by
  apply covered_none v gaps withheld answers rows i hi
  simp [coveredAt, hw]

/-- The second, of that run: a row that reads the emit kind of an earlier withheld row writes no answer. -/
theorem gaps_reads_withheld_no_answer {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (j i : Nat) (hj : j < rows.length) (hi : i < rows.length)
    (hji : j < i) (hw : withheld rows[j] = true) (hr : rows[j].emit ∈ rows[i].reads) :
    (runGW v gaps withheld answers rows)[i]? = some none :=
  reads_covered_none v gaps withheld answers rows i hi rows[j].emit
    (emit_covered v gaps withheld answers rows j i hj hji (by simp [coveredAt, hw])) hr

theorem runFromG_no_w {β : Type} (v : AView β) (gaps : List CGap) (w : CRow → Bool) (answers : CRow → List β) :
    ∀ (s : CState β) (rows : List CRow), (∀ r ∈ rows, w r = false) →
      runFromG v gaps w answers s rows = runFromG v gaps (fun _ => false) answers s rows
  | _, [], _ => rfl
  | s, r :: rs, h => by
    have hr : w r = false := h r List.mem_cons_self
    have hs : ∀ x ∈ rs, w x = false := fun x hx => h x (List.mem_cons_of_mem _ hx)
    have hc : coveredAt v gaps w s r = coveredAt v gaps (fun _ => false) s r := by simp [coveredAt, hr]
    have hn : s.next v gaps w answers r = s.next v gaps (fun _ => false) answers r := by
      unfold CState.next; rw [hc]
    simp only [runFromG, hc, hn, runFromG_no_w v gaps w answers _ rs hs]

/-- The third, of that run: where no row is withheld, every outcome is the run's without the withholding. -/
theorem gaps_no_withheld_same {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (h : ∀ r ∈ rows, withheld r = false) :
    runGW v gaps withheld answers rows = runGB v gaps answers rows :=
  runFromG_no_w v gaps withheld answers CState.init rows h

/-- **(e), the three carried**: where every gap is kind-wide, the base's first statement (`withheld_no_answer`) holds
of the run by `run_all_kindWide`. -/
theorem kw_withheld_no_answer {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (h : ∀ g ∈ gaps, g.kindWide = true) (i : Nat)
    (hi : i < rows.length) (hw : withheld rows[i] = true) :
    (runGW v gaps withheld answers rows)[i]? = some none := by
  rw [run_all_kindWide v gaps withheld answers rows h]
  exact withheld_no_answer (gapCoversByKind gaps) withheld answers rows i hi hw

/-- The base's second (`reads_withheld_no_answer`), carried by `run_all_kindWide`. -/
theorem kw_reads_withheld_no_answer {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (h : ∀ g ∈ gaps, g.kindWide = true) (j i : Nat)
    (hj : j < rows.length) (hi : i < rows.length) (hji : j < i) (hw : withheld rows[j] = true)
    (hr : rows[j].emit ∈ rows[i].reads) : (runGW v gaps withheld answers rows)[i]? = some none := by
  rw [run_all_kindWide v gaps withheld answers rows h]
  exact reads_withheld_no_answer (gapCoversByKind gaps) withheld answers rows j i hj hi hji hw hr

/-- The base's third (`no_withheld_same`), carried by `run_all_kindWide`. -/
theorem kw_no_withheld_same {β : Type} (v : AView β) (gaps : List CGap) (withheld : CRow → Bool)
    (answers : CRow → List β) (rows : List CRow) (h : ∀ g ∈ gaps, g.kindWide = true)
    (hn : ∀ r ∈ rows, withheld r = false) :
    runGW v gaps withheld answers rows = runB (gapCoversByKind gaps) answers rows := by
  rw [run_all_kindWide v gaps withheld answers rows h]
  exact no_withheld_same (gapCoversByKind gaps) withheld answers rows hn

/-- A row covered at its step, whatever the list of covered kinds, writes no answer. -/
theorem runFrom_step_none {α : Type} (gap w : CRow → Bool) (answers : CRow → α) :
    ∀ (covered : List String) (rows : List CRow) (i : Nat) (hi : i < rows.length),
      (∀ c, stepCovered gap w c rows[i] = true) → (runFrom gap w answers covered rows)[i]? = some none
  | _, [], i, hi, _ => by simp at hi
  | covered, r :: rs, 0, _, hc => by
    have h := hc covered
    simp only [List.getElem_cons_zero] at h
    simp [runFrom, h]
  | covered, r :: rs, i + 1, hi, hc => by
    have hi' : i < rs.length := by simpa using hi
    have hc' : ∀ c, stepCovered gap w c rs[i] = true := by simpa using hc
    unfold runFrom
    split
    · simpa using runFrom_step_none gap w answers (r.emit :: covered) rs i hi' hc'
    · simpa using runFrom_step_none gap w answers covered rs i hi' hc'

/-- A row the gap test does not hold of, that `w` does not hold of, that reads no kind of the list of covered kinds
and no emit kind of an earlier row that wrote no answer, runs: its outcome is its answers. -/
theorem runFrom_runs {α : Type} (gap w : CRow → Bool) (answers : CRow → α) :
    ∀ (covered : List String) (rows : List CRow) (i : Nat) (hi : i < rows.length),
      gap rows[i] = false → w rows[i] = false → (∀ k ∈ covered, k ∉ rows[i].reads) →
      (∀ (j : Nat) (hj : j < rows.length), j < i → (runFrom gap w answers covered rows)[j]? = some none →
        rows[j].emit ∉ rows[i].reads) →
      (runFrom gap w answers covered rows)[i]? = some (some (answers rows[i]))
  | _, [], i, hi, _, _, _, _ => by simp at hi
  | covered, r :: rs, 0, _, hg, hw, hc, _ => by
    simp only [List.getElem_cons_zero] at hg hw hc
    have hr : readsAny r covered = false := by
      cases h : readsAny r covered with
      | false => rfl
      | true =>
        simp only [readsAny, List.any_eq_true] at h
        obtain ⟨k, hk, hkc⟩ := h
        exact absurd hk (hc k (by simpa using hkc))
    simp [runFrom, stepCovered, hg, hw, hr]
  | covered, r :: rs, i + 1, hi, hg, hw, hc, he => by
    have hi' : i < rs.length := by simpa using hi
    have hg' : gap rs[i] = false := by simpa using hg
    have hw' : w rs[i] = false := by simpa using hw
    have hc' : ∀ k ∈ covered, k ∉ rs[i].reads := by simpa using hc
    have he0 := he 0 (by simp) (by omega)
    simp only [List.getElem_cons_zero, List.getElem_cons_succ] at he0
    by_cases hs : stepCovered gap w covered r = true
    · have hre : r.emit ∉ rs[i].reads := he0 (by simp [runFrom, hs])
      have hc'' : ∀ k ∈ r.emit :: covered, k ∉ rs[i].reads := by
        intro k hk
        cases List.mem_cons.mp hk with
        | inl h => rw [h]; exact hre
        | inr h => exact hc' k h
      have he' : ∀ (j : Nat) (hj : j < rs.length), j < i →
          (runFrom gap w answers (r.emit :: covered) rs)[j]? = some none → rs[j].emit ∉ rs[i].reads := by
        intro j hj hji hn
        have := he (j + 1) (by simpa using hj) (by omega) (by simpa [runFrom, hs] using hn)
        simpa using this
      simpa [runFrom, hs] using runFrom_runs gap w answers (r.emit :: covered) rs i hi' hg' hw' hc'' he'
    · have he' : ∀ (j : Nat) (hj : j < rs.length), j < i →
          (runFrom gap w answers covered rs)[j]? = some none → rs[j].emit ∉ rs[i].reads := by
        intro j hj hji hn
        have := he (j + 1) (by simpa using hj) (by omega) (by simpa [runFrom, hs] using hn)
        simpa using this
      simpa [runFrom, hs] using runFrom_runs gap w answers covered rs i hi' hg' hw' hc' he'


end Assure.Ops.Cover
