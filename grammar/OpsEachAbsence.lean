import grammar.OpsEach

/-! An absence read only over a whole listing: the rule the load holds for a table of the decision for each group
whose word reads holds, no_case or a disproven, as a proposition over the landed definitions, and what it gives.
A count is tested by any predicate on the count's copy; a whole listing is tested by a literal predicate on the
count's whole-listing operand equal to its whole value. `Grows` models facts added to a listing: a count's copy on a
member whose listing is not whole grows and nothing else of the member changes. For groups of at most one member, the
six statements (`holds_W`, `holds_R`, `noCase_W`, `noCase_R`, `disproven_W`, `disproven_R`) say that the word, and
what it reads under any reading `rd`, stays as the counts grow, on every table the rule admits, under the hypotheses
each names: `hadm` (the table is one the form admits), `hcand` (the rule), `hstamp` (no stamp field of the expected
list is a count's copy), and for the disproven pair `hsep` (no count's copy is a count's whole-listing operand) and
`WholeKnown` (a count's whole-listing operand reads a text on every known member). The refutations beside them show
the rule read with a `cmp` predicate alone fails for holds and no_case, and a table on which two disproven words
change places. `groups_one_member` gives one member per group from a key holding every identity operand (`hkey`)
over a relation no two of whose facts carry the same identity values (`hdist`). Each statement is of `eachCase`, the
form where the run read no relation whole and empty (grammar/OpsFoldPart.lean, `eachCaseE_nil`); the fifth case, a
group with no member every agreeing entry of which is of a row read whole and empty, is not stated here. -/
namespace Assure.Ops
open Assure.Vocab

structure CountSpec where
  number : String
  whole : String
  wholeValue : String
  deriving DecidableEq, Repr

def Grows (cs : List CountSpec) (m m' : Fact) : Prop :=
  m'.id = m.id ∧ m'.kind = m.kind ∧ m'.status = m.status ∧ m'.reason = m.reason ∧
  m'.certificate = m.certificate ∧ m'.evidence = m.evidence ∧ m'.producer = m.producer ∧
  m'.values.map (·.1) = m.values.map (·.1) ∧
  ∀ n, m'.value? n = m.value? n ∨
    ∃ c ∈ cs, c.number = n ∧ m.getV c.whole ≠ some c.wholeValue ∧
      ∃ a b : Int, m.value? n = some (.int a) ∧ m'.value? n = some (.int b) ∧ a ≤ b

def MembersGrow (cs : List CountSpec) (ms ms' : List Fact) : Prop :=
  ms.length = ms'.length ∧ ∀ p ∈ ms.zip ms', Grows cs p.1 p.2

inductive Reading where
  | holds | disproven | neither
  deriving DecidableEq, Repr

def ReadsAs (rd : Value → Reading) (r : PrecedenceRow) (x : Reading) : Prop :=
  ∃ w, r.reason_ref = some w ∧ rd (.str w) = x

def IsNoCase (r : PrecedenceRow) : Prop := r.reason_ref = some "no_case"

def TestsCount (p : Predicate) (c : CountSpec) : Prop := p.field.name = c.number

def TestsCountCmp (p : Predicate) (c : CountSpec) : Prop := p.kind = .cmp ∧ p.field.name = c.number

def TestsWhole (p : Predicate) (c : CountSpec) : Prop :=
  p.kind = .literal ∧ p.field.name = c.whole ∧ p.value = c.wholeValue

def RowTestsWhole (r : PrecedenceRow) (c : CountSpec) : Prop := ∃ p ∈ r.«when», TestsWhole p c

def ClauseHoldsNoCase (tests : Predicate → CountSpec → Prop) (rd : Value → Reading) (cs : List CountSpec)
    (table : PrecedenceTable) : Prop :=
  ∀ (i : Nat) (r : PrecedenceRow), table.rows[i]? = some r → (ReadsAs rd r .holds ∨ IsNoCase r) →
    ∀ c ∈ cs, (∃ (j : Nat), j ≤ i ∧ ∃ (r' : PrecedenceRow), table.rows[j]? = some r' ∧ ∃ p ∈ r'.«when», tests p c) → RowTestsWhole r c

def TestsDown (p : Predicate) (c : CountSpec) : Prop :=
  TestsCount p c ∧ (p.kind = .literal ∨ p.kind = .member ∨
    (p.kind = .cmp ∧ (p.op = some .eq ∨ p.op = some .le ∨ p.op = some .lt)))

def TestsUp (p : Predicate) (c : CountSpec) : Prop :=
  TestsCount p c ∧ (p.kind = .literal ∨ p.kind = .member ∨
    (p.kind = .cmp ∧ (p.op = some .eq ∨ p.op = some .ge ∨ p.op = some .gt)))

def ClauseDispA (rd : Value → Reading) (cs : List CountSpec) (table : PrecedenceTable) : Prop :=
  ∀ (i : Nat) (r : PrecedenceRow), table.rows[i]? = some r → ReadsAs rd r .disproven →
    ∀ c ∈ cs, (∃ p ∈ r.«when», TestsDown p c) → RowTestsWhole r c

def ClauseDispB (rd : Value → Reading) (cs : List CountSpec) (table : PrecedenceTable) : Prop :=
  ∀ (i : Nat) (r : PrecedenceRow), table.rows[i]? = some r → ReadsAs rd r .disproven →
    ∀ j < i, ∀ (r' : PrecedenceRow), table.rows[j]? = some r' → ∀ c ∈ cs, (∃ q ∈ r'.«when», TestsUp q c) → RowTestsWhole r' c

def Candidate (rd : Value → Reading) (cs : List CountSpec) (table : PrecedenceTable) : Prop :=
  ClauseHoldsNoCase TestsCount rd cs table ∧ ClauseDispA rd cs table ∧ ClauseDispB rd cs table

def CandidateCmpOnly (rd : Value → Reading) (cs : List CountSpec) (table : PrecedenceTable) : Prop :=
  ClauseHoldsNoCase TestsCountCmp rd cs table ∧ ClauseDispA rd cs table ∧ ClauseDispB rd cs table

def WholeKnown (cs : List CountSpec) (ms : List Fact) : Prop :=
  ∀ m ∈ ms, m.status = .known → ∀ c ∈ cs, m.getV c.whole ≠ none

theorem reserved_not_fixed {n : String} (h : n ∉ reservedNames) : fixedNames.contains n = false := by
  simp only [reservedNames, List.mem_cons, List.not_mem_nil, or_false, not_or] at h
  simp [fixedNames, h.1, h.2.1, h.2.2.1, h.2.2.2.1, h.2.2.2.2.1, h.2.2.2.2.2.1]

theorem holds_same {p : Predicate} {m m' : Fact} (hr : p.field.name ∉ reservedNames)
    (hv : m'.value? p.field.name = m.value? p.field.name) : p.holds m' = p.holds m := by
  have hf : p.field.name ∉ fixedNames := by
    have := reserved_not_fixed hr; simpa using this
  unfold Predicate.holds
  cases p.kind <;> simp [Fact.getV, hf, hv]

theorem holds_up_stays_yes {p : Predicate} {m m' : Fact} {a b : Int} (hk : p.kind = .cmp)
    (ho : p.op = some .ge ∨ p.op = some .gt)
    (ha : m.value? p.field.name = some (.int a)) (hb : m'.value? p.field.name = some (.int b)) (hab : a ≤ b)
    (hy : p.holds m = .yes) : p.holds m' = .yes := by
  unfold Predicate.holds at hy ⊢
  rw [hk] at hy ⊢
  simp only [ha] at hy
  simp only [hb]
  rcases ho with ho | ho <;> rw [ho] at hy ⊢ <;>
  · cases hbd : p.bound? with
    | none => rw [hbd] at hy; simp at hy
    | some d =>
      rw [hbd] at hy
      simp only at hy ⊢
      split at hy
      · rename_i h
        simp only [CmpOp.test, decide_eq_true_eq] at h ⊢
        rw [ite_eq_left (by simp; omega)]
      · cases hy

theorem holds_down_stays_no {p : Predicate} {m m' : Fact} {a b : Int} (hk : p.kind = .cmp)
    (ho : p.op = some .lt ∨ p.op = some .le)
    (ha : m.value? p.field.name = some (.int a)) (hb : m'.value? p.field.name = some (.int b)) (hab : a ≤ b)
    (hn : p.holds m = .no) : p.holds m' = .no := by
  unfold Predicate.holds at hn ⊢
  rw [hk] at hn ⊢
  simp only [ha] at hn
  simp only [hb]
  rcases ho with ho | ho <;> rw [ho] at hn ⊢ <;>
  · cases hbd : p.bound? with
    | none => rw [hbd] at hn; simp at hn
    | some d =>
      rw [hbd] at hn
      simp only at hn ⊢
      split at hn
      · cases hn
      · rename_i h
        simp only [CmpOp.test, decide_eq_true_eq] at h
        rw [ite_eq_right (by simp [CmpOp.test]; omega)]

theorem allHold_of_yes {ps : List Predicate} {f : Fact} (h : ∀ p ∈ ps, p.holds f = .yes) : allHold ps f = .yes := by
  unfold allHold
  have h1 : ps.any (fun p => p.holds f == .no) = false := by
    rw [List.any_eq_false]; intro p hp; simp [h p hp]
  have h2 : ps.all (fun p => p.holds f == .yes) = true := by
    rw [List.all_eq_true]; intro p hp; simp [h p hp]
  simp [h1, h2]

theorem allHold_of_no {ps : List Predicate} {f : Fact} {p : Predicate} (hp : p ∈ ps) (h : p.holds f = .no) :
    allHold ps f = .no := by
  unfold allHold
  have : ps.any (fun p => p.holds f == .no) = true := List.any_eq_true.mpr ⟨p, hp, by simp [h]⟩
  simp [this]

theorem allHold_congr {ps : List Predicate} {f f' : Fact} (h : ∀ p ∈ ps, p.holds f' = p.holds f) :
    allHold ps f' = allHold ps f := by
  have h1 : ps.any (fun p => p.holds f' == .no) = ps.any (fun p => p.holds f == .no) := by
    rw [Bool.eq_iff_iff]; simp only [List.any_eq_true]
    constructor
    · rintro ⟨p, hp, hq⟩; exact ⟨p, hp, by rw [← h p hp]; exact hq⟩
    · rintro ⟨p, hp, hq⟩; exact ⟨p, hp, by rw [h p hp]; exact hq⟩
  have h2 : ps.all (fun p => p.holds f' == .yes) = ps.all (fun p => p.holds f == .yes) := by
    rw [Bool.eq_iff_iff]; simp only [List.all_eq_true]
    constructor
    · intro hq p hp; have := hq p hp; rw [h p hp] at this; exact this
    · intro hq p hp; have := hq p hp; rw [← h p hp] at this; exact this
  unfold allHold; rw [h1, h2]

theorem fires_single (r : PrecedenceRow) (m : Fact) : r.fires [m] = allHold r.«when» m := by
  unfold PrecedenceRow.fires
  cases h : allHold r.«when» m <;> simp [h]

theorem firingRow_of_index (facts : List Fact) : ∀ (rows : List PrecedenceRow) (i : Nat) (r : PrecedenceRow),
    rows[i]? = some r → r.fires facts ≠ .no →
    (∀ j < i, ∀ r', rows[j]? = some r' → r'.fires facts = .no) → firingRow facts rows = some r
  | [], i, r, h, _, _ => by simp at h
  | row :: rest, 0, r, h, hr, _ => by
    simp only [List.getElem?_cons_zero, Option.some.injEq] at h
    subst h
    unfold firingRow
    cases hf : row.fires facts with
    | no => exact absurd hf hr
    | yes => rfl
    | unknown => rfl
  | row :: rest, i + 1, r, h, hr, hb => by
    unfold firingRow
    have h0 : row.fires facts = .no := hb 0 (by omega) row (by simp)
    rw [h0]
    exact firingRow_of_index facts rest i r (by simpa using h) hr
      (fun j hj r' hr' => hb (j + 1) (by omega) r' (by simpa using hr'))

theorem grows_single {cs : List CountSpec} {m : Fact} {ms' : List Fact} (h : MembersGrow cs [m] ms') :
    ∃ m', ms' = [m'] ∧ Grows cs m m' := by
  obtain ⟨hl, hz⟩ := h
  match ms', hl with
  | [m'], _ => exact ⟨m', rfl, hz (m, m') (by simp)⟩

theorem grows_other {cs : List CountSpec} {m m' : Fact} (h : Grows cs m m') {n : String}
    (hn : ∀ c ∈ cs, c.number ≠ n) : m'.value? n = m.value? n := by
  rcases h.2.2.2.2.2.2.2.2 n with h | ⟨c, hc, hcn, -⟩
  · exact h
  · exact absurd hcn (hn c hc)

theorem getV_same {cs : List CountSpec} {m m' : Fact} (h : Grows cs m m') {n : String}
    (hv : m'.value? n = m.value? n) : m'.getV n = m.getV n := by
  obtain ⟨hid, hk, hs, hr, hc, -, hp, -, -⟩ := h
  unfold Fact.getV
  split
  · unfold Fact.get; split <;> simp_all
  · rw [hv]

theorem known_of_rows {table : PrecedenceTable} {expects : List Expected} {cs : List CountSpec}
    {g g' : EachGroup} {r : PrecedenceRow} {m m' : Fact}
    (hstamp : ∀ e ∈ expects, ∀ p ∈ e.stamp, ∀ c ∈ cs, c.number ≠ p.1)
    (hg : g.members = [m]) (hg' : g'.members = [m']) (hkey : g'.key = g.key) (hst : g'.stamp = g.stamp)
    (hgr : Grows cs m m') (hcase : eachCase table expects g = .known r m)
    (i : Nat) (hi : table.rows[i]? = some r)
    (hpre : ∀ j < i, ∀ (r' : PrecedenceRow), table.rows[j]? = some r' → allHold r'.«when» m' = .no)
    (hyes : allHold r.«when» m' = .yes) :
    eachCase table expects g' = .known r m' := by
  obtain ⟨hnk, hfu, -, hro⟩ := (eachCase_known_iff table expects g r m).mp hcase
  obtain ⟨-, hknown, -, -⟩ := restsOn_spec hro
  apply (eachCase_known_iff table expects g' r m').mpr
  refine ⟨?_, ?_, ?_, ?_⟩
  · unfold EachGroup.nullKey at hnk ⊢; rw [hkey]; exact hnk
  · unfold firstUnmatched at hfu ⊢
    have ha : ∀ e : Expected, e.agrees g' = e.agrees g := by intro e; unfold Expected.agrees; rw [hst]
    rw [hg']
    rw [hg] at hfu
    have hm : ∀ e ∈ expects, e.matchedBy m' = e.matchedBy m := by
      intro e he
      have hmp : ∀ p ∈ e.stamp, m'.getV p.1 = m.getV p.1 :=
        fun p hp => getV_same hgr (grows_other hgr (fun c hc => hstamp e he p hp c hc))
      unfold Expected.matchedBy
      rw [Bool.eq_iff_iff]; simp only [List.all_eq_true]
      constructor
      · intro h p hp; have := h p hp; rw [hmp p hp] at this; exact this
      · intro h p hp; have := h p hp; rw [← hmp p hp] at this; exact this
    rw [List.find?_eq_none] at hfu ⊢
    intro e he
    have := hfu e he
    simp only [List.any_cons, List.any_nil, Bool.or_false] at this ⊢
    rw [hm e he, ha e]; exact this
  · rw [hg']
    apply firingRow_of_index [m'] table.rows i r hi (by rw [fires_single, hyes]; simp)
    intro j hj r' hr'
    rw [fires_single]; exact hpre j hj r' hr'
  · rw [hg']
    unfold restsOn
    have hs : m'.status = .known := by rw [hgr.2.2.1]; exact hknown
    simp [hs, hyes]

theorem known_single {table : PrecedenceTable} {expects : List Expected} {g : EachGroup} {r : PrecedenceRow}
    {m m₀ : Fact} (hg : g.members = [m₀]) (hcase : eachCase table expects g = .known r m) :
    m = m₀ ∧ m.status = .known ∧ allHold r.«when» m = .yes ∧
      ∃ (i : Nat), table.rows[i]? = some r ∧ ∀ j < i, ∀ (r' : PrecedenceRow), table.rows[j]? = some r' → allHold r'.«when» m = .no := by
  obtain ⟨-, -, hfr, hro⟩ := (eachCase_known_iff table expects g r m).mp hcase
  obtain ⟨hmem, hknown, hy, -⟩ := restsOn_spec hro
  rw [hg] at hmem
  have hm : m = m₀ := by simpa using hmem
  subst hm
  rw [hg] at hfr
  obtain ⟨i, hi, -, hb⟩ := firingRow_index [m] table.rows r hfr
  refine ⟨rfl, hknown, hy, i, hi, ?_⟩
  intro j hj r' hr'
  rw [← fires_single]; exact hb j hj r' hr'

theorem row_whole_yes {r : PrecedenceRow} {m : Fact} {c : CountSpec} (hy : allHold r.«when» m = .yes)
    (hw : RowTestsWhole r c) : m.getV c.whole = some c.wholeValue := by
  obtain ⟨p, hp, hk, hn, hv⟩ := hw
  have := allHold_yes hy p hp
  unfold Predicate.holds at this
  rw [hk] at this
  simp only at this
  rw [hn] at this
  split at this
  · rename_i v hv'
    split at this
    · rename_i he; rw [hv', he, hv]
    · cases this
  · cases this

theorem one_member {table : PrecedenceTable} {expects : List Expected} {g : EachGroup} {r : PrecedenceRow}
    {m : Fact} (hone : g.members.length ≤ 1) (hcase : eachCase table expects g = .known r m) : g.members = [m] := by
  obtain ⟨-, -, -, hro⟩ := (eachCase_known_iff table expects g r m).mp hcase
  obtain ⟨hmem, -⟩ := restsOn_spec hro
  match h : g.members, hone with
  | [], _ => rw [h] at hmem; simp at hmem
  | [x], _ => rw [h] at hmem; simp at hmem; rw [hmem]
  | _ :: _ :: _, hl => simp at hl

theorem core_holds {table : PrecedenceTable} {expects : List Expected} {cs : List CountSpec}
    {g g' : EachGroup} {r : PrecedenceRow} {m : Fact}
    (hadm : EachTableAdmits table)
    (hstamp : ∀ e ∈ expects, ∀ p ∈ e.stamp, ∀ c ∈ cs, c.number ≠ p.1)
    (hone : g.members.length ≤ 1) (hkey : g'.key = g.key) (hst : g'.stamp = g.stamp)
    (hgrow : MembersGrow cs g.members g'.members) (hcase : eachCase table expects g = .known r m)
    (hcl : ∀ (i : Nat), table.rows[i]? = some r → ∀ c ∈ cs,
      (∃ (j : Nat), j ≤ i ∧ ∃ (r' : PrecedenceRow), table.rows[j]? = some r' ∧ ∃ p ∈ r'.«when», TestsCount p c) → RowTestsWhole r c) :
    (eachCase table expects g').word = (eachCase table expects g).word := by
  have hg := one_member hone hcase
  obtain ⟨m', hg', hgr⟩ := grows_single (hg ▸ hgrow)
  obtain ⟨-, -, hy, i, hi, hb⟩ := known_single hg hcase

  have hsame : ∀ (j : Nat), j ≤ i → ∀ (r' : PrecedenceRow), table.rows[j]? = some r' → ∀ p ∈ r'.«when», p.holds m' = p.holds m := by
    intro j hj r' hr' p hp
    have hmem : r' ∈ table.rows := List.mem_of_getElem? hr'
    have hres := ((hadm r' hmem).2.2 p hp).1
    apply holds_same hres
    rcases hgr.2.2.2.2.2.2.2.2 p.field.name with h | ⟨c, hc, hcn, hnw, -⟩
    · exact h
    · exfalso; apply hnw
      exact row_whole_yes hy (hcl i hi c hc ⟨j, hj, r', hr', p, hp, hcn.symm⟩)
  have hrow : ∀ (j : Nat), j ≤ i → ∀ (r' : PrecedenceRow), table.rows[j]? = some r' → allHold r'.«when» m' = allHold r'.«when» m := by
    intro j hj r' hr'
    exact allHold_congr (hsame j hj r' hr')
  have hcase' : eachCase table expects g' = .known r m' := by
    refine known_of_rows hstamp hg hg' hkey hst hgr hcase i hi ?_ ?_
    · intro j hj r' hr'
      rw [hrow j (Nat.le_of_lt hj) r' hr']; exact hb j hj r' hr'
    · rw [hrow i (Nat.le_refl i) r hi]; exact hy
  rw [hcase', hcase]; rfl

theorem holds_type {p : Predicate} {m : Fact} (hk : p.kind = .type) : p.holds m = .unknown := by
  unfold Predicate.holds; rw [hk]

theorem holds_cmp_none {p : Predicate} {m : Fact} (hk : p.kind = .cmp) (ho : p.op = none) : p.holds m = .unknown := by
  unfold Predicate.holds; rw [hk, ho]; split <;> simp_all

theorem whole_no {p : Predicate} {m : Fact} {c : CountSpec} {t : String} (hw : TestsWhole p c)
    (ht : m.getV c.whole = some t) (hne : t ≠ c.wholeValue) : p.holds m = .no := by
  obtain ⟨hk, hn, hv⟩ := hw
  unfold Predicate.holds; rw [hk]; simp only; rw [hn, ht]; simp only; rw [hv]; simp [hne]

theorem core_disproven {table : PrecedenceTable} {expects : List Expected} {cs : List CountSpec}
    {g g' : EachGroup} {r : PrecedenceRow} {m : Fact}
    (hadm : EachTableAdmits table)
    (hstamp : ∀ e ∈ expects, ∀ p ∈ e.stamp, ∀ c ∈ cs, c.number ≠ p.1)
    (hsep : ∀ c ∈ cs, ∀ c' ∈ cs, c'.number ≠ c.whole)
    (hone : g.members.length ≤ 1) (hwk : WholeKnown cs g.members) (hkey : g'.key = g.key) (hst : g'.stamp = g.stamp)
    (hgrow : MembersGrow cs g.members g'.members) (hcase : eachCase table expects g = .known r m)
    (hA : ∀ (i : Nat), table.rows[i]? = some r → ∀ c ∈ cs, (∃ p ∈ r.«when», TestsDown p c) → RowTestsWhole r c)
    (hB : ∀ (i : Nat), table.rows[i]? = some r → ∀ j < i, ∀ (r' : PrecedenceRow), table.rows[j]? = some r' →
      ∀ c ∈ cs, (∃ q ∈ r'.«when», TestsUp q c) → RowTestsWhole r' c) :
    (eachCase table expects g').word = (eachCase table expects g).word := by
  have hg := one_member hone hcase
  obtain ⟨m', hg', hgr⟩ := grows_single (hg ▸ hgrow)
  obtain ⟨-, hknown, hy, i, hi, hb⟩ := known_single hg hcase
  have hmk : ∀ c ∈ cs, m.getV c.whole ≠ none := hwk m (by rw [hg]; simp) hknown

  have hyes : allHold r.«when» m' = .yes := by
    apply allHold_of_yes
    intro p hp
    have hp1 := allHold_yes hy p hp
    have hres := ((hadm r (List.mem_of_getElem? hi)).2.2 p hp).1
    rcases hgr.2.2.2.2.2.2.2.2 p.field.name with h | ⟨c, hc, hcn, hnw, a, b, ha, hb', hab⟩
    · rw [holds_same hres h]; exact hp1
    · have down : ¬ TestsDown p c := fun hd => hnw (row_whole_yes hy (hA i hi c hc ⟨p, hp, hd⟩))
      cases hk : p.kind with
      | literal => exact absurd ⟨hcn.symm, Or.inl hk⟩ down
      | member => exact absurd ⟨hcn.symm, Or.inr (Or.inl hk)⟩ down
      | type => rw [holds_type hk] at hp1; cases hp1
      | cmp =>
        cases ho : p.op with
        | none => rw [holds_cmp_none hk ho] at hp1; cases hp1
        | some o =>
          cases o with
          | ge => exact holds_up_stays_yes hk (Or.inl ho) ha hb' hab hp1
          | gt => exact holds_up_stays_yes hk (Or.inr ho) ha hb' hab hp1
          | eq => exact absurd ⟨hcn.symm, Or.inr (Or.inr ⟨hk, Or.inl ho⟩)⟩ down
          | le => exact absurd ⟨hcn.symm, Or.inr (Or.inr ⟨hk, Or.inr (Or.inl ho)⟩)⟩ down
          | lt => exact absurd ⟨hcn.symm, Or.inr (Or.inr ⟨hk, Or.inr (Or.inr ho)⟩)⟩ down

  have hpre : ∀ j < i, ∀ (r' : PrecedenceRow), table.rows[j]? = some r' → allHold r'.«when» m' = .no := by
    intro j hj r' hr'
    obtain ⟨q, hq, hqn⟩ := allHold_no (hb j hj r' hr')
    have hres := ((hadm r' (List.mem_of_getElem? hr')).2.2 q hq).1
    rcases hgr.2.2.2.2.2.2.2.2 q.field.name with h | ⟨c, hc, hcn, hnw, a, b, ha, hb', hab⟩
    · exact allHold_of_no hq (by rw [holds_same hres h]; exact hqn)
    · have viaWhole : TestsUp q c → allHold r'.«when» m' = .no := by
        intro hu
        obtain ⟨p', hp', hw⟩ := hB i hi j hj r' hr' c hc ⟨q, hq, hu⟩
        cases ht : m.getV c.whole with
        | none => exact absurd ht (hmk c hc)
        | some t =>
          have hne : t ≠ c.wholeValue := fun he => hnw (by rw [ht, he])
          have ht' : m'.getV c.whole = some t := by
            rw [getV_same hgr (grows_other hgr (fun c' hc' => hsep c hc c' hc'))]; exact ht
          exact allHold_of_no hp' (whole_no hw ht' hne)
      cases hk : q.kind with
      | literal => exact viaWhole ⟨hcn.symm, Or.inl hk⟩
      | member => exact viaWhole ⟨hcn.symm, Or.inr (Or.inl hk)⟩
      | type => rw [holds_type hk] at hqn; cases hqn
      | cmp =>
        cases ho : q.op with
        | none => rw [holds_cmp_none hk ho] at hqn; cases hqn
        | some o =>
          cases o with
          | lt => exact allHold_of_no hq (holds_down_stays_no hk (Or.inl ho) ha hb' hab hqn)
          | le => exact allHold_of_no hq (holds_down_stays_no hk (Or.inr ho) ha hb' hab hqn)
          | eq => exact viaWhole ⟨hcn.symm, Or.inr (Or.inr ⟨hk, Or.inl ho⟩)⟩
          | ge => exact viaWhole ⟨hcn.symm, Or.inr (Or.inr ⟨hk, Or.inr (Or.inl ho)⟩)⟩
          | gt => exact viaWhole ⟨hcn.symm, Or.inr (Or.inr ⟨hk, Or.inr (Or.inr ho)⟩)⟩
  have hcase' := known_of_rows hstamp hg hg' hkey hst hgr hcase i hi hpre hyes
  rw [hcase', hcase]; rfl

def PropW (sel : PrecedenceRow → Prop) (cs : List CountSpec) (table : PrecedenceTable)
    (expects : List Expected) : Prop :=
  ∀ (g g' : EachGroup) (r : PrecedenceRow) (m : Fact),
    g.members.length ≤ 1 → WholeKnown cs g.members →
    g'.key = g.key → g'.stamp = g.stamp → g'.outer = g.outer → MembersGrow cs g.members g'.members →
    eachCase table expects g = .known r m → sel r →
    (eachCase table expects g').word = (eachCase table expects g).word

def PropR (rd : Value → Reading) (sel : PrecedenceRow → Prop) (cs : List CountSpec)
    (table : PrecedenceTable) (expects : List Expected) : Prop :=
  ∀ (g g' : EachGroup) (r : PrecedenceRow) (m : Fact),
    g.members.length ≤ 1 → WholeKnown cs g.members →
    g'.key = g.key → g'.stamp = g.stamp → g'.outer = g.outer → MembersGrow cs g.members g'.members →
    eachCase table expects g = .known r m → sel r →
    rd (eachCase table expects g').word = rd (eachCase table expects g).word

theorem propR_of_propW {rd : Value → Reading} {sel : PrecedenceRow → Prop} {cs : List CountSpec}
    {table : PrecedenceTable} {expects : List Expected} (h : PropW sel cs table expects) :
    PropR rd sel cs table expects :=
  fun g g' r m h1 h2 h4 h5 h6 h7 h8 h9 => congrArg rd (h g g' r m h1 h2 h4 h5 h6 h7 h8 h9)

theorem holds_W (rd : Value → Reading) (cs : List CountSpec) (table : PrecedenceTable)
    (expects : List Expected) (hadm : EachTableAdmits table) (hcand : Candidate rd cs table)
    (hstamp : ∀ e ∈ expects, ∀ p ∈ e.stamp, ∀ c ∈ cs, c.number ≠ p.1) :
    PropW (fun r => ReadsAs rd r .holds) cs table expects :=
  fun _ _ r _ hone _ hkey hst _ hgrow hcase hsel =>
    core_holds hadm hstamp hone hkey hst hgrow hcase (fun i hi c hc ht => hcand.1 i r hi (Or.inl hsel) c hc ht)

theorem holds_R (rd : Value → Reading) (cs : List CountSpec) (table : PrecedenceTable)
    (expects : List Expected) (hadm : EachTableAdmits table) (hcand : Candidate rd cs table)
    (hstamp : ∀ e ∈ expects, ∀ p ∈ e.stamp, ∀ c ∈ cs, c.number ≠ p.1) :
    PropR rd (fun r => ReadsAs rd r .holds) cs table expects :=
  propR_of_propW (holds_W rd cs table expects hadm hcand hstamp)

theorem noCase_W (rd : Value → Reading) (cs : List CountSpec) (table : PrecedenceTable)
    (expects : List Expected) (hadm : EachTableAdmits table) (hcand : Candidate rd cs table)
    (hstamp : ∀ e ∈ expects, ∀ p ∈ e.stamp, ∀ c ∈ cs, c.number ≠ p.1) :
    PropW IsNoCase cs table expects :=
  fun _ _ r _ hone _ hkey hst _ hgrow hcase hsel =>
    core_holds hadm hstamp hone hkey hst hgrow hcase (fun i hi c hc ht => hcand.1 i r hi (Or.inr hsel) c hc ht)

theorem noCase_R (rd : Value → Reading) (cs : List CountSpec) (table : PrecedenceTable)
    (expects : List Expected) (hadm : EachTableAdmits table) (hcand : Candidate rd cs table)
    (hstamp : ∀ e ∈ expects, ∀ p ∈ e.stamp, ∀ c ∈ cs, c.number ≠ p.1) :
    PropR rd IsNoCase cs table expects :=
  propR_of_propW (noCase_W rd cs table expects hadm hcand hstamp)

theorem disproven_W (rd : Value → Reading) (cs : List CountSpec) (table : PrecedenceTable)
    (expects : List Expected) (hadm : EachTableAdmits table) (hcand : Candidate rd cs table)
    (hstamp : ∀ e ∈ expects, ∀ p ∈ e.stamp, ∀ c ∈ cs, c.number ≠ p.1)
    (hsep : ∀ c ∈ cs, ∀ c' ∈ cs, c'.number ≠ c.whole) :
    PropW (fun r => ReadsAs rd r .disproven) cs table expects :=
  fun _ _ r _ hone hwk hkey hst _ hgrow hcase hsel =>
    core_disproven hadm hstamp hsep hone hwk hkey hst hgrow hcase
      (fun i hi => hcand.2.1 i r hi hsel) (fun i hi => hcand.2.2 i r hi hsel)

theorem disproven_R (rd : Value → Reading) (cs : List CountSpec) (table : PrecedenceTable)
    (expects : List Expected) (hadm : EachTableAdmits table) (hcand : Candidate rd cs table)
    (hstamp : ∀ e ∈ expects, ∀ p ∈ e.stamp, ∀ c ∈ cs, c.number ≠ p.1)
    (hsep : ∀ c ∈ cs, ∀ c' ∈ cs, c'.number ≠ c.whole) :
    PropR rd (fun r => ReadsAs rd r .disproven) cs table expects :=
  propR_of_propW (disproven_W rd cs table expects hadm hcand hstamp hsep)

def csX : List CountSpec := [⟨"cnt", "whole", "yes"⟩]
def plit : Predicate := ⟨.literal, ⟨"cnt"⟩, "5", [], none⟩
def mX : Fact := ⟨"m", "k.k", .known, none, none, [], "p", [("cnt", .int 0), ("whole", .str "no")]⟩
def mX' : Fact := ⟨"m", "k.k", .known, none, none, [], "p", [("cnt", .int 5), ("whole", .str "no")]⟩
def gX : EachGroup := ⟨[], [], none, [mX]⟩
def gX' : EachGroup := ⟨[], [], none, [mX']⟩

theorem growsX : MembersGrow csX gX.members gX'.members := by
  refine ⟨rfl, ?_⟩
  intro p hp
  simp [gX, gX'] at hp
  subst hp
  refine ⟨rfl, rfl, rfl, rfl, rfl, rfl, rfl, rfl, fun n => ?_⟩
  by_cases h : n = "cnt"
  · subst h; right
    exact ⟨⟨"cnt", "whole", "yes"⟩, by simp [csX], rfl, by decide, 0, 5, by decide, by decide, by decide⟩
  · left
    have hb : (n == "cnt") = false := by simpa using h
    simp [Fact.value?, mX, mX', List.lookup, hb]

theorem wholeKnownX : WholeKnown csX gX.members := by
  intro m hm _ c hc; simp [gX] at hm; subst hm; simp [csX] at hc; subst hc; decide

def hA1 : PrecedenceRow := ⟨1, [plit], .selection, some "not_evaluated"⟩
def hA2 : PrecedenceRow := ⟨2, [], .selection, some "holds"⟩
def tH : PrecedenceTable := ⟨[hA1, hA2]⟩

theorem tH_before : eachCase tH [] gX = .known hA2 mX := by decide
theorem tH_after : eachCase tH [] gX' = .known hA1 mX' := by decide

theorem tH_admits : EachTableAdmits tH := by
  intro r hr; simp [tH] at hr
  rcases hr with rfl | rfl <;> refine ⟨rfl, rfl, ?_⟩ <;> intro p hp <;> simp [hA1, hA2] at hp <;> subst hp <;>
    simp [reservedNames, plit]

theorem tH_cmpOnly (rd : Value → Reading) (hh : rd (.str "holds") = .holds)
    (hn : rd (.str "not_evaluated") = .neither) : CandidateCmpOnly rd csX tH := by
  refine ⟨?_, ?_, ?_⟩
  · intro i r hi _ c hc ht
    obtain ⟨j, hj, r', hr', p, hp, hk, -⟩ := ht
    exfalso
    match j, hr' with
    | 0, hr' => simp [tH] at hr'; subst hr'; simp [hA1] at hp; subst hp; simp [plit] at hk
    | 1, hr' => simp [tH] at hr'; subst hr'; simp [hA2] at hp
    | n + 2, hr' => simp [tH] at hr'
  · intro i r hi hd
    exfalso; obtain ⟨w, hw, hrd⟩ := hd
    match i, hi with
    | 0, hi => simp [tH] at hi; subst hi; simp [hA1] at hw; subst hw; rw [hn] at hrd; cases hrd
    | 1, hi => simp [tH] at hi; subst hi; simp [hA2] at hw; subst hw; rw [hh] at hrd; cases hrd
    | n + 2, hi => simp [tH] at hi
  · intro i r hi hd
    exfalso; obtain ⟨w, hw, hrd⟩ := hd
    match i, hi with
    | 0, hi => simp [tH] at hi; subst hi; simp [hA1] at hw; subst hw; rw [hn] at hrd; cases hrd
    | 1, hi => simp [tH] at hi; subst hi; simp [hA2] at hw; subst hw; rw [hh] at hrd; cases hrd
    | n + 2, hi => simp [tH] at hi

theorem tH_not_candidate (rd : Value → Reading) (hh : rd (.str "holds") = .holds) : ¬ Candidate rd csX tH := by
  intro h
  have := h.1 1 hA2 rfl (Or.inl ⟨"holds", rfl, hh⟩) ⟨"cnt", "whole", "yes"⟩ (by simp [csX])
    ⟨0, by omega, hA1, rfl, plit, by simp [hA1], rfl⟩
  obtain ⟨p, hp, -⟩ := this
  simp [hA2] at hp

theorem holds_W_refuted_cmp_reading (rd : Value → Reading) (hh : rd (.str "holds") = .holds)
    (hn : rd (.str "not_evaluated") = .neither) :
    EachTableAdmits tH ∧ CandidateCmpOnly rd csX tH ∧ ¬ PropW (fun r => ReadsAs rd r .holds) csX tH [] := by
  refine ⟨tH_admits, tH_cmpOnly rd hh hn, fun h => ?_⟩
  have := h gX gX' hA2 mX (by decide) wholeKnownX
    rfl rfl rfl growsX tH_before ⟨"holds", rfl, hh⟩
  rw [tH_before, tH_after] at this
  simp [EachCase.word, hA1, hA2] at this

theorem holds_R_refuted_cmp_reading (rd : Value → Reading) (hh : rd (.str "holds") = .holds)
    (hn : rd (.str "not_evaluated") = .neither) :
    EachTableAdmits tH ∧ CandidateCmpOnly rd csX tH ∧ ¬ PropR rd (fun r => ReadsAs rd r .holds) csX tH [] := by
  refine ⟨tH_admits, tH_cmpOnly rd hh hn, fun h => ?_⟩
  have := h gX gX' hA2 mX (by decide) wholeKnownX
    rfl rfl rfl growsX tH_before ⟨"holds", rfl, hh⟩
  rw [tH_before, tH_after] at this
  simp [EachCase.word, hA1, hA2, hh, hn] at this

def nA1 : PrecedenceRow := ⟨1, [plit], .selection, some "holds"⟩
def nA2 : PrecedenceRow := ⟨2, [], .selection, some "no_case"⟩
def tN : PrecedenceTable := ⟨[nA1, nA2]⟩

theorem tN_before : eachCase tN [] gX = .known nA2 mX := by decide
theorem tN_after : eachCase tN [] gX' = .known nA1 mX' := by decide

theorem tN_admits : EachTableAdmits tN := by
  intro r hr; simp [tN] at hr
  rcases hr with rfl | rfl <;> refine ⟨rfl, rfl, ?_⟩ <;> intro p hp <;> simp [nA1, nA2] at hp <;> subst hp <;>
    simp [reservedNames, plit]

theorem tN_cmpOnly (rd : Value → Reading) (hh : rd (.str "holds") = .holds)
    (hn : rd (.str "no_case") ≠ .disproven) : CandidateCmpOnly rd csX tN := by
  refine ⟨?_, ?_, ?_⟩
  · intro i r hi _ c hc ht
    obtain ⟨j, hj, r', hr', p, hp, hk, -⟩ := ht
    exfalso
    match j, hr' with
    | 0, hr' => simp [tN] at hr'; subst hr'; simp [nA1] at hp; subst hp; simp [plit] at hk
    | 1, hr' => simp [tN] at hr'; subst hr'; simp [nA2] at hp
    | n + 2, hr' => simp [tN] at hr'
  · intro i r hi hd
    exfalso; obtain ⟨w, hw, hrd⟩ := hd
    match i, hi with
    | 0, hi => simp [tN] at hi; subst hi; simp [nA1] at hw; subst hw; rw [hh] at hrd; cases hrd
    | 1, hi => simp [tN] at hi; subst hi; simp [nA2] at hw; subst hw; exact hn hrd
    | n + 2, hi => simp [tN] at hi
  · intro i r hi hd
    exfalso; obtain ⟨w, hw, hrd⟩ := hd
    match i, hi with
    | 0, hi => simp [tN] at hi; subst hi; simp [nA1] at hw; subst hw; rw [hh] at hrd; cases hrd
    | 1, hi => simp [tN] at hi; subst hi; simp [nA2] at hw; subst hw; exact hn hrd
    | n + 2, hi => simp [tN] at hi

theorem tN_not_candidate (rd : Value → Reading) : ¬ Candidate rd csX tN := by
  intro h
  have := h.1 1 nA2 rfl (Or.inr rfl) ⟨"cnt", "whole", "yes"⟩ (by simp [csX])
    ⟨0, by omega, nA1, rfl, plit, by simp [nA1], rfl⟩
  obtain ⟨p, hp, -⟩ := this
  simp [nA2] at hp

theorem noCase_W_refuted_cmp_reading (rd : Value → Reading) (hh : rd (.str "holds") = .holds)
    (hn : rd (.str "no_case") ≠ .disproven) :
    EachTableAdmits tN ∧ CandidateCmpOnly rd csX tN ∧ ¬ PropW IsNoCase csX tN [] := by
  refine ⟨tN_admits, tN_cmpOnly rd hh hn, fun h => ?_⟩
  have := h gX gX' nA2 mX (by decide) wholeKnownX
    rfl rfl rfl growsX tN_before rfl
  rw [tN_before, tN_after] at this
  simp [EachCase.word, nA1, nA2] at this

theorem noCase_R_refuted_cmp_reading (rd : Value → Reading) (hh : rd (.str "holds") = .holds)
    (hn : rd (.str "no_case") ≠ .disproven) (hn' : rd (.str "no_case") ≠ .holds) :
    EachTableAdmits tN ∧ CandidateCmpOnly rd csX tN ∧ ¬ PropR rd IsNoCase csX tN [] := by
  refine ⟨tN_admits, tN_cmpOnly rd hh hn, fun h => ?_⟩
  have := h gX gX' nA2 mX (by decide) wholeKnownX
    rfl rfl rfl growsX tN_before rfl
  rw [tN_before, tN_after] at this
  simp [EachCase.word, nA1, nA2, hh] at this
  exact hn' this.symm

def dA1 : PrecedenceRow := ⟨1, [plit], .selection, some "fails"⟩
def dA2 : PrecedenceRow := ⟨2, [], .selection, some "deviates"⟩
def tD : PrecedenceTable := ⟨[dA1, dA2]⟩

theorem tD_before : eachCase tD [] gX = .known dA2 mX := by decide
theorem tD_after : eachCase tD [] gX' = .known dA1 mX' := by decide

theorem two_disproven_swap (rd : Value → Reading) (hf : rd (.str "fails") = .disproven)
    (hd : rd (.str "deviates") = .disproven) :
    EachTableAdmits tD ∧ ¬ Candidate rd csX tD ∧ ¬ CandidateCmpOnly rd csX tD ∧
    MembersGrow csX gX.members gX'.members ∧ ReadsAs rd dA2 .disproven ∧
    (eachCase tD [] gX').word ≠ (eachCase tD [] gX).word ∧
    rd (eachCase tD [] gX').word = rd (eachCase tD [] gX).word := by
  have hA : ∀ (h : ClauseDispA rd csX tD), False := by
    intro h
    have := h 0 dA1 rfl ⟨"fails", rfl, hf⟩ ⟨"cnt", "whole", "yes"⟩ (by simp [csX])
      ⟨plit, by simp [dA1], rfl, Or.inl rfl⟩
    obtain ⟨p, hp, hk, hn, -⟩ := this
    simp [dA1] at hp; subst hp; simp [plit] at hn
  refine ⟨?_, fun h => hA h.2.1, fun h => hA h.2.1, growsX, ⟨"deviates", rfl, hd⟩, ?_, ?_⟩
  · intro r hr; simp [tD] at hr
    rcases hr with rfl | rfl <;> refine ⟨rfl, rfl, ?_⟩ <;> intro p hp <;> simp [dA1, dA2] at hp <;> subst hp <;>
      simp [reservedNames, plit]
  · rw [tD_before, tD_after]; simp [EachCase.word, dA1, dA2]
  · rw [tD_before, tD_after]; simp [EachCase.word, dA1, dA2, hf, hd]

theorem lookup_of_zip (P : (String × Value) → OperandDecl → Prop) (o : OperandDecl) :
    ∀ (vs : List (String × Value)) (os : List OperandDecl), vs.map (·.1) = os.map (·.name) →
      (os.map (·.name)).Nodup → (∀ q ∈ vs.zip os, P q.1 q.2) → o ∈ os →
      ∃ v, vs.lookup o.name = some v ∧ P (o.name, v) o
  | [], os, hm, _, _, ho => by
    cases os with
    | nil => simp at ho
    | cons _ _ => simp at hm
  | (n, v) :: vs, [], hm, _, _, ho => by simp at ho
  | (n, v) :: vs, o' :: os, hm, hnd, hp, ho => by
    simp only [List.map_cons, List.cons.injEq] at hm
    obtain ⟨hn, hm⟩ := hm
    simp only [List.map_cons, List.nodup_cons] at hnd
    by_cases heq : o' = o
    · subst heq
      refine ⟨v, by simp [List.lookup, hn], ?_⟩
      have := hp ((n, v), o') (by simp)
      simp only at this; rw [← hn]; exact this
    · have ho' : o ∈ os := by
        rcases List.mem_cons.mp ho with h | h
        · exact absurd h.symm heq
        · exact h
      have hne : o.name ≠ n := by
        intro h; apply hnd.1; rw [hn] at h; rw [← h]; exact List.mem_map_of_mem ho'
      obtain ⟨w, hw, hpw⟩ := lookup_of_zip P o vs os hm hnd.2 (fun q hq => hp q (by simp [hq])) ho'
      refine ⟨w, ?_, hpw⟩
      have : (o.name == n) = false := by simpa using hne
      simp [List.lookup, this, hw]

theorem valid_known_not_nullable (k : KindDecl) (f : Fact) (hv : f.valid k = true)
    (hnd : (k.operands.map (·.name)).Nodup) (o : OperandDecl) (ho : o ∈ k.operands) (hnull : o.nullable = false)
    (hres : o.name ∉ reservedNames) (hk : f.status = .known) : f.getV o.name ≠ none := by
  unfold Fact.valid at hv
  simp only [Bool.and_eq_true, beq_iff_eq] at hv
  obtain ⟨⟨⟨-, -⟩, hmap⟩, hall⟩ := hv
  have hall' : ∀ q ∈ f.values.zip k.operands,
      (q.2.admits q.1.2 && (f.status != .known || q.2.nullable || q.1.2 != .null) &&
        (f.status == .known || q.2.sort != .value || q.1.2 == .null)) = true := by
    intro q hq; have := List.all_eq_true.mp hall q hq; simpa using this
  obtain ⟨v, hlk, hpv⟩ := lookup_of_zip (fun q o => (o.admits q.2 && (f.status != .known || o.nullable || q.2 != .null) &&
        (f.status == .known || o.sort != .value || q.2 == .null)) = true) o f.values k.operands hmap hnd hall' ho
  simp only [hk, hnull, Bool.and_eq_true] at hpv
  have hvn : v ≠ .null := by
    intro h; subst h; simp at hpv
  have hf : o.name ∉ fixedNames := by have := reserved_not_fixed hres; simpa using this
  unfold Fact.getV
  rw [ite_eq_right (by simpa using hf)]
  simp only [Fact.value?, hlk, Option.bind_some]
  cases v <;> simp [Value.render] at hvn ⊢

theorem valid_not_known_value_null (k : KindDecl) (f : Fact) (hv : f.valid k = true)
    (hnd : (k.operands.map (·.name)).Nodup) (o : OperandDecl) (ho : o ∈ k.operands) (hsort : o.sort = .value)
    (hk : f.status ≠ .known) : f.value? o.name = some .null := by
  unfold Fact.valid at hv
  simp only [Bool.and_eq_true, beq_iff_eq] at hv
  obtain ⟨⟨⟨-, -⟩, hmap⟩, hall⟩ := hv
  have hall' : ∀ q ∈ f.values.zip k.operands,
      (q.2.admits q.1.2 && (f.status != .known || q.2.nullable || q.1.2 != .null) &&
        (f.status == .known || q.2.sort != .value || q.1.2 == .null)) = true := by
    intro q hq; have := List.all_eq_true.mp hall q hq; simpa using this
  obtain ⟨v, hlk, hpv⟩ := lookup_of_zip (fun q o => (o.admits q.2 && (f.status != .known || o.nullable || q.2 != .null) &&
        (f.status == .known || o.sort != .value || q.2 == .null)) = true) o f.values k.operands hmap hnd hall' ho
  have hk' : (f.status == .known) = false := by simpa using hk
  simp only [hk', hsort, Bool.and_eq_true] at hpv
  have : v = .null := by simpa using hpv.2
  subst this; exact hlk

theorem grows_null_fixed {cs : List CountSpec} {m m' : Fact} (h : Grows cs m m') {n : String}
    (hn : m.value? n = some .null) : m'.value? n = m.value? n := by
  rcases h.2.2.2.2.2.2.2.2 n with h | ⟨c, -, -, -, a, b, ha, -, -⟩
  · exact h
  · rw [hn] at ha; cases ha

def AgreeOn (ns : List String) (f f' : Fact) : Prop := ∀ n ∈ ns, f.getV n = f'.getV n

theorem length_le_one_of_pairwise {α : Type} {R : α → α → Prop} {l : List α} (hp : l.Pairwise R)
    (hn : ∀ a ∈ l, ∀ b ∈ l, ¬ R a b) : l.length ≤ 1 := by
  match l, hp with
  | [], _ => simp
  | [_], _ => simp
  | a :: b :: _, hp =>
    exfalso
    have := List.pairwise_cons.mp hp
    exact hn a (by simp) b (by simp) (this.1 b (by simp))

theorem groupSetV_agreeC2 (relation : Relation) (vk : List IdentityKey) :
    ∀ g ∈ (groupSetV relation vk keepAllPolicy).groups,
      g.members.facts.Sublist relation.facts ∧
      ∀ f ∈ g.members.facts, ∀ f' ∈ g.members.facts, AgreeOn (vk.map (·.field.name)) f f' := by
  intro g hg
  unfold groupSetV at hg
  simp only [List.mem_filterMap] at hg
  obtain ⟨v, -, hv⟩ := hg
  rw [Option.map_eq_some_iff] at hv
  obtain ⟨rep, -, rfl⟩ := hv
  simp only [keepAllPolicy]
  refine ⟨List.filter_sublist, ?_⟩
  intro f hf f' hf' n hn
  simp only [List.mem_filter, beq_iff_eq] at hf hf'
  have h := hf.2.trans hf'.2.symm
  simp only [List.mem_map] at hn
  obtain ⟨ik, hik, rfl⟩ := hn
  exact (List.map_inj_left.mp h) ik hik

theorem outerGroups_agreeC2 (relation : Relation) (keys : List IdentityKey) (expects : List Expected) :
    ∀ g ∈ outerGroups relation keys expects, g.members.Sublist relation.facts ∧
      ∀ f ∈ g.members, ∀ f' ∈ g.members, AgreeOn ((valueKeys keys expects).map (·.field.name)) f f' := by
  intro g hg
  unfold outerGroups at hg
  split at hg
  · rename_i hvk
    simp at hg; subst hg
    refine ⟨List.Sublist.refl _, ?_⟩
    intro f _ f' _ n hn; rw [hvk] at hn; simp at hn
  · simp only [List.mem_map] at hg
    obtain ⟨g0, hg0, rfl⟩ := hg
    exact groupSetV_agreeC2 relation _ g0 hg0

theorem groupsOf_agreeC2 (relation : Relation) (keys : List IdentityKey) (expects : List Expected) :
    ∀ g ∈ groupsOf relation keys expects, g.members.Sublist relation.facts ∧
      ∀ f ∈ g.members, ∀ f' ∈ g.members, AgreeOn (keys.map (·.field.name)) f f' := by
  intro g hg
  unfold groupsOf at hg
  split at hg
  · rename_i hsk
    obtain ⟨hsub, hag⟩ := outerGroups_agreeC2 relation keys expects g hg
    refine ⟨hsub, ?_⟩
    intro f hf f' hf' n hn
    simp only [List.mem_map] at hn
    obtain ⟨ik, hik, rfl⟩ := hn
    by_cases hs : isStampField expects ik.field.name = true
    · exfalso
      have : ik.field.name ∈ stampKeys keys expects := by
        unfold stampKeys; simp only [List.mem_map, List.mem_filter]; exact ⟨ik, ⟨hik, hs⟩, rfl⟩
      rw [hsk] at this; simp at this
    · apply hag f hf f' hf'
      simp only [List.mem_map]
      refine ⟨ik, ?_, rfl⟩
      unfold valueKeys; simp only [List.mem_filter]; exact ⟨hik, by simpa using hs⟩
  · rename_i fs hsk
    simp only [List.mem_flatMap] at hg
    obtain ⟨o, ho, hg⟩ := hg
    obtain ⟨hsub, hag⟩ := outerGroups_agreeC2 relation keys expects o ho
    unfold innerGroups at hg
    simp only [List.mem_map] at hg
    obtain ⟨t, -, rfl⟩ := hg
    refine ⟨(List.filter_sublist).trans hsub, ?_⟩
    intro f hf f' hf' n hn
    simp only [List.mem_filter, beq_iff_eq] at hf hf'
    simp only [List.mem_map] at hn
    obtain ⟨ik, hik, rfl⟩ := hn
    by_cases hs : isStampField expects ik.field.name = true
    · have hin : ik.field.name ∈ stampKeys keys expects := by
        unfold stampKeys; simp only [List.mem_map, List.mem_filter]; exact ⟨ik, ⟨hik, hs⟩, rfl⟩
      have h := hf.2.trans hf'.2.symm
      exact (List.map_inj_left.mp h) _ hin
    · apply hag f hf.1 f' hf'.1
      simp only [List.mem_map]
      refine ⟨ik, ?_, rfl⟩
      unfold valueKeys; simp only [List.mem_filter]; exact ⟨hik, by simpa using hs⟩

theorem groups_one_member (relation : Relation) (keys : List IdentityKey) (expects : List Expected) (k : KindDecl)
    (hkey : ∀ o ∈ k.operands, o.sort = .identity → ∃ ik ∈ keys, ik.field.name = o.name)
    (hdist : relation.facts.Pairwise
      (fun f f' => ∃ o ∈ k.operands, o.sort = .identity ∧ f.getV o.name ≠ f'.getV o.name)) :
    ∀ g ∈ groupsOf relation keys expects, g.members.length ≤ 1 := by
  intro g hg
  obtain ⟨hsub, hag⟩ := groupsOf_agreeC2 relation keys expects g hg
  apply length_le_one_of_pairwise (hdist.sublist hsub)
  rintro f hf f' hf' ⟨o, ho, hs, hne⟩
  obtain ⟨ik, hik, hn⟩ := hkey o ho hs
  apply hne
  rw [← hn]
  exact hag f hf f' hf' _ (List.mem_map_of_mem hik)

end Assure.Ops
