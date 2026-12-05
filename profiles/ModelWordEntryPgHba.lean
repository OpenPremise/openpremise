import profiles.ModelWordEntry
import profiles.ModelWordEntryReads
import profiles.PgDeclaredHostAccessRules
import profiles.PgDeclaredSu1Word

/-! One entry of the model word's table, in a file of its own: the entry `pgDeclaredHbaEntry` for declared PostgreSQL's
host-access group kernel/profiles/pg-declared/host-access (the printed term profiles/PgDeclaredHostAccessRules.lean,
seventy-two rows), its showing line of the six ids its own rules stamp at the answer kind `pda.obligation`
(`pgDeclaredHbaEntry_ids`: `HBA-1`, `HBA-2`, `HBA-3`, `HBA-4`, `HBA-5`, `HBA-6`), its line stating its twenty-eight
copies whole (`pgDeclaredHbaEntry_copies`), its nine empty declarations bound in Lean to
`PgDeclaredHostAccessRules.empties` (`pgDeclaredHbaEntry_empties_eq_rules`, `pgDeclaredHbaEntry_empties`), its
twenty-three listed maker kinds bound in Lean to `PgDeclaredHostAccessRules.listedKinds`
(`pgDeclaredHbaEntry_listedKinds_eq_rules`), and its lines (`pgDeclaredHbaEntry_lines`, the `EntryLines` of
profiles/ModelWordEntry.lean). Its line that its run is the scheduler model's schedule stands in
profiles/ModelWordEntryPgHbaScheduled.lean. All six ids have built lines in
kernel/profiles/pg-declared/CLAIMS-TABLE.json, each held to `pda.obligation` by its row
`profile-entry/pg-declared/answer-kind/<ID>` of ci/spec/vocab/ROWS.json.

THE RUN IS THE GROUP'S OWN ROWS IN SCHEDULED ORDER: no row of the term reads a kind that another group's rows emit. The
scheduler's model runs the seventy-two rows in priority-then-source order (`profiles/PgDeclaredHbaLoad.lean`,
`scheduled`): the twenty-four priority-0 rows (`0..23`), then the forty-two priority-1 part-fold rows (`24..30`,
`32..38`, `40..46`, `48..54`, `56..62`, `64..70`), then the six priority-2 obligation-fold rows (`31`, `39`, `47`,
`55`, `63`, `71`). Both `run` and `own` carry these seventy-two rows in that order (`pgDeclaredHbaEntry_own`).

THE LOOKUPS are the term's `lookups`, every lookup its two kinds files declare (forty-six in all): twenty-eight copies
(sixteen Form 1 literal-key copies and twelve Form 2 operand-key copies, all twenty-eight taking string operands),
eighteen member lookups (of which seven are chained copy-keyed memberships: `hba_pin3` on `pd.hba_rule`, `hba_pin1`,
`hba_pin4`, `hba_forb_excl`, and `hba_forb_incl` on `pd.hba_tuple`, `hba_pin5` on `pd.hba_match`, and `hba_pin2` on
`pd.hba_intended`), and no count. Every lookup target stands in the group's own maker and answer kinds
(`pgDeclaredHbaEntry_decls_nodup`).

THE EMPTY DECLARATIONS are `PgDeclaredHostAccessRules.empties`, printed directly from
kernel/profiles/pg-declared/host-access/KINDS.maker.json (sha256
`272c6965747822c79a91d7c2972c23187c7e90816089d09260fda8e5f558645f`) by tools/profile_rules_lean.py (opted in via
profiles/RULE-TERMS-WIDE.json, which parses `listing`, `omit`, and `empty` and refuses evaluator `empty`, listing
mismatches, and absent `at` `none` of kernel/src/eval/lookup.rs:397-412, 431-456, 483-497, 527-528): `pd.hba_rule`
(lines 624-629), `pd.hba_tuple` (lines 1066-1071), `pd.hba_match` (lines 1340-1345), `pd.hba_intended` (lines
1562-1567), `pd.hbap_user` (lines 1588-1593), `pd.hbap_db` (lines 1628-1633), `pd.hbap_rule` (lines 1723-1728),
`pd.hbap_entry` (lines 1796-1801), and `pd.hbap_flow` (lines 1929-1934). `pgDeclaredHbaEntry_empties_eq_rules` proves
in Lean (`rfl`) that `pgDeclaredHbaEntry.empties = PgDeclaredHostAccessRules.empties`, and `EmptyLines` holds these
nine against `PgDeclaredHostAccessRules.emptyKinds` (`cover`, `subset`, `nodup`), `decls`, `gaps`, and `run`.

THE LISTED KINDS: `pgDeclaredHbaEntry.listedKinds` is literally `PgDeclaredHostAccessRules.listedKinds` (all
twenty-three non-gap `fact_maker` non-source kinds of kernel/profiles/pg-declared/host-access/KINDS.maker.json, printed
by tools/profile_rules_lean.py per kernel/src/eval/lookup.rs:506; `pgDeclaredHbaEntry_listedKinds_eq_rules` by `rfl`).
The entry carries no zero-key count (`counts = []`).

THE GAP KINDS AND THE CAP are `PgDeclaredSu1.gapKinds` and `PgDeclaredSu1.lookupCap` (profiles/PgDeclaredSu1Word.lean);
the answer kind and decided words are `pgDeclaredAnswerKind` and `pgDeclaredHoldsWords ++ pgDeclaredDisprovenWords`
(profiles/ModelWordProfiles.lean).

WHAT AN ENTRY SAYS: only that the word program's word for these six ids, from a run's facts file, is the model's word
on those facts at this entry's run, lookups, copies, empty declarations, kinds, gap kinds and cap.

NOT ESTABLISHED HERE: that an evaluator's run is the model's (or that an evaluator runs the rows in this order); that
the printed term (`PgDeclaredHostAccessRules` from kernel/profiles/pg-declared/host-access's four files) is what the
evaluator's load decodes from those JSON files; whether kernel/profiles/pg-declared/host-access/KINDS.maker.json's own
declarations satisfy the remaining `check_empty` checks of kernel/src/eval/lookup.rs:467-537 (same-group and
cross-group listed-maker and E2/E3 checks, operand work-table and `work_kinds` checks against
kernel/vocab/KIND-FILE.json, and `Empty::At.none` omitted from printed `EmptyDecl`: that is the compiled evaluator's
refusal at kernel/src/eval/lookup.rs:467-537, not established here; see profiles/RuleSetEmpty.lean:37-60); that the
model's copy-before-membership rules agree with kernel/src/eval/lookup.rs:730-1067 and 1351-1401 (see
profiles/RuleSetCopy.lean for the remaining model-side limits); that the cap and the gap kinds are the ones the
evaluator runs with; and anything of what a word MEANS.

THE TABLE lists this entry under `pg-declared` (`pgDeclaredWord`, profiles/ModelWordProfiles.lean), last in `entries`
of profiles/ModelWordTable.lean. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The seventy-two rows of `PgDeclaredHostAccessRules.rules` in the scheduler model's order
(`PgDeclaredHbaLoad.runPlaces`). -/
def pgDeclaredHbaRun : List EachRule :=
  [PgDeclaredHostAccessRules.rule0, PgDeclaredHostAccessRules.rule1, PgDeclaredHostAccessRules.rule2,
   PgDeclaredHostAccessRules.rule3, PgDeclaredHostAccessRules.rule4, PgDeclaredHostAccessRules.rule5,
   PgDeclaredHostAccessRules.rule6, PgDeclaredHostAccessRules.rule7, PgDeclaredHostAccessRules.rule8,
   PgDeclaredHostAccessRules.rule9, PgDeclaredHostAccessRules.rule10, PgDeclaredHostAccessRules.rule11,
   PgDeclaredHostAccessRules.rule12, PgDeclaredHostAccessRules.rule13, PgDeclaredHostAccessRules.rule14,
   PgDeclaredHostAccessRules.rule15, PgDeclaredHostAccessRules.rule16, PgDeclaredHostAccessRules.rule17,
   PgDeclaredHostAccessRules.rule18, PgDeclaredHostAccessRules.rule19, PgDeclaredHostAccessRules.rule20,
   PgDeclaredHostAccessRules.rule21, PgDeclaredHostAccessRules.rule22, PgDeclaredHostAccessRules.rule23,
   PgDeclaredHostAccessRules.rule24, PgDeclaredHostAccessRules.rule25, PgDeclaredHostAccessRules.rule26,
   PgDeclaredHostAccessRules.rule27, PgDeclaredHostAccessRules.rule28, PgDeclaredHostAccessRules.rule29,
   PgDeclaredHostAccessRules.rule30, PgDeclaredHostAccessRules.rule32, PgDeclaredHostAccessRules.rule33,
   PgDeclaredHostAccessRules.rule34, PgDeclaredHostAccessRules.rule35, PgDeclaredHostAccessRules.rule36,
   PgDeclaredHostAccessRules.rule37, PgDeclaredHostAccessRules.rule38, PgDeclaredHostAccessRules.rule40,
   PgDeclaredHostAccessRules.rule41, PgDeclaredHostAccessRules.rule42, PgDeclaredHostAccessRules.rule43,
   PgDeclaredHostAccessRules.rule44, PgDeclaredHostAccessRules.rule45, PgDeclaredHostAccessRules.rule46,
   PgDeclaredHostAccessRules.rule48, PgDeclaredHostAccessRules.rule49, PgDeclaredHostAccessRules.rule50,
   PgDeclaredHostAccessRules.rule51, PgDeclaredHostAccessRules.rule52, PgDeclaredHostAccessRules.rule53,
   PgDeclaredHostAccessRules.rule54, PgDeclaredHostAccessRules.rule56, PgDeclaredHostAccessRules.rule57,
   PgDeclaredHostAccessRules.rule58, PgDeclaredHostAccessRules.rule59, PgDeclaredHostAccessRules.rule60,
   PgDeclaredHostAccessRules.rule61, PgDeclaredHostAccessRules.rule62, PgDeclaredHostAccessRules.rule64,
   PgDeclaredHostAccessRules.rule65, PgDeclaredHostAccessRules.rule66, PgDeclaredHostAccessRules.rule67,
   PgDeclaredHostAccessRules.rule68, PgDeclaredHostAccessRules.rule69, PgDeclaredHostAccessRules.rule70,
   PgDeclaredHostAccessRules.rule31, PgDeclaredHostAccessRules.rule39, PgDeclaredHostAccessRules.rule47,
   PgDeclaredHostAccessRules.rule55, PgDeclaredHostAccessRules.rule63, PgDeclaredHostAccessRules.rule71]

/-- THE DECLARED POSTGRESQL HOST-ACCESS ENTRY: the seventy-two rows of `PgDeclaredHostAccessRules.rules` in scheduled
order, its eighteen member lookups (seven chained on earlier copies), twenty-eight copies, nine `.at` empty
declarations (`PgDeclaredHostAccessRules.empties`), and twenty-three listed maker kinds
(`PgDeclaredHostAccessRules.listedKinds`), at the tree's gap kinds and cap, answering with `pda.obligation`. -/
def pgDeclaredHbaEntry : Entry where
  run := pgDeclaredHbaRun
  own := pgDeclaredHbaRun
  members := PgDeclaredHostAccessRules.members
  lookups := PgDeclaredHostAccessRules.lookups
  decls := PgDeclaredHostAccessRules.makerKinds ++ PgDeclaredHostAccessRules.answerKinds
  gaps := PgDeclaredSu1.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := pgDeclaredAnswerKind
  decided := pgDeclaredHoldsWords ++ pgDeclaredDisprovenWords
  emptyKinds := PgDeclaredHostAccessRules.emptyKinds
  empties := PgDeclaredHostAccessRules.empties
  listedKinds := PgDeclaredHostAccessRules.listedKinds

/-- The ids computed from the entry's own rules are `HBA-1`, `HBA-2`, `HBA-3`, `HBA-4`, `HBA-5` and `HBA-6`, in run
order. -/
theorem pgDeclaredHbaEntry_ids :
    idsOf pgDeclaredHbaEntry = ["HBA-1", "HBA-2", "HBA-3", "HBA-4", "HBA-5", "HBA-6"] := by
  decide +kernel

/-- THE ENTRY'S COPIES, WHOLE: all twenty-eight copies of its lookups (sixteen Form 1 literal-key and twelve Form 2
operand-key), in declared order. -/
theorem pgDeclaredHbaEntry_copies : pgDeclaredHbaEntry.copies =
    [⟨"pd.hba_rule", "hba_major", "pd.hba_document", .literal "m2", "doc", "major"⟩,
     ⟨"pd.hba_rule", "hba_loaded", "pd.hba_document", .literal "m2", "doc", "loaded"⟩,
     ⟨"pd.hba_rule", "hba_file", "pd.hba_document", .literal "m2", "doc", "hba_file_read"⟩,
     ⟨"pd.hba_tuple", "hba_major", "pd.hba_document", .literal "m2", "doc", "major"⟩,
     ⟨"pd.hba_tuple", "hba_loaded", "pd.hba_document", .literal "m2", "doc", "loaded"⟩,
     ⟨"pd.hba_tuple", "hba_file", "pd.hba_document", .literal "m2", "doc", "hba_file_read"⟩,
     ⟨"pd.hba_tuple", "hba_repl_dom", "pd.hba_repl_domain", .literal "m2", "doc", "replication"⟩,
     ⟨"pd.hba_tuple", "hba_m_excl", "pd.hba_rule", .operand "rule_excl", "rule", "method"⟩,
     ⟨"pd.hba_tuple", "hba_m_incl", "pd.hba_rule", .operand "rule_incl", "rule", "method"⟩,
     ⟨"pd.hba_tuple", "hba_pm_excl", "pd.hbap_rule", .operand "rule_excl", "hbap_thing", "hbap_method"⟩,
     ⟨"pd.hba_tuple", "hba_pm_incl", "pd.hbap_rule", .operand "rule_incl", "hbap_thing", "hbap_method"⟩,
     ⟨"pd.hba_match", "hba_major", "pd.hba_document", .literal "m2", "doc", "major"⟩,
     ⟨"pd.hba_match", "hba_loaded", "pd.hba_document", .literal "m2", "doc", "loaded"⟩,
     ⟨"pd.hba_match", "hba_file", "pd.hba_document", .literal "m2", "doc", "hba_file_read"⟩,
     ⟨"pd.hba_match", "hba_r_type", "pd.hba_rule", .operand "rule", "rule", "rtype"⟩,
     ⟨"pd.hba_match", "hba_r_method", "pd.hba_rule", .operand "rule", "rule", "method"⟩,
     ⟨"pd.hba_match", "hba_r_cc", "pd.hba_rule", .operand "rule", "rule", "clientcert"⟩,
     ⟨"pd.hba_match", "hba_pm", "pd.hbap_rule", .operand "rule", "hbap_thing", "hbap_method"⟩,
     ⟨"pd.hba_intended", "hba_major", "pd.hba_document", .literal "m2", "doc", "major"⟩,
     ⟨"pd.hba_intended", "hba_loaded", "pd.hba_document", .literal "m2", "doc", "loaded"⟩,
     ⟨"pd.hba_intended", "hba_file", "pd.hba_document", .literal "m2", "doc", "hba_file_read"⟩,
     ⟨"pd.hba_intended", "hba_m_excl", "pd.hba_rule", .operand "rule_excl", "rule", "method"⟩,
     ⟨"pd.hba_intended", "hba_m_incl", "pd.hba_rule", .operand "rule_incl", "rule", "method"⟩,
     ⟨"pd.hba_intended", "hba_pm_excl", "pd.hbap_rule", .operand "rule_excl", "hbap_thing", "hbap_method"⟩,
     ⟨"pd.hba_intended", "hba_pm_incl", "pd.hbap_rule", .operand "rule_incl", "hbap_thing", "hbap_method"⟩,
     ⟨"pd.hbap_user", "hba_file", "pd.hba_document", .literal "m2", "doc", "hba_file_read"⟩,
     ⟨"pd.hbap_db", "hba_file", "pd.hba_document", .literal "m2", "doc", "hba_file_read"⟩,
     ⟨"pd.hbap_entry", "hba_file", "pd.hba_document", .literal "m2", "doc", "hba_file_read"⟩] := by
  decide +kernel

/-- THE ENTRY'S EMPTY DECLARATIONS EQUAL THE PRINTED RULE TERM'S: `pgDeclaredHbaEntry.empties` is literally
`PgDeclaredHostAccessRules.empties`, printed from kernel/profiles/pg-declared/host-access/KINDS.maker.json. -/
theorem pgDeclaredHbaEntry_empties_eq_rules :
    pgDeclaredHbaEntry.empties = PgDeclaredHostAccessRules.empties := rfl

/-- THE ENTRY'S EMPTY DECLARATIONS, WHOLE: the nine `.at` declarations of `PgDeclaredHostAccessRules.empties`. -/
theorem pgDeclaredHbaEntry_empties : pgDeclaredHbaEntry.empties =
    [⟨"pd.hba_rule", .at "pd.hba_document" "hba_file_read" "complete"⟩,
     ⟨"pd.hba_tuple", .at "pd.hba_document" "domain_files" "complete"⟩,
     ⟨"pd.hba_match", .at "pd.hba_document" "domain_files" "complete"⟩,
     ⟨"pd.hba_intended", .at "pd.hba_document" "flows_read" "complete"⟩,
     ⟨"pd.hbap_user", .at "pd.hba_document" "domain_files" "complete"⟩,
     ⟨"pd.hbap_db", .at "pd.hba_document" "domain_files" "complete"⟩,
     ⟨"pd.hbap_rule", .at "pd.hba_document" "hba_file_read" "complete"⟩,
     ⟨"pd.hbap_entry", .at "pd.hba_document" "hba_file_read" "complete"⟩,
     ⟨"pd.hbap_flow", .at "pd.hba_document" "flows_read" "complete"⟩] := rfl

/-- THE ENTRY'S LISTED KINDS EQUAL THE PRINTED RULE TERM'S: `pgDeclaredHbaEntry.listedKinds` is literally
`PgDeclaredHostAccessRules.listedKinds`, printed from kernel/profiles/pg-declared/host-access/KINDS.maker.json. -/
theorem pgDeclaredHbaEntry_listedKinds_eq_rules :
    pgDeclaredHbaEntry.listedKinds = PgDeclaredHostAccessRules.listedKinds := rfl

/-- No kind stands twice in the entry's kinds' declarations. -/
theorem pgDeclaredHbaEntry_decls_nodup :
    (pgDeclaredHbaEntry.decls.map (fun (k : KindDecl) => k.kind)).Nodup := by
  decide +kernel

/-- The entry's decided words are `holds` and `fails`. -/
theorem pgDeclaredHbaEntry_decided : pgDeclaredHbaEntry.decided = ["holds", "fails"] := rfl

/-- The rows of the entry's run that bear the rule id of a row of its `own` are the list `own`, row for row. -/
theorem pgDeclaredHbaEntry_own :
    pgDeclaredHbaEntry.run.filter (inOwn pgDeclaredHbaEntry) = pgDeclaredHbaEntry.own :=
  List.filter_eq_self.mpr (fun _ hr => List.elem_eq_true_of_mem (List.mem_map_of_mem hr))

/-- Every name a row of the entry's run keys on is taken for a key on its relation's facts. -/
theorem pgDeclaredHbaEntry_keys :
    ∀ r ∈ pgDeclaredHbaEntry.run, ∀ n ∈ keyNames r, KeyTaken pgDeclaredHbaEntry r.relation n := by
  decide +kernel

/-- Every name a row of the entry's run tests in its table's rows is written on its relation's facts. -/
theorem pgDeclaredHbaEntry_tests :
    ∀ r ∈ pgDeclaredHbaEntry.run, ∀ pr ∈ r.table.rows, ∀ p ∈ pr.«when»,
      NameWritten pgDeclaredHbaEntry r.relation p.field.name := by
  decide +kernel

/-- Every name an expected entry of a row of the entry's run stamps is written on its relation's facts. -/
theorem pgDeclaredHbaEntry_stamps :
    ∀ r ∈ pgDeclaredHbaEntry.run, ∀ x ∈ r.expects, ∀ p ∈ x.stamp,
      NameWritten pgDeclaredHbaEntry r.relation p.1 := by
  decide +kernel

/-- THE LINES OF THE DECLARED POSTGRESQL HOST-ACCESS ENTRY (`EntryLines`): check, own rows, answer names, unasked
answers, stamped answers, closed decided words, `LookupLines` (all 46 lookups: 28 copies and 18 memberships including 7
chained copy-keyed memberships, with `reads` via `reads_of_parts` and `memberCopyKeys`), and `EmptyLines` (all 9 `.at`
empty declarations covering `PgDeclaredHostAccessRules.emptyKinds`). -/
theorem pgDeclaredHbaEntry_lines : EntryLines pgDeclaredHbaEntry where
  ok := by decide +kernel
  own := pgDeclaredHbaEntry_own
  answer_names := by
    show ∀ r ∈ pgDeclaredHbaEntry.run,
      "word" ∉ answerLeadNames r.keys r.stamp r.expects ∧ "missing" ∉ answerLeadNames r.keys r.stamp r.expects
    decide +kernel
  answers_unasked := by decide +kernel
  answer_stamped := by decide +kernel
  decided_closed := by decide
  lookups :=
    { carried := by decide +kernel
      members := by decide +kernel
      declared := by decide +kernel
      names := by decide +kernel
      unasked := by decide +kernel
      reads := fun r hr =>
        reads_of_parts (pgDeclaredHbaEntry_keys r hr) (pgDeclaredHbaEntry_tests r hr)
          (pgDeclaredHbaEntry_stamps r hr)
      memberCopyKeys := by decide +kernel }
  empties :=
    { cover := by decide
      subset := by decide
      nodup := by decide
      declared := by decide +kernel }

end Assure.ModelWord
