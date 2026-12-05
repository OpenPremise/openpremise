/-
M-PYYAML-CONSTRUCT: pyyaml 6.0.3, `BaseConstructor.construct_object` (`lib/yaml/constructor.py`) on a fresh
object of `SafeConstructor`, of `FullConstructor` or of the subclass of `FullConstructor` at line 713 (and its
own subclass `Constructor`): which function the call chooses for a node's tag, and what the call does with that
function's answer.

A tag, a prefix and a suffix are lists of code points. The three classes' tables are data written from the cited
lines. The call of the chosen function, with the first step of a generator it returns, is the one parameter
(`Params.call`). `ConstructsObject` is written from the statement's clauses; `constructObject` is written from the
source's control flow (lines 79-115); `constructObject_iff` joins them.
-/

namespace Assure.PyyamlConstruct

/-- The class of the object the call is made on: the three classes of `lib/yaml/constructor.py` whose tables the statement gives. -/
inductive Cls where
  | safe   -- SafeConstructor, line 171
  | full   -- FullConstructor, line 482
  | wide   -- the subclass of FullConstructor at line 713, and its own subclass at line 747
  deriving Repr, DecidableEq

/-- A function a table holds, other than the one stored at the key None. -/
inductive Ctor where
  | yamlNull | yamlBool | yamlInt | yamlFloat | yamlBinary | yamlTimestamp
  | yamlOmap | yamlPairs | yamlSet | yamlStr | yamlSeq | yamlMap
  | pythonStr | pythonUnicode | pythonBytes | pythonLong | pythonComplex | pythonTuple
  | pythonName | pythonModule | pythonObject | pythonObjectNew | pythonObjectApply
  deriving Repr, DecidableEq

/-- What the chosen function's call did. -/
inductive Answer where
  | returned     -- it returned an object that is no generator
  | raised       -- it raised
  | yielded      -- it returned a generator, and the first step of that generator yielded
  | stepRaised   -- it returned a generator, and the first step of that generator raised
  deriving Repr, DecidableEq

/-- The one parameter: the call of the chosen function at line 100 or 102, with the first step at line 105 of a
    generator it returns. -/
structure Params where
  call : Ctor → Option (List Nat) → Answer          -- the chosen function, called with the suffix where one is passed

/-- The same parameter, where an answer may be absent. -/
structure Asks where
  call : Ctor → Option (List Nat) → Option Answer

/-- How the call ends. -/
inductive Outcome where
  | undefined                                        -- clause 7
  | raised (c : Ctor) (suffix : Option (List Nat))   -- clause 8
  | returned (c : Ctor) (suffix : Option (List Nat)) -- clause 9
  | stepRaised (c : Ctor) (suffix : Option (List Nat)) -- clause 10
  | deferred (c : Ctor) (suffix : Option (List Nat)) -- clause 11
  deriving Repr, DecidableEq

/-- The call an outcome follows: the function and the suffix; none for clause 7. -/
def Outcome.call : Outcome → Option (Ctor × Option (List Nat))
  | Outcome.undefined => none
  | Outcome.raised c s => some (c, s)
  | Outcome.returned c s => some (c, s)
  | Outcome.stepRaised c s => some (c, s)
  | Outcome.deferred c s => some (c, s)

/-- A text as its code points. -/
def cps (s : String) : List Nat := s.toList.map Char.toNat

/-- Clauses 2 to 4: the table of exact tags, in the order the entries were added; the entry at the key None is
    not listed (clause 7 states it). -/
def safeExact : List (List Nat × Ctor) :=
    [(cps "tag:yaml.org,2002:null", Ctor.yamlNull), (cps "tag:yaml.org,2002:bool", Ctor.yamlBool),
     (cps "tag:yaml.org,2002:int", Ctor.yamlInt), (cps "tag:yaml.org,2002:float", Ctor.yamlFloat),
     (cps "tag:yaml.org,2002:binary", Ctor.yamlBinary), (cps "tag:yaml.org,2002:timestamp", Ctor.yamlTimestamp),
     (cps "tag:yaml.org,2002:omap", Ctor.yamlOmap), (cps "tag:yaml.org,2002:pairs", Ctor.yamlPairs),
     (cps "tag:yaml.org,2002:set", Ctor.yamlSet), (cps "tag:yaml.org,2002:str", Ctor.yamlStr),
     (cps "tag:yaml.org,2002:seq", Ctor.yamlSeq), (cps "tag:yaml.org,2002:map", Ctor.yamlMap)]

/-- Clause 3: the twelve exact tags `FullConstructor` adds, in the order of lines 661-707. -/
def fullExtra : List (List Nat × Ctor) :=
    [(cps "tag:yaml.org,2002:python/none", Ctor.yamlNull), (cps "tag:yaml.org,2002:python/bool", Ctor.yamlBool),
     (cps "tag:yaml.org,2002:python/str", Ctor.pythonStr),
     (cps "tag:yaml.org,2002:python/unicode", Ctor.pythonUnicode),
     (cps "tag:yaml.org,2002:python/bytes", Ctor.pythonBytes), (cps "tag:yaml.org,2002:python/int", Ctor.yamlInt),
     (cps "tag:yaml.org,2002:python/long", Ctor.pythonLong), (cps "tag:yaml.org,2002:python/float", Ctor.yamlFloat),
     (cps "tag:yaml.org,2002:python/complex", Ctor.pythonComplex),
     (cps "tag:yaml.org,2002:python/list", Ctor.yamlSeq),
     (cps "tag:yaml.org,2002:python/tuple", Ctor.pythonTuple), (cps "tag:yaml.org,2002:python/dict", Ctor.yamlMap)]

/-- Clauses 2 to 4: the table of exact tags, in the order the entries were added; the entry at the key None is
    not listed (clause 7 states it). -/
def exactTable : Cls → List (List Nat × Ctor)
  | Cls.safe => safeExact
  | Cls.full => safeExact ++ fullExtra
  | Cls.wide => safeExact ++ fullExtra

/-- Clauses 2 to 4: the table of tag prefixes, in the order the entries were added; the key None is in none. -/
def fullMulti : List (List Nat × Ctor) := [(cps "tag:yaml.org,2002:python/name:", Ctor.pythonName)]

/-- Clause 4: the four prefixes the subclass of `FullConstructor` at line 713 adds, in the order of lines 729-743. -/
def wideExtra : List (List Nat × Ctor) :=
    [(cps "tag:yaml.org,2002:python/module:", Ctor.pythonModule),
     (cps "tag:yaml.org,2002:python/object:", Ctor.pythonObject),
     (cps "tag:yaml.org,2002:python/object/new:", Ctor.pythonObjectNew),
     (cps "tag:yaml.org,2002:python/object/apply:", Ctor.pythonObjectApply)]

/-- Clauses 2 to 4: the table of tag prefixes of each class, in the order the entries were added. -/
def multiTable : Cls → List (List Nat × Ctor)
  | Cls.safe => []
  | Cls.full => fullMulti
  | Cls.wide => fullMulti ++ wideExtra

/-! ## The Prop, from the statement's clauses -/

/-- Clauses 5 and 6: the function the call chooses for the tag, and the suffix it passes (none for clause 5). -/
inductive Chosen (k : Cls) (tag : List Nat) : Ctor → Option (List Nat) → Prop where
  /-- Clause 5: the first entry of the exact table, in its order, whose key equals the tag; called with no suffix. -/
  | byExact (pre rest : List (List Nat × Ctor)) (c : Ctor)
      (hsplit : exactTable k = pre ++ (tag, c) :: rest)
      (hfirst : ∀ e ∈ pre, e.1 ≠ tag) : Chosen k tag c none
  /-- Clause 6: no exact key equals the tag; the first prefix of the prefix table, in its order, that the tag
      starts with (a tag equal to it included), with the rest of the tag after it as the suffix. -/
  | byPrefix (pre rest : List (List Nat × Ctor)) (p : List Nat) (c : Ctor)
      (hnoexact : ∀ e ∈ exactTable k, e.1 ≠ tag)
      (hsplit : multiTable k = pre ++ (p, c) :: rest)
      (hfirst : ∀ e ∈ pre, ¬ e.1 <+: tag)
      (hstarts : p <+: tag) : Chosen k tag c (some (tag.drop p.length))

/-- Clauses 1 and 5 to 11: how the root call `construct_object(node)` on a fresh object of class `k`, for a node
    whose tag is `tag`, ends. Clause 1 is the scope of every case: the node passes the two tests at the start, is
    marked, and the choice starts with no function and no suffix. -/
inductive ConstructsObject (P : Params) (k : Cls) (tag : List Nat) : Outcome → Prop where
  /-- Clause 7: no exact key equals the tag and the tag starts with no prefix, so the function stored at None,
      `construct_undefined`, raises `ConstructorError`; no question is asked. -/
  | undefined
      (hnoexact : ∀ e ∈ exactTable k, e.1 ≠ tag)
      (hnoprefix : ∀ e ∈ multiTable k, ¬ e.1 <+: tag) : ConstructsObject P k tag Outcome.undefined
  /-- Clause 8: the chosen function's call raised, and the exception leaves the call unchanged. -/
  | raised (c : Ctor) (s : Option (List Nat))
      (hchoice : Chosen k tag c s)
      (hanswer : P.call c s = Answer.raised) : ConstructsObject P k tag (Outcome.raised c s)
  /-- Clause 9: the call returned an object that is no generator; it is stored for the node and returned. -/
  | returned (c : Ctor) (s : Option (List Nat))
      (hchoice : Chosen k tag c s)
      (hanswer : P.call c s = Answer.returned) : ConstructsObject P k tag (Outcome.returned c s)
  /-- Clause 10: the call returned a generator whose first step raised; the exception leaves the call unchanged. -/
  | stepRaised (c : Ctor) (s : Option (List Nat))
      (hchoice : Chosen k tag c s)
      (hanswer : P.call c s = Answer.stepRaised) : ConstructsObject P k tag (Outcome.stepRaised c s)
  /-- Clause 11: the call returned a generator whose first step yielded; the generator is kept for later and the
      yielded object is stored for the node and returned. -/
  | deferred (c : Ctor) (s : Option (List Nat))
      (hchoice : Chosen k tag c s)
      (hanswer : P.call c s = Answer.yielded) : ConstructsObject P k tag (Outcome.deferred c s)

/-! ## The program, from the source's control flow (lines 79-115) -/

/-- Lines 79-80: the function stored at the tag in the exact table, if the tag is a key. -/
def lookupExact : List (List Nat × Ctor) → List Nat → Option Ctor
  | [], _ => none
  | (key, c) :: r, t => if key = t then some c else lookupExact r t

/-- Lines 82-86: the loop over the prefix table; the first prefix the tag starts with, its function and the rest
    of the tag after it. -/
def loopPrefix : List (List Nat × Ctor) → List Nat → Option (Ctor × List Nat)
  | [], _ => none
  | (p, c) :: r, t => if p.isPrefixOf t then some (c, t.drop p.length) else loopPrefix r t

/-- Lines 79-98: the function chosen and the suffix; none where the entry at None, `construct_undefined`, is
    the one called. -/
def choose (k : Cls) (tag : List Nat) : Option (Ctor × Option (List Nat)) :=
  match lookupExact (exactTable k) tag with
  | some c => some (c, none)
  | none =>
    match loopPrefix (multiTable k) tag with
    | some (c, s) => some (c, some s)
    | none => none

/-- Lines 99-115: what the call does with the chosen function's answer. -/
def readAnswer (c : Ctor) (s : Option (List Nat)) : Answer → Outcome
  | Answer.raised => Outcome.raised c s
  | Answer.returned => Outcome.returned c s
  | Answer.stepRaised => Outcome.stepRaised c s
  | Answer.yielded => Outcome.deferred c s

/-- The program: the choice, then the one call of the chosen function and its answer read. -/
def constructObject (P : Params) (k : Cls) (tag : List Nat) : Outcome :=
  match choose k tag with
  | none => Outcome.undefined
  | some (c, s) => readAnswer c s (P.call c s)

/-- The program over answers that may be absent: the same choice, and the parameter read once, only where the
    choice names a function. -/
def constructObjectAsked (Q : Asks) (k : Cls) (tag : List Nat) : Option Outcome :=
  match choose k tag with
  | none => some Outcome.undefined
  | some (c, s) =>
    match Q.call c s with
    | none => none
    | some a => some (readAnswer c s a)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  ∀ c s a, Q.call c s = some a → P.call c s = a

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { call := fun c s => some (P.call c s) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point: the class, the tag's code points, and the recorded rows of the one parameter. -/
def constructObjectRun (k : Cls) (tag : List Nat) (calls : List ((Ctor × Option (List Nat)) × Answer)) :
    Option Outcome :=
  constructObjectAsked { call := fun c s => ask calls (c, s) } k tag

/-- P gives each row's answer. -/
def Covers (calls : List ((Ctor × Option (List Nat)) × Answer)) (P : Params) : Prop :=
  ∀ c s a, ((c, s), a) ∈ calls → P.call c s = a

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The tag has at most 1024 code points, each below 1114112, the bound every code
    point of an interpreter text lies below. The class is not bounded. -/
def inDomain (_k : Cls) (tag : List Nat) : Bool :=
  decide (tag.length ≤ 1024) && tag.all (fun n => decide (n < 1114112))

/-! ## Lemmas on the lookups -/

theorem lookupExact_some (t : List (List Nat × Ctor)) (x : List Nat) (c : Ctor) :
    lookupExact t x = some c ↔ ∃ pre rest, t = pre ++ (x, c) :: rest ∧ ∀ e ∈ pre, e.1 ≠ x := by
  constructor
  · intro h
    induction t with
    | nil => simp [lookupExact] at h
    | cons e r ih =>
      obtain ⟨key, c'⟩ := e
      by_cases hk : key = x
      · subst hk
        simp [lookupExact] at h
        subst h
        exact ⟨[], r, by simp, by simp⟩
      · simp [lookupExact, hk] at h
        obtain ⟨pre, rest, h1, h2⟩ := ih h
        refine ⟨(key, c') :: pre, rest, by simp [h1], ?_⟩
        intro e he
        simp at he
        rcases he with he | he
        · subst he; exact hk
        · exact h2 e he
  · rintro ⟨pre, rest, h1, h2⟩
    subst h1
    induction pre with
    | nil => simp [lookupExact]
    | cons e r ih =>
      obtain ⟨key, c'⟩ := e
      have hk : key ≠ x := h2 (key, c') (by simp)
      simp only [List.cons_append, lookupExact, hk, ite_false]
      exact ih (fun e he => h2 e (by simp [he]))

theorem lookupExact_none (t : List (List Nat × Ctor)) (x : List Nat) :
    lookupExact t x = none ↔ ∀ e ∈ t, e.1 ≠ x := by
  induction t with
  | nil => simp [lookupExact]
  | cons e r ih =>
    obtain ⟨key, c'⟩ := e
    by_cases hk : key = x
    · simp [lookupExact, hk]
    · simp [lookupExact, hk, ih]

theorem loopPrefix_some (t : List (List Nat × Ctor)) (x : List Nat) (c : Ctor) (s : List Nat) :
    loopPrefix t x = some (c, s) ↔
      ∃ pre rest p, t = pre ++ (p, c) :: rest ∧ (∀ e ∈ pre, ¬ e.1 <+: x) ∧ p <+: x ∧ s = x.drop p.length := by
  constructor
  · intro h
    induction t with
    | nil => simp [loopPrefix] at h
    | cons e r ih =>
      obtain ⟨p, c'⟩ := e
      by_cases hp : p.isPrefixOf x = true
      · simp [loopPrefix, hp] at h
        obtain ⟨h1, h2⟩ := h
        subst h1; subst h2
        exact ⟨[], r, p, by simp, by simp, List.isPrefixOf_iff_prefix.mp hp, rfl⟩
      · simp [loopPrefix, hp] at h
        obtain ⟨pre, rest, q, h1, h2, h3, h4⟩ := ih h
        refine ⟨(p, c') :: pre, rest, q, by simp [h1], ?_, h3, h4⟩
        intro e he
        simp at he
        rcases he with he | he
        · subst he
          intro hq
          exact hp (List.isPrefixOf_iff_prefix.mpr hq)
        · exact h2 e he
  · rintro ⟨pre, rest, p, h1, h2, h3, h4⟩
    subst h1; subst h4
    induction pre with
    | nil =>
      have hp : p.isPrefixOf x = true := List.isPrefixOf_iff_prefix.mpr h3
      simp [loopPrefix, hp]
    | cons e r ih =>
      obtain ⟨q, c'⟩ := e
      have hq : ¬ q <+: x := h2 (q, c') (by simp)
      have hq' : q.isPrefixOf x = false := by
        cases hb : q.isPrefixOf x
        · rfl
        · exact absurd (List.isPrefixOf_iff_prefix.mp hb) hq
      simp only [List.cons_append, loopPrefix, hq', Bool.false_eq_true, ite_false]
      exact ih (fun e he => h2 e (by simp [he]))

theorem loopPrefix_none (t : List (List Nat × Ctor)) (x : List Nat) :
    loopPrefix t x = none ↔ ∀ e ∈ t, ¬ e.1 <+: x := by
  induction t with
  | nil => simp [loopPrefix]
  | cons e r ih =>
    obtain ⟨p, c'⟩ := e
    by_cases hp : p.isPrefixOf x = true
    · simp [loopPrefix, hp, List.isPrefixOf_iff_prefix.mp hp]
    · have hp' : ¬ p <+: x := fun h => hp (List.isPrefixOf_iff_prefix.mpr h)
      simp [loopPrefix, hp, hp', ih]

/-! ## The program's choice is the Prop's -/

theorem choose_some (k : Cls) (tag : List Nat) (c : Ctor) (s : Option (List Nat)) :
    choose k tag = some (c, s) ↔ Chosen k tag c s := by
  constructor
  · intro h
    unfold choose at h
    split at h
    · rename_i c' hx
      simp at h
      obtain ⟨h1, h2⟩ := h
      subst h1; subst h2
      obtain ⟨pre, rest, h1, h2⟩ := (lookupExact_some _ _ _).mp hx
      exact Chosen.byExact pre rest c' h1 h2
    · rename_i hx
      split at h
      · rename_i c' s' hp
        simp at h
        obtain ⟨h1, h2⟩ := h
        subst h1; subst h2
        obtain ⟨pre, rest, p, h1, h2, h3, h4⟩ := (loopPrefix_some _ _ _ _).mp hp
        subst h4
        exact Chosen.byPrefix pre rest p c' ((lookupExact_none _ _).mp hx) h1 h2 h3
      · simp at h
  · intro h
    cases h with
    | byExact pre rest c hsplit hfirst =>
      have hx : lookupExact (exactTable k) tag = some c := (lookupExact_some _ _ _).mpr ⟨pre, rest, hsplit, hfirst⟩
      simp [choose, hx]
    | byPrefix pre rest p c hnoexact hsplit hfirst hstarts =>
      have hx : lookupExact (exactTable k) tag = none := (lookupExact_none _ _).mpr hnoexact
      have hp : loopPrefix (multiTable k) tag = some (c, tag.drop p.length) :=
        (loopPrefix_some _ _ _ _).mpr ⟨pre, rest, p, hsplit, hfirst, hstarts, rfl⟩
      simp [choose, hx, hp]

theorem choose_none (k : Cls) (tag : List Nat) :
    choose k tag = none ↔ (∀ e ∈ exactTable k, e.1 ≠ tag) ∧ (∀ e ∈ multiTable k, ¬ e.1 <+: tag) := by
  rw [← lookupExact_none, ← loopPrefix_none]
  unfold choose
  constructor
  · intro h
    split at h
    · simp at h
    · rename_i hx
      split at h
      · simp at h
      · rename_i hp
        exact ⟨hx, hp⟩
  · rintro ⟨hx, hp⟩
    simp [hx, hp]

theorem readAnswer_ne_undefined (c : Ctor) (s : Option (List Nat)) (a : Answer) :
    readAnswer c s a ≠ Outcome.undefined := by
  cases a <;> simp [readAnswer]

theorem readAnswer_call (c : Ctor) (s : Option (List Nat)) (a : Answer) :
    (readAnswer c s a).call = some (c, s) := by
  cases a <;> rfl

variable (P : Params) (Q : Asks) (k : Cls) (tag : List Nat)

/-- The call an outcome of the program follows is the program's choice. -/
theorem constructObject_call : (constructObject P k tag).call = choose k tag := by
  unfold constructObject
  split
  · rename_i h; rw [h]; rfl
  · rename_i c s h; rw [h, readAnswer_call]

/-! ## The join -/

theorem constructObject_iff (o : Outcome) :
    constructObject P k tag = o ↔ ConstructsObject P k tag o := by
  constructor
  · intro h
    subst h
    unfold constructObject
    split
    · rename_i hc
      obtain ⟨h1, h2⟩ := (choose_none k tag).mp hc
      exact ConstructsObject.undefined h1 h2
    · rename_i c s hc
      have hch : Chosen k tag c s := (choose_some k tag c s).mp hc
      cases ha : P.call c s with
      | raised => exact ConstructsObject.raised c s hch ha
      | returned => exact ConstructsObject.returned c s hch ha
      | stepRaised => exact ConstructsObject.stepRaised c s hch ha
      | yielded => exact ConstructsObject.deferred c s hch ha
  · intro h
    cases h with
    | undefined h1 h2 =>
      have hc := (choose_none k tag).mpr ⟨h1, h2⟩
      simp [constructObject, hc]
    | raised c s hch ha =>
      have hc := (choose_some k tag c s).mpr hch
      simp [constructObject, hc, ha, readAnswer]
    | returned c s hch ha =>
      have hc := (choose_some k tag c s).mpr hch
      simp [constructObject, hc, ha, readAnswer]
    | stepRaised c s hch ha =>
      have hc := (choose_some k tag c s).mpr hch
      simp [constructObject, hc, ha, readAnswer]
    | deferred c s hch ha =>
      have hc := (choose_some k tag c s).mpr hch
      simp [constructObject, hc, ha, readAnswer]

/-! ## The interface for the conformance run -/

theorem constructObjectAsked_sound (o : Outcome) (h : constructObjectAsked Q k tag = some o)
    (hA : Agrees Q P) : constructObject P k tag = o := by
  unfold constructObjectAsked at h
  unfold constructObject
  split at h
  · simp at h
    exact h
  · rename_i c s _
    split at h
    · simp at h
    · rename_i a ha
      simp at h
      rw [hA c s a ha]
      exact h

theorem constructObjectAsked_total :
    constructObjectAsked P.asks k tag = some (constructObject P k tag) := by
  unfold constructObjectAsked constructObject
  split
  · rfl
  · rfl

-- a helper for constructObjectRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons e r ih =>
    obtain ⟨k', a'⟩ := e
    by_cases hk : k' = k
    · subst hk
      simp [ask] at h
      subst h
      simp
    · simp [ask, hk] at h
      exact List.mem_cons_of_mem _ (ih h)

theorem constructObjectRun_sound (calls : List ((Ctor × Option (List Nat)) × Answer)) (o : Outcome)
    (h : constructObjectRun k tag calls = some o) (hC : Covers calls P) : constructObject P k tag = o := by
  unfold constructObjectRun at h
  refine constructObjectAsked_sound P _ k tag o h ?_
  intro c s a ha
  exact hC c s a (ask_mem calls (c, s) a ha)

/-! ## Named theorems -/

theorem safe_undefined_iff :
    constructObject P Cls.safe tag = Outcome.undefined ↔ ∀ e ∈ exactTable Cls.safe, e.1 ≠ tag := by
  rw [constructObject_iff, ← (lookupExact_none _ _)]
  constructor
  · intro h
    cases h with
    | undefined h1 _ => exact (lookupExact_none _ _).mpr h1
  · intro h
    exact ConstructsObject.undefined ((lookupExact_none _ _).mp h) (by simp [multiTable])

theorem safe_calls_table (c : Ctor) (s : Option (List Nat))
    (h : (constructObject P Cls.safe tag).call = some (c, s)) : s = none ∧ (tag, c) ∈ exactTable Cls.safe := by
  rw [constructObject_call, choose_some] at h
  cases h with
  | byExact pre rest c hsplit _ =>
    refine ⟨rfl, ?_⟩
    rw [hsplit]
    simp
  | byPrefix pre rest p c _ hsplit _ _ =>
    simp [multiTable] at hsplit

theorem object_calls_wide (c : Ctor) (s : Option (List Nat))
    (h : (constructObject P k tag).call = some (c, s))
    (hc : c = Ctor.pythonModule ∨ c = Ctor.pythonObject ∨ c = Ctor.pythonObjectNew ∨ c = Ctor.pythonObjectApply) :
    k = Cls.wide := by
  rw [constructObject_call, choose_some] at h
  have hmem : c ∈ (exactTable k).map Prod.snd ∨ c ∈ (multiTable k).map Prod.snd := by
    cases h with
    | byExact pre rest c hsplit _ =>
      left
      rw [hsplit]
      simp
    | byPrefix pre rest p c _ hsplit _ _ =>
      right
      rw [hsplit]
      simp
  cases k with
  | wide => rfl
  | safe =>
    simp [exactTable, multiTable, safeExact] at hmem
    rcases hc with hc | hc | hc | hc <;> subst hc <;> simp at hmem
  | full =>
    simp [exactTable, multiTable, safeExact, fullExtra, fullMulti] at hmem
    rcases hc with hc | hc | hc | hc <;> subst hc <;> simp at hmem

theorem lookupExact_append (t u : List (List Nat × Ctor)) (x : List Nat) (c : Ctor)
    (h : lookupExact t x = some c) : lookupExact (t ++ u) x = some c := by
  obtain ⟨pre, rest, h1, h2⟩ := (lookupExact_some _ _ _).mp h
  exact (lookupExact_some _ _ _).mpr ⟨pre, rest ++ u, by simp [h1], h2⟩

theorem full_keeps_safe (P' : Params) (h : constructObject P Cls.safe tag ≠ Outcome.undefined)
    (hP : ∀ c s, (constructObject P Cls.safe tag).call = some (c, s) → P'.call c s = P.call c s) :
    constructObject P' Cls.full tag = constructObject P Cls.safe tag ∧
    constructObject P' Cls.wide tag = constructObject P Cls.safe tag := by
  cases hx : lookupExact safeExact tag with
  | none =>
    exfalso
    apply h
    exact (safe_undefined_iff P tag).mpr ((lookupExact_none _ _).mp hx)
  | some c =>
    have hsafe : choose Cls.safe tag = some (c, none) := by
      simp [choose, exactTable, hx]
    have hlong : lookupExact (safeExact ++ fullExtra) tag = some c := lookupExact_append _ _ _ _ hx
    have hfull : choose Cls.full tag = some (c, none) := by
      simp [choose, exactTable, hlong]
    have hwide : choose Cls.wide tag = some (c, none) := by
      simp [choose, exactTable, hlong]
    have hcall : P'.call c none = P.call c none :=
      hP c none (by rw [constructObject_call, hsafe])
    refine ⟨?_, ?_⟩
    · simp [constructObject, hfull, hsafe, hcall]
    · simp [constructObject, hwide, hsafe, hcall]

theorem undefined_asks_nothing (h : constructObject P k tag = Outcome.undefined) :
    constructObjectAsked Q k tag = some Outcome.undefined := by
  have hc : choose k tag = none := by
    unfold constructObject at h
    split at h
    · assumption
    · exact absurd h (readAnswer_ne_undefined _ _ _)
  simp [constructObjectAsked, hc]

-- stretch
theorem suffix_of_prefix (c : Ctor) (s : List Nat) (h : (constructObject P k tag).call = some (c, some s)) :
    ∃ p, (p, c) ∈ multiTable k ∧ tag = p ++ s := by
  rw [constructObject_call, choose_some] at h
  cases h with
  | byPrefix pre rest p c _ hsplit _ hstarts =>
    refine ⟨p, by rw [hsplit]; simp, ?_⟩
    obtain ⟨u, hu⟩ := hstarts
    subst hu
    simp

end Assure.PyyamlConstruct
