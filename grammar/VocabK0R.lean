import grammar.Vocab

/-! The Lean side of kernel/vocab/FACT-KINDS.json and kernel/vocab/CAPS.json (K0-R): the fact kinds the old core's
FastAPI and Django readers emit (assure/checkers/identity/adapters/python_fastapi and python_django at
668d7a3e3b6b06436abfd831dba606ce0061f5c2), one constructor per kind in the file's order, each kind's family, and each
reader's caps, each bound to its reader. STATUS.json and REASONS.json are Assure.Vocab.Status and Assure.Vocab.Reason
(grammar/Vocab.lean), not redefined here. -/

namespace Assure.VocabK0R

/-- The two readers whose records the kinds and caps catalogue. -/
inductive Reader where
  | fastapi | django
  deriving DecidableEq, Repr

/-- The fact kinds of FACT-KINDS.json, in its order (by family, then the old core's definition order). -/
inductive FactKind where
  | f1ParserPins | f1Repository | f1Gaps | f1Parse | f4RegistrationCondition | f4PrefixSource | f4Routes
  | f4AppObjects | f4Scopes | f5Guards | f5InbodyGuard | f5CredentialReads | f5Writes | f6DecodeSites | f6Credentials
  | f6PrincipalReads | f6Library | f6ExpirySource | f6ReadSite | f6KeySource | f7Completeness | f7Refusals
  | f7Premises | f8Adapter | f8Extract | f8Extractor | f8Evidence | f8Engine | f8States | f8Expected
  | f8CredentialsPresent | f8Transitions | f8Principals | f8Parser | f8Invariants
  deriving DecidableEq, Repr

/-- Every fact kind, once, in FACT-KINDS.json's order. -/
def FactKind.all : List FactKind :=
  [.f1ParserPins, .f1Repository, .f1Gaps, .f1Parse, .f4RegistrationCondition, .f4PrefixSource, .f4Routes,
   .f4AppObjects, .f4Scopes, .f5Guards, .f5InbodyGuard, .f5CredentialReads, .f5Writes, .f6DecodeSites, .f6Credentials,
   .f6PrincipalReads, .f6Library, .f6ExpirySource, .f6ReadSite, .f6KeySource, .f7Completeness, .f7Refusals,
   .f7Premises, .f8Adapter, .f8Extract, .f8Extractor, .f8Evidence, .f8Engine, .f8States, .f8Expected,
   .f8CredentialsPresent, .f8Transitions, .f8Principals, .f8Parser, .f8Invariants]

/-- The list is closed at 35. -/
theorem factKind_card : FactKind.all.length = 35 := by decide

/-- Every fact kind is in the list. -/
theorem FactKind.mem_all (k : FactKind) : k ∈ FactKind.all := by
  cases k <;> decide

/-- Each kind's family, 1-8 (FACT-KINDS.json `family`). -/
def FactKind.family : FactKind → Nat
  | .f1ParserPins => 1
  | .f1Repository => 1
  | .f1Gaps => 1
  | .f1Parse => 1
  | .f4RegistrationCondition => 4
  | .f4PrefixSource => 4
  | .f4Routes => 4
  | .f4AppObjects => 4
  | .f4Scopes => 4
  | .f5Guards => 5
  | .f5InbodyGuard => 5
  | .f5CredentialReads => 5
  | .f5Writes => 5
  | .f6DecodeSites => 6
  | .f6Credentials => 6
  | .f6PrincipalReads => 6
  | .f6Library => 6
  | .f6ExpirySource => 6
  | .f6ReadSite => 6
  | .f6KeySource => 6
  | .f7Completeness => 7
  | .f7Refusals => 7
  | .f7Premises => 7
  | .f8Adapter => 8
  | .f8Extract => 8
  | .f8Extractor => 8
  | .f8Evidence => 8
  | .f8Engine => 8
  | .f8States => 8
  | .f8Expected => 8
  | .f8CredentialsPresent => 8
  | .f8Transitions => 8
  | .f8Principals => 8
  | .f8Parser => 8
  | .f8Invariants => 8

/-- The caps of CAPS.json, in its order (FastAPI caps in file order, then Django caps in file order). -/
inductive Cap where
  | fastapiWalkDepth | fastapiSourceFileBytes | djangoWalkDepth | djangoSymbolResolveDepth | djangoClassBaseDepth
  | djangoStateCount | djangoSourceFileBytes | djangoIngestFiles | djangoIngestTotalBytes
  deriving DecidableEq, Repr

/-- Every cap, once, in CAPS.json's order. -/
def Cap.all : List Cap :=
  [.fastapiWalkDepth, .fastapiSourceFileBytes, .djangoWalkDepth, .djangoSymbolResolveDepth, .djangoClassBaseDepth,
   .djangoStateCount, .djangoSourceFileBytes, .djangoIngestFiles, .djangoIngestTotalBytes]

/-- The list is closed at 9. -/
theorem cap_card : Cap.all.length = 9 := by decide

/-- Every cap is in the list. -/
theorem Cap.mem_all (c : Cap) : c ∈ Cap.all := by
  cases c <;> decide

/-- The reader each cap binds to (CAPS.json `reader`); a total function, so no cap is shared. -/
def Cap.reader : Cap → Reader
  | .fastapiWalkDepth => .fastapi
  | .fastapiSourceFileBytes => .fastapi
  | .djangoWalkDepth => .django
  | .djangoSymbolResolveDepth => .django
  | .djangoClassBaseDepth => .django
  | .djangoStateCount => .django
  | .djangoSourceFileBytes => .django
  | .djangoIngestFiles => .django
  | .djangoIngestTotalBytes => .django

/-- Each cap's value (CAPS.json `value`). -/
def Cap.value : Cap → Nat
  | .fastapiWalkDepth => 4
  | .fastapiSourceFileBytes => 524288
  | .djangoWalkDepth => 4
  | .djangoSymbolResolveDepth => 8
  | .djangoClassBaseDepth => 6
  | .djangoStateCount => 4096
  | .djangoSourceFileBytes => 524288
  | .djangoIngestFiles => 2000
  | .djangoIngestTotalBytes => 50331648

/-- Every cap is at least 1 (ROW-SCHEMA.json's `cap` constraint). -/
theorem cap_pos : ∀ c ∈ Cap.all, 1 ≤ c.value := by decide

end Assure.VocabK0R
