import profiles.PgDeclaredSu24
import profiles.PgDeclaredSu4Cases
import profiles.RuleSetAmong
import profiles.PgDeclaredSuperuserJoined

/-! THE STATEMENT OF SU-4 of profiles/PgDeclaredSu24.lean (`Statement4`), proved of the requirement's own list of
rows `own4` (profiles/PgDeclaredSuperuserJoined.lean), of every longer list that holds those rows among others under
the frame conditions of profiles/RuleSetAmong.lean, and of the joined run `joinedRun` with the joined member lookups.

The proof reads, under an answered obligation, what the two deciding rows read of the document's facts
(profiles/PgDeclaredSu4Cases.lean), and takes each read fact at its word (`FactsTrue`): under `holds`, every
membership path into a name of the pinned list at the declared major whose class is `other` is permitted, stock or
collected (`holds_other`), and every role other than the current owner that reaches the owner is permitted for
`pg_database_owner` (`holds_owner`); under `fails`, a fact of the class row's `fails` reading gives a witness
against the first part (`fails_other`), and one of the owner row's a witness against the second (`fails_owner`).
The collector's steps carry each to the server.

THE MAIN THEOREM, IN ONE SENTENCE: were `statement4_joined` false, a run of the joined rule set could answer SU-4
`holds` while a membership of the server outside the two limits, in another built-in role of the pinned list at the
declared major or in the current database's owner, goes unnamed by the declaration's `permitted` list, or answer
`fails` with no such membership to show.

NOT ESTABLISHED HERE: `RunIs`, `FactsTrue`, `CollectedMembers`, `CollectedOwner` and `DocumentCondition`, each
taken as the statement takes it; that the copied constants of profiles/PgDeclaredSu24.lean are the pinned list and
the maker's; that the pinned list names every built-in role of a server; anything of a word other than `holds` and
`fails`. -/

namespace Assure.PgDeclaredSu4Proof

open Assure.Vocab Assure.Ops Assure.RuleSet
open Assure.PgDeclaredSu24
open Assure.PgDeclaredSu4Run (Ran answered)
open Assure.PgDeclaredSu4Cases (case_read owner_read case_exists fails_read)
open Assure.PgDeclaredSuperuserJoined (own4 joinedRun joinedMembers inList own4_rows own_read_relation among4)

/-! ## Closed facts -/

/-- A text outside the five words of an edge set not read whole (`unread`, `row_unreadable`, `end_no_role`, `cycle`,
`over_bound`) is outside the three words the ends clause names. -/
theorem edges_three_read {v : String}
    (h : v ∉ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"]) :
    v ∉ ["unread", "row_unreadable", "end_no_role"] := by
  intro h3
  apply h
  simp only [List.mem_cons, List.not_mem_nil, or_false] at h3 ⊢
  rcases h3 with e | e | e <;> simp [e]

/-- A target whose class word is outside the no-case set of the class `other` is of class `other`. -/
theorem classOf_other {t : String} (h : classOf t ∉ Cls.other.noCase) : classOf t = "other" := by
  unfold classOf at h ⊢
  by_cases h1 : t ∈ serverFiles
  · rw [ite_eq_left h1] at h
    exact absurd (by decide : "server_files" ∈ Cls.other.noCase) h
  · rw [ite_eq_right h1] at h ⊢
    by_cases h2 : t ∈ allData
    · rw [ite_eq_left h2] at h
      exact absurd (by decide : "all_data" ∈ Cls.other.noCase) h
    · rw [ite_eq_right h2] at h ⊢
      by_cases h3 : t = dbo
      · rw [ite_eq_left h3] at h
        exact absurd (by decide : "database_owner" ∈ Cls.other.noCase) h
      · rw [ite_eq_right h3]

/-- A target whose class word is none of `server_files`, `all_data` and `other` is the owner's role. -/
theorem dbo_of_class {t : String} (h : classOf t ∉ ["server_files", "all_data", "other"]) : t = dbo := by
  unfold classOf at h
  by_cases h1 : t ∈ serverFiles
  · rw [ite_eq_left h1] at h
    exact absurd (by decide : "server_files" ∈ ["server_files", "all_data", "other"]) h
  · rw [ite_eq_right h1] at h
    by_cases h2 : t ∈ allData
    · rw [ite_eq_left h2] at h
      exact absurd (by decide : "all_data" ∈ ["server_files", "all_data", "other"]) h
    · rw [ite_eq_right h2] at h
      by_cases h3 : t = dbo
      · exact h3
      · rw [ite_eq_right h3] at h
        exact absurd (by decide : "other" ∈ ["server_files", "all_data", "other"]) h

/-! ## What the facts give under `holds` -/

/-- Under an obligation answered `holds`, with the facts true: every end of a row of the snapshot's membership list
is a name of its role list, the declared major is one of the five, and the document holds a fact of `pd.su_case`
for every name of the snapshot's role list with every name of the pinned list at the declared major. -/
theorem case_world {snap : Snapshot} {d : Declaration} {doc : List Fact} {withheld : List String}
    (htrue : FactsTrue snap d doc) (hran : Ran withheld doc "holds") :
    EndsListed snap ∧ d.major ∈ majors ∧ ∀ r' ∈ snap.roles, ∀ t' ∈ roster d.major, ∃ g ∈ doc,
      g.kind = "pd.su_case" ∧ g.getV "role" = some r' ∧ g.getV "target" = some t' := by
  obtain ⟨r, t, m, hm, hmk, hms, hmr, hmt, v, hv, hnot⟩ := case_exists hran
  obtain ⟨hcs, hends, -⟩ := htrue m hm hms hmk
  obtain ⟨hmaj, -, -, -, -, -, -, -, -, -, -, hall⟩ := hcs r t hmr hmt
  exact ⟨hends v hv (edges_three_read hnot), hmaj, hall⟩

/-- HOLDS, THE FIRST PART: under an obligation answered `holds`, the collector's step for the membership rows and
the facts true, every role that is a member, directly or through other roles, of a name of the pinned list at the
declared major whose class is `other`, and is not that name, is permitted for it, or the membership is under the
first or the second limit. -/
theorem holds_other {srv : Server} {snap : Snapshot} {d : Declaration} {doc : List Fact} {withheld : List String}
    (hcol : CollectedMembers srv snap) (htrue : FactsTrue snap d doc) (hran : Ran withheld doc "holds") :
    OtherStored srv snap d := by
  intro r t ht hc hne hreach
  have hsnap : Reaches snap.members r t := Reaches.mono (fun p hp => (hcol p).mpr hp) hreach
  obtain ⟨hends, -, hall⟩ := case_world htrue hran
  obtain ⟨c, hrc⟩ := hsnap.head
  obtain ⟨g, hg, hgk, hgr, hgt⟩ := hall r (hends _ hrc).1 t ht
  obtain ⟨r', t', m, hgr', hgt', hm, hmk, hms, hmr, hmt, hcase⟩ := case_read hran hg hgk
  have hr : r' = r := Option.some.inj (hgr'.symm.trans hgr)
  have htt : t' = t := Option.some.inj (hgt'.symm.trans hgt)
  subst hr
  subst htt
  obtain ⟨hcs, -, hcl⟩ := htrue m hm hms hmk
  obtain ⟨-, -, hcls, hlisted, -, hstk, -, hcoll, -, -, -, -⟩ := hcs r' t' hmr hmt
  obtain ⟨-, hnm, -, -⟩ := hcl r' t' hmr hmt
  rcases hcase with ⟨v, hv, hin⟩ | ⟨hno, -⟩ | ⟨-, hst, -⟩ | ⟨-, hco, -⟩ | ⟨-, hl, -⟩
  · exfalso
    rw [hcls] at hv
    rw [← Option.some.inj hv, hc] at hin
    exact absurd hin (by decide)
  · exact absurd ⟨hsnap, hne⟩ (hnm hno)
  · obtain ⟨h1, h2⟩ := hstk hst
    exact Or.inr (Or.inl ⟨h1, (hcol _).mp h2⟩)
  · obtain ⟨h1, h2⟩ := hcoll hco
    exact Or.inr (Or.inr ⟨(hcol _).mp h1, h2⟩)
  · exact Or.inl (hlisted hl)

/-- HOLDS, THE SECOND PART: under an obligation answered `holds`, the collector's steps for the membership rows and
for the owner, and the facts true, every role other than the server's owner of the current database that is a
member of that owner, directly or through other roles, is permitted for `pg_database_owner`. -/
theorem holds_owner {srv : Server} {snap : Snapshot} {d : Declaration} {doc : List Fact} {withheld : List String}
    (hcol : CollectedMembers srv snap) (hown : CollectedOwner srv snap) (htrue : FactsTrue snap d doc)
    (hran : Ran withheld doc "holds") : OwnerStored srv d := by
  intro o r ho hne hreach
  have hsnap : Reaches snap.members r o := Reaches.mono (fun p hp => (hcol p).mpr hp) hreach
  have hso : snap.owner = some o := hown.trans ho
  obtain ⟨hends, hmaj, hall⟩ := case_world htrue hran
  obtain ⟨c, hrc⟩ := hsnap.head
  obtain ⟨g, hg, hgk, hgr, hgt⟩ := hall r (hends _ hrc).1 dbo (dbo_on_roster d.major hmaj)
  obtain ⟨r', t', m, hgr', hgt', hm, hmk, hms, hmr, hmt, hcase⟩ := owner_read hran hg hgk
  have hr : r' = r := Option.some.inj (hgr'.symm.trans hgr)
  have htt : t' = dbo := Option.some.inj (hgt'.symm.trans hgt)
  subst hr
  subst htt
  obtain ⟨hcs, -, hcl⟩ := htrue m hm hms hmk
  obtain ⟨-, -, hcls, hlisted, -, -, -, -, -, hiso, hcur, -⟩ := hcs r' dbo hmr hmt
  obtain ⟨-, -, -, hnr⟩ := hcl r' dbo hmr hmt
  rcases hcase with ⟨v, hv, hin⟩ | ⟨his, ⟨v, hv, hv1, hv2⟩, -⟩ | ⟨hnot, ⟨v, hv, hv1, hv2⟩, -⟩ | ⟨-, hl, -, -⟩
  · exfalso
    rw [hcls] at hv
    rw [← Option.some.inj hv, classOf_dbo] at hin
    exact absurd hin (by decide)
  · exfalso
    obtain ⟨o', hdo, hso'⟩ := hcur v hv hv1 hv2
    rw [hiso his] at hdo
    rw [hso] at hso'
    exact hne ((Option.some.inj hdo).trans (Option.some.inj hso').symm)
  · exfalso
    obtain ⟨o', hdo, hso'⟩ := hcur v hv hv1 hv2
    rw [hso] at hso'
    have hoo : o = o' := Option.some.inj hso'
    subst hoo
    exact hnr hnot o hdo hsnap
  · exact hlisted hl

/-! ## What the facts give under `fails` -/

/-- FAILS, THE FIRST PART: a known fact of `pd.su_case` of the document that meets the class row's `fails` reading
at class `other`, under the collector's step for the membership rows and the facts true, gives a witness against
the first part of SU-4's sentence: a role that is a member of a name of the pinned list of class `other`, that
name's `permitted` list that does not name it, and neither limit covering the membership. -/
theorem fails_other {srv : Server} {snap : Snapshot} {d : Declaration} {doc : List Fact}
    (hcol : CollectedMembers srv snap) (htrue : FactsTrue snap d doc) {m : Fact} {r t : String} (hm : m ∈ doc)
    (hmk : m.kind = "pd.su_case") (hms : m.status = .known) (hmr : m.getV "role" = some r)
    (hmt : m.getV "target" = some t) (hreach : m.getV "reach" = some "member")
    (hperm : m.getV "permitted" = some "unlisted")
    (hcls : ∃ v, m.getV "target_class" = some v ∧ v ∉ Cls.other.noCase)
    (hstock : ∃ v, m.getV "stock" = some v ∧ v ≠ "true")
    (hcoll : ∃ v, m.getV "collected" = some v ∧ v ≠ "true") : OtherBroken srv snap d := by
  obtain ⟨hcs, -, hcl⟩ := htrue m hm hms hmk
  obtain ⟨-, hros, hcl', -, hunl, -, hnstk, -, hncol, -, -, -⟩ := hcs r t hmr hmt
  obtain ⟨hmem, -, -, -⟩ := hcl r t hmr hmt
  obtain ⟨hsnap, hne⟩ := hmem hreach
  obtain ⟨l, hl, hnot⟩ := hunl hperm
  obtain ⟨v, hv, hvn⟩ := hcls
  rw [hcl'] at hv
  rw [← Option.some.inj hv] at hvn
  obtain ⟨s, hs, hsn⟩ := hstock
  obtain ⟨k, hk, hkn⟩ := hcoll
  have hns := hnstk hreach s hs hsn
  have hnc := hncol hreach k hk hkn
  exact ⟨r, t, l, hros, classOf_other hvn, hne, Reaches.mono (fun p hp => (hcol p).mp hp) hsnap, hl, hnot,
    fun h => hns ⟨h.1, (hcol _).mpr h.2⟩, fun h => hnc ⟨(hcol _).mpr h.1, h.2⟩⟩

/-- FAILS, THE SECOND PART: a known fact of `pd.su_case` of the document that meets the owner row's `fails`
reading, under the collector's steps for the membership rows and for the owner and the facts true, gives a witness
against the second part of SU-4's sentence: the server's owner of the current database, a role other than it that
is a member of it, and the `permitted` list for `pg_database_owner` that does not name the role. -/
theorem fails_owner {srv : Server} {snap : Snapshot} {d : Declaration} {doc : List Fact}
    (hcol : CollectedMembers srv snap) (hown : CollectedOwner srv snap) (htrue : FactsTrue snap d doc) {m : Fact}
    {r t : String} (hm : m ∈ doc) (hmk : m.kind = "pd.su_case") (hms : m.status = .known)
    (hmr : m.getV "role" = some r) (hmt : m.getV "target" = some t)
    (hreach : m.getV "owner_reach" = some "reaches") (hperm : m.getV "permitted" = some "unlisted")
    (hcls : ∃ v, m.getV "target_class" = some v ∧ v ∉ ["server_files", "all_data", "other"])
    (hcur : ∃ v, m.getV "owner_current" = some v ∧ v ≠ "differs" ∧ v ∉ ["not_shown", "not_known"]) :
    OwnerBroken srv d := by
  obtain ⟨hcs, -, hcl⟩ := htrue m hm hms hmk
  obtain ⟨-, -, hcl', -, hunl, -, -, -, -, -, hcurs, -⟩ := hcs r t hmr hmt
  obtain ⟨-, -, hre, -⟩ := hcl r t hmr hmt
  obtain ⟨o, hdo, hne, hsnap⟩ := hre hreach
  obtain ⟨v, hv, hv1, hv2⟩ := hcur
  obtain ⟨o', hdo', hso'⟩ := hcurs v hv hv1 hv2
  have hoo : o' = o := Option.some.inj (hdo'.symm.trans hdo)
  subst hoo
  obtain ⟨c, hc, hcn⟩ := hcls
  rw [hcl'] at hc
  rw [← Option.some.inj hc] at hcn
  have htd : t = dbo := dbo_of_class hcn
  subst htd
  obtain ⟨l, hl, hnot⟩ := hunl hperm
  exact ⟨o', r, l, hown.symm.trans hso', hne, Reaches.mono (fun p hp => (hcol p).mp hp) hsnap, hl, hnot⟩

/-! ## The statement -/

/-- THE READING OF SU-4, of its own list of rows and any member lookups: for every server, snapshot, declaration
and document, under the collector's steps, the facts true, the condition on the document and the run being the
composition of the own list: where the run answers SU-4 `holds`, both parts of the sentence are true of the
server's membership rows and its owner; where it answers `fails`, there is a witness against one of the two. -/
theorem su4_reading_true (members : List Member) (srv : Server) (snap : Snapshot) (d : Declaration)
    (doc run : List Fact) (hcol : CollectedMembers srv snap) (hown : CollectedOwner srv snap)
    (htrue : FactsTrue snap d doc) (hdoc : DocumentCondition own4 members doc) (hrun : RunIs own4 doc run) :
    (Answers "SU-4" run "holds" → Su4Stored srv snap d) ∧ (Answers "SU-4" run "fails" → Su4Broken srv snap d) := by
  constructor
  · intro ha
    obtain ⟨withheld, hran⟩ := answered hdoc hrun ha (by decide)
    exact ⟨holds_other hcol htrue hran, holds_owner hcol hown htrue hran⟩
  · intro ha
    obtain ⟨withheld, hran⟩ := answered hdoc hrun ha (by decide)
    rcases fails_read hran with
      ⟨r, t, m, hm, hmk, hms, hmr, hmt, h1, h2, h3, h4, h5, -⟩ | ⟨r, t, m, hm, hmk, hms, hmr, hmt, h1, h2, h3, h4, -⟩
    · exact Or.inl (fails_other hcol htrue hm hmk hms hmr hmt h1 h2 h3 h4 h5)
    · exact Or.inr (fails_owner hcol hown htrue hm hmk hms hmr hmt h1 h2 h3 h4)

/-- THE STATEMENT OF SU-4 holds of the requirement's own list of rows, with any member lookups. -/
theorem statement4_own (members : List Member) : Statement4 own4 members :=
  fun srv snap d doc run hcol hown htrue hdoc hrun =>
    su4_reading_true members srv snap d doc run hcol hown htrue hdoc hrun

/-- THE STATEMENT OF SU-4 holds of every longer list of rows `T`, with any member lookups, whose rows that meet the
test `own` are the own list in its order, and whose other rows meet the frame conditions of
profiles/RuleSetAmong.lean (`OwnAmong`): they emit no kind an own row reads, and stamp no obligation `SU-4`. -/
theorem statement4_among (own : EachRule → Bool) {T : List EachRule} {members : List Member}
    (hrows : T.filter own = own4) (h : OwnAmong own4 "SU-4" own T) : Statement4 T members := by
  intro srv snap d doc run hcol hown htrue hdoc hrun
  obtain ⟨run', hrun', hsub, hback⟩ :=
    obligation_among own hrows (fun a ha => own_read_relation a (List.mem_append_right _ ha)) h hrun
  have hmem : ∀ r ∈ own4, r ∈ T := by
    intro r hr
    rw [← hrows] at hr
    exact (List.mem_filter.mp hr).1
  have hdoc' : DocumentCondition own4 members doc :=
    ⟨fun f hf r hr => hdoc.no_answer_kind f hf r (hmem r hr), hdoc.asker_once⟩
  have hs := su4_reading_true members srv snap d doc run' hcol hown htrue hdoc' hrun'
  have hans : ∀ w : String, Answers "SU-4" run w → Answers "SU-4" run' w := by
    rintro w ⟨o, ho, hk, hst, hob, hw⟩
    exact ⟨o, hback o ho hk hob, hk, hst, hob, hw⟩
  exact ⟨fun ha => hs.1 (hans "holds" ha), fun ha => hs.2 (hans "fails" ha)⟩

/-- THE STATEMENT OF SU-4 holds of the joined run of the two superuser groups' rule sets, with their joined member
lookups. -/
theorem statement4_joined : Statement4 joinedRun joinedMembers :=
  statement4_among (inList own4) own4_rows among4

end Assure.PgDeclaredSu4Proof
