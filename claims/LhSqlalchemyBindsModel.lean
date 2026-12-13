namespace LhSqlalchemyBindsModel

/-- Projected fields in the bounded sqlalchemy-binds source grammar. -/
structure UnitFields where
  stringKind : String
  column : String
  table : String
  whereKey : String
  binding : String

/-- Required conditions on a single extracted unit. -/
def required (x : UnitFields) : Prop :=
  (x.stringKind = "\"" ∨ x.stringKind = "r\"") ∧
  (x.column = "id" ∨ x.column = "label") ∧
  (x.table = "reports" ∨ x.table = "archives") ∧
  (x.whereKey = "id" ∨ x.whereKey = "label") ∧
  (x.binding = ":value\"), {\"value\": value}")

def accepts (x : UnitFields) : Bool :=
  (decide (x.stringKind = "\"") || decide (x.stringKind = "r\"")) &&
  (decide (x.column = "id") || decide (x.column = "label")) &&
  (decide (x.table = "reports") || decide (x.table = "archives")) &&
  (decide (x.whereKey = "id") || decide (x.whereKey = "label")) &&
  (decide (x.binding = ":value\"), {\"value\": value}"))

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

end LhSqlalchemyBindsModel

namespace LhSqlalchemyBindsModel.Check

abbrev Input := UnitFields

def compliant (x : Input) : Bool := accepts x

theorem compliant_iff (x : Input) : compliant x = true ↔ required x :=
  accepts_iff x

theorem requires_stringKind (x : Input) (h : compliant x = true) :
    x.stringKind = "\"" ∨ x.stringKind = "r\"" :=
  ((compliant_iff x).mp h).1

theorem requires_column (x : Input) (h : compliant x = true) :
    x.column = "id" ∨ x.column = "label" :=
  ((compliant_iff x).mp h).2.1

theorem requires_table (x : Input) (h : compliant x = true) :
    x.table = "reports" ∨ x.table = "archives" :=
  ((compliant_iff x).mp h).2.2.1

theorem requires_whereKey (x : Input) (h : compliant x = true) :
    x.whereKey = "id" ∨ x.whereKey = "label" :=
  ((compliant_iff x).mp h).2.2.2.1

theorem requires_binding (x : Input) (h : compliant x = true) :
    x.binding = ":value\"), {\"value\": value}" :=
  ((compliant_iff x).mp h).2.2.2.2

end LhSqlalchemyBindsModel.Check
