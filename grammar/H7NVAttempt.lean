/-! H7-NV bounded abstraction only. No source extraction equivalence is asserted.
Cells identify lexical captures and namespace slots after a hypothetical lowering.
Token identities denote value versions, not source spellings. -/
namespace H7NV

inductive Value where
  | raw (token : Nat)
  | structural
  | pending (token : Nat)
  | verified (token : Nat)
  deriving DecidableEq

structure Machine where
  cells : Nat → Value
  successes : List Nat

def Safe (m : Machine) : Prop :=
  ∀ c t, m.cells c = .verified t → t ∈ m.successes

def put (m : Machine) (c : Nat) (v : Value) : Machine :=
  { m with cells := fun d => if d = c then v else m.cells d }

inductive Op where
  | bind (cell token : Nat)
  | structural (cell : Nat)
  | copy (dst src : Nat)
  | startAsync (cell token : Nat)
  | verifySuccess (cell token : Nat)
  | awaitSuccess (cell : Nat)

/-- A successful verifier is a semantic event, not inferred from a spelling or length.
The missing extractor simulation must justify every such event. -/
def step (m : Machine) : Op → Machine
  | .bind c t => put m c (.raw t)
  | .structural c => put m c .structural
  | .copy d s => put m d (m.cells s)
  | .startAsync c t => put m c (.pending t)
  | .verifySuccess c t => put { m with successes := t :: m.successes } c (.verified t)
  | .awaitSuccess c => match m.cells c with
    | .pending t => put { m with successes := t :: m.successes } c (.verified t)
    | _ => m

def run : Machine → List Op → Machine
  | m, [] => m
  | m, op :: ops => run (step m op) ops

def Credit (m : Machine) (c t : Nat) : Prop := m.cells c = .verified t

def initial : Machine := ⟨fun _ => .structural, []⟩

theorem initial_safe : Safe initial := by
  intro c t h
  cases h

theorem put_safe (m : Machine) (c : Nat) (v : Value) (hm : Safe m)
    (hv : ∀ t, v = .verified t → t ∈ m.successes) : Safe (put m c v) := by
  intro d t h
  by_cases hd : d = c
  · simp [put, hd] at h
    exact hv t h
  · simp [put, hd] at h
    exact hm d t h

theorem add_success_safe (m : Machine) (t : Nat) (hm : Safe m) :
    Safe { m with successes := t :: m.successes } := by
  intro c u h
  exact List.mem_cons_of_mem t (hm c u h)

theorem step_safe (m : Machine) (op : Op) (hm : Safe m) : Safe (step m op) := by
  cases op with
  | bind c t => exact put_safe m c (.raw t) hm (by intro u h; cases h)
  | structural c => exact put_safe m c .structural hm (by intro u h; cases h)
  | copy d s => exact put_safe m d (m.cells s) hm (hm s)
  | startAsync c t => exact put_safe m c (.pending t) hm (by intro u h; cases h)
  | verifySuccess c t =>
    apply put_safe _ c (.verified t) (add_success_safe m t hm)
    intro u h
    cases h
    exact List.mem_cons_self
  | awaitSuccess c =>
    simp only [step]
    split
    · rename_i t ht
      apply put_safe _ c (.verified t) (add_success_safe m t hm)
      intro u h
      cases h
      exact List.mem_cons_self
    all_goals exact hm

/-- Generalized transfer invariant, including an arbitrary closure's executed effect list. -/
theorem run_safe (ops : List Op) (m : Machine) (hm : Safe m) : Safe (run m ops) := by
  induction ops generalizing m with
  | nil => exact hm
  | cons op ops ih => exact ih (step m op) (step_safe m op hm)

theorem credit_has_success (ops : List Op) (m : Machine) (hm : Safe m)
    (c t : Nat) (hc : Credit (run m ops) c t) : t ∈ (run m ops).successes := by
  exact run_safe ops m hm c t hc

/-- Arbitrary positive row: synchronous verification creates usable provenance. -/
theorem successful_verification_credits (m : Machine) (c t : Nat) :
    Credit (step m (.verifySuccess c t)) c t := by
  simp [Credit, step, put]

theorem rebinding_removes_credit (m : Machine) (c fresh old : Nat) :
    ¬ Credit (step m (.bind c fresh)) c old := by
  simp [Credit, step, put]

theorem pending_never_credits (m : Machine) (c t u : Nat) :
    ¬ Credit (step m (.startAsync c t)) c u := by
  simp [Credit, step, put]

theorem structural_never_credits (m : Machine) (c t : Nat) :
    ¬ Credit (step m (.structural c)) c t := by
  simp [Credit, step, put]

theorem awaited_success_credits (m : Machine) (c t : Nat) (h : m.cells c = .pending t) :
    Credit (step m (.awaitSuccess c)) c t := by
  simp [Credit, step, h, put]

theorem alias_store_same_cell (m : Machine) (alias target t : Nat) (h : alias = target) :
    ¬ Credit (step m (.structural alias)) target t := by
  subst alias
  exact structural_never_credits m target t

/-- A closure effect after any prefix invalidates the overwritten cell at use. -/
theorem closure_effect_rebinds (m : Machine) (before : List Op) (c fresh old : Nat) :
    ¬ Credit (run m (before ++ [.bind c fresh])) c old := by
  have happ : ∀ xs m, run m (xs ++ [.bind c fresh]) = step (run m xs) (.bind c fresh) := by
    intro xs
    induction xs with
    | nil => intro m; simp [run]
    | cons op ops ih => intro m; simpa [run] using ih (step m op)
  rw [happ]
  exact rebinding_removes_credit _ c fresh old

/-- A copy of the verified token stays valid when a different lexical cell is rebound. -/
theorem verified_alias_survives (m : Machine) (src dst t fresh : Nat) (h : dst ≠ src) :
    Credit (run m [.verifySuccess src t, .copy dst src, .bind src fresh]) dst t := by
  simp [run, Credit, step, put, h]

end H7NV
