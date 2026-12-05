/-
M-JSONWEBTOKEN-VERIFY-ALG: the key and algorithm decision of jsonwebtoken's verify, releases 9.0.3 and 9.0.2.
The decision is the body of the function verify hands to the internal getSecret, from the signature tests up to
the test of options.allowInvalidAsymmetricKeyTypes. A string is a list of UTF-16 code units. The two key-making
calls of the crypto module and Buffer.from are parameters. The statement, the citations and the limits are in
premises/nodes/M-JSONWEBTOKEN-VERIFY-ALG/.
-/

namespace Assure.JsonwebtokenVerifyAlg

/-! ## Types -/

/-- A KeyObject's type: 'secret', 'public' or 'private'. -/
inductive KType where
  | sym     -- 'secret'
  | pub     -- 'public'
  | priv    -- 'private'
  deriving Repr, DecidableEq

/-- A KeyObject's asymmetricKeyType, as far as the cited lines tell kinds apart. -/
inductive Asym where
  | unset   -- undefined
  | rsa     -- 'rsa'
  | rsaPss  -- 'rsa-pss'
  | ec      -- 'ec'
  | other   -- any other kind
  deriving Repr, DecidableEq

/-- The two properties of a KeyObject the cited lines read. -/
structure KeyInfo where
  kind : KType
  asym : Asym
  deriving Repr, DecidableEq

/-- A value a key-making call is passed, by its kind. -/
inductive Material where
  | str (units : List Nat)     -- a string, by its code units
  | buf (bytes : List UInt8)   -- a Buffer, with its bytes
  | other (truthy : Bool)      -- any other value that is not a function, with its truth value
  deriving Repr, DecidableEq

/-- What Buffer.from did with a string. -/
inductive Built where
  | bytes (b : List UInt8)   -- it returned a Buffer with these bytes
  | threw                    -- it threw
  deriving Repr, DecidableEq

/-- The value line 125 passes to createSecretKey, given the bytes Buffer.from returned for a string: for a
    string, the Buffer of those bytes; for any other value, the value itself. -/
def Material.symArg (built : List UInt8) : Material → Material
  | Material.str _ => Material.buf built
  | m => m

/-- The caller's key by its kind. -/
inductive Key where
  | nullish                    -- null or undefined
  | keyObject (k : KeyInfo)    -- a KeyObject, as line 120 tests it
  | material (m : Material)    -- any other value that is not a function, as the key-making calls are passed it
  deriving Repr, DecidableEq

/-- What one key-making call did. -/
inductive Made where
  | made (k : KeyInfo)   -- it returned a KeyObject with these properties
  | threw                -- it threw
  deriving Repr, DecidableEq

/-- The key as it stands after line 130. -/
inductive KeyAt where
  | nullish
  | obj (k : KeyInfo)
  deriving Repr, DecidableEq

structure Params where
  pub : Material → Made   -- createPublicKey, by the value line 122 passes it
  sym : Material → Made   -- createSecretKey, by the value line 125 passes it
  enc : List Nat → Built  -- Buffer.from at line 125, by the code units of the string it is passed

structure Asks where
  pub : Material → Option Made
  sym : Material → Option Made
  enc : List Nat → Option Built

inductive Outcome where
  | signatureRequired              -- clause 2
  | keyRequired                    -- clause 3
  | noneNotListed                  -- clause 4
  | invalidKeyMaterial             -- clause 6
  | invalidAlgorithm               -- clause 8
  | symmetricRequired              -- clause 9
  | asymmetricRequired             -- clause 10
  | keyTypeReadRaised              -- clause 11
  | checked (key : KeyAt)          -- clause 12: the call goes on to line 154 with this key
  deriving Repr, DecidableEq

/-- HS_ALGS. -/
def hsAlgs : List (List Nat) := [[72, 83, 50, 53, 54], [72, 83, 51, 56, 52], [72, 83, 53, 49, 50]]

/-- RSA_KEY_ALGS with PS_SUPPORTED. -/
def rsaAlgs : List (List Nat) :=
  [[82, 83, 50, 53, 54], [82, 83, 51, 56, 52], [82, 83, 53, 49, 50],
   [80, 83, 50, 53, 54], [80, 83, 51, 56, 52], [80, 83, 53, 49, 50]]

/-- EC_KEY_ALGS. -/
def ecAlgs : List (List Nat) := [[69, 83, 50, 53, 54], [69, 83, 51, 56, 52], [69, 83, 53, 49, 50]]

/-- PUB_KEY_ALGS with PS_SUPPORTED. -/
def pubAlgs : List (List Nat) :=
  [[82, 83, 50, 53, 54], [82, 83, 51, 56, 52], [82, 83, 53, 49, 50],
   [80, 83, 50, 53, 54], [80, 83, 51, 56, 52], [80, 83, 53, 49, 50]]

/-- The algorithm name 'none'. -/
def noneAlg : List Nat := [110, 111, 110, 101]

/-- The language's truth value of the caller's key. -/
def Key.truthy : Key → Bool
  | Key.nullish => false
  | Key.keyObject _ => true
  | Key.material (Material.str u) => !u.isEmpty
  | Key.material (Material.buf _) => true
  | Key.material (Material.other t) => t

/-! ## The program, from the control flow of the source text -/

/-- Lines 120-130: the key as it stands after line 130, or none where line 127 refuses. -/
def makeKey (P : Params) : Key → Option KeyAt
  | Key.nullish => some KeyAt.nullish
  | Key.keyObject i => some (KeyAt.obj i)
  | Key.material m =>
    match P.pub m with
    | Made.made i => some (KeyAt.obj i)
    | Made.threw =>
      match m with
      | Material.str u =>
        match P.enc u with
        | Built.bytes b =>
          match P.sym ((Material.str u).symArg b) with
          | Made.made i => some (KeyAt.obj i)
          | Made.threw => none
        | Built.threw => none
      | Material.buf b =>
        match P.sym (Material.buf b) with
        | Made.made i => some (KeyAt.obj i)
        | Made.threw => none
      | Material.other t =>
        match P.sym (Material.other t) with
        | Made.made i => some (KeyAt.obj i)
        | Made.threw => none

/-- Lines 132-142: the list line 144 reads; none where line 133 reads the type of a null key. -/
def listOf (k : KeyAt) : Option (List (List Nat)) → Option (List (List Nat))
  | some l => some l
  | none =>
    match k with
    | KeyAt.nullish => none
    | KeyAt.obj i =>
      some (if i.kind == KType.sym then hsAlgs
        else if [Asym.rsa, Asym.rsaPss].contains i.asym then rsaAlgs
        else if i.asym == Asym.ec then ecAlgs
        else pubAlgs)

/-- Lines 150-152: the prefix first, the key's type read only where it holds. -/
def secondTest (k : KeyAt) (alg : List Nat) : Outcome :=
  if List.isPrefixOf [82, 83] alg || List.isPrefixOf [80, 83] alg || List.isPrefixOf [69, 83] alg then
    match k with
    | KeyAt.nullish => Outcome.keyTypeReadRaised
    | KeyAt.obj i => if i.kind != KType.pub then Outcome.asymmetricRequired else Outcome.checked k
  else Outcome.checked k

/-- Lines 148-152: the first test, and the second where the first is false. -/
def typeTests (k : KeyAt) (alg : List Nat) : Outcome :=
  if List.isPrefixOf [72, 83] alg then
    match k with
    | KeyAt.nullish => Outcome.keyTypeReadRaised
    | KeyAt.obj i => if i.kind != KType.sym then Outcome.symmetricRequired else secondTest k alg
  else secondTest k alg

/-- Lines 132-152, once the key is known; reads no parameter. -/
def afterKey (k : KeyAt) (algs : Option (List (List Nat))) (alg : List Nat) : Outcome :=
  match listOf k algs with
  | none => Outcome.keyTypeReadRaised
  | some l => if l.contains alg then typeTests k alg else Outcome.invalidAlgorithm

/-- The decision, lines 106-152. -/
def verifyAlg (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat))) (alg : List Nat) :
    Outcome :=
  if !hasSig && key.truthy then Outcome.signatureRequired
  else if hasSig && !key.truthy then Outcome.keyRequired
  else if !hasSig && algs.isNone then Outcome.noneNotListed
  else
    match makeKey P key with
    | none => Outcome.invalidKeyMaterial
    | some k => afterKey k algs alg

/-! ## The Prop, from the statement's clauses -/

/-- The key's truth value (clauses 2 to 4): true of a KeyObject, of a string with at least one code unit, of a
    Buffer and of another value carried as true. -/
inductive KeyTrue : Key → Prop where
  /-- Clause 2 to 4: a KeyObject counts as true. -/
  | obj (i : KeyInfo) : KeyTrue (Key.keyObject i)
  /-- Clause 2 to 4: a string with at least one code unit counts as true. -/
  | str (u : List Nat) (h : u ≠ []) : KeyTrue (Key.material (Material.str u))
  /-- Clause 2 to 4: a Buffer counts as true. -/
  | buf (b : List UInt8) : KeyTrue (Key.material (Material.buf b))
  /-- Clause 2 to 4: another value carried as true. -/
  | other : KeyTrue (Key.material (Material.other true))

/-- The key that stands after the key-making calls, or none where the key was not made (clauses 5 and 6). -/
inductive KeyMade (P : Params) : Key → Option KeyAt → Prop where
  /-- Clause 5: null or undefined is used as it stands. -/
  | nullish : KeyMade P Key.nullish (some KeyAt.nullish)
  /-- Clause 5: a KeyObject is used as it stands. -/
  | keyObject (i : KeyInfo) : KeyMade P (Key.keyObject i) (some (KeyAt.obj i))
  /-- Clause 6: createPublicKey returned. -/
  | pubMade (m : Material) (i : KeyInfo) (h : P.pub m = Made.made i) :
      KeyMade P (Key.material m) (some (KeyAt.obj i))
  /-- Clause 6: for a string, createPublicKey threw, Buffer.from returned and createSecretKey returned. -/
  | strSymMade (u : List Nat) (b : List UInt8) (i : KeyInfo) (hp : P.pub (Material.str u) = Made.threw)
      (he : P.enc u = Built.bytes b) (hs : P.sym ((Material.str u).symArg b) = Made.made i) :
      KeyMade P (Key.material (Material.str u)) (some (KeyAt.obj i))
  /-- Clause 6: for a string, createPublicKey threw, Buffer.from returned and createSecretKey threw. -/
  | strSymThrew (u : List Nat) (b : List UInt8) (hp : P.pub (Material.str u) = Made.threw)
      (he : P.enc u = Built.bytes b) (hs : P.sym ((Material.str u).symArg b) = Made.threw) :
      KeyMade P (Key.material (Material.str u)) none
  /-- Clause 6: for a string, createPublicKey threw and Buffer.from threw. -/
  | strEncThrew (u : List Nat) (hp : P.pub (Material.str u) = Made.threw) (he : P.enc u = Built.threw) :
      KeyMade P (Key.material (Material.str u)) none
  /-- Clause 6: for a value that is no string, createPublicKey threw and createSecretKey returned. -/
  | otherSymMade (m : Material) (i : KeyInfo) (hn : ∀ u, m ≠ Material.str u) (hp : P.pub m = Made.threw)
      (hs : P.sym m = Made.made i) : KeyMade P (Key.material m) (some (KeyAt.obj i))
  /-- Clause 6: for a value that is no string, createPublicKey threw and createSecretKey threw. -/
  | otherSymThrew (m : Material) (hn : ∀ u, m ≠ Material.str u) (hp : P.pub m = Made.threw)
      (hs : P.sym m = Made.threw) : KeyMade P (Key.material m) none

/-- The list the membership test reads (clause 7). -/
inductive ListFor : Option (List (List Nat)) → KeyAt → List (List Nat) → Prop where
  /-- Clause 7: the caller's list. -/
  | given (l : List (List Nat)) (k : KeyAt) : ListFor (some l) k l
  /-- Clause 7: no caller's list and a key of type 'secret'. -/
  | hs (i : KeyInfo) (h : i.kind = KType.sym) : ListFor none (KeyAt.obj i) hsAlgs
  /-- Clause 7: no caller's list, not 'secret', and 'rsa' or 'rsa-pss'. -/
  | rsa (i : KeyInfo) (h1 : i.kind ≠ KType.sym) (h2 : i.asym = Asym.rsa ∨ i.asym = Asym.rsaPss) :
      ListFor none (KeyAt.obj i) rsaAlgs
  /-- Clause 7: no caller's list, not 'secret', neither 'rsa' nor 'rsa-pss', and 'ec'. -/
  | ec (i : KeyInfo) (h1 : i.kind ≠ KType.sym) (h2 : i.asym ≠ Asym.rsa) (h3 : i.asym ≠ Asym.rsaPss)
      (h4 : i.asym = Asym.ec) : ListFor none (KeyAt.obj i) ecAlgs
  /-- Clause 7: no caller's list and none of the above. -/
  | pub (i : KeyInfo) (h1 : i.kind ≠ KType.sym) (h2 : i.asym ≠ Asym.rsa) (h3 : i.asym ≠ Asym.rsaPss)
      (h4 : i.asym ≠ Asym.ec) : ListFor none (KeyAt.obj i) pubAlgs

/-- The decision's outcome: one case per exit and two for `keyTypeReadRaised`, whose read raises inside either
    test; each case carries its own test and the passing of every earlier one. The passing of clauses 2 to 4 is:
    signed with a key that counts as true, or unsigned with a key that counts as false and a caller's list. -/
inductive VerifiesAlg (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (alg : List Nat) : Outcome → Prop where
  /-- Clause 2 (with clause 1's flag): unsigned and the key counts as true. -/
  | signatureRequired (hs : hasSig = false) (hk : KeyTrue key) : VerifiesAlg P hasSig key algs alg
      Outcome.signatureRequired
  /-- Clause 3: signed and the key counts as false. -/
  | keyRequired (hs : hasSig = true) (hk : ¬ KeyTrue key) : VerifiesAlg P hasSig key algs alg
      Outcome.keyRequired
  /-- Clause 4: unsigned, the key counts as false, and no caller's list. -/
  | noneNotListed (hs : hasSig = false) (hk : ¬ KeyTrue key) (ha : algs = none) :
      VerifiesAlg P hasSig key algs alg Outcome.noneNotListed
  /-- Clause 6: the key was not made. -/
  | invalidKeyMaterial
      (hp : (hasSig = true ∧ KeyTrue key) ∨ (hasSig = false ∧ ¬ KeyTrue key ∧ algs ≠ none)) -- clauses 2 to 4
      (hm : KeyMade P key none) : -- clause 6
      VerifiesAlg P hasSig key algs alg Outcome.invalidKeyMaterial
  /-- Clause 8: the alg is no member of the list. -/
  | invalidAlgorithm (k : KeyAt) (l : List (List Nat))
      (hp : (hasSig = true ∧ KeyTrue key) ∨ (hasSig = false ∧ ¬ KeyTrue key ∧ algs ≠ none)) -- clauses 2 to 4
      (hm : KeyMade P key (some k)) -- clauses 5 and 6
      (hl : ListFor algs k l) -- clause 7
      (hn : alg ∉ l) : -- clause 8
      VerifiesAlg P hasSig key algs alg Outcome.invalidAlgorithm
  /-- Clause 9: an 'HS' alg with a KeyObject whose type is not 'secret'. -/
  | symmetricRequired (i : KeyInfo) (l : List (List Nat))
      (hp : (hasSig = true ∧ KeyTrue key) ∨ (hasSig = false ∧ ¬ KeyTrue key ∧ algs ≠ none)) -- clauses 2 to 4
      (hm : KeyMade P key (some (KeyAt.obj i))) -- clauses 5 and 6
      (hl : ListFor algs (KeyAt.obj i) l) -- clause 7
      (hin : alg ∈ l) -- clause 8
      (hh : [72, 83] <+: alg) (ht : i.kind ≠ KType.sym) : -- clause 9
      VerifiesAlg P hasSig key algs alg Outcome.symmetricRequired
  /-- Clause 11: an 'HS' alg with a key that is null or undefined. -/
  | hsReadRaised (l : List (List Nat))
      (hp : (hasSig = true ∧ KeyTrue key) ∨ (hasSig = false ∧ ¬ KeyTrue key ∧ algs ≠ none)) -- clauses 2 to 4
      (hm : KeyMade P key (some KeyAt.nullish)) -- clause 5
      (hl : ListFor algs KeyAt.nullish l) -- clause 7
      (hin : alg ∈ l) -- clause 8
      (hh : [72, 83] <+: alg) : -- clause 11
      VerifiesAlg P hasSig key algs alg Outcome.keyTypeReadRaised
  /-- Clause 10: an 'RS', 'PS' or 'ES' alg with a KeyObject whose type is not 'public'. -/
  | asymmetricRequired (i : KeyInfo) (l : List (List Nat))
      (hp : (hasSig = true ∧ KeyTrue key) ∨ (hasSig = false ∧ ¬ KeyTrue key ∧ algs ≠ none)) -- clauses 2 to 4
      (hm : KeyMade P key (some (KeyAt.obj i))) -- clauses 5 and 6
      (hl : ListFor algs (KeyAt.obj i) l) -- clause 7
      (hin : alg ∈ l) -- clause 8
      (h9 : ¬ ([72, 83] <+: alg ∧ i.kind ≠ KType.sym)) -- clause 9
      (hr : [82, 83] <+: alg ∨ [80, 83] <+: alg ∨ [69, 83] <+: alg) (ht : i.kind ≠ KType.pub) : -- clause 10
      VerifiesAlg P hasSig key algs alg Outcome.asymmetricRequired
  /-- Clause 11: an 'RS', 'PS' or 'ES' alg with a key that is null or undefined. -/
  | pubReadRaised (l : List (List Nat))
      (hp : (hasSig = true ∧ KeyTrue key) ∨ (hasSig = false ∧ ¬ KeyTrue key ∧ algs ≠ none)) -- clauses 2 to 4
      (hm : KeyMade P key (some KeyAt.nullish)) -- clause 5
      (hl : ListFor algs KeyAt.nullish l) -- clause 7
      (hin : alg ∈ l) -- clause 8
      (h9 : ¬ [72, 83] <+: alg) -- clauses 9 and 11
      (hr : [82, 83] <+: alg ∨ [80, 83] <+: alg ∨ [69, 83] <+: alg) : -- clause 11
      VerifiesAlg P hasSig key algs alg Outcome.keyTypeReadRaised
  /-- Clause 12: every test passed; the call goes on with the key as it stands. -/
  | checked (k : KeyAt) (l : List (List Nat))
      (hp : (hasSig = true ∧ KeyTrue key) ∨ (hasSig = false ∧ ¬ KeyTrue key ∧ algs ≠ none)) -- clauses 2 to 4
      (hm : KeyMade P key (some k)) -- clauses 5 and 6
      (hl : ListFor algs k l) -- clause 7
      (hin : alg ∈ l) -- clause 8
      (h9 : [72, 83] <+: alg → ∃ i, k = KeyAt.obj i ∧ i.kind = KType.sym) -- clauses 9 and 11
      (h10 : [82, 83] <+: alg ∨ [80, 83] <+: alg ∨ [69, 83] <+: alg →
        ∃ i, k = KeyAt.obj i ∧ i.kind = KType.pub) : -- clauses 10 and 11
      VerifiesAlg P hasSig key algs alg (Outcome.checked k)

/-! ## The interface for the conformance run -/

/-- Lines 120-130 over answers that may be absent: none where an answer read is absent. -/
def makeKeyAsked (Q : Asks) : Key → Option (Option KeyAt)
  | Key.nullish => some (some KeyAt.nullish)
  | Key.keyObject i => some (some (KeyAt.obj i))
  | Key.material m =>
    match Q.pub m with
    | none => none
    | some (Made.made i) => some (some (KeyAt.obj i))
    | some Made.threw =>
      match m with
      | Material.str u =>
        match Q.enc u with
        | none => none
        | some (Built.bytes b) =>
          match Q.sym ((Material.str u).symArg b) with
          | none => none
          | some (Made.made i) => some (some (KeyAt.obj i))
          | some Made.threw => some none
        | some Built.threw => some none
      | Material.buf b =>
        match Q.sym (Material.buf b) with
        | none => none
        | some (Made.made i) => some (some (KeyAt.obj i))
        | some Made.threw => some none
      | Material.other t =>
        match Q.sym (Material.other t) with
        | none => none
        | some (Made.made i) => some (some (KeyAt.obj i))
        | some Made.threw => some none

/-- The decision over answers that may be absent. -/
def verifyAlgAsked (Q : Asks) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat))) (alg : List Nat) :
    Option Outcome :=
  if !hasSig && key.truthy then some Outcome.signatureRequired
  else if hasSig && !key.truthy then some Outcome.keyRequired
  else if !hasSig && algs.isNone then some Outcome.noneNotListed
  else
    match makeKeyAsked Q key with
    | none => none
    | some none => some Outcome.invalidKeyMaterial
    | some (some k) => some (afterKey k algs alg)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ m a, Q.pub m = some a → P.pub m = a) ∧ (∀ m a, Q.sym m = some a → P.sym m = a) ∧
  (∀ u b, Q.enc u = some b → P.enc u = b)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { pub := fun m => some (P.pub m), sym := fun m => some (P.sym m), enc := fun u => some (P.enc u) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point: the decision over the recorded tables. -/
def verifyAlgRun (hasSig : Bool) (key : Key) (algs : Option (List (List Nat))) (alg : List Nat)
    (pub sym : List (Material × Made)) (enc : List (List Nat × Built)) : Option Outcome :=
  verifyAlgAsked { pub := ask pub, sym := ask sym, enc := ask enc } hasSig key algs alg

/-- P gives each row's answer. -/
def Covers (pub sym : List (Material × Made)) (enc : List (List Nat × Built)) (P : Params) : Prop :=
  (∀ m a, (m, a) ∈ pub → P.pub m = a) ∧ (∀ m a, (m, a) ∈ sym → P.sym m = a) ∧
  (∀ u b, (u, b) ∈ enc → P.enc u = b)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. Every code unit of the header's alg, of each member of a caller's list, and of a
    key that is a string is below 65536. The flag is not bounded, and the key is bounded in nothing else. -/
def inDomain (_hasSig : Bool) (key : Key) (algs : Option (List (List Nat))) (alg : List Nat) : Bool :=
  alg.all (fun u => decide (u < 65536)) &&
  (match algs with
   | none => true
   | some l => l.all (fun s => s.all (fun u => decide (u < 65536)))) &&
  (match key with
   | Key.material (Material.str u) => u.all (fun c => decide (c < 65536))
   | _ => true)

/-! ## Lemmas joining the helpers to the program -/

theorem keyTrue_iff (key : Key) : KeyTrue key ↔ key.truthy = true := by
  constructor
  · intro h
    cases h with
    | obj i => rfl
    | str u hu => cases u with
      | nil => exact absurd rfl hu
      | cons c r => rfl
    | buf b => rfl
    | other => rfl
  · intro h
    cases key with
    | nullish => simp [Key.truthy] at h
    | keyObject i => exact KeyTrue.obj i
    | material m =>
      cases m with
      | str u =>
        cases u with
        | nil => simp [Key.truthy] at h
        | cons c r => exact KeyTrue.str _ (by simp)
      | buf b => exact KeyTrue.buf b
      | other t =>
        cases t with
        | false => simp [Key.truthy] at h
        | true => exact KeyTrue.other

theorem keyMade_iff (P : Params) (key : Key) (r : Option KeyAt) : KeyMade P key r ↔ makeKey P key = r := by
  constructor
  · intro h
    cases h with
    | nullish => rfl
    | keyObject i => rfl
    | pubMade m i h => simp [makeKey, h]
    | strSymMade u b i hp he hs => simp [makeKey, hp, he, hs]
    | strSymThrew u b hp he hs => simp [makeKey, hp, he, hs]
    | strEncThrew u hp he => simp [makeKey, hp, he]
    | otherSymMade m i hn hp hs =>
      cases m with
      | str u => exact absurd rfl (hn u)
      | buf b => simp [makeKey, hp, hs]
      | other t => simp [makeKey, hp, hs]
    | otherSymThrew m hn hp hs =>
      cases m with
      | str u => exact absurd rfl (hn u)
      | buf b => simp [makeKey, hp, hs]
      | other t => simp [makeKey, hp, hs]
  · intro h
    subst h
    cases key with
    | nullish => exact KeyMade.nullish
    | keyObject i => exact KeyMade.keyObject i
    | material m =>
      cases hp : P.pub m with
      | made i => simp [makeKey, hp]; exact KeyMade.pubMade m i hp
      | threw =>
        cases m with
        | str u =>
          cases he : P.enc u with
          | bytes b =>
            cases hs : P.sym ((Material.str u).symArg b) with
            | made i =>
              simp only [makeKey, hp, he, hs]
              exact KeyMade.strSymMade u b i hp he hs
            | threw =>
              simp only [makeKey, hp, he, hs]
              exact KeyMade.strSymThrew u b hp he hs
          | threw =>
            simp only [makeKey, hp, he]
            exact KeyMade.strEncThrew u hp he
        | buf b =>
          cases hs : P.sym (Material.buf b) with
          | made i =>
            simp only [makeKey, hp, hs]
            exact KeyMade.otherSymMade _ i (by simp) hp hs
          | threw =>
            simp only [makeKey, hp, hs]
            exact KeyMade.otherSymThrew _ (by simp) hp hs
        | other t =>
          cases hs : P.sym (Material.other t) with
          | made i =>
            simp only [makeKey, hp, hs]
            exact KeyMade.otherSymMade _ i (by simp) hp hs
          | threw =>
            simp only [makeKey, hp, hs]
            exact KeyMade.otherSymThrew _ (by simp) hp hs

theorem listFor_iff (algs : Option (List (List Nat))) (k : KeyAt) (l : List (List Nat)) :
    ListFor algs k l ↔ listOf k algs = some l := by
  constructor
  · intro h
    cases h with
    | given l k => rfl
    | hs i h => simp [listOf, h]
    | rsa i h1 h2 =>
      rcases h2 with h2 | h2 <;> simp [listOf, h1, h2]
    | ec i h1 h2 h3 h4 => simp [listOf, h1, h4]
    | pub i h1 h2 h3 h4 => simp [listOf, h1, h2, h3, h4]
  · intro h
    cases algs with
    | some l' =>
      simp [listOf] at h
      subst h
      exact ListFor.given _ _
    | none =>
      cases k with
      | nullish => simp [listOf] at h
      | obj i =>
        simp only [listOf, Option.some.injEq] at h
        subst h
        by_cases h1 : i.kind = KType.sym
        · simp [h1]; exact ListFor.hs i h1
        · by_cases h2 : i.asym = Asym.rsa ∨ i.asym = Asym.rsaPss
          · simp [h1, h2]; exact ListFor.rsa i h1 h2
          · have h2a : i.asym ≠ Asym.rsa := fun e => h2 (Or.inl e)
            have h2b : i.asym ≠ Asym.rsaPss := fun e => h2 (Or.inr e)
            by_cases h4 : i.asym = Asym.ec
            · simp [h1, h4]; exact ListFor.ec i h1 h2a h2b h4
            · simp [h1, h2a, h2b, h4]; exact ListFor.pub i h1 h2a h2b h4

theorem pubPrefix_iff (alg : List Nat) :
    (List.isPrefixOf [82, 83] alg || List.isPrefixOf [80, 83] alg || List.isPrefixOf [69, 83] alg) = true ↔
      ([82, 83] <+: alg ∨ [80, 83] <+: alg ∨ [69, 83] <+: alg) := by
  simp [List.isPrefixOf_iff_prefix, or_assoc]

theorem hs_not_pub (alg : List Nat) (h : [72, 83] <+: alg) :
    ¬ ([82, 83] <+: alg ∨ [80, 83] <+: alg ∨ [69, 83] <+: alg) := by
  obtain ⟨t, rfl⟩ := h
  simp [List.prefix_iff_eq_take]

/-- The passing of clauses 2 to 4, in the program's terms. -/
theorem pass_iff (hasSig : Bool) (key : Key) (algs : Option (List (List Nat))) :
    ((hasSig = true ∧ KeyTrue key) ∨ (hasSig = false ∧ ¬ KeyTrue key ∧ algs ≠ none)) ↔
      ((!hasSig && key.truthy) = false ∧ (hasSig && !key.truthy) = false ∧ (!hasSig && algs.isNone) = false) := by
  rw [keyTrue_iff]
  cases hasSig <;> cases key.truthy <;> cases algs <;> simp

/-! ## The join -/

/-- The part after the key: from the program's value to the Prop. -/
theorem afterKey_spec (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (alg : List Nat) (k : KeyAt)
    (hp : (hasSig = true ∧ KeyTrue key) ∨ (hasSig = false ∧ ¬ KeyTrue key ∧ algs ≠ none))
    (hm : KeyMade P key (some k)) (hl0 : listOf k algs ≠ none) :
    VerifiesAlg P hasSig key algs alg (afterKey k algs alg) := by
  cases hlo : listOf k algs with
  | none => exact absurd hlo hl0
  | some l =>
    have hl : ListFor algs k l := (listFor_iff algs k l).mpr hlo
    simp only [afterKey, hlo]
    by_cases hin : alg ∈ l
    · have hc : l.contains alg = true := by simp [hin]
      simp only [hc, ↓reduceIte]
      by_cases hh : [72, 83] <+: alg
      · have hhb : List.isPrefixOf [72, 83] alg = true := (List.isPrefixOf_iff_prefix).mpr hh
        have hnp := hs_not_pub alg hh
        have hpb : (List.isPrefixOf [82, 83] alg || List.isPrefixOf [80, 83] alg ||
            List.isPrefixOf [69, 83] alg) = false := by
          cases e : (List.isPrefixOf [82, 83] alg || List.isPrefixOf [80, 83] alg ||
            List.isPrefixOf [69, 83] alg) with
          | false => rfl
          | true => exact absurd ((pubPrefix_iff alg).mp e) hnp
        cases k with
        | nullish =>
          simp only [typeTests, hhb, ite_true]
          exact VerifiesAlg.hsReadRaised l hp hm hl hin hh
        | obj i =>
          by_cases hk : i.kind = KType.sym
          · simp only [typeTests, hhb, ite_true, hk, bne_self_eq_false, Bool.false_eq_true, ite_false,
              secondTest, hpb]
            exact VerifiesAlg.checked _ l hp hm hl hin (fun _ => ⟨i, rfl, hk⟩)
              (fun h => absurd h hnp)
          · have hkb : (i.kind != KType.sym) = true := by simp [hk]
            simp only [typeTests, hhb, ite_true, hkb]
            exact VerifiesAlg.symmetricRequired i l hp hm hl hin hh hk
      · have hhb : List.isPrefixOf [72, 83] alg = false := by
          cases e : List.isPrefixOf [72, 83] alg with
          | false => rfl
          | true => exact absurd ((List.isPrefixOf_iff_prefix).mp e) hh
        by_cases hr : [82, 83] <+: alg ∨ [80, 83] <+: alg ∨ [69, 83] <+: alg
        · have hrb := (pubPrefix_iff alg).mpr hr
          cases k with
          | nullish =>
            simp only [typeTests, hhb, Bool.false_eq_true, ite_false, secondTest, hrb, ite_true]
            exact VerifiesAlg.pubReadRaised l hp hm hl hin hh hr
          | obj i =>
            by_cases hk : i.kind = KType.pub
            · simp only [typeTests, hhb, Bool.false_eq_true, ite_false, secondTest, hrb, ite_true, hk,
                bne_self_eq_false]
              exact VerifiesAlg.checked _ l hp hm hl hin (fun h => absurd h hh) (fun _ => ⟨i, rfl, hk⟩)
            · have hkb : (i.kind != KType.pub) = true := by simp [hk]
              simp only [typeTests, hhb, Bool.false_eq_true, ite_false, secondTest, hrb, ite_true, hkb]
              exact VerifiesAlg.asymmetricRequired i l hp hm hl hin (fun h => hh h.1) hr hk
        · have hrb : (List.isPrefixOf [82, 83] alg || List.isPrefixOf [80, 83] alg ||
              List.isPrefixOf [69, 83] alg) = false := by
            cases e : (List.isPrefixOf [82, 83] alg || List.isPrefixOf [80, 83] alg ||
              List.isPrefixOf [69, 83] alg) with
            | false => rfl
            | true => exact absurd ((pubPrefix_iff alg).mp e) hr
          simp only [typeTests, hhb, Bool.false_eq_true, ite_false, secondTest, hrb]
          exact VerifiesAlg.checked _ l hp hm hl hin (fun h => absurd h hh) (fun h => absurd h hr)
    · have hc : l.contains alg = false := by simp [hin]
      simp only [hc, Bool.false_eq_true, ↓reduceIte]
      exact VerifiesAlg.invalidAlgorithm k l hp hm hl hin

theorem verifyAlg_iff (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (alg : List Nat) (o : Outcome) :
    verifyAlg P hasSig key algs alg = o ↔ VerifiesAlg P hasSig key algs alg o := by
  constructor
  · intro h
    subst h
    cases hs : hasSig <;> cases ht : key.truthy
    · -- unsigned, key false
      have hk : ¬ KeyTrue key := by rw [keyTrue_iff, ht]; simp
      cases ha : algs with
      | none =>
        simp only [verifyAlg, ht, Bool.not_false, Bool.and_true, Bool.and_false, Bool.false_eq_true,
          ite_false, Option.isNone_none, ite_true]
        exact VerifiesAlg.noneNotListed rfl hk rfl
      | some l =>
        have hp : (false = true ∧ KeyTrue key) ∨ (false = false ∧ ¬ KeyTrue key ∧ some l ≠ none) :=
          Or.inr ⟨rfl, hk, by simp⟩
        simp only [verifyAlg, ht, Bool.not_false, Bool.and_true, Bool.and_false, Bool.false_eq_true,
          ite_false, Option.isNone_some]
        cases hm : makeKey P key with
        | none => exact VerifiesAlg.invalidKeyMaterial hp ((keyMade_iff P key none).mpr hm)
        | some k =>
          exact afterKey_spec P false key (some l) alg k hp ((keyMade_iff P key _).mpr hm) (by simp [listOf])
    · -- unsigned, key true
      simp only [verifyAlg, ht, Bool.not_false, Bool.and_true, ite_true]
      exact VerifiesAlg.signatureRequired rfl ((keyTrue_iff key).mpr ht)
    · -- signed, key false
      have hk : ¬ KeyTrue key := by rw [keyTrue_iff, ht]; simp
      simp only [verifyAlg, ht, Bool.not_true, Bool.and_false, Bool.false_eq_true, ite_false,
        Bool.not_false, Bool.and_true, ite_true]
      exact VerifiesAlg.keyRequired rfl hk
    · -- signed, key true
      have hkt : KeyTrue key := (keyTrue_iff key).mpr ht
      have hp : (true = true ∧ KeyTrue key) ∨ (true = false ∧ ¬ KeyTrue key ∧ algs ≠ none) :=
        Or.inl ⟨rfl, hkt⟩
      simp only [verifyAlg, ht, Bool.not_true, Bool.and_false, Bool.false_eq_true, ite_false,
        Bool.and_true, Bool.false_and]
      cases hm : makeKey P key with
      | none => exact VerifiesAlg.invalidKeyMaterial hp ((keyMade_iff P key none).mpr hm)
      | some k =>
        have hkm : KeyMade P key (some k) := (keyMade_iff P key _).mpr hm
        apply afterKey_spec P true key algs alg k hp hkm
        cases algs with
        | some l => simp [listOf]
        | none =>
          cases k with
          | obj i => simp [listOf]
          | nullish =>
            -- a key that stands as null was null as the caller passed it, and counts as false
            cases hkm
            exact absurd hkt (by rw [keyTrue_iff]; simp [Key.truthy])
  · intro h
    cases h with
    | signatureRequired hs hk =>
      have ht := (keyTrue_iff key).mp hk
      subst hs
      simp [verifyAlg, ht]
    | keyRequired hs hk =>
      have ht : key.truthy = false := by
        cases e : key.truthy with
        | false => rfl
        | true => exact absurd ((keyTrue_iff key).mpr e) hk
      subst hs
      simp [verifyAlg, ht]
    | noneNotListed hs hk ha =>
      have ht : key.truthy = false := by
        cases e : key.truthy with
        | false => rfl
        | true => exact absurd ((keyTrue_iff key).mpr e) hk
      subst hs; subst ha
      simp [verifyAlg, ht]
    | invalidKeyMaterial hp hm =>
      obtain ⟨h1, h2, h3⟩ := (pass_iff hasSig key algs).mp hp
      have hm' := (keyMade_iff P key none).mp hm
      simp only [verifyAlg, h1, h2, h3, Bool.false_eq_true, ite_false, hm']
    | invalidAlgorithm k l hp hm hl hn =>
      obtain ⟨h1, h2, h3⟩ := (pass_iff hasSig key algs).mp hp
      have hm' := (keyMade_iff P key _).mp hm
      have hl' := (listFor_iff algs k l).mp hl
      have hc : l.contains alg = false := by simp [hn]
      simp only [verifyAlg, h1, h2, h3, Bool.false_eq_true, ite_false, hm', afterKey, hl', hc]
    | symmetricRequired i l hp hm hl hin hh ht =>
      obtain ⟨h1, h2, h3⟩ := (pass_iff hasSig key algs).mp hp
      have hm' := (keyMade_iff P key _).mp hm
      have hl' := (listFor_iff algs _ l).mp hl
      have hc : l.contains alg = true := by simp [hin]
      have hhb : List.isPrefixOf [72, 83] alg = true := (List.isPrefixOf_iff_prefix).mpr hh
      have hkb : (i.kind != KType.sym) = true := by simp [ht]
      simp only [verifyAlg, h1, h2, h3, Bool.false_eq_true, ite_false, hm', afterKey, hl', hc, ite_true,
        typeTests, hhb, hkb]
    | hsReadRaised l hp hm hl hin hh =>
      obtain ⟨h1, h2, h3⟩ := (pass_iff hasSig key algs).mp hp
      have hm' := (keyMade_iff P key _).mp hm
      have hl' := (listFor_iff algs _ l).mp hl
      have hc : l.contains alg = true := by simp [hin]
      have hhb : List.isPrefixOf [72, 83] alg = true := (List.isPrefixOf_iff_prefix).mpr hh
      simp only [verifyAlg, h1, h2, h3, Bool.false_eq_true, ite_false, hm', afterKey, hl', hc, ite_true,
        typeTests, hhb]
    | asymmetricRequired i l hp hm hl hin h9 hr ht =>
      obtain ⟨h1, h2, h3⟩ := (pass_iff hasSig key algs).mp hp
      have hm' := (keyMade_iff P key _).mp hm
      have hl' := (listFor_iff algs _ l).mp hl
      have hc : l.contains alg = true := by simp [hin]
      have hh : ¬ [72, 83] <+: alg := fun h => hs_not_pub alg h hr
      have hhb : List.isPrefixOf [72, 83] alg = false := by
        cases e : List.isPrefixOf [72, 83] alg with
        | false => rfl
        | true => exact absurd ((List.isPrefixOf_iff_prefix).mp e) hh
      have hrb := (pubPrefix_iff alg).mpr hr
      have hkb : (i.kind != KType.pub) = true := by simp [ht]
      simp only [verifyAlg, h1, h2, h3, Bool.false_eq_true, ite_false, hm', afterKey, hl', hc, ite_true,
        typeTests, hhb, secondTest, hrb, hkb]
    | pubReadRaised l hp hm hl hin h9 hr =>
      obtain ⟨h1, h2, h3⟩ := (pass_iff hasSig key algs).mp hp
      have hm' := (keyMade_iff P key _).mp hm
      have hl' := (listFor_iff algs _ l).mp hl
      have hc : l.contains alg = true := by simp [hin]
      have hhb : List.isPrefixOf [72, 83] alg = false := by
        cases e : List.isPrefixOf [72, 83] alg with
        | false => rfl
        | true => exact absurd ((List.isPrefixOf_iff_prefix).mp e) h9
      have hrb := (pubPrefix_iff alg).mpr hr
      simp only [verifyAlg, h1, h2, h3, Bool.false_eq_true, ite_false, hm', afterKey, hl', hc, ite_true,
        typeTests, hhb, secondTest, hrb]
    | checked k l hp hm hl hin h9 h10 =>
      obtain ⟨h1, h2, h3⟩ := (pass_iff hasSig key algs).mp hp
      have hm' := (keyMade_iff P key _).mp hm
      have hl' := (listFor_iff algs _ l).mp hl
      have hc : l.contains alg = true := by simp [hin]
      simp only [verifyAlg, h1, h2, h3, Bool.false_eq_true, ite_false, hm', afterKey, hl', hc, ite_true]
      by_cases hh : [72, 83] <+: alg
      · obtain ⟨i, rfl, hk⟩ := h9 hh
        have hhb : List.isPrefixOf [72, 83] alg = true := (List.isPrefixOf_iff_prefix).mpr hh
        have hpb : (List.isPrefixOf [82, 83] alg || List.isPrefixOf [80, 83] alg ||
            List.isPrefixOf [69, 83] alg) = false := by
          cases e : (List.isPrefixOf [82, 83] alg || List.isPrefixOf [80, 83] alg ||
            List.isPrefixOf [69, 83] alg) with
          | false => rfl
          | true => exact absurd ((pubPrefix_iff alg).mp e) (hs_not_pub alg hh)
        simp only [typeTests, hhb, ite_true, hk, bne_self_eq_false, Bool.false_eq_true, ite_false,
          secondTest, hpb]
      · have hhb : List.isPrefixOf [72, 83] alg = false := by
          cases e : List.isPrefixOf [72, 83] alg with
          | false => rfl
          | true => exact absurd ((List.isPrefixOf_iff_prefix).mp e) hh
        by_cases hr : [82, 83] <+: alg ∨ [80, 83] <+: alg ∨ [69, 83] <+: alg
        · obtain ⟨i, rfl, hk⟩ := h10 hr
          have hrb := (pubPrefix_iff alg).mpr hr
          simp only [typeTests, hhb, Bool.false_eq_true, ite_false, secondTest, hrb, ite_true, hk,
            bne_self_eq_false]
        · have hrb : (List.isPrefixOf [82, 83] alg || List.isPrefixOf [80, 83] alg ||
              List.isPrefixOf [69, 83] alg) = false := by
            cases e : (List.isPrefixOf [82, 83] alg || List.isPrefixOf [80, 83] alg ||
              List.isPrefixOf [69, 83] alg) with
            | false => rfl
            | true => exact absurd ((pubPrefix_iff alg).mp e) hr
          simp only [typeTests, hhb, Bool.false_eq_true, ite_false, secondTest, hrb]

/-! ## The interface theorems -/

theorem makeKeyAsked_sound (Q : Asks) (P : Params) (key : Key) (r : Option KeyAt)
    (h : makeKeyAsked Q key = some r) (hA : Agrees Q P) : makeKey P key = r := by
  obtain ⟨hp, hs, he⟩ := hA
  cases key with
  | nullish => simp [makeKeyAsked] at h; simp [makeKey, h]
  | keyObject i => simp [makeKeyAsked] at h; simp [makeKey, h]
  | material m =>
    simp only [makeKeyAsked] at h
    split at h
    · simp at h
    · rename_i i hq
      simp only [makeKey, hp m _ hq]
      simpa using h
    · rename_i hq
      have hp' := hp m _ hq
      cases m with
      | str u =>
        simp only at h
        split at h
        · simp at h
        · rename_i b hqe
          have he' := he u _ hqe
          split at h
          · simp at h
          · rename_i i hqs
            simp only [makeKey, hp', he', hs _ _ hqs]
            simpa using h
          · rename_i hqs
            simp only [makeKey, hp', he', hs _ _ hqs]
            simpa using h
        · rename_i hqe
          simp only [makeKey, hp', he u _ hqe]
          simpa using h
      | buf b =>
        simp only at h
        split at h
        · simp at h
        · rename_i i hqs
          simp only [makeKey, hp', hs _ _ hqs]
          simpa using h
        · rename_i hqs
          simp only [makeKey, hp', hs _ _ hqs]
          simpa using h
      | other t =>
        simp only at h
        split at h
        · simp at h
        · rename_i i hqs
          simp only [makeKey, hp', hs _ _ hqs]
          simpa using h
        · rename_i hqs
          simp only [makeKey, hp', hs _ _ hqs]
          simpa using h

theorem verifyAlgAsked_sound (P : Params) (Q : Asks) (hasSig : Bool) (key : Key)
    (algs : Option (List (List Nat))) (alg : List Nat) (o : Outcome)
    (h : verifyAlgAsked Q hasSig key algs alg = some o) (hA : Agrees Q P) : verifyAlg P hasSig key algs alg = o := by
  unfold verifyAlgAsked at h
  unfold verifyAlg
  split
  · rename_i c1; simp only [c1, ite_true, Option.some.injEq] at h; exact h
  · rename_i c1
    split
    · rename_i c2; simp only [c1, c2, ite_true, ite_false, Bool.false_eq_true, Option.some.injEq] at h; exact h
    · rename_i c2
      split
      · rename_i c3
        simp only [c1, c2, c3, ite_true, ite_false, Bool.false_eq_true, Option.some.injEq] at h; exact h
      · rename_i c3
        simp only [c1, c2, c3, ite_false, Bool.false_eq_true] at h
        split at h
        · simp at h
        · rename_i hq
          rw [makeKeyAsked_sound Q P key none hq hA]
          simpa using h
        · rename_i k hq
          rw [makeKeyAsked_sound Q P key (some k) hq hA]
          simpa using h

theorem makeKeyAsked_total (P : Params) (key : Key) : makeKeyAsked P.asks key = some (makeKey P key) := by
  cases key with
  | nullish => rfl
  | keyObject i => rfl
  | material m =>
    cases hp : P.pub m with
    | made i => simp [makeKeyAsked, makeKey, Params.asks, hp]
    | threw =>
      cases m with
      | str u =>
        cases he : P.enc u with
        | bytes b =>
          cases hs : P.sym ((Material.str u).symArg b) with
          | made i => simp only [makeKeyAsked, makeKey, Params.asks, hp, he, hs]
          | threw => simp only [makeKeyAsked, makeKey, Params.asks, hp, he, hs]
        | threw => simp only [makeKeyAsked, makeKey, Params.asks, hp, he]
      | buf b =>
        cases hs : P.sym (Material.buf b) with
        | made i => simp only [makeKeyAsked, makeKey, Params.asks, hp, hs]
        | threw => simp only [makeKeyAsked, makeKey, Params.asks, hp, hs]
      | other t =>
        cases hs : P.sym (Material.other t) with
        | made i => simp only [makeKeyAsked, makeKey, Params.asks, hp, hs]
        | threw => simp only [makeKeyAsked, makeKey, Params.asks, hp, hs]

theorem verifyAlgAsked_total (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (alg : List Nat) : verifyAlgAsked P.asks hasSig key algs alg = some (verifyAlg P hasSig key algs alg) := by
  unfold verifyAlgAsked verifyAlg
  rw [makeKeyAsked_total P key]
  split
  · rfl
  · split
    · rfl
    · split
      · rfl
      · cases makeKey P key <;> rfl

/-- The lookup lemma: an answer the table gives is one of its rows. -/
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    simp only [ask] at h
    split at h
    · rename_i hk
      subst hk
      simp only [Option.some.injEq] at h
      subst h
      exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (ih h)

theorem verifyAlgRun_sound (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (alg : List Nat) (pub sym : List (Material × Made)) (enc : List (List Nat × Built)) (o : Outcome)
    (h : verifyAlgRun hasSig key algs alg pub sym enc = some o) (hC : Covers pub sym enc P) :
    verifyAlg P hasSig key algs alg = o := by
  obtain ⟨hp, hs, he⟩ := hC
  apply verifyAlgAsked_sound P _ hasSig key algs alg o h
  refine ⟨?_, ?_, ?_⟩
  · intro m a hq; exact hp m a (ask_mem pub m a hq)
  · intro m a hq; exact hs m a (ask_mem sym m a hq)
  · intro u b hq; exact he u b (ask_mem enc u b hq)

/-! ## The named theorems -/

theorem checked_listed (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (alg : List Nat) (k : KeyAt) (h : verifyAlg P hasSig key algs alg = Outcome.checked k) :
    (∃ l, algs = some l ∧ alg ∈ l) ∨
    (algs = none ∧ ∃ i, k = KeyAt.obj i ∧
      ((i.kind = KType.sym ∧ alg ∈ hsAlgs) ∨
       (i.kind ≠ KType.sym ∧ (i.asym = Asym.rsa ∨ i.asym = Asym.rsaPss) ∧ alg ∈ rsaAlgs) ∨
       (i.kind ≠ KType.sym ∧ i.asym = Asym.ec ∧ alg ∈ ecAlgs) ∨
       (i.kind ≠ KType.sym ∧ i.asym ≠ Asym.rsa ∧ i.asym ≠ Asym.rsaPss ∧ i.asym ≠ Asym.ec ∧
         alg ∈ pubAlgs))) := by
  have hv := (verifyAlg_iff P hasSig key algs alg _).mp h
  cases hv with
  | checked _ l hp hm hl hin h9 h10 =>
    cases hl with
    | given l _ => exact Or.inl ⟨l, rfl, hin⟩
    | hs i hk => exact Or.inr ⟨rfl, i, rfl, Or.inl ⟨hk, hin⟩⟩
    | rsa i h1 h2 => exact Or.inr ⟨rfl, i, rfl, Or.inr (Or.inl ⟨h1, h2, hin⟩)⟩
    | ec i h1 h2 h3 h4 => exact Or.inr ⟨rfl, i, rfl, Or.inr (Or.inr (Or.inl ⟨h1, h4, hin⟩))⟩
    | pub i h1 h2 h3 h4 => exact Or.inr ⟨rfl, i, rfl, Or.inr (Or.inr (Or.inr ⟨h1, h2, h3, h4, hin⟩))⟩

theorem checked_keyType (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (alg : List Nat) (k : KeyAt) (h : verifyAlg P hasSig key algs alg = Outcome.checked k) :
    ([72, 83] <+: alg → ∃ i, k = KeyAt.obj i ∧ i.kind = KType.sym) ∧
    ([82, 83] <+: alg ∨ [80, 83] <+: alg ∨ [69, 83] <+: alg → ∃ i, k = KeyAt.obj i ∧ i.kind = KType.pub) := by
  have hv := (verifyAlg_iff P hasSig key algs alg _).mp h
  cases hv with
  | checked _ l hp hm hl hin h9 h10 => exact ⟨h9, h10⟩

theorem unsigned_checked (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (alg : List Nat) (k : KeyAt) (hs : hasSig = false)
    (h : verifyAlg P hasSig key algs alg = Outcome.checked k) :
    key.truthy = false ∧ ∃ l, algs = some l ∧ alg ∈ l := by
  have hv := (verifyAlg_iff P hasSig key algs alg _).mp h
  cases hv with
  | checked _ l hp hm hl hin h9 h10 =>
    rcases hp with ⟨h1, _⟩ | ⟨_, hk, ha⟩
    · rw [hs] at h1; cases h1
    · refine ⟨?_, ?_⟩
      · cases e : key.truthy with
        | false => rfl
        | true => exact absurd ((keyTrue_iff key).mpr e) hk
      · cases hl with
        | given l _ => exact ⟨l, rfl, hin⟩
        | hs i _ => exact absurd rfl ha
        | rsa i _ _ => exact absurd rfl ha
        | ec i _ _ _ _ => exact absurd rfl ha
        | pub i _ _ _ _ => exact absurd rfl ha

theorem none_needs_list (P : Params) (hasSig : Bool) (key : Key) (algs : Option (List (List Nat)))
    (h : algs = none) (k : KeyAt) : verifyAlg P hasSig key algs noneAlg ≠ Outcome.checked k := by
  intro hc
  have hv := (verifyAlg_iff P hasSig key algs noneAlg _).mp hc
  subst h
  cases hv with
  | checked _ l hp hm hl hin h9 h10 =>
    cases hl with
    | hs i _ => simp [hsAlgs, noneAlg] at hin
    | rsa i _ _ => simp [rsaAlgs, noneAlg] at hin
    | ec i _ _ _ _ => simp [ecAlgs, noneAlg] at hin
    | pub i _ _ _ _ => simp [pubAlgs, noneAlg] at hin

end Assure.JsonwebtokenVerifyAlg
