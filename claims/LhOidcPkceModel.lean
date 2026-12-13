namespace LhOidcPkceModel

/-- Projected fields in the bounded oidc-pkce source grammar. -/
structure UnitFields where
  responseType : String
  requirePkce : String
  challengeMethod : String
  redirectUri : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.responseType = "code") ∧
  (x.requirePkce = "true") ∧
  (x.challengeMethod = "S256") ∧
  (x.redirectUri = "https://app.example/callback" ∨ x.redirectUri = "https://admin.example/callback")

def accepts (x : UnitFields) : Bool :=
  (decide (x.responseType = "code")) &&
  (decide (x.requirePkce = "true")) &&
  (decide (x.challengeMethod = "S256")) &&
  (decide (x.redirectUri = "https://app.example/callback") || decide (x.redirectUri = "https://admin.example/callback"))

theorem accepts_iff (x : UnitFields) : accepts x = true ↔ required x := by
  simp [accepts, required, and_assoc]

theorem all_units_iff (xs : List UnitFields) :
    xs.all accepts = true ↔ ∀ x ∈ xs, required x := by
  simp [List.all_eq_true, accepts_iff]

theorem failed_unit_blocks (xs : List UnitFields) (x : UnitFields)
    (hx : x ∈ xs) (h : ¬ required x) : xs.all accepts = false := by
  cases hxs : xs.all accepts with
  | false => rfl
  | true => exact False.elim (h ((all_units_iff xs).mp hxs x hx))

end LhOidcPkceModel

namespace LhOidcPkceModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_responseType (x : Input) (h : compliant x = true) :
    x.responseType = "code" :=
  ((compliant_iff x).mp h).1

theorem requires_requirePkce (x : Input) (h : compliant x = true) :
    x.requirePkce = "true" :=
  ((compliant_iff x).mp h).2.1

theorem requires_challengeMethod (x : Input) (h : compliant x = true) :
    x.challengeMethod = "S256" :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_redirectUri (x : Input) (h : compliant x = true) :
    x.redirectUri = "https://app.example/callback" ∨ x.redirectUri = "https://admin.example/callback" :=
  ((compliant_iff x).mp h).2.2.2

end LhOidcPkceModel.Check
