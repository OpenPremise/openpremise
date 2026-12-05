import grammar.Ops

/-! The reference model's named form for a decision for each group of a key: definitions and their statements,
added beside the operator model (grammar/Ops.lean) and changing nothing in it. The form is a grouping followed by the
first-match search of ORDERED_DECIDE (`decideRows`), and `decideEach_is_compose` says so. The grouping reads a key
through the second read of a fact (the one the predicate test uses), so that a value operand is a key; the landed
`groupSet` is not changed, and on keys of the six fixed names the two groupings are one (`groupSetV_fixed`). What
admits the form in a row (the operator's place in the closed list, the load's rules on its tables, stamps and expected
entries, the order and the depth of a rule set) is not here. Every statement here is of the form where the run read
no relation whole and empty: where it read one, an expected entry of that row is set aside and a group with no member
every agreeing entry of which is so is known with the no-case word (grammar/OpsFoldPart.lean, `eachCaseE`, and
`decideEachE_nil`, which gives `decideEach` back where no row is so). So an expected entry no member matches is
missing input only where its row did not read its relation whole and empty (`eachCaseE_missing`). -/

namespace Assure.Ops

open Assure.Vocab

/-! ## The first-match search -/

/-- `firingRow facts rows`: the first row of the table, in rule order, whose `fires` over the facts is not `no`. -/
def firingRow (facts : List Fact) : List PrecedenceRow → Option PrecedenceRow
  | [] => none
  | row :: rest =>
    match row.fires facts with
    | .no => firingRow facts rest
    | _ => some row

/-! ## The groups -/

/-- An entry of a fold's expected list: the rule id of a row that emits the relation's kind, with that row's whole
stamp, each stamp field with its literal. -/
structure Expected where
  rule_id : String
  stamp : List (String × String)
  deriving DecidableEq, Repr

/-- A field is a stamp field of the relation's kind where an entry of the expected list stamps it. -/
def isStampField (expects : List Expected) (n : String) : Bool :=
  expects.any (fun e => (e.stamp.lookup n).isSome)

/-- The grouping of the new form: `groupSet` with `Fact.getV` in the place of `Fact.get`. A key value that is null, or
a name the fact does not carry, reads `none`, so the facts with a null key form one group of their own, whose key
capture is not present. -/
def groupSetV (relation : Relation) (keys : List IdentityKey) (duplicates : DuplicatePolicy) : Groups :=
  let k := fun (f : Fact) => keys.map (fun ik => f.getV ik.field.name)
  ⟨(firstKeys k relation.facts).filterMap (fun v =>
    let ms := relation.facts.filter (fun f => k f == v)
    ms.head?.map (fun rep =>
      ⟨keys.map (fun ik => rep.capture ik.field),
       ⟨match duplicates.policy with
        | .keepAll => ms
        | .collapseKeepFirst => collapseKeepFirst ms, relation.order⟩⟩))⟩

/-- The policy that keeps every duplicate, with its provenance. -/
def keepAllPolicy : DuplicatePolicy := ⟨.keepAll, .kept⟩

/-- The distinct elements of a list, in the order each first occurs. -/
def firstOccurrences {α : Type} [BEq α] (xs : List α) : List α :=
  xs.foldl (fun acc x => if acc.contains x then acc else acc ++ [x]) []

/-- An entry's literals on the given stamp fields, in their order (the empty string for a field it does not stamp). -/
def Expected.tuple (e : Expected) (fields : List String) : List String :=
  fields.map (fun s => (e.stamp.lookup s).getD "")

/-- One group of the new form: its key (the captures of the key's fields that are no stamp fields, then a present
capture of each stamp field the row keys on, with its literal), the literal of each stamp field the row keys on, the
first member of its outer group where the row keys on a field that is no stamp field, and its members in member
order. -/
structure EachGroup where
  key : List Capture
  stamp : List (String × String)
  outer : Option Fact
  members : List Fact
  deriving DecidableEq, Repr

/-- The key's fields that are no stamp fields, in the key's order. -/
def valueKeys (keys : List IdentityKey) (expects : List Expected) : List IdentityKey :=
  keys.filter (fun ik => !isStampField expects ik.field.name)

/-- The stamp fields the row keys on, in the key's order. -/
def stampKeys (keys : List IdentityKey) (expects : List Expected) : List String :=
  (keys.filter (fun ik => isStampField expects ik.field.name)).map (·.field.name)

/-- The outer groups: one group of the whole relation, even over no facts, where the key has no field that is no stamp
field; else `groupSetV` on those fields, duplicates kept, each with its first member. -/
def outerGroups (relation : Relation) (keys : List IdentityKey) (expects : List Expected) : List EachGroup :=
  match valueKeys keys expects with
  | [] => [⟨[], [], none, relation.facts⟩]
  | vk => (groupSetV relation vk keepAllPolicy).groups.map (fun g => ⟨g.key, [], g.members.facts.head?, g.members.facts⟩)

/-- Within an outer group, one group for every value the stamps of the expected list take on the stamp fields the row
keys on, in the list's order, whether or not a member falls in it. -/
def innerGroups (fields : List String) (expects : List Expected) (o : EachGroup) : List EachGroup :=
  (firstOccurrences (expects.map (·.tuple fields))).map (fun t =>
    ⟨o.key ++ (fields.zip t).map (fun p => ⟨⟨p.1⟩, p.2, .present⟩), fields.zip t, o.outer,
     o.members.filter (fun m => fields.map m.getV == t.map some)⟩)

/-- `groupsOf relation keys expects`: the groups of the form, in its one order: the outer groups, each followed in place by
its inner groups where the row keys on stamp fields. -/
def groupsOf (relation : Relation) (keys : List IdentityKey) (expects : List Expected) : List EachGroup :=
  match stampKeys keys expects with
  | [] => outerGroups relation keys expects
  | fs => (outerGroups relation keys expects).flatMap (innerGroups fs expects)

/-! ## The answer -/

/-- A group's key has a null value: one of its captures is not present. -/
def EachGroup.nullKey (g : EachGroup) : Bool :=
  g.key.any (fun c => c.presence != .present)

/-- An entry agrees with a group's key: on every stamp field the row keys on, the entry's literal is the group's. -/
def Expected.agrees (e : Expected) (g : EachGroup) : Bool :=
  g.stamp.all (fun p => e.stamp.lookup p.1 == some p.2)

/-- A member matches an entry where its stamp fields equal the entry's, whether or not the member is known. -/
def Expected.matchedBy (e : Expected) (m : Fact) : Bool :=
  e.stamp.all (fun p => m.getV p.1 == some p.2)

/-- The first entry of the expected list, in its order, that agrees with the group's key and that no member matches. -/
def firstUnmatched (expects : List Expected) (g : EachGroup) : Option Expected :=
  expects.find? (fun e => e.agrees g && !g.members.any e.matchedBy)

/-- The member an answer rests on: the first known member, in member order, that meets the row. -/
def restsOn (row : PrecedenceRow) (members : List Fact) : Option Fact :=
  members.find? (fun m => m.status == .known && allHold row.when m == .yes)

/-- Which of the form's four cases a group's answer is, the first that applies. -/
inductive EachCase where
  | nullKey
  | missing (e : Expected)
  | known (row : PrecedenceRow) (m : Fact)
  | notKnown
  deriving DecidableEq, Repr

/-- The case of a group: a null key value; an agreeing entry no member matches; the firing row met by a known member;
otherwise. -/
def eachCase (table : PrecedenceTable) (expects : List Expected) (g : EachGroup) : EachCase :=
  if g.nullKey then .nullKey
  else
    match firstUnmatched expects g with
    | some e => .missing e
    | none =>
      match firingRow g.members table.rows with
      | some r =>
        match restsOn r g.members with
        | some m => .known r m
        | none => .notKnown
      | none => .notKnown

/-- The answer's id: the rule id, a colon and a fixed letter: `m`, a colon and the first member's id for a group
with a member; `e`, each stamp literal the row keys on after a colon, then a colon and the outer group's first member's
id where the row keys on a field that is no stamp field, for a group with no member. -/
def answerId (rule_id : String) (g : EachGroup) : String :=
  match g.members.head? with
  | some m => rule_id ++ ":m:" ++ m.id
  | none => rule_id ++ ":e" ++ String.join (g.stamp.map (fun p => ":" ++ p.2)) ++
      (match g.outer with
       | some o => ":" ++ o.id
       | none => "")

/-- The key's fields an answer copies: those that are no stamp fields and no reserved names (the six fixed names and
`evidence`). -/
def copiedKeys (keys : List IdentityKey) (expects : List Expected) : List String :=
  (valueKeys keys expects).map (·.field.name) |>.filter (fun n => !reservedNames.contains n)

/-- The stamp's entries as values: each literal entry with its literal. -/
def stampValues (stamp : FieldMap) : List (String × Value) :=
  stamp.entries.filterMap (fun e => e.literal.map (fun l => (e.out.name, .str l)))

/-- An answer's `word`: the firing row's `reason_ref` where the answer is known, else null. -/
def EachCase.word : EachCase → Value
  | .known r _ => (r.reason_ref.map Value.str).getD .null
  | _ => .null

/-- An answer's note `missing`: the first unmatched entry's rule id, else null. -/
def EachCase.note : EachCase → Value
  | .missing e => .str e.rule_id
  | _ => .null

/-- The answer for one group, every field. -/
def answerOf (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (g : EachGroup) : Fact :=
  let c := eachCase table expects g
  { id := answerId row.rule_id g, kind := row.emit,
    status := match c with
      | .known _ _ => .known
      | _ => .uncertain,
    reason := match c with
      | .known _ _ => none
      | .nullKey => some .missingInput
      | .missing _ => some .missingInput
      | .notKnown => some row.unknown,
    certificate := none, evidence := g.members.map (fun m => ⟨m.id⟩), producer := "evaluator",
    values := (copiedKeys keys expects).map (fun n => (n, (g.outer.bind (·.value? n)).getD .null)) ++
      stampValues stamp ++ [("word", c.word), ("missing", c.note)] }

/-- The one fact a row over its cap writes. -/
def overCapFact (row : Row) (keys : List IdentityKey) (stamp : FieldMap) (expects : List Expected) : Fact :=
  { id := row.rule_id ++ ":b", kind := row.emit, status := .uncertain, reason := some .boundExhausted,
    certificate := none, evidence := [], producer := "evaluator",
    values := (copiedKeys keys expects).map (fun n => (n, .null)) ++ stampValues stamp ++
      [("word", .null), ("missing", .null)] }

/-- `decideEach relation keys table stamp expects cap`, at the row that names it: one answer for each group, in the
groups' order, where the groups are at most `cap`; else the one over-cap fact and nothing else. -/
def decideEach (row : Row) (relation : Relation) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (cap : Nat) : Relation :=
  let gs := groupsOf relation keys expects
  ⟨if gs.length ≤ cap then gs.map (answerOf row keys table stamp expects) else [overCapFact row keys stamp expects],
   relation.order⟩

/-- A table the entry admits for this form: every row's outcome is `selection` with a `reason_ref`; no predicate names
one of the reserved names (the six fixed fields among them); a `cmp` predicate has its order and a
bound (`Predicate.bound?`). `known_rests_on_known` and `no_breach_from_null` use only its clause on predicates. -/
def EachTableAdmits (table : PrecedenceTable) : Prop :=
  ∀ r ∈ table.rows, r.outcome = .selection ∧ r.reason_ref.isSome ∧
    ∀ p ∈ r.«when», p.field.name ∉ reservedNames ∧ (p.kind = .cmp → p.op.isSome ∧ p.bound?.isSome)

/-- No predicate of the table names a note of the kind. -/
def NoNoteRead (k : KindDecl) (table : PrecedenceTable) : Prop :=
  ∀ r ∈ table.rows, ∀ p ∈ r.«when», ∀ o ∈ k.operands, o.name = p.field.name → o.sort ≠ .note

/-- A name is an identity operand of the kind. -/
def KindDecl.identityOperand (k : KindDecl) (n : String) : Prop :=
  ∃ o ∈ k.operands, o.name = n ∧ o.sort = .identity

/-! ## The laws of the form -/

/-- A conjunction that reads yes reads yes on each of its predicates. -/
theorem allHold_yes {ps : List Predicate} {f : Fact} (h : allHold ps f = .yes) : ∀ p ∈ ps, p.holds f = .yes := by
  intro p hp
  unfold allHold at h
  split at h
  · cases h
  · split at h
    · rename_i _ hall
      have := List.all_eq_true.mp hall p hp
      simpa using this
    · cases h

/-- A conjunction that reads no has a predicate that reads no. -/
theorem allHold_no {ps : List Predicate} {f : Fact} (h : allHold ps f = .no) : ∃ p ∈ ps, p.holds f = .no := by
  unfold allHold at h
  split at h
  · rename_i hany
    obtain ⟨p, hp, hpn⟩ := List.any_eq_true.mp hany
    exact ⟨p, hp, by simpa using hpn⟩
  · split at h <;> cases h

/-- A row that does not fire reads no on every fact. -/
theorem fires_no {row : PrecedenceRow} {facts : List Fact} (h : row.fires facts = .no) :
    ∀ m ∈ facts, allHold row.«when» m = .no := by
  intro m hm
  unfold PrecedenceRow.fires at h
  split at h
  · cases h
  · split at h
    · cases h
    · rename_i _ hnot
      simp only [Bool.not_eq_true, List.any_eq_false, bne_iff_ne, ne_eq, Decidable.not_not] at hnot
      exact hnot m hm

/-- A row some fact meets fires yes. -/
theorem fires_yes_of_mem {row : PrecedenceRow} {facts : List Fact} {m : Fact} (hm : m ∈ facts)
    (h : allHold row.«when» m = .yes) : row.fires facts = .yes := by
  unfold PrecedenceRow.fires
  have : facts.any (fun f => allHold row.«when» f == .yes) = true := List.any_eq_true.mpr ⟨m, hm, by simp [h]⟩
  simp [this]

/-- The row `firingRow` gives is at an index of the table, does not read no, and every row at an earlier index reads
no. -/
theorem firingRow_index (facts : List Fact) : ∀ (rows : List PrecedenceRow) (r : PrecedenceRow),
    firingRow facts rows = some r → ∃ i : Nat, rows[i]? = some r ∧ r.fires facts ≠ Tri.no ∧
      ∀ j : Nat, j < i → ∀ r' : PrecedenceRow, rows[j]? = some r' → r'.fires facts = Tri.no
  | [], r, h => by simp [firingRow] at h
  | row :: rest, r, h => by
    unfold firingRow at h
    cases hf : row.fires facts with
    | no =>
      rw [hf] at h
      obtain ⟨i, hi, hr, hbefore⟩ := firingRow_index facts rest r h
      refine ⟨i + 1, by simp only [List.getElem?_cons_succ]; exact hi, hr, ?_⟩
      intro j hj r' hr'
      cases j with
      | zero =>
        simp only [List.getElem?_cons_zero, Option.some.injEq] at hr'
        rw [← hr']; exact hf
      | succ j => exact hbefore j (by omega) r' (by simpa using hr')
    | yes =>
      rw [hf] at h
      cases h
      refine ⟨0, by simp, by rw [hf]; simp, ?_⟩
      intro j hj; omega
    | unknown =>
      rw [hf] at h
      cases h
      refine ⟨0, by simp, by rw [hf]; simp, ?_⟩
      intro j hj; omega

/-- **`decideRows` is `firingRow` followed by its three cases** -/
theorem decideRows_is_firingRow (facts : List Fact) : ∀ rows : List PrecedenceRow,
    decideRows facts rows =
      match firingRow facts rows with
      | none => withheldFor "unread" none
      | some r =>
        match r.fires facts with
        | .yes => r.decide (r.witness facts)
        | _ => withheldFor (r.reason_ref.getD "unread") none
  | [] => rfl
  | row :: rest => by
    unfold decideRows firingRow
    cases h : row.fires facts with
    | yes => simp [h]
    | unknown => simp [h]
    | no => simp only; exact decideRows_is_firingRow facts rest

/-- The member an answer rests on is a known member that meets the row, the first in member order. -/
theorem restsOn_spec {row : PrecedenceRow} {ms : List Fact} {m : Fact} (h : restsOn row ms = some m) :
    m ∈ ms ∧ m.status = .known ∧ allHold row.«when» m = .yes ∧
      ∃ l₁ l₂, ms = l₁ ++ m :: l₂ ∧ ∀ m' ∈ l₁, ¬ (m'.status = .known ∧ allHold row.«when» m' = .yes) := by
  unfold restsOn at h
  obtain ⟨hp, l₁, l₂, heq, hpre⟩ := List.find?_eq_some_iff_append.mp h
  simp only [Bool.and_eq_true, beq_iff_eq] at hp
  refine ⟨by rw [heq]; simp, hp.1, hp.2, l₁, l₂, heq, ?_⟩
  intro m' hm' hk
  have := hpre m' hm'
  simp [hk.1, hk.2] at this

/-- There is a member to rest on exactly when some known member meets the row. -/
theorem restsOn_isSome_iff (row : PrecedenceRow) (ms : List Fact) :
    (restsOn row ms).isSome ↔ ∃ m ∈ ms, m.status = .known ∧ allHold row.«when» m = .yes := by
  unfold restsOn
  rw [List.find?_isSome]
  simp

/-- The second read is the landed read on the six fixed names (from `get_fixed`). -/
theorem getV_fixed (f : Fact) (n : String) (h : n ∈ ["id", "kind", "status", "reason", "certificate", "producer"]) :
    f.getV n = f.get n :=
  get_fixed f n h

/-- **The new form's grouping is the landed `groupSet` on keys of the six fixed names.** -/
theorem groupSetV_fixed (relation : Relation) (keys : List IdentityKey) (duplicates : DuplicatePolicy)
    (h : ∀ ik ∈ keys, ik.field.name ∈ ["id", "kind", "status", "reason", "certificate", "producer"]) :
    groupSetV relation keys duplicates = groupSet relation keys duplicates := by
  have hk : ∀ f : Fact, keys.map (fun ik => f.getV ik.field.name) = keys.map (fun ik => f.get ik.field.name) :=
    fun f => List.map_congr_left (fun ik hik => getV_fixed f ik.field.name (h ik hik))
  simp only [groupSetV, groupSet, hk]
  rfl

/-- A predicate the form admits reads unknown where the fact's value of its field is null or the fact carries no
such name (from `holds_value_operand`, `cmp_reads_int_order` and `type_unknown`). -/
theorem holds_unknown_of_null (p : Predicate) (f : Fact) (hn : p.field.name ∉ reservedNames)
    (hc : p.kind = .cmp → p.op.isSome ∧ p.bound?.isSome)
    (hnull : f.value? p.field.name = none ∨ f.value? p.field.name = some .null) : p.holds f = .unknown := by
  cases hkind : p.kind with
  | literal => exact ((holds_value_operand p f hn (Or.inl hkind)).1).mpr hnull
  | member => exact ((holds_value_operand p f hn (Or.inr hkind)).1).mpr hnull
  | «type» => exact type_unknown p f hkind
  | cmp =>
    obtain ⟨ho, hb⟩ := hc hkind
    obtain ⟨o, ho⟩ := Option.isSome_iff_exists.mp ho
    obtain ⟨b, hb⟩ := Option.isSome_iff_exists.mp hb
    have := cmp_reads_int_order p f o b hkind ho hb
    rcases hnull with h | h
    · exact this.2.1 h
    · exact this.2.2 h

/-- A pair a lookup finds is one of the pairs. -/
theorem lookup_some_mem : ∀ (vs : List (String × Value)) (n : String) (v : Value), vs.lookup n = some v → (n, v) ∈ vs
  | [], _, _, h => by simp [List.lookup] at h
  | (m, w) :: vs, n, v, h => by
    simp only [List.lookup] at h
    split at h
    · rename_i he
      cases h
      have : n = m := by simpa using he
      subst this
      exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (lookup_some_mem vs n v h)

/-- An admitted fact carries exactly the names its kind declares, in their order (from the read's check). -/
theorem valid_names (k : KindDecl) (f : Fact) (h : f.valid k = true) :
    f.values.map (·.1) = k.operands.map (·.name) := by
  simp only [Fact.valid, Bool.and_eq_true, beq_iff_eq] at h
  exact h.1.2

/-- On a member the entry admits under declarations that are well formed, and that is not known, a predicate the form
admits that reads no is on an identity operand of the member's kind, where the table reads no note of that kind (from
`gap_values_null`). -/
theorem no_on_gap_is_identity (decls : List KindDecl) (k : KindDecl) (m : Fact) (p : Predicate)
    (hwf : DeclsWellFormed decls) (hadm : kindOf decls m = some k ∧ m.valid k = true) (hs : m.status ≠ .known)
    (hn : p.field.name ∉ reservedNames) (hc : p.kind = .cmp → p.op.isSome ∧ p.bound?.isSome)
    (hnote : ∀ o ∈ k.operands, o.name = p.field.name → o.sort ≠ .note) (hno : p.holds m = .no) :
    k.identityOperand p.field.name := by
  apply Classical.byContradiction
  intro hid
  have hval : ∀ o ∈ k.operands, o.name = p.field.name → o.sort = .value := by
    intro o ho hon
    have h1 : o.sort ≠ .identity := fun e => hid ⟨o, ho, hon, e⟩
    have h2 := hnote o ho hon
    cases hsort : o.sort <;> simp_all
  have hnull : m.value? p.field.name = none ∨ m.value? p.field.name = some .null := by
    cases hv : m.value? p.field.name with
    | none => exact Or.inl rfl
    | some v =>
      right
      have hmem : (p.field.name, v) ∈ m.values := lookup_some_mem m.values p.field.name v hv
      have hin : p.field.name ∈ k.operands.map (·.name) := by
        rw [← valid_names k m hadm.2]
        exact List.mem_map.mpr ⟨(p.field.name, v), hmem, rfl⟩
      obtain ⟨o, ho, hon⟩ := List.mem_map.mp hin
      rw [gap_values_null decls m k hwf hadm hs p.field.name v hmem ⟨o, ho, hon, hval o ho hon⟩]
  rw [holds_unknown_of_null p m hn hc hnull] at hno
  cases hno

/-- The answer's case is known exactly where the form's third case applies. -/
theorem eachCase_known_iff (table : PrecedenceTable) (expects : List Expected) (g : EachGroup) (r : PrecedenceRow)
    (m : Fact) : eachCase table expects g = .known r m ↔
      g.nullKey = false ∧ firstUnmatched expects g = none ∧ firingRow g.members table.rows = some r ∧
        restsOn r g.members = some m := by
  unfold eachCase
  constructor
  · intro h
    split at h
    · cases h
    · rename_i hnk
      split at h
      · cases h
      · rename_i hfu
        split at h
        · rename_i r' hfr
          split at h
          · rename_i m' hro
            cases h
            exact ⟨by simpa using hnk, hfu, hfr, hro⟩
          · cases h
        · cases h
  · rintro ⟨hnk, hfu, hfr, hro⟩
    simp [hnk, hfu, hfr, hro]

/-- The answer is known exactly where its case is known. -/
theorem answer_known_iff (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (g : EachGroup) :
    (answerOf row keys table stamp expects g).status = .known ↔
      ∃ r m, eachCase table expects g = .known r m := by
  unfold answerOf
  simp only
  cases eachCase table expects g <;> simp

/-- A lookup past a prefix that does not hold the name. -/
theorem lookup_append_right (xs ys : List (String × Value)) (n : String) (h : n ∉ xs.map (·.1)) :
    (xs ++ ys).lookup n = ys.lookup n := by
  induction xs with
  | nil => rfl
  | cons x xs ih =>
    simp only [List.map_cons, List.mem_cons, not_or] at h
    simp only [List.cons_append, List.lookup]
    have : (n == x.1) = false := by simp [h.1]
    rw [this]
    exact ih h.2

/-- The names an answer carries before its `word` and its note. -/
def answerLeadNames (keys : List IdentityKey) (stamp : FieldMap) (expects : List Expected) : List String :=
  copiedKeys keys expects ++ (stampValues stamp).map (·.1)

/-- The answer kind's operands are distinct where they must be: no copied key or stamp field is named `word` or
`missing`. -/
def AnswerNamesDistinct (keys : List IdentityKey) (stamp : FieldMap) (expects : List Expected) : Prop :=
  "word" ∉ answerLeadNames keys stamp expects ∧ "missing" ∉ answerLeadNames keys stamp expects

/-- Where no copied key or stamp field is named `word` or `missing`, an answer's `word`, read by its name, is its
case's word. -/
theorem answer_word (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (g : EachGroup) (hd : AnswerNamesDistinct keys stamp expects) :
    (answerOf row keys table stamp expects g).value? "word" = some (eachCase table expects g).word := by
  unfold answerOf Fact.value?
  simp only
  rw [lookup_append_right]
  · simp [List.lookup]
  · simpa [answerLeadNames, List.map_append, Function.comp_def] using hd.1

/-- Where no copied key or stamp field is named `word` or `missing`, an answer's note `missing`, read by its name, is
its case's note. -/
theorem answer_missing (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (g : EachGroup) (hd : AnswerNamesDistinct keys stamp expects) :
    (answerOf row keys table stamp expects g).value? "missing" = some (eachCase table expects g).note := by
  unfold answerOf Fact.value?
  simp only
  rw [lookup_append_right]
  · simp [List.lookup]
  · simpa [answerLeadNames, List.map_append, Function.comp_def] using hd.2

/-- Every entry that agrees with the group's key is matched by a member exactly when there is no first unmatched one. -/
theorem firstUnmatched_none_iff (expects : List Expected) (g : EachGroup) :
    firstUnmatched expects g = none ↔ ∀ e ∈ expects, e.agrees g = true → ∃ m ∈ g.members, e.matchedBy m = true := by
  unfold firstUnmatched
  rw [List.find?_eq_none]
  constructor
  · intro h e he ha
    have := h e he
    have hany : g.members.any e.matchedBy = true := by
      cases hh : g.members.any e.matchedBy
      · simp [ha, hh] at this
      · rfl
    exact List.any_eq_true.mp hany
  · intro h e he
    simp only [Bool.and_eq_true, Bool.not_eq_true', not_and, Bool.not_eq_false]
    intro ha
    obtain ⟨m, hm, hmm⟩ := h e he ha
    exact List.any_eq_true.mpr ⟨m, hm, hmm⟩

/-- A row at an index of the table is a row of the table. -/
theorem row_of_index {rows : List PrecedenceRow} {i : Nat} {r : PrecedenceRow} (h : rows[i]? = some r) : r ∈ rows :=
  List.mem_of_getElem? h

/-- **`known_rests_on_known`**: if the answer of a group `g` is known with word `w`, then there are a row `r` of the
table and a member `m` of `g` with `r.reason_ref = w`, `m.status = known` and `allHold r.when m = yes`; and for every
row `r'` before `r` (by index) and every member `m'` of `g`, `allHold r'.when m' = no`; and where `m'.status` is not
`known`, some predicate of `r'` on an identity operand reads no on `m'`. A sentence about admitted tables: over a table
the form admits, which reads no note of the members' kind, members the entry admits under declarations that are well
formed, and a row none of whose copied keys or stamp fields is named `word` or `missing`. -/
theorem known_rests_on_known (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (g : EachGroup) (w : String) (decls : List KindDecl) (k : KindDecl)
    (hwf : DeclsWellFormed decls) (hadm : ∀ m ∈ g.members, kindOf decls m = some k ∧ m.valid k = true) (htab : EachTableAdmits table)
    (hnote : NoNoteRead k table) (hd : AnswerNamesDistinct keys stamp expects)
    (hk : (answerOf row keys table stamp expects g).status = .known)
    (hw : (answerOf row keys table stamp expects g).value? "word" = some (.str w)) :
    ∃ (i : Nat) (r : PrecedenceRow) (m : Fact), table.rows[i]? = some r ∧ r.reason_ref = some w ∧ m ∈ g.members ∧ m.status = .known ∧
      allHold r.«when» m = .yes ∧
      ∀ j : Nat, j < i → ∀ r' : PrecedenceRow, table.rows[j]? = some r' → ∀ m' ∈ g.members, allHold r'.«when» m' = .no ∧
        (m'.status ≠ .known → ∃ p ∈ r'.«when», k.identityOperand p.field.name ∧ p.holds m' = .no) := by
  obtain ⟨r, m, hc⟩ := (answer_known_iff row keys table stamp expects g).mp hk
  obtain ⟨-, -, hfr, hro⟩ := (eachCase_known_iff table expects g r m).mp hc
  have hword := answer_word row keys table stamp expects g hd
  rw [hw, hc] at hword
  have hrw : r.reason_ref = some w := by
    simp only [EachCase.word] at hword
    cases hr : r.reason_ref with
    | none => rw [hr] at hword; simp at hword
    | some w' => rw [hr] at hword; simp at hword; rw [hword]
  obtain ⟨i, hi, -, hbefore⟩ := firingRow_index g.members table.rows r hfr
  obtain ⟨hm, hmk, hmy, -⟩ := restsOn_spec hro
  refine ⟨i, r, m, hi, hrw, hm, hmk, hmy, ?_⟩
  intro j hj r' hr' m' hm'
  have hno := fires_no (hbefore j hj r' hr') m' hm'
  refine ⟨hno, fun hs => ?_⟩
  obtain ⟨p, hp, hpn⟩ := allHold_no hno
  obtain ⟨-, -, hpreds⟩ := htab r' (row_of_index hr')
  obtain ⟨hn, hcmp⟩ := hpreds p hp
  exact ⟨p, hp, no_on_gap_is_identity decls k m' p hwf (hadm m' hm') hs hn hcmp (hnote r' (row_of_index hr') p hp) hpn,
    hpn⟩

/-- **`decideEach_is_compose`**, for a row none of whose copied keys or stamp fields is named `word` or `missing`: let
`gs = groupsOf relation keys expects`. If `gs` has at most `cap` groups, the output
is one answer for each group of `gs`, in its order. For a group `g` with no null key value and every entry of `expects`
that agrees with its key matched by a member: its answer is known exactly when `firingRow g table = some r`,
`r.fires g = yes` and some member `m` of `g` has `m.status = known` and `allHold r.when m = yes`; and then its word is
`r.reason_ref`, `decideRows g table = r.decide (r.witness g)`, and the member the answer rests on is the first such `m`.
In every other case its answer is uncertain with a null word. -/
theorem decideEach_is_compose (row : Row) (relation : Relation) (keys : List IdentityKey) (table : PrecedenceTable)
    (stamp : FieldMap) (expects : List Expected) (cap : Nat) (hd : AnswerNamesDistinct keys stamp expects) :
    ((groupsOf relation keys expects).length ≤ cap →
      (decideEach row relation keys table stamp expects cap).facts =
        (groupsOf relation keys expects).map (answerOf row keys table stamp expects)) ∧
    ∀ g : EachGroup,
      (g.nullKey = false → (∀ e ∈ expects, e.agrees g = true → ∃ m ∈ g.members, e.matchedBy m = true) →
        (((answerOf row keys table stamp expects g).status = .known ↔
          ∃ r, firingRow g.members table.rows = some r ∧ r.fires g.members = .yes ∧
            ∃ m ∈ g.members, m.status = .known ∧ allHold r.«when» m = .yes) ∧
        ∀ r, firingRow g.members table.rows = some r → (answerOf row keys table stamp expects g).status = .known →
          (answerOf row keys table stamp expects g).value? "word" = some ((r.reason_ref.map Value.str).getD .null) ∧
          decideRows g.members table.rows = r.decide (r.witness g.members) ∧
          ∃ m, restsOn r g.members = some m ∧ m ∈ g.members ∧ m.status = .known ∧ allHold r.«when» m = .yes ∧
            ∃ l₁ l₂, g.members = l₁ ++ m :: l₂ ∧
              ∀ m' ∈ l₁, ¬ (m'.status = .known ∧ allHold r.«when» m' = .yes))) ∧
      ((answerOf row keys table stamp expects g).status = .known →
        g.nullKey = false ∧ ∀ e ∈ expects, e.agrees g = true → ∃ m ∈ g.members, e.matchedBy m = true) ∧
      ((answerOf row keys table stamp expects g).status ≠ .known →
        (answerOf row keys table stamp expects g).status = .uncertain ∧
        (answerOf row keys table stamp expects g).value? "word" = some .null) := by
  refine ⟨fun h => by simp [decideEach, h], fun g => ⟨fun hnk hall => ⟨?_, ?_⟩, ?_, ?_⟩⟩
  · have hfu := (firstUnmatched_none_iff expects g).mpr hall
    rw [answer_known_iff]
    constructor
    · rintro ⟨r, m, hc⟩
      obtain ⟨-, -, hfr, hro⟩ := (eachCase_known_iff table expects g r m).mp hc
      obtain ⟨hm, hmk, hmy, -⟩ := restsOn_spec hro
      exact ⟨r, hfr, fires_yes_of_mem hm hmy, m, hm, hmk, hmy⟩
    · rintro ⟨r, hfr, -, hex⟩
      obtain ⟨m, hro⟩ := Option.isSome_iff_exists.mp ((restsOn_isSome_iff r g.members).mpr hex)
      exact ⟨r, m, (eachCase_known_iff table expects g r m).mpr ⟨hnk, hfu, hfr, hro⟩⟩
  · intro r hfr hk
    obtain ⟨r', m, hc⟩ := (answer_known_iff row keys table stamp expects g).mp hk
    obtain ⟨-, -, hfr', hro⟩ := (eachCase_known_iff table expects g r' m).mp hc
    rw [hfr] at hfr'
    cases hfr'
    obtain ⟨hm, hmk, hmy, hfirst⟩ := restsOn_spec hro
    have hy := fires_yes_of_mem hm hmy
    refine ⟨?_, ?_, m, hro, hm, hmk, hmy, hfirst⟩
    · rw [answer_word row keys table stamp expects g hd, hc]
      rfl
    · rw [decideRows_is_firingRow, hfr]
      simp only [hy]
  · intro hk
    obtain ⟨r, m, hc⟩ := (answer_known_iff row keys table stamp expects g).mp hk
    obtain ⟨hnk, hfu, -, -⟩ := (eachCase_known_iff table expects g r m).mp hc
    exact ⟨hnk, (firstUnmatched_none_iff expects g).mp hfu⟩
  · intro hk
    have hnot : ∀ r m, eachCase table expects g ≠ .known r m := fun r m e =>
      hk ((answer_known_iff row keys table stamp expects g).mpr ⟨r, m, e⟩)
    refine ⟨?_, ?_⟩
    · unfold answerOf
      cases hc : eachCase table expects g with
      | known r m => exact absurd hc (hnot r m)
      | _ => rfl
    · rw [answer_word row keys table stamp expects g hd]
      cases hc : eachCase table expects g with
      | known r m => exact absurd hc (hnot r m)
      | _ => rfl

/-- **`no_breach_from_null`**: for every table the entry admits and every group: if the answer is known, no predicate
of the firing row reads a null value on the known member the answer rests on. -/
theorem no_breach_from_null (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (g : EachGroup) (htab : EachTableAdmits table)
    (hk : (answerOf row keys table stamp expects g).status = .known) :
    ∃ r m, firingRow g.members table.rows = some r ∧ restsOn r g.members = some m ∧
      ∀ p ∈ r.«when», m.value? p.field.name ≠ some .null := by
  obtain ⟨r, m, hc⟩ := (answer_known_iff row keys table stamp expects g).mp hk
  obtain ⟨-, -, hfr, hro⟩ := (eachCase_known_iff table expects g r m).mp hc
  obtain ⟨i, hi, -, -⟩ := firingRow_index g.members table.rows r hfr
  obtain ⟨-, -, hmy, -⟩ := restsOn_spec hro
  refine ⟨r, m, hfr, hro, fun p hp hnull => ?_⟩
  obtain ⟨-, -, hpreds⟩ := htab r (row_of_index hi)
  obtain ⟨hn, hcmp⟩ := hpreds p hp
  have hu := holds_unknown_of_null p m hn hcmp (Or.inr hnull)
  rw [allHold_yes hmy p hp] at hu
  cases hu

/-- Every group of `groupSetV` carries the relation's order. -/
theorem groupSetV_order (relation : Relation) (keys : List IdentityKey) (d : DuplicatePolicy) :
    ∀ g ∈ (groupSetV relation keys d).groups, g.members.order = relation.order := by
  intro g hg
  simp only [groupSetV, List.mem_filterMap, Option.map_eq_some_iff] at hg
  obtain ⟨_, _, _, _, rfl⟩ := hg
  rfl

/-- The first-occurrence list of a constant key over a list that is not empty is that one key. -/
theorem firstKeys_const (fs : List Fact) (hf : fs ≠ []) :
    firstKeys (fun (_ : Fact) => ([] : List (Option String))) fs = [[]] := by
  have step : ∀ (l : List Fact), l.foldl (fun acc (_ : Fact) =>
      if acc.contains ([] : List (Option String)) then acc else acc ++ [[]]) [[]] = [[]] := by
    intro l
    induction l with
    | nil => rfl
    | cons x xs ih => simpa using ih
  cases fs with
  | nil => exact absurd rfl hf
  | cons x xs => simpa [firstKeys] using step xs

/-- A group of the new form as a landed `Group`, its members in the given order. -/
def EachGroup.toGroup (order : RelOrder) (g : EachGroup) : Group := ⟨g.key, ⟨g.members, order⟩⟩

/-- **The groups (1)**: with an empty key there is exactly one group, of the whole relation, over no facts too. -/
theorem groupsOf_empty_key (relation : Relation) (expects : List Expected) :
    groupsOf relation [] expects = [⟨[], [], none, relation.facts⟩] := by
  simp [groupsOf, stampKeys, outerGroups, valueKeys]

/-- **The groups (2), the case added so that the statement is total**: with a key that is not empty and names no stamp
field, over no facts, there is no group. -/
theorem groupsOf_no_facts (relation : Relation) (keys : List IdentityKey) (expects : List Expected)
    (hk : keys ≠ []) (hs : stampKeys keys expects = []) (hf : relation.facts = []) :
    groupsOf relation keys expects = [] := by
  have hv : valueKeys keys expects = keys := by
    unfold stampKeys at hs
    unfold valueKeys
    rw [List.filter_eq_self]
    intro ik hik
    have : ik ∉ keys.filter (fun ik => isStampField expects ik.field.name) := by
      intro hm
      have := List.mem_map_of_mem (f := fun ik : IdentityKey => ik.field.name) hm
      rw [hs] at this
      simp at this
    simp only [List.mem_filter, not_and] at this
    simpa using this hik
  unfold groupsOf outerGroups
  rw [hs, hv]
  cases keys with
  | nil => exact absurd rfl hk
  | cons ik ks => simp [groupSetV, hf, firstKeys]

/-- **The groups (3)**: where the row keys on no stamp field and the relation has a fact, the groups are `groupSetV`'s
on the key, duplicates kept (and so the landed `groupSet`'s on keys of the six fixed names, by `groupSetV_fixed`). -/
theorem groupsOf_no_stamp (relation : Relation) (keys : List IdentityKey) (expects : List Expected)
    (hs : stampKeys keys expects = []) (hf : relation.facts ≠ []) :
    (groupsOf relation keys expects).map (EachGroup.toGroup relation.order) =
      (groupSetV relation keys keepAllPolicy).groups := by
  have hv : valueKeys keys expects = keys := by
    unfold stampKeys at hs
    unfold valueKeys
    rw [List.filter_eq_self]
    intro ik hik
    have : ik ∉ keys.filter (fun ik => isStampField expects ik.field.name) := by
      intro hm
      have := List.mem_map_of_mem (f := fun ik : IdentityKey => ik.field.name) hm
      rw [hs] at this
      simp at this
    simp only [List.mem_filter, not_and] at this
    simpa using this hik
  unfold groupsOf outerGroups
  rw [hs, hv]
  cases keys with
  | nil =>
    simp only [EachGroup.toGroup, List.map_cons, List.map_nil]
    simp only [groupSetV, List.map_nil]
    rw [firstKeys_const relation.facts hf]
    simp [keepAllPolicy]
    cases h : relation.facts with
    | nil => exact absurd h hf
    | cons x xs => simp; exact (List.filter_eq_self.mpr (fun _ _ => rfl)).symm
  | cons ik ks =>
    simp only [List.map_map]
    conv => rhs; rw [← List.map_id (groupSetV relation (ik :: ks) keepAllPolicy).groups]
    apply List.map_congr_left
    intro g hg
    simp only [Function.comp_apply, EachGroup.toGroup, id]
    rw [← groupSetV_order relation (ik :: ks) keepAllPolicy g hg]

/-- **The groups (4)**: with stamp fields in the key, each outer group has one inner group for each value the stamps
of `expects` take on them, in `expects`' order, whether or not a member falls in it. -/
theorem groupsOf_stamp (relation : Relation) (keys : List IdentityKey) (expects : List Expected) (fs : List String)
    (hs : stampKeys keys expects = fs) (hne : fs ≠ []) :
    groupsOf relation keys expects = (outerGroups relation keys expects).flatMap (innerGroups fs expects) ∧
    (groupsOf relation keys expects).length =
      (outerGroups relation keys expects).length * (firstOccurrences (expects.map (·.tuple fs))).length ∧
    ∀ o ∈ outerGroups relation keys expects,
      (innerGroups fs expects o).map (·.stamp) = (firstOccurrences (expects.map (·.tuple fs))).map fs.zip := by
  have hg : groupsOf relation keys expects = (outerGroups relation keys expects).flatMap (innerGroups fs expects) := by
    unfold groupsOf
    rw [hs]
    cases fs with
    | nil => exact absurd rfl hne
    | cons f fs' => rfl
  refine ⟨hg, ?_, ?_⟩
  · rw [hg, List.length_flatMap]
    have : ∀ o, (innerGroups fs expects o).length = (firstOccurrences (expects.map (·.tuple fs))).length := by
      intro o; simp [innerGroups]
    simp only [this, List.map_const', List.sum_replicate_nat]
  · intro o _
    simp [innerGroups, List.map_map, Function.comp_def]

/-- **`expects` (1)**: an answer is known only if every entry of `expects` whose stamp agrees with its group's key is
matched by a member of the group. -/
theorem known_needs_expected (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (g : EachGroup) (hk : (answerOf row keys table stamp expects g).status = .known) :
    ∀ e ∈ expects, e.agrees g = true → ∃ m ∈ g.members, e.matchedBy m = true := by
  obtain ⟨r, m, hc⟩ := (answer_known_iff row keys table stamp expects g).mp hk
  obtain ⟨-, hfu, -, -⟩ := (eachCase_known_iff table expects g r m).mp hc
  exact (firstUnmatched_none_iff expects g).mp hfu

/-- **`expects` (2)**, for a group with no null key value of a row none of whose copied keys or stamp fields is named
`word` or `missing`: where an entry that agrees with the key is matched by no
member, the answer is uncertain `missing_input` and its note `missing` is the first such entry's rule id. -/
theorem unmatched_names_missing (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (g : EachGroup) (e : Expected) (hd : AnswerNamesDistinct keys stamp expects)
    (hnk : g.nullKey = false) (he : firstUnmatched expects g = some e) :
    (answerOf row keys table stamp expects g).status = .uncertain ∧
    (answerOf row keys table stamp expects g).reason = some .missingInput ∧
    (answerOf row keys table stamp expects g).value? "missing" = some (.str e.rule_id) ∧
    e ∈ expects ∧ e.agrees g = true ∧ (∀ m ∈ g.members, e.matchedBy m = false) ∧
    ∃ l₁ l₂, expects = l₁ ++ e :: l₂ ∧ ∀ e' ∈ l₁, e'.agrees g = true → ∃ m ∈ g.members, e'.matchedBy m = true := by
  have hc : eachCase table expects g = .missing e := by
    unfold eachCase; simp [hnk, he]
  obtain ⟨hp, l₁, l₂, heq, hpre⟩ := List.find?_eq_some_iff_append.mp he
  simp only [Bool.and_eq_true, Bool.not_eq_true', List.any_eq_false, Bool.not_eq_true] at hp
  refine ⟨?_, ?_, ?_, by rw [heq]; simp, hp.1, hp.2, l₁, l₂, heq, ?_⟩
  · simp [answerOf, hc]
  · simp [answerOf, hc]
  · rw [answer_missing row keys table stamp expects g hd, hc]; rfl
  · intro e' he' ha
    have := hpre e' he'
    have hany : g.members.any e'.matchedBy = true := by
      cases hh : g.members.any e'.matchedBy
      · simp [ha, hh] at this
      · rfl
    exact List.any_eq_true.mp hany

/-- **The over-cap output**: where the groups are more than `cap`, the output is exactly one fact: uncertain,
`bound_exhausted`, id the rule id with `b`, null key copies, the stamp's literals, a null word and a null note, no
evidence. -/
theorem decideEach_over_cap (row : Row) (relation : Relation) (keys : List IdentityKey) (table : PrecedenceTable)
    (stamp : FieldMap) (expects : List Expected) (cap : Nat) (h : cap < (groupsOf relation keys expects).length) :
    ∃ f, (decideEach row relation keys table stamp expects cap).facts = [f] ∧ f.id = row.rule_id ++ ":b" ∧
      f.status = .uncertain ∧ f.reason = some .boundExhausted ∧ f.evidence = [] ∧ f.certificate = none ∧
      f.values = (copiedKeys keys expects).map (fun n => (n, .null)) ++ stampValues stamp ++
        [("word", .null), ("missing", .null)] := by
  refine ⟨overCapFact row keys stamp expects, ?_, rfl, rfl, rfl, rfl, rfl, rfl⟩
  have : ¬ (groupsOf relation keys expects).length ≤ cap := by omega
  simp [decideEach, this]

/-- The three figures of a fold's domain over its members: known whose word is not the no-case word; known with
the no-case word; not known. -/
def domainFigures (noCase : String) (ms : List Fact) : Nat × Nat × Nat :=
  ((ms.filter (fun m => m.status == .known && m.value? "word" != some (.str noCase))).length,
   (ms.filter (fun m => m.status == .known && m.value? "word" == some (.str noCase))).length,
   (ms.filter (fun m => m.status != .known)).length)

/-- The three figures partition the members. -/
theorem figures_partition (noCase : String) : ∀ l : List Fact,
    (domainFigures noCase l).1 + (domainFigures noCase l).2.1 + (domainFigures noCase l).2.2 = l.length
  | [] => rfl
  | m :: ms => by
    have ih := figures_partition noCase ms
    simp only [domainFigures] at ih ⊢
    simp only [List.filter_cons]
    by_cases hk : m.status = .known <;> by_cases hw : m.value? "word" = some (.str noCase) <;>
      simp [hk, hw] <;> omega

/-- **The figures of a domain**: the three figures of a group's members sum to the length of its answer's evidence. -/
theorem domain_figures_sum (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (g : EachGroup) (noCase : String) :
    (domainFigures noCase g.members).1 + (domainFigures noCase g.members).2.1 + (domainFigures noCase g.members).2.2 =
      (answerOf row keys table stamp expects g).evidence.length := by
  rw [figures_partition]
  simp [answerOf]

/-- The outer group's first member, where a group has one, is a fact of the relation. -/
theorem groupsOf_outer_mem (relation : Relation) (keys : List IdentityKey) (expects : List Expected) :
    ∀ g ∈ groupsOf relation keys expects, ∀ o, g.outer = some o → o ∈ relation.facts := by
  have hout : ∀ g ∈ outerGroups relation keys expects, ∀ o, g.outer = some o → o ∈ relation.facts := by
    intro g hg o ho
    unfold outerGroups at hg
    split at hg
    · simp at hg; rw [hg] at ho; cases ho
    · simp only [List.mem_map] at hg
      obtain ⟨g', hg', rfl⟩ := hg
      simp only [groupSetV, List.mem_filterMap, Option.map_eq_some_iff] at hg'
      obtain ⟨v, -, rep, hrep, rfl⟩ := hg'
      simp only [keepAllPolicy] at ho
      have := List.mem_of_mem_head? ho
      exact (List.mem_filter.mp this).1
  intro g hg o ho
  unfold groupsOf at hg
  split at hg
  · exact hout g hg o ho
  · simp only [List.mem_flatMap] at hg
    obtain ⟨og, hog, hin⟩ := hg
    simp only [innerGroups, List.mem_map] at hin
    obtain ⟨t, -, rfl⟩ := hin
    exact hout og hog o ho

/-- The case of a missing entry names an entry of the expected list. -/
theorem eachCase_missing_mem (table : PrecedenceTable) (expects : List Expected) (g : EachGroup) (e : Expected)
    (h : eachCase table expects g = .missing e) : e ∈ expects := by
  unfold eachCase at h
  split at h
  · cases h
  · split at h
    · rename_i e' he'
      cases h
      exact List.mem_of_find?_eq_some he'
    · split at h
      · split at h <;> cases h
      · cases h

/-- A value carried by name, where the names are the declared operands' in their order and each value is admitted by
its operand, if it is not null, is of the type of the first operand of that name. -/
theorem lookup_admitted_fits (n : String) (v : Value) : ∀ (vs : List (String × Value)) (os : List OperandDecl),
    vs.map (·.1) = os.map (·.name) → (∀ q ∈ vs.zip os, q.2.admits q.1.2 = true) → vs.lookup n = some v →
      v ≠ .null → ∃ o, os.find? (·.name == n) = some o ∧ v.fits o.type = true
  | [], _, _, _, h, _ => by simp at h
  | _ :: _, [], hn, _, _, _ => by simp at hn
  | p :: vs, o :: os, hn, ha, hl, hv => by
    simp only [List.map_cons, List.cons.injEq] at hn
    have hao : o.admits p.2 = true := ha (p, o) (by simp)
    by_cases hp : n = p.1
    · subst hp
      have hpv : p.2 = v := by simpa [List.lookup] using hl
      subst hpv
      refine ⟨o, by simp [hn.1], ?_⟩
      simp only [OperandDecl.admits, Bool.and_eq_true, Bool.or_eq_true, beq_iff_eq] at hao
      rcases hao.2 with h | h
      · exact absurd h hv
      · exact h.1
    · have hl' : vs.lookup n = some v := by
        have : (n == p.1) = false := by simpa using hp
        simpa [List.lookup, this] using hl
      obtain ⟨o', ho', hf⟩ := lookup_admitted_fits n v vs os hn.2 (fun q hq => ha q (by simp [hq])) hl' hv
      refine ⟨o', ?_, hf⟩
      have : (o.name == n) = false := beq_false_of_ne (fun h => hp (hn.1.trans h).symm)
      simp [List.find?, this, ho']

/-- On a fact valid under its kind's declaration, a value it carries that is not null is of the type of the kind's
first operand of that name. -/
theorem valid_value_fits (k : KindDecl) (f : Fact) (n : String) (v : Value) (h : f.valid k = true)
    (hl : f.value? n = some v) (hv : v ≠ .null) :
    ∃ o, k.operands.find? (·.name == n) = some o ∧ v.fits o.type = true := by
  have hn := valid_names k f h
  simp only [Fact.valid, Bool.and_eq_true, List.all_eq_true] at h
  exact lookup_admitted_fits n v f.values k.operands hn
    (fun q hq => by simpa [OperandDecl.admits] using (h.2 q hq).1.1) hl hv

/-- An outer group with a first member holds it, and every member of the group is a fact of the relation that reads
as that first member does on every key field that is no stamp field. -/
theorem outerGroups_agree (relation : Relation) (keys : List IdentityKey) (expects : List Expected) :
    ∀ og ∈ outerGroups relation keys expects, ∀ o, og.outer = some o → o ∈ og.members ∧
      ∀ m ∈ og.members, m ∈ relation.facts ∧
        ∀ ik ∈ valueKeys keys expects, m.getV ik.field.name = o.getV ik.field.name := by
  intro og hog o ho
  unfold outerGroups at hog
  split at hog
  · simp at hog; rw [hog] at ho; cases ho
  · rename_i vk hvk
    simp only [List.mem_map] at hog
    obtain ⟨g', hg', rfl⟩ := hog
    simp only [groupSetV, List.mem_filterMap, Option.map_eq_some_iff] at hg'
    obtain ⟨v, -, rep, hrep, rfl⟩ := hg'
    simp only [keepAllPolicy] at ho
    have hoin := List.mem_of_mem_head? ho
    refine ⟨hoin, fun m hm => ⟨(List.mem_filter.mp hm).1, fun ik hik => ?_⟩⟩
    have hmv := (List.mem_filter.mp hm).2
    have hov := (List.mem_filter.mp hoin).2
    simp only [beq_iff_eq] at hmv hov
    have := hmv.trans hov.symm
    exact (List.map_inj_left.mp this) ik hik

/-- The first member of a group's outer group is the first member of an outer group. -/
theorem groupsOf_outer_of (relation : Relation) (keys : List IdentityKey) (expects : List Expected) :
    ∀ g ∈ groupsOf relation keys expects, ∀ o, g.outer = some o →
      ∃ og ∈ outerGroups relation keys expects, og.outer = some o := by
  intro g hg o ho
  unfold groupsOf at hg
  split at hg
  · exact ⟨g, hg, ho⟩
  · simp only [List.mem_flatMap] at hg
    obtain ⟨og, hog, hin⟩ := hg
    simp only [innerGroups, List.mem_map] at hin
    obtain ⟨t, -, rfl⟩ := hin
    exact ⟨og, hog, ho⟩

/-- **`decideEach_writes_no_new_value`, its values**: for members the entry admits (every fact of the relation of one
kind `k` and valid under its declaration), every operand of every answer, its note among them, is null, the key
value of an outer group under the same name (the one value every member of that outer group carries under a key field), a
literal of the stamp, the rule id of an entry of `expects`, or a `reason_ref` of the table. -/
theorem decideEach_writes_no_new_value (row : Row) (relation : Relation) (keys : List IdentityKey)
    (table : PrecedenceTable) (stamp : FieldMap) (expects : List Expected) (cap : Nat) (decls : List KindDecl)
    (k : KindDecl) (hadm : ∀ m ∈ relation.facts, kindOf decls m = some k ∧ m.valid k = true) :
    ∀ a ∈ (decideEach row relation keys table stamp expects cap).facts, ∀ pr ∈ a.values,
      pr.2 = .null ∨
      (pr.1 ∈ keys.map (·.field.name) ∧ ∃ o ∈ outerGroups relation keys expects, o.members ≠ [] ∧
        ∀ m ∈ o.members, m.value? pr.1 = some pr.2) ∨
      (∃ e ∈ stamp.entries, ∃ l, e.literal = some l ∧ pr.2 = .str l) ∨ (∃ e ∈ expects, pr.2 = .str e.rule_id) ∨
      (∃ r ∈ table.rows, ∃ w, r.reason_ref = some w ∧ pr.2 = .str w) := by
  have hst : ∀ pr ∈ stampValues stamp, ∃ e ∈ stamp.entries, ∃ l, e.literal = some l ∧ pr.2 = .str l := by
    intro pr hpr
    simp only [stampValues, List.mem_filterMap, Option.map_eq_some_iff] at hpr
    obtain ⟨e, he, l, hl, rfl⟩ := hpr
    exact ⟨e, he, l, hl, rfl⟩
  intro a ha pr hpr
  simp only [decideEach] at ha
  split at ha
  · simp only [List.mem_map] at ha
    obtain ⟨g, hg, rfl⟩ := ha
    simp only [answerOf] at hpr
    rcases List.mem_append.mp hpr with hab | hwm
    rcases List.mem_append.mp hab with hA | hs
    · obtain ⟨n, hn, rfl⟩ := List.mem_map.mp hA
      cases ho : g.outer with
      | none => left; rfl
      | some o =>
        cases hv : o.value? n with
        | none => left; simp only [Option.bind_some, hv, Option.getD_none]
        | some v =>
          by_cases hvn : v = .null
          · left; simp only [Option.bind_some, hv, Option.getD_some, hvn]
          right; left
          simp only [Option.bind_some, hv, Option.getD_some]
          simp only [copiedKeys, List.mem_filter, List.mem_map, Bool.not_eq_true',
            List.contains_eq_mem, decide_eq_false_iff_not] at hn
          obtain ⟨⟨ik, hik, rfl⟩, hres⟩ := hn
          refine ⟨List.mem_map.mpr ⟨ik, (List.mem_filter.mp hik).1, rfl⟩, ?_⟩
          obtain ⟨og, hog, hoo⟩ := groupsOf_outer_of relation keys expects g hg o ho
          obtain ⟨hoin, hall⟩ := outerGroups_agree relation keys expects og hog o hoo
          refine ⟨og, hog, List.ne_nil_of_mem hoin, fun m hm => ?_⟩
          obtain ⟨hmf, hagree⟩ := hall m hm
          have hgm := hagree ik hik
          rw [get_value m _ hres, get_value o _ hres, hv] at hgm
          obtain ⟨of, hof, hfo⟩ := valid_value_fits k o _ v (hadm o (hall o hoin).1).2 hv hvn
          cases hmv : m.value? ik.field.name with
          | none =>
            rw [hmv] at hgm
            cases v <;> simp [Value.render] at hgm hvn
          | some v' =>
            rw [hmv] at hgm
            simp only [Option.bind_some] at hgm
            have hv'n : v' ≠ .null := by
              intro h; subst h; cases v <;> simp [Value.render] at hgm hvn
            obtain ⟨of', hof', hfo'⟩ := valid_value_fits k m _ v' (hadm m hmf).2 hmv hv'n
            rw [hof] at hof'; cases hof'
            rw [render_injective_within_type v' v of.type hfo' hfo hgm]
    · exact Or.inr (Or.inr (Or.inl (hst pr hs)))
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hwm
    rcases hwm with rfl | rfl
    · cases hc : eachCase table expects g with
      | known r m =>
        obtain ⟨-, -, hfr, -⟩ := (eachCase_known_iff table expects g r m).mp hc
        obtain ⟨i, hi, -, -⟩ := firingRow_index g.members table.rows r hfr
        cases hw : r.reason_ref with
        | none => left; simp [EachCase.word, hw]
        | some w =>
          right; right; right; right
          exact ⟨r, row_of_index hi, w, hw, by simp [EachCase.word, hw]⟩
      | _ => left; rfl
    · cases hc : eachCase table expects g with
      | missing e =>
        right; right; right; left
        exact ⟨e, eachCase_missing_mem table expects g e hc, rfl⟩
      | _ => left; rfl
  · simp only [List.mem_singleton] at ha
    subst ha
    simp only [overCapFact] at hpr
    rcases List.mem_append.mp hpr with hab | hwm
    rcases List.mem_append.mp hab with hA | hs
    · obtain ⟨n, -, rfl⟩ := List.mem_map.mp hA
      left; rfl
    · exact Or.inr (Or.inr (Or.inl (hst pr hs)))
    simp only [List.mem_cons, List.not_mem_nil, or_false] at hwm
    rcases hwm with rfl | rfl <;> (left; rfl)

/-- **`decideEach_writes_no_new_value`, its ids**: an answer's id is the rule id, a colon and one fixed letter, then
copies only. -/
theorem answer_id_form (rule_id : String) (g : EachGroup) :
    (∃ m, g.members.head? = some m ∧ answerId rule_id g = rule_id ++ ":m:" ++ m.id) ∨
    (g.members = [] ∧ answerId rule_id g = rule_id ++ ":e" ++ String.join (g.stamp.map (fun p => ":" ++ p.2)) ++
      (match g.outer with
       | some o => ":" ++ o.id
       | none => "")) := by
  unfold answerId
  cases h : g.members with
  | nil => right; simp
  | cons m ms => left; exact ⟨m, rfl, rfl⟩

/-! ## The answers beside the over-cap fact -/

/-- A fact `c` carries the stamp of a fact `b`: every name `b` carries with a value that is not null, `c` carries
with the same value. It speaks of the values a fact holds and of no fixed field: `Fact.getV` on a fixed name is free. -/
def CarriesStamp (b c : Fact) : Prop :=
  ∀ (n : String) (v : Value), b.value? n = some v → v ≠ .null → c.value? n = some v

/-- A name of the list, each paired with null, looks up null. -/
theorem lookup_map_null (n : String) : ∀ xs : List String, n ∈ xs →
    (xs.map (fun n => (n, Value.null))).lookup n = some .null
  | [], h => by simp at h
  | x :: xs, h => by
    simp only [List.map_cons, List.lookup]
    by_cases hx : n = x
    · simp [hx]
    · have : (n == x) = false := by simp [hx]
      rw [this]
      exact lookup_map_null n xs (by simpa [hx] using h)

/-- **`answer_carries_bound_stamp`**: every answer a row writes, for any group, carries the stamp of that row's
over-cap fact. -/
theorem answer_carries_bound_stamp (row : Row) (keys : List IdentityKey) (table : PrecedenceTable)
    (stamp : FieldMap) (expects : List Expected) (g : EachGroup) :
    CarriesStamp (overCapFact row keys stamp expects) (answerOf row keys table stamp expects g) := by
  intro n v hb hv
  unfold overCapFact Fact.value? at hb
  unfold answerOf Fact.value?
  simp only at hb ⊢
  by_cases hc : n ∈ copiedKeys keys expects
  · exfalso
    have : ((copiedKeys keys expects).map (fun n => (n, Value.null))).lookup n = some .null :=
      lookup_map_null _ _ hc
    rw [List.append_assoc, List.lookup_append, this] at hb
    simp at hb
    exact hv hb.symm
  · have h1 : n ∉ ((copiedKeys keys expects).map (fun n => (n, Value.null))).map (·.1) := by
      simpa [List.map_map, Function.comp_def] using hc
    have h2 : n ∉ ((copiedKeys keys expects).map
        (fun n => (n, (g.outer.bind (fun x => x.values.lookup n)).getD .null))).map (·.1) := by
      simpa [List.map_map, Function.comp_def] using hc
    rw [List.append_assoc, lookup_append_right _ _ _ h1] at hb
    rw [List.append_assoc, lookup_append_right _ _ _ h2]
    rw [List.lookup_append] at hb ⊢
    cases hs : (stampValues stamp).lookup n with
    | some x => rw [hs] at hb; simpa using hb
    | none =>
      rw [hs] at hb
      simp only [Option.none_or, List.lookup] at hb
      split at hb
      · cases hb; exact absurd rfl hv
      · split at hb
        · cases hb; exact absurd rfl hv
        · cases hb

/-- **`bound_in_evidence`**: every member of a group is named in the group's answer's evidence; so where a member is
a row's over-cap fact, the evidence holds that row's `rule_id`, a colon and `b`. -/
theorem bound_in_evidence (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (g : EachGroup) (m : Fact) (hm : m ∈ g.members) :
    (⟨m.id⟩ : NodeRef) ∈ (answerOf row keys table stamp expects g).evidence := by
  unfold answerOf
  exact List.mem_map.mpr ⟨m, hm, rfl⟩

/-! ## A known answer beside a bound fact -/

/-- A name no reserved name is no fixed name. -/
theorem not_fixed_of_not_reserved {n : String} (h : n ∉ reservedNames) : n ∉ fixedNames := by
  intro hf; apply h; simp only [fixedNames, List.mem_cons, List.not_mem_nil, or_false] at hf
  simp only [reservedNames, List.mem_cons, List.not_mem_nil, or_false]
  rcases hf with e | e | e | e | e | e <;> simp [e]

/-- On a name no fixed name, a fact that carries `b`'s stamp reads as `b` wherever `b` reads a text. -/
theorem getV_of_carries {b c : Fact} (hc : CarriesStamp b c) {n : String} (hn : n ∉ fixedNames) {s : String}
    (h : b.getV n = some s) : c.getV n = some s := by
  have hn' : fixedNames.contains n = false := by simpa using hn
  unfold Fact.getV at h ⊢
  rw [hn'] at h ⊢
  simp only [Bool.false_eq_true, ↓reduceIte] at h ⊢
  cases hv : b.value? n with
  | none => rw [hv] at h; simp at h
  | some v =>
    rw [hv] at h
    have hnn : v ≠ .null := by intro e; subst e; simp [Value.render] at h
    rw [hc n v hv hnn]; exact h

/-- A predicate on a name no reserved name that reads no on `b` reads no on every fact that carries `b`'s stamp. -/
theorem holds_no_of_carries {b c : Fact} (hc : CarriesStamp b c) {p : Predicate} (hr : p.field.name ∉ reservedNames)
    (h : p.holds b = .no) : p.holds c = .no := by
  have hf := not_fixed_of_not_reserved hr
  unfold Predicate.holds at h ⊢
  cases hk : p.kind with
  | literal =>
    rw [hk] at h; simp only at h ⊢
    cases hb : b.getV p.field.name with
    | none => rw [hb] at h; cases h
    | some s => rw [hb] at h; rw [getV_of_carries hc hf hb]; exact h
  | member =>
    rw [hk] at h; simp only at h ⊢
    cases hb : b.getV p.field.name with
    | none => rw [hb] at h; cases h
    | some s => rw [hb] at h; rw [getV_of_carries hc hf hb]; exact h
  | type => rw [hk] at h; simp only at h ⊢; exact h
  | cmp =>
    rw [hk] at h; simp only at h ⊢
    cases hb : b.value? p.field.name with
    | none => rw [hb] at h; simp at h
    | some v =>
      rw [hb] at h
      have hnn : v ≠ .null := by intro e; subst e; simp at h
      rw [hc _ v hb hnn]; exact h

/-- A conjunction on names no reserved name that reads no on `b` reads no on every carrier of `b`'s stamp. -/
theorem allHold_no_of_carries {b c : Fact} (hc : CarriesStamp b c) {ps : List Predicate}
    (hr : ∀ p ∈ ps, p.field.name ∉ reservedNames) (h : allHold ps b = .no) : allHold ps c = .no := by
  obtain ⟨p, hp, hno⟩ := allHold_no h
  unfold allHold
  have : ps.any (fun p => p.holds c == .no) = true :=
    List.any_eq_true.mpr ⟨p, hp, by simp [holds_no_of_carries hc (hr p hp) hno]⟩
  simp [this]

/-- A row that reads no on every fact reads no over the list. -/
theorem fires_no_of_all {row : PrecedenceRow} {facts : List Fact} (h : ∀ m ∈ facts, allHold row.«when» m = .no) :
    row.fires facts = .no := by
  unfold PrecedenceRow.fires
  have h1 : facts.any (fun f => allHold row.«when» f == .yes) = false := by
    simp only [List.any_eq_false]; intro f hf; simp [h f hf]
  have h2 : facts.any (fun f => allHold row.«when» f != .no) = false := by
    simp only [List.any_eq_false]; intro f hf; simp [h f hf]
  simp [h1, h2]

/-- THE STATEMENT: a known answer beside a bound fact. For a deciding row's table the form admits and an expected
list no entry of which stamps a fixed name, a group that holds the over-cap fact `b` of a row `c` and whose answer is
known with word `w` reads known with the same word when its members are replaced by a list `ms'` that keeps every
other member, holds nothing but members of the group or carriers of `b`'s stamp, and holds `b` or a carrier of its
stamp; the group's key, stamp and outer are kept. -/
theorem known_beside_bound (table : PrecedenceTable) (expects : List Expected) (c : Row) (ckeys : List IdentityKey)
    (cstamp : FieldMap) (cexpects : List Expected) (g : EachGroup) (ms' : List Fact) (w : Value)
    (h1 : EachTableAdmits table) (h2 : ∀ e ∈ expects, ∀ p ∈ e.stamp, p.1 ∉ fixedNames)
    (h3 : overCapFact c ckeys cstamp cexpects ∈ g.members)
    (h4 : ∃ r m, eachCase table expects g = .known r m) (h5 : (eachCase table expects g).word = w)
    (hi : ∀ x ∈ g.members, x ≠ overCapFact c ckeys cstamp cexpects → x ∈ ms')
    (hii : ∀ x ∈ ms', x ∈ g.members ∨ CarriesStamp (overCapFact c ckeys cstamp cexpects) x)
    (hiii : overCapFact c ckeys cstamp cexpects ∈ ms' ∨ ∃ x ∈ ms', CarriesStamp (overCapFact c ckeys cstamp cexpects) x) :
    (∃ r m, eachCase table expects { g with members := ms' } = .known r m) ∧
      (eachCase table expects { g with members := ms' }).word = w := by
  have hbst : (overCapFact c ckeys cstamp cexpects).status = .uncertain := rfl
  generalize overCapFact c ckeys cstamp cexpects = b at h3 hi hii hiii hbst
  obtain ⟨r, m, hk⟩ := h4
  have hw : w = (EachCase.known r m).word := by rw [← h5, hk]
  clear h5
  unfold eachCase at hk ⊢
  have hnull : g.nullKey = false := by
    cases h : g.nullKey
    · rfl
    · rw [h] at hk; simp at hk
  have hnull' : ({ g with members := ms' } : EachGroup).nullKey = false := by simpa [EachGroup.nullKey] using hnull
  rw [hnull] at hk; rw [hnull']
  simp only [Bool.false_eq_true, ↓reduceIte] at hk ⊢
  -- no entry is unmatched in the new members
  cases hfu : firstUnmatched expects g with
  | some e => rw [hfu] at hk; simp at hk
  | none =>
  rw [hfu] at hk; simp only at hk
  have hfu' : firstUnmatched expects { g with members := ms' } = none := by
    unfold firstUnmatched at hfu ⊢
    rw [List.find?_eq_none] at hfu ⊢
    intro e he hag
    have hag0 : e.agrees g = true := ((Bool.and_eq_true _ _).mp hag).1
    have hm : g.members.any e.matchedBy = true := by
      have := hfu e he
      rw [hag0] at this
      simpa using this
    obtain ⟨x, hx, hxm⟩ := List.any_eq_true.mp hm
    have hg' : (({ g with members := ms' } : EachGroup).members.any e.matchedBy) = true := by
      simp only [List.any_eq_true]
      by_cases hxb : x = b
      · subst hxb
        rcases hiii with hb | ⟨y, hy, hcy⟩
        · exact ⟨_, hb, hxm⟩
        · refine ⟨y, hy, ?_⟩
          unfold Expected.matchedBy at hxm ⊢
          simp only [List.all_eq_true, beq_iff_eq] at hxm ⊢
          intro p hp
          exact getV_of_carries hcy (h2 e he p hp) (hxm p hp)
      · exact ⟨x, hi x hx hxb, hxm⟩
    have hno := ((Bool.and_eq_true _ _).mp hag).2
    rw [hg'] at hno
    cases hno
  rw [hfu']; simp only
  cases hfr : firingRow g.members table.rows with
  | none => rw [hfr] at hk; simp at hk
  | some r0 =>
  rw [hfr] at hk; simp only at hk
  cases hro : restsOn r0 g.members with
  | none => rw [hro] at hk; simp at hk
  | some m0 =>
  rw [hro] at hk; simp only [EachCase.known.injEq] at hk
  obtain ⟨rfl, rfl⟩ := hk
  -- the member the answer rests on is known, so it is not `b`, and it is a member of `ms'`
  have hm0 := List.find?_some hro
  simp only [Bool.and_eq_true, beq_iff_eq] at hm0
  have hm0mem : m0 ∈ g.members := List.mem_of_find?_eq_some hro
  have hm0b : m0 ≠ b := by intro e; rw [e, hbst] at hm0; exact absurd hm0.1 (by decide)
  have hm0' : m0 ∈ ms' := hi m0 hm0mem hm0b
  -- every row that reads no on the group's members reads no on `ms'`
  have hrows : ∀ rr ∈ table.rows, rr.fires g.members = .no → rr.fires ms' = .no := by
    intro rr hrr hn
    apply fires_no_of_all
    intro x hx
    have hall := fires_no hn
    rcases hii x hx with hxg | hcx
    · exact hall x hxg
    · exact allHold_no_of_carries hcx (fun p hp => (h1 rr hrr).2.2 p hp |>.1) (hall b h3)
  have hr0mem : r0 ∈ table.rows := by
    obtain ⟨i, hi', -⟩ := firingRow_index g.members table.rows r0 hfr
    exact List.mem_of_getElem? hi'
  have hfire' : r0.fires ms' ≠ .no := by
    rw [fires_yes_of_mem hm0' hm0.2]; decide
  have hfr' : firingRow ms' table.rows = some r0 := by
    have key : ∀ (rows : List PrecedenceRow), (∀ rr ∈ rows, rr ∈ table.rows) → firingRow g.members rows = some r0 →
        firingRow ms' rows = some r0 := by
      intro rows
      induction rows with
      | nil => intro _ h; simp [firingRow] at h
      | cons row rest ih =>
        intro hsub h
        unfold firingRow at h ⊢
        cases hf : row.fires g.members with
        | no =>
          rw [hf] at h
          rw [hrows row (hsub row (by simp)) hf]
          exact ih (fun rr hrr => hsub rr (by simp [hrr])) h
        | yes =>
          rw [hf] at h; simp only [Option.some.injEq] at h; subst h
          cases hf' : row.fires ms' with
          | no => exact absurd hf' hfire'
          | _ => rfl
        | unknown =>
          rw [hf] at h; simp only [Option.some.injEq] at h; subst h
          cases hf' : row.fires ms' with
          | no => exact absurd hf' hfire'
          | _ => rfl
    exact key table.rows (fun _ h => h) hfr
  rw [hfr']; simp only
  cases hro' : restsOn r0 ms' with
  | none =>
    exfalso
    unfold restsOn at hro'
    rw [List.find?_eq_none] at hro'
    exact hro' m0 hm0' (by simp [hm0.1, hm0.2])
  | some m1 => exact ⟨⟨r0, m1, rfl⟩, hw.symm⟩

/-! The statement as first written, without (h2), is refuted: an expected entry that stamps the fixed name `status`
is matched by the over-cap fact, whose `status` reads `uncertain` by the read of a fixed name, and by no known fact; so
the group that holds the over-cap fact reads known and the group without it reads missing. -/

def kbbRow : Row := ⟨"c", "p", 1, .sourceSnapshot, 0, 0, ["k.k"], [], [], .decideEach, [], none, some 1, false,
  .other, .unread, none, .scoped, "k.a", [], [], [], []⟩
def kbbStamp : FieldMap := ⟨[]⟩
def kbbExpects : List Expected := [⟨"c", [("status", "uncertain")]⟩]
def kbbMember : Fact := ⟨"m", "k.k", .known, none, none, [], "p", [("v", .str "1")]⟩
def kbbRule : PrecedenceRow := ⟨1, [⟨.literal, ⟨"v"⟩, "1", [], none⟩], .selection, some "fails"⟩
def kbbTable : PrecedenceTable := ⟨[kbbRule]⟩
def kbbGroup : EachGroup := ⟨[], [], none, [overCapFact kbbRow [] kbbStamp [], kbbMember]⟩

theorem kbb_admits : EachTableAdmits kbbTable := by
  intro r hr; simp [kbbTable] at hr; subst hr
  refine ⟨rfl, rfl, ?_⟩; intro p hp; simp [kbbRule] at hp; subst hp; simp [reservedNames]

theorem kbb_before : eachCase kbbTable kbbExpects kbbGroup = .known kbbRule kbbMember := by decide
theorem kbb_after :
    eachCase kbbTable kbbExpects { kbbGroup with members := [kbbMember] } = .missing ⟨"c", [("status", "uncertain")]⟩ := by
  decide

/-- REFUTED: the statement without the hypothesis that no entry of the expected list stamps a fixed name. -/
theorem known_beside_bound_as_written_fails :
    ¬ ∀ (table : PrecedenceTable) (expects : List Expected) (c : Row) (ckeys : List IdentityKey) (cstamp : FieldMap)
      (cexpects : List Expected) (g : EachGroup) (ms' : List Fact) (w : Value),
      EachTableAdmits table → overCapFact c ckeys cstamp cexpects ∈ g.members →
      (∃ r m, eachCase table expects g = .known r m) → (eachCase table expects g).word = w →
      (∀ x ∈ g.members, x ≠ overCapFact c ckeys cstamp cexpects → x ∈ ms') →
      (∀ x ∈ ms', x ∈ g.members ∨ CarriesStamp (overCapFact c ckeys cstamp cexpects) x) →
      (overCapFact c ckeys cstamp cexpects ∈ ms' ∨ ∃ x ∈ ms', CarriesStamp (overCapFact c ckeys cstamp cexpects) x) →
      (∃ r m, eachCase table expects { g with members := ms' } = .known r m) ∧
        (eachCase table expects { g with members := ms' }).word = w := by
  intro H
  have h := H kbbTable kbbExpects kbbRow [] kbbStamp [] kbbGroup [kbbMember] (.str "fails") kbb_admits
    (by simp [kbbGroup]) ⟨kbbRule, kbbMember, kbb_before⟩ (by rw [kbb_before]; rfl)
    (by intro x hx hne; simp [kbbGroup] at hx; rcases hx with h | h <;> simp_all)
    (by intro x hx; simp at hx; subst hx; left; simp [kbbGroup])
    (Or.inr ⟨kbbMember, by simp, by
      intro n v hb hv
      simp [overCapFact, Fact.value?, copiedKeys, valueKeys, stampValues, kbbStamp] at hb
      by_cases e1 : n = "word"
      · subst e1; simp [List.lookup] at hb; exact absurd hb.symm hv
      · by_cases e2 : n = "missing"
        · subst e2; simp [List.lookup] at hb; exact absurd hb.symm hv
        · have f1 : (n == "word") = false := by simpa using e1
          have f2 : (n == "missing") = false := by simpa using e2
          simp [List.lookup, f1, f2] at hb⟩)
  obtain ⟨⟨r, m, hk⟩, -⟩ := h
  rw [kbb_after] at hk
  cases hk

/-- **`gaps_named_in_order`**: whichever members of a group are its covering gaps (`isGap`, left open here: the
statement holds for any choice of it), every one of them is named in the group's answer's evidence, in the order of the
group's members. Where the members stand in the document's order, so do the gaps the answer names. -/
theorem gaps_named_in_order (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (g : EachGroup) (isGap : Fact → Bool) :
    ((g.members.filter isGap).map (fun m => (⟨m.id⟩ : NodeRef))).Sublist
      (answerOf row keys table stamp expects g).evidence := by
  unfold answerOf
  exact List.Sublist.map _ List.filter_sublist

/-! ## Each group apart

What the cover's read of a gap's extent rests on (grammar/OpsCover.lean): a row that runs beside a fact that is not
known makes no answer known by it (`answer_known_iff_known_member`), and a group with a member that fact is no member
of is decided as it would be were the fact not in the relation (`eachCase_same_members`): the same case, id, status,
reason and evidence. Every field of the answer is the same too where the row keys on no stamp field, or on stamp
fields alone, or the outer group's first member is the same (`answer_same_members`): an answer copies its key values
from that first member, which may be a fact outside the group. -/

/-- **`answer_known_iff_known_member`**: a group's answer is known exactly where its key has no null value, every
agreeing entry of the expected list is matched, and a KNOWN member of the group meets the firing row. From
`answer_known_iff`, `eachCase_known_iff` and `restsOn_isSome_iff`, in one sentence and with no hypothesis. -/
theorem answer_known_iff_known_member (row : Row) (keys : List IdentityKey) (table : PrecedenceTable)
    (stamp : FieldMap) (expects : List Expected) (g : EachGroup) :
    (answerOf row keys table stamp expects g).status = .known ↔
      g.nullKey = false ∧ firstUnmatched expects g = none ∧
        ∃ r, firingRow g.members table.rows = some r ∧
          ∃ m ∈ g.members, m.status = .known ∧ allHold r.«when» m = .yes := by
  rw [answer_known_iff]
  constructor
  · rintro ⟨r, m, hc⟩
    obtain ⟨hnk, hfu, hfr, hro⟩ := (eachCase_known_iff table expects g r m).mp hc
    obtain ⟨hm, hk, hy, -⟩ := restsOn_spec hro
    exact ⟨hnk, hfu, r, hfr, m, hm, hk, hy⟩
  · rintro ⟨hnk, hfu, r, hfr, hex⟩
    have hsome := (restsOn_isSome_iff r g.members).mpr hex
    obtain ⟨m, hm⟩ := Option.isSome_iff_exists.mp hsome
    exact ⟨r, m, (eachCase_known_iff table expects g r m).mpr ⟨hnk, hfu, hfr, hm⟩⟩

/-- A group none of whose members is known has no known answer. -/
theorem not_known_without_known_member (row : Row) (keys : List IdentityKey) (table : PrecedenceTable)
    (stamp : FieldMap) (expects : List Expected) (g : EachGroup) (h : ∀ m ∈ g.members, m.status ≠ .known) :
    (answerOf row keys table stamp expects g).status ≠ .known := by
  intro hk
  obtain ⟨-, -, r, -, m, hm, hmk, -⟩ := (answer_known_iff_known_member row keys table stamp expects g).mp hk
  exact h m hm hmk

/-- What an outer group is, from its members: it stamps nothing; where the key has no field that is no stamp field
it is the whole relation, with no key and no first member named; else it has a first member, which it names, and its
key is that member's captures. -/
theorem outerGroups_shape (relation : Relation) (keys : List IdentityKey) (expects : List Expected) :
    ∀ o ∈ outerGroups relation keys expects, o.stamp = [] ∧
      ((valueKeys keys expects = [] ∧ o.key = [] ∧ o.outer = none) ∨
       (valueKeys keys expects ≠ [] ∧ ∃ rep, o.outer = some rep ∧ o.members.head? = some rep ∧
          o.key = (valueKeys keys expects).map (fun ik => rep.capture ik.field))) := by
  intro o ho
  unfold outerGroups at ho
  cases hv : valueKeys keys expects with
  | nil =>
    rw [hv] at ho
    simp only [List.mem_singleton] at ho
    subst ho
    exact ⟨rfl, Or.inl ⟨rfl, rfl, rfl⟩⟩
  | cons ik ks =>
    rw [hv] at ho
    simp only [List.mem_map] at ho
    obtain ⟨grp, hgrp, rfl⟩ := ho
    refine ⟨rfl, Or.inr ⟨by simp, ?_⟩⟩
    simp only [groupSetV, keepAllPolicy, List.mem_filterMap, Option.map_eq_some_iff] at hgrp
    obtain ⟨v, -, rep, hrep, rfl⟩ := hgrp
    exact ⟨rep, hrep, hrep, rfl⟩

/-- Two outer groups, of any two relations under one key and one expected list, that have the same members are the
same group. -/
theorem outerGroups_same_members (R R' : Relation) (keys : List IdentityKey) (expects : List Expected)
    (g g' : EachGroup) (hg : g ∈ outerGroups R keys expects) (hg' : g' ∈ outerGroups R' keys expects)
    (hm : g.members = g'.members) : g = g' := by
  obtain ⟨hs, h⟩ := outerGroups_shape R keys expects g hg
  obtain ⟨hs', h'⟩ := outerGroups_shape R' keys expects g' hg'
  cases g with
  | mk k s o ms =>
  cases g' with
  | mk k' s' o' ms' =>
  simp only at hs hs' hm h h'
  subst hs hs' hm
  rcases h with ⟨hv, hk, ho⟩ | ⟨hv, rep, ho, hh, hk⟩
  · rcases h' with ⟨-, hk', ho'⟩ | ⟨hv', -⟩
    · rw [hk, hk', ho, ho']
    · exact absurd hv hv'
  · rcases h' with ⟨hv', -⟩ | ⟨-, rep', ho', hh', hk'⟩
    · exact absurd hv' hv
    · rw [hh] at hh'
      cases hh'
      rw [hk, hk', ho, ho']

/-- An outer group's key is read from the first member it names. -/
theorem outerGroups_key_of_outer (R R' : Relation) (keys : List IdentityKey) (expects : List Expected)
    (o o' : EachGroup) (ho : o ∈ outerGroups R keys expects) (ho' : o' ∈ outerGroups R' keys expects)
    (h : o.outer = o'.outer) : o.key = o'.key := by
  obtain ⟨-, hsh⟩ := outerGroups_shape R keys expects o ho
  obtain ⟨-, hsh'⟩ := outerGroups_shape R' keys expects o' ho'
  rcases hsh with ⟨hv, hk, -⟩ | ⟨hv, rep, hout, -, hk⟩
  · rcases hsh' with ⟨-, hk', -⟩ | ⟨hv', -⟩
    · rw [hk, hk']
    · exact absurd hv hv'
  · rcases hsh' with ⟨hv', -⟩ | ⟨-, rep', hout', -, hk'⟩
    · exact absurd hv' hv
    · rw [hout, hout'] at h
      cases h
      rw [hk, hk']

/-- `some` over a list is one to one. -/
theorem map_some_inj {α : Type} : ∀ (xs ys : List α), xs.map some = ys.map some → xs = ys
  | [], [], _ => rfl
  | [], _ :: _, h => by simp at h
  | _ :: _, [], h => by simp at h
  | x :: xs, y :: ys, h => by
    simp only [List.map_cons, List.cons.injEq, Option.some.injEq] at h
    rw [h.1, map_some_inj xs ys h.2]

/-- Two inner groups with the same members, one member at least, within outer groups of one key and one first member,
are the same group: the stamp literals they are keyed on are read from any member. -/
theorem innerGroups_same_members (fs : List String) (expects : List Expected) (o o' g g' : EachGroup)
    (hk : o.key = o'.key) (hout : o.outer = o'.outer) (hg : g ∈ innerGroups fs expects o)
    (hg' : g' ∈ innerGroups fs expects o') (hm : g.members = g'.members) (hne : g.members ≠ []) : g = g' := by
  simp only [innerGroups, List.mem_map] at hg hg'
  obtain ⟨t, -, rfl⟩ := hg
  obtain ⟨t', -, rfl⟩ := hg'
  simp only at hm hne
  obtain ⟨m, hmem⟩ := List.exists_mem_of_ne_nil _ hne
  have hmem' := hmem
  rw [hm] at hmem'
  have h1 : fs.map m.getV = t.map some := by simpa using (List.mem_filter.mp hmem).2
  have h2 : fs.map m.getV = t'.map some := by simpa using (List.mem_filter.mp hmem').2
  have ht : t = t' := map_some_inj t t' (h1.symm.trans h2)
  subst ht
  rw [hk, hout, hm]

/-- **`groupsOf_same_members`**: two groups, of any two relations under one key and one expected list, that have the
same members are the same group, whatever the two relations' other facts are. Where the row keys on a stamp field
the sentence is of a group with a member, and asks that the two outer groups name the same first member: a group
with no member is told from another only by its stamp literals and that first member, and the first member of the
outer group may be a fact outside the group. -/
theorem groupsOf_same_members (R R' : Relation) (keys : List IdentityKey) (expects : List Expected)
    (g g' : EachGroup) (hg : g ∈ groupsOf R keys expects) (hg' : g' ∈ groupsOf R' keys expects)
    (hm : g.members = g'.members)
    (hs : stampKeys keys expects ≠ [] → g.members ≠ [] ∧ g.outer = g'.outer) : g = g' := by
  unfold groupsOf at hg hg'
  cases hsk : stampKeys keys expects with
  | nil =>
    rw [hsk] at hg hg'
    exact outerGroups_same_members R R' keys expects g g' hg hg' hm
  | cons f fs =>
    rw [hsk] at hg hg'
    obtain ⟨hne, hout⟩ := hs (by rw [hsk]; simp)
    simp only [List.mem_flatMap] at hg hg'
    obtain ⟨o, ho, hgo⟩ := hg
    obtain ⟨o', ho', hgo'⟩ := hg'
    have hoo : o.outer = o'.outer := by
      have e1 : g.outer = o.outer := by
        simp only [innerGroups, List.mem_map] at hgo
        obtain ⟨t, -, rfl⟩ := hgo
        rfl
      have e2 : g'.outer = o'.outer := by
        simp only [innerGroups, List.mem_map] at hgo'
        obtain ⟨t, -, rfl⟩ := hgo'
        rfl
      rw [← e1, ← e2, hout]
    exact innerGroups_same_members (f :: fs) expects o o' g g'
      (outerGroups_key_of_outer R R' keys expects o o' ho ho' hoo) hoo hgo hgo' hm hne

/-- **`answer_same_members`**: under `groupsOf_same_members`' hypotheses the two groups have one answer, every field:
the answer is a function of the group, and reads no fact of the relation outside it but, where the row keys on a
stamp field, the first member of the outer group. -/
theorem answer_same_members (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (R R' : Relation) (g g' : EachGroup) (hg : g ∈ groupsOf R keys expects)
    (hg' : g' ∈ groupsOf R' keys expects) (hm : g.members = g'.members)
    (hs : stampKeys keys expects ≠ [] → g.members ≠ [] ∧ g.outer = g'.outer) :
    answerOf row keys table stamp expects g = answerOf row keys table stamp expects g' := by
  rw [groupsOf_same_members R R' keys expects g g' hg hg' hm hs]

/-- Where the row keys on no stamp field: two groups with the same members have one answer, whatever the two
relations' other facts are. -/
theorem answer_same_members_no_stamp (row : Row) (keys : List IdentityKey) (table : PrecedenceTable)
    (stamp : FieldMap) (expects : List Expected) (R R' : Relation) (g g' : EachGroup)
    (hsk : stampKeys keys expects = []) (hg : g ∈ groupsOf R keys expects) (hg' : g' ∈ groupsOf R' keys expects)
    (hm : g.members = g'.members) :
    answerOf row keys table stamp expects g = answerOf row keys table stamp expects g' :=
  answer_same_members row keys table stamp expects R R' g g' hg hg' hm (fun h => absurd hsk h)

/-- A group of a row that keys on stamp fields alone names no first member of an outer group. -/
theorem groupsOf_outer_none (R : Relation) (keys : List IdentityKey) (expects : List Expected)
    (hv : valueKeys keys expects = []) : ∀ g ∈ groupsOf R keys expects, g.outer = none := by
  intro g hg
  have hout : ∀ o ∈ outerGroups R keys expects, o.outer = none := by
    intro o ho
    obtain ⟨-, hsh⟩ := outerGroups_shape R keys expects o ho
    rcases hsh with ⟨-, -, h⟩ | ⟨hv', -⟩
    · exact h
    · exact absurd hv hv'
  unfold groupsOf at hg
  cases hsk : stampKeys keys expects with
  | nil =>
    rw [hsk] at hg
    exact hout g hg
  | cons f fs =>
    rw [hsk] at hg
    simp only [List.mem_flatMap] at hg
    obtain ⟨o, ho, hgo⟩ := hg
    simp only [innerGroups, List.mem_map] at hgo
    obtain ⟨t, -, rfl⟩ := hgo
    exact hout o ho

/-- Where the row keys on stamp fields alone (a fold): two groups with the same members, one member at least, have
one answer, whatever the two relations' other facts are. -/
theorem answer_same_members_stamp_only (row : Row) (keys : List IdentityKey) (table : PrecedenceTable)
    (stamp : FieldMap) (expects : List Expected) (R R' : Relation) (g g' : EachGroup)
    (hv : valueKeys keys expects = []) (hg : g ∈ groupsOf R keys expects) (hg' : g' ∈ groupsOf R' keys expects)
    (hm : g.members = g'.members) (hne : g.members ≠ []) :
    answerOf row keys table stamp expects g = answerOf row keys table stamp expects g' :=
  answer_same_members row keys table stamp expects R R' g g' hg hg' hm
    (fun _ => ⟨hne, by rw [groupsOf_outer_none R keys expects hv g hg, groupsOf_outer_none R' keys expects hv g' hg']⟩)

/-- A capture is not present exactly where the fact's read of the field is none. -/
theorem capture_not_present (f : Fact) (fl : Field) :
    ((f.capture fl).presence != .present) = (f.getV fl.name).isNone := by
  unfold Fact.capture
  cases h : f.getV fl.name with
  | some v => rfl
  | none =>
    simp only [Option.isNone_none]
    split <;> rfl

/-- Whether an outer group's key has a null value is read from any member of it: some key field that is no stamp
field reads none on the member. -/
theorem outerGroups_nullKey (relation : Relation) (keys : List IdentityKey) (expects : List Expected) :
    ∀ o ∈ outerGroups relation keys expects, ∀ m ∈ o.members,
      o.nullKey = (valueKeys keys expects).any (fun ik => (m.getV ik.field.name).isNone) := by
  intro o ho m hm
  obtain ⟨-, hsh⟩ := outerGroups_shape relation keys expects o ho
  rcases hsh with ⟨hv, hk, -⟩ | ⟨-, rep, hout, -, hk⟩
  · simp [EachGroup.nullKey, hk, hv]
  · have hag := ((outerGroups_agree relation keys expects o ho rep hout).2 m hm).2
    rw [Bool.eq_iff_iff]
    simp only [EachGroup.nullKey, hk, List.any_map, List.any_eq_true, Function.comp_apply]
    constructor
    · rintro ⟨ik, hik, h⟩
      exact ⟨ik, hik, by rw [capture_not_present] at h; rw [hag ik hik]; exact h⟩
    · rintro ⟨ik, hik, h⟩
      exact ⟨ik, hik, by rw [capture_not_present, ← hag ik hik]; exact h⟩

/-- So it is for every group of the form: the stamp captures a group adds to its outer group's key are present. -/
theorem groupsOf_nullKey (relation : Relation) (keys : List IdentityKey) (expects : List Expected) :
    ∀ g ∈ groupsOf relation keys expects, ∀ m ∈ g.members,
      g.nullKey = (valueKeys keys expects).any (fun ik => (m.getV ik.field.name).isNone) := by
  intro g hg m hm
  unfold groupsOf at hg
  cases hsk : stampKeys keys expects with
  | nil =>
    rw [hsk] at hg
    exact outerGroups_nullKey relation keys expects g hg m hm
  | cons f fs =>
    rw [hsk] at hg
    simp only [List.mem_flatMap] at hg
    obtain ⟨o, ho, hgo⟩ := hg
    simp only [innerGroups, List.mem_map] at hgo
    obtain ⟨t, -, rfl⟩ := hgo
    simp only at hm
    rw [← outerGroups_nullKey relation keys expects o ho m (List.mem_filter.mp hm).1]
    simp [EachGroup.nullKey]

/-- The stamp literals a group is keyed on are read from any member of it: two groups with the same members, one
member at least, are keyed on the same literals. -/
theorem groupsOf_stamp_same (R R' : Relation) (keys : List IdentityKey) (expects : List Expected)
    (g g' : EachGroup) (hg : g ∈ groupsOf R keys expects) (hg' : g' ∈ groupsOf R' keys expects)
    (hm : g.members = g'.members) (hne : g.members ≠ []) : g.stamp = g'.stamp := by
  unfold groupsOf at hg hg'
  cases hsk : stampKeys keys expects with
  | nil =>
    rw [hsk] at hg hg'
    rw [(outerGroups_shape R keys expects g hg).1, (outerGroups_shape R' keys expects g' hg').1]
  | cons f fs =>
    rw [hsk] at hg hg'
    simp only [List.mem_flatMap] at hg hg'
    obtain ⟨o, -, hgo⟩ := hg
    obtain ⟨o', -, hgo'⟩ := hg'
    simp only [innerGroups, List.mem_map] at hgo hgo'
    obtain ⟨t, -, rfl⟩ := hgo
    obtain ⟨t', -, rfl⟩ := hgo'
    simp only at hm hne
    obtain ⟨m, hmem⟩ := List.exists_mem_of_ne_nil _ hne
    have hmem' := hmem
    rw [hm] at hmem'
    have h1 : (f :: fs).map m.getV = t.map some := by simpa using (List.mem_filter.mp hmem).2
    have h2 : (f :: fs).map m.getV = t'.map some := by simpa using (List.mem_filter.mp hmem').2
    rw [map_some_inj t t' (h1.symm.trans h2)]

/-- A group's case is read from whether its key has a null, the literals it is keyed on, and its members. -/
theorem eachCase_congr (table : PrecedenceTable) (expects : List Expected) (g g' : EachGroup)
    (hn : g.nullKey = g'.nullKey) (hs : g.stamp = g'.stamp) (hm : g.members = g'.members) :
    eachCase table expects g = eachCase table expects g' := by
  simp only [eachCase, firstUnmatched, Expected.agrees, hn, hs, hm]

/-- **`eachCase_same_members`**: two groups, of any two relations under one key and one expected list, that have the
same members, one member at least, are decided alike: the same case of the four, with the same row and the same
member where the answer is known. No fact of either relation outside the group is read: a group a fact is no member
of is decided as it would be were the fact not in the relation. -/
theorem eachCase_same_members (table : PrecedenceTable) (R R' : Relation) (keys : List IdentityKey)
    (expects : List Expected) (g g' : EachGroup) (hg : g ∈ groupsOf R keys expects)
    (hg' : g' ∈ groupsOf R' keys expects) (hm : g.members = g'.members) (hne : g.members ≠ []) :
    eachCase table expects g = eachCase table expects g' := by
  obtain ⟨m, hmem⟩ := List.exists_mem_of_ne_nil _ hne
  have hmem' := hmem
  rw [hm] at hmem'
  exact eachCase_congr table expects g g'
    ((groupsOf_nullKey R keys expects g hg m hmem).trans (groupsOf_nullKey R' keys expects g' hg' m hmem').symm)
    (groupsOf_stamp_same R R' keys expects g g' hg hg' hm hne) hm

/-- **`decision_same_members`**: under the same hypotheses the two answers have the same id, status, reason and
evidence. What may differ, where the row keys on a stamp field beside another field, is a copied key's value: it is
read from the first member of the outer group (`answer_same_members` asks that it be the same). -/
theorem decision_same_members (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (R R' : Relation) (g g' : EachGroup) (hg : g ∈ groupsOf R keys expects)
    (hg' : g' ∈ groupsOf R' keys expects) (hm : g.members = g'.members) (hne : g.members ≠ []) :
    let a := answerOf row keys table stamp expects g
    let a' := answerOf row keys table stamp expects g'
    a.id = a'.id ∧ a.status = a'.status ∧ a.reason = a'.reason ∧ a.evidence = a'.evidence := by
  have hc := eachCase_same_members table R R' keys expects g g' hg hg' hm hne
  obtain ⟨m, ms, hcons⟩ := List.exists_cons_of_ne_nil hne
  have hcons' := hcons
  rw [hm] at hcons'
  simp only [answerOf, hc, hm, answerId, hcons', List.head?_cons, and_self]

end Assure.Ops

/-! ## The deciders of a row

Appended to the form, changing nothing above: the members a known answer's decision stands on. `restsOn` is the first
known member that meets the row; `deciders` is every one of them, in member order. The run writes them in the reading
of a row of the operator that ran (kernel/src/eval/run.rs, from kernel/src/eval/each.rs `deciders`); nothing of an
answer reads them. -/

namespace Assure.Ops

open Assure.Vocab

/-- `deciders row members`: every member that is known and meets the row, in member order. -/
def deciders (row : PrecedenceRow) (members : List Fact) : List Fact :=
  members.filter (fun m => m.status == .known && allHold row.when m == .yes)

/-- **`mem_deciders`**: a fact is among a row's deciders exactly where it is a member, is known and meets the row. So
a member that is not known is never a decider. -/
theorem mem_deciders (row : PrecedenceRow) (ms : List Fact) (m : Fact) :
    m ∈ deciders row ms ↔ m ∈ ms ∧ m.status = .known ∧ allHold row.«when» m = .yes := by
  unfold deciders
  simp [List.mem_filter]

/-- **`deciders_head`**: the first of a row's deciders is the member the answer rests on (`restsOn`); there is none
exactly where there is none to rest on. -/
theorem deciders_head (row : PrecedenceRow) (ms : List Fact) : (deciders row ms).head? = restsOn row ms := by
  unfold deciders restsOn
  induction ms with
  | nil => rfl
  | cons a rest ih =>
    by_cases h : (a.status == .known && allHold row.«when» a == .yes) = true
    · simp [h]
    · simp only [Bool.not_eq_true] at h
      simp only [List.filter_cons, List.find?_cons, h]
      exact ih

/-- **`deciders_sublist`**: a row's deciders are members of the group, in member order. -/
theorem deciders_sublist (row : PrecedenceRow) (ms : List Fact) : (deciders row ms).Sublist ms := by
  unfold deciders
  exact List.filter_sublist

/-- **`deciders_of_known`**: where a group's case is known at a row, resting on a member, that row's deciders are not
empty, and the first of them is that member. -/
theorem deciders_of_known (table : PrecedenceTable) (expects : List Expected) (g : EachGroup) (r : PrecedenceRow)
    (m : Fact) (h : eachCase table expects g = .known r m) :
    deciders r g.members ≠ [] ∧ (deciders r g.members).head? = some m := by
  obtain ⟨-, -, -, hro⟩ := (eachCase_known_iff table expects g r m).mp h
  have hh : (deciders r g.members).head? = some m := by rw [deciders_head]; exact hro
  refine ⟨?_, hh⟩
  intro hn
  rw [hn] at hh
  cases hh

end Assure.Ops
