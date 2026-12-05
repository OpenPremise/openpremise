import profiles.ModelWordEntry
import profiles.ModelWordEntryReads
import profiles.PgDeclaredRowSecurityRules
import profiles.PgDeclaredSu1Word

/-! One entry of the model word's table, in a file of its own: the entry `pgDeclaredRlsEntry` for declared PostgreSQL's
row-security group kernel/profiles/pg-declared/row-security (the printed term profiles/PgDeclaredRowSecurityRules.lean,
thirty-nine rows), its showing line of the four ids its own rules stamp at the answer kind `pda.obligation`
(`pgDeclaredRlsEntry_ids`: `RLS-1`, `RLS-2`, `RLS-3`, `RLS-4`), its line stating its nineteen copies whole
(`pgDeclaredRlsEntry_copies`), its six empty declarations bound in Lean to `PgDeclaredRowSecurityRules.empties`
(`pgDeclaredRlsEntry_empties_eq_rules`, `pgDeclaredRlsEntry_empties`), its sixteen listed maker kinds bound in Lean to
`PgDeclaredRowSecurityRules.listedKinds` (`pgDeclaredRlsEntry_listedKinds_eq_rules`), its one zero-key count
(`pgDeclaredRlsEntry_counts`), and its lines (`pgDeclaredRlsEntry_lines`, the `EntryLines` of
profiles/ModelWordEntry.lean). Its line that its run is the scheduler model's schedule stands in
profiles/ModelWordEntryPgRlsScheduled.lean. All four ids have built lines in
kernel/profiles/pg-declared/CLAIMS-TABLE.json, each held to `pda.obligation` by its row
`profile-entry/pg-declared/answer-kind/<ID>` of ci/spec/vocab/ROWS.json.

THE RUN IS THE GROUP'S OWN ROWS IN SCHEDULED ORDER: no row of the term reads a kind that another group's rows emit. The
scheduler's model runs the thirty-nine rows in priority-then-source order (`profiles/PgDeclaredRlsLoad.lean`,
`scheduled`): the thirteen priority-0 rows (`0..12`), then the twenty-two priority-1 part-fold rows (`13..16`,
`18..24`, `26..31`, `33..37`), then the four priority-2 obligation-fold rows (`17`, `25`, `32`, `38`). Both `run` and
`own` carry these thirty-nine rows in that order (`pgDeclaredRlsEntry_own`).

THE LOOKUPS are the term's `lookups`, every lookup its two kinds files declare (eighty-six in all): nineteen copies
(seventeen Form 1 literal-key copies and two Form 2 operand-key copies on `command`, taking eleven string operands and
eight boolean operands), sixty-six member lookups (of which two on `pd.rls_tuple` are chained copy-keyed memberships:
`rls_letter_held` keyed on Form 2 copy `rls_pin_letter` and `rls_any_delete` keyed on Form 1 copy `rls_del_letter`),
and one zero-key count (`rlsp_prot_count` on `pd.rlsp_doc` counting `pd.rlsp_protected`). Every lookup target stands in
the group's own maker and answer kinds (`pgDeclaredRlsEntry_decls_nodup`).

THE EMPTY DECLARATIONS are `PgDeclaredRowSecurityRules.empties`, printed directly from
kernel/profiles/pg-declared/row-security/KINDS.maker.json (sha256
`465847c77c65b835674ee4a96f3314973527a54efeb5ff8e7aad74d4aa9f2660`) by tools/profile_rules_lean.py (opted in via
profiles/RULE-TERMS-WIDE.json, which parses `listing`, `omit`, and `empty` and refuses evaluator `empty`, listing
mismatches, and absent `at` `none` of kernel/src/eval/lookup.rs:397-412, 431-456, 483-497, 527-528): `pd.rls_required`
(lines 538-543), `pd.rls_policy` (lines 603-608), `pd.rls_tuple` (lines 2743-2748), `pd.rlsp_protected` (lines
2764-2769), `pd.rlsp_path` (lines 2881-2886), and `pd.rlsp_pair` (lines 3073-3078).
`pgDeclaredRlsEntry_empties_eq_rules` proves in Lean (`rfl`) that
`pgDeclaredRlsEntry.empties = PgDeclaredRowSecurityRules.empties`, and `EmptyLines` holds these six against
`PgDeclaredRowSecurityRules.emptyKinds` (`cover`, `subset`, `nodup`), `decls`, `gaps`, and `run`.

THE LISTED KINDS AND ZERO-KEY COUNT: `pgDeclaredRlsEntry.listedKinds` is literally
`PgDeclaredRowSecurityRules.listedKinds` (all sixteen non-gap `fact_maker` non-source kinds of
kernel/profiles/pg-declared/row-security/KINDS.maker.json, printed by tools/profile_rules_lean.py per
kernel/src/eval/lookup.rs:506; `pgDeclaredRlsEntry_listedKinds_eq_rules` by `rfl`). `pgDeclaredRlsEntry.counts` holds
the one zero-key count `⟨"pd.rlsp_doc", "rlsp_prot_count", "pd.rlsp_protected", true⟩` (`pgDeclaredRlsEntry_counts` by
`rfl`), and `CountLines` holds `cover`, `subset`, `nodup`, `declared`, and `listed` (`inListed = true = decide
("pd.rlsp_protected" ∈ pgDeclaredRlsEntry.listedKinds)`).

THE GAP KINDS AND THE CAP are `PgDeclaredSu1.gapKinds` and `PgDeclaredSu1.lookupCap` (profiles/PgDeclaredSu1Word.lean);
the answer kind and decided words are `pgDeclaredAnswerKind` and `pgDeclaredHoldsWords ++ pgDeclaredDisprovenWords`
(profiles/ModelWordProfiles.lean).

WHAT AN ENTRY SAYS: only that the word program's word for these four ids, from a run's facts file, is the model's word
on those facts at this entry's run, lookups, copies, empty declarations, zero-key counts, kinds, gap kinds and cap.

NOT ESTABLISHED HERE: that an evaluator's run is the model's (or that an evaluator runs the rows in this order); that
the printed term (`PgDeclaredRowSecurityRules` from kernel/profiles/pg-declared/row-security's four files) is what the
evaluator's load decodes from those JSON files; whether kernel/profiles/pg-declared/row-security/KINDS.maker.json's own
declarations satisfy the remaining `check_empty` checks of kernel/src/eval/lookup.rs:467-537 (same-group and
cross-group listed-maker and E2/E3 checks, operand work-table and `work_kinds` checks against
kernel/vocab/KIND-FILE.json, and `Empty::At.none` omitted from printed `EmptyDecl`: that is the compiled evaluator's
refusal at kernel/src/eval/lookup.rs:467-537, not established here; see profiles/RuleSetEmpty.lean:37-60); that the
model's copy-before-membership and zero-key count rules agree with kernel/src/eval/lookup.rs:730-1067 and 1351-1401
(see profiles/RuleSetCopy.lean and profiles/RuleSetCount.lean for the remaining model-side limits); that the cap and
the gap kinds are the ones the evaluator runs with; and anything of what a word MEANS.

THE TABLE lists this entry under `pg-declared` (`pgDeclaredWord`, profiles/ModelWordProfiles.lean), last in `entries`
of profiles/ModelWordTable.lean. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The thirty-nine rows of `PgDeclaredRowSecurityRules.rules` in the scheduler model's order
(`PgDeclaredRlsLoad.runPlaces`). -/
def pgDeclaredRlsRun : List EachRule :=
  [PgDeclaredRowSecurityRules.rule0, PgDeclaredRowSecurityRules.rule1, PgDeclaredRowSecurityRules.rule2,
   PgDeclaredRowSecurityRules.rule3, PgDeclaredRowSecurityRules.rule4, PgDeclaredRowSecurityRules.rule5,
   PgDeclaredRowSecurityRules.rule6, PgDeclaredRowSecurityRules.rule7, PgDeclaredRowSecurityRules.rule8,
   PgDeclaredRowSecurityRules.rule9, PgDeclaredRowSecurityRules.rule10, PgDeclaredRowSecurityRules.rule11,
   PgDeclaredRowSecurityRules.rule12, PgDeclaredRowSecurityRules.rule13, PgDeclaredRowSecurityRules.rule14,
   PgDeclaredRowSecurityRules.rule15, PgDeclaredRowSecurityRules.rule16, PgDeclaredRowSecurityRules.rule18,
   PgDeclaredRowSecurityRules.rule19, PgDeclaredRowSecurityRules.rule20, PgDeclaredRowSecurityRules.rule21,
   PgDeclaredRowSecurityRules.rule22, PgDeclaredRowSecurityRules.rule23, PgDeclaredRowSecurityRules.rule24,
   PgDeclaredRowSecurityRules.rule26, PgDeclaredRowSecurityRules.rule27, PgDeclaredRowSecurityRules.rule28,
   PgDeclaredRowSecurityRules.rule29, PgDeclaredRowSecurityRules.rule30, PgDeclaredRowSecurityRules.rule31,
   PgDeclaredRowSecurityRules.rule33, PgDeclaredRowSecurityRules.rule34, PgDeclaredRowSecurityRules.rule35,
   PgDeclaredRowSecurityRules.rule36, PgDeclaredRowSecurityRules.rule37, PgDeclaredRowSecurityRules.rule17,
   PgDeclaredRowSecurityRules.rule25, PgDeclaredRowSecurityRules.rule32, PgDeclaredRowSecurityRules.rule38]

/-- THE DECLARED POSTGRESQL ROW-SECURITY ENTRY: the thirty-nine rows of `PgDeclaredRowSecurityRules.rules` in scheduled
order, its sixty-six member lookups (two chained on earlier copies), nineteen copies, one zero-key count
(`rlsp_prot_count`), six `.at` empty declarations (`PgDeclaredRowSecurityRules.empties`), and sixteen listed maker
kinds (`PgDeclaredRowSecurityRules.listedKinds`), at the tree's gap kinds and cap, answering with `pda.obligation`. -/
def pgDeclaredRlsEntry : Entry where
  run := pgDeclaredRlsRun
  own := pgDeclaredRlsRun
  members := PgDeclaredRowSecurityRules.members
  lookups := PgDeclaredRowSecurityRules.lookups
  decls := PgDeclaredRowSecurityRules.makerKinds ++ PgDeclaredRowSecurityRules.answerKinds
  gaps := PgDeclaredSu1.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := pgDeclaredAnswerKind
  decided := pgDeclaredHoldsWords ++ pgDeclaredDisprovenWords
  emptyKinds := PgDeclaredRowSecurityRules.emptyKinds
  empties := PgDeclaredRowSecurityRules.empties
  listedKinds := PgDeclaredRowSecurityRules.listedKinds
  counts := [⟨"pd.rlsp_doc", "rlsp_prot_count", "pd.rlsp_protected", true⟩]

/-- The ids computed from the entry's own rules are `RLS-1`, `RLS-2`, `RLS-3` and `RLS-4`, in run order. -/
theorem pgDeclaredRlsEntry_ids :
    idsOf pgDeclaredRlsEntry = ["RLS-1", "RLS-2", "RLS-3", "RLS-4"] := by
  decide +kernel

/-- THE ENTRY'S COPIES, WHOLE: all nineteen copies of its lookups (seventeen Form 1 literal-key and two Form 2
operand-key), in declared order. -/
theorem pgDeclaredRlsEntry_copies : pgDeclaredRlsEntry.copies =
    [⟨"pd.rls_required", "rls_q_protected", "pd.rls_doc", .literal "rls_table", "section", "protected"⟩,
     ⟨"pd.rls_required", "rls_q_pcomplete", "pd.rls_doc", .literal "rls_table", "section", "paths_complete"⟩,
     ⟨"pd.rls_required", "rls_q_input", "pd.rls_doc", .literal "rls_table", "section", "input_form"⟩,
     ⟨"pd.rls_required", "rls_q_grammar", "pd.rls_doc", .literal "rls_table", "section", "grammar"⟩,
     ⟨"pd.rls_required", "rls_q_cmdpin", "pd.rls_doc", .literal "rls_table", "section", "cmd_pinned"⟩,
     ⟨"pd.rls_tuple", "rls_d_protected", "pd.rls_doc", .literal "rls_table", "section", "protected"⟩,
     ⟨"pd.rls_tuple", "rls_d_enabled", "pd.rls_doc", .literal "rls_table", "section", "enabled"⟩,
     ⟨"pd.rls_tuple", "rls_d_force", "pd.rls_doc", .literal "rls_table", "section", "force"⟩,
     ⟨"pd.rls_tuple", "rls_d_pcomplete", "pd.rls_doc", .literal "rls_table", "section", "paths_complete"⟩,
     ⟨"pd.rls_tuple", "rls_d_input", "pd.rls_doc", .literal "rls_table", "section", "input_form"⟩,
     ⟨"pd.rls_tuple", "rls_d_grammar", "pd.rls_doc", .literal "rls_table", "section", "grammar"⟩,
     ⟨"pd.rls_tuple", "rls_d_pred", "pd.rls_doc", .literal "rls_table", "section", "declared_predicate"⟩,
     ⟨"pd.rls_tuple", "rls_d_letters", "pd.rls_doc", .literal "rls_table", "section", "letters_pinned"⟩,
     ⟨"pd.rls_tuple", "rls_d_cmdpin", "pd.rls_doc", .literal "rls_table", "section", "cmd_pinned"⟩,
     ⟨"pd.rls_tuple", "rls_pin_letter", "pd.rls_pin_letter", .operand "command", "command", "letter"⟩,
     ⟨"pd.rls_tuple", "rls_pin_column", "pd.rls_pin_letter", .operand "command", "command", "column_level"⟩,
     ⟨"pd.rls_tuple", "rls_del_letter", "pd.rls_pin_letter", .literal "DELETE", "command", "letter"⟩,
     ⟨"pd.rlsp_path", "rlsp_p_major", "pd.rlsp_doc", .literal "rls_table", "name", "rlsp_major"⟩,
     ⟨"pd.rlsp_pair", "rlsp_pp_force", "pd.rls_doc", .literal "rls_table", "section", "force"⟩] := by
  decide +kernel

/-- THE ENTRY'S EMPTY DECLARATIONS EQUAL THE PRINTED RULE TERM'S: `pgDeclaredRlsEntry.empties` is literally
`PgDeclaredRowSecurityRules.empties`, printed from kernel/profiles/pg-declared/row-security/KINDS.maker.json. -/
theorem pgDeclaredRlsEntry_empties_eq_rules :
    pgDeclaredRlsEntry.empties = PgDeclaredRowSecurityRules.empties := rfl

/-- THE ENTRY'S EMPTY DECLARATIONS, WHOLE: the six `.at` declarations of `PgDeclaredRowSecurityRules.empties`. -/
theorem pgDeclaredRlsEntry_empties : pgDeclaredRlsEntry.empties =
    [⟨"pd.rls_required", .at "pd.rls_doc" "doc_required_read" "none_declared"⟩,
     ⟨"pd.rls_policy", .at "pd.rls_doc" "doc_policies_read" "complete"⟩,
     ⟨"pd.rls_tuple", .at "pd.rls_doc" "doc_paths_read" "complete"⟩,
     ⟨"pd.rlsp_protected", .at "pd.rlsp_doc" "rlsp_prot_shape" "none_named"⟩,
     ⟨"pd.rlsp_path", .at "pd.rls_doc" "doc_paths_read" "complete"⟩,
     ⟨"pd.rlsp_pair", .at "pd.rls_doc" "doc_pairs_read" "complete"⟩] := rfl

/-- THE ENTRY'S LISTED KINDS EQUAL THE PRINTED RULE TERM'S: `pgDeclaredRlsEntry.listedKinds` is literally
`PgDeclaredRowSecurityRules.listedKinds`, printed from kernel/profiles/pg-declared/row-security/KINDS.maker.json. -/
theorem pgDeclaredRlsEntry_listedKinds_eq_rules :
    pgDeclaredRlsEntry.listedKinds = PgDeclaredRowSecurityRules.listedKinds := rfl

/-- THE ENTRY'S ZERO-KEY COUNTS, WHOLE: the one zero-key count `rlsp_prot_count` on `pd.rlsp_doc` counting
`pd.rlsp_protected` (`inListed = true`). -/
theorem pgDeclaredRlsEntry_counts : pgDeclaredRlsEntry.counts =
    [⟨"pd.rlsp_doc", "rlsp_prot_count", "pd.rlsp_protected", true⟩] := rfl

/-- No kind stands twice in the entry's kinds' declarations. -/
theorem pgDeclaredRlsEntry_decls_nodup :
    (pgDeclaredRlsEntry.decls.map (fun (k : KindDecl) => k.kind)).Nodup := by
  decide +kernel

/-- The entry's decided words are `holds` and `fails`. -/
theorem pgDeclaredRlsEntry_decided : pgDeclaredRlsEntry.decided = ["holds", "fails"] := rfl

/-- The rows of the entry's run that bear the rule id of a row of its `own` are the list `own`, row for row. -/
theorem pgDeclaredRlsEntry_own :
    pgDeclaredRlsEntry.run.filter (inOwn pgDeclaredRlsEntry) = pgDeclaredRlsEntry.own :=
  List.filter_eq_self.mpr (fun _ hr => List.elem_eq_true_of_mem (List.mem_map_of_mem hr))

/-- Every name a row of the entry's run keys on is taken for a key on its relation's facts. -/
theorem pgDeclaredRlsEntry_keys :
    ∀ r ∈ pgDeclaredRlsEntry.run, ∀ n ∈ keyNames r, KeyTaken pgDeclaredRlsEntry r.relation n := by
  decide +kernel

/-- Every name a row of the entry's run tests in its table's rows is written on its relation's facts. -/
theorem pgDeclaredRlsEntry_tests :
    ∀ r ∈ pgDeclaredRlsEntry.run, ∀ pr ∈ r.table.rows, ∀ p ∈ pr.«when»,
      NameWritten pgDeclaredRlsEntry r.relation p.field.name := by
  decide +kernel

/-- Every name an expected entry of a row of the entry's run stamps is written on its relation's facts. -/
theorem pgDeclaredRlsEntry_stamps :
    ∀ r ∈ pgDeclaredRlsEntry.run, ∀ x ∈ r.expects, ∀ p ∈ x.stamp,
      NameWritten pgDeclaredRlsEntry r.relation p.1 := by
  decide +kernel

/-- THE LINES OF THE DECLARED POSTGRESQL ROW-SECURITY ENTRY (`EntryLines`): check, own rows, answer names, unasked
answers, stamped answers, closed decided words, `LookupLines` (all 86 lookups: 19 copies, 66 memberships including 2
chained copy-keyed memberships, and 1 zero-key count, with `reads` via `reads_of_parts` and `memberCopyKeys`),
`EmptyLines` (all 6 `.at` empty declarations covering `PgDeclaredRowSecurityRules.emptyKinds`), and `CountLines` (the 1
zero-key count `rlsp_prot_count`, with `listed` held to `PgDeclaredRowSecurityRules.listedKinds`). -/
theorem pgDeclaredRlsEntry_lines : EntryLines pgDeclaredRlsEntry where
  ok := by decide +kernel
  own := pgDeclaredRlsEntry_own
  answer_names := by
    show ∀ r ∈ pgDeclaredRlsEntry.run,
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
        reads_of_parts (pgDeclaredRlsEntry_keys r hr) (pgDeclaredRlsEntry_tests r hr)
          (pgDeclaredRlsEntry_stamps r hr)
      memberCopyKeys := by decide +kernel }
  empties :=
    { cover := by decide
      subset := by decide
      nodup := by decide
      declared := by decide +kernel }
  counts :=
    { cover := by decide +kernel
      subset := by decide +kernel
      nodup := by decide
      declared := by decide +kernel
      listed := by decide }

end Assure.ModelWord
