import profiles.ModelWordEntry
import profiles.ModelWordEntryReads
import profiles.PgObservedBaselineRules
import profiles.PgDeclaredSu1Word

/-! One entry of the model word's table, in a file of its own: the entry `pgObservedBaselineEntry` for observed
PostgreSQL's baseline group kernel/profiles/pg-observed/baseline (the printed term
profiles/PgObservedBaselineRules.lean, one hundred and seventy-three rows), its showing line of the forty ids its own
rules stamp at the answer kind `poa.obligation` (`pgObservedBaselineEntry_ids`), its line that states its copies
whole (`pgObservedBaselineEntry_copies`), and its lines (`pgObservedBaselineEntry_lines`, the `EntryLines` of
profiles/ModelWordEntry.lean). Its line that its run is the scheduler model's schedule stands in
profiles/ModelWordEntryPgObservedBaselineScheduled.lean. Of the forty ids, the profile's claims table
(kernel/profiles/pg-observed/CLAIMS-TABLE.json) has a built line, one that names its answer kind, for each but
`SD-4-OB`, whose line names none. The answer kind of each of the thirty-nine built ids is held by its row
`profile-entry/pg-observed/answer-kind/<ID>` of the vocabulary-agreement gate (ci/spec/vocab/ROWS.json); `SD-4-OB`
has no row, and the change that builds its line adds the row.

PRIV-1 is one requirement answered under two check words. This entry answers it for pg-observed, from the observed
rule set; the privileges entry answers it for pg-declared, from the declared one. Neither shows anything about the
other's runs.

THE RUN IS THE GROUP'S OWN ROWS ALONE: no row of the term reads a kind that another group's rows emit, and every kind
its rows read is declared by the group's two kinds files. The scheduler's model runs the term's rows in the rule
file's own order (profiles/PgObservedBaselineLoad.lean, `scheduled`), so the run and the entry's own rows are the one
list `rules`.

THE LOOKUPS are the term's `lookups`, every lookup its two kinds files declare: five copies and no membership and no
count. Each copy is in one of the two forms the model carries (profiles/RuleSetCopy.lean, `WordCopy`): four asked by
`po.release_num` (`pre_2026_2006`, `pre_2026_2003`, `pre_2023_5869`, `pre_2023_5868`, each the `word` of the
`po.cve_precondition` fact whose `cve` is the id the name spells), and one asked by `po.repl_doc` (`privilege`, the
`word` of the `po.collection_privilege` fact whose `doc` is `snapshot`). THIS ENTRY CARRIES COPIES, the first of the
table to: its copies are the five, in declared order (`pgObservedBaselineEntry_copies`), and the line `LookupLines`
(every lookup the term declares is one the entry carries, each copy declared, one lookup a name, none on a kind a row
emits, every name a row tests written) is decided over this one entry. The rows that test a copy's name are the part
rows `cve_2026_2006`, `cve_2026_2003`, `cve_2023_5869` and `cve_2023_5868` (each its own copy's), and `rep2`, `lr2`,
`lr2_apply` and `lr4` (`privilege`).

NO ROW OF THE TERM IS WRITTEN HERE: every line over the rows is said of the term's own list and decided by the
kernel (`decide +kernel`), as plain `decide` over this many rows stops at the elaborator's recursion bound. So a term
printed again from moved files costs a compile of this file and no rewrite of it; the ids' showing line and the
copies' line alone name what they show.

THE KINDS' DECLARATIONS are the group's makers' kinds, then its answer kinds. THE GAP KINDS AND THE CAP are the hand
lines `PgDeclaredSu1.gapKinds` and `PgDeclaredSu1.lookupCap` (profiles/PgDeclaredSu1Word.lean) the standing entries
use.

THE ANSWER KIND AND THE DECIDED WORDS are its profile's, by name (profiles/ModelWordProfiles.lean): `answer` is
`pgObservedAnswerKind` (`poa.obligation`), and `decided` is `pgObservedHoldsWords ++ pgObservedDisprovenWords`, the
holds word `holds` with the two disproven words `fails` and `deviates` of kernel/profiles/pg-observed/WORDS.json, in
that file's order (`pgObservedBaselineEntry_decided`).

WHAT AN ENTRY SAYS: only that the word program's word for these ids, from a run's facts file, is the model's word on
those facts at this entry's run, lookups, copies, kinds, gap kinds and cap.

NOT ESTABLISHED HERE: that an evaluator's run is the model's (or that an evaluator runs the rows in this order);
that the term is what the evaluator's load decodes from the group's four files; that the cap and the gap kinds are
the ones the evaluator runs with; and anything of what a word MEANS.

THE TABLE lists this entry under `pg-observed` (`pgObservedWord`, profiles/ModelWordProfiles.lean), last in `entries`
of profiles/ModelWordTable.lean. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

/-- The entry of observed PostgreSQL's baseline group: the printed term's rows as run and as own rows, its lookups
(five copies), the group's kinds, the hand gap kinds and cap, at the answer kind `poa.obligation` and its profile's
decided words. -/
def pgObservedBaselineEntry : Entry where
  run := PgObservedBaselineRules.rules
  own := PgObservedBaselineRules.rules
  members := PgObservedBaselineRules.members
  lookups := PgObservedBaselineRules.lookups
  decls := PgObservedBaselineRules.makerKinds ++ PgObservedBaselineRules.answerKinds
  gaps := PgDeclaredSu1.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := pgObservedAnswerKind
  decided := pgObservedHoldsWords ++ pgObservedDisprovenWords

/-- The ids computed from the entry's own rules are these forty, in the run's order. -/
theorem pgObservedBaselineEntry_ids : idsOf pgObservedBaselineEntry =
    ["SD-4-OB", "CVE-2018-1058", "CVE-2024-7348", "CVE-2023-2454", "CVE-2023-39418", "CVE-2023-5870",
      "CVE-2024-0985", "CVE-2024-10976", "CVE-2025-8713", "CVE-2026-14666", "CVE-2026-14672", "CVE-2026-14673",
      "CVE-2026-14681", "CVE-2026-6471", "CVE-2026-14676", "CVE-2021-23214", "CVE-2026-2006", "CVE-2026-2003",
      "CVE-2025-4207", "CVE-2023-5869", "CVE-2023-5868", "CVE-2026-2007", "CVE-2026-2004", "CVE-2025-12817",
      "CVE-2023-39417", "CVE-2024-10979", "CVE-2026-14670", "CVE-2024-4317", "CVE-2026-6469", "CVE-2026-14677",
      "CVE-2026-6470", "CVE-2025-8715", "SU-4-OB", "REP-2-OB", "LR-2-OB", "LR-2-APPLY-OB", "LR-3-OB", "LR-4-OB",
      "TLS-1-OB", "PRIV-1"] := by
  decide +kernel

/-- THE ENTRY'S COPIES, WHOLE: the five copies of its lookups in the literal-key form the model carries, in declared
order; if this were false, the table's word for its ids would be taken over a run with other copies filled than the
five the term declares. -/
theorem pgObservedBaselineEntry_copies : pgObservedBaselineEntry.copies =
    [⟨"po.release_num", "pre_2026_2006", "po.cve_precondition", .literal "CVE-2026-2006", "cve", "word"⟩,
      ⟨"po.release_num", "pre_2026_2003", "po.cve_precondition", .literal "CVE-2026-2003", "cve", "word"⟩,
      ⟨"po.release_num", "pre_2023_5869", "po.cve_precondition", .literal "CVE-2023-5869", "cve", "word"⟩,
      ⟨"po.release_num", "pre_2023_5868", "po.cve_precondition", .literal "CVE-2023-5868", "cve", "word"⟩,
      ⟨"po.repl_doc", "privilege", "po.collection_privilege", .literal "snapshot", "doc", "word"⟩] := by
  decide

/-- The entry's lookups are its copies alone: it holds no member lookup. -/
theorem pgObservedBaselineEntry_members : pgObservedBaselineEntry.members = [] := by decide

/-- No kind stands twice in the entry's kinds' declarations. -/
theorem pgObservedBaselineEntry_decls_nodup :
    (pgObservedBaselineEntry.decls.map (fun (k : KindDecl) => k.kind)).Nodup := by
  decide +kernel

/-- The entry's decided words are `holds`, `fails` and `deviates`. -/
theorem pgObservedBaselineEntry_decided : pgObservedBaselineEntry.decided = ["holds", "fails", "deviates"] := rfl

/-- The rows of the entry's run that bear the rule id of a row of its `own` are the list `own`, row for row: the two
are one list, so every row of the run bears its own rule id. -/
theorem pgObservedBaselineEntry_own :
    pgObservedBaselineEntry.run.filter (inOwn pgObservedBaselineEntry) = pgObservedBaselineEntry.own :=
  List.filter_eq_self.mpr (fun _ hr => List.elem_eq_true_of_mem (List.mem_map_of_mem hr))

/-- Every name a row of the entry's run keys on is taken for a key on its relation's facts. -/
theorem pgObservedBaselineEntry_keys :
    ∀ r ∈ pgObservedBaselineEntry.run, ∀ n ∈ keyNames r, KeyTaken pgObservedBaselineEntry r.relation n := by
  decide +kernel

/-- Every name a row of the entry's run tests in its table's rows is written on its relation's facts: by a
declaration of its relation's kind, a fixed name, or a copy that kind asks. -/
theorem pgObservedBaselineEntry_tests :
    ∀ r ∈ pgObservedBaselineEntry.run, ∀ pr ∈ r.table.rows, ∀ p ∈ pr.«when»,
      NameWritten pgObservedBaselineEntry r.relation p.field.name := by
  decide +kernel

/-- Every name an expected entry of a row of the entry's run stamps is written on its relation's facts. -/
theorem pgObservedBaselineEntry_stamps :
    ∀ r ∈ pgObservedBaselineEntry.run, ∀ x ∈ r.expects, ∀ p ∈ x.stamp,
      NameWritten pgObservedBaselineEntry r.relation p.1 := by
  decide +kernel

/-- The entry passes the check, its own rows are its run's rows that bear their rule ids, no row names a copied key
or stamp field `word` or `missing`, and no member lookup is on an answer; every id a row of its own stamps is
stamped by a row of its own that emits its answer kind; its decided words hold no repeat and not `neither`; and its
lookups, five copies, hold the six lines of `LookupLines`, the line `reads` from its three parts (`reads_of_parts`,
profiles/ModelWordEntryReads.lean). Each decided line is decided by the kernel over the term's whole list. -/
theorem pgObservedBaselineEntry_lines : EntryLines pgObservedBaselineEntry where
  ok := by decide +kernel
  own := pgObservedBaselineEntry_own
  answer_names := by
    show ∀ r ∈ pgObservedBaselineEntry.run,
      "word" ∉ answerLeadNames r.keys r.stamp r.expects ∧ "missing" ∉ answerLeadNames r.keys r.stamp r.expects
    decide +kernel
  answers_unasked := by decide +kernel
  answer_stamped := by decide +kernel
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide +kernel
      names := by decide
      unasked := by decide +kernel
      reads := fun r hr =>
        reads_of_parts (pgObservedBaselineEntry_keys r hr) (pgObservedBaselineEntry_tests r hr)
          (pgObservedBaselineEntry_stamps r hr) }

end Assure.ModelWord
