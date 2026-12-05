import profiles.ModelWordEntry
import profiles.VocabularySynKind
import profiles.VocabularyPysynKind
import profiles.VocabularyTrunkKind
import profiles.PgDeclaredSu1Word
import profiles.PythonDjangoChainOptRules
import profiles.PythonDjangoElevationRules
import profiles.PythonDjangoPrincipalReadRules
import profiles.PythonDjangoRoleGuardRules
import profiles.PythonDjangoSignOutRules

/-! The six remaining Django release obligations. Each entry owns the rows emitting its answer
kind and runs the full group with its declared lookups. The chain and optional groups share a
printed rule list. Their different answer kinds select different obligations. -/

namespace Assure.ModelWord

open Assure.Ops Assure.RuleSet

private def djangoPackEntry (run : List EachRule) (answer : String) (members : List Member)
    (lookups : List Lookup) (decls : List KindDecl) : Entry where
  run := run
  own := run.filter (fun r => r.row.emit == answer)
  members := members
  lookups := lookups
  decls := decls ++ (Vocabulary.SynKind.kinds ++ Vocabulary.PysynKind.kinds ++ Vocabulary.TrunkKind.kinds)
  gaps := Vocabulary.SynKind.gapKinds ++ Vocabulary.PysynKind.gapKinds ++ Vocabulary.TrunkKind.gapKinds
  cap := PgDeclaredSu1.lookupCap
  answer := answer
  decided := pythonDjangoHoldsWords ++ pythonDjangoDisprovenWords

def djangoRoleGuardEntry : Entry :=
  djangoPackEntry PythonDjangoRoleGuardRules.rules pythonDjangoRoleAnswerKind
    PythonDjangoRoleGuardRules.members PythonDjangoRoleGuardRules.lookups
    (PythonDjangoRoleGuardRules.makerKinds ++ PythonDjangoRoleGuardRules.answerKinds)

theorem djangoRoleGuardEntry_ids : idsOf djangoRoleGuardEntry = ["IDENT-2"] := by decide

theorem djangoRoleGuardEntry_copies : djangoRoleGuardEntry.copies = [] := rfl

set_option maxRecDepth 8192 in
private theorem djangoRoleGuardEntry_rows : ∀ r ∈ djangoRoleGuardEntry.run, RowLines djangoRoleGuardEntry ["IDENT-2"] r := by
  decide +kernel

theorem djangoRoleGuardEntry_lines : EntryLines djangoRoleGuardEntry where
  ok := by decide
  own := by rfl
  answer_names := (rowLines_run djangoRoleGuardEntry_rows).2.1
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide
      names := by decide
      unasked := by decide
      reads := (rowLines_run djangoRoleGuardEntry_rows).2.2.2 }

def djangoSignOutEntry : Entry :=
  djangoPackEntry PythonDjangoSignOutRules.rules pythonDjangoSignOutAnswerKind
    PythonDjangoSignOutRules.members PythonDjangoSignOutRules.lookups
    (PythonDjangoSignOutRules.makerKinds ++ PythonDjangoSignOutRules.answerKinds)

theorem djangoSignOutEntry_ids : idsOf djangoSignOutEntry = ["IDENT-4"] := by decide

theorem djangoSignOutEntry_copies : djangoSignOutEntry.copies = [] := rfl

set_option maxRecDepth 8192 in
private theorem djangoSignOutEntry_rows : ∀ r ∈ djangoSignOutEntry.run, RowLines djangoSignOutEntry ["IDENT-4"] r := by
  decide +kernel

theorem djangoSignOutEntry_lines : EntryLines djangoSignOutEntry where
  ok := by decide
  own := by rfl
  answer_names := (rowLines_run djangoSignOutEntry_rows).2.1
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide
      names := by decide
      unasked := by decide
      reads := (rowLines_run djangoSignOutEntry_rows).2.2.2 }

def djangoElevationEntry : Entry :=
  djangoPackEntry PythonDjangoElevationRules.rules pythonDjangoIdent5AnswerKind
    PythonDjangoElevationRules.members PythonDjangoElevationRules.lookups
    (PythonDjangoElevationRules.makerKinds ++ PythonDjangoElevationRules.answerKinds)

theorem djangoElevationEntry_ids : idsOf djangoElevationEntry = ["IDENT-5"] := by decide

theorem djangoElevationEntry_copies : djangoElevationEntry.copies = [] := rfl

set_option maxRecDepth 8192 in
private theorem djangoElevationEntry_rows : ∀ r ∈ djangoElevationEntry.run, RowLines djangoElevationEntry ["IDENT-5"] r := by
  decide +kernel

theorem djangoElevationEntry_lines : EntryLines djangoElevationEntry where
  ok := by decide
  own := by rfl
  answer_names := (rowLines_run djangoElevationEntry_rows).2.1
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide
      names := by decide
      unasked := by decide
      reads := (rowLines_run djangoElevationEntry_rows).2.2.2 }

def djangoPrincipalReadEntry : Entry :=
  djangoPackEntry PythonDjangoPrincipalReadRules.rules pythonDjangoPrincipalReadAnswerKind
    PythonDjangoPrincipalReadRules.members PythonDjangoPrincipalReadRules.lookups
    (PythonDjangoPrincipalReadRules.makerKinds ++ PythonDjangoPrincipalReadRules.answerKinds)

theorem djangoPrincipalReadEntry_ids : idsOf djangoPrincipalReadEntry = ["IDENT-6"] := by decide

theorem djangoPrincipalReadEntry_copies : djangoPrincipalReadEntry.copies = [] := rfl

set_option maxRecDepth 8192 in
private theorem djangoPrincipalReadEntry_rows : ∀ r ∈ djangoPrincipalReadEntry.run, RowLines djangoPrincipalReadEntry ["IDENT-6"] r := by
  decide +kernel

theorem djangoPrincipalReadEntry_lines : EntryLines djangoPrincipalReadEntry where
  ok := by decide
  own := by rfl
  answer_names := (rowLines_run djangoPrincipalReadEntry_rows).2.1
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide
      names := by decide
      unasked := by decide
      reads := (rowLines_run djangoPrincipalReadEntry_rows).2.2.2 }

/-- The two independent chains interleave by priority and source order in the scheduler. -/
def djangoChainOptRun : List EachRule :=
  ([0, 1, 5, 6, 2, 3, 7, 8, 4, 9] : List Nat).filterMap (fun i => PythonDjangoChainOptRules.rules[i]?)

def djangoChainEntry : Entry :=
  djangoPackEntry djangoChainOptRun pythonDjangoChainAnswerKind
    PythonDjangoChainOptRules.members PythonDjangoChainOptRules.lookups
    (PythonDjangoChainOptRules.makerKinds ++ PythonDjangoChainOptRules.answerKinds)

theorem djangoChainEntry_ids : idsOf djangoChainEntry = ["IDENT-10"] := by decide

theorem djangoChainEntry_copies : djangoChainEntry.copies = [] := rfl

set_option maxRecDepth 8192 in
private theorem djangoChainEntry_rows : ∀ r ∈ djangoChainEntry.run, RowLines djangoChainEntry ["IDENT-10"] r := by
  decide +kernel

theorem djangoChainEntry_lines : EntryLines djangoChainEntry where
  ok := by decide
  own := by rfl
  answer_names := (rowLines_run djangoChainEntry_rows).2.1
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide
      names := by decide
      unasked := by decide
      reads := (rowLines_run djangoChainEntry_rows).2.2.2 }

def djangoOptionalEntry : Entry :=
  djangoPackEntry djangoChainOptRun pythonDjangoOptAnswerKind
    PythonDjangoChainOptRules.members PythonDjangoChainOptRules.lookups
    (PythonDjangoChainOptRules.makerKinds ++ PythonDjangoChainOptRules.answerKinds)

theorem djangoOptionalEntry_ids : idsOf djangoOptionalEntry = ["IDENT-11"] := by decide

theorem djangoOptionalEntry_copies : djangoOptionalEntry.copies = [] := rfl

set_option maxRecDepth 8192 in
private theorem djangoOptionalEntry_rows : ∀ r ∈ djangoOptionalEntry.run, RowLines djangoOptionalEntry ["IDENT-11"] r := by
  decide +kernel

theorem djangoOptionalEntry_lines : EntryLines djangoOptionalEntry where
  ok := by decide
  own := by rfl
  answer_names := (rowLines_run djangoOptionalEntry_rows).2.1
  answers_unasked := by decide
  answer_stamped := by decide
  decided_closed := by decide
  lookups :=
    { carried := by decide
      members := by decide
      declared := by decide
      names := by decide
      unasked := by decide
      reads := (rowLines_run djangoOptionalEntry_rows).2.2.2 }

end Assure.ModelWord
