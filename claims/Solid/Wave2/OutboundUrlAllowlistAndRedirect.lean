-- SPDX-License-Identifier: Apache-2.0
namespace OutboundUrlAllowlistAndRedirect

structure Row where
  host : Nat
  allowedHost : Nat
  https : Nat
  redirects : Nat
  finalHost : Nat
  privateIp : Nat
  linkLocal : Nat
  metadata : Nat
  allAddressesChecked : Nat

def Valid (r : Row) : Prop :=
  (r.https = 1) ∧
  (0 < r.allowedHost) ∧
  (r.host = r.allowedHost) ∧
  (r.redirects ≤ 1) ∧
  (r.finalHost = r.host) ∧
  (r.privateIp = 0) ∧
  (r.linkLocal = 0) ∧
  (r.metadata = 0) ∧
  (r.allAddressesChecked = 1)

def accepts (r : Row) : Bool :=
  decide (r.https = 1) &&
  decide (0 < r.allowedHost) &&
  decide (r.host = r.allowedHost) &&
  decide (r.redirects ≤ 1) &&
  decide (r.finalHost = r.host) &&
  decide (r.privateIp = 0) &&
  decide (r.linkLocal = 0) &&
  decide (r.metadata = 0) &&
  decide (r.allAddressesChecked = 1)

theorem reflects (r : Row) : accepts r = true ↔ Valid r := by
  simp [accepts, Valid, and_assoc]

def check (obs : Option Row) (_other : Option Row) : Option Bool :=
  obs.map accepts

theorem holds (r : Row) (s : Option Row) :
    check (some r) s = some true ↔ Valid r := by
  simp [check, reflects]

theorem refutes (r : Row) (s : Option Row) :
    check (some r) s = some false ↔ ¬ Valid r := by
  simp [check, ← Bool.not_eq_true, reflects]

theorem unresolved (s : Option Row) : check none s = none := by rfl

theorem isolated (r s t : Option Row) : check r s = check r t := by rfl

def batch (rs : List Row) : Bool :=
  !rs.isEmpty && rs.all accepts

theorem batch_correct (rs : List Row) :
    batch rs = true ↔ rs ≠ [] ∧ ∀ r ∈ rs, Valid r := by
  simp [batch, reflects]

theorem consequence (r : Row) (h : Valid r) : r.finalHost = r.allowedHost := by
  exact h.2.2.2.2.1.trans h.2.2.1

end OutboundUrlAllowlistAndRedirect
