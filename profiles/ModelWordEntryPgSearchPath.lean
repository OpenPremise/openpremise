import profiles.ModelWordEntry
import profiles.ModelWordEntryReads
import profiles.PgDeclaredSearchPathEmptyMetadata
import profiles.PgDeclaredSearchPathJoinedLoad
import profiles.PgDeclaredSu1Word

/-! The PostgreSQL search-path entry runs the entire search-path and superuser groups. Only the four
search-path obligations belong to this entry. The loader supplies the membership lookups and the
four typed empty declarations that the model reads before composing rows. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet Assure.PgDeclaredSearchPathJoinedLoad

def sdEntry : Entry where
  run := joinedRun
  own := joinedOwn
  members := joinedMembers
  lookups := joinedLookups
  decls := joinedDecls
  gaps := PgDeclaredSu1.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := pgDeclaredAnswerKind
  decided := pgDeclaredHoldsWords ++ pgDeclaredDisprovenWords
  emptyKinds := PgDeclaredSearchPathRules.emptyKinds ++ PgDeclaredSuperuserRules.emptyKinds
  empties := PgDeclaredSearchPathEmptyMetadata.empties
  listedKinds := PgDeclaredSearchPathEmptyMetadata.listedKinds

theorem sdEntry_ids : idsOf sdEntry = ["SD-1", "SD-3", "SD-2", "SD-4"] := by
  decide +kernel

theorem sdEntry_copies : sdEntry.copies = [] := by decide +kernel

theorem sdEntry_decided_words : sdEntry.decided =
    (joinedWords.words.filter (fun w => w.reading == some .holds)).map (·.word) ++
      (joinedWords.words.filter (fun w => w.reading == some .disproven)).map (·.word) := by
  decide

theorem sdEntry_empty_source_matches : PgDeclaredSearchPathEmptyMetadata.sourceKinds =
    PgDeclaredSearchPathRules.source.filter
      (fun source => ["KINDS.maker.json", "KINDS.answers.json"].contains source.1) := by
  decide

theorem sdEntry_empties : sdEntry.empties =
    [⟨"pd.sd_role", .at "pd.function" "roles_read" "no_role"⟩,
     ⟨"pd.schema", .at "pd.function" "schemas_read" "complete"⟩,
     ⟨"pd.schema_acl_item", .at "pd.function" "schemas_read" "complete"⟩,
     ⟨"pd.sd_db_create", .at "pd.sd_database" "holders_read" "complete"⟩] := rfl

/-- Every empty declaration describes a listed input kind of the search-path maker. -/
theorem sdEntry_empty_kinds_listed :
    ∀ d ∈ sdEntry.empties, d.kind ∈ sdEntry.listedKinds := by decide

theorem sdEntry_own : sdEntry.run.filter (inOwn sdEntry) = sdEntry.own := by
  change joinedRun.filter (inOwn sdEntry) =
    joinedRun.filter (fun r => searchPathRowIds.contains r.row.rule_id)
  apply List.filter_congr
  intro r hr
  change (joinedOwn.map (fun x => x.row.rule_id)).contains r.row.rule_id =
    searchPathRowIds.contains r.row.rule_id
  apply Bool.eq_iff_iff.mpr
  simp only [List.contains_iff_mem]
  constructor
  · intro h
    obtain ⟨other, hother, hid⟩ := List.mem_map.mp h
    change other ∈ joinedRun.filter (fun x => searchPathRowIds.contains x.row.rule_id) at hother
    have hin := (List.mem_filter.mp hother).2
    exact hid ▸ (List.contains_iff_mem.mp hin)
  · intro h
    have hown : r ∈ joinedOwn := List.mem_filter.mpr ⟨hr, List.contains_iff_mem.mpr h⟩
    exact List.mem_map.mpr ⟨r, hown, rfl⟩

private theorem sd_keys :
    ∀ r ∈ sdEntry.run, ∀ n ∈ keyNames r, KeyTaken sdEntry r.relation n := by
  decide +kernel

private theorem sd_tests :
    ∀ r ∈ sdEntry.run, ∀ pr ∈ r.table.rows, ∀ p ∈ pr.«when», NameWritten sdEntry r.relation p.field.name := by
  decide +kernel

private theorem sd_stamps :
    ∀ r ∈ sdEntry.run, ∀ x ∈ r.expects, ∀ p ∈ x.stamp, NameWritten sdEntry r.relation p.1 := by
  decide +kernel

/-- Entry checks for the two printed groups and the four empty relations. -/
theorem sdEntry_lines : EntryLines sdEntry where
  ok := by decide +kernel
  own := sdEntry_own
  answer_names := by
    show ∀ r ∈ sdEntry.run,
      "word" ∉ answerLeadNames r.keys r.stamp r.expects ∧ "missing" ∉ answerLeadNames r.keys r.stamp r.expects
    decide +kernel
  answers_unasked := by decide +kernel
  answer_stamped := by decide +kernel
  decided_closed := by decide
  lookups :=
    { carried := by decide +kernel
      members := joinedLookups_members.2
      declared := by decide
      names := by decide +kernel
      unasked := by decide +kernel
      reads := fun r hr => reads_of_parts (sd_keys r hr) (sd_tests r hr) (sd_stamps r hr)
      memberCopyKeys := by decide +kernel }
  empties :=
    { cover := by decide
      subset := by decide
      nodup := by decide
      declared := by decide +kernel }

end Assure.ModelWord
