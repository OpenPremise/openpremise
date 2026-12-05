/-
M-AUTHLIB-JWS-ALG-GATE: Authlib's compact signature reader, the algorithm and key gate.

The surface is what `JsonWebSignature.deserialize_compact` (`authlib/jose/rfc7515/jws.py`) does once it has built
the object it will return: the call of `_prepare_algorithm_key` (the test that the header names an algorithm, the
registry test, the allow-list test or the deprecated flag, the key argument, the key preparation) and what is done
with the verifier's answer after it. Releases 1.9.1 and 1.7.2; the statement and its citations are in
`premises/nodes/M-AUTHLIB-JWS-ALG-GATE/`.

A text is the list of the code points of a `str`. A key and a prepared key are each a number that stands for an
object the model never looks inside. The registry's answer for a name, the answer of a callable key argument, the
key preparation and the verifier are parameters.
-/

namespace Assure.AuthlibJwsAlgGate

/-- The header's alg member, by its Python kind. -/
inductive AlgMember where
  | absent                   -- the header has no alg member
  | unhashable               -- the member is a list or a dict, which the interpreter cannot hash
  | text (name : List Nat)   -- the member is a str: its code points
  deriving Repr, DecidableEq

/-- The instance's allow-list, by its Python kind. -/
inductive AllowList where
  | unset                            -- None
  | list (names : List (List Nat))   -- a list whose elements are each a str, in its order
  | text (t : List Nat)              -- one str
  deriving Repr, DecidableEq

/-- The key argument, by what the interpreter's callable test answers for it. -/
inductive KeyArg where
  | callable          -- callable: the key is what its one call returns
  | value (k : Nat)   -- not callable: the argument itself is the key, number k
  deriving Repr, DecidableEq

/-- What the class's registry holds for a name. -/
inductive Registered where
  | absent                        -- the name is not a key of the registry
  | present (deprecated : Bool)   -- it is a key; the truth value of its algorithm's deprecated attribute
  deriving Repr, DecidableEq

/-- What the call of a callable key argument did. -/
inductive Resolved where
  | key (k : Nat)   -- it returned key number k
  | raised          -- it raised
  deriving Repr, DecidableEq

/-- What the algorithm's key preparation did. -/
inductive Prepared where
  | key (p : Nat)   -- it returned prepared key number p
  | raised          -- it raised
  deriving Repr, DecidableEq

/-- What the algorithm's verifier did. -/
inductive Verified where
  | truthy   -- it returned a value that is true
  | falsy    -- it returned a value that is false
  | raised   -- it raised
  deriving Repr, DecidableEq

/-- The parameters, each a total function. -/
structure Params where
  registry : List Nat → Registered       -- the registry's answer for a name
  resolve  : Resolved                    -- the one call of a callable key argument
  prepare  : List Nat → Nat → Prepared   -- the named algorithm's key preparation on a key
  verify   : List Nat → Nat → Verified   -- the named algorithm's verifier on a prepared key

/-- The parameters over answers that may be absent. -/
structure Asks where
  registry : List Nat → Option Registered
  resolve  : Option Resolved
  prepare  : List Nat → Nat → Option Prepared
  verify   : List Nat → Nat → Option Verified

/-- The outcome of the call, by the exit it takes. -/
inductive Outcome where
  | missingAlgorithm       -- clause 1
  | unhashableMember       -- clause 2
  | unsupportedAlgorithm   -- clauses 3, 4, 5 and 6
  | keyRaised              -- clause 7
  | prepareRaised          -- clause 8
  | verifyRaised           -- clause 9
  | badSignature           -- clause 10
  | accepted               -- clause 11
  deriving Repr, DecidableEq

/-- Clause 6's test as the interpreter runs it on two texts: a occurs in the list as a contiguous run. The
    empty text occurs in every text. -/
def occursIn (a : List Nat) : List Nat → Bool
  | [] => a.isEmpty
  | x :: t => a.isPrefixOf (x :: t) || occursIn a t

/-! ## The Prop, written from the statement's clauses -/

/-- Clauses 4, 5 and 6 passed: with no allow-list the flag is false (clause 4); with a list the name is an
    element (clause 5); with one text the name occurs in it as a contiguous run (clause 6). -/
def LetsThrough (allow : AllowList) (name : List Nat) (d : Bool) : Prop :=
  (allow = AllowList.unset ∧ d = false) ∨
  (∃ l, allow = AllowList.list l ∧ name ∈ l) ∨
  (∃ t, allow = AllowList.text t ∧ ∃ s u, t = s ++ name ++ u)

/-- Clause 7: the key in hand is the argument's own number when it is not callable, and the number the callable's
    one call returned when it is. -/
def KeyInHand (P : Params) (key : KeyArg) (k : Nat) : Prop :=
  (key = KeyArg.callable ∧ P.resolve = Resolved.key k) ∨ key = KeyArg.value k

/-- The behaviour, one case per exit, in the order of the clauses (clause 0). Each case carries its own test and
    the passing of every earlier one. -/
def Gates (P : Params) (alg : AlgMember) (allow : AllowList) (key : KeyArg) : Outcome → Prop := fun o =>
  -- clause 1: no alg member
  (alg = AlgMember.absent ∧ o = Outcome.missingAlgorithm) ∨
  -- clause 2: a member the interpreter cannot hash
  (alg = AlgMember.unhashable ∧ o = Outcome.unhashableMember) ∨
  -- clause 3: a text the registry does not hold
  (∃ name, alg = AlgMember.text name ∧ P.registry name = Registered.absent ∧
    o = Outcome.unsupportedAlgorithm) ∨
  -- clause 4: no allow-list, and the algorithm is marked deprecated
  (∃ name, alg = AlgMember.text name ∧ P.registry name = Registered.present true ∧ allow = AllowList.unset ∧
    o = Outcome.unsupportedAlgorithm) ∨
  -- clause 5: a list that does not hold the name
  (∃ name d l, alg = AlgMember.text name ∧ P.registry name = Registered.present d ∧ allow = AllowList.list l ∧
    name ∉ l ∧ o = Outcome.unsupportedAlgorithm) ∨
  -- clause 6: a text the name does not occur in
  (∃ name d t, alg = AlgMember.text name ∧ P.registry name = Registered.present d ∧ allow = AllowList.text t ∧
    (¬ ∃ s u, t = s ++ name ++ u) ∧ o = Outcome.unsupportedAlgorithm) ∨
  -- clause 7: the callable key argument raised
  (∃ name d, alg = AlgMember.text name ∧ P.registry name = Registered.present d ∧ LetsThrough allow name d ∧
    key = KeyArg.callable ∧ P.resolve = Resolved.raised ∧ o = Outcome.keyRaised) ∨
  -- clause 8: the key preparation raised on the key in hand
  (∃ name d k, alg = AlgMember.text name ∧ P.registry name = Registered.present d ∧ LetsThrough allow name d ∧
    KeyInHand P key k ∧ P.prepare name k = Prepared.raised ∧ o = Outcome.prepareRaised) ∨
  -- clause 9: the verifier raised on the prepared key
  (∃ name d k p, alg = AlgMember.text name ∧ P.registry name = Registered.present d ∧ LetsThrough allow name d ∧
    KeyInHand P key k ∧ P.prepare name k = Prepared.key p ∧ P.verify name p = Verified.raised ∧
    o = Outcome.verifyRaised) ∨
  -- clause 10: the verifier returned a value that is false
  (∃ name d k p, alg = AlgMember.text name ∧ P.registry name = Registered.present d ∧ LetsThrough allow name d ∧
    KeyInHand P key k ∧ P.prepare name k = Prepared.key p ∧ P.verify name p = Verified.falsy ∧
    o = Outcome.badSignature) ∨
  -- clause 11: the verifier returned a value that is true
  (∃ name d k p, alg = AlgMember.text name ∧ P.registry name = Registered.present d ∧ LetsThrough allow name d ∧
    KeyInHand P key k ∧ P.prepare name k = Prepared.key p ∧ P.verify name p = Verified.truthy ∧
    o = Outcome.accepted)

/-! ## The program, written from the source text's control flow -/

/-- The allow-list test of `_prepare_algorithm_key`: with None, true exactly when the algorithm's deprecated flag
    is false; otherwise the membership test of the list, or the substring test of one text. -/
def allowTest (allow : AllowList) (name : List Nat) (d : Bool) : Bool :=
  match allow with
  | AllowList.unset => !d
  | AllowList.list l => l.contains name
  | AllowList.text t => occursIn name t

/-- With a key in hand: the key preparation, then the verifier and what `deserialize_compact` does with its
    answer. -/
def gateKeyed (P : Params) (name : List Nat) (k : Nat) : Outcome :=
  match P.prepare name k with
  | Prepared.raised => Outcome.prepareRaised
  | Prepared.key p =>
    match P.verify name p with
    | Verified.raised => Outcome.verifyRaised
    | Verified.falsy => Outcome.badSignature
    | Verified.truthy => Outcome.accepted

/-- The key argument: called when it is callable, the key itself otherwise. -/
def gateKey (P : Params) (name : List Nat) (key : KeyArg) : Outcome :=
  match key with
  | KeyArg.callable =>
    match P.resolve with
    | Resolved.raised => Outcome.keyRaised
    | Resolved.key k => gateKeyed P name k
  | KeyArg.value k => gateKeyed P name k

/-- The gate: `_prepare_algorithm_key` and the last three lines of `deserialize_compact`, in their order. -/
def gate (P : Params) (alg : AlgMember) (allow : AllowList) (key : KeyArg) : Outcome :=
  match alg with
  | AlgMember.absent => Outcome.missingAlgorithm
  | AlgMember.unhashable => Outcome.unhashableMember
  | AlgMember.text name =>
    match P.registry name with
    | Registered.absent => Outcome.unsupportedAlgorithm
    | Registered.present d =>
      if allowTest allow name d then gateKey P name key else Outcome.unsupportedAlgorithm

/-! ## The program over answers that may be absent -/

/-- `gateKeyed` over answers that may be absent. -/
def gateKeyedAsked (Q : Asks) (name : List Nat) (k : Nat) : Option Outcome :=
  match Q.prepare name k with
  | none => none
  | some Prepared.raised => some Outcome.prepareRaised
  | some (Prepared.key p) =>
    match Q.verify name p with
    | none => none
    | some Verified.raised => some Outcome.verifyRaised
    | some Verified.falsy => some Outcome.badSignature
    | some Verified.truthy => some Outcome.accepted

/-- `gateKey` over answers that may be absent. -/
def gateKeyAsked (Q : Asks) (name : List Nat) (key : KeyArg) : Option Outcome :=
  match key with
  | KeyArg.callable =>
    match Q.resolve with
    | none => none
    | some Resolved.raised => some Outcome.keyRaised
    | some (Resolved.key k) => gateKeyedAsked Q name k
  | KeyArg.value k => gateKeyedAsked Q name k

/-- `gate` over answers that may be absent: the same reads in the same order, and no outcome without an answer. -/
def gateAsked (Q : Asks) (alg : AlgMember) (allow : AllowList) (key : KeyArg) : Option Outcome :=
  match alg with
  | AlgMember.absent => some Outcome.missingAlgorithm
  | AlgMember.unhashable => some Outcome.unhashableMember
  | AlgMember.text name =>
    match Q.registry name with
    | none => none
    | some Registered.absent => some Outcome.unsupportedAlgorithm
    | some (Registered.present d) =>
      if allowTest allow name d then gateKeyAsked Q name key else some Outcome.unsupportedAlgorithm

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ n a, Q.registry n = some a → P.registry n = a) ∧ (∀ a, Q.resolve = some a → P.resolve = a) ∧
  (∀ n k a, Q.prepare n k = some a → P.prepare n k = a) ∧ (∀ n p a, Q.verify n p = some a → P.verify n p = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { registry := fun n => some (P.registry n), resolve := some P.resolve,
    prepare := fun n k => some (P.prepare n k), verify := fun n p => some (P.verify n p) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point: the program over answers that may be absent, each parameter read from its table. -/
def gateRun (alg : AlgMember) (allow : AllowList) (key : KeyArg)
    (registry : List (List Nat × Registered)) (resolve : Option Resolved)
    (prepare : List ((List Nat × Nat) × Prepared)) (verify : List ((List Nat × Nat) × Verified)) :
    Option Outcome :=
  gateAsked { registry := ask registry, resolve := resolve, prepare := fun n k => ask prepare (n, k),
              verify := fun n p => ask verify (n, p) } alg allow key

/-- P gives each row's answer. -/
def Covers (registry : List (List Nat × Registered)) (resolve : Option Resolved)
    (prepare : List ((List Nat × Nat) × Prepared)) (verify : List ((List Nat × Nat) × Verified))
    (P : Params) : Prop :=
  (∀ n a, (n, a) ∈ registry → P.registry n = a) ∧ (∀ a, resolve = some a → P.resolve = a) ∧
  (∀ n k a, ((n, k), a) ∈ prepare → P.prepare n k = a) ∧ (∀ n p a, ((n, p), a) ∈ verify → P.verify n p = a)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. A member that is a text has at most 64 code points. An allow-list that is a list
    has at most 32 elements, each of at most 64 code points; one that is a text has at most 256 code points.
    Every code point is below 1114112. The key number of a key argument that is not callable is at most 15. An
    absent member, a member that cannot be hashed, an allow-list of None and a callable key argument are not
    bounded. -/
def inDomain (alg : AlgMember) (allow : AllowList) (key : KeyArg) : Bool :=
  (match alg with
   | AlgMember.absent => true
   | AlgMember.unhashable => true
   | AlgMember.text n => decide (n.length ≤ 64) && n.all (fun c => decide (c < 1114112))) &&
  (match allow with
   | AllowList.unset => true
   | AllowList.list l =>
     decide (l.length ≤ 32) && l.all (fun e => decide (e.length ≤ 64) && e.all (fun c => decide (c < 1114112)))
   | AllowList.text t => decide (t.length ≤ 256) && t.all (fun c => decide (c < 1114112))) &&
  (match key with
   | KeyArg.callable => true
   | KeyArg.value k => decide (k ≤ 15))

/-! ## Theorems -/

theorem occursIn_infix (a t : List Nat) : occursIn a t = true ↔ a <:+: t := by
  induction t with
  | nil => simp [occursIn]
  | cons x t ih => simp [occursIn, ih, List.infix_cons_iff]

theorem occursIn_iff (a t : List Nat) : occursIn a t = true ↔ ∃ s u, t = s ++ a ++ u := by
  rw [occursIn_infix]
  constructor
  · intro ⟨s, u, h⟩
    exact ⟨s, u, h.symm⟩
  · intro ⟨s, u, h⟩
    exact ⟨s, u, h.symm⟩

theorem letsThrough_iff (allow : AllowList) (name : List Nat) (d : Bool) :
    allowTest allow name d = true ↔ LetsThrough allow name d := by
  cases allow with
  | unset => simp [allowTest, LetsThrough]
  | list l => simp [allowTest, LetsThrough]
  | text t => simp [allowTest, LetsThrough, occursIn_iff]

theorem gates_of_gate (P : Params) (alg : AlgMember) (allow : AllowList) (key : KeyArg) :
    Gates P alg allow key (gate P alg allow key) := by
  cases alg with
  | absent => exact Or.inl ⟨rfl, rfl⟩
  | unhashable => exact Or.inr (Or.inl ⟨rfl, rfl⟩)
  | text name =>
    cases hr : P.registry name with
    | absent => exact Or.inr (Or.inr (Or.inl ⟨name, rfl, hr, by simp [gate, hr]⟩))
    | present d =>
      cases ha : allowTest allow name d with
      | false =>
        have hg : gate P (AlgMember.text name) allow key = Outcome.unsupportedAlgorithm := by
          simp [gate, hr, ha]
        rw [hg]
        cases allow with
        | unset =>
          have hd : d = true := by simpa [allowTest] using ha
          subst hd
          exact Or.inr (Or.inr (Or.inr (Or.inl ⟨name, rfl, hr, rfl, rfl⟩)))
        | list l =>
          have hl : name ∉ l := by simpa [allowTest] using ha
          exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inl ⟨name, d, l, rfl, hr, rfl, hl, rfl⟩))))
        | text t =>
          have ht : ¬ ∃ s u, t = s ++ name ++ u := by
            intro hx
            have := (occursIn_iff name t).2 hx
            simp [allowTest, this] at ha
          exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inl ⟨name, d, t, rfl, hr, rfl, ht, rfl⟩)))))
      | true =>
        have hl : LetsThrough allow name d := (letsThrough_iff allow name d).1 ha
        have hg : gate P (AlgMember.text name) allow key = gateKey P name key := by
          simp [gate, hr, ha]
        rw [hg]
        have keyed : ∀ k, KeyInHand P key k → gateKey P name key = gateKeyed P name k →
            Gates P (AlgMember.text name) allow key (gateKey P name key) := by
          intro k hk hkey
          rw [hkey]
          cases hp : P.prepare name k with
          | raised =>
            have : gateKeyed P name k = Outcome.prepareRaised := by simp [gateKeyed, hp]
            rw [this]
            exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr
              (Or.inl ⟨name, d, k, rfl, hr, hl, hk, hp, rfl⟩)))))))
          | key p =>
            cases hv : P.verify name p with
            | raised =>
              have : gateKeyed P name k = Outcome.verifyRaised := by simp [gateKeyed, hp, hv]
              rw [this]
              exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr
                (Or.inl ⟨name, d, k, p, rfl, hr, hl, hk, hp, hv, rfl⟩))))))))
            | falsy =>
              have : gateKeyed P name k = Outcome.badSignature := by simp [gateKeyed, hp, hv]
              rw [this]
              exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr
                (Or.inl ⟨name, d, k, p, rfl, hr, hl, hk, hp, hv, rfl⟩)))))))))
            | truthy =>
              have : gateKeyed P name k = Outcome.accepted := by simp [gateKeyed, hp, hv]
              rw [this]
              exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr
                (Or.inr ⟨name, d, k, p, rfl, hr, hl, hk, hp, hv, rfl⟩)))))))))
        cases key with
        | callable =>
          cases hres : P.resolve with
          | raised =>
            have : gateKey P name KeyArg.callable = Outcome.keyRaised := by simp [gateKey, hres]
            rw [this]
            exact Or.inr (Or.inr (Or.inr (Or.inr (Or.inr (Or.inr
              (Or.inl ⟨name, d, rfl, hr, hl, rfl, hres, rfl⟩))))))
          | key k => exact keyed k (Or.inl ⟨rfl, hres⟩) (by simp [gateKey, hres])
        | value k => exact keyed k (Or.inr rfl) (by simp [gateKey])

theorem gate_of_gates (P : Params) (alg : AlgMember) (allow : AllowList) (key : KeyArg) (o : Outcome)
    (h : Gates P alg allow key o) : gate P alg allow key = o := by
  have keyed : ∀ name k, KeyInHand P key k → gateKey P name key = gateKeyed P name k := by
    intro name k hk
    rcases hk with ⟨rfl, hres⟩ | rfl
    · simp [gateKey, hres]
    · simp [gateKey]
  rcases h with ⟨rfl, rfl⟩ | ⟨rfl, rfl⟩ | ⟨name, rfl, hr, rfl⟩ | ⟨name, rfl, hr, rfl, rfl⟩ |
      ⟨name, d, l, rfl, hr, rfl, hl, rfl⟩ | ⟨name, d, t, rfl, hr, rfl, ht, rfl⟩ |
      ⟨name, d, rfl, hr, hl, rfl, hres, rfl⟩ | ⟨name, d, k, rfl, hr, hl, hk, hp, rfl⟩ |
      ⟨name, d, k, p, rfl, hr, hl, hk, hp, hv, rfl⟩ | ⟨name, d, k, p, rfl, hr, hl, hk, hp, hv, rfl⟩ |
      ⟨name, d, k, p, rfl, hr, hl, hk, hp, hv, rfl⟩
  · rfl
  · rfl
  · simp [gate, hr]
  · simp [gate, hr, allowTest]
  · simp [gate, hr, allowTest, hl]
  · have ha : occursIn name t = false := by
      cases hx : occursIn name t with
      | false => rfl
      | true => exact absurd ((occursIn_iff name t).1 hx) ht
    simp [gate, hr, allowTest, ha]
  · have ha := (letsThrough_iff allow name d).2 hl
    simp [gate, hr, ha, gateKey, hres]
  · have ha := (letsThrough_iff allow name d).2 hl
    simp [gate, hr, ha, keyed name k hk, gateKeyed, hp]
  · have ha := (letsThrough_iff allow name d).2 hl
    simp [gate, hr, ha, keyed name k hk, gateKeyed, hp, hv]
  · have ha := (letsThrough_iff allow name d).2 hl
    simp [gate, hr, ha, keyed name k hk, gateKeyed, hp, hv]
  · have ha := (letsThrough_iff allow name d).2 hl
    simp [gate, hr, ha, keyed name k hk, gateKeyed, hp, hv]

variable (P : Params) (Q : Asks) (alg : AlgMember) (allow : AllowList) (key : KeyArg)

/-- The join: the program computes the Prop, on every input and every parameters. -/
theorem gate_iff (o : Outcome) : gate P alg allow key = o ↔ Gates P alg allow key o := by
  constructor
  · intro h
    subst h
    exact gates_of_gate P alg allow key
  · exact gate_of_gates P alg allow key o

theorem gateKeyedAsked_sound (name : List Nat) (k : Nat) (o : Outcome)
    (h : gateKeyedAsked Q name k = some o) (hA : Agrees Q P) : gateKeyed P name k = o := by
  cases hq : Q.prepare name k with
  | none => simp [gateKeyedAsked, hq] at h
  | some a =>
    have hp := hA.2.2.1 _ _ _ hq
    cases a with
    | raised => simp [gateKeyedAsked, hq] at h; simp [gateKeyed, hp, h]
    | key p =>
      cases hw : Q.verify name p with
      | none => simp [gateKeyedAsked, hq, hw] at h
      | some b =>
        have hv := hA.2.2.2 _ _ _ hw
        cases b <;> simp [gateKeyedAsked, hq, hw] at h <;> simp [gateKeyed, hp, hv, h]

theorem gateKeyAsked_sound (name : List Nat) (o : Outcome)
    (h : gateKeyAsked Q name key = some o) (hA : Agrees Q P) : gateKey P name key = o := by
  cases key with
  | callable =>
    cases hq : Q.resolve with
    | none => simp [gateKeyAsked, hq] at h
    | some a =>
      have hres := hA.2.1 _ hq
      cases a with
      | raised => simp [gateKeyAsked, hq] at h; simp [gateKey, hres, h]
      | key k =>
        simp only [gateKeyAsked, hq] at h
        simp only [gateKey, hres]
        exact gateKeyedAsked_sound P Q name k o h hA
  | value k =>
    simp only [gateKeyAsked] at h
    simp only [gateKey]
    exact gateKeyedAsked_sound P Q name k o h hA

theorem gateAsked_sound (o : Outcome) (h : gateAsked Q alg allow key = some o)
    (hA : Agrees Q P) : gate P alg allow key = o := by
  cases alg with
  | absent => simp [gateAsked] at h; simp [gate, h]
  | unhashable => simp [gateAsked] at h; simp [gate, h]
  | text name =>
    cases hq : Q.registry name with
    | none => simp [gateAsked, hq] at h
    | some a =>
      have hr := hA.1 _ _ hq
      cases a with
      | absent => simp [gateAsked, hq] at h; simp [gate, hr, h]
      | present d =>
        cases ha : allowTest allow name d with
        | false => simp [gateAsked, hq, ha] at h; simp [gate, hr, ha, h]
        | true =>
          simp only [gateAsked, hq, ha, ite_true] at h
          simp only [gate, hr, ha, ite_true]
          exact gateKeyAsked_sound P Q key name o h hA

theorem gateKeyedAsked_total (name : List Nat) (k : Nat) :
    gateKeyedAsked P.asks name k = some (gateKeyed P name k) := by
  cases hp : P.prepare name k with
  | raised => simp [gateKeyedAsked, gateKeyed, Params.asks, hp]
  | key p => cases hv : P.verify name p <;> simp [gateKeyedAsked, gateKeyed, Params.asks, hp, hv]

theorem gateKeyAsked_total (name : List Nat) :
    gateKeyAsked P.asks name key = some (gateKey P name key) := by
  cases key with
  | callable =>
    have hk := gateKeyedAsked_total P name
    simp only [gateKeyAsked, gateKey, Params.asks] at hk ⊢
    cases P.resolve with
    | raised => rfl
    | key k => exact hk k
  | value k => exact gateKeyedAsked_total P name k

theorem gateAsked_total :
    gateAsked P.asks alg allow key = some (gate P alg allow key) := by
  cases alg with
  | absent => rfl
  | unhashable => rfl
  | text name =>
    have hk := gateKeyAsked_total P key name
    simp only [gateAsked, gate, Params.asks] at hk ⊢
    cases hr : P.registry name with
    | absent => simp
    | present d =>
      cases ha : allowTest allow name d with
      | false => simp [ha]
      | true => simpa [ha] using hk

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    simp only [ask] at h
    split at h
    · simp_all
    · exact List.mem_cons_of_mem _ (ih h)

theorem gateRun_sound (registry : List (List Nat × Registered)) (resolve : Option Resolved)
    (prepare : List ((List Nat × Nat) × Prepared)) (verify : List ((List Nat × Nat) × Verified))
    (o : Outcome) (h : gateRun alg allow key registry resolve prepare verify = some o)
    (hC : Covers registry resolve prepare verify P) : gate P alg allow key = o := by
  apply gateAsked_sound P _ alg allow key o h
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro n a hq
    exact hC.1 n a (ask_mem registry n a hq)
  · intro a hq
    exact hC.2.1 a hq
  · intro n k a hq
    exact hC.2.2.1 n k a (ask_mem prepare (n, k) a hq)
  · intro n p a hq
    exact hC.2.2.2 n p a (ask_mem verify (n, p) a hq)

theorem no_name_asks_nothing :
    gateAsked Q AlgMember.absent allow key = some Outcome.missingAlgorithm ∧
    gateAsked Q AlgMember.unhashable allow key = some Outcome.unhashableMember := by
  constructor
  · simp [gateAsked]
  · simp [gateAsked]

theorem value_key_asks_no_callable (k : Nat) (r : Option Resolved) :
    gateAsked { registry := Q.registry, resolve := r, prepare := Q.prepare, verify := Q.verify } alg allow
      (KeyArg.value k) = gateAsked Q alg allow (KeyArg.value k) := by
  cases alg with
  | absent => rfl
  | unhashable => rfl
  | text name =>
    simp only [gateAsked, gateKeyAsked, gateKeyedAsked]

theorem gateKey_not_refused (name : List Nat) :
    gateKey P name key ≠ Outcome.missingAlgorithm ∧ gateKey P name key ≠ Outcome.unhashableMember ∧
    gateKey P name key ≠ Outcome.unsupportedAlgorithm := by
  have keyed : ∀ k, gateKeyed P name k ≠ Outcome.missingAlgorithm ∧
      gateKeyed P name k ≠ Outcome.unhashableMember ∧ gateKeyed P name k ≠ Outcome.unsupportedAlgorithm := by
    intro k
    cases hp : P.prepare name k with
    | raised => simp [gateKeyed, hp]
    | key p => cases hv : P.verify name p <;> simp [gateKeyed, hp, hv]
  cases key with
  | callable =>
    cases hres : P.resolve with
    | raised => simp [gateKey, hres]
    | key k => simpa [gateKey, hres] using keyed k
  | value k => simpa [gateKey] using keyed k

theorem refused_asks_no_key (o : Outcome)
    (ho : o = Outcome.missingAlgorithm ∨ o = Outcome.unhashableMember ∨ o = Outcome.unsupportedAlgorithm)
    (h : gate P alg allow key = o) :
    gateAsked { registry := fun n => some (P.registry n), resolve := none, prepare := fun _ _ => none,
                verify := fun _ _ => none } alg allow key = some o := by
  cases alg with
  | absent => simp [gate] at h; simp [gateAsked, h]
  | unhashable => simp [gate] at h; simp [gateAsked, h]
  | text name =>
    cases hr : P.registry name with
    | absent => simp [gate, hr] at h; simp [gateAsked, hr, h]
    | present d =>
      cases ha : allowTest allow name d with
      | false => simp [gate, hr, ha] at h; simp [gateAsked, hr, ha, h]
      | true =>
        simp [gate, hr, ha] at h
        have hn := gateKey_not_refused P key name
        rw [h] at hn
        rcases ho with rfl | rfl | rfl
        · exact absurd rfl hn.1
        · exact absurd rfl hn.2.1
        · exact absurd rfl hn.2.2

theorem allowTest_iff (name : List Nat) (d : Bool) :
    allowTest allow name d = true ↔
    ((allow = AllowList.unset → d = false) ∧ (∀ l, allow = AllowList.list l → name ∈ l) ∧
      (∀ t, allow = AllowList.text t → ∃ s u, t = s ++ name ++ u)) := by
  cases allow with
  | unset => simp [allowTest]
  | list l => simp [allowTest]
  | text t => simp [allowTest, occursIn_iff]

theorem gateKey_accepted (name : List Nat) :
    gateKey P name key = Outcome.accepted ↔
    ∃ k p, ((key = KeyArg.callable ∧ P.resolve = Resolved.key k) ∨ key = KeyArg.value k) ∧
      P.prepare name k = Prepared.key p ∧ P.verify name p = Verified.truthy := by
  have keyed : ∀ k, gateKeyed P name k = Outcome.accepted ↔
      ∃ p, P.prepare name k = Prepared.key p ∧ P.verify name p = Verified.truthy := by
    intro k
    cases hp : P.prepare name k with
    | raised => simp [gateKeyed, hp]
    | key p => cases hv : P.verify name p <;> simp [gateKeyed, hp, hv]
  cases key with
  | callable =>
    cases hres : P.resolve with
    | raised => simp [gateKey, hres]
    | key k0 =>
      have e : gateKey P name KeyArg.callable = gateKeyed P name k0 := by simp [gateKey, hres]
      rw [e, keyed]
      constructor
      · intro ⟨p, hp, hv⟩
        exact ⟨k0, p, Or.inl ⟨rfl, rfl⟩, hp, hv⟩
      · intro ⟨k, p, hk, hp, hv⟩
        rcases hk with ⟨_, hk⟩ | hk
        · cases hk
          exact ⟨p, hp, hv⟩
        · cases hk
  | value k0 =>
    have e : gateKey P name (KeyArg.value k0) = gateKeyed P name k0 := rfl
    rw [e, keyed]
    constructor
    · intro ⟨p, hp, hv⟩
      exact ⟨k0, p, Or.inr rfl, hp, hv⟩
    · intro ⟨k, p, hk, hp, hv⟩
      rcases hk with ⟨hk, _⟩ | hk
      · cases hk
      · cases hk
        exact ⟨p, hp, hv⟩

theorem accepted_iff :
    gate P alg allow key = Outcome.accepted ↔
    ∃ name d k p, alg = AlgMember.text name ∧ P.registry name = Registered.present d ∧
      (allow = AllowList.unset → d = false) ∧ (∀ l, allow = AllowList.list l → name ∈ l) ∧
      (∀ t, allow = AllowList.text t → ∃ s u, t = s ++ name ++ u) ∧
      ((key = KeyArg.callable ∧ P.resolve = Resolved.key k) ∨ key = KeyArg.value k) ∧
      P.prepare name k = Prepared.key p ∧ P.verify name p = Verified.truthy := by
  constructor
  · intro h
    cases alg with
    | absent => simp [gate] at h
    | unhashable => simp [gate] at h
    | text name =>
      cases hr : P.registry name with
      | absent => simp [gate, hr] at h
      | present d =>
        cases ha : allowTest allow name d with
        | false => simp [gate, hr, ha] at h
        | true =>
          simp [gate, hr, ha] at h
          obtain ⟨h1, h2, h3⟩ := (allowTest_iff allow name d).1 ha
          obtain ⟨k, p, hk, hp, hv⟩ := (gateKey_accepted P key name).1 h
          exact ⟨name, d, k, p, rfl, hr, h1, h2, h3, hk, hp, hv⟩
  · intro ⟨name, d, k, p, halg, hr, h1, h2, h3, hk, hp, hv⟩
    subst halg
    have ha := (allowTest_iff allow name d).2 ⟨h1, h2, h3⟩
    simp only [gate, hr, ha, ite_true]
    exact (gateKey_accepted P key name).2 ⟨k, p, hk, hp, hv⟩

theorem refused_whatever_key :
    (alg = AlgMember.absent → gate P alg allow key = Outcome.missingAlgorithm) ∧
    (alg = AlgMember.unhashable → gate P alg allow key = Outcome.unhashableMember) ∧
    (∀ name, alg = AlgMember.text name → P.registry name = Registered.absent →
      gate P alg allow key = Outcome.unsupportedAlgorithm) ∧
    (∀ name d, alg = AlgMember.text name → P.registry name = Registered.present d →
      ((allow = AllowList.unset ∧ d = true) ∨ (∃ l, allow = AllowList.list l ∧ ¬ name ∈ l) ∨
       (∃ t, allow = AllowList.text t ∧ ¬ ∃ s u, t = s ++ name ++ u)) →
      gate P alg allow key = Outcome.unsupportedAlgorithm) := by
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro h
    subst h
    rfl
  · intro h
    subst h
    rfl
  · intro name h hr
    subst h
    simp [gate, hr]
  · intro name d h hr hx
    subst h
    have ha : allowTest allow name d = false := by
      cases hb : allowTest allow name d with
      | false => rfl
      | true =>
        obtain ⟨h1, h2, h3⟩ := (allowTest_iff allow name d).1 hb
        rcases hx with ⟨hu, hd⟩ | ⟨l, hl, hn⟩ | ⟨t, ht, hn⟩
        · exact absurd (h1 hu) (by simp [hd])
        · exact absurd (h2 l hl) hn
        · exact absurd (h3 t ht) hn
    simp [gate, hr, ha]

theorem list_accepted_mem (l : List (List Nat))
    (h : gate P alg (AllowList.list l) key = Outcome.accepted) :
    ∃ name, alg = AlgMember.text name ∧ name ∈ l := by
  obtain ⟨name, _, _, _, halg, _, _, h2, _⟩ := (accepted_iff P alg (AllowList.list l) key).1 h
  exact ⟨name, halg, h2 l rfl⟩

theorem text_accepted_occurs (t : List Nat)
    (h : gate P alg (AllowList.text t) key = Outcome.accepted) :
    ∃ name s u, alg = AlgMember.text name ∧ t = s ++ name ++ u := by
  obtain ⟨name, _, _, _, halg, _, _, _, h3, _⟩ := (accepted_iff P alg (AllowList.text t) key).1 h
  obtain ⟨s, u, hs⟩ := h3 t rfl
  exact ⟨name, s, u, halg, hs⟩

theorem key_raised_asks_no_more (h : gate P alg allow key = Outcome.keyRaised) :
    gateAsked { registry := fun n => some (P.registry n), resolve := some P.resolve, prepare := fun _ _ => none,
                verify := fun _ _ => none } alg allow key = some Outcome.keyRaised := by
  have keyed : ∀ name k, gateKeyed P name k ≠ Outcome.keyRaised := by
    intro name k
    cases hp : P.prepare name k with
    | raised => simp [gateKeyed, hp]
    | key p => cases hv : P.verify name p <;> simp [gateKeyed, hp, hv]
  cases alg with
  | absent => simp [gate] at h
  | unhashable => simp [gate] at h
  | text name =>
    cases hr : P.registry name with
    | absent => simp [gate, hr] at h
    | present d =>
      cases ha : allowTest allow name d with
      | false => simp [gate, hr, ha] at h
      | true =>
        simp [gate, hr, ha] at h
        cases key with
        | value k => exact absurd h (by simpa [gateKey] using keyed name k)
        | callable =>
          cases hres : P.resolve with
          | raised => simp [gateAsked, gateKeyAsked, hr, ha]
          | key k => exact absurd h (by simpa [gateKey, hres] using keyed name k)

theorem prepare_raised_asks_no_verifier (h : gate P alg allow key = Outcome.prepareRaised) :
    gateAsked { registry := fun n => some (P.registry n), resolve := some P.resolve,
                prepare := fun n k => some (P.prepare n k), verify := fun _ _ => none } alg allow key =
      some Outcome.prepareRaised := by
  have keyed : ∀ name k, gateKeyed P name k = Outcome.prepareRaised →
      gateKeyedAsked { registry := fun n => some (P.registry n), resolve := some P.resolve,
                       prepare := fun n k => some (P.prepare n k), verify := fun _ _ => none } name k =
        some Outcome.prepareRaised := by
    intro name k hk
    cases hp : P.prepare name k with
    | raised => simp [gateKeyedAsked, hp]
    | key p => cases hv : P.verify name p <;> simp [gateKeyed, hp, hv] at hk
  cases alg with
  | absent => simp [gate] at h
  | unhashable => simp [gate] at h
  | text name =>
    cases hr : P.registry name with
    | absent => simp [gate, hr] at h
    | present d =>
      cases ha : allowTest allow name d with
      | false => simp [gate, hr, ha] at h
      | true =>
        simp [gate, hr, ha] at h
        cases key with
        | value k =>
          simp only [gateAsked, gateKeyAsked, hr, ha, ite_true]
          exact keyed name k (by simpa [gateKey] using h)
        | callable =>
          cases hres : P.resolve with
          | raised => simp [gateKey, hres] at h
          | key k =>
            simp only [gateAsked, gateKeyAsked, hr, ha, ite_true]
            exact keyed name k (by simpa [gateKey, hres] using h)

theorem allow_list_accepts (name : List Nat) (d : Bool) (k p : Nat)
    (hr : P.registry name = Registered.present d)
    (hl : (∃ l, allow = AllowList.list l ∧ name ∈ l) ∨ (∃ s u, allow = AllowList.text (s ++ name ++ u)))
    (hk : (key = KeyArg.callable ∧ P.resolve = Resolved.key k) ∨ key = KeyArg.value k)
    (hp : P.prepare name k = Prepared.key p) (hv : P.verify name p = Verified.truthy) :
    gate P (AlgMember.text name) allow key = Outcome.accepted := by
  apply (accepted_iff P (AlgMember.text name) allow key).2
  refine ⟨name, d, k, p, rfl, hr, ?_, ?_, ?_, hk, hp, hv⟩
  · intro hu
    rcases hl with ⟨l, hl, _⟩ | ⟨s, u, ht⟩
    · rw [hu] at hl; cases hl
    · rw [hu] at ht; cases ht
  · intro l hl'
    rcases hl with ⟨l', hl, hm⟩ | ⟨s, u, ht⟩
    · rw [hl'] at hl; cases hl; exact hm
    · rw [hl'] at ht; cases ht
  · intro t ht'
    rcases hl with ⟨l, hl, _⟩ | ⟨s, u, ht⟩
    · rw [ht'] at hl; cases hl
    · rw [ht'] at ht; cases ht; exact ⟨s, u, rfl⟩

end Assure.AuthlibJwsAlgGate
