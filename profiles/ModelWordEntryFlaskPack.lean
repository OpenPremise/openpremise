import profiles.ModelWordEntryFlask

/-! Production entries for the seven Flask obligations alongside the identity entry. Each run
uses its printed group, and its answer kind selects the obligation stamped by that group. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

private def flaskPackEntry (run : List EachRule) (answer : String) (members : List Member)
    (lookups : List Lookup) (decls : List KindDecl) : Entry :=
  { flaskEntry with
    run := run
    own := run.filter (fun r => r.row.emit == answer)
    answer := answer
    members := members
    lookups := lookups
    decls := decls ++ (Vocabulary.SynKind.kinds ++ Vocabulary.PysynKind.kinds ++ Vocabulary.TrunkKind.kinds) }

set_option maxRecDepth 8192
set_option maxHeartbeats 2000000

def flaskRoleGuardEntry : Entry :=
  flaskPackEntry PythonFlaskRoleGuardRules.rules pythonFlaskRoleGuardAnswerKind
    PythonFlaskRoleGuardRules.members PythonFlaskRoleGuardRules.lookups
    (PythonFlaskRoleGuardRules.makerKinds ++ PythonFlaskRoleGuardRules.answerKinds)

theorem flaskRoleGuardEntry_ids : idsOf flaskRoleGuardEntry = ["AUTH-2"] := by decide

theorem flaskRoleGuardEntry_copies : flaskRoleGuardEntry.copies = [] := rfl

private theorem flaskRoleGuardEntry_rows : ∀ r ∈ flaskRoleGuardEntry.run, RowLines flaskRoleGuardEntry ["AUTH-2"] r := by
  decide +kernel

theorem flaskRoleGuardEntry_lines : EntryLines flaskRoleGuardEntry where
  ok := by decide
  own := by rfl
  answer_names := (rowLines_run flaskRoleGuardEntry_rows).2.1
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide
      names := by decide
      unasked := by decide
      reads := (rowLines_run flaskRoleGuardEntry_rows).2.2.2 }

def flaskSecondFactorEntry : Entry :=
  flaskPackEntry PythonFlaskSecondFactorRules.rules pythonFlaskSecondFactorAnswerKind
    PythonFlaskSecondFactorRules.members PythonFlaskSecondFactorRules.lookups
    (PythonFlaskSecondFactorRules.makerKinds ++ PythonFlaskSecondFactorRules.answerKinds)

theorem flaskSecondFactorEntry_ids : idsOf flaskSecondFactorEntry = ["AUTH-3"] := by decide

theorem flaskSecondFactorEntry_copies : flaskSecondFactorEntry.copies = [] := rfl

private theorem flaskSecondFactorEntry_rows : ∀ r ∈ flaskSecondFactorEntry.run, RowLines flaskSecondFactorEntry ["AUTH-3"] r := by
  decide +kernel

theorem flaskSecondFactorEntry_lines : EntryLines flaskSecondFactorEntry where
  ok := by decide
  own := by rfl
  answer_names := (rowLines_run flaskSecondFactorEntry_rows).2.1
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide
      names := by decide
      unasked := by decide
      reads := (rowLines_run flaskSecondFactorEntry_rows).2.2.2 }

def flaskSignOutEntry : Entry :=
  flaskPackEntry PythonFlaskSignOutRules.rules pythonFlaskSignOutAnswerKind
    PythonFlaskSignOutRules.members PythonFlaskSignOutRules.lookups
    (PythonFlaskSignOutRules.makerKinds ++ PythonFlaskSignOutRules.answerKinds)

theorem flaskSignOutEntry_ids : idsOf flaskSignOutEntry = ["AUTH-4"] := by decide

theorem flaskSignOutEntry_copies : flaskSignOutEntry.copies = [] := rfl

private theorem flaskSignOutEntry_rows : ∀ r ∈ flaskSignOutEntry.run, RowLines flaskSignOutEntry ["AUTH-4"] r := by
  decide +kernel

theorem flaskSignOutEntry_lines : EntryLines flaskSignOutEntry where
  ok := by decide
  own := by rfl
  answer_names := (rowLines_run flaskSignOutEntry_rows).2.1
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide
      names := by decide
      unasked := by decide
      reads := (rowLines_run flaskSignOutEntry_rows).2.2.2 }

def flaskElevationEntry : Entry :=
  flaskPackEntry PythonFlaskElevationRules.rules pythonFlaskElevationAnswerKind
    PythonFlaskElevationRules.members PythonFlaskElevationRules.lookups
    (PythonFlaskElevationRules.makerKinds ++ PythonFlaskElevationRules.answerKinds)

theorem flaskElevationEntry_ids : idsOf flaskElevationEntry = ["AUTH-5"] := by decide

theorem flaskElevationEntry_copies : flaskElevationEntry.copies = [] := rfl

private theorem flaskElevationEntry_rows : ∀ r ∈ flaskElevationEntry.run, RowLines flaskElevationEntry ["AUTH-5"] r := by
  decide +kernel

theorem flaskElevationEntry_lines : EntryLines flaskElevationEntry where
  ok := by decide
  own := by rfl
  answer_names := (rowLines_run flaskElevationEntry_rows).2.1
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide
      names := by decide
      unasked := by decide
      reads := (rowLines_run flaskElevationEntry_rows).2.2.2 }

def flaskBearerTokenEntry : Entry :=
  flaskPackEntry PythonFlaskBearerTokenRules.rules pythonFlaskBearerTokenAnswerKind
    PythonFlaskBearerTokenRules.members PythonFlaskBearerTokenRules.lookups
    (PythonFlaskBearerTokenRules.makerKinds ++ PythonFlaskBearerTokenRules.answerKinds)

theorem flaskBearerTokenEntry_ids : idsOf flaskBearerTokenEntry = ["AUTH-6"] := by decide

theorem flaskBearerTokenEntry_copies : flaskBearerTokenEntry.copies = [] := rfl

private theorem flaskBearerTokenEntry_rows : ∀ r ∈ flaskBearerTokenEntry.run, RowLines flaskBearerTokenEntry ["AUTH-6"] r := by
  decide +kernel

theorem flaskBearerTokenEntry_lines : EntryLines flaskBearerTokenEntry where
  ok := by decide
  own := by rfl
  answer_names := (rowLines_run flaskBearerTokenEntry_rows).2.1
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide
      names := by decide
      unasked := by decide
      reads := (rowLines_run flaskBearerTokenEntry_rows).2.2.2 }

def flaskPrincipalReadEntry : Entry :=
  flaskPackEntry PythonFlaskPrincipalReadRules.rules pythonFlaskPrincipalReadAnswerKind
    PythonFlaskPrincipalReadRules.members PythonFlaskPrincipalReadRules.lookups
    (PythonFlaskPrincipalReadRules.makerKinds ++ PythonFlaskPrincipalReadRules.answerKinds)

theorem flaskPrincipalReadEntry_ids : idsOf flaskPrincipalReadEntry = ["IDENT-6"] := by decide

theorem flaskPrincipalReadEntry_copies : flaskPrincipalReadEntry.copies = [] := rfl

private theorem flaskPrincipalReadEntry_rows : ∀ r ∈ flaskPrincipalReadEntry.run, RowLines flaskPrincipalReadEntry ["IDENT-6"] r := by
  decide +kernel

theorem flaskPrincipalReadEntry_lines : EntryLines flaskPrincipalReadEntry where
  ok := by decide
  own := by rfl
  answer_names := (rowLines_run flaskPrincipalReadEntry_rows).2.1
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide
      names := by decide
      unasked := by decide
      reads := (rowLines_run flaskPrincipalReadEntry_rows).2.2.2 }

def flaskSigningKeyEntry : Entry :=
  flaskPackEntry PythonFlaskSigningKeyRules.rules pythonFlaskSigningKeyAnswerKind
    PythonFlaskSigningKeyRules.members PythonFlaskSigningKeyRules.lookups
    (PythonFlaskSigningKeyRules.makerKinds ++ PythonFlaskSigningKeyRules.answerKinds)

theorem flaskSigningKeyEntry_ids : idsOf flaskSigningKeyEntry = ["IDENT-8"] := by decide

theorem flaskSigningKeyEntry_copies : flaskSigningKeyEntry.copies = [] := rfl

private theorem flaskSigningKeyEntry_rows : ∀ r ∈ flaskSigningKeyEntry.run, RowLines flaskSigningKeyEntry ["IDENT-8"] r := by
  decide +kernel

theorem flaskSigningKeyEntry_lines : EntryLines flaskSigningKeyEntry where
  ok := by decide
  own := by rfl
  answer_names := (rowLines_run flaskSigningKeyEntry_rows).2.1
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide
      names := by decide
      unasked := by decide
      reads := (rowLines_run flaskSigningKeyEntry_rows).2.2.2 }

end Assure.ModelWord
