import profiles.PgDeclaredSu23Cases
import profiles.PgDeclaredSu24
import profiles.RuleSetAmong
import profiles.PgDeclaredSuperuserJoined

/-! The proof of the statements of SU-2 and SU-3 of profiles/PgDeclaredSu24.lean, said of both lines at once
(`Line` of profiles/PgDeclaredSu23Run.lean): `statement_own` of each line's own rows, `statement_among` of every
longer list whose rows that meet a test are the own rows and whose other rows meet the conditions of
profiles/RuleSetAmong.lean, and `statement2_joined`, `statement3_joined` of the joined rule set. The targets of a
line (`targets`) are the server-file roles for SU-2 and the read-all and write-all roles for SU-3.

The proof goes from the deciding row's reading (profiles/PgDeclaredSu23Cases.lean) to the sentence. Under `holds`:
one known fact read its edges, so by `EndsSays` every end of a membership row is a listed role; by `CaseSays` the
declared major is one of the five and the facts stand for every listed role with every name of the pinned list
(`case_covers`); a role that reaches a target is the member of a row, so its fact stands, and the known fact it
shares its role and target with is of the target's class, is a member by `ClosureSays`, is under no limit, since a
limit is of a role of class `other` (`no_exemption`), and so reads `permitted` listed: the declaration names it
(`holds_stored`). Under `fails`: the fact the deciding row reads is a member, by `ClosureSays` and the collector's
step a member of the server's rows (`reach_of_case`), of a target of the line by its class, and its `permitted`
unlisted gives the declaration's list that does not name it (`fails_stored`).

THE MAIN THEOREM, IN ONE SENTENCE: were `statement_own` false, a run of SU-2's or SU-3's own rows, under the four
hypotheses of `StatementOf`, could answer `holds` while some role is a member, directly or through other roles, of
one of the line's targets that the declaration's `permitted` list for it does not name, or answer `fails` with no
role, target and list to show.

NOT ESTABLISHED HERE: `RunIs`, `FactsTrue`, `CollectedMembers` and `DocumentCondition` (the statement file names the
work of each); that the evaluator runs the joined rule set as the scheduler's model orders it; anything of a word
other than `holds` and `fails`; anything of SU-4. -/

namespace Assure.PgDeclaredSu23Proof

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSu23Run Assure.PgDeclaredSu24
  Assure.PgDeclaredSu23Cases Assure.PgDeclaredSuperuserJoined

/-- The targets of a line's sentence: the three server-file and server-program roles for SU-2, the two read-all and
write-all roles for SU-3. -/
def targets : Line → List String
  | .su2 => serverFiles
  | .su3 => allData

/-! ## Closed facts of the targets and the classes -/

/-- The class word `other` is in the no-case set of a line's class. -/
theorem other_noCase (n : Line) : "other" ∈ (cls n).noCase := by
  cases n <;> decide

/-- The class word of each target of a line is outside the no-case set of the line's class. -/
theorem targets_class (n : Line) : ∀ t ∈ targets n, classOf t ∉ (cls n).noCase := by
  cases n
  · intro t ht
    rw [classOf_serverFiles t ht]
    decide
  · intro t ht
    rw [classOf_allData t ht]
    decide

/-- A name whose class word is outside the no-case set of a line's class is a target of the line. -/
theorem mem_targets (n : Line) {t : String} (h : classOf t ∉ (cls n).noCase) : t ∈ targets n := by
  unfold classOf at h
  cases n
  · by_cases h1 : t ∈ serverFiles
    · exact h1
    · exfalso
      apply h
      simp only [h1, ↓reduceIte]
      split
      · decide
      · split <;> decide
  · by_cases h1 : t ∈ serverFiles
    · exfalso
      apply h
      simp only [h1, ↓reduceIte]
      decide
    · by_cases h2 : t ∈ allData
      · exact h2
      · exfalso
        apply h
        simp only [h1, h2, ↓reduceIte]
        split <;> decide

/-- The targets of a line are names of the pinned list at each of the five majors. -/
theorem targets_roster (n : Line) : ∀ m ∈ majors, ∀ t ∈ targets n, t ∈ roster m := by
  cases n
  · exact serverFiles_on_roster
  · exact allData_on_roster

/-- Every row of a line's own list reads the kind its relation names. -/
theorem rows_read_relation (n : Line) : ∀ a ∈ rows n, a.relation ∈ a.reads := by
  cases n
  · intro a ha
    exact own_read_relation a (List.mem_append_left _ (List.mem_append_left _ ha))
  · intro a ha
    exact own_read_relation a (List.mem_append_left _ (List.mem_append_right _ ha))

/-! ## What a fact gives, and the limits -/

/-- A known fact of `pd.su_case` of the document that reads `reach` member, under the facts true of the snapshot and
the collector's step for the membership rows: its role is a member of its target, directly or through other roles,
by the server's rows, and is not its target. -/
theorem reach_of_case {srv : Server} {snap : Snapshot} {d : Declaration} {doc : List Fact}
    (hcol : CollectedMembers srv snap) (htrue : FactsTrue snap d doc) {m : Fact} {r t : String} (hm : m ∈ doc)
    (hmk : m.kind = "pd.su_case") (hms : m.status = .known) (hr : m.getV "role" = some r)
    (ht : m.getV "target" = some t) (hreach : m.getV "reach" = some "member") :
    Reaches srv.members r t ∧ r ≠ t := by
  obtain ⟨h, hne⟩ := ((htrue m hm hms hmk).2.2 r t hr ht).1 hreach
  exact ⟨Reaches.mono (fun p hp => (hcol p).mp hp) h, hne⟩

/-- Neither limit of SU-4 covers a membership in a name whose class word is not `other`. -/
theorem limits_other {d : Declaration} {snap : Snapshot} {es : List (String × String)} {r t : String}
    (h : classOf t ≠ "other") : ¬ StockLimit d es r t ∧ ¬ CollectionLimit es snap r t :=
  ⟨fun hs => h (stockLimit_class hs), fun hc => h (collectionLimit_class hc)⟩

/-- A stock pair and a collection role are of class `other`, so neither limit covers a membership in a target of
SU-2 or of SU-3. -/
theorem no_exemption (n : Line) {d : Declaration} {snap : Snapshot} {es : List (String × String)} {r t : String}
    (ht : t ∈ targets n) : ¬ StockLimit d es r t ∧ ¬ CollectionLimit es snap r t :=
  limits_other (fun h => targets_class n t ht (h ▸ other_noCase n))

/-- Under the collector's step, the facts true of the snapshot and the declaration, and an obligation of a line
answered `holds`: the declared major is one of the five, and every role that is a member, directly or through other
roles, of a name of the pinned list at it, by the server's rows, has a fact of `pd.su_case` of the document for that
role and that name. -/
theorem case_covers (n : Line) {srv : Server} {snap : Snapshot} {d : Declaration} {doc : List Fact}
    {withheld : List String} (hcol : CollectedMembers srv snap) (htrue : FactsTrue snap d doc)
    (hran : Ran n withheld doc "holds") :
    d.major ∈ majors ∧ ∀ r t : String, t ∈ roster d.major → Reaches srv.members r t →
      ∃ g ∈ doc, g.kind = "pd.su_case" ∧ g.getV "role" = some r ∧ g.getV "target" = some t := by
  obtain ⟨r0, t0, m, hm, hmk, hms, hr0, ht0, v, hv, hvn⟩ := holds_edges n hran
  obtain ⟨hcase, hends, -⟩ := htrue m hm hms hmk
  obtain ⟨hmaj, -, -, -, -, -, -, -, -, -, -, hcov⟩ := hcase r0 t0 hr0 ht0
  have hsub : ∀ x ∈ ["unread", "row_unreadable", "end_no_role"],
      x ∈ ["unread", "row_unreadable", "end_no_role", "cycle", "over_bound"] := by decide
  have hlisted : EndsListed snap := hends v hv (fun h3 => hvn (hsub v h3))
  refine ⟨hmaj, ?_⟩
  intro r t ht hreach
  obtain ⟨c, hc⟩ := Reaches.head (Reaches.mono (fun p hp => (hcol p).mpr hp) hreach)
  exact hcov r (hlisted (r, c) hc).1 t ht

/-! ## The two halves, the target list a parameter -/

/-- HOLDS: under the collector's step, the facts true of the snapshot and the declaration, and an obligation of a
line answered `holds`, for a list of targets each of a class outside the no-case set of the line's class and each a
name of the pinned list at every major: every role that is a member, directly or through other roles, of a target of
the list by the server's rows, and is not that target, is named in the declaration's `permitted` list for it. -/
theorem holds_stored (n : Line) (ts : List String) (hts : ∀ t ∈ ts, classOf t ∉ (cls n).noCase)
    (hroster : ∀ m ∈ majors, ∀ t ∈ ts, t ∈ roster m) {srv : Server} {snap : Snapshot} {d : Declaration}
    {doc : List Fact} {withheld : List String} (hcol : CollectedMembers srv snap) (htrue : FactsTrue snap d doc)
    (hran : Ran n withheld doc "holds") : TargetsStored ts srv d := by
  obtain ⟨hmaj, hcov⟩ := case_covers n hcol htrue hran
  intro r t ht hne hreach
  obtain ⟨g, hg, hgk, hgr, hgt⟩ := hcov r t (hroster d.major hmaj t ht) hreach
  obtain ⟨r', t', m, hgr', hgt', hm, hmk, hms, hmr, hmt, hcase⟩ := case_read n hran hg hgk
  have hrr : r' = r := Option.some.inj (hgr'.symm.trans hgr)
  have htt : t' = t := Option.some.inj (hgt'.symm.trans hgt)
  subst hrr
  subst htt
  obtain ⟨hcs, -, hcl⟩ := htrue m hm hms hmk
  obtain ⟨-, -, hclass, hlisted, -, hstock, -, hcoll, -⟩ := hcs r' t' hmr hmt
  have hcls := hts t' ht
  have hoth : classOf t' ≠ "other" := fun h => hcls (h ▸ other_noCase n)
  rcases hcase with ⟨v, hv, hvn⟩ | ⟨hnm, -⟩ | ⟨-, hst, -⟩ | ⟨-, hco, -⟩ | ⟨-, hl, -⟩
  · rw [hclass] at hv
    have hvc := Option.some.inj hv
    subst hvc
    exact absurd hvn hcls
  · exact absurd ⟨Reaches.mono (fun p hp => (hcol p).mpr hp) hreach, hne⟩ ((hcl r' t' hmr hmt).2.1 hnm)
  · exact absurd (hstock hst) (limits_other (d := d) (snap := snap) hoth).1
  · exact absurd (hcoll hco) (limits_other (d := d) (snap := snap) hoth).2
  · exact hlisted hl

/-- FAILS: under the collector's step, the facts true of the snapshot and the declaration, and an obligation of a
line answered `fails`, for a list of targets that holds every name of a class outside the no-case set of the line's
class: some role is a member, directly or through other roles, of a target of the list by the server's rows, is not
that target, and the declaration's `permitted` list for the target exists and does not name it. -/
theorem fails_stored (n : Line) (ts : List String) (hts : ∀ t : String, classOf t ∉ (cls n).noCase → t ∈ ts)
    {srv : Server} {snap : Snapshot} {d : Declaration} {doc : List Fact} {withheld : List String}
    (hcol : CollectedMembers srv snap) (htrue : FactsTrue snap d doc) (hran : Ran n withheld doc "fails") :
    TargetsBroken ts srv d := by
  obtain ⟨r, t, m, hm, hmk, hms, hmr, hmt, hreach, hperm, ⟨v, hv, hvn⟩, -⟩ := fails_read n hran
  obtain ⟨hcs, -, -⟩ := htrue m hm hms hmk
  obtain ⟨-, -, hclass, -, hunl, -⟩ := hcs r t hmr hmt
  obtain ⟨l, hl, hnot⟩ := hunl hperm
  obtain ⟨hR, hne⟩ := reach_of_case hcol htrue hm hmk hms hmr hmt hreach
  rw [hclass] at hv
  have hvc := Option.some.inj hv
  subst hvc
  exact ⟨r, t, l, hts t hvn, hne, hR, hl, hnot⟩

/-! ## The statements -/

/-- THE READING OF A LINE'S OWN ROWS: for every server, snapshot, declaration and document of facts as the rows see
it, under the collector's step for the membership rows, the facts true of the snapshot and the declaration, the
condition on the document, and the run being the composition of the line's own rows: where the run answers the
line's obligation `holds` the line's sentence is true of the server's membership rows, and where it answers `fails`
a role, a target of the line and a list show it false. -/
theorem reading_true (n : Line) (members : List Member) (srv : Server) (snap : Snapshot) (d : Declaration)
    (doc run : List Fact) (hcol : CollectedMembers srv snap) (htrue : FactsTrue snap d doc)
    (hdoc : DocumentCondition (rows n) members doc) (hrun : RunIs (rows n) doc run) :
    (Answers (ident n) run "holds" → TargetsStored (targets n) srv d) ∧
      (Answers (ident n) run "fails" → TargetsBroken (targets n) srv d) := by
  constructor
  · intro ha
    obtain ⟨withheld, hran⟩ := answered n hdoc hrun ha (by decide)
    exact holds_stored n (targets n) (targets_class n) (targets_roster n) hcol htrue hran
  · intro ha
    obtain ⟨withheld, hran⟩ := answered n hdoc hrun ha (by decide)
    exact fails_stored n (targets n) (fun t h => mem_targets n h) hcol htrue hran

/-- THE STATEMENT OF A LINE'S OWN ROWS: `StatementOf` holds at the line's id, its targets and its own rows, with any
member lookups. -/
theorem statement_own (n : Line) (members : List Member) : StatementOf (ident n) (targets n) (rows n) members :=
  fun srv snap d doc run hcol htrue hdoc hrun => reading_true n members srv snap d doc run hcol htrue hdoc hrun

/-- THE STATEMENT OF A LIST THAT HOLDS A LINE'S OWN ROWS AMONG OTHERS: where the rows of `T` that meet `own` are the
line's own rows, in their order, and the other rows of `T` meet the conditions of `OwnAmong`, `StatementOf` holds at
the line's id, its targets and `T`, with any member lookups. -/
theorem statement_among (n : Line) (own : EachRule → Bool) {T : List EachRule} {members : List Member}
    (hrows : T.filter own = rows n) (h : OwnAmong (rows n) (ident n) own T) :
    StatementOf (ident n) (targets n) T members := by
  intro srv snap d doc run hcol htrue hdoc hrun
  obtain ⟨run', hrun', hsub, hback⟩ := obligation_among own hrows (rows_read_relation n) h hrun
  have hmem : ∀ r ∈ rows n, r ∈ T := by
    intro r hr
    rw [← hrows] at hr
    exact (List.mem_filter.mp hr).1
  have hs := statement_own n members srv snap d doc run' hcol htrue
    (documentCondition_sub hmem (fun m hm => hm) hdoc) hrun'
  refine ⟨fun ha => hs.1 ?_, fun ha => hs.2 ?_⟩
  · obtain ⟨o, ho, hk, hst, hob, hw⟩ := ha
    exact ⟨o, hback o ho hk hob, hk, hst, hob, hw⟩
  · obtain ⟨o, ho, hk, hst, hob, hw⟩ := ha
    exact ⟨o, hback o ho hk hob, hk, hst, hob, hw⟩

/-- THE STATEMENT OF SU-2 OF THE JOINED RULE SET: `Statement2` holds of `joinedRun` with the joined member
lookups. -/
theorem statement2_joined : Statement2 joinedRun joinedMembers :=
  statement_among .su2 (inList own2) own2_rows among2

/-- THE STATEMENT OF SU-3 OF THE JOINED RULE SET: `Statement3` holds of `joinedRun` with the joined member
lookups. -/
theorem statement3_joined : Statement3 joinedRun joinedMembers :=
  statement_among .su3 (inList own3) own3_rows among3

end Assure.PgDeclaredSu23Proof
