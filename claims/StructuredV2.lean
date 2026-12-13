import claims.Harvest.LhTlsClientVerifyDecisionRules
import claims.Harvest.LhTerraformKmsStateDecisionRules
import claims.Harvest.LhSqlalchemyBindsDecisionRules
import claims.Harvest.LhS3TlsOnlyDecisionRules
import claims.Harvest.LhS3PublicBlockDecisionRules
import claims.Harvest.LhPostgresTenantRlsDecisionRules
import claims.Harvest.LhK8sRbacReaderDecisionRules
import claims.Harvest.LhK8sPodSecctxDecisionRules
import claims.Harvest.LhDockerIsolationDecisionRules
import claims.Harvest.LhAwsIamReadDecisionRules
import claims.Harvest.LhArgon2idParamsDecisionRules
import claims.Harvest.LhActionsPrPinsDecisionRules
import claims.Harvest.LhActionsPrPinsV2DecisionRules
import claims.Harvest.LhArgon2idParamsV2DecisionRules
import claims.Harvest.LhAwsIamReadV2DecisionRules
import claims.Harvest.LhDockerIsolationV2DecisionRules
import claims.Harvest.LhK8sPodSecctxV2DecisionRules
import claims.Harvest.LhK8sRbacReaderV2DecisionRules
import claims.Harvest.LhPostgresTenantRlsV2DecisionRules
import claims.Harvest.LhS3PublicBlockV2DecisionRules
import claims.Harvest.LhS3TlsOnlyV2DecisionRules
import claims.Harvest.LhSqlalchemyBindsV2DecisionRules
import claims.Harvest.LhTerraformKmsStateV2DecisionRules
import claims.Harvest.LhTlsClientVerifyV2DecisionRules

/- The source parser supplies a typed vector or no observation.
   Extraction and runtime interpretation remain unproved. -/
namespace StructuredV2


namespace ActionsPrPins
structure Checks where
  prWithoutTarget : Bool
  contentsReadOnly : Bool
  allActionsPinned : Bool
  checkoutNoPersist : Bool

def passes (x : Checks) : Bool := x.prWithoutTarget && x.contentsReadOnly && x.allActionsPinned && x.checkoutNoPersist

theorem passes_iff (x : Checks) : passes x = true ↔ x.prWithoutTarget = true ∧ x.contentsReadOnly = true ∧ x.allActionsPinned = true ∧ x.checkoutNoPersist = true := by
  simp [passes, and_assoc]

theorem singleton (x : Checks) :
    Assure.Harvest.ActionsPrPinsV2.answers (if passes x then "satisfies" else "violates") =
      [if passes x then "holds" else "fails"] := by
  cases h : passes x <;> rfl

theorem refusal : Assure.Harvest.ActionsPrPinsV2.answers "unknown" = ["not_observed"] := by
  rfl

def evaluate (input : List String) : String :=
  let decision := match input with
    | ["new", v0, v1, v2, v3] =>
      if passes ⟨v0 == "1", v1 == "1", v2 == "1", v3 == "1"⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.ActionsPrPinsV2.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

def legacy (input : List String) : String :=
  let decision := match input with
    | ["old", z0, z1, z2, z3] => if LhActionsPrPinsModel.accepts ⟨z0, z1, z2, z3⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.ActionsPrPins.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

end ActionsPrPins


namespace Argon2idParams
structure Checks where
  argon2id : Bool
  timeCost : Bool
  memoryKiB : Bool
  parallelism : Bool
  digestBytes : Bool
  saltBytes : Bool

def passes (x : Checks) : Bool := x.argon2id && x.timeCost && x.memoryKiB && x.parallelism && x.digestBytes && x.saltBytes

theorem passes_iff (x : Checks) : passes x = true ↔ x.argon2id = true ∧ x.timeCost = true ∧ x.memoryKiB = true ∧ x.parallelism = true ∧ x.digestBytes = true ∧ x.saltBytes = true := by
  simp [passes, and_assoc]

theorem singleton (x : Checks) :
    Assure.Harvest.Argon2idParamsV2.answers (if passes x then "satisfies" else "violates") =
      [if passes x then "holds" else "fails"] := by
  cases h : passes x <;> rfl

theorem refusal : Assure.Harvest.Argon2idParamsV2.answers "unknown" = ["not_observed"] := by
  rfl

def evaluate (input : List String) : String :=
  let decision := match input with
    | ["new", v0, v1, v2, v3, v4, v5] =>
      if passes ⟨v0 == "1", v1 == "1", v2 == "1", v3 == "1", v4 == "1", v5 == "1"⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.Argon2idParamsV2.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

def legacy (input : List String) : String :=
  let decision := match input with
    | ["old", z0, z1, z2, z3, z4, z5] => if LhArgon2idParamsModel.accepts ⟨z0, z1.toNat!, z2.toNat!, z3.toNat!, z4.toNat!, z5.toNat!⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.Argon2idParams.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

end Argon2idParams


namespace AwsIamRead
structure Checks where
  hasAllow : Bool
  onlyReadAllows : Bool
  onlyObjectAllows : Bool

def passes (x : Checks) : Bool := x.hasAllow && x.onlyReadAllows && x.onlyObjectAllows

theorem passes_iff (x : Checks) : passes x = true ↔ x.hasAllow = true ∧ x.onlyReadAllows = true ∧ x.onlyObjectAllows = true := by
  simp [passes, and_assoc]

theorem singleton (x : Checks) :
    Assure.Harvest.AwsIamReadV2.answers (if passes x then "satisfies" else "violates") =
      [if passes x then "holds" else "fails"] := by
  cases h : passes x <;> rfl

theorem refusal : Assure.Harvest.AwsIamReadV2.answers "unknown" = ["not_observed"] := by
  rfl

def evaluate (input : List String) : String :=
  let decision := match input with
    | ["new", v0, v1, v2] =>
      if passes ⟨v0 == "1", v1 == "1", v2 == "1"⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.AwsIamReadV2.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

def legacy (input : List String) : String :=
  let decision := match input with
    | ["old", z0, z1, z2] => if LhAwsIamReadModel.accepts ⟨z0, z1, z2⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.AwsIamRead.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

end AwsIamRead


namespace DockerIsolation
structure Checks where
  unprivileged : Bool
  privatePid : Bool
  dropAll : Bool
  readOnlyRoot : Bool

def passes (x : Checks) : Bool := x.unprivileged && x.privatePid && x.dropAll && x.readOnlyRoot

theorem passes_iff (x : Checks) : passes x = true ↔ x.unprivileged = true ∧ x.privatePid = true ∧ x.dropAll = true ∧ x.readOnlyRoot = true := by
  simp [passes, and_assoc]

theorem singleton (x : Checks) :
    Assure.Harvest.DockerIsolationV2.answers (if passes x then "satisfies" else "violates") =
      [if passes x then "holds" else "fails"] := by
  cases h : passes x <;> rfl

theorem refusal : Assure.Harvest.DockerIsolationV2.answers "unknown" = ["not_observed"] := by
  rfl

def evaluate (input : List String) : String :=
  let decision := match input with
    | ["new", v0, v1, v2, v3] =>
      if passes ⟨v0 == "1", v1 == "1", v2 == "1", v3 == "1"⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.DockerIsolationV2.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

def legacy (input : List String) : String :=
  let decision := match input with
    | ["old", z0, z1, z2, z3, z4] => if LhDockerIsolationModel.accepts ⟨z0, z1, z2, z3, z4⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.DockerIsolation.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

end DockerIsolation


namespace K8sPodSecctx
structure Checks where
  privatePid : Bool
  nonRoot : Bool
  runtimeDefault : Bool
  pinnedImage : Bool
  noEscalation : Bool
  readOnlyRoot : Bool

def passes (x : Checks) : Bool := x.privatePid && x.nonRoot && x.runtimeDefault && x.pinnedImage && x.noEscalation && x.readOnlyRoot

theorem passes_iff (x : Checks) : passes x = true ↔ x.privatePid = true ∧ x.nonRoot = true ∧ x.runtimeDefault = true ∧ x.pinnedImage = true ∧ x.noEscalation = true ∧ x.readOnlyRoot = true := by
  simp [passes, and_assoc]

theorem singleton (x : Checks) :
    Assure.Harvest.K8sPodSecctxV2.answers (if passes x then "satisfies" else "violates") =
      [if passes x then "holds" else "fails"] := by
  cases h : passes x <;> rfl

theorem refusal : Assure.Harvest.K8sPodSecctxV2.answers "unknown" = ["not_observed"] := by
  rfl

def evaluate (input : List String) : String :=
  let decision := match input with
    | ["new", v0, v1, v2, v3, v4, v5] =>
      if passes ⟨v0 == "1", v1 == "1", v2 == "1", v3 == "1", v4 == "1", v5 == "1"⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.K8sPodSecctxV2.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

def legacy (input : List String) : String :=
  let decision := match input with
    | ["old", z0, z1, z2, z3, z4, z5] => if LhK8sPodSecctxModel.accepts ⟨z0, z1, z2, z3, z4, z5⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.K8sPodSecctx.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

end K8sPodSecctx


namespace K8sRbacReader
structure Checks where
  corePodOrServiceRules : Bool
  onlyReadVerbs : Bool
  referencesMatch : Bool

def passes (x : Checks) : Bool := x.corePodOrServiceRules && x.onlyReadVerbs && x.referencesMatch

theorem passes_iff (x : Checks) : passes x = true ↔ x.corePodOrServiceRules = true ∧ x.onlyReadVerbs = true ∧ x.referencesMatch = true := by
  simp [passes, and_assoc]

theorem singleton (x : Checks) :
    Assure.Harvest.K8sRbacReaderV2.answers (if passes x then "satisfies" else "violates") =
      [if passes x then "holds" else "fails"] := by
  cases h : passes x <;> rfl

theorem refusal : Assure.Harvest.K8sRbacReaderV2.answers "unknown" = ["not_observed"] := by
  rfl

def evaluate (input : List String) : String :=
  let decision := match input with
    | ["new", v0, v1, v2] =>
      if passes ⟨v0 == "1", v1 == "1", v2 == "1"⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.K8sRbacReaderV2.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

def legacy (input : List String) : String :=
  let decision := match input with
    | ["old", z0, z1, z2, z3] => if LhK8sRbacReaderModel.accepts ⟨z0, z1, z2, z3⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.K8sRbacReader.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

end K8sRbacReader


namespace PostgresTenantRls
structure Checks where
  enabled : Bool
  forced : Bool
  restrictiveAll : Bool
  usingTenant : Bool
  matchingCheck : Bool

def passes (x : Checks) : Bool := x.enabled && x.forced && x.restrictiveAll && x.usingTenant && x.matchingCheck

theorem passes_iff (x : Checks) : passes x = true ↔ x.enabled = true ∧ x.forced = true ∧ x.restrictiveAll = true ∧ x.usingTenant = true ∧ x.matchingCheck = true := by
  simp [passes, and_assoc]

theorem singleton (x : Checks) :
    Assure.Harvest.PostgresTenantRlsV2.answers (if passes x then "satisfies" else "violates") =
      [if passes x then "holds" else "fails"] := by
  cases h : passes x <;> rfl

theorem refusal : Assure.Harvest.PostgresTenantRlsV2.answers "unknown" = ["not_observed"] := by
  rfl

def evaluate (input : List String) : String :=
  let decision := match input with
    | ["new", v0, v1, v2, v3, v4] =>
      if passes ⟨v0 == "1", v1 == "1", v2 == "1", v3 == "1", v4 == "1"⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.PostgresTenantRlsV2.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

def legacy (input : List String) : String :=
  let decision := match input with
    | ["old", z0, z1, z2, z3, z4] => if LhPostgresTenantRlsModel.accepts ⟨z0, z1, z2, z3, z4⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.PostgresTenantRls.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

end PostgresTenantRls


namespace S3PublicBlock
structure Checks where
  blockPublicAcls : Bool
  ignorePublicAcls : Bool
  blockPublicPolicy : Bool
  restrictPublicBuckets : Bool

def passes (x : Checks) : Bool := x.blockPublicAcls && x.ignorePublicAcls && x.blockPublicPolicy && x.restrictPublicBuckets

theorem passes_iff (x : Checks) : passes x = true ↔ x.blockPublicAcls = true ∧ x.ignorePublicAcls = true ∧ x.blockPublicPolicy = true ∧ x.restrictPublicBuckets = true := by
  simp [passes, and_assoc]

theorem singleton (x : Checks) :
    Assure.Harvest.S3PublicBlockV2.answers (if passes x then "satisfies" else "violates") =
      [if passes x then "holds" else "fails"] := by
  cases h : passes x <;> rfl

theorem refusal : Assure.Harvest.S3PublicBlockV2.answers "unknown" = ["not_observed"] := by
  rfl

def evaluate (input : List String) : String :=
  let decision := match input with
    | ["new", v0, v1, v2, v3] =>
      if passes ⟨v0 == "1", v1 == "1", v2 == "1", v3 == "1"⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.S3PublicBlockV2.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

def legacy (input : List String) : String :=
  let decision := match input with
    | ["old", z0, z1, z2, z3, z4] => if LhS3PublicBlockModel.accepts ⟨z0, z1, z2, z3, z4⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.S3PublicBlock.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

end S3PublicBlock


namespace S3TlsOnly
structure Checks where
  allBucketsHaveTlsDeny : Bool

def passes (x : Checks) : Bool := x.allBucketsHaveTlsDeny

theorem passes_iff (x : Checks) : passes x = true ↔ x.allBucketsHaveTlsDeny = true := by
  simp [passes]

theorem singleton (x : Checks) :
    Assure.Harvest.S3TlsOnlyV2.answers (if passes x then "satisfies" else "violates") =
      [if passes x then "holds" else "fails"] := by
  cases h : passes x <;> rfl

theorem refusal : Assure.Harvest.S3TlsOnlyV2.answers "unknown" = ["not_observed"] := by
  rfl

def evaluate (input : List String) : String :=
  let decision := match input with
    | ["new", v0] =>
      if passes ⟨v0 == "1"⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.S3TlsOnlyV2.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

def legacy (input : List String) : String :=
  let decision := match input with
    | ["old", z0, z1, z2, z3, z4] => if LhS3TlsOnlyModel.accepts ⟨z0, z1, z2, z3, z4⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.S3TlsOnly.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

end S3TlsOnly


namespace SqlalchemyBinds
structure Checks where
  parameterMappingMatches : Bool

def passes (x : Checks) : Bool := x.parameterMappingMatches

theorem passes_iff (x : Checks) : passes x = true ↔ x.parameterMappingMatches = true := by
  simp [passes]

theorem singleton (x : Checks) :
    Assure.Harvest.SqlalchemyBindsV2.answers (if passes x then "satisfies" else "violates") =
      [if passes x then "holds" else "fails"] := by
  cases h : passes x <;> rfl

theorem refusal : Assure.Harvest.SqlalchemyBindsV2.answers "unknown" = ["not_observed"] := by
  rfl

def evaluate (input : List String) : String :=
  let decision := match input with
    | ["new", v0] =>
      if passes ⟨v0 == "1"⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.SqlalchemyBindsV2.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

def legacy (input : List String) : String :=
  let decision := match input with
    | ["old", z0, z1, z2, z3, z4] => if LhSqlalchemyBindsModel.accepts ⟨z0, z1, z2, z3, z4⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.SqlalchemyBinds.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

end SqlalchemyBinds


namespace TerraformKmsState
structure Checks where
  encrypted : Bool
  regionalKeyArn : Bool

def passes (x : Checks) : Bool := x.encrypted && x.regionalKeyArn

theorem passes_iff (x : Checks) : passes x = true ↔ x.encrypted = true ∧ x.regionalKeyArn = true := by
  simp [passes]

theorem singleton (x : Checks) :
    Assure.Harvest.TerraformKmsStateV2.answers (if passes x then "satisfies" else "violates") =
      [if passes x then "holds" else "fails"] := by
  cases h : passes x <;> rfl

theorem refusal : Assure.Harvest.TerraformKmsStateV2.answers "unknown" = ["not_observed"] := by
  rfl

def evaluate (input : List String) : String :=
  let decision := match input with
    | ["new", v0, v1] =>
      if passes ⟨v0 == "1", v1 == "1"⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.TerraformKmsStateV2.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

def legacy (input : List String) : String :=
  let decision := match input with
    | ["old", z0, z1, z2] => if LhTerraformKmsStateModel.accepts ⟨z0, z1, z2⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.TerraformKmsState.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

end TerraformKmsState


namespace TlsClientVerify
structure Checks where
  hostnameCheck : Bool
  requireCertificates : Bool
  literalDnsName : Bool

def passes (x : Checks) : Bool := x.hostnameCheck && x.requireCertificates && x.literalDnsName

theorem passes_iff (x : Checks) : passes x = true ↔ x.hostnameCheck = true ∧ x.requireCertificates = true ∧ x.literalDnsName = true := by
  simp [passes, and_assoc]

theorem singleton (x : Checks) :
    Assure.Harvest.TlsClientVerifyV2.answers (if passes x then "satisfies" else "violates") =
      [if passes x then "holds" else "fails"] := by
  cases h : passes x <;> rfl

theorem refusal : Assure.Harvest.TlsClientVerifyV2.answers "unknown" = ["not_observed"] := by
  rfl

def evaluate (input : List String) : String :=
  let decision := match input with
    | ["new", v0, v1, v2] =>
      if passes ⟨v0 == "1", v1 == "1", v2 == "1"⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.TlsClientVerifyV2.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

def legacy (input : List String) : String :=
  let decision := match input with
    | ["old", z0, z1, z2] => if LhTlsClientVerifyModel.accepts ⟨z0, z1, z2⟩ then "satisfies" else "violates"
    | ["unknown"] => "unknown"
    | _ => "invalid"
  if decision == "invalid" then "error" else
    match Assure.Harvest.TlsClientVerify.answers decision with
    | ["holds"] => "holds"
    | ["fails"] => "disproven"
    | ["not_observed"] => "not_established"
    | _ => "error"

end TlsClientVerify

def run (s : String) : String :=
  match s.splitOn "\t" with
  | "actions-pr-pins" :: xs => ActionsPrPins.legacy xs
  | "actions-pr-pins-v2" :: xs => ActionsPrPins.evaluate xs
  | "argon2id-params" :: xs => Argon2idParams.legacy xs
  | "argon2id-params-v2" :: xs => Argon2idParams.evaluate xs
  | "aws-iam-read" :: xs => AwsIamRead.legacy xs
  | "aws-iam-read-v2" :: xs => AwsIamRead.evaluate xs
  | "docker-isolation" :: xs => DockerIsolation.legacy xs
  | "docker-isolation-v2" :: xs => DockerIsolation.evaluate xs
  | "k8s-pod-secctx" :: xs => K8sPodSecctx.legacy xs
  | "k8s-pod-secctx-v2" :: xs => K8sPodSecctx.evaluate xs
  | "k8s-rbac-reader" :: xs => K8sRbacReader.legacy xs
  | "k8s-rbac-reader-v2" :: xs => K8sRbacReader.evaluate xs
  | "postgres-tenant-rls" :: xs => PostgresTenantRls.legacy xs
  | "postgres-tenant-rls-v2" :: xs => PostgresTenantRls.evaluate xs
  | "s3-public-block" :: xs => S3PublicBlock.legacy xs
  | "s3-public-block-v2" :: xs => S3PublicBlock.evaluate xs
  | "s3-tls-only" :: xs => S3TlsOnly.legacy xs
  | "s3-tls-only-v2" :: xs => S3TlsOnly.evaluate xs
  | "sqlalchemy-binds" :: xs => SqlalchemyBinds.legacy xs
  | "sqlalchemy-binds-v2" :: xs => SqlalchemyBinds.evaluate xs
  | "terraform-kms-state" :: xs => TerraformKmsState.legacy xs
  | "terraform-kms-state-v2" :: xs => TerraformKmsState.evaluate xs
  | "tls-client-verify" :: xs => TlsClientVerify.legacy xs
  | "tls-client-verify-v2" :: xs => TlsClientVerify.evaluate xs
  | _ => "error"

end StructuredV2

def main : IO Unit := do
  let stdin ← IO.getStdin
  repeat
    let line ← stdin.getLine
    if line.isEmpty then break
    IO.println (StructuredV2.run (line.dropEnd 1).toString)
