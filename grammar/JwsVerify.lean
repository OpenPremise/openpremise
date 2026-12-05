/-
M-JWS-VERIFY: the function the npm package jws exports as verify, which is its function jwsVerify of
lib/verify-stream.js, from its three arguments to the verifier of the other package (jwa). A text is the list of
its UTF-16 code units; the full stop is the code unit 46. The key is a natural, an index that names a key inside
one case only. The lookup of the other package and the verifier it returns are parameters.
-/

namespace Assure.JwsVerify

/-- The algorithm argument, by its JavaScript kind. -/
inductive AlgArg where
  | falsy                    -- a falsy value that is not a text: undefined, null, false, 0, -0, NaN or 0n
  | text (name : List Nat)   -- a text, by its code units; the empty text is falsy too
  deriving Repr, DecidableEq

/-- What the other package's lookup did for an algorithm text. -/
inductive Lookup where
  | found   -- it returned an object whose verify member is a function: the verifier
  | threw   -- it threw
  deriving Repr, DecidableEq

/-- The two parameters: the lookup on the algorithm text, and the verifier's true or false for the algorithm
    text, the secured input, the signature or its absence and the key's index (none when it threw). -/
structure Params where
  lookup   : List Nat → Lookup
  verifier : List Nat → List Nat → Option (List Nat) → Nat → Option Bool

/-- The same two parameters over answers that may be absent. -/
structure Asks where
  lookup   : List Nat → Option Lookup
  verifier : List Nat → List Nat → Option (List Nat) → Nat → Option (Option Bool)

/-- What the call does. -/
inductive Outcome where
  | missingAlgorithm          -- clause 1: the Error with the code MISSING_ALGORITHM
  | lookupThrew               -- clause 5: what the lookup threw
  | verifierThrew             -- clause 6: what the verifier threw
  | returned (valid : Bool)   -- clause 7: the verifier's true or false
  deriving Repr, DecidableEq

/-! ## The two predicates of the cuts -/

/-- Clause 3. g is the signature of the text t: none where t holds fewer than two full stops, and otherwise the
    third of the parts t is cut into at its full stops. -/
def IsSignaturePart (t : List Nat) (g : Option (List Nat)) : Prop :=
  (t.count 46 < 2 ∧ g = none) ∨
  (∃ a b c r, t = a ++ 46 :: (b ++ 46 :: (c ++ r)) ∧ 46 ∉ a ∧ 46 ∉ b ∧ 46 ∉ c ∧
    (r = [] ∨ ∃ r', r = 46 :: r') ∧ g = some c)

/-- Clause 4. s is the secured input of the text t: t itself where it holds fewer than two full stops, and
    otherwise the text before its second full stop. -/
def IsSecuredInput (t s : List Nat) : Prop :=
  (t.count 46 < 2 ∧ s = t) ∨
  (∃ a b r, t = a ++ 46 :: (b ++ 46 :: r) ∧ 46 ∉ a ∧ 46 ∉ b ∧ s = a ++ 46 :: b)

/-! ## The program -/

/-- The cut of a text at every full stop, as split with one argument computes it: the parts, which may be empty,
    in order. One pass over the code units. -/
def splitStops : List Nat → List (List Nat)
  | [] => [[]]
  | c :: cs =>
    if c = 46 then [] :: splitStops cs
    else
      match splitStops cs with
      | [] => [[c]]
      | p :: ps => (c :: p) :: ps

/-- The parts joined by one full stop each, as join with a full stop computes it. -/
def joinStops : List (List Nat) → List Nat
  | [] => []
  | [p] => p
  | p :: q :: ps => p ++ 46 :: joinStops (q :: ps)

/-- Line 31: the part at index 2 of the cut, or nothing where the cut has fewer than three parts. -/
def signaturePart (t : List Nat) : Option (List Nat) :=
  match splitStops t with
  | _ :: _ :: c :: _ => some c
  | _ => none

/-- Line 27: the first two parts of the cut (split with the limit 2), joined by a full stop. -/
def securedInput (t : List Nat) : List Nat :=
  joinStops ((splitStops t).take 2)

/-- jwsVerify, lines 45-54 in their order: the truth test of the algorithm, the conversion (a text is returned as
    it is), the signature, the secured input, the lookup and the verifier's call. -/
def verify (P : Params) (alg : AlgArg) (value : List Nat) (key : Nat) : Outcome :=
  match alg with
  | AlgArg.falsy => Outcome.missingAlgorithm
  | AlgArg.text [] => Outcome.missingAlgorithm
  | AlgArg.text (c :: cs) =>
    let signature := signaturePart value
    let secured := securedInput value
    match P.lookup (c :: cs) with
    | Lookup.threw => Outcome.lookupThrew
    | Lookup.found =>
      match P.verifier (c :: cs) secured signature key with
      | none => Outcome.verifierThrew
      | some b => Outcome.returned b

/-! ## The Prop -/

/-- Clause 0. The call verify(value, algorithm, key) of the function the package exports as verify, which is
    jwsVerify. value is a text, the list of its UTF-16 code units, the full stop being 46; alg is a text or a
    falsy value that is not a text; key is any value, named by an index and never inspected. The lookup and the
    verifier are the parameters P, taken as given; the lookup, where it returns, returns an object whose verify
    member is a function. One case per exit, in the order the call runs them, each with the passing of every
    earlier test. -/
def Verifies (P : Params) (alg : AlgArg) (value : List Nat) (key : Nat) : Outcome → Prop := fun o =>
  -- clause 1: a falsy algorithm, of which among texts only the empty one, gives the guard's Error
  ((alg = AlgArg.falsy ∨ alg = AlgArg.text []) ∧ o = Outcome.missingAlgorithm) ∨
  -- clause 5: the lookup, asked with the argument's own text, threw
  (∃ name, alg = AlgArg.text name ∧ name ≠ [] ∧
    -- clause 8: the question names the argument's text and nothing read from value
    P.lookup name = Lookup.threw ∧ o = Outcome.lookupThrew) ∨
  -- clause 6: the lookup returned, and the verifier threw on the secured input, the signature and the key
  (∃ name g s, alg = AlgArg.text name ∧ name ≠ [] ∧ P.lookup name = Lookup.found ∧
    -- clause 2: value is the text that is cut, as it stands
    IsSignaturePart value g ∧ IsSecuredInput value s ∧
    -- clause 8: the verifier's question names the argument's text
    P.verifier name s g key = none ∧ o = Outcome.verifierThrew) ∨
  -- clause 7: the lookup returned, and the verifier's true or false is returned with no conversion
  (∃ name g s b, alg = AlgArg.text name ∧ name ≠ [] ∧ P.lookup name = Lookup.found ∧
    IsSignaturePart value g ∧ IsSecuredInput value s ∧
    -- clause 8: the verifier's question names the argument's text
    P.verifier name s g key = some b ∧ o = Outcome.returned b)

/-! ## The asked program and the entry point -/

/-- The program over answers that may be absent: the same control flow, the same reads in the same order, and
    none wherever an answer it reads is absent. -/
def verifyAsked (Q : Asks) (alg : AlgArg) (value : List Nat) (key : Nat) : Option Outcome :=
  match alg with
  | AlgArg.falsy => some Outcome.missingAlgorithm
  | AlgArg.text [] => some Outcome.missingAlgorithm
  | AlgArg.text (c :: cs) =>
    let signature := signaturePart value
    let secured := securedInput value
    match Q.lookup (c :: cs) with
    | none => none
    | some Lookup.threw => some Outcome.lookupThrew
    | some Lookup.found =>
      match Q.verifier (c :: cs) secured signature key with
      | none => none
      | some none => some Outcome.verifierThrew
      | some (some b) => some (Outcome.returned b)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ n a, Q.lookup n = some a → P.lookup n = a) ∧
  (∀ n s g k a, Q.verifier n s g k = some a → P.verifier n s g k = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { lookup := fun n => some (P.lookup n), verifier := fun n s g k => some (P.verifier n s g k) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point over plain data: the two parameters as tables. -/
def verifyRun (alg : AlgArg) (value : List Nat) (key : Nat) (lookup : List (List Nat × Lookup))
    (verifier : List ((List Nat × List Nat × Option (List Nat) × Nat) × Option Bool)) : Option Outcome :=
  verifyAsked { lookup := ask lookup, verifier := fun n s g k => ask verifier (n, s, g, k) } alg value key

/-- P gives each row's answer. -/
def Covers (lookup : List (List Nat × Lookup))
    (verifier : List ((List Nat × List Nat × Option (List Nat) × Nat) × Option Bool)) (P : Params) : Prop :=
  (∀ n a, (n, a) ∈ lookup → P.lookup n = a) ∧
  (∀ n s g k a, ((n, s, g, k), a) ∈ verifier → P.verifier n s g k = a)

/-- The hand-off: the lookup on the algorithm text, then the verifier's answer on that text, a secured input, a
    signature or its absence and the key. It reads nothing else. -/
def handOff (P : Params) (name secured : List Nat) (sig : Option (List Nat)) (key : Nat) : Outcome :=
  match P.lookup name with
  | Lookup.threw => Outcome.lookupThrew
  | Lookup.found =>
    match P.verifier name secured sig key with
    | none => Outcome.verifierThrew
    | some b => Outcome.returned b

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. An algorithm text is at most 64 code units and the value at most 4096; every
    code unit of either is below 2 to the 16; the key's index is at most 255. An algorithm argument of the kind
    falsy is not bounded. -/
def inDomain (alg : AlgArg) (value : List Nat) (key : Nat) : Bool :=
  (match alg with
   | AlgArg.falsy => true
   | AlgArg.text name => decide (name.length ≤ 64) && name.all (fun c => decide (c < 65536))) &&
  decide (value.length ≤ 4096) && value.all (fun c => decide (c < 65536)) && decide (key ≤ 255)

/-! ## Facts about the cut at every full stop -/

theorem splitStops_ne_nil (t : List Nat) : splitStops t ≠ [] := by
  cases t with
  | nil => simp [splitStops]
  | cons c cs =>
    unfold splitStops
    by_cases hc : c = 46
    · simp [hc]
    · simp only [hc, ite_false]
      split <;> simp

/-- A text that holds no full stop is its own one part. -/
theorem splitStops_noStop (a : List Nat) (h : 46 ∉ a) : splitStops a = [a] := by
  induction a with
  | nil => rfl
  | cons c cs ih =>
    simp only [List.mem_cons, not_or] at h
    have hc : c ≠ 46 := fun e => h.1 e.symm
    unfold splitStops
    simp only [hc, ite_false, ih h.2]

/-- For a ++ 46 :: r with no full stop in a, the parts are a and then the parts of r. -/
theorem splitStops_stop (a r : List Nat) (h : 46 ∉ a) :
    splitStops (a ++ 46 :: r) = a :: splitStops r := by
  induction a with
  | nil => simp [splitStops]
  | cons c cs ih =>
    simp only [List.mem_cons, not_or] at h
    have hc : c ≠ 46 := fun e => h.1 e.symm
    show splitStops (c :: (cs ++ 46 :: r)) = (c :: cs) :: splitStops r
    conv => lhs; unfold splitStops
    simp only [hc, ite_false, ih h.2]

/-- Every text holds no full stop, or is a ++ 46 :: r with no full stop in a. -/
theorem stop_cases (t : List Nat) : 46 ∉ t ∨ ∃ a r, t = a ++ 46 :: r ∧ 46 ∉ a := by
  induction t with
  | nil => exact Or.inl (by simp)
  | cons c cs ih =>
    by_cases hc : c = 46
    · exact Or.inr ⟨[], cs, by simp [hc], by simp⟩
    · rcases ih with h | ⟨a, r, hr, ha⟩
      · refine Or.inl ?_
        simp only [List.mem_cons, not_or]
        exact ⟨fun e => hc e.symm, h⟩
      · refine Or.inr ⟨c :: a, r, by simp [hr], ?_⟩
        simp only [List.mem_cons, not_or]
        exact ⟨fun e => hc e.symm, ha⟩

theorem count_zero_of_noStop (a : List Nat) (h : 46 ∉ a) : a.count 46 = 0 :=
  List.count_eq_zero.mpr h

/-! ## The cuts on each form of the text -/

theorem signaturePart_noStop (a : List Nat) (h : 46 ∉ a) : signaturePart a = none := by
  simp [signaturePart, splitStops_noStop a h]

theorem signaturePart_oneStop (a b : List Nat) (ha : 46 ∉ a) (hb : 46 ∉ b) :
    signaturePart (a ++ 46 :: b) = none := by
  simp [signaturePart, splitStops_stop a b ha, splitStops_noStop b hb]

theorem signaturePart_three (a b c r : List Nat) (ha : 46 ∉ a) (hb : 46 ∉ b) (hc : 46 ∉ c)
    (hr : r = [] ∨ ∃ r', r = 46 :: r') :
    signaturePart (a ++ 46 :: (b ++ 46 :: (c ++ r))) = some c := by
  rcases hr with hr | ⟨r', hr⟩
  · subst hr
    simp [signaturePart, splitStops_stop a _ ha, splitStops_stop b _ hb, splitStops_noStop c hc]
  · subst hr
    simp [signaturePart, splitStops_stop a _ ha, splitStops_stop b _ hb, splitStops_stop c _ hc]

theorem securedInput_noStop (a : List Nat) (h : 46 ∉ a) : securedInput a = a := by
  simp [securedInput, splitStops_noStop a h, joinStops]

theorem securedInput_oneStop (a b : List Nat) (ha : 46 ∉ a) (hb : 46 ∉ b) :
    securedInput (a ++ 46 :: b) = a ++ 46 :: b := by
  simp [securedInput, splitStops_stop a b ha, splitStops_noStop b hb, joinStops]

theorem securedInput_two (a b r : List Nat) (ha : 46 ∉ a) (hb : 46 ∉ b) :
    securedInput (a ++ 46 :: (b ++ 46 :: r)) = a ++ 46 :: b := by
  simp [securedInput, splitStops_stop a _ ha, splitStops_stop b _ hb, joinStops]

/-- The signature the program computes satisfies clause 3. -/
theorem isSignaturePart_signaturePart (t : List Nat) : IsSignaturePart t (signaturePart t) := by
  rcases stop_cases t with h0 | ⟨a, r, rfl, ha⟩
  · exact Or.inl ⟨by rw [count_zero_of_noStop t h0]; omega, signaturePart_noStop t h0⟩
  · rcases stop_cases r with h1 | ⟨b, r2, rfl, hb⟩
    · refine Or.inl ⟨?_, signaturePart_oneStop a r ha h1⟩
      simp [List.count_append, count_zero_of_noStop a ha, count_zero_of_noStop r h1]
    · rcases stop_cases r2 with h2 | ⟨c, r3, rfl, hc⟩
      · refine Or.inr ⟨a, b, r2, [], by simp, ha, hb, h2, Or.inl rfl, ?_⟩
        have := signaturePart_three a b r2 [] ha hb h2 (Or.inl rfl)
        simpa using this
      · exact Or.inr ⟨a, b, c, 46 :: r3, rfl, ha, hb, hc, Or.inr ⟨r3, rfl⟩,
          signaturePart_three a b c (46 :: r3) ha hb hc (Or.inr ⟨r3, rfl⟩)⟩

/-- The secured input the program computes satisfies clause 4. -/
theorem isSecuredInput_securedInput (t : List Nat) : IsSecuredInput t (securedInput t) := by
  rcases stop_cases t with h0 | ⟨a, r, rfl, ha⟩
  · exact Or.inl ⟨by rw [count_zero_of_noStop t h0]; omega, securedInput_noStop t h0⟩
  · rcases stop_cases r with h1 | ⟨b, r2, rfl, hb⟩
    · refine Or.inl ⟨?_, securedInput_oneStop a r ha h1⟩
      simp [List.count_append, count_zero_of_noStop a ha, count_zero_of_noStop r h1]
    · exact Or.inr ⟨a, b, r2, rfl, ha, hb, securedInput_two a b r2 ha hb⟩

theorem two_stops_count (a b r : List Nat) : 2 ≤ (a ++ 46 :: (b ++ 46 :: r)).count 46 := by
  simp [List.count_append]
  omega

theorem signaturePart_iff (t : List Nat) (g : Option (List Nat)) :
    signaturePart t = g ↔ IsSignaturePart t g := by
  constructor
  · intro h
    rw [← h]
    exact isSignaturePart_signaturePart t
  · intro h
    rcases h with ⟨hc, hg⟩ | ⟨a, b, c, r, ht, ha, hb, hc, hr, hg⟩
    · rcases isSignaturePart_signaturePart t with ⟨_, h'⟩ | ⟨a, b, c, r, ht, _, _, _, _, _⟩
      · rw [h', hg]
      · have := two_stops_count a b (c ++ r)
        rw [← ht] at this
        omega
    · rw [ht, hg]
      exact signaturePart_three a b c r ha hb hc hr

theorem securedInput_iff (t s : List Nat) : securedInput t = s ↔ IsSecuredInput t s := by
  constructor
  · intro h
    rw [← h]
    exact isSecuredInput_securedInput t
  · intro h
    rcases h with ⟨hc, hs⟩ | ⟨a, b, r, ht, ha, hb, hs⟩
    · rcases isSecuredInput_securedInput t with ⟨_, h'⟩ | ⟨a, b, r, ht, _, _, _⟩
      · rw [h', hs]
      · have := two_stops_count a b r
        rw [← ht] at this
        omega
    · rw [ht, hs]
      exact securedInput_two a b r ha hb

/-! ## The join and the theorems on the program -/

variable (P : Params) (Q : Asks) (alg : AlgArg) (value : List Nat) (key : Nat)

theorem verify_iff (o : Outcome) : verify P alg value key = o ↔ Verifies P alg value key o := by
  constructor
  · intro h
    subst h
    match alg with
    | AlgArg.falsy => exact Or.inl ⟨Or.inl rfl, rfl⟩
    | AlgArg.text [] => exact Or.inl ⟨Or.inr rfl, rfl⟩
    | AlgArg.text (c :: cs) =>
      have hne : (c :: cs) ≠ [] := List.cons_ne_nil c cs
      cases hl : P.lookup (c :: cs) with
      | threw =>
        refine Or.inr (Or.inl ⟨c :: cs, rfl, hne, hl, ?_⟩)
        simp [verify, hl]
      | found =>
        cases hv : P.verifier (c :: cs) (securedInput value) (signaturePart value) key with
        | none =>
          refine Or.inr (Or.inr (Or.inl ⟨c :: cs, signaturePart value, securedInput value, rfl, hne, hl,
            isSignaturePart_signaturePart value, isSecuredInput_securedInput value, hv, ?_⟩))
          simp [verify, hl, hv]
        | some b =>
          refine Or.inr (Or.inr (Or.inr ⟨c :: cs, signaturePart value, securedInput value, b, rfl, hne, hl,
            isSignaturePart_signaturePart value, isSecuredInput_securedInput value, hv, ?_⟩))
          simp [verify, hl, hv]
  · intro h
    rcases h with ⟨ha | ha, ho⟩ | ⟨name, ha, hn, hl, ho⟩ |
        ⟨name, g, s, ha, hn, hl, hg, hs, hv, ho⟩ | ⟨name, g, s, b, ha, hn, hl, hg, hs, hv, ho⟩
    · subst ha; subst ho; rfl
    · subst ha; subst ho; rfl
    · subst ha; subst ho
      match name, hn, hl with
      | c :: cs, _, hl => simp [verify, hl]
    · subst ha; subst ho
      rw [← (signaturePart_iff value g).mpr hg] at hv
      rw [← (securedInput_iff value s).mpr hs] at hv
      match name, hn, hl, hv with
      | c :: cs, _, hl, hv => simp [verify, hl, hv]
    · subst ha; subst ho
      rw [← (signaturePart_iff value g).mpr hg] at hv
      rw [← (securedInput_iff value s).mpr hs] at hv
      match name, hn, hl, hv with
      | c :: cs, _, hl, hv => simp [verify, hl, hv]

theorem verifyAsked_sound (o : Outcome) (h : verifyAsked Q alg value key = some o)
    (hA : Agrees Q P) : verify P alg value key = o := by
  match alg with
  | AlgArg.falsy =>
    simp only [verifyAsked, Option.some.injEq] at h
    rw [← h]; rfl
  | AlgArg.text [] =>
    simp only [verifyAsked, Option.some.injEq] at h
    rw [← h]; rfl
  | AlgArg.text (c :: cs) =>
    simp only [verifyAsked] at h
    split at h
    · exact absurd h (by simp)
    · rename_i hq
      have hl := hA.1 _ _ hq
      simp only [Option.some.injEq] at h
      simp [verify, hl, ← h]
    · rename_i hq
      have hl := hA.1 _ _ hq
      split at h
      · exact absurd h (by simp)
      · rename_i hw
        have hv := hA.2 _ _ _ _ _ hw
        simp only [Option.some.injEq] at h
        simp [verify, hl, hv, ← h]
      · rename_i b hw
        have hv := hA.2 _ _ _ _ _ hw
        simp only [Option.some.injEq] at h
        simp [verify, hl, hv, ← h]

theorem verifyAsked_total :
    verifyAsked P.asks alg value key = some (verify P alg value key) := by
  match alg with
  | AlgArg.falsy => rfl
  | AlgArg.text [] => rfl
  | AlgArg.text (c :: cs) =>
    cases hl : P.lookup (c :: cs) with
    | threw => simp [verifyAsked, verify, Params.asks, hl]
    | found =>
      cases hv : P.verifier (c :: cs) (securedInput value) (signaturePart value) key with
      | none => simp [verifyAsked, verify, Params.asks, hl, hv]
      | some b => simp [verifyAsked, verify, Params.asks, hl, hv]

-- a helper for verifyRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    simp only [ask] at h
    by_cases hk : k' = k
    · simp only [hk, ite_true, Option.some.injEq] at h
      subst hk; subst h
      exact List.mem_cons_self
    · simp only [hk, ite_false] at h
      exact List.mem_cons_of_mem _ (ih h)

theorem verifyRun_sound (lookup : List (List Nat × Lookup))
    (verifier : List ((List Nat × List Nat × Option (List Nat) × Nat) × Option Bool)) (o : Outcome)
    (h : verifyRun alg value key lookup verifier = some o) (hC : Covers lookup verifier P) :
    verify P alg value key = o := by
  refine verifyAsked_sound P _ alg value key o h ⟨?_, ?_⟩
  · intro n a hq
    exact hC.1 n a (ask_mem lookup n a hq)
  · intro n s g k a hq
    exact hC.2 n s g k a (ask_mem verifier (n, s, g, k) a hq)

-- the four exits of the asked program: each has its outcome from the answers on its own path alone, for every Q
theorem verifyAsked_guard (h : alg = AlgArg.falsy ∨ alg = AlgArg.text []) :
    verifyAsked Q alg value key = some Outcome.missingAlgorithm := by
  rcases h with h | h <;> subst h <;> rfl

theorem verifyAsked_lookupThrew (name : List Nat) (hname : name ≠ [])
    (hl : Q.lookup name = some Lookup.threw) :
    verifyAsked Q (AlgArg.text name) value key = some Outcome.lookupThrew := by
  match name, hname, hl with
  | c :: cs, _, hl => simp [verifyAsked, hl]

theorem verifyAsked_verifierThrew (name : List Nat) (hname : name ≠ [])
    (hl : Q.lookup name = some Lookup.found)
    (hv : Q.verifier name (securedInput value) (signaturePart value) key = some none) :
    verifyAsked Q (AlgArg.text name) value key = some Outcome.verifierThrew := by
  match name, hname, hl, hv with
  | c :: cs, _, hl, hv => simp [verifyAsked, hl, hv]

theorem verifyAsked_returned (name : List Nat) (hname : name ≠ []) (b : Bool)
    (hl : Q.lookup name = some Lookup.found)
    (hv : Q.verifier name (securedInput value) (signaturePart value) key = some (some b)) :
    verifyAsked Q (AlgArg.text name) value key = some (Outcome.returned b) := by
  match name, hname, hl, hv with
  | c :: cs, _, hl, hv => simp [verifyAsked, hl, hv]

theorem verify_eq_handOff (name : List Nat) (hname : name ≠ []) :
    verify P (AlgArg.text name) value key =
      handOff P name (securedInput value) (signaturePart value) key := by
  match name, hname with
  | c :: cs, _ => rfl

theorem same_cuts_same_outcome (w : List Nat) (hs : securedInput value = securedInput w)
    (hg : signaturePart value = signaturePart w) : verify P alg value key = verify P alg w key := by
  match alg with
  | AlgArg.falsy => rfl
  | AlgArg.text [] => rfl
  | AlgArg.text (c :: cs) => simp only [verify, hs, hg]

theorem missingAlgorithm_iff :
    verify P alg value key = Outcome.missingAlgorithm ↔ (alg = AlgArg.falsy ∨ alg = AlgArg.text []) := by
  match alg with
  | AlgArg.falsy => simp [verify]
  | AlgArg.text [] => simp [verify]
  | AlgArg.text (c :: cs) =>
    simp only [reduceCtorEq, AlgArg.text.injEq, List.cons_ne_nil, or_self, iff_false]
    cases hl : P.lookup (c :: cs) with
    | threw => simp [verify, hl]
    | found =>
      cases hv : P.verifier (c :: cs) (securedInput value) (signaturePart value) key with
      | none => simp [verify, hl, hv]
      | some b => simp [verify, hl, hv]

theorem after_third_stop_ignored (r : List Nat) (h : 2 ≤ value.count 46) :
    verify P alg (value ++ 46 :: r) key = verify P alg value key := by
  rcases isSignaturePart_signaturePart value with ⟨hc, _⟩ | ⟨a, b, c, r0, ht, ha, hb, hc, hr, _⟩
  · omega
  · apply same_cuts_same_outcome
    · rw [ht, List.append_assoc, List.cons_append, List.append_assoc, List.cons_append,
        securedInput_two a b _ ha hb, securedInput_two a b _ ha hb]
    · have hr' : r0 ++ 46 :: r = [] ∨ ∃ r', r0 ++ 46 :: r = 46 :: r' := by
        rcases hr with hr | ⟨r', hr⟩
        · exact Or.inr ⟨r, by simp [hr]⟩
        · exact Or.inr ⟨r' ++ 46 :: r, by simp [hr]⟩
      rw [ht, List.append_assoc, List.cons_append, List.append_assoc, List.cons_append, List.append_assoc,
        signaturePart_three a b c _ ha hb hc hr', signaturePart_three a b c _ ha hb hc hr]

end Assure.JwsVerify
