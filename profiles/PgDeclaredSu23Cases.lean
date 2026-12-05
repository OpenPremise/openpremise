import profiles.PgDeclaredSu23Run
import profiles.PgDeclaredSu24Lines
import profiles.RuleSetRunKeys

/-! What the deciding row of the requirement SU-2's own rows and of the requirement SU-3's own rows reads of the
document's facts of `pd.su_case`, said of both lines at once (`Line` of profiles/PgDeclaredSu23Run.lean). The
deciding row of a line is the class row of its class (`cls`): row 0 of the superuser group for the server's files,
row 1 for all data. Under an obligation answered `holds`, every fact of `pd.su_case` of the document shares its role
and target with a known one of the document that meets the class's no-case line, or that has read its edges and is
a role that is no member, or a member that is stock, collected or listed (`case_read`); such a fact exists
(`case_exists`), and one of them read its edges and meets a line that carries `holds` (`holds_edges`). Under an
obligation answered `fails`, a known fact of the document is a member that is permitted unlisted, of a target class
outside the class's no-case set, not stock, not collected, and has read its edges (`fails_read`). The facts the
deciding row reads are those before it in the run; each fact of `pd.su_case` among them is the document's, since no
row of either list emits that kind.

THE MAIN THEOREM, IN ONE SENTENCE: were `case_read` false, an obligation of SU-2 or SU-3 answered `holds` could
stand in the run of the own rows while some fact of `pd.su_case` of the document shared its role and target with no
known fact of the document that meets a line which clears its case.

NOT ESTABLISHED HERE: what any of these readings means of a server, a snapshot or a declaration; that the facts are
true; what either requirement's answer means; that the run of the own rows is the run of the joined rule set. -/

namespace Assure.PgDeclaredSu23Cases

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSu23Run Assure.PgDeclaredSu24

/-- The class of target a line's deciding row decides: the server's files for SU-2, all data for SU-3. -/
def cls : Line → Cls
  | .su2 => .files
  | .su3 => .data

/-- A line's deciding row, at `place n` of its own list, is the class row of the line's class. -/
theorem deciding_row (n : Line) : row n (place n) = (cls n).row := by
  cases n <;> rfl

/-- The place of a line's deciding row is a place below 8. -/
theorem place_lt (n : Line) : place n < 8 := by
  cases n <;> decide

/-- A line's own list holds its deciding row at `place n`. -/
theorem deciding_at (n : Line) : (rows n)[place n]? = some (row n (place n)) :=
  row_at n (by have h := place_lt n; omega)

/-- A line's deciding row reads the kind `pd.su_case`. -/
theorem deciding_relation (n : Line) : (row n (place n)).relation = "pd.su_case" := by
  cases n <;> rfl

/-- The class row of a line's class keys on the two fields `role` and `target`. -/
theorem cls_keys (n : Line) : (cls n).row.keys = [⟨⟨"role"⟩, .string⟩, ⟨⟨"target"⟩, .string⟩] := by
  cases n <;> rfl

/-- No row of a line's own list emits the kind `pd.su_case`. -/
theorem case_not_emitted (n : Line) : "pd.su_case" ∉ emits n := by
  cases n <;> decide

/-- A fact of `pd.su_case` before a row of a line's own list is a fact of the document. -/
theorem case_in_doc (n : Line) {withheld : List String} {doc : List Fact} (i : Nat) {m : Fact}
    (hm : m ∈ (before n withheld doc i).facts) (hk : m.kind = "pd.su_case") : m ∈ doc :=
  lines_in_doc n i hm (by rw [hk]; exact case_not_emitted n)

/-- Under an obligation of a line answered `holds`: every fact of `pd.su_case` of the document shares its role and
target with a known fact of `pd.su_case` of the document that meets the no-case line of the line's class, or that
has read its edges (`edges_read` is a text outside the five of an edge set not read whole) and is a role that is no
member, or a member that is stock, collected, or listed. -/
theorem case_read (n : Line) {withheld : List String} {doc : List Fact} (hran : Ran n withheld doc "holds")
    {x : Fact} (hx : x ∈ doc) (hk : x.kind = "pd.su_case") :
    ∃ (r t : String) (m : Fact), x.getV "role" = some r ∧ x.getV "target" = some t ∧ m ∈ doc ∧
      m.kind = "pd.su_case" ∧ m.status = .known ∧ m.getV "role" = some r ∧ m.getV "target" = some t ∧
      ((∃ v, m.getV "target_class" = some v ∧ v ∈ (cls n).noCase) ∨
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
  have hclear : ∀ a ∈ (row n (place n)).answers (before n withheld doc (place n)).facts, Clear order "holds" a :=
    hran.clear (place n) (row n (place n)) (place_lt n) (deciding_at n)
  obtain ⟨⟨ik, iks, hkeys⟩, hex, hd, hsw⟩ := base_shape n (place_lt n) (deciding_at n)
  have hxf : x ∈ (before n withheld doc (place n)).facts := by
    obtain ⟨extra, hf, -⟩ := hran.prefix_facts (place n)
    rw [hf]
    exact List.mem_append_left _ hx
  obtain ⟨g, a, w, hxg, ha, hwa, hg⟩ := base_read_keys hkeys hex hd hsw (fun a ha => (hclear a ha).1) hxf
    (hk.trans (deciding_relation n).symm)
  have hw : w ∉ order.takeWhile (fun y => y != "holds") := fun hv => (hclear a ha).2 w hv hwa
  rw [deciding_row n] at hg
  obtain ⟨r, t, m, hxr, hxt, hm, hmk, hms, hmr, hmt, hcase⟩ := case_group_clear (cls n) hg hw hxg
  exact ⟨r, t, m, hxr, hxt, case_in_doc n (place n) hm hmk, hmk, hms, hmr, hmt, hcase⟩

/-- Under an obligation of a line answered `holds`, the document holds a fact of `pd.su_case`. -/
theorem case_exists (n : Line) {withheld : List String} {doc : List Fact} (hran : Ran n withheld doc "holds") :
    ∃ x ∈ doc, x.kind = "pd.su_case" := by
  obtain ⟨a, ha, hwa⟩ := deciding_answer n hran (Or.inl rfl)
  obtain ⟨-, hex, hd, hsw⟩ := base_shape n (place_lt n) (deciding_at n)
  obtain ⟨g, hg⟩ := base_answer_read_keys hex hd hsw ha hwa
  obtain ⟨_, _, m, -, -, hm, -⟩ := hg.line
  obtain ⟨hmf, hmk⟩ := hg.members m hm
  have hmk' : m.kind = "pd.su_case" := hmk.trans (deciding_relation n)
  exact ⟨m, case_in_doc n (place n) hmf hmk', hmk'⟩

/-- Under an obligation of a line answered `holds`, a known fact of `pd.su_case` of the document, of one role and
one target, has read its edges (`edges_read` is a text outside the five of an edge set not read whole): it is the
known member of a group of the deciding row that meets a line carrying `holds`, and the line of edges not read stands
before that line. -/
theorem holds_edges (n : Line) {withheld : List String} {doc : List Fact} (hran : Ran n withheld doc "holds") :
    ∃ (r t : String) (m : Fact), m ∈ doc ∧ m.kind = "pd.su_case" ∧ m.status = .known ∧
      m.getV "role" = some r ∧ m.getV "target" = some t ∧
      ∃ v, m.getV "edges_read" = some v ∧
        v ∉ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"] := by
  obtain ⟨a, ha, hwa⟩ := deciding_answer n hran (Or.inl rfl)
  obtain ⟨-, hex, hd, hsw⟩ := base_shape n (place_lt n) (deciding_at n)
  obtain ⟨g, hg⟩ := base_answer_read_keys hex hd hsw ha hwa
  rw [deciding_row n] at hg
  obtain ⟨-, -, m0, -, -, hm0, -⟩ := hg.line
  obtain ⟨i, line, m, hi, hr, hmf, hmr, hmk, -, hkm, hbefore⟩ := group_read_member hg hm0
  obtain ⟨r, -, hmr'⟩ := hkm ⟨⟨"role"⟩, .string⟩ (by rw [cls_keys n]; exact .head _)
  obtain ⟨t, -, hmt⟩ := hkm ⟨⟨"target"⟩, .string⟩ (by rw [cls_keys n]; exact .tail _ (.head _))
  have hrel : (cls n).row.relation = "pd.su_case" := by cases n <;> rfl
  obtain ⟨j, hj, hjl⟩ := case_edges_before (cls n) i line hi (Or.inl hr)
  obtain ⟨le, hle, hwe⟩ := Option.map_eq_some_iff.mp hjl
  have ne := hbefore j hj le hle
  rw [hwe] at ne
  have hmk' : m.kind = "pd.su_case" := hmr.trans hrel
  exact ⟨r, t, m, case_in_doc n (place n) hmf hmk', hmk', hmk, hmr', hmt, single_member_no ne⟩

/-- Under an obligation of a line answered `fails`: a known fact of `pd.su_case` of the document, of one role and one
target, is a member that is permitted unlisted, of a target class outside the no-case set of the line's class, not
stock, not collected, and has read its edges (`edges_read` is a text outside the five of an edge set not read
whole). -/
theorem fails_read (n : Line) {withheld : List String} {doc : List Fact} (hran : Ran n withheld doc "fails") :
    ∃ (r t : String) (m : Fact), m ∈ doc ∧ m.kind = "pd.su_case" ∧ m.status = .known ∧
      m.getV "role" = some r ∧ m.getV "target" = some t ∧
      m.getV "reach" = some "member" ∧ m.getV "permitted" = some "unlisted" ∧
      (∃ v, m.getV "target_class" = some v ∧ v ∉ (cls n).noCase) ∧
      (∃ v, m.getV "stock" = some v ∧ v ≠ "true") ∧ (∃ v, m.getV "collected" = some v ∧ v ≠ "true") ∧
      ∃ v, m.getV "edges_read" = some v ∧
        v ∉ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"] := by
  obtain ⟨a, ha, hwa⟩ := deciding_answer n hran (Or.inr rfl)
  obtain ⟨-, hex, hd, hsw⟩ := base_shape n (place_lt n) (deciding_at n)
  obtain ⟨g, hg⟩ := base_answer_read_keys hex hd hsw ha hwa
  rw [deciding_row n] at hg
  obtain ⟨r, t, m, hm, hmk, hrest⟩ := case_group_fails (cls n) hg
  exact ⟨r, t, m, case_in_doc n (place n) hm hmk, hmk, hrest⟩

end Assure.PgDeclaredSu23Cases
