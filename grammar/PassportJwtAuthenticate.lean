/-!
# passport-jwt 4.0.1: the strategy method `JwtStrategy.prototype.authenticate`

A model of what the method does on a request, for a strategy as its constructor returns it, from the
extracted value to the one strategy action the call ends in, or the exception that leaves the method.
The extractor, the caller's key provider, the verifier and the caller's verify callback are parameters.
Strings are lists of UTF-16 code units; a value the method hands on unchanged is a natural, the name a
run gives it.
-/

namespace Assure.PassportJwtAuthenticate

/-- A value of an option, by its kind. -/
inductive Val where
  | str (s : List Nat)            -- a string, by its UTF-16 code units
  | strs (l : List (List Nat))    -- an array of strings
  | bool (b : Bool)               -- true or false
  | num (n : Nat)                 -- a number that is a non-negative integer
  deriving Repr, DecidableEq

/-- Clause 2: where the stored key lookup takes its key from. -/
inductive KeySource where
  | given (k : List Nat)          -- the option secretOrKey, a string
  | provider                      -- the caller's function, the option secretOrKeyProvider
  deriving Repr, DecidableEq

/-- The constructor's options this node reads. -/
structure Options where
  key : KeySource
  jwtOptions : Option (List (List Nat × Val))   -- the option jsonWebTokenOptions; none where it is falsy
  audience : Option Val                         -- none where the option is undefined
  issuer : Option Val
  algorithms : Option Val
  ignoreExpiration : Bool                       -- its truth value
  passReqToCallback : Bool                      -- its truth value
  deriving Repr, DecidableEq

/-- Clause 1: the options object handed to the verifier, in a normal form. -/
structure VerifOpts where
  rest : List (List Nat × Val)    -- the other own keys, in their order
  audience : Option Val           -- none: the own key holds undefined
  issuer : Option Val
  algorithms : Option Val
  ignoreExpiration : Bool
  deriving Repr, DecidableEq

/-- What the extractor did. -/
inductive Pulled where
  | absent                        -- returned null or undefined
  | text (s : List Nat)           -- returned a string, the empty one included
  | raised (e : Nat)              -- threw the value the run names e
  deriving Repr, DecidableEq

/-- What the caller's key provider did. -/
inductive KeyAns where
  | refused (e : Nat)             -- called back with a truthy error e
  | key (k : List Nat)            -- called back with a falsy error and the string k
  | raised (e : Nat)              -- threw e and did not call back
  deriving Repr, DecidableEq

/-- What the verifier did. -/
inductive Checked where
  | refused (e : Nat)             -- called back with a truthy error e
  | decoded (p : Nat)             -- called back with a falsy error and the payload p
  deriving Repr, DecidableEq

/-- What the caller's verify callback did. -/
inductive Verdict where
  | error (e : Nat)               -- called verified with a truthy error e
  | noUser (info : Nat)           -- called verified with a falsy error and a falsy user
  | user (u info : Nat)           -- called verified with a falsy error and a truthy user u
  | raised (e : Nat)              -- threw e and did not call verified
  deriving Repr, DecidableEq

inductive Outcome where
  | raised (e : Nat)              -- clauses 3 and 5: the method threw e, unchanged
  | noJwt                         -- clause 4: fail with the Error clause 4 names
  | failed (arg : Nat)            -- clauses 6, 7 and 10: fail with the value arg
  | errored (e : Nat)             -- clauses 9 and 12: error with the value e
  | succeeded (u info : Nat)      -- clause 11: success with u and info
  deriving Repr, DecidableEq

/-- Clause 1: the four names the constructor sets after the other options, by their code units. -/
def fourNames : List (List Nat) :=
  [[97, 117, 100, 105, 101, 110, 99, 101],
   [105, 115, 115, 117, 101, 114],
   [97, 108, 103, 111, 114, 105, 116, 104, 109, 115],
   [105, 103, 110, 111, 114, 101, 69, 120, 112, 105, 114, 97, 116, 105, 111, 110]]

/-- Clause 1 as a function: the options handed to the verifier. -/
def gather (opts : Options) : VerifOpts :=
  { rest := (opts.jwtOptions.getD []).filter (fun kv => !(fourNames.contains kv.1)),
    audience := opts.audience, issuer := opts.issuer, algorithms := opts.algorithms,
    ignoreExpiration := opts.ignoreExpiration }

structure Params where
  extract : Nat → Pulled                                  -- the extractor on the request
  lookup : Nat × List Nat → KeyAns                        -- the provider on the request and the value
  verifier : List Nat × List Nat × VerifOpts → Checked    -- the verifier on the value, the key, the options
  verify : Option Nat × Nat → Verdict                     -- verify on the request where passed, and the payload

structure Asks where
  extract : Nat → Option Pulled
  lookup : Nat × List Nat → Option KeyAns
  verifier : List Nat × List Nat × VerifOpts → Option Checked
  verify : Option Nat × Nat → Option Verdict

/-- Clause 2 as a function: the answer of the stored key lookup. -/
def keyAnswer (P : Params) (opts : Options) (req : Nat) (s : List Nat) : KeyAns :=
  match opts.key with
  | KeySource.given k => KeyAns.key k
  | KeySource.provider => P.lookup (req, s)

/-! ## The program, from the control flow of lines 93 to 127 -/

/-- The method on a request: the extractor (line 93), the truth test of its value (line 95), the stored
    key lookup (line 99) and its error (line 100), the verifier on the gathered options (line 104) and its
    error (line 105), then verify, with the request where the flag is set (lines 120 to 123), and the four
    ways it ends (lines 110 to 115 and the catch at line 125). -/
def authenticate (P : Params) (opts : Options) (req : Nat) : Outcome :=
  match P.extract req with
  | Pulled.raised e => Outcome.raised e
  | Pulled.absent => Outcome.noJwt
  | Pulled.text [] => Outcome.noJwt
  | Pulled.text (c :: cs) =>
    match keyAnswer P opts req (c :: cs) with
    | KeyAns.raised e => Outcome.raised e
    | KeyAns.refused e => Outcome.failed e
    | KeyAns.key k =>
      match P.verifier (c :: cs, k, gather opts) with
      | Checked.refused e => Outcome.failed e
      | Checked.decoded p =>
        match P.verify ((if opts.passReqToCallback then some req else none), p) with
        | Verdict.error e => Outcome.errored e
        | Verdict.noUser i => Outcome.failed i
        | Verdict.user u i => Outcome.succeeded u i
        | Verdict.raised e => Outcome.errored e

/-! ## The Prop, from the statement's clauses -/

/-- Clause 1, the other own keys: the list of `jsonWebTokenOptions` entries and the list the verifier's
    object keeps of them, in the same order. -/
inductive KeptKeys : List (List Nat × Val) → List (List Nat × Val) → Prop where
  /-- Clause 1: no entry, no other key. -/
  | nil : KeptKeys [] []
  /-- Clause 1: a key outside the four names is kept, with its value, in its place. -/
  | keep (n : List Nat) (v : Val) (l r : List (List Nat × Val)) :
      n ∉ fourNames → KeptKeys l r → KeptKeys ((n, v) :: l) ((n, v) :: r)
  /-- Clause 1: a key among the four names is not among the other keys. -/
  | drop (n : List Nat) (v : Val) (l r : List (List Nat × Val)) :
      n ∈ fourNames → KeptKeys l r → KeptKeys ((n, v) :: l) r

/-- Clause 1: `v` is the options object handed to the verifier: its other keys are those of
    `jsonWebTokenOptions` (none where that option is falsy) outside the four names, and its four named
    fields hold the top-level options. -/
def Gathers (opts : Options) (v : VerifOpts) : Prop :=
  KeptKeys (match opts.jwtOptions with
            | none => []
            | some l => l) v.rest ∧
  v.audience = opts.audience ∧ v.issuer = opts.issuer ∧ v.algorithms = opts.algorithms ∧
  v.ignoreExpiration = opts.ignoreExpiration

/-- Clause 2: the answer of the stored key lookup on the request and the extracted value. -/
inductive KeyFrom (P : Params) (opts : Options) (req : Nat) (s : List Nat) : KeyAns → Prop where
  /-- Clause 2: a given key is called back with no error, and nothing else is called. -/
  | given (k : List Nat) : opts.key = KeySource.given k → KeyFrom P opts req s (KeyAns.key k)
  /-- Clause 2: otherwise the lookup is the caller's provider, on the request and the value. -/
  | provider (a : KeyAns) : opts.key = KeySource.provider → P.lookup (req, s) = a →
      KeyFrom P opts req s a

/-- Clause 8: the request argument `verify` is handed, where it is handed one. -/
inductive VerifyArg (opts : Options) (req : Nat) : Option Nat → Prop where
  /-- Clause 8: the flag truthy at construction: the request comes first. -/
  | passed : opts.passReqToCallback = true → VerifyArg opts req (some req)
  /-- Clause 8: the flag falsy: the payload and `verified` alone. -/
  | alone : opts.passReqToCallback = false → VerifyArg opts req none

/-- Clauses 3 to 12: the outcome of the call, one case per exit, each with the tests that lead to it. -/
inductive Authenticates (P : Params) (opts : Options) (req : Nat) : Outcome → Prop where
  /-- Clause 3: the extractor threw, and the exception leaves the method. -/
  | extractRaised (e : Nat) : P.extract req = Pulled.raised e → Authenticates P opts req (Outcome.raised e)
  /-- Clause 4: the extracted value is null or undefined. -/
  | absent : P.extract req = Pulled.absent → Authenticates P opts req Outcome.noJwt
  /-- Clause 4: the extracted value is the empty string. -/
  | empty : P.extract req = Pulled.text [] → Authenticates P opts req Outcome.noJwt
  /-- Clause 5: the key lookup threw before it called back, and the exception leaves the method. -/
  | keyRaised (s : List Nat) (e : Nat) : P.extract req = Pulled.text s → s ≠ [] →
      KeyFrom P opts req s (KeyAns.raised e) → Authenticates P opts req (Outcome.raised e)
  /-- Clause 6: the key lookup called back with a truthy error. -/
  | keyRefused (s : List Nat) (e : Nat) : P.extract req = Pulled.text s → s ≠ [] →
      KeyFrom P opts req s (KeyAns.refused e) → Authenticates P opts req (Outcome.failed e)
  /-- Clause 7: the verifier, on the value, the key and the object of clause 1, called back with a
      truthy error. -/
  | verifierRefused (s k : List Nat) (v : VerifOpts) (e : Nat) : P.extract req = Pulled.text s → s ≠ [] →
      KeyFrom P opts req s (KeyAns.key k) → Gathers opts v → P.verifier (s, k, v) = Checked.refused e →
      Authenticates P opts req (Outcome.failed e)
  /-- Clause 9: `verify` called `verified` with a truthy error. -/
  | verifyError (s k : List Nat) (v : VerifOpts) (p : Nat) (a : Option Nat) (e : Nat) :
      P.extract req = Pulled.text s → s ≠ [] → KeyFrom P opts req s (KeyAns.key k) → Gathers opts v →
      P.verifier (s, k, v) = Checked.decoded p → VerifyArg opts req a →
      P.verify (a, p) = Verdict.error e → Authenticates P opts req (Outcome.errored e)
  /-- Clause 10: `verify` called `verified` with a falsy error and a falsy user. -/
  | noUser (s k : List Nat) (v : VerifOpts) (p : Nat) (a : Option Nat) (i : Nat) :
      P.extract req = Pulled.text s → s ≠ [] → KeyFrom P opts req s (KeyAns.key k) → Gathers opts v →
      P.verifier (s, k, v) = Checked.decoded p → VerifyArg opts req a →
      P.verify (a, p) = Verdict.noUser i → Authenticates P opts req (Outcome.failed i)
  /-- Clause 11: `verify` called `verified` with a falsy error and a truthy user. -/
  | user (s k : List Nat) (v : VerifOpts) (p : Nat) (a : Option Nat) (u i : Nat) :
      P.extract req = Pulled.text s → s ≠ [] → KeyFrom P opts req s (KeyAns.key k) → Gathers opts v →
      P.verifier (s, k, v) = Checked.decoded p → VerifyArg opts req a →
      P.verify (a, p) = Verdict.user u i → Authenticates P opts req (Outcome.succeeded u i)
  /-- Clause 12: `verify` threw without calling `verified`, and `error` is called with what it threw. -/
  | verifyRaised (s k : List Nat) (v : VerifOpts) (p : Nat) (a : Option Nat) (e : Nat) :
      P.extract req = Pulled.text s → s ≠ [] → KeyFrom P opts req s (KeyAns.key k) → Gathers opts v →
      P.verifier (s, k, v) = Checked.decoded p → VerifyArg opts req a →
      P.verify (a, p) = Verdict.raised e → Authenticates P opts req (Outcome.errored e)

/-! ## The helpers agree with the program's pieces -/

theorem keptKeys_iff (l r : List (List Nat × Val)) :
    KeptKeys l r ↔ r = l.filter (fun kv => !(fourNames.contains kv.1)) := by
  induction l generalizing r with
  | nil =>
    constructor
    · intro h; cases h; rfl
    · intro h; subst h; exact KeptKeys.nil
  | cons hd tl ih =>
    obtain ⟨n, v⟩ := hd
    constructor
    · intro h
      cases h with
      | keep _ _ _ r' hn hk =>
        simp [hn, (ih r').mp hk]
      | drop _ _ _ _ hn hk =>
        simp [hn, (ih r).mp hk]
    · intro h
      by_cases hn : n ∈ fourNames
      · simp [hn] at h
        exact KeptKeys.drop n v tl r hn ((ih r).mpr (by simpa using h))
      · simp [hn] at h
        subst h
        exact KeptKeys.keep n v tl _ hn ((ih _).mpr (by simp))

theorem gathers_iff (opts : Options) (v : VerifOpts) : Gathers opts v ↔ v = gather opts := by
  obtain ⟨key, jw, au, is, al, ie, pr⟩ := opts
  obtain ⟨rest, au', is', al', ie'⟩ := v
  cases jw <;> simp [Gathers, gather, keptKeys_iff]

theorem keyFrom_iff (P : Params) (opts : Options) (req : Nat) (s : List Nat) (a : KeyAns) :
    KeyFrom P opts req s a ↔ a = keyAnswer P opts req s := by
  constructor
  · intro h
    cases h with
    | given k hk => simp [keyAnswer, hk]
    | provider _ hk hl => simp [keyAnswer, hk, hl]
  · intro h
    subst h
    cases hk : opts.key with
    | given k => simp only [keyAnswer, hk]; exact KeyFrom.given k hk
    | provider => simp only [keyAnswer, hk]; exact KeyFrom.provider _ hk rfl

theorem verifyArg_iff (opts : Options) (req : Nat) (a : Option Nat) :
    VerifyArg opts req a ↔ a = (if opts.passReqToCallback then some req else none) := by
  constructor
  · intro h
    cases h with
    | passed hp => simp [hp]
    | alone hp => simp [hp]
  · intro h
    subst h
    cases hp : opts.passReqToCallback with
    | true => simp only [ite_true]; exact VerifyArg.passed hp
    | false => simp only [Bool.false_eq_true, ite_false]; exact VerifyArg.alone hp

/-! ## The join -/

variable (P : Params) (Q : Asks) (opts : Options) (req : Nat)

theorem authenticate_iff (r : Outcome) :
    authenticate P opts req = r ↔ Authenticates P opts req r := by
  constructor
  · intro h
    subst h
    unfold authenticate
    split
    · next e he => exact Authenticates.extractRaised e he
    · next he => exact Authenticates.absent he
    · next he => exact Authenticates.empty he
    · next c cs he =>
      have hs : (c :: cs) ≠ [] := List.cons_ne_nil c cs
      split
      · next e hk =>
        exact Authenticates.keyRaised _ e he hs ((keyFrom_iff _ _ _ _ _).mpr hk.symm)
      · next e hk =>
        exact Authenticates.keyRefused _ e he hs ((keyFrom_iff _ _ _ _ _).mpr hk.symm)
      · next k hk =>
        have hK := (keyFrom_iff P opts req (c :: cs) (KeyAns.key k)).mpr hk.symm
        have hG := (gathers_iff opts (gather opts)).mpr rfl
        split
        · next e hv => exact Authenticates.verifierRefused _ k _ e he hs hK hG hv
        · next p hv =>
          have hA := (verifyArg_iff opts req _).mpr rfl
          split
          · next e hw => exact Authenticates.verifyError _ k _ p _ e he hs hK hG hv hA hw
          · next i hw => exact Authenticates.noUser _ k _ p _ i he hs hK hG hv hA hw
          · next u i hw => exact Authenticates.user _ k _ p _ u i he hs hK hG hv hA hw
          · next e hw => exact Authenticates.verifyRaised _ k _ p _ e he hs hK hG hv hA hw
  · intro h
    cases h with
    | extractRaised e he => simp [authenticate, he]
    | absent he => simp [authenticate, he]
    | empty he => simp [authenticate, he]
    | keyRaised s e he hs hK =>
      cases s with
      | nil => exact absurd rfl hs
      | cons c cs =>
        have hk := (keyFrom_iff _ _ _ _ _).mp hK
        simp [authenticate, he, ← hk]
    | keyRefused s e he hs hK =>
      cases s with
      | nil => exact absurd rfl hs
      | cons c cs =>
        have hk := (keyFrom_iff _ _ _ _ _).mp hK
        simp [authenticate, he, ← hk]
    | verifierRefused s k v e he hs hK hG hv =>
      cases s with
      | nil => exact absurd rfl hs
      | cons c cs =>
        have hk := (keyFrom_iff _ _ _ _ _).mp hK
        have hg := (gathers_iff _ _).mp hG
        subst hg
        simp [authenticate, he, ← hk, hv]
    | verifyError s k v p a e he hs hK hG hv hA hw =>
      cases s with
      | nil => exact absurd rfl hs
      | cons c cs =>
        have hk := (keyFrom_iff _ _ _ _ _).mp hK
        have hg := (gathers_iff _ _).mp hG
        have ha := (verifyArg_iff _ _ _).mp hA
        subst hg ha
        simp [authenticate, he, ← hk, hv, hw]
    | noUser s k v p a i he hs hK hG hv hA hw =>
      cases s with
      | nil => exact absurd rfl hs
      | cons c cs =>
        have hk := (keyFrom_iff _ _ _ _ _).mp hK
        have hg := (gathers_iff _ _).mp hG
        have ha := (verifyArg_iff _ _ _).mp hA
        subst hg ha
        simp [authenticate, he, ← hk, hv, hw]
    | user s k v p a u i he hs hK hG hv hA hw =>
      cases s with
      | nil => exact absurd rfl hs
      | cons c cs =>
        have hk := (keyFrom_iff _ _ _ _ _).mp hK
        have hg := (gathers_iff _ _).mp hG
        have ha := (verifyArg_iff _ _ _).mp hA
        subst hg ha
        simp [authenticate, he, ← hk, hv, hw]
    | verifyRaised s k v p a e he hs hK hG hv hA hw =>
      cases s with
      | nil => exact absurd rfl hs
      | cons c cs =>
        have hk := (keyFrom_iff _ _ _ _ _).mp hK
        have hg := (gathers_iff _ _).mp hG
        have ha := (verifyArg_iff _ _ _).mp hA
        subst hg ha
        simp [authenticate, he, ← hk, hv, hw]

/-! ## The program over answers that may be absent -/

/-- Clause 2 over answers that may be absent: a given key asks nothing. -/
def keyAsked (Q : Asks) (opts : Options) (req : Nat) (s : List Nat) : Option KeyAns :=
  match opts.key with
  | KeySource.given k => some (KeyAns.key k)
  | KeySource.provider => Q.lookup (req, s)

/-- The program over answers that may be absent. -/
def authenticateAsked (Q : Asks) (opts : Options) (req : Nat) : Option Outcome :=
  match Q.extract req with              -- clause 3: the extractor is asked first
  | none => none
  | some (Pulled.raised e) => some (Outcome.raised e)
  | some Pulled.absent => some Outcome.noJwt
  | some (Pulled.text []) => some Outcome.noJwt
  | some (Pulled.text (c :: cs)) =>
    match keyAsked Q opts req (c :: cs) with
    | none => none
    | some (KeyAns.raised e) => some (Outcome.raised e)
    | some (KeyAns.refused e) => some (Outcome.failed e)
    | some (KeyAns.key k) =>
      match Q.verifier (c :: cs, k, gather opts) with
      | none => none
      | some (Checked.refused e) => some (Outcome.failed e)
      | some (Checked.decoded p) =>
        match Q.verify ((if opts.passReqToCallback then some req else none), p) with
        | none => none
        | some (Verdict.error e) => some (Outcome.errored e)
        | some (Verdict.noUser i) => some (Outcome.failed i)
        | some (Verdict.user u i) => some (Outcome.succeeded u i)
        | some (Verdict.raised e) => some (Outcome.errored e)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ r a, Q.extract r = some a → P.extract r = a) ∧ (∀ x a, Q.lookup x = some a → P.lookup x = a) ∧
  (∀ x a, Q.verifier x = some a → P.verifier x = a) ∧ (∀ x a, Q.verify x = some a → P.verify x = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { extract := fun r => some (P.extract r), lookup := fun x => some (P.lookup x),
    verifier := fun x => some (P.verifier x), verify := fun x => some (P.verify x) }

theorem keyAsked_sound (s : List Nat) (a : KeyAns) (h : keyAsked Q opts req s = some a)
    (hA : Agrees Q P) : keyAnswer P opts req s = a := by
  cases hk : opts.key with
  | given k =>
    simp only [keyAsked, hk] at h
    simp only [keyAnswer, hk]
    exact Option.some.inj h
  | provider =>
    simp only [keyAsked, hk] at h
    simp only [keyAnswer, hk]
    exact hA.2.1 _ _ h

theorem authenticateAsked_sound (r : Outcome) (h : authenticateAsked Q opts req = some r)
    (hA : Agrees Q P) : authenticate P opts req = r := by
  obtain ⟨hE, _, hV, hW⟩ := hA
  unfold authenticateAsked at h
  unfold authenticate
  split at h
  · exact absurd h (by simp)
  · next e he => rw [hE _ _ he]; exact Option.some.inj h
  · next he => rw [hE _ _ he]; exact Option.some.inj h
  · next he => rw [hE _ _ he]; exact Option.some.inj h
  · next c cs he =>
    rw [hE _ _ he]
    dsimp only
    split at h
    · exact absurd h (by simp)
    · next e hk =>
      rw [keyAsked_sound P Q opts req _ _ hk ⟨hE, by assumption, hV, hW⟩]; exact Option.some.inj h
    · next e hk =>
      rw [keyAsked_sound P Q opts req _ _ hk ⟨hE, by assumption, hV, hW⟩]; exact Option.some.inj h
    · next k hk =>
      rw [keyAsked_sound P Q opts req _ _ hk ⟨hE, by assumption, hV, hW⟩]
      dsimp only
      split at h
      · exact absurd h (by simp)
      · next e hv => rw [hV _ _ hv]; exact Option.some.inj h
      · next p hv =>
        rw [hV _ _ hv]
        dsimp only
        split at h
        · exact absurd h (by simp)
        · next e hw => rw [hW _ _ hw]; exact Option.some.inj h
        · next i hw => rw [hW _ _ hw]; exact Option.some.inj h
        · next u i hw => rw [hW _ _ hw]; exact Option.some.inj h
        · next e hw => rw [hW _ _ hw]; exact Option.some.inj h

theorem keyAsked_total (s : List Nat) :
    keyAsked P.asks opts req s = some (keyAnswer P opts req s) := by
  unfold keyAsked keyAnswer
  cases opts.key <;> rfl

theorem authenticateAsked_total :
    authenticateAsked P.asks opts req = some (authenticate P opts req) := by
  have hk := keyAsked_total P opts req
  unfold authenticateAsked authenticate
  simp only [Params.asks] at hk ⊢
  cases P.extract req with
  | raised e => rfl
  | absent => rfl
  | text s =>
    cases s with
    | nil => rfl
    | cons c cs =>
      simp only [hk]
      cases keyAnswer P opts req (c :: cs) with
      | raised e => rfl
      | refused e => rfl
      | key k =>
        dsimp only
        cases P.verifier (c :: cs, k, gather opts) with
        | refused e => rfl
        | decoded p =>
          dsimp only
          cases P.verify ((if opts.passReqToCallback then some req else none), p) <;> rfl

/-! ## The entry point over recorded tables -/

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

-- a helper for authenticateRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons hd tl ih =>
    obtain ⟨k', a'⟩ := hd
    unfold ask at h
    split at h
    · next hk => subst hk; simp at h; subst h; exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (ih h)

def authenticateRun (opts : Options) (req : Nat)
    (extract : List (Nat × Pulled)) (lookup : List ((Nat × List Nat) × KeyAns))
    (verifier : List ((List Nat × List Nat × VerifOpts) × Checked))
    (verify : List ((Option Nat × Nat) × Verdict)) : Option Outcome :=
  authenticateAsked { extract := ask extract, lookup := ask lookup, verifier := ask verifier,
                      verify := ask verify } opts req

/-- P gives each row's answer. -/
def Covers (extract : List (Nat × Pulled)) (lookup : List ((Nat × List Nat) × KeyAns))
    (verifier : List ((List Nat × List Nat × VerifOpts) × Checked))
    (verify : List ((Option Nat × Nat) × Verdict)) (P : Params) : Prop :=
  (∀ r a, (r, a) ∈ extract → P.extract r = a) ∧ (∀ x a, (x, a) ∈ lookup → P.lookup x = a) ∧
  (∀ x a, (x, a) ∈ verifier → P.verifier x = a) ∧ (∀ x a, (x, a) ∈ verify → P.verify x = a)

theorem authenticateRun_sound (extract : List (Nat × Pulled)) (lookup : List ((Nat × List Nat) × KeyAns))
    (verifier : List ((List Nat × List Nat × VerifOpts) × Checked))
    (verify : List ((Option Nat × Nat) × Verdict)) (r : Outcome)
    (h : authenticateRun opts req extract lookup verifier verify = some r)
    (hC : Covers extract lookup verifier verify P) : authenticate P opts req = r := by
  obtain ⟨hE, hL, hV, hW⟩ := hC
  exact authenticateAsked_sound P _ opts req r h
    ⟨fun x a hx => hE x a (ask_mem _ _ _ hx), fun x a hx => hL x a (ask_mem _ _ _ hx),
     fun x a hx => hV x a (ask_mem _ _ _ hx), fun x a hx => hW x a (ask_mem _ _ _ hx)⟩

-- clause 3 on the entry point: with no row for the extractor there is no outcome, on every input
theorem authenticateRun_first (lookup : List ((Nat × List Nat) × KeyAns))
    (verifier : List ((List Nat × List Nat × VerifOpts) × Checked))
    (verify : List ((Option Nat × Nat) × Verdict)) :
    authenticateRun opts req [] lookup verifier verify = none := by
  simp [authenticateRun, authenticateAsked, ask]

/-! ## The named theorems -/

theorem noJwt_iff :
    authenticate P opts req = Outcome.noJwt ↔ P.extract req = Pulled.absent ∨ P.extract req = Pulled.text [] := by
  constructor
  · intro h
    cases (authenticate_iff P opts req _).mp h with
    | absent he => exact Or.inl he
    | empty he => exact Or.inr he
  · intro h
    apply (authenticate_iff P opts req _).mpr
    cases h with
    | inl he => exact Authenticates.absent he
    | inr he => exact Authenticates.empty he

theorem noJwt_asked (h : Q.extract req = some Pulled.absent ∨ Q.extract req = some (Pulled.text [])) :
    authenticateAsked Q opts req = some Outcome.noJwt := by
  cases h with
  | inl he => simp [authenticateAsked, he]
  | inr he => simp [authenticateAsked, he]

theorem succeeds_iff (u i : Nat) :
    authenticate P opts req = Outcome.succeeded u i ↔
    ∃ s k p, P.extract req = Pulled.text s ∧ s ≠ [] ∧ keyAnswer P opts req s = KeyAns.key k ∧
      P.verifier (s, k, gather opts) = Checked.decoded p ∧
      P.verify ((if opts.passReqToCallback then some req else none), p) = Verdict.user u i := by
  constructor
  · intro h
    cases (authenticate_iff P opts req _).mp h with
    | user s k v p a _ _ he hs hK hG hv hA hw =>
      have hk := (keyFrom_iff _ _ _ _ _).mp hK
      have hg := (gathers_iff _ _).mp hG
      have ha := (verifyArg_iff _ _ _).mp hA
      subst hg ha
      exact ⟨s, k, p, he, hs, hk.symm, hv, hw⟩
  · intro ⟨s, k, p, he, hs, hk, hv, hw⟩
    apply (authenticate_iff P opts req _).mpr
    exact Authenticates.user s k _ p _ u i he hs ((keyFrom_iff _ _ _ _ _).mpr hk.symm)
      ((gathers_iff _ _).mpr rfl) hv ((verifyArg_iff _ _ _).mpr rfl) hw

theorem given_key_ignores_provider (k : List Nat) (f : Nat × List Nat → KeyAns)
    (h : opts.key = KeySource.given k) :
    authenticate { P with lookup := f } opts req = authenticate P opts req := by
  simp [authenticate, keyAnswer, h]

theorem jwtOptions_four_never_reach (l1 l2 : List (List Nat × Val)) (n : List Nat) (v : Val)
    (hn : n ∈ fourNames) :
    authenticate P { opts with jwtOptions := some (l1 ++ (n, v) :: l2) } req =
    authenticate P { opts with jwtOptions := some (l1 ++ l2) } req := by
  have hg : gather { opts with jwtOptions := some (l1 ++ (n, v) :: l2) } =
      gather { opts with jwtOptions := some (l1 ++ l2) } := by
    simp [gather, List.filter_append, hn]
  unfold authenticate keyAnswer
  rw [hg]

-- stretch
theorem raised_iff (e : Nat) :
    authenticate P opts req = Outcome.raised e ↔
    P.extract req = Pulled.raised e ∨
    ∃ s, P.extract req = Pulled.text s ∧ s ≠ [] ∧ opts.key = KeySource.provider ∧
      P.lookup (req, s) = KeyAns.raised e := by
  constructor
  · intro h
    cases (authenticate_iff P opts req _).mp h with
    | extractRaised _ he => exact Or.inl he
    | keyRaised s _ he hs hK =>
      cases hK with
      | provider _ hk hl => exact Or.inr ⟨s, he, hs, hk, hl⟩
  · intro h
    apply (authenticate_iff P opts req _).mpr
    cases h with
    | inl he => exact Authenticates.extractRaised e he
    | inr hx =>
      obtain ⟨s, he, hs, hk, hl⟩ := hx
      exact Authenticates.keyRaised s e he hs (KeyFrom.provider _ hk hl)

/-! ## The domain -/

/-- The name the domain refuses as an option's name, by its code units. -/
def protoName : List Nat := [95, 95, 112, 114, 111, 116, 111, 95, 95]

/-- A string's units: each below 65536, as a UTF-16 code unit is. -/
def unitsOk (s : List Nat) : Bool := s.all (fun c => decide (c < 65536))

/-- A value of an option: every string in it passes unitsOk, and a number is at most 2 to the 53. -/
def valOk : Val → Bool
  | Val.str s => unitsOk s
  | Val.strs l => l.all unitsOk
  | Val.bool _ => true
  | Val.num n => decide (n ≤ 9007199254740992)

/-- An option that may be undefined: where it holds a value, the value passes valOk. -/
def optOk : Option Val → Bool
  | none => true
  | some v => valOk v

/-- The names of an options list: pairwise different, none the name above, none a non-empty run of the
    digits 0 to 9. -/
def namesOk : List (List Nat × Val) → Bool
  | [] => true
  | (n, _) :: r =>
    !(r.any (fun kv => kv.1 == n)) && !(n == protoName) &&
    !(!n.isEmpty && n.all (fun c => decide (48 ≤ c) && decide (c ≤ 57))) && namesOk r

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample
    counts. Read from the input alone. A given key is not empty and passes unitsOk; the names of the
    jwtOptions list pass namesOk, each name passes unitsOk and each value valOk; audience, issuer and
    algorithms pass optOk. The request's name and the two flags are not bounded. -/
def inDomain (opts : Options) (_req : Nat) : Bool :=
  (match opts.key with
   | KeySource.given k => !k.isEmpty && unitsOk k
   | KeySource.provider => true) &&
  (match opts.jwtOptions with
   | none => true
   | some l => namesOk l && l.all (fun kv => unitsOk kv.1 && valOk kv.2)) &&
  optOk opts.audience && optOk opts.issuer && optOk opts.algorithms

end Assure.PassportJwtAuthenticate
