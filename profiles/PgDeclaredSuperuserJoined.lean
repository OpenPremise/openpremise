import profiles.PgDeclaredSuperuserRules
import profiles.PgDeclaredSuperuser24Rules
import profiles.RuleSetFrame
import profiles.RuleSetAmong
import grammar.E1Sched

/-! The joined rule set of the declared PostgreSQL profile's two groups, `superuser` and `superuser-2-4`
(profiles/PgDeclaredSuperuserRules.lean and profiles/PgDeclaredSuperuser24Rules.lean), and closed facts of it, each
decided by the kernel. The groups' rule lists are joined in the order of the groups' names (`joined`); the
scheduler's model (grammar/E1Sched.lean, `scheduleRows`) runs the joined rows in another order, written here as the
places of `joined` it runs (`runPlaces`) and as the rows in that order (`joinedRun`). Beside them: each of the three
requirements' own rows with the seven superuser rows they read from, in the run's order (`own2`, `own3`, `own4`);
their lengths and the kinds they emit; the rows that emit the obligation's answer kind and the text each stamps on
it; that each own list is the run's rows of its rule ids; that each own row reads its relation's kind; and that
every kind an own row reads is a maker's kind or the emit kind of an own row before it.

THE MAIN THEOREM, IN ONE SENTENCE: were `joined_scheduled` false, the scheduler's model would not run the joined
rows in the order `joinedRun` writes, so any statement read off `joinedRun` would be of an order the model does not
give.

NOT ESTABLISHED HERE: that the evaluator joins the groups in this order and schedules the rows as the scheduler's
model does; that either printed term is what the evaluator decodes from its group's files; what any requirement's
answer means. No run of any rule set is spoken of here, only the rows and the model's order of them. -/

namespace Assure.PgDeclaredSuperuserJoined

open Assure.Vocab Assure.Ops Assure.RuleSet

/-- The two groups' rule lists joined in the order of the groups' names: `superuser`, then `superuser-2-4`. -/
def joined : List EachRule := Assure.PgDeclaredSuperuserRules.rules ++ Assure.PgDeclaredSuperuser24Rules.rules

/-- The places of `joined` in the order the scheduler's model runs them (`joined_scheduled`). -/
def runPlaces : List Nat :=
  [0, 13, 1, 14, 2, 15, 3, 16, 4, 5, 6, 7, 17, 18, 19, 20, 8, 9, 22, 10, 23, 11, 24, 25, 27, 28, 29, 30, 31, 21, 12,
    26, 32]

/-- The joined rows in the order the scheduler's model runs them. -/
def joinedRun : List EachRule :=
  [Assure.PgDeclaredSuperuserRules.rule0, Assure.PgDeclaredSuperuser24Rules.rule0,
    Assure.PgDeclaredSuperuserRules.rule1, Assure.PgDeclaredSuperuser24Rules.rule1,
    Assure.PgDeclaredSuperuserRules.rule2, Assure.PgDeclaredSuperuser24Rules.rule2,
    Assure.PgDeclaredSuperuserRules.rule3, Assure.PgDeclaredSuperuser24Rules.rule3,
    Assure.PgDeclaredSuperuserRules.rule4, Assure.PgDeclaredSuperuserRules.rule5,
    Assure.PgDeclaredSuperuserRules.rule6, Assure.PgDeclaredSuperuserRules.rule7,
    Assure.PgDeclaredSuperuser24Rules.rule4, Assure.PgDeclaredSuperuser24Rules.rule5,
    Assure.PgDeclaredSuperuser24Rules.rule6, Assure.PgDeclaredSuperuser24Rules.rule7,
    Assure.PgDeclaredSuperuserRules.rule8, Assure.PgDeclaredSuperuserRules.rule9,
    Assure.PgDeclaredSuperuser24Rules.rule9, Assure.PgDeclaredSuperuserRules.rule10,
    Assure.PgDeclaredSuperuser24Rules.rule10, Assure.PgDeclaredSuperuserRules.rule11,
    Assure.PgDeclaredSuperuser24Rules.rule11, Assure.PgDeclaredSuperuser24Rules.rule12,
    Assure.PgDeclaredSuperuser24Rules.rule14, Assure.PgDeclaredSuperuser24Rules.rule15,
    Assure.PgDeclaredSuperuser24Rules.rule16, Assure.PgDeclaredSuperuser24Rules.rule17,
    Assure.PgDeclaredSuperuser24Rules.rule18, Assure.PgDeclaredSuperuser24Rules.rule8,
    Assure.PgDeclaredSuperuserRules.rule12, Assure.PgDeclaredSuperuser24Rules.rule13,
    Assure.PgDeclaredSuperuser24Rules.rule19]

/-- The rows of the requirement SU-2 and the seven superuser rows `rule1` to `rule7`, in the run's order. -/
def own2 : List EachRule :=
  [Assure.PgDeclaredSuperuser24Rules.rule0, Assure.PgDeclaredSuperuserRules.rule1,
    Assure.PgDeclaredSuperuserRules.rule2, Assure.PgDeclaredSuperuserRules.rule3,
    Assure.PgDeclaredSuperuserRules.rule4, Assure.PgDeclaredSuperuserRules.rule5,
    Assure.PgDeclaredSuperuserRules.rule6, Assure.PgDeclaredSuperuserRules.rule7,
    Assure.PgDeclaredSuperuser24Rules.rule4, Assure.PgDeclaredSuperuser24Rules.rule5,
    Assure.PgDeclaredSuperuser24Rules.rule6, Assure.PgDeclaredSuperuser24Rules.rule7,
    Assure.PgDeclaredSuperuser24Rules.rule8]

/-- The rows of the requirement SU-3 and the seven superuser rows `rule1` to `rule7`, in the run's order. -/
def own3 : List EachRule :=
  [Assure.PgDeclaredSuperuserRules.rule1, Assure.PgDeclaredSuperuser24Rules.rule1,
    Assure.PgDeclaredSuperuserRules.rule2, Assure.PgDeclaredSuperuserRules.rule3,
    Assure.PgDeclaredSuperuserRules.rule4, Assure.PgDeclaredSuperuserRules.rule5,
    Assure.PgDeclaredSuperuserRules.rule6, Assure.PgDeclaredSuperuserRules.rule7,
    Assure.PgDeclaredSuperuser24Rules.rule9, Assure.PgDeclaredSuperuser24Rules.rule10,
    Assure.PgDeclaredSuperuser24Rules.rule11, Assure.PgDeclaredSuperuser24Rules.rule12,
    Assure.PgDeclaredSuperuser24Rules.rule13]

/-- The rows of the requirement SU-4 and the seven superuser rows `rule1` to `rule7`, in the run's order. -/
def own4 : List EachRule :=
  [Assure.PgDeclaredSuperuserRules.rule1, Assure.PgDeclaredSuperuserRules.rule2,
    Assure.PgDeclaredSuperuser24Rules.rule2, Assure.PgDeclaredSuperuserRules.rule3,
    Assure.PgDeclaredSuperuser24Rules.rule3, Assure.PgDeclaredSuperuserRules.rule4,
    Assure.PgDeclaredSuperuserRules.rule5, Assure.PgDeclaredSuperuserRules.rule6,
    Assure.PgDeclaredSuperuserRules.rule7, Assure.PgDeclaredSuperuser24Rules.rule14,
    Assure.PgDeclaredSuperuser24Rules.rule15, Assure.PgDeclaredSuperuser24Rules.rule16,
    Assure.PgDeclaredSuperuser24Rules.rule17, Assure.PgDeclaredSuperuser24Rules.rule18,
    Assure.PgDeclaredSuperuser24Rules.rule19]

/-- The two groups' member lookups, joined in the order of the groups' names. -/
def joinedMembers : List Member :=
  Assure.PgDeclaredSuperuserRules.members ++ Assure.PgDeclaredSuperuser24Rules.members

/-- The two groups' makers' kinds, joined in the order of the groups' names. -/
def joinedMakerKinds : List KindDecl :=
  Assure.PgDeclaredSuperuserRules.makerKinds ++ Assure.PgDeclaredSuperuser24Rules.makerKinds

/-- The two groups' answer kinds, joined in the order of the groups' names. -/
def joinedAnswerKinds : List KindDecl :=
  Assure.PgDeclaredSuperuserRules.answerKinds ++ Assure.PgDeclaredSuperuser24Rules.answerKinds

/-- Whether a row's rule id is the rule id of a row of the list `A`. -/
def inList (A : List EachRule) (r : EachRule) : Bool :=
  (A.map (fun a => a.row.rule_id)).contains r.row.rule_id

/-- The rows of a list as the scheduler's model takes them: each with its place in the list and no cells. -/
def placed (rs : List EachRule) : List E1Sched.Row :=
  (List.range rs.length).filterMap (fun i => rs[i]?.map (fun r => ⟨i, r.row, []⟩))

/-- The places of a list's rows in the order the scheduler's model (grammar/E1Sched.lean, `scheduleRows`) runs
them; none where the model refuses the list. -/
def runOrder (rs : List EachRule) : Option (List Nat) :=
  match E1Sched.scheduleRows (placed rs) with | .ok out => some (out.map (fun r => r.pos)) | .error _ => none

/-- THE RUN'S ORDER: the scheduler's model runs the thirty-three joined rows at the places `runPlaces` gives, in
that order. -/
theorem joined_scheduled : runOrder joined = some runPlaces := by
  decide +kernel

/-- `joinedRun` is the rows of `joined` at the places `runPlaces` gives, in that order. -/
theorem joinedRun_places : joinedRun = runPlaces.filterMap (fun i => joined[i]?) := by
  rfl

/-- The scheduler's model runs the thirty-three rows of `joinedRun` in the order the list writes them. -/
theorem joinedRun_scheduled : runOrder joinedRun = some (List.range 33) := by
  decide +kernel

/-- The joined rule set holds thirty-three rows. -/
theorem joined_length : joined.length = 33 := rfl

/-- The joined rows in the run's order are thirty-three. -/
theorem joinedRun_length : joinedRun.length = 33 := rfl

/-- The requirement SU-2's own list holds thirteen rows. -/
theorem own2_length : own2.length = 13 := rfl

/-- The requirement SU-3's own list holds thirteen rows. -/
theorem own3_length : own3.length = 13 := rfl

/-- The requirement SU-4's own list holds fifteen rows. -/
theorem own4_length : own4.length = 15 := rfl

/-- The kind each of the thirty-three joined rows emits, written out in the run's order. -/
theorem joinedRun_emits : joinedRun.map (fun r => r.row.emit) =
    ["pda.su1", "pda.su2", "pda.premr_part", "pda.su3", "pda.b67p_m7", "pda.su4", "pda.b67p_m7", "pda.su4_owner",
      "pda.b67p_m7", "pda.b67p_m7", "pda.b67p_m7", "pda.b67p_m7_k2", "pda.fold_part_su2", "pda.fold_part_su2",
      "pda.fold_part_su2", "pda.fold_part_su2", "pda.fold_part", "pda.fold_part", "pda.fold_part_su3",
      "pda.fold_part", "pda.fold_part_su3", "pda.fold_part", "pda.fold_part_su3", "pda.fold_part_su3",
      "pda.fold_part_su4", "pda.fold_part_su4", "pda.fold_part_su4", "pda.fold_part_su4", "pda.fold_part_su4",
      "pda.obligation", "pda.obligation", "pda.obligation", "pda.obligation"] :=
  rfl

/-- The kind each of the thirteen rows of SU-2's own list emits, in the list's order. -/
theorem own2_emits : own2.map (fun r => r.row.emit) =
    ["pda.su2", "pda.premr_part", "pda.b67p_m7", "pda.b67p_m7", "pda.b67p_m7", "pda.b67p_m7", "pda.b67p_m7",
      "pda.b67p_m7_k2", "pda.fold_part_su2", "pda.fold_part_su2", "pda.fold_part_su2", "pda.fold_part_su2",
      "pda.obligation"] :=
  rfl

/-- The kind each of the thirteen rows of SU-3's own list emits, in the list's order. -/
theorem own3_emits : own3.map (fun r => r.row.emit) =
    ["pda.premr_part", "pda.su3", "pda.b67p_m7", "pda.b67p_m7", "pda.b67p_m7", "pda.b67p_m7", "pda.b67p_m7",
      "pda.b67p_m7_k2", "pda.fold_part_su3", "pda.fold_part_su3", "pda.fold_part_su3", "pda.fold_part_su3",
      "pda.obligation"] :=
  rfl

/-- The kind each of the fifteen rows of SU-4's own list emits, in the list's order. -/
theorem own4_emits : own4.map (fun r => r.row.emit) =
    ["pda.premr_part", "pda.b67p_m7", "pda.su4", "pda.b67p_m7", "pda.su4_owner", "pda.b67p_m7", "pda.b67p_m7",
      "pda.b67p_m7", "pda.b67p_m7_k2", "pda.fold_part_su4", "pda.fold_part_su4", "pda.fold_part_su4",
      "pda.fold_part_su4", "pda.fold_part_su4", "pda.obligation"] :=
  rfl

/-- The four joined rows that emit the obligation's answer kind, in the run's order, each with the text its stamp
gives `obligation` (profiles/RuleSetFrame.lean, `EachRule.stamped`). -/
theorem obligation_rows :
    (joinedRun.filter (fun r => r.row.emit == "pda.obligation")).map (fun r => (r.row.rule_id, r.stamped "obligation"))
      = [("fold.su-2", some "SU-2"), ("fold.su-1", some "SU-1"), ("fold.su-3", some "SU-3"),
        ("fold.su-4", some "SU-4")] := by
  decide

/-- The rows of `joinedRun` whose rule id is one of SU-2's own list's are that list, in its order. -/
theorem own2_rows : joinedRun.filter (inList own2) = own2 := by
  rfl

/-- The rows of `joinedRun` whose rule id is one of SU-3's own list's are that list, in its order. -/
theorem own3_rows : joinedRun.filter (inList own3) = own3 := by
  rfl

/-- The rows of `joinedRun` whose rule id is one of SU-4's own list's are that list, in its order. -/
theorem own4_rows : joinedRun.filter (inList own4) = own4 := by
  rfl

/-- Every row of the three own lists reads the kind its relation names. -/
theorem own_read_relation : ∀ a ∈ own2 ++ own3 ++ own4, a.relation ∈ a.reads := by
  decide

/-- No row of SU-2's own list reads its own emit kind, and a row reads only the joined makers' kinds or the emit
kind of a row before it in the list. -/
theorem own2_reads_earlier :
    ∀ i < own2.length, ∀ r, own2[i]? = some r → ∀ k ∈ r.reads,
      k ∈ joinedMakerKinds.map (fun d => d.kind) ∨ ∃ j < i, (own2[j]?.map (fun r' => r'.row.emit)) = some k := by
  intro i hi r hr k hk
  have key : ∀ i < own2.length, ∀ k ∈ ((own2[i]?.map (fun r => r.reads)).getD []),
      k ∈ joinedMakerKinds.map (fun d => d.kind) ∨
        ∃ j < i, (own2[j]?.map (fun r' => r'.row.emit)) = some k := by decide
  exact key i hi k (by simpa [hr] using hk)

/-- No row of SU-3's own list reads its own emit kind, and a row reads only the joined makers' kinds or the emit
kind of a row before it in the list. -/
theorem own3_reads_earlier :
    ∀ i < own3.length, ∀ r, own3[i]? = some r → ∀ k ∈ r.reads,
      k ∈ joinedMakerKinds.map (fun d => d.kind) ∨ ∃ j < i, (own3[j]?.map (fun r' => r'.row.emit)) = some k := by
  intro i hi r hr k hk
  have key : ∀ i < own3.length, ∀ k ∈ ((own3[i]?.map (fun r => r.reads)).getD []),
      k ∈ joinedMakerKinds.map (fun d => d.kind) ∨
        ∃ j < i, (own3[j]?.map (fun r' => r'.row.emit)) = some k := by decide
  exact key i hi k (by simpa [hr] using hk)

/-- No row of SU-4's own list reads its own emit kind, and a row reads only the joined makers' kinds or the emit
kind of a row before it in the list. -/
theorem own4_reads_earlier :
    ∀ i < own4.length, ∀ r, own4[i]? = some r → ∀ k ∈ r.reads,
      k ∈ joinedMakerKinds.map (fun d => d.kind) ∨ ∃ j < i, (own4[j]?.map (fun r' => r'.row.emit)) = some k := by
  intro i hi r hr k hk
  have key : ∀ i < own4.length, ∀ k ∈ ((own4[i]?.map (fun r => r.reads)).getD []),
      k ∈ joinedMakerKinds.map (fun d => d.kind) ∨
        ∃ j < i, (own4[j]?.map (fun r' => r'.row.emit)) = some k := by decide
  exact key i hi k (by simpa [hr] using hk)

/-- No row of `joinedRun` outside SU-2's own list emits a kind a row of that list reads, and each such row that
emits the obligation's answer kind stamps on `obligation` a text other than `SU-2`
(profiles/RuleSetAmong.lean, `OwnAmong`). -/
theorem among2 : OwnAmong own2 "SU-2" (inList own2) joinedRun := by
  decide

/-- No row of `joinedRun` outside SU-3's own list emits a kind a row of that list reads, and each such row that
emits the obligation's answer kind stamps on `obligation` a text other than `SU-3`
(profiles/RuleSetAmong.lean, `OwnAmong`). -/
theorem among3 : OwnAmong own3 "SU-3" (inList own3) joinedRun := by
  decide

/-- No row of `joinedRun` outside SU-4's own list emits a kind a row of that list reads, and each such row that
emits the obligation's answer kind stamps on `obligation` a text other than `SU-4`
(profiles/RuleSetAmong.lean, `OwnAmong`). -/
theorem among4 : OwnAmong own4 "SU-4" (inList own4) joinedRun := by
  decide

end Assure.PgDeclaredSuperuserJoined
