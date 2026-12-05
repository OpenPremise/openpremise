import profiles.PgDeclaredSu4Run
import profiles.PgDeclaredSu24Lines

/-! What the two deciding rows of the requirement SU-4 read of the document's facts of `pd.su_case`, under an
obligation of SU-4 answered `holds` or `fails`: the class row `su4` (row 2 of profiles/PgDeclaredSuperuser24Rules.lean,
the class row at class `other`) at place 2 of the own list `own4`, and the owner row `su4o` (row 3) at place 4. They
are the counterparts, for these two rows, of `role_read`, `role_exists` and `fails_read` of
profiles/PgDeclaredSu1Proof.lean, the run being that of profiles/PgDeclaredSu4Run.lean (`Ran`) and the readings
those of the group lemmas of profiles/PgDeclaredSu24Lines.lean, each of a fact of the document itself.

Under `holds`: every fact of `pd.su_case` of the document shares its role and target with a known fact of the
document that meets a clear reading of the class row (`case_read`), and with one that meets a clear reading of the
owner row (`owner_read`); and the document holds a known fact of `pd.su_case` that has read its edges
(`case_exists`). Under `fails`: a known fact of the document meets the class row's `fails` reading or the owner
row's (`fails_read`).

THE MAIN THEOREM, IN ONE SENTENCE: were `case_read` false, a run of SU-4's rows could answer `holds` while a fact of
`pd.su_case` of the document shares its role and target with no known fact of the document that the class row reads
as of no case for class `other`, as no member, or as a stock, collected or listed member having read its edges.

NOT ESTABLISHED HERE: that the evaluator's run is the composition (`RunIs` is taken as given); that a fact says
anything true of a snapshot, a declaration or a server; what the requirement's sentence says, or that an answer
means it. -/

namespace Assure.PgDeclaredSu4Cases

open Assure.Vocab Assure.Ops Assure.RuleSet
open Assure.PgDeclaredSu4Run
open Assure.PgDeclaredSu24 (Cls Cls.row Cls.noCase)
open Assure.PgDeclaredSuperuserJoined (own4)

/-- No row of the own list emits the kind `pd.su_case`. -/
theorem case_not_emitted : "pd.su_case" ∉ emits := by
  rw [emits_eq]
  decide

/-- A fact of `pd.su_case` that stands before a row of the own list is a fact of the document. -/
theorem case_in_doc {withheld : List String} {doc : List Fact} {w : String} (hran : Ran withheld doc w) (i : Nat)
    {x : Fact} (hx : x ∈ (before withheld doc i).facts) (hk : x.kind = "pd.su_case") : x ∈ doc :=
  lines_in_doc hran i hx (by rw [hk]; exact case_not_emitted)

/-- A fact of the document stands before every row of the own list. -/
theorem doc_before {withheld : List String} {doc : List Fact} (i : Nat) {x : Fact} (hx : x ∈ doc) :
    x ∈ (before withheld doc i).facts := by
  obtain ⟨extra, hfacts, -⟩ := prefix_facts withheld doc i
  rw [hfacts]
  exact List.mem_append_left _ hx

/-- Under an obligation answered `holds`: every fact of `pd.su_case` of the document shares its role and target
with a known fact of `pd.su_case` of the document that meets the class row's no-case line at class `other`, or that
has read its edges and is a role that is no member, or a member that is stock, collected, or listed. -/
theorem case_read {withheld : List String} {doc : List Fact} (hran : Ran withheld doc "holds") {x : Fact}
    (hx : x ∈ doc) (hk : x.kind = "pd.su_case") :
    ∃ (r t : String) (m : Fact), x.getV "role" = some r ∧ x.getV "target" = some t ∧ m ∈ doc ∧
      m.kind = "pd.su_case" ∧ m.status = .known ∧ m.getV "role" = some r ∧ m.getV "target" = some t ∧
      ((∃ v, m.getV "target_class" = some v ∧ v ∈ Cls.other.noCase) ∨
       (m.getV "reach" = some "not_member" ∧
          ∃ v, m.getV "edges_read" = some v ∧
            v ∉ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"]) ∨
       (m.getV "reach" = some "member" ∧ m.getV "stock" = some "true" ∧
          ∃ v, m.getV "edges_read" = some v ∧
            v ∉ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"]) ∨
       (m.getV "reach" = some "member" ∧ m.getV "collected" = some "true" ∧
          ∃ v, m.getV "edges_read" = some v ∧
            v ∉ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"]) ∨
       (m.getV "reach" = some "member" ∧ m.getV "permitted" = some "listed" ∧
          ∃ v, m.getV "edges_read" = some v ∧
            v ∉ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"])) := by
  have hclear : ∀ a ∈ Assure.PgDeclaredSuperuser24Rules.rule2.answers (before withheld doc 2).facts,
      Clear Assure.PgDeclaredSuperuser24Rules.words.order "holds" a := hran.clear 2 _ (by decide) rfl
  obtain ⟨g, a, w, hxg, ha, hwa, hg⟩ :=
    base_read_keys Assure.PgDeclaredSu24.rule2_keys Assure.PgDeclaredSu24.rule2_expects
      Assure.PgDeclaredSu24.rule2_distinct Assure.PgDeclaredSu24.rule2_stamp
      (fun a ha => (hclear a ha).1) (doc_before 2 hx) hk
  have hw : w ∉ Assure.PgDeclaredSuperuser24Rules.words.order.takeWhile (fun y => y != "holds") := by
    intro hv
    exact (hclear a ha).2 w hv hwa
  obtain ⟨r, t, m, hxr, hxt, hm, hmk, hms, hmr, hmt, hcase⟩ :=
    Assure.PgDeclaredSu24.case_group_clear Cls.other hg hw hxg
  exact ⟨r, t, m, hxr, hxt, case_in_doc hran 2 hm hmk, hmk, hms, hmr, hmt, hcase⟩

/-- Under an obligation answered `holds`: every fact of `pd.su_case` of the document shares its role and target
with a known fact of `pd.su_case` of the document that meets the owner row's no-case line, or whose owner is shown,
known and does not differ, that has read its edges, and that is the owner, does not reach the owner, or reaches it
and is listed. -/
theorem owner_read {withheld : List String} {doc : List Fact} (hran : Ran withheld doc "holds") {x : Fact}
    (hx : x ∈ doc) (hk : x.kind = "pd.su_case") :
    ∃ (r t : String) (m : Fact), x.getV "role" = some r ∧ x.getV "target" = some t ∧ m ∈ doc ∧
      m.kind = "pd.su_case" ∧ m.status = .known ∧ m.getV "role" = some r ∧ m.getV "target" = some t ∧
      ((∃ v, m.getV "target_class" = some v ∧ v ∈ ["server_files", "all_data", "other"]) ∨
       (m.getV "owner_reach" = some "is_owner" ∧
          (∃ v, m.getV "owner_current" = some v ∧ v ≠ "differs" ∧ v ∉ ["not_shown", "not_known"]) ∧
          ∃ v, m.getV "edges_read" = some v ∧
            v ∉ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"]) ∨
       (m.getV "owner_reach" = some "not_reaches" ∧
          (∃ v, m.getV "owner_current" = some v ∧ v ≠ "differs" ∧ v ∉ ["not_shown", "not_known"]) ∧
          ∃ v, m.getV "edges_read" = some v ∧
            v ∉ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"]) ∨
       (m.getV "owner_reach" = some "reaches" ∧ m.getV "permitted" = some "listed" ∧
          (∃ v, m.getV "owner_current" = some v ∧ v ≠ "differs" ∧ v ∉ ["not_shown", "not_known"]) ∧
          ∃ v, m.getV "edges_read" = some v ∧
            v ∉ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"])) := by
  have hclear : ∀ a ∈ Assure.PgDeclaredSuperuser24Rules.rule3.answers (before withheld doc 4).facts,
      Clear Assure.PgDeclaredSuperuser24Rules.words.order "holds" a := hran.clear 4 _ (by decide) rfl
  obtain ⟨g, a, w, hxg, ha, hwa, hg⟩ :=
    base_read_keys Assure.PgDeclaredSu24.rule3_keys Assure.PgDeclaredSu24.rule3_expects
      Assure.PgDeclaredSu24.rule3_distinct Assure.PgDeclaredSu24.rule3_stamp
      (fun a ha => (hclear a ha).1) (doc_before 4 hx) hk
  have hw : w ∉ Assure.PgDeclaredSuperuser24Rules.words.order.takeWhile (fun y => y != "holds") := by
    intro hv
    exact (hclear a ha).2 w hv hwa
  obtain ⟨r, t, m, hxr, hxt, hm, hmk, hms, hmr, hmt, hcase⟩ :=
    Assure.PgDeclaredSu24.owner_group_clear hg hw hxg
  exact ⟨r, t, m, hxr, hxt, case_in_doc hran 4 hm hmk, hmk, hms, hmr, hmt, hcase⟩

/-- Under an obligation answered `holds`: the document holds a known fact of `pd.su_case`, of a role and a target,
that has read its edges (`edges_read` is a text outside the five of an edge set not read whole). -/
theorem case_exists {withheld : List String} {doc : List Fact} (hran : Ran withheld doc "holds") :
    ∃ (r t : String) (m : Fact), m ∈ doc ∧ m.kind = "pd.su_case" ∧ m.status = .known ∧
      m.getV "role" = some r ∧ m.getV "target" = some t ∧
      ∃ v, m.getV "edges_read" = some v ∧
        v ∉ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"] := by
  rcases deciding_answer hran (Or.inl rfl) with ⟨a, ha, hwa⟩ | ⟨a, ha, hwa⟩
  · obtain ⟨g, hg⟩ := base_answer_read_keys Assure.PgDeclaredSu24.rule2_expects
      Assure.PgDeclaredSu24.rule2_distinct Assure.PgDeclaredSu24.rule2_stamp ha hwa
    obtain ⟨i, line, m, hi, hlr, hm, hms, -, hbefore⟩ := hg.line
    obtain ⟨hmf, hmk⟩ := hg.members m hm
    obtain ⟨r, hr⟩ := hg.key ⟨⟨"role"⟩, .string⟩ (by rw [Assure.PgDeclaredSu24.rule2_keys]; exact .head _)
    obtain ⟨t, ht⟩ :=
      hg.key ⟨⟨"target"⟩, .string⟩ (by rw [Assure.PgDeclaredSu24.rule2_keys]; exact .tail _ (.head _))
    obtain ⟨j, hj, hjl⟩ := Assure.PgDeclaredSu24.case_edges_before Cls.other i line hi (Or.inl hlr)
    obtain ⟨le, hle, hwe⟩ := Option.map_eq_some_iff.mp hjl
    have ne := hbefore j hj le hle m hm
    rw [hwe] at ne
    exact ⟨r, t, m, case_in_doc hran 2 hmf hmk, hmk, hms, hr m hm, ht m hm, single_member_no ne⟩
  · obtain ⟨g, hg⟩ := base_answer_read_keys Assure.PgDeclaredSu24.rule3_expects
      Assure.PgDeclaredSu24.rule3_distinct Assure.PgDeclaredSu24.rule3_stamp ha hwa
    obtain ⟨i, line, m, hi, hlr, hm, hms, -, hbefore⟩ := hg.line
    obtain ⟨hmf, hmk⟩ := hg.members m hm
    obtain ⟨r, hr⟩ := hg.key ⟨⟨"role"⟩, .string⟩ (by rw [Assure.PgDeclaredSu24.rule3_keys]; exact .head _)
    obtain ⟨t, ht⟩ :=
      hg.key ⟨⟨"target"⟩, .string⟩ (by rw [Assure.PgDeclaredSu24.rule3_keys]; exact .tail _ (.head _))
    obtain ⟨j, hj, hjl⟩ := Assure.PgDeclaredSu24.owner_edges_before i line hi (Or.inl hlr)
    obtain ⟨le, hle, hwe⟩ := Option.map_eq_some_iff.mp hjl
    have ne := hbefore j hj le hle m hm
    rw [hwe] at ne
    exact ⟨r, t, m, case_in_doc hran 4 hmf hmk, hmk, hms, hr m hm, ht m hm, single_member_no ne⟩

/-- Under an obligation answered `fails`: a known fact of `pd.su_case` of the document, of one role and one target,
meets the class row's `fails` reading at class `other` (a member, permitted unlisted, of a target class outside the
class's no-case set, not stock, not collected, its edges read), or meets the owner row's (it reaches the owner, is
permitted unlisted, is of a target class outside the row's no-case set, its owner shown, known and not differing,
its edges read). -/
theorem fails_read {withheld : List String} {doc : List Fact} (hran : Ran withheld doc "fails") :
    (∃ (r t : String) (m : Fact), m ∈ doc ∧ m.kind = "pd.su_case" ∧ m.status = .known ∧
      m.getV "role" = some r ∧ m.getV "target" = some t ∧
      m.getV "reach" = some "member" ∧ m.getV "permitted" = some "unlisted" ∧
      (∃ v, m.getV "target_class" = some v ∧ v ∉ Cls.other.noCase) ∧
      (∃ v, m.getV "stock" = some v ∧ v ≠ "true") ∧ (∃ v, m.getV "collected" = some v ∧ v ≠ "true") ∧
      ∃ v, m.getV "edges_read" = some v ∧
        v ∉ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"]) ∨
    (∃ (r t : String) (m : Fact), m ∈ doc ∧ m.kind = "pd.su_case" ∧ m.status = .known ∧
      m.getV "role" = some r ∧ m.getV "target" = some t ∧
      m.getV "owner_reach" = some "reaches" ∧ m.getV "permitted" = some "unlisted" ∧
      (∃ v, m.getV "target_class" = some v ∧ v ∉ ["server_files", "all_data", "other"]) ∧
      (∃ v, m.getV "owner_current" = some v ∧ v ≠ "differs" ∧ v ∉ ["not_shown", "not_known"]) ∧
      ∃ v, m.getV "edges_read" = some v ∧
        v ∉ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"]) := by
  rcases deciding_answer hran (Or.inr rfl) with ⟨a, ha, hwa⟩ | ⟨a, ha, hwa⟩
  · obtain ⟨g, hg⟩ := base_answer_read_keys Assure.PgDeclaredSu24.rule2_expects
      Assure.PgDeclaredSu24.rule2_distinct Assure.PgDeclaredSu24.rule2_stamp ha hwa
    obtain ⟨r, t, m, hm, hmk, hrest⟩ := Assure.PgDeclaredSu24.case_group_fails Cls.other hg
    exact Or.inl ⟨r, t, m, case_in_doc hran 2 hm hmk, hmk, hrest⟩
  · obtain ⟨g, hg⟩ := base_answer_read_keys Assure.PgDeclaredSu24.rule3_expects
      Assure.PgDeclaredSu24.rule3_distinct Assure.PgDeclaredSu24.rule3_stamp ha hwa
    obtain ⟨r, t, m, hm, hmk, hrest⟩ := Assure.PgDeclaredSu24.owner_group_fails hg
    exact Or.inr ⟨r, t, m, case_in_doc hran 4 hm hmk, hmk, hrest⟩

end Assure.PgDeclaredSu4Cases
