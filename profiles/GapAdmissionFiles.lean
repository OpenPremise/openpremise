import profiles.GapAdmission
import profiles.HttpObservedCacheStsRules
import profiles.HttpObservedFramingCookieRules
import profiles.HttpObservedNosniffRules
import profiles.HttpObservedStsSyntaxRules
import profiles.JavascriptExpressGuardRules
import profiles.JavascriptNextjsGuardRules
import profiles.MysqlDeclaredConnRules
import profiles.PgDeclaredHostAccessRules
import profiles.PgDeclaredLogicalReplicationRules
import profiles.PgDeclaredPhysicalReplicationRules
import profiles.PgDeclaredPrivilegesRules
import profiles.PgDeclaredRowSecurityRules
import profiles.PgDeclaredSearchPathRules
import profiles.PgDeclaredSuperuser24Rules
import profiles.PgDeclaredSuperuserRules
import profiles.PgDeclaredTlsRules
import profiles.PgObservedBaselineRules
import profiles.PythonDjangoChainOptRules
import profiles.PythonDjangoElevationRules
import profiles.PythonDjangoIdentityRules
import profiles.PythonDjangoPrincipalReadRules
import profiles.PythonDjangoRoleGuardRules
import profiles.PythonDjangoSecondFactorRules
import profiles.PythonDjangoSignOutRules
import profiles.PythonDjangoTokenRulesRules
import profiles.PythonDjangoWithheldRules
import profiles.PythonFastapiIdentityRules
import profiles.PythonFlaskBearerTokenRules
import profiles.PythonFlaskElevationRules
import profiles.PythonFlaskIdentityRules
import profiles.PythonFlaskPrincipalReadRules
import profiles.PythonFlaskRoleGuardRules
import profiles.PythonFlaskSecondFactorRules
import profiles.PythonFlaskSignOutRules
import profiles.PythonFlaskSigningKeyRules
import profiles.PythonStdlibHttpIdentityRules
import profiles.PythonStdlibHttpSelectedEntryRules
import profiles.VocabularyPysynKind
import profiles.VocabularySynKind
import profiles.VocabularyTrunkKind

/-! Ordered admission files from the profile loader. Regenerate with
`python3 tools/gap_admission_files.py --write`. -/

namespace Assure.GapAdmission.Declarations

open Assure.Ops Assure.RuleSet

def PgDeclared : Files :=
  [⟨Assure.Vocabulary.SynKind.kinds, Assure.Vocabulary.SynKind.operandKeys, Assure.Vocabulary.SynKind.gapConstructs⟩,
   ⟨Assure.Vocabulary.TrunkKind.kinds, Assure.Vocabulary.TrunkKind.operandKeys, Assure.Vocabulary.TrunkKind.gapConstructs⟩,
   ⟨Assure.PgDeclaredHostAccessRules.makerKinds ++ Assure.PgDeclaredLogicalReplicationRules.makerKinds ++ Assure.PgDeclaredPhysicalReplicationRules.makerKinds ++ Assure.PgDeclaredPrivilegesRules.makerKinds ++ Assure.PgDeclaredRowSecurityRules.makerKinds ++ Assure.PgDeclaredSearchPathRules.makerKinds ++ (Assure.PgDeclaredSuperuserRules.makerKinds.take 7) ++ (Assure.PgDeclaredSuperuserRules.makerKinds.drop 8) ++ Assure.PgDeclaredSuperuser24Rules.makerKinds ++ Assure.PgDeclaredTlsRules.makerKinds, [], Assure.PgDeclaredSearchPathRules.gapConstructs⟩,
   ⟨Assure.PgDeclaredHostAccessRules.answerKinds ++ Assure.PgDeclaredLogicalReplicationRules.answerKinds ++ Assure.PgDeclaredRowSecurityRules.answerKinds ++ (Assure.PgDeclaredSearchPathRules.answerKinds.take 18) ++ (Assure.PgDeclaredSearchPathRules.answerKinds.drop 19) ++ (Assure.PgDeclaredSuperuserRules.answerKinds.take 1) ++ ((Assure.PgDeclaredSuperuserRules.answerKinds.drop 2).take 3) ++ (Assure.PgDeclaredSuperuser24Rules.answerKinds.drop 3) ++ (Assure.PgDeclaredTlsRules.answerKinds.take 22), [], []⟩]

def MysqlDeclared : Files :=
  [⟨Assure.Vocabulary.SynKind.kinds, Assure.Vocabulary.SynKind.operandKeys, Assure.Vocabulary.SynKind.gapConstructs⟩,
   ⟨Assure.Vocabulary.TrunkKind.kinds, Assure.Vocabulary.TrunkKind.operandKeys, Assure.Vocabulary.TrunkKind.gapConstructs⟩,
   ⟨Assure.MysqlDeclaredConnRules.makerKinds, [], []⟩,
   ⟨Assure.MysqlDeclaredConnRules.answerKinds, [], []⟩]

def HttpObserved : Files :=
  [⟨Assure.Vocabulary.SynKind.kinds, Assure.Vocabulary.SynKind.operandKeys, Assure.Vocabulary.SynKind.gapConstructs⟩,
   ⟨Assure.Vocabulary.TrunkKind.kinds, Assure.Vocabulary.TrunkKind.operandKeys, Assure.Vocabulary.TrunkKind.gapConstructs⟩,
   ⟨Assure.HttpObservedCacheStsRules.makerKinds ++ (Assure.HttpObservedFramingCookieRules.makerKinds.drop 1) ++ (Assure.HttpObservedNosniffRules.makerKinds.drop 5) ++ (Assure.HttpObservedStsSyntaxRules.makerKinds.drop 1), [], []⟩,
   ⟨Assure.HttpObservedCacheStsRules.answerKinds ++ ((Assure.HttpObservedFramingCookieRules.answerKinds.drop 2).take 8) ++ ((Assure.HttpObservedNosniffRules.answerKinds.drop 2).take 2) ++ ((Assure.HttpObservedStsSyntaxRules.answerKinds.drop 2).take 4), [], []⟩]

def PythonFastapi : Files :=
  [⟨Assure.Vocabulary.SynKind.kinds, Assure.Vocabulary.SynKind.operandKeys, Assure.Vocabulary.SynKind.gapConstructs⟩,
   ⟨Assure.Vocabulary.PysynKind.kinds, Assure.Vocabulary.PysynKind.operandKeys, Assure.Vocabulary.PysynKind.gapConstructs⟩,
   ⟨Assure.Vocabulary.TrunkKind.kinds, Assure.Vocabulary.TrunkKind.operandKeys, Assure.Vocabulary.TrunkKind.gapConstructs⟩,
   ⟨Assure.PythonFastapiIdentityRules.makerKinds, Assure.PythonFastapiIdentityRules.operandKeys, Assure.PythonFastapiIdentityRules.gapConstructs⟩,
   ⟨Assure.PythonFastapiIdentityRules.answerKinds, [], []⟩]

def PythonDjango : Files :=
  [⟨Assure.Vocabulary.SynKind.kinds, Assure.Vocabulary.SynKind.operandKeys, Assure.Vocabulary.SynKind.gapConstructs⟩,
   ⟨Assure.Vocabulary.PysynKind.kinds, Assure.Vocabulary.PysynKind.operandKeys, Assure.Vocabulary.PysynKind.gapConstructs⟩,
   ⟨Assure.Vocabulary.TrunkKind.kinds, Assure.Vocabulary.TrunkKind.operandKeys, Assure.Vocabulary.TrunkKind.gapConstructs⟩,
   ⟨Assure.PythonDjangoChainOptRules.makerKinds ++ Assure.PythonDjangoElevationRules.makerKinds ++ Assure.PythonDjangoIdentityRules.makerKinds ++ Assure.PythonDjangoPrincipalReadRules.makerKinds ++ Assure.PythonDjangoRoleGuardRules.makerKinds ++ Assure.PythonDjangoSecondFactorRules.makerKinds ++ Assure.PythonDjangoSignOutRules.makerKinds ++ Assure.PythonDjangoTokenRulesRules.makerKinds ++ Assure.PythonDjangoWithheldRules.makerKinds, Assure.PythonDjangoChainOptRules.operandKeys ++ Assure.PythonDjangoElevationRules.operandKeys ++ Assure.PythonDjangoIdentityRules.operandKeys ++ Assure.PythonDjangoPrincipalReadRules.operandKeys ++ Assure.PythonDjangoRoleGuardRules.operandKeys ++ Assure.PythonDjangoSecondFactorRules.operandKeys ++ Assure.PythonDjangoSignOutRules.operandKeys ++ Assure.PythonDjangoTokenRulesRules.operandKeys ++ Assure.PythonDjangoWithheldRules.operandKeys, Assure.PythonDjangoIdentityRules.gapConstructs⟩,
   ⟨Assure.PythonDjangoChainOptRules.answerKinds ++ Assure.PythonDjangoElevationRules.answerKinds ++ Assure.PythonDjangoIdentityRules.answerKinds ++ Assure.PythonDjangoPrincipalReadRules.answerKinds ++ Assure.PythonDjangoRoleGuardRules.answerKinds ++ Assure.PythonDjangoSecondFactorRules.answerKinds ++ Assure.PythonDjangoSignOutRules.answerKinds ++ Assure.PythonDjangoTokenRulesRules.answerKinds, [], []⟩]

def PythonFlask : Files :=
  [⟨Assure.Vocabulary.SynKind.kinds, Assure.Vocabulary.SynKind.operandKeys, Assure.Vocabulary.SynKind.gapConstructs⟩,
   ⟨Assure.Vocabulary.PysynKind.kinds, Assure.Vocabulary.PysynKind.operandKeys, Assure.Vocabulary.PysynKind.gapConstructs⟩,
   ⟨Assure.Vocabulary.TrunkKind.kinds, Assure.Vocabulary.TrunkKind.operandKeys, Assure.Vocabulary.TrunkKind.gapConstructs⟩,
   ⟨Assure.PythonFlaskBearerTokenRules.makerKinds ++ Assure.PythonFlaskElevationRules.makerKinds ++ Assure.PythonFlaskIdentityRules.makerKinds ++ Assure.PythonFlaskPrincipalReadRules.makerKinds ++ Assure.PythonFlaskRoleGuardRules.makerKinds ++ Assure.PythonFlaskSecondFactorRules.makerKinds ++ Assure.PythonFlaskSignOutRules.makerKinds ++ Assure.PythonFlaskSigningKeyRules.makerKinds, Assure.PythonFlaskBearerTokenRules.operandKeys ++ Assure.PythonFlaskElevationRules.operandKeys ++ Assure.PythonFlaskIdentityRules.operandKeys ++ Assure.PythonFlaskPrincipalReadRules.operandKeys ++ Assure.PythonFlaskRoleGuardRules.operandKeys ++ Assure.PythonFlaskSecondFactorRules.operandKeys ++ Assure.PythonFlaskSignOutRules.operandKeys ++ Assure.PythonFlaskSigningKeyRules.operandKeys, Assure.PythonFlaskIdentityRules.gapConstructs⟩,
   ⟨Assure.PythonFlaskBearerTokenRules.answerKinds ++ Assure.PythonFlaskElevationRules.answerKinds ++ Assure.PythonFlaskIdentityRules.answerKinds ++ Assure.PythonFlaskPrincipalReadRules.answerKinds ++ (Assure.PythonFlaskRoleGuardRules.answerKinds.take 3) ++ Assure.PythonFlaskSecondFactorRules.answerKinds ++ Assure.PythonFlaskSignOutRules.answerKinds ++ Assure.PythonFlaskSigningKeyRules.answerKinds, [], []⟩]

def PythonStdlibHttp : Files :=
  [⟨Assure.Vocabulary.SynKind.kinds, Assure.Vocabulary.SynKind.operandKeys, Assure.Vocabulary.SynKind.gapConstructs⟩,
   ⟨Assure.Vocabulary.PysynKind.kinds, Assure.Vocabulary.PysynKind.operandKeys, Assure.Vocabulary.PysynKind.gapConstructs⟩,
   ⟨Assure.Vocabulary.TrunkKind.kinds, Assure.Vocabulary.TrunkKind.operandKeys, Assure.Vocabulary.TrunkKind.gapConstructs⟩,
   ⟨Assure.PythonStdlibHttpIdentityRules.makerKinds ++ Assure.PythonStdlibHttpSelectedEntryRules.makerKinds, [], Assure.PythonStdlibHttpIdentityRules.gapConstructs⟩,
   ⟨Assure.PythonStdlibHttpIdentityRules.answerKinds ++ Assure.PythonStdlibHttpSelectedEntryRules.answerKinds, [], []⟩]

def PgObserved : Files :=
  [⟨Assure.Vocabulary.SynKind.kinds, Assure.Vocabulary.SynKind.operandKeys, Assure.Vocabulary.SynKind.gapConstructs⟩,
   ⟨Assure.Vocabulary.TrunkKind.kinds, Assure.Vocabulary.TrunkKind.operandKeys, Assure.Vocabulary.TrunkKind.gapConstructs⟩,
   ⟨Assure.PgObservedBaselineRules.makerKinds, [], []⟩,
   ⟨Assure.PgObservedBaselineRules.answerKinds, [], []⟩]

def JavascriptExpress : Files :=
  [⟨Assure.Vocabulary.SynKind.kinds, Assure.Vocabulary.SynKind.operandKeys, Assure.Vocabulary.SynKind.gapConstructs⟩,
   ⟨Assure.Vocabulary.TrunkKind.kinds, Assure.Vocabulary.TrunkKind.operandKeys, Assure.Vocabulary.TrunkKind.gapConstructs⟩,
   ⟨Assure.JavascriptExpressGuardRules.makerKinds, [], []⟩,
   ⟨Assure.JavascriptExpressGuardRules.answerKinds, [], []⟩]

def JavascriptNextjs : Files :=
  [⟨Assure.Vocabulary.SynKind.kinds, Assure.Vocabulary.SynKind.operandKeys, Assure.Vocabulary.SynKind.gapConstructs⟩,
   ⟨Assure.Vocabulary.TrunkKind.kinds, Assure.Vocabulary.TrunkKind.operandKeys, Assure.Vocabulary.TrunkKind.gapConstructs⟩,
   ⟨Assure.JavascriptNextjsGuardRules.makerKinds, Assure.JavascriptNextjsGuardRules.operandKeys, []⟩,
   ⟨Assure.JavascriptNextjsGuardRules.answerKinds, [], []⟩]

def forProfile : String → Files
  | "pg-declared" => PgDeclared
  | "mysql-declared" => MysqlDeclared
  | "http-observed" => HttpObserved
  | "python/fastapi" => PythonFastapi
  | "python/django" => PythonDjango
  | "python/flask" => PythonFlask
  | "python/stdlib-http" => PythonStdlibHttp
  | "pg-observed" => PgObserved
  | "javascript/express" => JavascriptExpress
  | "javascript/nextjs" => JavascriptNextjs
  | _ => []

end Assure.GapAdmission.Declarations
