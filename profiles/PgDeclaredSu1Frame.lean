import profiles.RuleSetFrame
import profiles.PgDeclaredSu1Proof
import grammar.E1Sched

/-! The first profile's statement inside a joined rule set: declared PostgreSQL, the requirement SU-1. A profile's
groups are laid as one rule set, the groups' rule lists joined in the order of the groups' names, and run once. This
file gives the statement of profiles/PgDeclaredSu1.lean of the joined list `P ++ rules ++ S`, where `rules` is the
group's served rule set (profiles/PgDeclaredSuperuserRules.lean), `P` the rows of the groups before it and `S` the
rows of the groups after, from the statement of the group's own rule set (`statement_served`) and the frame of
profiles/RuleSetFrame.lean.

Here: the frame conditions as one proposition of `P`, `S` and the joined list of member lookups, decided from the
three (`FrameConditions`); that a joined run answers the obligation with a word exactly where a run of the group's
own rule set over the same document does (`answers_framed`); the statement and the in-session reading of the joined
list (`statement_framed`, `session_framed`); the same for a list `T` that holds the group's rows anywhere among
others (`AmongConditions`, `answers_among`, `statement_among`, `session_among`); and two made-up rows of a second
group, of no rule file, for which the kernel decides the conditions with the rows before the group's, after them and
among them (`sample_before`, `sample_after`, `sample_among`).

THE CONDITIONS, AND WHY EACH IS ASKED:
- `unread`: no row of `P` emits a kind a row of the group reads. It is asked of the rows before the group's only: no
  row changes what a row before it wrote, so the rows of `S` are under no such condition. The frame itself is on the
  kind a row's relation names, and every row of the group reads that kind (`rules_read_relation`, decided);
- `other_id`: the stamp of every row of `P` and of `S` that emits the obligation's answer kind gives `obligation` a
  text other than `SU-1`, and the row's answers read it (`EachRule.StampsOther`: the name is no key such a row's
  answers copy). The answer kind is shared between the groups, so a fact of it that reads `SU-1` has to be shown to
  be the group's own;
- `lookups`: every member lookup of the group is one of the joined lookups, so that the fill written of the joined
  lookups is written of the group's, and the condition on the document under the joined lists holds under the
  group's.
For the group's rows among others the three are asked of every row that is not the group's, wherever it stands
(`AmongConditions`), and a statement takes beside them that the rows that meet the test are the group's rows in the
group's order.

WHY THE SECOND FORM IS HERE. The scheduler's model (grammar/E1Sched.lean, `keyLt`) orders rows by stratum, then
priority, then source order. The group's rows carry the priorities 0, 1 and 2, so where another group's rows carry
priorities of their own the model need not run the group's rows one after the other, and the list the run composes
is then no `P ++ rules ++ S`. Of the made-up rows it is decided here: the model runs them among the group's rows,
in the order `sampleAmong` writes (`sample_among_scheduled`), and does not run them in the order
`sampleRows ++ rules` writes (`sample_before_order`). Which form a joined term has is decided beside the term.

NOT ESTABLISHED HERE:
- that a joined term of the profile meets the conditions of either form: this tree holds no joined term, and the
  conditions are to be decided of one by the file that holds it;
- the six hypotheses of the statement, which are the statement's own and are here of the joined list: `RunIs` and
  `FillWritten` stay taken as given and not proved (profiles/RuleSet.lean names the work of each), and the three
  things that file names between a rule set's runs and its composition, the schedule's order among them, are to be
  held of a joined term beside it;
- any statement of another group's obligation: this file is of SU-1 alone. -/

namespace Assure.PgDeclaredSu1

open Assure.Vocab Assure.Ops Assure.RuleSet Assure.PgDeclaredSuperuserRules

/-! ## The frame conditions -/

/-- Every row of the served rule set reads the kind its relation names. -/
theorem rules_read_relation : ∀ a ∈ rules, a.relation ∈ a.reads := by
  decide

/-- THE FRAME CONDITIONS, of the rows `P` joined before the group's, the rows `S` joined after, and the joined list
of member lookups: no row of `P` emits a kind a row of the group reads; the stamp of every row of `P` and of `S` that
emits the kind `pda.obligation` gives `obligation` a text other than `SU-1`, read by the row's answers; and every
member lookup of the group is one of the joined lookups. -/
structure FrameConditions (P S : List EachRule) (joined : List Member) : Prop where
  unread : ∀ b ∈ P, ∀ a ∈ rules, b.row.emit ∉ a.reads
  other_id : ∀ b ∈ P ++ S, b.row.emit = "pda.obligation" → b.StampsOther "obligation" "SU-1"
  lookups : ∀ m ∈ members, m ∈ joined

/-- The frame conditions are decided from the two lists of rows and the joined list of member lookups. -/
instance FrameConditions.decidable (P S : List EachRule) (joined : List Member) :
    Decidable (FrameConditions P S joined) :=
  decidable_of_iff
    ((∀ b ∈ P, ∀ a ∈ rules, b.row.emit ∉ a.reads) ∧
      (∀ b ∈ P ++ S, b.row.emit = "pda.obligation" → b.StampsOther "obligation" "SU-1") ∧
      ∀ m ∈ members, m ∈ joined)
    ⟨fun h => ⟨h.1, h.2.1, h.2.2⟩, fun h => ⟨h.unread, h.other_id, h.lookups⟩⟩

/-! ## The statement of the joined list -/

/-- Under the frame conditions, a run of the joined list that is its composition answers the obligation with a word
exactly where a run of the group's own rule set over the same document, itself its composition, does. -/
theorem answers_framed {P S : List EachRule} {joined : List Member} (h : FrameConditions P S joined)
    {doc run : List Fact} (hrun : RunIs (P ++ rules ++ S) doc run) :
    ∃ run' : List Fact, RunIs rules doc run' ∧ ∀ w : String, Answers run w ↔ Answers run' w := by
  obtain ⟨run', hrun', hsub, hback⟩ :=
    run_frame_stamped (apart_of_unread rules_read_relation h.unread) h.other_id hrun
  refine ⟨run', hrun', fun w => ⟨?_, ?_⟩⟩
  · rintro ⟨o, ho, hk, hst, hob, hw⟩
    exact ⟨o, hback o ho hk hob, hk, hst, hob, hw⟩
  · rintro ⟨o, ho, hk, hst, hob, hw⟩
    exact ⟨o, hsub.subset ho, hk, hst, hob, hw⟩

/-- THE STATEMENT OF THE JOINED LIST: under the frame conditions, the statement of profiles/PgDeclaredSu1.lean holds
of the served rule set joined after the rows `P` and before the rows `S`, with the joined member lookups. Its six
hypotheses are then of the joined list; the proof takes them down to the served rule set and its own lookups, where
`statement_served` holds. -/
theorem statement_framed {P S : List EachRule} {joined : List Member} (h : FrameConditions P S joined) :
    Statement (P ++ rules ++ S) joined := by
  intro srv snap decl doc run hview hcol htrue hfill hdoc hrun
  obtain ⟨run', hrun', hans⟩ := answers_framed h hrun
  have hs := statement_served srv snap decl doc run' hview hcol htrue (fillWritten_sub h.lookups hfill)
    (documentCondition_sub (mem_joined P S) h.lookups hdoc) hrun'
  exact ⟨fun ha => hs.1 ((hans "holds").mp ha), fun ha => hs.2 ((hans "fails").mp ha)⟩

/-- The in-session reading of profiles/PgDeclaredSu1.lean holds of the joined list under the frame conditions: it
follows from the statement of the joined list. -/
theorem session_framed {P S : List EachRule} {joined : List Member} (h : FrameConditions P S joined) :
    SessionStatement (P ++ rules ++ S) joined :=
  session_of_statement (statement_framed h)

/-! ## The group's rows among others

The scheduler's model orders rows by stratum, then priority, then source order (grammar/E1Sched.lean, `keyLt`), so
the group's rows need not run one after the other in a joined rule set. The statements below are of a list `T` in
any order, the rows of which that meet a test `served` are the served rule set (`T.filter served = rules`). -/

/-- THE FRAME CONDITIONS FOR THE GROUP'S ROWS AMONG OTHERS, of a test `served`, a list of rows `T` and the joined
list of member lookups: every row of `T` that does not meet `served` emits no kind a row of the group reads, and,
where it emits the kind `pda.obligation`, its stamp gives `obligation` a text other than `SU-1`, read by the row's
answers; and every member lookup of the group is one of the joined lookups. That the rows of `T` that meet `served`
are the group's rows, in the group's order, is no part of it: a statement takes it beside it. -/
structure AmongConditions (served : EachRule → Bool) (T : List EachRule) (joined : List Member) : Prop where
  unread : ∀ b ∈ T, served b = false → ∀ a ∈ rules, b.row.emit ∉ a.reads
  other_id : ∀ b ∈ T, served b = false → b.row.emit = "pda.obligation" → b.StampsOther "obligation" "SU-1"
  lookups : ∀ m ∈ members, m ∈ joined

/-- The frame conditions for the group's rows among others are decided from the test, the list of rows and the
joined list of member lookups. -/
instance AmongConditions.decidable (served : EachRule → Bool) (T : List EachRule) (joined : List Member) :
    Decidable (AmongConditions served T joined) :=
  decidable_of_iff
    ((∀ b ∈ T, served b = false → ∀ a ∈ rules, b.row.emit ∉ a.reads) ∧
      (∀ b ∈ T, served b = false → b.row.emit = "pda.obligation" → b.StampsOther "obligation" "SU-1") ∧
      ∀ m ∈ members, m ∈ joined)
    ⟨fun h => ⟨h.1, h.2.1, h.2.2⟩, fun h => ⟨h.unread, h.other_id, h.lookups⟩⟩

/-- Where the rows of `T` that meet `served` are the served rule set, under the frame conditions for the group's
rows among others: a run of `T` that is its composition answers the obligation with a word exactly where a run of
the group's own rule set over the same document, itself its composition, does. -/
theorem answers_among (served : EachRule → Bool) {T : List EachRule} {joined : List Member}
    (hserved : T.filter served = rules) (h : AmongConditions served T joined) {doc run : List Fact}
    (hrun : RunIs T doc run) :
    ∃ run' : List Fact, RunIs rules doc run' ∧ ∀ w : String, Answers run w ↔ Answers run' w := by
  have hout : ∀ b ∈ T, served b = false →
      ∀ a ∈ T.filter served, b.row.emit ≠ a.relation ∧ b.row.emit ∉ a.reads := by
    intro b hb hk a ha
    rw [hserved] at ha
    refine ⟨fun he => h.unread b hb hk a ha ?_, h.unread b hb hk a ha⟩
    rw [he]
    exact rules_read_relation a ha
  obtain ⟨run', hrun', hsub, hback⟩ := run_among_stamped served hout h.other_id hrun
  rw [hserved] at hrun'
  refine ⟨run', hrun', fun w => ⟨?_, ?_⟩⟩
  · rintro ⟨o, ho, hk, hst, hob, hw⟩
    exact ⟨o, hback o ho hk hob, hk, hst, hob, hw⟩
  · rintro ⟨o, ho, hk, hst, hob, hw⟩
    exact ⟨o, hsub.subset ho, hk, hst, hob, hw⟩

/-- THE STATEMENT OF A LIST THAT HOLDS THE GROUP'S ROWS AMONG OTHERS: where the rows of `T` that meet `served` are
the served rule set, under the frame conditions for the group's rows among others, the statement of
profiles/PgDeclaredSu1.lean holds of `T` with the joined member lookups. -/
theorem statement_among (served : EachRule → Bool) {T : List EachRule} {joined : List Member}
    (hserved : T.filter served = rules) (h : AmongConditions served T joined) : Statement T joined := by
  intro srv snap decl doc run hview hcol htrue hfill hdoc hrun
  obtain ⟨run', hrun', hans⟩ := answers_among served hserved h hrun
  have hmem : ∀ r ∈ rules, r ∈ T := by
    intro r hr
    rw [← hserved] at hr
    exact (List.mem_filter.mp hr).1
  have hs := statement_served srv snap decl doc run' hview hcol htrue (fillWritten_sub h.lookups hfill)
    (documentCondition_sub hmem h.lookups hdoc) hrun'
  exact ⟨fun ha => hs.1 ((hans "holds").mp ha), fun ha => hs.2 ((hans "fails").mp ha)⟩

/-- The in-session reading of profiles/PgDeclaredSu1.lean holds of such a list: it follows from the statement of
the list. -/
theorem session_among (served : EachRule → Bool) {T : List EachRule} {joined : List Member}
    (hserved : T.filter served = rules) (h : AmongConditions served T joined) : SessionStatement T joined :=
  session_of_statement (statement_among served hserved h)

/-! ## Two made-up rows for which the conditions hold

The rows below are of no rule file and no profile's group: their kinds (`px.sample`, `pxa.sample`) and their
obligation id (`SAMPLE-1`) are made up here, to show that the frame conditions can hold of rows joined before the
group's, of rows joined after, and of rows among the group's. Nothing is said of what they answer. -/

/-- MADE UP, of no rule file: a base row over a maker kind of its own, keyed on a name. -/
def sampleBase : EachRule where
  row :=
    { rule_id := "sample_base", profile := "pg-declared", schema_version := 1, phase := .parseBinding, priority := 0,
      source_order := 0, input_kind := ["px.sample"], bindings := ["over"], selector := [], operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pxa.sample", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["px.sample", "px.sample"]
  relation := "px.sample"
  order := .source
  keys := [⟨⟨"name"⟩, .string⟩]
  table := ⟨[
    ⟨1, [⟨.literal, ⟨"state"⟩, "ready", [], none⟩], .selection, some "holds"⟩,
    ⟨2, [], .selection, some "not_observed"⟩]⟩
  stamp := ⟨[⟨⟨"area"⟩, none, some "sample"⟩, ⟨⟨"check"⟩, none, some "sample_state"⟩]⟩
  expects := []
  cap := 64

/-- MADE UP, of no rule file: a fold with no key over the answers of `sampleBase`, which emits the obligation's
answer kind and stamps the made-up id `SAMPLE-1`. -/
def sampleFold : EachRule where
  row :=
    { rule_id := "fold.sample-1", profile := "pg-declared", schema_version := 1, phase := .parseBinding,
      priority := 1, source_order := 1, input_kind := ["pxa.sample"], bindings := ["over"], selector := [],
      operation := .decideEach,
      parameters := [("relation", ""), ("keys", ""), ("table", ""), ("stamp", ""), ("expects", "")], domain := none,
      cap := some 64, coverage_required := false, question := .other, unknown := .unread, refusal := none,
      scope := .scoped, emit := "pda.obligation", evidence := [], order := [], literal_refs := [], policy_refs := [] }
  reads := ["pxa.sample", "pxa.sample"]
  relation := "pxa.sample"
  order := .source
  keys := []
  table := ⟨Fold.rowsFrom 1 words.order⟩
  stamp := ⟨[⟨⟨"obligation"⟩, none, some "SAMPLE-1"⟩]⟩
  expects := [⟨"sample_base", [("area", "sample"), ("check", "sample_state")]⟩]
  cap := 64

/-- The two made-up rows, in their order. -/
def sampleRows : List EachRule :=
  [sampleBase, sampleFold]

/-- The made-up rows pass the row's own checks, are rows of the fourteenth operator and carry their caps. -/
theorem sample_rows_valid :
    ∀ r ∈ sampleRows, r.row.valid = true ∧ r.row.operation = .decideEach ∧ r.row.cap = some r.cap := by
  decide

/-- The frame conditions hold of the made-up rows joined before the group's, with the group's own lookups. -/
theorem sample_before : FrameConditions sampleRows [] members := by
  decide

/-- The frame conditions hold of the made-up rows joined after the group's, with the group's own lookups. -/
theorem sample_after : FrameConditions [] sampleRows members := by
  decide

/-- The statement holds of the served rule set joined after the made-up rows. -/
theorem sample_statement_before : Statement (sampleRows ++ rules ++ []) members :=
  statement_framed sample_before

/-- The statement holds of the served rule set joined before the made-up rows. -/
theorem sample_statement_after : Statement ([] ++ rules ++ sampleRows) members :=
  statement_framed sample_after

/-- A row's rule id is one of the served rule set's. -/
def servedRow (r : EachRule) : Bool :=
  (rules.map (fun a => a.row.rule_id)).contains r.row.rule_id

/-- MADE UP, of no rule file: the two made-up rows among the served rule set's, the base row before the group's
rows and the fold between the group's base rows and its folds. -/
def sampleAmong : List EachRule :=
  [sampleBase, rule0, rule1, rule2, rule3, rule4, rule5, rule6, rule7, sampleFold, rule8, rule9, rule10, rule11,
    rule12]

/-- The rows of `sampleAmong` whose rule id is one of the served rule set's are the served rule set. -/
theorem sample_among_served : sampleAmong.filter servedRow = rules := by
  rfl

/-- The frame conditions for the group's rows among others hold of `sampleAmong`, with the group's own lookups. -/
theorem sample_among : AmongConditions servedRow sampleAmong members := by
  decide

/-- The statement holds of the served rule set with the made-up rows among its rows. -/
theorem sample_statement_among : Statement sampleAmong members :=
  statement_among servedRow sample_among_served sample_among

/-! ## The order the scheduler's model gives the made-up rows

Two statements of the scheduler's model over the made-up rows, each decided by the kernel. They are of these rows
with the priorities and source orders written above, and of no rule file. -/

/-- The places of a list's rows in the order the scheduler's model (grammar/E1Sched.lean, `scheduleRows`) runs
them, each row taken with its place in the list and no cells; none where the model refuses the list. -/
def runOrder (rs : List EachRule) : Option (List Nat) :=
  match E1Sched.scheduleRows ((List.range rs.length).filterMap (fun i => rs[i]?.map (fun r => ⟨i, r.row, []⟩))) with
  | .ok out => some (out.map (fun r => r.pos))
  | .error _ => none

/-- The scheduler's model runs the fifteen rows of `sampleAmong` in the order the list writes them. -/
theorem sample_among_scheduled : runOrder sampleAmong = some (List.range 15) := by
  decide +kernel

/-- The scheduler's model does not run the made-up rows joined before the served rule set in the order that list
writes them: it runs the made-up fold, at place 1, after the group's eight base rows. -/
theorem sample_before_order :
    runOrder (sampleRows ++ rules ++ []) = some [0, 2, 3, 4, 5, 6, 7, 8, 9, 1, 10, 11, 12, 13, 14] := by
  decide +kernel

end Assure.PgDeclaredSu1
