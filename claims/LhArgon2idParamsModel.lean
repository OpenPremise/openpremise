namespace LhArgon2idParamsModel

/-- Projected fields in the bounded argon2id-params source grammar. -/
structure UnitFields where
  variant : String
  timeCost : Nat
  memoryKiB : Nat
  parallelism : Nat
  digestBytes : Nat
  saltBytes : Nat

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.variant = "ID") ∧
  (3 ≤ x.timeCost ∧ x.timeCost ≤ 6) ∧
  (65536 ≤ x.memoryKiB ∧ x.memoryKiB ≤ 262144) ∧
  (1 ≤ x.parallelism ∧ x.parallelism ≤ 4) ∧
  (32 ≤ x.digestBytes ∧ x.digestBytes ≤ 64) ∧
  (16 ≤ x.saltBytes ∧ x.saltBytes ≤ 32)

def accepts (x : UnitFields) : Bool :=
  (decide (x.variant = "ID")) &&
  (decide (3 ≤ x.timeCost) && decide (x.timeCost ≤ 6)) &&
  (decide (65536 ≤ x.memoryKiB) && decide (x.memoryKiB ≤ 262144)) &&
  (decide (1 ≤ x.parallelism) && decide (x.parallelism ≤ 4)) &&
  (decide (32 ≤ x.digestBytes) && decide (x.digestBytes ≤ 64)) &&
  (decide (16 ≤ x.saltBytes) && decide (x.saltBytes ≤ 32))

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

end LhArgon2idParamsModel

namespace LhArgon2idParamsModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_variant (x : Input) (h : compliant x = true) :
    x.variant = "ID" :=
  ((compliant_iff x).mp h).1

theorem requires_timeCost (x : Input) (h : compliant x = true) :
    3 ≤ x.timeCost ∧ x.timeCost ≤ 6 :=
  ((compliant_iff x).mp h).2.1

theorem requires_memoryKiB (x : Input) (h : compliant x = true) :
    65536 ≤ x.memoryKiB ∧ x.memoryKiB ≤ 262144 :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_parallelism (x : Input) (h : compliant x = true) :
    1 ≤ x.parallelism ∧ x.parallelism ≤ 4 :=
  ((compliant_iff x).mp h).2.2.2.1

theorem requires_digestBytes (x : Input) (h : compliant x = true) :
    32 ≤ x.digestBytes ∧ x.digestBytes ≤ 64 :=
  ((compliant_iff x).mp h).2.2.2.2.1

theorem requires_saltBytes (x : Input) (h : compliant x = true) :
    16 ≤ x.saltBytes ∧ x.saltBytes ≤ 32 :=
  ((compliant_iff x).mp h).2.2.2.2.2

end LhArgon2idParamsModel.Check
