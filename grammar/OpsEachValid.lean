import grammar.OpsEach

/-! Every output of the decision for each group is valid for its emit kind: the operator model's answers and its
over-cap fact, checked by the read's own check of a fact (`Fact.valid`) against the emit kind's declaration, under
hypotheses each of which the load holds by a refusal of its own: the answer kind declared as the answer's form asks
(`AnswerDecl`: the emit kind's declaration check), every word the table writes a word of the words file (the refusal of
a table word that is no word of the file), and every value the group's outer member carries under a copied name
admitted by the copy's operand (a copy declared with the relation operand's type and closed list, over a relation of
facts the read admits). The bounds on a word and on an expected entry's rule id are the words file's and the row
schema's patterns. -/

namespace Assure.Ops
open Assure.Vocab

/-- Two lists zipped, each pair agreeing by `f` and `g`, map to one list where their lengths are equal. -/
theorem map_eq_of_zip {α β γ : Type} (f : β → γ) (g : α → γ) :
    ∀ (xs : List α) (ys : List β), xs.length = ys.length → (∀ p ∈ xs.zip ys, f p.2 = g p.1) → ys.map f = xs.map g
  | [], [], _, _ => rfl
  | [], _ :: _, h, _ => by simp at h
  | _ :: _, [], h, _ => by simp at h
  | x :: xs, y :: ys, h, hp => by
    simp only [List.map_cons, List.cons.injEq]
    exact ⟨hp (x, y) (by simp), map_eq_of_zip f g xs ys (by simpa using h) (fun p hp' => hp p (by simp [hp']))⟩

/-- The declaration an answer kind of the decision for each group must have, against the row's keys, stamp and
expected list and the words file's list `ws`: its operands are the copied keys (`oc`, each an identity of the copied
name, nullable), the stamp fields (`os`, each an identity of its field that admits its literal), `word` (an optional
string value whose closed list is `ws`) and `missing` (an optional string note), in that order; it is no count kind
and no operand copies a count. -/
structure AnswerDecl (keys : List IdentityKey) (stamp : FieldMap) (expects : List Expected) (ws : List String)
    (k : KindDecl) where
  oc : List OperandDecl
  os : List OperandDecl
  ow : OperandDecl
  om : OperandDecl
  ops : k.operands = oc ++ os ++ [ow, om]
  lc : oc.length = (copiedKeys keys expects).length
  ls : os.length = (stampValues stamp).length
  copies : ∀ p ∈ (copiedKeys keys expects).zip oc, p.2.name = p.1 ∧ p.2.nullable = true ∧ p.2.sort = .identity
  stamps : ∀ p ∈ (stampValues stamp).zip os, p.2.name = p.1.1 ∧ p.2.sort = .identity ∧ p.2.admits p.1.2 = true
  word : ow.name = "word" ∧ ow.nullable = true ∧ ow.sort = .value ∧ ow.type = .string ∧ ow.enum = some ws
  missing : om.name = "missing" ∧ om.nullable = true ∧ om.sort = .note ∧ om.type = .string ∧ om.enum = none
  count : k.count = none
  noCopy : ∀ o ∈ k.operands, o.copy_of = none

/-- The check of one value against its operand, as `Fact.valid` reads it for a fact of status `st`. -/
def okAt (st : Status) (q : (String × Value) × OperandDecl) : Bool :=
  q.2.admits q.1.2 && (st != .known || q.2.nullable || q.1.2 != .null) && (st == .known || q.2.sort != .value || q.1.2 == .null)

theorem okAt_identity {st : Status} {q : (String × Value) × OperandDecl} (ha : q.2.admits q.1.2 = true)
    (hs : q.2.sort = .identity) (hn : q.2.nullable = true ∨ q.1.2 ≠ .null) : okAt st q = true := by
  unfold okAt; rw [ha, hs]
  rcases hn with h | h
  · simp [h]
  · cases hq : q.1.2 <;> simp_all

theorem admits_null (o : OperandDecl) : o.admits .null = true := by
  simp [OperandDecl.admits, Value.inBounds]

/-- THE STATEMENT: every answer of a row of the decision for each group is valid for the row's emit kind, where the
kind is declared as the answer's form asks (`AnswerDecl`), every word the table writes is a word of `ws` and of at most
4096 bytes, every expected entry's rule id is of at most 4096 bytes, and every value the group's outer member carries
under a copied name is admitted by the copy's operand. -/
theorem answer_valid (row : Row) (keys : List IdentityKey) (table : PrecedenceTable) (stamp : FieldMap)
    (expects : List Expected) (ws : List String) (k : KindDecl) (d : AnswerDecl keys stamp expects ws k)
    (hkind : k.kind = row.emit)
    (hwords : ∀ r ∈ table.rows, ∀ w, r.reason_ref = some w → w ∈ ws ∧ w.utf8ByteSize ≤ 4096)
    (hrule : ∀ e ∈ expects, e.rule_id.utf8ByteSize ≤ 4096) (g : EachGroup)
    (hout : ∀ x, g.outer = some x → ∀ p ∈ (copiedKeys keys expects).zip d.oc, ∀ v, x.value? p.1 = some v →
      p.2.admits v = true) :
    (answerOf row keys table stamp expects g).valid k = true := by
  have hcnt : ∀ o ∈ k.operands, (k.count != some o.name && o.copy_of.isNone) = true := by
    intro o ho; simp [d.count, d.noCopy o ho]
  unfold Fact.valid
  simp only [Bool.and_eq_true]
  refine ⟨⟨⟨?_, ?_⟩, ?_⟩, ?_⟩
  · simp [answerOf, hkind]
  · apply List.all_eq_true.mpr
    intro q hq
    have := hcnt q.2 (List.of_mem_zip hq).2
    simp only [Bool.or_eq_true]; exact Or.inl this
  · -- the names
    have h1 := map_eq_of_zip (·.name) id (copiedKeys keys expects) d.oc d.lc.symm (fun p hp => (d.copies p hp).1)
    have h2 := map_eq_of_zip (·.name) (·.1) (stampValues stamp) d.os d.ls.symm (fun p hp => (d.stamps p hp).1)
    simp only [answerOf, d.ops, List.map_append, List.map_map, List.map_cons, List.map_nil, beq_iff_eq]
    rw [h1, h2, d.word.1, d.missing.1]
    simp [Function.comp_def]
  · -- each value against its operand
    let c := eachCase table expects g
    let st : Status := match c with | .known _ _ => .known | _ => .uncertain
    have hst : (answerOf row keys table stamp expects g).status = st := rfl
    have hvals : (answerOf row keys table stamp expects g).values =
        (copiedKeys keys expects).map (fun n => (n, (g.outer.bind (·.value? n)).getD .null)) ++
          stampValues stamp ++ [("word", c.word), ("missing", c.note)] := rfl
    rw [hvals, hst, d.ops]
    rw [List.zip_append (by simp [d.lc, d.ls])]
    rw [List.zip_append (by simp [d.lc])]
    simp only [List.all_append, Bool.and_eq_true]
    refine ⟨⟨?_, ?_⟩, ?_⟩
    · apply List.all_eq_true.mpr
      intro q hq
      have hq' : ∃ p ∈ (copiedKeys keys expects).zip d.oc, q = ((p.1, (g.outer.bind (·.value? p.1)).getD .null), p.2) := by
        rw [List.zip_map_left] at hq
        obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hq
        exact ⟨p, hp, rfl⟩
      obtain ⟨p, hp, rfl⟩ := hq'
      have hc := d.copies p hp
      show okAt st _ = true
      apply okAt_identity _ hc.2.2 (Or.inl hc.2.1)
      simp only
      cases ho : g.outer with
      | none => simp [admits_null]
      | some x =>
        simp only [Option.bind_some]
        cases hv : x.value? p.1 with
        | none => simp [admits_null]
        | some v => simpa using hout x ho p hp v hv
    · apply List.all_eq_true.mpr
      intro q hq
      have hs := d.stamps q hq
      show okAt st q = true
      apply okAt_identity hs.2.2 hs.2.1
      right
      have : q.1 ∈ stampValues stamp := (List.of_mem_zip hq).1
      unfold stampValues at this
      obtain ⟨e, -, he⟩ := List.mem_filterMap.mp this
      cases hl : e.literal with
      | none => simp [hl] at he
      | some l => simp [hl] at he; rw [← he]; simp
    · obtain ⟨hwn, hwnull, hws, hwt, hwe⟩ := d.word
      obtain ⟨hmn, hmnull, hms, hmt, hme⟩ := d.missing
      simp only [List.zip_cons_cons, List.zip_nil_right, List.all_cons, List.all_nil, Bool.and_true, Bool.and_eq_true]
      constructor
      · -- word
        simp only [hwnull, hws, Bool.or_true, Bool.true_or]
        cases hc : c with
        | known r m =>
          have hk : eachCase table expects g = .known r m := hc
          have hr : r ∈ table.rows := by
            unfold eachCase at hk
            split at hk; · cases hk
            split at hk; · cases hk
            split at hk
            · rename_i r0 hfr
              split at hk
              · simp at hk; obtain ⟨rfl, -⟩ := hk
                obtain ⟨i, hi, -⟩ := firingRow_index g.members table.rows r0 hfr
                exact List.mem_of_getElem? hi
              · cases hk
            · cases hk
          simp only [EachCase.word]
          cases hw : r.reason_ref with
          | none => simp [admits_null]
          | some w =>
            have := hwords r hr w hw
            simp [OperandDecl.admits, Value.inBounds, Value.fits, hwt, hwe, this.1, this.2]
            show (match c with | .known _ _ => Status.known | _ => .uncertain) = .known
            rw [hc]
        | nullKey => simp [EachCase.word, admits_null]
        | missing e => simp [EachCase.word, admits_null]
        | notKnown => simp [EachCase.word, admits_null]
      · -- missing
        simp only [hmnull, hms, Bool.or_true, Bool.true_or]
        cases hc : c with
        | missing e =>
          have hk : eachCase table expects g = .missing e := hc
          have he : e ∈ expects := by
            unfold eachCase at hk
            split at hk; · cases hk
            split at hk
            · rename_i e0 hfu
              simp at hk; subst hk
              exact List.mem_of_find?_eq_some hfu
            · split at hk <;> (try split at hk) <;> cases hk
          simp [EachCase.note, OperandDecl.admits, Value.inBounds, Value.fits, hmt, hme, hrule e he]
        | nullKey => simp [EachCase.note, admits_null]
        | known r m => simp [EachCase.note, admits_null]
        | notKnown => simp [EachCase.note, admits_null]

/-- The over-cap fact of a row is valid for the row's emit kind, declared as the answer's form asks. -/
theorem overCap_valid (row : Row) (keys : List IdentityKey) (stamp : FieldMap) (expects : List Expected)
    (ws : List String) (k : KindDecl) (d : AnswerDecl keys stamp expects ws k) (hkind : k.kind = row.emit) :
    (overCapFact row keys stamp expects).valid k = true := by
  have hcnt : ∀ o ∈ k.operands, (k.count != some o.name && o.copy_of.isNone) = true := by
    intro o ho; simp [d.count, d.noCopy o ho]
  unfold Fact.valid
  simp only [Bool.and_eq_true]
  refine ⟨⟨⟨?_, ?_⟩, ?_⟩, ?_⟩
  · simp [overCapFact, hkind]
  · apply List.all_eq_true.mpr
    intro q hq
    have := hcnt q.2 (List.of_mem_zip hq).2
    simp only [Bool.or_eq_true]; exact Or.inl this
  · have h1 := map_eq_of_zip (·.name) id (copiedKeys keys expects) d.oc d.lc.symm (fun p hp => (d.copies p hp).1)
    have h2 := map_eq_of_zip (·.name) (·.1) (stampValues stamp) d.os d.ls.symm (fun p hp => (d.stamps p hp).1)
    simp only [overCapFact, d.ops, List.map_append, List.map_map, List.map_cons, List.map_nil, beq_iff_eq]
    rw [h1, h2, d.word.1, d.missing.1]
    simp [Function.comp_def]
  · have hvals : (overCapFact row keys stamp expects).values =
        (copiedKeys keys expects).map (fun n => (n, Value.null)) ++ stampValues stamp ++
          [("word", .null), ("missing", .null)] := rfl
    have hst : (overCapFact row keys stamp expects).status = .uncertain := rfl
    rw [hvals, hst, d.ops]
    rw [List.zip_append (by simp [d.lc, d.ls])]
    rw [List.zip_append (by simp [d.lc])]
    simp only [List.all_append, Bool.and_eq_true]
    refine ⟨⟨?_, ?_⟩, ?_⟩
    · apply List.all_eq_true.mpr
      intro q hq
      rw [List.zip_map_left] at hq
      obtain ⟨p, hp, rfl⟩ := List.mem_map.mp hq
      have hc := d.copies p hp
      show okAt .uncertain _ = true
      exact okAt_identity (admits_null _) hc.2.2 (Or.inl hc.2.1)
    · apply List.all_eq_true.mpr
      intro q hq
      have hs := d.stamps q hq
      show okAt .uncertain q = true
      apply okAt_identity hs.2.2 hs.2.1
      right
      have : q.1 ∈ stampValues stamp := (List.of_mem_zip hq).1
      unfold stampValues at this
      obtain ⟨e, -, he⟩ := List.mem_filterMap.mp this
      cases hl : e.literal with
      | none => simp [hl] at he
      | some l => simp [hl] at he; rw [← he]; simp
    · simp [admits_null, d.word.2.1, d.missing.2.1]

/-- THE STATEMENT, over the operator's whole output: every fact a row of the decision for each group writes, its
answers where its groups are at most its cap and its one over-cap fact where they are more, is of the row's emit kind
and valid for it, under the hypotheses of `answer_valid` for every group of the row. -/
theorem decideEach_valid (row : Row) (relation : Relation) (keys : List IdentityKey) (table : PrecedenceTable)
    (stamp : FieldMap) (expects : List Expected) (cap : Nat) (ws : List String) (k : KindDecl)
    (d : AnswerDecl keys stamp expects ws k) (hkind : k.kind = row.emit)
    (hwords : ∀ r ∈ table.rows, ∀ w, r.reason_ref = some w → w ∈ ws ∧ w.utf8ByteSize ≤ 4096)
    (hrule : ∀ e ∈ expects, e.rule_id.utf8ByteSize ≤ 4096)
    (hout : ∀ g ∈ groupsOf relation keys expects, ∀ x, g.outer = some x →
      ∀ p ∈ (copiedKeys keys expects).zip d.oc, ∀ v, x.value? p.1 = some v → p.2.admits v = true) :
    ∀ f ∈ (decideEach row relation keys table stamp expects cap).facts, f.kind = k.kind ∧ f.valid k = true := by
  intro f hf
  unfold decideEach at hf
  simp only at hf
  split at hf
  · obtain ⟨g, hg, rfl⟩ := List.mem_map.mp hf
    exact ⟨by simp [answerOf, hkind], answer_valid row keys table stamp expects ws k d hkind hwords hrule g (hout g hg)⟩
  · simp only [List.mem_singleton] at hf; subst hf
    exact ⟨by simp [overCapFact, hkind], overCap_valid row keys stamp expects ws k d hkind⟩

end Assure.Ops
