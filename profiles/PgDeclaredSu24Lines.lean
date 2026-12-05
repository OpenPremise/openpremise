import profiles.PgDeclaredSuperuser24Rules
import profiles.RuleSetRun
import profiles.RuleSetRunKeys

/-! What the lines of the superuser group's four case rows give: closed facts of the printed rule term
profiles/PgDeclaredSuperuser24Rules.lean about its rows 0 to 3 (`su2`, `su3`, `su4`, `su4o`), which decide each
case of a role and a target. Rows 0, 1 and 2 are one row each for a class of target (`Cls`: the server's files,
all data, any other target); row 3 is the owner row of the class other.

For each of the four rows: its keys, its expected entries, that no copied name is `word` or `missing`, and that its
stamp names no `word`. Then, for the three class rows, `case_clear_lines` (each line carries a word the order lists
before `holds`, or it is one of the five lines that can clear a case, with that line's tests) and
`case_fails_before` (the one line that carries `fails` has the tests `reach` member and `permitted` unlisted, and
the lines of the class's no-case set, of a stock membership and of a collected membership stand before it). For the
owner row, `owner_clear_lines`, `owner_before` (every line carrying `holds` or `fails` has the line of an owner
that differs, and the line of an owner not shown or not known, before it) and `owner_fails_before` (the one line
that carries `fails` has the tests `owner_reach` reaches and `permitted` unlisted, and the no-case line and the two
owner lines stand before it). Each statement names a line by its tests, not by its rank, so that a moved rank keeps
it.

If `case_fails_before` were false, a class row could answer `fails` for a case whose target is of no case for that
class, or whose membership is stock or collected.

NOT ESTABLISHED HERE: what a run of the rule set reads of a group of facts under these lines; what any requirement's
sentence says; that the facts are true of a server. -/

namespace Assure.PgDeclaredSu24

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The three classes of target a class row decides: the server's files, all data, and any other target. -/
inductive Cls
  | files
  | data
  | other

/-- The class row of each class: row 0 (`su2`) for the server's files, row 1 (`su3`) for all data, row 2 (`su4`)
for any other target. -/
def Cls.row : Cls → EachRule
  | .files => Assure.PgDeclaredSuperuser24Rules.rule0
  | .data => Assure.PgDeclaredSuperuser24Rules.rule1
  | .other => Assure.PgDeclaredSuperuser24Rules.rule2

/-- The target classes of no case for each class row, as its first line lists them. -/
def Cls.noCase : Cls → List String
  | .files => ["all_data", "database_owner", "other"]
  | .data => ["server_files", "database_owner", "other"]
  | .other => ["server_files", "all_data", "database_owner"]

/-! ## Closed facts of each of the four case rows -/

/-- Row 0 keys on the two fields `role` and `target`. -/
theorem rule0_keys :
    Assure.PgDeclaredSuperuser24Rules.rule0.keys = [⟨⟨"role"⟩, .string⟩, ⟨⟨"target"⟩, .string⟩] := rfl

/-- Row 0 has no expected entry. -/
theorem rule0_expects : Assure.PgDeclaredSuperuser24Rules.rule0.expects = [] := rfl

/-- No copied key or stamp field of row 0 is named `word` or `missing`. -/
theorem rule0_distinct :
    AnswerNamesDistinct Assure.PgDeclaredSuperuser24Rules.rule0.keys Assure.PgDeclaredSuperuser24Rules.rule0.stamp
      Assure.PgDeclaredSuperuser24Rules.rule0.expects := by
  unfold AnswerNamesDistinct
  decide

/-- Row 0's stamp names no field `word`. -/
theorem rule0_stamp : "word" ∉ (stampValues Assure.PgDeclaredSuperuser24Rules.rule0.stamp).map (·.1) := by decide

/-- Row 1 keys on the two fields `role` and `target`. -/
theorem rule1_keys :
    Assure.PgDeclaredSuperuser24Rules.rule1.keys = [⟨⟨"role"⟩, .string⟩, ⟨⟨"target"⟩, .string⟩] := rfl

/-- Row 1 has no expected entry. -/
theorem rule1_expects : Assure.PgDeclaredSuperuser24Rules.rule1.expects = [] := rfl

/-- No copied key or stamp field of row 1 is named `word` or `missing`. -/
theorem rule1_distinct :
    AnswerNamesDistinct Assure.PgDeclaredSuperuser24Rules.rule1.keys Assure.PgDeclaredSuperuser24Rules.rule1.stamp
      Assure.PgDeclaredSuperuser24Rules.rule1.expects := by
  unfold AnswerNamesDistinct
  decide

/-- Row 1's stamp names no field `word`. -/
theorem rule1_stamp : "word" ∉ (stampValues Assure.PgDeclaredSuperuser24Rules.rule1.stamp).map (·.1) := by decide

/-- Row 2 keys on the two fields `role` and `target`. -/
theorem rule2_keys :
    Assure.PgDeclaredSuperuser24Rules.rule2.keys = [⟨⟨"role"⟩, .string⟩, ⟨⟨"target"⟩, .string⟩] := rfl

/-- Row 2 has no expected entry. -/
theorem rule2_expects : Assure.PgDeclaredSuperuser24Rules.rule2.expects = [] := rfl

/-- No copied key or stamp field of row 2 is named `word` or `missing`. -/
theorem rule2_distinct :
    AnswerNamesDistinct Assure.PgDeclaredSuperuser24Rules.rule2.keys Assure.PgDeclaredSuperuser24Rules.rule2.stamp
      Assure.PgDeclaredSuperuser24Rules.rule2.expects := by
  unfold AnswerNamesDistinct
  decide

/-- Row 2's stamp names no field `word`. -/
theorem rule2_stamp : "word" ∉ (stampValues Assure.PgDeclaredSuperuser24Rules.rule2.stamp).map (·.1) := by decide

/-- Row 3 keys on the two fields `role` and `target`. -/
theorem rule3_keys :
    Assure.PgDeclaredSuperuser24Rules.rule3.keys = [⟨⟨"role"⟩, .string⟩, ⟨⟨"target"⟩, .string⟩] := rfl

/-- Row 3 has no expected entry. -/
theorem rule3_expects : Assure.PgDeclaredSuperuser24Rules.rule3.expects = [] := rfl

/-- No copied key or stamp field of row 3 is named `word` or `missing`. -/
theorem rule3_distinct :
    AnswerNamesDistinct Assure.PgDeclaredSuperuser24Rules.rule3.keys Assure.PgDeclaredSuperuser24Rules.rule3.stamp
      Assure.PgDeclaredSuperuser24Rules.rule3.expects := by
  unfold AnswerNamesDistinct
  decide

/-- Row 3's stamp names no field `word`. -/
theorem rule3_stamp : "word" ∉ (stampValues Assure.PgDeclaredSuperuser24Rules.rule3.stamp).map (·.1) := by decide

/-! ## The lines of the three class rows -/

/-- Each line of a class row carries a word the order lists before `holds`, or it is the line of the class's
no-case set, or one of the four lines of a role that is no member, a stock membership, a collected membership or a
listed one, with that line's tests. -/
theorem case_clear_lines (c : Cls) : ∀ line ∈ c.row.table.rows,
    (∃ v ∈ Assure.PgDeclaredSuperuser24Rules.words.order.takeWhile (fun y => y != "holds"),
      line.reason_ref = some v) ∨
    line.«when» = [⟨.member, ⟨"target_class"⟩, "", c.noCase, none⟩] ∨
    line.«when» = [⟨.literal, ⟨"reach"⟩, "not_member", [], none⟩] ∨
    line.«when» = [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"stock"⟩, "true", [], none⟩] ∨
    line.«when» = [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"collected"⟩, "true", [], none⟩] ∨
    line.«when» = [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"permitted"⟩, "listed", [], none⟩] := by
  cases c <;> decide

/-- A line of a class row that carries `fails` has the tests `reach` member and `permitted` unlisted, and before
its place stand the line of the class's no-case set, the line of a stock membership and the line of a collected
membership. -/
theorem case_fails_before (c : Cls) : ∀ (i : Nat) (line : PrecedenceRow),
    c.row.table.rows[i]? = some line → line.reason_ref = some "fails" →
    line.«when» = [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"permitted"⟩, "unlisted", [], none⟩] ∧
    ∃ j1 j10 j11 : Nat, j1 < i ∧ j10 < i ∧ j11 < i ∧
      (c.row.table.rows[j1]?).map (·.«when») = some [⟨.member, ⟨"target_class"⟩, "", c.noCase, none⟩] ∧
      (c.row.table.rows[j10]?).map (·.«when») =
        some [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"stock"⟩, "true", [], none⟩] ∧
      (c.row.table.rows[j11]?).map (·.«when») =
        some [⟨.literal, ⟨"reach"⟩, "member", [], none⟩, ⟨.literal, ⟨"collected"⟩, "true", [], none⟩] := by
  intro i line h hf
  obtain ⟨hi, rfl⟩ := List.getElem?_eq_some_iff.mp h
  cases c
  · have h12 : i = 12 := by
      revert hi hf
      revert i
      decide
    subst h12
    exact ⟨rfl, 0, 8, 9, by decide, by decide, by decide, rfl, rfl, rfl⟩
  · have h12 : i = 12 := by
      revert hi hf
      revert i
      decide
    subst h12
    exact ⟨rfl, 0, 8, 9, by decide, by decide, by decide, rfl, rfl, rfl⟩
  · have h13 : i = 13 := by
      revert hi hf
      revert i
      decide
    subst h13
    exact ⟨rfl, 0, 9, 10, by decide, by decide, by decide, rfl, rfl, rfl⟩

/-! ## The lines of the owner row -/

/-- Each line of the owner row carries a word the order lists before `holds`, or it is the line of its no-case set
or one of the three lines of an owner, a role that does not reach the owner, or a reach that is listed, with that
line's tests. -/
theorem owner_clear_lines : ∀ line ∈ Assure.PgDeclaredSuperuser24Rules.rule3.table.rows,
    (∃ v ∈ Assure.PgDeclaredSuperuser24Rules.words.order.takeWhile (fun y => y != "holds"),
      line.reason_ref = some v) ∨
    line.«when» = [⟨.member, ⟨"target_class"⟩, "", ["server_files", "all_data", "other"], none⟩] ∨
    line.«when» = [⟨.literal, ⟨"owner_reach"⟩, "is_owner", [], none⟩] ∨
    line.«when» = [⟨.literal, ⟨"owner_reach"⟩, "not_reaches", [], none⟩] ∨
    line.«when» =
      [⟨.literal, ⟨"owner_reach"⟩, "reaches", [], none⟩, ⟨.literal, ⟨"permitted"⟩, "listed", [], none⟩] := by
  decide

/-- Before the place of each line of the owner row that carries `holds` or `fails` stand the line of an owner that
differs and the line of an owner that is not shown or not known. -/
theorem owner_before : ∀ (i : Nat) (line : PrecedenceRow),
    Assure.PgDeclaredSuperuser24Rules.rule3.table.rows[i]? = some line →
    (line.reason_ref = some "holds" ∨ line.reason_ref = some "fails") →
    ∃ j9 j10 : Nat, j9 < i ∧ j10 < i ∧
      (Assure.PgDeclaredSuperuser24Rules.rule3.table.rows[j9]?).map (·.«when») =
        some [⟨.literal, ⟨"owner_current"⟩, "differs", [], none⟩] ∧
      (Assure.PgDeclaredSuperuser24Rules.rule3.table.rows[j10]?).map (·.«when») =
        some [⟨.member, ⟨"owner_current"⟩, "", ["not_shown", "not_known"], none⟩] := by
  intro i line h hw
  obtain ⟨hi, rfl⟩ := List.getElem?_eq_some_iff.mp h
  have h10 : 10 ≤ i := by
    revert hi hw
    revert i
    decide
  exact ⟨8, 9, by omega, by omega, rfl, rfl⟩

/-- A line of the owner row that carries `fails` has the tests `owner_reach` reaches and `permitted` unlisted, and
before its place stand the line of its no-case set, the line of an owner that differs and the line of an owner
that is not shown or not known. -/
theorem owner_fails_before : ∀ (i : Nat) (line : PrecedenceRow),
    Assure.PgDeclaredSuperuser24Rules.rule3.table.rows[i]? = some line → line.reason_ref = some "fails" →
    line.«when» =
      [⟨.literal, ⟨"owner_reach"⟩, "reaches", [], none⟩, ⟨.literal, ⟨"permitted"⟩, "unlisted", [], none⟩] ∧
    ∃ j1 j9 j10 : Nat, j1 < i ∧ j9 < i ∧ j10 < i ∧
      (Assure.PgDeclaredSuperuser24Rules.rule3.table.rows[j1]?).map (·.«when») =
        some [⟨.member, ⟨"target_class"⟩, "", ["server_files", "all_data", "other"], none⟩] ∧
      (Assure.PgDeclaredSuperuser24Rules.rule3.table.rows[j9]?).map (·.«when») =
        some [⟨.literal, ⟨"owner_current"⟩, "differs", [], none⟩] ∧
      (Assure.PgDeclaredSuperuser24Rules.rule3.table.rows[j10]?).map (·.«when») =
        some [⟨.member, ⟨"owner_current"⟩, "", ["not_shown", "not_known"], none⟩] := by
  intro i line h hf
  obtain ⟨hi, rfl⟩ := List.getElem?_eq_some_iff.mp h
  have h13 : i = 13 := by
    revert hi hf
    revert i
    decide
  subst h13
  exact ⟨rfl, 0, 8, 9, by decide, by decide, by decide, rfl, rfl, rfl⟩

/-! ## What a read group of a case row gives

The line of edges not read (`edges_read` in the five texts of an edge set that was not read whole) stands before
every line of each of the four rows that carries `holds` or `fails`. Of a group whose answer carries a word that the
order does not list before `holds`, each member shares its role and target with a known fact that meets the no-case
line, or that has read its edges and meets one of the lines that clear a case. Of a group whose answer carries
`fails`, a known fact meets the `fails` line, has read its edges and reads no on the no-case line and on each earlier
line that would clear it. -/

/-- Before the place of each line of a class row that carries `holds` or `fails` stands the line of edges not read:
`edges_read` in `unread`, `row_unreadable`, `end_no_role`, `cycle`, `over_bound`. -/
theorem case_edges_before (c : Cls) : ∀ (i : Nat) (line : PrecedenceRow),
    c.row.table.rows[i]? = some line → (line.reason_ref = some "holds" ∨ line.reason_ref = some "fails") →
    ∃ j : Nat, j < i ∧ (c.row.table.rows[j]?).map (·.«when») =
      some [⟨.member, ⟨"edges_read"⟩, "",
        ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"], none⟩] := by
  intro i line h hw
  obtain ⟨hi, rfl⟩ := List.getElem?_eq_some_iff.mp h
  cases c
  · have h5 : 5 ≤ i := by
      revert hi hw
      revert i
      decide
    exact ⟨4, by omega, rfl⟩
  · have h5 : 5 ≤ i := by
      revert hi hw
      revert i
      decide
    exact ⟨4, by omega, rfl⟩
  · have h6 : 6 ≤ i := by
      revert hi hw
      revert i
      decide
    exact ⟨5, by omega, rfl⟩

/-- Before the place of each line of the owner row that carries `holds` or `fails` stands the line of edges not
read: `edges_read` in `unread`, `row_unreadable`, `end_no_role`, `cycle`, `over_bound`. -/
theorem owner_edges_before : ∀ (i : Nat) (line : PrecedenceRow),
    Assure.PgDeclaredSuperuser24Rules.rule3.table.rows[i]? = some line →
    (line.reason_ref = some "holds" ∨ line.reason_ref = some "fails") →
    ∃ j : Nat, j < i ∧ (Assure.PgDeclaredSuperuser24Rules.rule3.table.rows[j]?).map (·.«when») =
      some [⟨.member, ⟨"edges_read"⟩, "",
        ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"], none⟩] := by
  intro i line h hw
  obtain ⟨hi, rfl⟩ := List.getElem?_eq_some_iff.mp h
  have h6 : 6 ≤ i := by
    revert hi hw
    revert i
    decide
  exact ⟨5, by omega, rfl⟩

/-- Of a group of a class row whose answer carries a word `w` that the order does not list before `holds`: each
member shares its role and target with a known fact of `pd.su_case` of the facts that meets the class's no-case
line, or that has read its edges (`edges_read` is a text outside the five of an edge set not read whole) and is a
role that is no member, or a member that is stock, collected, or listed. -/
theorem case_group_clear (c : Cls) {facts : List Fact} {g : EachGroup} {w : String}
    (h : GroupReadK c.row facts c.row.keys g w)
    (hw : w ∉ Assure.PgDeclaredSuperuser24Rules.words.order.takeWhile (fun y => y != "holds"))
    {x : Fact} (hx : x ∈ g.members) :
    ∃ (r t : String) (m : Fact), x.getV "role" = some r ∧ x.getV "target" = some t ∧ m ∈ facts ∧
      m.kind = "pd.su_case" ∧ m.status = .known ∧ m.getV "role" = some r ∧ m.getV "target" = some t ∧
      ((∃ v, m.getV "target_class" = some v ∧ v ∈ c.noCase) ∨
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
  have hrel : c.row.relation = "pd.su_case" := by cases c <;> rfl
  have hkeys : c.row.keys = [⟨⟨"role"⟩, .string⟩, ⟨⟨"target"⟩, .string⟩] := by cases c <;> rfl
  have hword : ∀ (c' : Cls) (i : Nat) (hi : i < c'.row.table.rows.length),
      (∀ v ∈ Assure.PgDeclaredSuperuser24Rules.words.order.takeWhile (fun y => y != "holds"),
        c'.row.table.rows[i].reason_ref ≠ some v) →
      c'.row.table.rows[i].«when» = [⟨.member, ⟨"target_class"⟩, "", c'.noCase, none⟩] ∨
        c'.row.table.rows[i].reason_ref = some "holds" := by
    intro c'
    cases c' <;> decide
  obtain ⟨i, line, m, hi, hr, hmf, hmr, hmk, hmy, hkm, hbefore⟩ := group_read_member h hx
  obtain ⟨r, hxr, hmr'⟩ := hkm ⟨⟨"role"⟩, .string⟩ (by rw [hkeys]; exact .head _)
  obtain ⟨t, hxt, hmt⟩ := hkm ⟨⟨"target"⟩, .string⟩ (by rw [hkeys]; exact .tail _ (.head _))
  refine ⟨r, t, m, hxr, hxt, hmf, hmr.trans hrel, hmk, hmr', hmt, ?_⟩
  have hnot : ∀ v ∈ Assure.PgDeclaredSuperuser24Rules.words.order.takeWhile (fun y => y != "holds"),
      line.reason_ref ≠ some v := by
    intro v hv hlv
    rw [hr] at hlv
    rw [Option.some.inj hlv] at hw
    exact hw hv
  obtain ⟨hil, hline⟩ := List.getElem?_eq_some_iff.mp hi
  subst hline
  rcases hword c i hil hnot with h0 | hh
  · rw [h0] at hmy
    exact Or.inl (member_yes (allHold_yes hmy _ (.head _)))
  · obtain ⟨j, hj, hjl⟩ := case_edges_before c i _ hi (Or.inl hh)
    obtain ⟨line', hl', hlw⟩ := Option.map_eq_some_iff.mp hjl
    have hno := hbefore j hj line' hl'
    rw [hlw] at hno
    have hE := single_member_no hno
    rcases case_clear_lines c _ (List.getElem_mem hil) with ⟨v, hv, hlv⟩ | h0 | h9 | h10 | h11 | h12
    · exact absurd hlv (hnot v hv)
    · rw [h0] at hmy
      exact Or.inl (member_yes (allHold_yes hmy _ (.head _)))
    · rw [h9] at hmy
      exact Or.inr (Or.inl ⟨literal_yes (allHold_yes hmy _ (.head _)), hE⟩)
    · rw [h10] at hmy
      exact Or.inr (Or.inr (Or.inl ⟨literal_yes (allHold_yes hmy _ (.head _)),
        literal_yes (allHold_yes hmy _ (.tail _ (.head _))), hE⟩))
    · rw [h11] at hmy
      exact Or.inr (Or.inr (Or.inr (Or.inl ⟨literal_yes (allHold_yes hmy _ (.head _)),
        literal_yes (allHold_yes hmy _ (.tail _ (.head _))), hE⟩)))
    · rw [h12] at hmy
      exact Or.inr (Or.inr (Or.inr (Or.inr ⟨literal_yes (allHold_yes hmy _ (.head _)),
        literal_yes (allHold_yes hmy _ (.tail _ (.head _))), hE⟩)))

/-- Of a group of a class row whose answer carries `fails`: a known fact of `pd.su_case` of the facts, of one role
and one target, is a member that is permitted unlisted, of a target class outside the class's no-case set, not
stock, not collected, and has read its edges (`edges_read` is a text outside the five of an edge set not read
whole). -/
theorem case_group_fails (c : Cls) {facts : List Fact} {g : EachGroup}
    (h : GroupReadK c.row facts c.row.keys g "fails") :
    ∃ (r t : String) (m : Fact), m ∈ facts ∧ m.kind = "pd.su_case" ∧ m.status = .known ∧
      m.getV "role" = some r ∧ m.getV "target" = some t ∧
      m.getV "reach" = some "member" ∧ m.getV "permitted" = some "unlisted" ∧
      (∃ v, m.getV "target_class" = some v ∧ v ∉ c.noCase) ∧
      (∃ v, m.getV "stock" = some v ∧ v ≠ "true") ∧ (∃ v, m.getV "collected" = some v ∧ v ≠ "true") ∧
      ∃ v, m.getV "edges_read" = some v ∧
        v ∉ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"] := by
  have hrel : c.row.relation = "pd.su_case" := by cases c <;> rfl
  have hkeys : c.row.keys = [⟨⟨"role"⟩, .string⟩, ⟨⟨"target"⟩, .string⟩] := by cases c <;> rfl
  obtain ⟨-, -, m0, -, -, hm0, -⟩ := h.line
  obtain ⟨i, line, m, hi, hr, hmf, hmr, hmk, hmy, hkm, hbefore⟩ := group_read_member h hm0
  obtain ⟨r, -, hmr'⟩ := hkm ⟨⟨"role"⟩, .string⟩ (by rw [hkeys]; exact .head _)
  obtain ⟨t, -, hmt⟩ := hkm ⟨⟨"target"⟩, .string⟩ (by rw [hkeys]; exact .tail _ (.head _))
  obtain ⟨hwhen, j1, j10, j11, hj1, hj10, hj11, hl1, hl10, hl11⟩ := case_fails_before c i line hi hr
  obtain ⟨j, hj, hjl⟩ := case_edges_before c i line hi (Or.inr hr)
  rw [hwhen] at hmy
  have hreach : m.getV "reach" = some "member" := literal_yes (allHold_yes hmy _ (.head _))
  have hperm : m.getV "permitted" = some "unlisted" := literal_yes (allHold_yes hmy _ (.tail _ (.head _)))
  obtain ⟨l1, hl1', hw1⟩ := Option.map_eq_some_iff.mp hl1
  have n1 := hbefore j1 hj1 l1 hl1'
  rw [hw1] at n1
  obtain ⟨l10, hl10', hw10⟩ := Option.map_eq_some_iff.mp hl10
  have n10 := hbefore j10 hj10 l10 hl10'
  rw [hw10] at n10
  obtain ⟨l11, hl11', hw11⟩ := Option.map_eq_some_iff.mp hl11
  have n11 := hbefore j11 hj11 l11 hl11'
  rw [hw11] at n11
  obtain ⟨le, hle, hwe⟩ := Option.map_eq_some_iff.mp hjl
  have ne := hbefore j hj le hle
  rw [hwe] at ne
  have hstock : ∃ v, m.getV "stock" = some v ∧ v ≠ "true" := by
    rcases two_literals_no n10 with ⟨y, hy, hne⟩ | hs
    · rw [hreach] at hy
      exact absurd (Option.some.inj hy).symm hne
    · exact hs
  have hcoll : ∃ v, m.getV "collected" = some v ∧ v ≠ "true" := by
    rcases two_literals_no n11 with ⟨y, hy, hne⟩ | hs
    · rw [hreach] at hy
      exact absurd (Option.some.inj hy).symm hne
    · exact hs
  exact ⟨r, t, m, hmf, hmr.trans hrel, hmk, hmr', hmt, hreach, hperm, single_member_no n1, hstock, hcoll,
    single_member_no ne⟩

/-- Of a group of the owner row whose answer carries a word `w` that the order does not list before `holds`: each
member shares its role and target with a known fact of `pd.su_case` of the facts that meets the row's no-case
line, or whose owner is shown, known and does not differ, that has read its edges (`edges_read` is a text outside
the five of an edge set not read whole), and that is the owner, does not reach the owner, or reaches it and is
listed. -/
theorem owner_group_clear {facts : List Fact} {g : EachGroup} {w : String}
    (h : GroupReadK Assure.PgDeclaredSuperuser24Rules.rule3 facts Assure.PgDeclaredSuperuser24Rules.rule3.keys g w)
    (hw : w ∉ Assure.PgDeclaredSuperuser24Rules.words.order.takeWhile (fun y => y != "holds"))
    {x : Fact} (hx : x ∈ g.members) :
    ∃ (r t : String) (m : Fact), x.getV "role" = some r ∧ x.getV "target" = some t ∧ m ∈ facts ∧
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
  have hword : ∀ (i : Nat) (hi : i < Assure.PgDeclaredSuperuser24Rules.rule3.table.rows.length),
      (∀ v ∈ Assure.PgDeclaredSuperuser24Rules.words.order.takeWhile (fun y => y != "holds"),
        Assure.PgDeclaredSuperuser24Rules.rule3.table.rows[i].reason_ref ≠ some v) →
      Assure.PgDeclaredSuperuser24Rules.rule3.table.rows[i].«when» =
          [⟨.member, ⟨"target_class"⟩, "", ["server_files", "all_data", "other"], none⟩] ∨
        Assure.PgDeclaredSuperuser24Rules.rule3.table.rows[i].reason_ref = some "holds" := by
    decide
  obtain ⟨i, line, m, hi, hr, hmf, hmr, hmk, hmy, hkm, hbefore⟩ := group_read_member h hx
  obtain ⟨r, hxr, hmr'⟩ := hkm ⟨⟨"role"⟩, .string⟩ (.head _)
  obtain ⟨t, hxt, hmt⟩ := hkm ⟨⟨"target"⟩, .string⟩ (.tail _ (.head _))
  refine ⟨r, t, m, hxr, hxt, hmf, hmr, hmk, hmr', hmt, ?_⟩
  have hnot : ∀ v ∈ Assure.PgDeclaredSuperuser24Rules.words.order.takeWhile (fun y => y != "holds"),
      line.reason_ref ≠ some v := by
    intro v hv hlv
    rw [hr] at hlv
    rw [Option.some.inj hlv] at hw
    exact hw hv
  obtain ⟨hil, hline⟩ := List.getElem?_eq_some_iff.mp hi
  subst hline
  rcases hword i hil hnot with h0 | hh
  · rw [h0] at hmy
    exact Or.inl (member_yes (allHold_yes hmy _ (.head _)))
  · obtain ⟨j, hj, hjl⟩ := owner_edges_before i _ hi (Or.inl hh)
    obtain ⟨line', hl', hlw⟩ := Option.map_eq_some_iff.mp hjl
    have hno := hbefore j hj line' hl'
    rw [hlw] at hno
    have hE := single_member_no hno
    obtain ⟨j9, j10, hj9, hj10, hl9, hl10⟩ := owner_before i _ hi (Or.inl hh)
    obtain ⟨l9, hl9', hw9⟩ := Option.map_eq_some_iff.mp hl9
    have n9 := hbefore j9 hj9 l9 hl9'
    rw [hw9] at n9
    obtain ⟨l10, hl10', hw10⟩ := Option.map_eq_some_iff.mp hl10
    have n10 := hbefore j10 hj10 l10 hl10'
    rw [hw10] at n10
    have hO : ∃ v, m.getV "owner_current" = some v ∧ v ≠ "differs" ∧ v ∉ ["not_shown", "not_known"] := by
      obtain ⟨a, ha, hna⟩ := single_literal_no n9
      obtain ⟨b, hb, hnb⟩ := single_member_no n10
      rw [ha] at hb
      have hab : a = b := Option.some.inj hb
      subst hab
      exact ⟨a, ha, hna, hnb⟩
    rcases owner_clear_lines _ (List.getElem_mem hil) with ⟨v, hv, hlv⟩ | h0 | h11 | h12 | h13
    · exact absurd hlv (hnot v hv)
    · rw [h0] at hmy
      exact Or.inl (member_yes (allHold_yes hmy _ (.head _)))
    · rw [h11] at hmy
      exact Or.inr (Or.inl ⟨literal_yes (allHold_yes hmy _ (.head _)), hO, hE⟩)
    · rw [h12] at hmy
      exact Or.inr (Or.inr (Or.inl ⟨literal_yes (allHold_yes hmy _ (.head _)), hO, hE⟩))
    · rw [h13] at hmy
      exact Or.inr (Or.inr (Or.inr ⟨literal_yes (allHold_yes hmy _ (.head _)),
        literal_yes (allHold_yes hmy _ (.tail _ (.head _))), hO, hE⟩))

/-- Of a group of the owner row whose answer carries `fails`: a known fact of `pd.su_case` of the facts, of one role
and one target, reaches the owner, is permitted unlisted, is of a target class outside the row's no-case set, has
an owner that is shown, known and does not differ, and has read its edges (`edges_read` is a text outside the five
of an edge set not read whole). -/
theorem owner_group_fails {facts : List Fact} {g : EachGroup}
    (h : GroupReadK Assure.PgDeclaredSuperuser24Rules.rule3 facts Assure.PgDeclaredSuperuser24Rules.rule3.keys g
      "fails") :
    ∃ (r t : String) (m : Fact), m ∈ facts ∧ m.kind = "pd.su_case" ∧ m.status = .known ∧
      m.getV "role" = some r ∧ m.getV "target" = some t ∧
      m.getV "owner_reach" = some "reaches" ∧ m.getV "permitted" = some "unlisted" ∧
      (∃ v, m.getV "target_class" = some v ∧ v ∉ ["server_files", "all_data", "other"]) ∧
      (∃ v, m.getV "owner_current" = some v ∧ v ≠ "differs" ∧ v ∉ ["not_shown", "not_known"]) ∧
      ∃ v, m.getV "edges_read" = some v ∧
        v ∉ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"] := by
  obtain ⟨-, -, m0, -, -, hm0, -⟩ := h.line
  obtain ⟨i, line, m, hi, hr, hmf, hmr, hmk, hmy, hkm, hbefore⟩ := group_read_member h hm0
  obtain ⟨r, -, hmr'⟩ := hkm ⟨⟨"role"⟩, .string⟩ (.head _)
  obtain ⟨t, -, hmt⟩ := hkm ⟨⟨"target"⟩, .string⟩ (.tail _ (.head _))
  obtain ⟨hwhen, j1, j9, j10, hj1, hj9, hj10, hl1, hl9, hl10⟩ := owner_fails_before i line hi hr
  obtain ⟨j, hj, hjl⟩ := owner_edges_before i line hi (Or.inr hr)
  rw [hwhen] at hmy
  obtain ⟨l1, hl1', hw1⟩ := Option.map_eq_some_iff.mp hl1
  have n1 := hbefore j1 hj1 l1 hl1'
  rw [hw1] at n1
  obtain ⟨l9, hl9', hw9⟩ := Option.map_eq_some_iff.mp hl9
  have n9 := hbefore j9 hj9 l9 hl9'
  rw [hw9] at n9
  obtain ⟨l10, hl10', hw10⟩ := Option.map_eq_some_iff.mp hl10
  have n10 := hbefore j10 hj10 l10 hl10'
  rw [hw10] at n10
  obtain ⟨le, hle, hwe⟩ := Option.map_eq_some_iff.mp hjl
  have ne := hbefore j hj le hle
  rw [hwe] at ne
  have hO : ∃ v, m.getV "owner_current" = some v ∧ v ≠ "differs" ∧ v ∉ ["not_shown", "not_known"] := by
    obtain ⟨a, ha, hna⟩ := single_literal_no n9
    obtain ⟨b, hb, hnb⟩ := single_member_no n10
    rw [ha] at hb
    have hab : a = b := Option.some.inj hb
    subst hab
    exact ⟨a, ha, hna, hnb⟩
  exact ⟨r, t, m, hmf, hmr, hmk, hmr', hmt, literal_yes (allHold_yes hmy _ (.head _)),
    literal_yes (allHold_yes hmy _ (.tail _ (.head _))), single_member_no n1, hO, single_member_no ne⟩

end Assure.PgDeclaredSu24
