import profiles.RuleSetRun

/-! The groups of a row keyed on a list of fields, with no expected entry, and what a base row's answer that carries
a word says of its group, proved over the operator model (grammar/OpsEach.lean, grammar/OpsEachAbsence.lean) and the
lemmas of profiles/RuleSetRun.lean, and changing nothing in either. The lemmas of profiles/RuleSetRun.lean that are
said of a row keyed on one field are here said of a row keyed on one field or more (`groupsOf_keys`,
`mem_group_of_mem_keys`, `group_key_rep_keys`, `group_key_read_keys`, `group_single_keys`, `GroupReadK`,
`group_read_of_word_keys`, `base_answer_read_keys`, `base_read_keys`), so that the one-field lemmas are instances
(`groupReadK_one`); beside them: what a member test, and a line of one or two tests, that reads no finds; and what a
member of a read group shares with the member that decides its word (`group_read_member`).

If `base_read_keys` were false, some fact of a base row's relation, the row keyed on several fields with no expected
entry and every answer carrying a word, would not lie in a group whose members read one same text on every key field
and whose word is that of a table line a known member meets and every member fails on each earlier line.

NOT ESTABLISHED HERE: anything of a row with an expected entry; anything of a particular rule set, table or profile;
what any requirement's answer means; that the run reaches a row's answers in any order. -/

namespace Assure.RuleSet

open Assure.Vocab Assure.Ops

/-! ## How a predicate and a line read no -/

/-- A member predicate that reads no on a fact finds, under its field's name, a text outside its set. -/
theorem member_no {n v : String} {s : List String} {o : Option CmpOp} {f : Fact}
    (h : (⟨.member, ⟨n⟩, v, s, o⟩ : Predicate).holds f = .no) : ∃ x, f.getV n = some x ∧ x ∉ s := by
  simp only [Predicate.holds] at h
  cases hv : f.getV n with
  | none => rw [hv] at h; cases h
  | some x =>
    rw [hv] at h
    by_cases hx : x ∈ s
    · simp [hx] at h
    · exact ⟨x, rfl, hx⟩

/-- A line of one literal test that reads no on a fact finds, under the test's field's name, a text that is not the
test's value. -/
theorem single_literal_no {n v : String} {m : Fact}
    (h : allHold [(⟨.literal, ⟨n⟩, v, [], none⟩ : Predicate)] m = .no) : ∃ x, m.getV n = some x ∧ x ≠ v := by
  obtain ⟨p, hp, hno⟩ := allHold_no h
  rw [List.mem_singleton] at hp
  subst hp
  exact literal_no hno

/-- A line of one member test that reads no on a fact finds, under the test's field's name, a text outside the
test's set. -/
theorem single_member_no {n : String} {s : List String} {m : Fact}
    (h : allHold [(⟨.member, ⟨n⟩, "", s, none⟩ : Predicate)] m = .no) : ∃ x, m.getV n = some x ∧ x ∉ s := by
  obtain ⟨p, hp, hno⟩ := allHold_no h
  rw [List.mem_singleton] at hp
  subst hp
  exact member_no hno

/-- A line of two literal tests that reads no on a fact finds, under one test's field's name, a text that is not
that test's value. -/
theorem two_literals_no {n1 v1 n2 v2 : String} {m : Fact}
    (h : allHold [(⟨.literal, ⟨n1⟩, v1, [], none⟩ : Predicate), ⟨.literal, ⟨n2⟩, v2, [], none⟩] m = .no) :
    (∃ x, m.getV n1 = some x ∧ x ≠ v1) ∨ ∃ x, m.getV n2 = some x ∧ x ≠ v2 := by
  obtain ⟨p, hp, hno⟩ := allHold_no h
  rcases List.mem_cons.mp hp with h1 | h2
  · subst h1
    exact Or.inl (literal_no hno)
  · rw [List.mem_singleton] at h2
    subst h2
    exact Or.inr (literal_no hno)

/-! ## The groups of a row keyed on a list of fields, with no expected entry -/

/-- With no expected entry, no field of a key is a stamp field. -/
theorem stampKeys_no_expects (keys : List IdentityKey) : stampKeys keys [] = [] := by
  simp [stampKeys, isStampField]

/-- With no expected entry, every field of a key is a field that is no stamp field. -/
theorem valueKeys_no_expects (keys : List IdentityKey) : valueKeys keys [] = keys := by
  simp [valueKeys, isStampField]

/-- With no expected entry, the groups of a row keyed on one field or more are the `groupSetV` groups on those
fields, each with its first member. -/
theorem groupsOf_keys (relation : Relation) (ik : IdentityKey) (iks : List IdentityKey) :
    groupsOf relation (ik :: iks) [] = (groupSetV relation (ik :: iks) keepAllPolicy).groups.map
      (fun g => (⟨g.key, [], g.members.facts.head?, g.members.facts⟩ : EachGroup)) := by
  unfold groupsOf
  rw [stampKeys_no_expects]
  unfold outerGroups
  rw [valueKeys_no_expects]

/-- Every fact of the relation is a member of one of the groups of a row keyed on one field or more, with no
expected entry. -/
theorem mem_group_of_mem_keys (relation : Relation) (ik : IdentityKey) (iks : List IdentityKey) (f : Fact)
    (hf : f ∈ relation.facts) : ∃ g ∈ groupsOf relation (ik :: iks) [], f ∈ g.members := by
  have hk := mem_firstKeys (fun (x : Fact) => (ik :: iks).map (fun i => x.getV i.field.name)) relation.facts f hf
  have hin : f ∈ relation.facts.filter
      (fun x => (ik :: iks).map (fun i => x.getV i.field.name) == (ik :: iks).map (fun i => f.getV i.field.name)) :=
    List.mem_filter.mpr ⟨hf, beq_self_eq_true _⟩
  cases hh : (relation.facts.filter
      (fun x => (ik :: iks).map (fun i => x.getV i.field.name) ==
        (ik :: iks).map (fun i => f.getV i.field.name))).head? with
  | none =>
    rw [List.head?_eq_none_iff] at hh
    rw [hh] at hin
    cases hin
  | some rep =>
    refine ⟨⟨(ik :: iks).map (fun i => rep.capture i.field), [], some rep, relation.facts.filter
      (fun x => (ik :: iks).map (fun i => x.getV i.field.name) ==
        (ik :: iks).map (fun i => f.getV i.field.name))⟩, ?_, hin⟩
    rw [groupsOf_keys]
    refine List.mem_map.mpr ⟨⟨(ik :: iks).map (fun i => rep.capture i.field), ⟨relation.facts.filter
      (fun x => (ik :: iks).map (fun i => x.getV i.field.name) == (ik :: iks).map (fun i => f.getV i.field.name)),
      relation.order⟩⟩, ?_, ?_⟩
    · unfold groupSetV
      simp only [List.mem_filterMap]
      refine ⟨(ik :: iks).map (fun i => f.getV i.field.name), hk, ?_⟩
      rw [hh]
      rfl
    · simp only [hh]

/-- A group of a row keyed on one field or more, with no expected entry, has a member whose captures of the key's
fields are its key. -/
theorem group_key_rep_keys (relation : Relation) (ik : IdentityKey) (iks : List IdentityKey) (g : EachGroup)
    (hg : g ∈ groupsOf relation (ik :: iks) []) :
    ∃ rep ∈ g.members, g.key = (ik :: iks).map (fun i => rep.capture i.field) := by
  rw [groupsOf_keys] at hg
  simp only [List.mem_map] at hg
  obtain ⟨g0, hg0, rfl⟩ := hg
  simp only [groupSetV, List.mem_filterMap, Option.map_eq_some_iff] at hg0
  obtain ⟨v, -, rep, hrep, rfl⟩ := hg0
  simp only [keepAllPolicy]
  exact ⟨rep, List.mem_of_mem_head? hrep, rfl⟩

/-- In a group of a row keyed on any list of fields, with no expected entry, whose key has no null value, every
member reads one same text on each key field. -/
theorem group_key_read_keys (relation : Relation) (keys : List IdentityKey) (g : EachGroup)
    (hg : g ∈ groupsOf relation keys []) (hnk : g.nullKey = false) :
    ∀ k ∈ keys, ∃ s : String, ∀ m ∈ g.members, m.getV k.field.name = some s := by
  intro k hk
  obtain ⟨-, hag⟩ := groupsOf_agreeC2 relation keys [] g hg
  cases hms : g.members with
  | nil =>
    exact ⟨"", fun m hm => by cases hm⟩
  | cons m0 rest =>
    have hm0 : m0 ∈ g.members := by rw [hms]; exact List.mem_cons_self
    have hn := groupsOf_nullKey relation keys [] g hg m0 hm0
    rw [valueKeys_no_expects, hnk] at hn
    cases hr : m0.getV k.field.name with
    | none =>
      exfalso
      have : keys.any (fun ik => (m0.getV ik.field.name).isNone) = true :=
        List.any_eq_true.mpr ⟨k, hk, by rw [hr]; rfl⟩
      rw [← hn] at this
      cases this
    | some s =>
      refine ⟨s, ?_⟩
      intro m hm
      rw [← hms] at hm
      rw [← hr]
      exact hag m hm m0 hm0 k.field.name (List.mem_map.mpr ⟨k, hk, rfl⟩)

/-- Where no two facts of the relation read one same text on every key field, a group of a row keyed on any list of
fields, with no expected entry, whose key has no null value, has at most one member. -/
theorem group_single_keys (relation : Relation) (keys : List IdentityKey) (g : EachGroup)
    (hg : g ∈ groupsOf relation keys []) (hnk : g.nullKey = false)
    (hpw : relation.facts.Pairwise (fun f f' =>
      ¬ ∀ k ∈ keys, ∃ s : String, f.getV k.field.name = some s ∧ f'.getV k.field.name = some s)) :
    g.members.length ≤ 1 := by
  have hs := group_key_read_keys relation keys g hg hnk
  apply length_le_one_of_pairwise (hpw.sublist (groupsOf_agreeC2 relation keys [] g hg).1)
  intro a ha b hb hR
  apply hR
  intro k hk
  obtain ⟨s, hsk⟩ := hs k hk
  exact ⟨s, hsk a ha, hsk b hb⟩

/-! ## What a base row's answer that carries a word says of its group -/

/-- What a base row's answer that carries the word `w` says of its group `g`, the row keyed on any fields: the group
is one of the row's groups with no expected entry, its key has no null value, its members are facts of the row's
relation, they read one same text on each key field, and a known member meets the table line of word `w` while every
member reads no on every line before it. -/
structure GroupReadK (r : EachRule) (facts : List Fact) (keys : List IdentityKey) (g : EachGroup) (w : String) :
    Prop where
  group : g ∈ groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ keys []
  nullKey : g.nullKey = false
  members : ∀ m ∈ g.members, m ∈ facts ∧ m.kind = r.relation
  key : ∀ k ∈ keys, ∃ s : String, ∀ m ∈ g.members, m.getV k.field.name = some s
  line : ∃ (i : Nat) (line : PrecedenceRow) (m : Fact), r.table.rows[i]? = some line ∧ line.reason_ref = some w ∧
    m ∈ g.members ∧ m.status = .known ∧ allHold line.«when» m = .yes ∧
    ∀ j : Nat, j < i → ∀ line' : PrecedenceRow, r.table.rows[j]? = some line' →
      ∀ m' ∈ g.members, allHold line'.«when» m' = .no

/-- For a key of one field, `GroupReadK` says what `GroupRead` says. -/
theorem groupReadK_one {r : EachRule} {facts : List Fact} {ik : IdentityKey} {g : EachGroup} {w : String} :
    GroupReadK r facts [ik] g w ↔ GroupRead r facts ik g w := by
  constructor
  · intro h
    exact ⟨h.group, h.nullKey, h.members, h.key ik (List.mem_singleton.mpr rfl), h.line⟩
  · intro h
    refine ⟨h.group, h.nullKey, h.members, ?_, h.line⟩
    intro k hk
    rw [List.mem_singleton.mp hk]
    exact h.key

/-- A group of a row keyed on any list of fields with no expected entry, whose answer carries the word `w`, reads as
`GroupReadK` says. -/
theorem group_read_of_word_keys {r : EachRule} {facts : List Fact} {keys : List IdentityKey} {g : EachGroup}
    {w : String} (hd : AnswerNamesDistinct r.keys r.stamp r.expects)
    (hg : g ∈ groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ keys [])
    (hw : (answerOf r.row r.keys r.table r.stamp r.expects g).getV "word" = some w) : GroupReadK r facts keys g w := by
  obtain ⟨-, hnk, -, j, line, m, hj, hrw, -, hm, hmk, hmy, hbefore⟩ := answer_read hd hw
  refine ⟨hg, hnk, ?_, group_key_read_keys _ keys g hg hnk, j, line, m, hj, hrw, hm, hmk, hmy, hbefore⟩
  intro m' hm'
  have h1 : m' ∈ facts.filter (fun f => f.kind == r.relation) := group_members_sub _ keys [] g hg m' hm'
  obtain ⟨h2, h3⟩ := List.mem_filter.mp h1
  exact ⟨h2, beq_iff_eq.mp h3⟩

/-- An answer of a base row with no expected entry, keyed on any list of fields, that carries the word `w` is the
answer of a group that reads as `GroupReadK` says. -/
theorem base_answer_read_keys {r : EachRule} {facts : List Fact} {a : Fact} {w : String}
    (hex : r.expects = []) (hd : AnswerNamesDistinct r.keys r.stamp r.expects)
    (hsw : "word" ∉ (stampValues r.stamp).map (·.1)) (ha : a ∈ r.answers facts) (hw : a.getV "word" = some w) :
    ∃ g : EachGroup, GroupReadK r facts r.keys g w := by
  rcases mem_answers ha with ⟨g, hg, hga⟩ | hov
  · rw [hga] at hw
    rw [hex] at hg
    exact ⟨g, group_read_of_word_keys hd hg hw⟩
  · rw [hov, Fold.overCap_word_null r.row r.keys r.stamp r.expects hsw] at hw
    cases hw

/-- Where every answer of a base row keyed on one field or more, with no expected entry, carries a word, every fact
of the row's relation is a member of a group whose answer carries a word and that reads as `GroupReadK` says. -/
theorem base_read_keys {r : EachRule} {facts : List Fact} {ik : IdentityKey} {iks : List IdentityKey}
    (hkeys : r.keys = ik :: iks) (hex : r.expects = []) (hd : AnswerNamesDistinct r.keys r.stamp r.expects)
    (hsw : "word" ∉ (stampValues r.stamp).map (·.1))
    (hall : ∀ a ∈ r.answers facts, ∃ y : String, a.getV "word" = some y)
    {x : Fact} (hx : x ∈ facts) (hk : x.kind = r.relation) :
    ∃ (g : EachGroup) (a : Fact) (w : String), x ∈ g.members ∧ a ∈ r.answers facts ∧
      a.getV "word" = some w ∧ GroupReadK r facts r.keys g w := by
  have hcap := within_cap_of_words hsw hall
  have hxf : x ∈ facts.filter (fun f => f.kind == r.relation) := List.mem_filter.mpr ⟨hx, beq_iff_eq.mpr hk⟩
  obtain ⟨g, hg, hxg⟩ :=
    mem_group_of_mem_keys ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ ik iks x hxf
  have hgk : g ∈ groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys [] := by
    rw [hkeys]
    exact hg
  have hg' : g ∈ groupsOf ⟨facts.filter (fun f => f.kind == r.relation), r.order⟩ r.keys r.expects := by
    rw [hex]
    exact hgk
  have hans := answer_of_group hcap hg'
  obtain ⟨w, hw⟩ := hall _ hans
  exact ⟨g, _, w, hxg, hans, hw, group_read_of_word_keys hd hgk hw⟩

/-- A member of a group that reads as `GroupReadK` says shares, on each key field, one same text with a known fact
of the row's relation that meets the table line of the group's word and reads no on every line before it. -/
theorem group_read_member {r : EachRule} {facts : List Fact} {keys : List IdentityKey} {g : EachGroup}
    {w : String} (h : GroupReadK r facts keys g w) {x : Fact} (hx : x ∈ g.members) :
    ∃ (i : Nat) (line : PrecedenceRow) (m : Fact), r.table.rows[i]? = some line ∧ line.reason_ref = some w ∧
      m ∈ facts ∧ m.kind = r.relation ∧ m.status = .known ∧ allHold line.«when» m = .yes ∧
      (∀ k ∈ keys, ∃ s : String, x.getV k.field.name = some s ∧ m.getV k.field.name = some s) ∧
      ∀ j : Nat, j < i → ∀ line' : PrecedenceRow, r.table.rows[j]? = some line' → allHold line'.«when» m = .no := by
  obtain ⟨i, line, m, hi, hr, hm, hmk, hmy, hbefore⟩ := h.line
  obtain ⟨hmf, hmr⟩ := h.members m hm
  refine ⟨i, line, m, hi, hr, hmf, hmr, hmk, hmy, ?_, fun j hj line' hl => hbefore j hj line' hl m hm⟩
  intro k hk
  obtain ⟨s, hs⟩ := h.key k hk
  exact ⟨s, hs x hx, hs m hm⟩

end Assure.RuleSet
