/-!
# M-PYDANTIC-MODEL-VALIDATE: the test before the validator in pydantic's model validation entry

A model of what `BaseModel.model_validate` of pydantic 2.14.1 (`pydantic/main.py`) decides itself: the one test
of its two keywords `by_alias` and `by_name`, the refusal that test ends in, and the hand-over of the call,
unchanged, to the class's validator, whose answer it passes on. The validator is the one parameter.

Clause numbers below are those of the node's statement (`premises/nodes/M-PYDANTIC-MODEL-VALIDATE/NOTES.md`).
-/

namespace Assure.PydanticModelValidate

/-- An argument of the call, taken by identity, as the test of clause 1 reads it. -/
inductive Arg where
  | none                 -- the None object, every keyword's default
  | true                 -- the True object
  | false                -- the False object
  | other (label : Nat)  -- any other object, by the run's label for it
  deriving Repr, DecidableEq

/-- One call of model_validate, which is also the one question asked of the validator. -/
structure Call where
  obj : Nat              -- the object to validate, by the run's label for it
  strict : Arg
  extra : Arg
  fromAttributes : Arg
  context : Arg
  byAlias : Arg
  byName : Arg
  deriving Repr, DecidableEq

/-- What the validator's call did. -/
inductive Answer where
  | returned (v : Nat)   -- it returned the object the run labels v
  | raised (e : Nat)     -- it raised the exception object the run labels e
  deriving Repr, DecidableEq

/-- The one parameter (clause 2): the answer of the two reads and the call of the validator together. -/
structure Params where
  validator : Call → Answer          -- the validator's validate_python on the call's arguments

/-- The parameter with answers that may be absent. -/
structure Asks where
  validator : Call → Option Answer

/-- The outcome of one call of model_validate. -/
inductive Outcome where
  | userError                  -- clause 1
  | returned (v : Nat)         -- clause 3: the very object the validator returned
  | validatorRaised (e : Nat)  -- clause 4: the very exception the validator raised
  deriving Repr, DecidableEq

/-- The behaviour, written from the statement: one case per exit of the call, each carrying its own test and the
    failure of every earlier one (clause 0 sets the scope and the order). -/
inductive Validates (P : Params) (c : Call) : Outcome → Prop where
  /-- Clause 1: by_alias is the False object and by_name is not the True object; the refusal, no validator. -/
  | refused (hA : c.byAlias = Arg.false) (hN : c.byName ≠ Arg.true) : Validates P c Outcome.userError
  /-- Clauses 2 and 3: clause 1 did not end the call, the validator is asked the call itself and returned the
      object labelled v, which is returned. -/
  | returned (v : Nat) (hT : c.byAlias = Arg.false → c.byName = Arg.true)
      (hV : P.validator c = Answer.returned v) : Validates P c (Outcome.returned v)
  /-- Clauses 2 and 4: clause 1 did not end the call, the validator is asked the call itself and raised the
      exception labelled e, which leaves model_validate unchanged. -/
  | raised (e : Nat) (hT : c.byAlias = Arg.false → c.byName = Arg.true)
      (hV : P.validator c = Answer.raised e) : Validates P c (Outcome.validatorRaised e)

/-- The test of the source's if statement: by_alias is False, and by_name is not True. -/
def refuses (byAlias byName : Arg) : Bool :=
  match byAlias with
  | Arg.false =>
    match byName with
    | Arg.true => false
    | _ => true
  | _ => false

/-- What the validator's answer becomes as the call's outcome: a return is returned, a raise propagates. -/
def passOn : Answer → Outcome
  | Answer.returned v => Outcome.returned v
  | Answer.raised e => Outcome.validatorRaised e

/-- The program, from the source's control flow: the test, then one call of the validator on the call itself. -/
def modelValidate (P : Params) (c : Call) : Outcome :=
  if refuses c.byAlias c.byName then Outcome.userError
  else passOn (P.validator c)

variable (P : Params) (Q : Asks) (c : Call)

theorem refuses_iff (a n : Arg) : refuses a n = Bool.true ↔ a = Arg.false ∧ n ≠ Arg.true := by
  cases a <;> cases n <;> simp [refuses]

theorem modelValidate_iff (o : Outcome) : modelValidate P c = o ↔ Validates P c o := by
  constructor
  · intro h
    subst h
    unfold modelValidate
    cases hr : refuses c.byAlias c.byName
    · have hT : c.byAlias = Arg.false → c.byName = Arg.true := by
        intro hA
        cases hB : c.byName <;> simp_all [refuses]
      cases hv : P.validator c with
      | returned v => simpa [passOn, hv] using Validates.returned v hT hv
      | raised e => simpa [passOn, hv] using Validates.raised e hT hv
    · have h2 := (refuses_iff _ _).mp hr
      simpa using Validates.refused (P := P) h2.1 h2.2
  · intro h
    cases h with
    | refused hA hN =>
      have : refuses c.byAlias c.byName = Bool.true := (refuses_iff _ _).mpr ⟨hA, hN⟩
      simp [modelValidate, this]
    | returned v hT hV =>
      have : refuses c.byAlias c.byName = Bool.false := by
        cases hr : refuses c.byAlias c.byName
        · rfl
        · exact absurd (hT ((refuses_iff _ _).mp hr).1) ((refuses_iff _ _).mp hr).2
      simp [modelValidate, this, hV, passOn]
    | raised e hT hV =>
      have : refuses c.byAlias c.byName = Bool.false := by
        cases hr : refuses c.byAlias c.byName
        · rfl
        · exact absurd (hT ((refuses_iff _ _).mp hr).1) ((refuses_iff _ _).mp hr).2
      simp [modelValidate, this, hV, passOn]

/-- The program over answers that may be absent: the same test, then the one read of the validator. -/
def modelValidateAsked (Q : Asks) (c : Call) : Option Outcome :=
  if refuses c.byAlias c.byName then some Outcome.userError
  else
    match Q.validator c with
    | some a => some (passOn a)
    | Option.none => Option.none

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  ∀ k a, Q.validator k = some a → P.validator k = a

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { validator := fun k => some (P.validator k) }

theorem modelValidateAsked_sound (o : Outcome) (h : modelValidateAsked Q c = some o)
    (hA : Agrees Q P) : modelValidate P c = o := by
  unfold modelValidateAsked at h
  unfold modelValidate
  split at h
  · rename_i hr
    simp only [hr, ite_true]
    exact Option.some.inj h
  · rename_i hr
    simp only [hr]
    split at h
    · rename_i a hq
      rw [hA c a hq]
      exact Option.some.inj h
    · exact absurd h (by simp)

theorem modelValidateAsked_total :
    modelValidateAsked P.asks c = some (modelValidate P c) := by
  unfold modelValidateAsked modelValidate Params.asks
  split <;> simp

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

-- a helper for modelValidateRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons p r ih =>
    obtain ⟨k', a'⟩ := p
    by_cases hk : k' = k
    · subst hk
      simp [ask] at h
      subst h
      exact List.mem_cons_self
    · simp [ask, hk] at h
      exact List.mem_cons_of_mem _ (ih h)

/-- The entry point for the conformance run: the call's arguments and the validator's table. -/
def modelValidateRun (obj : Nat) (strict extra fromAttributes context byAlias byName : Arg)
    (validator : List (Call × Answer)) : Option Outcome :=
  modelValidateAsked { validator := ask validator }
    ⟨obj, strict, extra, fromAttributes, context, byAlias, byName⟩

/-- P gives each row's answer. -/
def Covers (validator : List (Call × Answer)) (P : Params) : Prop :=
  ∀ k a, (k, a) ∈ validator → P.validator k = a

theorem modelValidateRun_sound (obj : Nat) (strict extra fromAttributes context byAlias byName : Arg)
    (validator : List (Call × Answer)) (o : Outcome)
    (h : modelValidateRun obj strict extra fromAttributes context byAlias byName validator = some o)
    (hC : Covers validator P) :
    modelValidate P ⟨obj, strict, extra, fromAttributes, context, byAlias, byName⟩ = o :=
  modelValidateAsked_sound P { validator := ask validator } _ o h
    (fun k a hk => hC k a (ask_mem validator k a hk))

theorem userError_iff :
    modelValidate P c = Outcome.userError ↔ c.byAlias = Arg.false ∧ c.byName ≠ Arg.true := by
  rw [← refuses_iff]
  unfold modelValidate
  cases hr : refuses c.byAlias c.byName
  · cases hv : P.validator c <;> simp [passOn]
  · simp

theorem returned_iff (v : Nat) :
    modelValidate P c = Outcome.returned v ↔
    (c.byAlias = Arg.false → c.byName = Arg.true) ∧ P.validator c = Answer.returned v := by
  have hT : (c.byAlias = Arg.false → c.byName = Arg.true) ↔ refuses c.byAlias c.byName = Bool.false := by
    cases ha : c.byAlias <;> cases hn : c.byName <;> simp [refuses]
  rw [hT]
  unfold modelValidate
  cases hr : refuses c.byAlias c.byName
  · cases hv : P.validator c <;> simp [passOn]
  · simp

theorem validatorRaised_iff (e : Nat) :
    modelValidate P c = Outcome.validatorRaised e ↔
    (c.byAlias = Arg.false → c.byName = Arg.true) ∧ P.validator c = Answer.raised e := by
  have hT : (c.byAlias = Arg.false → c.byName = Arg.true) ↔ refuses c.byAlias c.byName = Bool.false := by
    cases ha : c.byAlias <;> cases hn : c.byName <;> simp [refuses]
  rw [hT]
  unfold modelValidate
  cases hr : refuses c.byAlias c.byName
  · cases hv : P.validator c <;> simp [passOn]
  · simp

-- clause 1 on the entry point: the refusal is reached on every table, the empty one included
theorem modelValidateRun_refuses (obj : Nat) (strict extra fromAttributes context byName : Arg)
    (validator : List (Call × Answer)) (hN : byName ≠ Arg.true) :
    modelValidateRun obj strict extra fromAttributes context Arg.false byName validator =
      some Outcome.userError := by
  have : refuses Arg.false byName = Bool.true := (refuses_iff _ _).mpr ⟨rfl, hN⟩
  simp [modelValidateRun, modelValidateAsked, this]

-- clause 2 on the entry point: a call clause 1 does not end has no outcome on a table with no row for it
theorem modelValidateRun_asks (obj : Nat) (strict extra fromAttributes context byAlias byName : Arg)
    (validator : List (Call × Answer)) (h : ¬ (byAlias = Arg.false ∧ byName ≠ Arg.true))
    (hT : ask validator ⟨obj, strict, extra, fromAttributes, context, byAlias, byName⟩ = none) :
    modelValidateRun obj strict extra fromAttributes context byAlias byName validator = none := by
  have : refuses byAlias byName = Bool.false := by
    cases hr : refuses byAlias byName
    · rfl
    · exact absurd ((refuses_iff _ _).mp hr) h
  simp [modelValidateRun, modelValidateAsked, this, hT]

-- clause 2: the one question asked is the call itself, unchanged
theorem asks_only_the_call (Q' : Asks) (h : Q.validator c = Q'.validator c) :
    modelValidateAsked Q c = modelValidateAsked Q' c := by
  simp [modelValidateAsked, h]

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. No input is left out: every argument is taken by identity, and the surface reads
    none of them but by_alias, against the False object, and by_name, against the True object. -/
def inDomain (_obj : Nat) (_strict _extra _fromAttributes _context _byAlias _byName : Arg) : Bool :=
  true

end Assure.PydanticModelValidate
