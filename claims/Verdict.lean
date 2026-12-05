/-! A verdict: what one reading says about one obligation. `holds` and `fails` are decided; `notEstablished` always
carries the gap that kept it from being decided, so an undecided reading never passes as either. -/

namespace Assure.Verdict

/-- The three readings a served row reports. -/
inductive Reading where
  | holds | fails | notEstablished
  deriving DecidableEq, Repr

/-- Why a reading is not established, as the models' local gaps type them. -/
inductive Gap where
  | missingPremise | missingMethod | representation
  deriving DecidableEq, Repr

/-- One verdict: the obligation it answers, its reading, the gap when it is not established, and the premise ids it
rested on. -/
structure Verdict where
  obligation : String
  reading : Reading
  gap : Option Gap
  premises : List String
  deriving DecidableEq, Repr

/-- Well formed: a decided reading carries no gap, and an undecided one carries exactly one. -/
def Verdict.wellFormed (v : Verdict) : Bool :=
  match v.reading, v.gap with
  | .notEstablished, some _ => true
  | .notEstablished, none => false
  | _, none => true
  | _, some _ => false

/-- A decided verdict never carries a gap. -/
theorem wellFormed_decided_no_gap (v : Verdict) (h : v.wellFormed = true) (hr : v.reading ≠ .notEstablished) :
    v.gap = none := by
  cases v with
  | mk o r g ps =>
    cases r <;> cases g <;> simp_all [Verdict.wellFormed]

/-- An undecided verdict always names its gap. -/
theorem wellFormed_undecided_has_gap (v : Verdict) (h : v.wellFormed = true) (hr : v.reading = .notEstablished) :
    v.gap.isSome = true := by
  cases v with
  | mk o r g ps =>
    cases r <;> cases g <;> simp_all [Verdict.wellFormed]

end Assure.Verdict
