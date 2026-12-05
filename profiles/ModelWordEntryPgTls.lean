import profiles.ModelWordEntry
import profiles.ModelWordEntryReads
import profiles.PgDeclaredTlsRules
import profiles.PgDeclaredSuperuserRules
import profiles.PgDeclaredSu1Word

/-! One entry of the model word's table, in a file of its own: the entry `pgDeclaredTlsEntry` for declared PostgreSQL's
TLS group kernel/profiles/pg-declared/tls (the printed term profiles/PgDeclaredTlsRules.lean, eighty rows), its showing
line of the five ids its own rules stamp at the answer kind `pda.obligation` (`pgDeclaredTlsEntry_ids`: `TLS-1`,
`TLS-2`, `TLS-3`, `TLS-4`, `TLS-5`), its line stating its thirty-two copies whole (`pgDeclaredTlsEntry_copies`), its
six empty declarations bound in Lean to `PgDeclaredTlsRules.empties` (`pgDeclaredTlsEntry_empties_eq_rules`,
`pgDeclaredTlsEntry_empties`), and its lines (`pgDeclaredTlsEntry_lines`, the `EntryLines` of
profiles/ModelWordEntry.lean). Its line that its run is the scheduler model's schedule stands in
profiles/ModelWordEntryPgTlsScheduled.lean. All five ids have built lines in
kernel/profiles/pg-declared/CLAIMS-TABLE.json, each held to `pda.obligation` by its row
`profile-entry/pg-declared/answer-kind/<ID>` of ci/spec/vocab/ROWS.json.

THE RUN IS THE GROUP'S OWN ROWS IN SCHEDULED ORDER: no row of the term reads a kind that another group's rows emit. The
scheduler's model runs the eighty rows in priority-then-source order (`profiles/PgDeclaredTlsLoad.lean`, `scheduled`):
the twenty-two priority-0 rows (`0..21`), then the fifty-three priority-1 part-fold rows (`22..32`, `34..44`, `46..56`,
`58..67`, `69..78`), then the five priority-2 obligation-fold rows (`33`, `45`, `57`, `68`, `79`). Both `run` and `own`
carry these eighty rows in that order (`pgDeclaredTlsEntry_own`).

THE LOOKUPS are the term's `lookups`, every lookup its two kinds files declare: thirty-two copies (twenty-four Form 1
literal-key copies, four taking integer operand `major`, and eight Form 2 operand-key copies) and thirty member lookups
and no count. Four copies on `pd.tls_decl` and `pd.tls_server` look in two maker kinds declared by the superuser group
(`pd.server_release` and `pd.b67p_m7_decl`), so `decls` carries `PgDeclaredSuperuserRules.makerKinds` beside the TLS
group's maker and answer kinds (`pgDeclaredTlsEntry_decls_nodup`).

THE EMPTY DECLARATIONS are `PgDeclaredTlsRules.empties`, printed directly from
kernel/profiles/pg-declared/tls/KINDS.maker.json (sha256
`efb82c680793034f658cdee8d13957025431f0b103712a84c4ea841ef1a158cd`) by tools/profile_rules_lean.py (opted in via
profiles/RULE-TERMS-WIDE.json, which parses `listing`, `omit`, and `empty` and refuses evaluator `empty` and listing
mismatches of kernel/src/eval/lookup.rs:397-412, 431-456, 483-497): `pd.tls_channel` (lines 717-722),
`pd.tls_case_sens` (lines 1177-1182), `pd.tls_case_cert` (lines 1528-1533), `pd.tlsp_record` (lines 1763-1768),
`pd.tlsp_user_entry` (lines 1821-1826), and `pd.tlsp_channel` (lines 1925-1930). `pgDeclaredTlsEntry_empties_eq_rules`
proves in Lean (`rfl`) that `pgDeclaredTlsEntry.empties = PgDeclaredTlsRules.empties`, and `EmptyLines` holds these six
against `PgDeclaredTlsRules.emptyKinds` (`cover`, `subset`, `nodup`), `decls`, `gaps`, and `run`.

THE GAP KINDS AND THE CAP are `PgDeclaredSu1.gapKinds` and `PgDeclaredSu1.lookupCap` (profiles/PgDeclaredSu1Word.lean);
the answer kind and decided words are `pgDeclaredAnswerKind` and `pgDeclaredHoldsWords ++ pgDeclaredDisprovenWords`
(profiles/ModelWordProfiles.lean).

WHAT AN ENTRY SAYS: only that the word program's word for these five ids, from a run's facts file, is the model's word
on those facts at this entry's run, lookups, copies, empty declarations, kinds, gap kinds and cap.

NOT ESTABLISHED HERE: that an evaluator's run is the model's (or that an evaluator runs the rows in this order); that
the printed terms (`PgDeclaredTlsRules` from kernel/profiles/pg-declared/tls's four files and
`PgDeclaredSuperuserRules.makerKinds` from kernel/profiles/pg-declared/superuser) are what the evaluator's load decodes
from those JSON files; whether kernel/profiles/pg-declared/tls/KINDS.maker.json's own declarations satisfy the
remaining `check_empty` checks of kernel/src/eval/lookup.rs:467-537 (same-group and cross-group listed-maker and E2/E3
checks, operand work-table and `work_kinds` checks against kernel/vocab/KIND-FILE.json, and `Empty::At.none` omitted
from printed `EmptyDecl`: that is the compiled evaluator's refusal at kernel/src/eval/lookup.rs:467-537, not
established here; see profiles/RuleSetEmpty.lean:37-60 and profiles/RuleSetCopy.lean for the remaining model-side
limits); that the cap
and the gap kinds are the ones the evaluator runs with; and anything of what a word MEANS.

THE TABLE lists this entry under `pg-declared` (`pgDeclaredWord`, profiles/ModelWordProfiles.lean), last in `entries`
of profiles/ModelWordTable.lean. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The eighty rows of `PgDeclaredTlsRules.rules` in the scheduler model's order (`PgDeclaredTlsLoad.runPlaces`). -/
def pgDeclaredTlsRun : List EachRule :=
  [PgDeclaredTlsRules.rule0, PgDeclaredTlsRules.rule1, PgDeclaredTlsRules.rule2, PgDeclaredTlsRules.rule3,
   PgDeclaredTlsRules.rule4, PgDeclaredTlsRules.rule5, PgDeclaredTlsRules.rule6, PgDeclaredTlsRules.rule7,
   PgDeclaredTlsRules.rule8, PgDeclaredTlsRules.rule9, PgDeclaredTlsRules.rule10, PgDeclaredTlsRules.rule11,
   PgDeclaredTlsRules.rule12, PgDeclaredTlsRules.rule13, PgDeclaredTlsRules.rule14, PgDeclaredTlsRules.rule15,
   PgDeclaredTlsRules.rule16, PgDeclaredTlsRules.rule17, PgDeclaredTlsRules.rule18, PgDeclaredTlsRules.rule19,
   PgDeclaredTlsRules.rule20, PgDeclaredTlsRules.rule21, PgDeclaredTlsRules.rule22, PgDeclaredTlsRules.rule23,
   PgDeclaredTlsRules.rule24, PgDeclaredTlsRules.rule25, PgDeclaredTlsRules.rule26, PgDeclaredTlsRules.rule27,
   PgDeclaredTlsRules.rule28, PgDeclaredTlsRules.rule29, PgDeclaredTlsRules.rule30, PgDeclaredTlsRules.rule31,
   PgDeclaredTlsRules.rule32, PgDeclaredTlsRules.rule34, PgDeclaredTlsRules.rule35, PgDeclaredTlsRules.rule36,
   PgDeclaredTlsRules.rule37, PgDeclaredTlsRules.rule38, PgDeclaredTlsRules.rule39, PgDeclaredTlsRules.rule40,
   PgDeclaredTlsRules.rule41, PgDeclaredTlsRules.rule42, PgDeclaredTlsRules.rule43, PgDeclaredTlsRules.rule44,
   PgDeclaredTlsRules.rule46, PgDeclaredTlsRules.rule47, PgDeclaredTlsRules.rule48, PgDeclaredTlsRules.rule49,
   PgDeclaredTlsRules.rule50, PgDeclaredTlsRules.rule51, PgDeclaredTlsRules.rule52, PgDeclaredTlsRules.rule53,
   PgDeclaredTlsRules.rule54, PgDeclaredTlsRules.rule55, PgDeclaredTlsRules.rule56, PgDeclaredTlsRules.rule58,
   PgDeclaredTlsRules.rule59, PgDeclaredTlsRules.rule60, PgDeclaredTlsRules.rule61, PgDeclaredTlsRules.rule62,
   PgDeclaredTlsRules.rule63, PgDeclaredTlsRules.rule64, PgDeclaredTlsRules.rule65, PgDeclaredTlsRules.rule66,
   PgDeclaredTlsRules.rule67, PgDeclaredTlsRules.rule69, PgDeclaredTlsRules.rule70, PgDeclaredTlsRules.rule71,
   PgDeclaredTlsRules.rule72, PgDeclaredTlsRules.rule73, PgDeclaredTlsRules.rule74, PgDeclaredTlsRules.rule75,
   PgDeclaredTlsRules.rule76, PgDeclaredTlsRules.rule77, PgDeclaredTlsRules.rule78, PgDeclaredTlsRules.rule33,
   PgDeclaredTlsRules.rule45, PgDeclaredTlsRules.rule57, PgDeclaredTlsRules.rule68, PgDeclaredTlsRules.rule79]

/-- THE DECLARED POSTGRESQL TLS ENTRY: the eighty rows of `PgDeclaredTlsRules.rules` in scheduled order, its thirty
member lookups and thirty-two copies, its six `.at` empty declarations (`PgDeclaredTlsRules.empties`), the TLS maker
and answer kinds with the superuser maker kinds looked into by its copies, at the tree's gap kinds and cap, answering
with `pda.obligation`. -/
def pgDeclaredTlsEntry : Entry where
  run :=
    [PgDeclaredTlsRules.rule0, PgDeclaredTlsRules.rule1, PgDeclaredTlsRules.rule2, PgDeclaredTlsRules.rule3,
     PgDeclaredTlsRules.rule4, PgDeclaredTlsRules.rule5, PgDeclaredTlsRules.rule6, PgDeclaredTlsRules.rule7,
     PgDeclaredTlsRules.rule8, PgDeclaredTlsRules.rule9, PgDeclaredTlsRules.rule10, PgDeclaredTlsRules.rule11,
     PgDeclaredTlsRules.rule12, PgDeclaredTlsRules.rule13, PgDeclaredTlsRules.rule14, PgDeclaredTlsRules.rule15,
     PgDeclaredTlsRules.rule16, PgDeclaredTlsRules.rule17, PgDeclaredTlsRules.rule18, PgDeclaredTlsRules.rule19,
     PgDeclaredTlsRules.rule20, PgDeclaredTlsRules.rule21, PgDeclaredTlsRules.rule22, PgDeclaredTlsRules.rule23,
     PgDeclaredTlsRules.rule24, PgDeclaredTlsRules.rule25, PgDeclaredTlsRules.rule26, PgDeclaredTlsRules.rule27,
     PgDeclaredTlsRules.rule28, PgDeclaredTlsRules.rule29, PgDeclaredTlsRules.rule30, PgDeclaredTlsRules.rule31,
     PgDeclaredTlsRules.rule32, PgDeclaredTlsRules.rule34, PgDeclaredTlsRules.rule35, PgDeclaredTlsRules.rule36,
     PgDeclaredTlsRules.rule37, PgDeclaredTlsRules.rule38, PgDeclaredTlsRules.rule39, PgDeclaredTlsRules.rule40,
     PgDeclaredTlsRules.rule41, PgDeclaredTlsRules.rule42, PgDeclaredTlsRules.rule43, PgDeclaredTlsRules.rule44,
     PgDeclaredTlsRules.rule46, PgDeclaredTlsRules.rule47, PgDeclaredTlsRules.rule48, PgDeclaredTlsRules.rule49,
     PgDeclaredTlsRules.rule50, PgDeclaredTlsRules.rule51, PgDeclaredTlsRules.rule52, PgDeclaredTlsRules.rule53,
     PgDeclaredTlsRules.rule54, PgDeclaredTlsRules.rule55, PgDeclaredTlsRules.rule56, PgDeclaredTlsRules.rule58,
     PgDeclaredTlsRules.rule59, PgDeclaredTlsRules.rule60, PgDeclaredTlsRules.rule61, PgDeclaredTlsRules.rule62,
     PgDeclaredTlsRules.rule63, PgDeclaredTlsRules.rule64, PgDeclaredTlsRules.rule65, PgDeclaredTlsRules.rule66,
     PgDeclaredTlsRules.rule67, PgDeclaredTlsRules.rule69, PgDeclaredTlsRules.rule70, PgDeclaredTlsRules.rule71,
     PgDeclaredTlsRules.rule72, PgDeclaredTlsRules.rule73, PgDeclaredTlsRules.rule74, PgDeclaredTlsRules.rule75,
     PgDeclaredTlsRules.rule76, PgDeclaredTlsRules.rule77, PgDeclaredTlsRules.rule78, PgDeclaredTlsRules.rule33,
     PgDeclaredTlsRules.rule45, PgDeclaredTlsRules.rule57, PgDeclaredTlsRules.rule68, PgDeclaredTlsRules.rule79]
  own := pgDeclaredTlsRun
  members := PgDeclaredTlsRules.members
  lookups := PgDeclaredTlsRules.lookups
  decls := PgDeclaredTlsRules.makerKinds ++ PgDeclaredTlsRules.answerKinds ++ PgDeclaredSuperuserRules.makerKinds
  gaps := PgDeclaredSu1.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := pgDeclaredAnswerKind
  decided := pgDeclaredHoldsWords ++ pgDeclaredDisprovenWords
  emptyKinds := PgDeclaredTlsRules.emptyKinds
  empties := PgDeclaredTlsRules.empties

/-- The ids computed from the entry's own rules are `TLS-1`, `TLS-2`, `TLS-3`, `TLS-4` and `TLS-5`, in run order. -/
theorem pgDeclaredTlsEntry_ids :
    idsOf pgDeclaredTlsEntry = ["TLS-1", "TLS-2", "TLS-3", "TLS-4", "TLS-5"] := by
  decide +kernel

/-- THE ENTRY'S COPIES, WHOLE: all thirty-two copies of its lookups (twenty-four Form 1 literal-key and eight Form 2
operand-key), in declared order. -/
theorem pgDeclaredTlsEntry_copies : pgDeclaredTlsEntry.copies =
    [⟨"pd.tls_decl", "tls_snap", "pd.server_release", .literal "server", "doc", "snap_release_state"⟩,
     ⟨"pd.tls_decl", "tls_roles", "pd.b67p_m7_decl", .literal "declaration", "b67p_at", "b67p_roles_read"⟩,
     ⟨"pd.tls_server", "tls_major", "pd.tls_decl", .literal "declaration", "section", "major"⟩,
     ⟨"pd.tls_server", "tls_mform", "pd.tls_decl", .literal "declaration", "section", "major_form"⟩,
     ⟨"pd.tls_server", "tls_floor", "pd.tls_decl", .literal "declaration", "section", "floor"⟩,
     ⟨"pd.tls_server", "tls_sens", "pd.tls_decl", .literal "declaration", "section", "sens_declared"⟩,
     ⟨"pd.tls_server", "tls_certr", "pd.tls_decl", .literal "declaration", "section", "cert_declared"⟩,
     ⟨"pd.tls_server", "tls_snap", "pd.server_release", .literal "server", "doc", "snap_release_state"⟩,
     ⟨"pd.tls_server", "tls_roles", "pd.b67p_m7_decl", .literal "declaration", "b67p_at", "b67p_roles_read"⟩,
     ⟨"pd.tls_channel", "tls_cmajor", "pd.tls_decl", .literal "declaration", "section", "major"⟩,
     ⟨"pd.tls_channel", "tls_cmform", "pd.tls_decl", .literal "declaration", "section", "major_form"⟩,
     ⟨"pd.tls_case_sens", "tls_rtype", "pd.tls_hba_record", .operand "record", "record", "type"⟩,
     ⟨"pd.tls_case_sens", "tls_rmethod", "pd.tls_hba_record", .operand "record", "record", "method"⟩,
     ⟨"pd.tls_case_sens", "tls_kmajor", "pd.tls_decl", .literal "declaration", "section", "major"⟩,
     ⟨"pd.tls_case_sens", "tls_kmform", "pd.tls_decl", .literal "declaration", "section", "major_form"⟩,
     ⟨"pd.tls_case_sens", "tls_ssl", "pd.tls_server", .literal "server", "section", "ssl"⟩,
     ⟨"pd.tls_case_sens", "tls_ssl_eff", "pd.tls_server", .literal "server", "section", "ssl_in_effect"⟩,
     ⟨"pd.tls_case_cert", "tls_rtype", "pd.tls_hba_record", .operand "record", "record", "type"⟩,
     ⟨"pd.tls_case_cert", "tls_rmethod", "pd.tls_hba_record", .operand "record", "record", "method"⟩,
     ⟨"pd.tls_case_cert", "tls_rcert", "pd.tls_hba_record", .operand "record", "record", "clientcert"⟩,
     ⟨"pd.tls_case_cert", "tls_kmajor", "pd.tls_decl", .literal "declaration", "section", "major"⟩,
     ⟨"pd.tls_case_cert", "tls_kmform", "pd.tls_decl", .literal "declaration", "section", "major_form"⟩,
     ⟨"pd.tls_case_cert", "tls_ca", "pd.tls_server", .literal "server", "section", "ca_file"⟩,
     ⟨"pd.tls_case_cert", "tls_ssl", "pd.tls_server", .literal "server", "section", "ssl"⟩,
     ⟨"pd.tls_case_cert", "tls_ca_eff", "pd.tls_server", .literal "server", "section", "ca_in_effect"⟩,
     ⟨"pd.tls_case_cert", "tls_ssl_eff", "pd.tls_server", .literal "server", "section", "ssl_in_effect"⟩,
     ⟨"pd.tlsp_server", "tlsp_sv_minp", "pd.tls_server", .literal "server", "section", "min_protocol"⟩,
     ⟨"pd.tlsp_server", "tlsp_sv_ssl", "pd.tls_server", .literal "server", "section", "ssl"⟩,
     ⟨"pd.tlsp_server", "tlsp_sv_read", "pd.tls_server", .literal "server", "section", "settings_read"⟩,
     ⟨"pd.tlsp_record", "tlsp_r_type", "pd.tls_hba_record", .operand "thing", "record", "type"⟩,
     ⟨"pd.tlsp_record", "tlsp_r_cert", "pd.tls_hba_record", .operand "thing", "record", "clientcert"⟩,
     ⟨"pd.tlsp_user_entry", "tlsp_ue_type", "pd.tls_hba_record", .operand "thing", "record", "type"⟩] := by
  decide +kernel

/-- THE ENTRY'S EMPTY DECLARATIONS EQUAL THE PRINTED RULE TERM'S: `pgDeclaredTlsEntry.empties` is literally
`PgDeclaredTlsRules.empties`, printed from kernel/profiles/pg-declared/tls/KINDS.maker.json. -/
theorem pgDeclaredTlsEntry_empties_eq_rules :
    pgDeclaredTlsEntry.empties = PgDeclaredTlsRules.empties := rfl

/-- THE ENTRY'S EMPTY DECLARATIONS, WHOLE: the six `.at` declarations of `PgDeclaredTlsRules.empties`. -/
theorem pgDeclaredTlsEntry_empties : pgDeclaredTlsEntry.empties =
    [⟨"pd.tls_channel", .at "pd.tls_decl" "channels_declared" "none_declared"⟩,
     ⟨"pd.tls_case_sens", .at "pd.tls_decl" "sens_declared" "none_declared"⟩,
     ⟨"pd.tls_case_cert", .at "pd.tls_decl" "cert_declared" "none_declared"⟩,
     ⟨"pd.tlsp_record", .at "pd.tls_server" "records_read" "complete"⟩,
     ⟨"pd.tlsp_user_entry", .at "pd.tls_server" "records_read" "complete"⟩,
     ⟨"pd.tlsp_channel", .at "pd.tls_decl" "channels_declared" "none_declared"⟩] := rfl

/-- No kind stands twice in the entry's kinds' declarations. -/
theorem pgDeclaredTlsEntry_decls_nodup :
    (pgDeclaredTlsEntry.decls.map (fun (k : KindDecl) => k.kind)).Nodup := by
  decide +kernel

/-- The entry's decided words are `holds` and `fails`. -/
theorem pgDeclaredTlsEntry_decided : pgDeclaredTlsEntry.decided = ["holds", "fails"] := rfl

/-- The rows of the entry's run that bear the rule id of a row of its `own` are the list `own`, row for row. -/
theorem pgDeclaredTlsEntry_own :
    pgDeclaredTlsEntry.run.filter (inOwn pgDeclaredTlsEntry) = pgDeclaredTlsEntry.own :=
  List.filter_eq_self.mpr (fun _ hr => List.elem_eq_true_of_mem (List.mem_map_of_mem hr))

/-- Every name a row of the entry's run keys on is taken for a key on its relation's facts. -/
theorem pgDeclaredTlsEntry_keys :
    ∀ r ∈ pgDeclaredTlsEntry.run, ∀ n ∈ keyNames r, KeyTaken pgDeclaredTlsEntry r.relation n := by
  decide +kernel

/-- Every name a row of the entry's run tests in its table's rows is written on its relation's facts. -/
theorem pgDeclaredTlsEntry_tests :
    ∀ r ∈ pgDeclaredTlsEntry.run, ∀ pr ∈ r.table.rows, ∀ p ∈ pr.«when»,
      NameWritten pgDeclaredTlsEntry r.relation p.field.name := by
  decide +kernel

/-- Every name an expected entry of a row of the entry's run stamps is written on its relation's facts. -/
theorem pgDeclaredTlsEntry_stamps :
    ∀ r ∈ pgDeclaredTlsEntry.run, ∀ x ∈ r.expects, ∀ p ∈ x.stamp,
      NameWritten pgDeclaredTlsEntry r.relation p.1 := by
  decide +kernel

/-- THE LINES OF THE DECLARED POSTGRESQL TLS ENTRY (`EntryLines`): check, own rows, answer names, unasked answers,
stamped answers, closed decided words, `LookupLines` (all 62 lookups: 32 copies and 30 memberships, with `reads` via
`reads_of_parts`), and `EmptyLines` (all 6 `.at` empty declarations covering `PgDeclaredTlsRules.emptyKinds`). -/
theorem pgDeclaredTlsEntry_lines : EntryLines pgDeclaredTlsEntry where
  ok := by decide +kernel
  own := pgDeclaredTlsEntry_own
  answer_names := by
    show ∀ r ∈ pgDeclaredTlsEntry.run,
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
        reads_of_parts (pgDeclaredTlsEntry_keys r hr) (pgDeclaredTlsEntry_tests r hr)
          (pgDeclaredTlsEntry_stamps r hr) }
  empties :=
    { cover := by decide
      subset := by decide
      nodup := by decide
      declared := by decide +kernel }

end Assure.ModelWord
