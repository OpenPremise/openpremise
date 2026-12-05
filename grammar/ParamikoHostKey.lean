/-
M-PARAMIKO-HOSTKEY: the host-key block of `paramiko.client.SSHClient.connect` at paramiko 5.1.0
(`paramiko/client.py` lines 405-460). The two stores, the transport's preferred key types, the assignment,
the key exchange, the call for the server's key, the comparison of two keys and the policy are parameters.
The statement and its citations are in `premises/nodes/M-PARAMIKO-HOSTKEY/CITATION.json`.
-/

namespace Assure.ParamikoHostKey

/-- A host key as the run records it: the run's label for the key object, and the text its `get_name`
    gives, as code points. -/
structure Key where
  id : Nat
  name : List Nat
  deriving Repr, DecidableEq

/-- What a store's `get` on the lookup name did. -/
inductive Lookup where
  | got (v : Option (Key × List Key))  -- it returned None, or a view: its matched entries' keys, the first apart
  | raised                             -- it raised
  deriving Repr, DecidableEq

/-- What the call on the transport for the server's key did. -/
inductive ServerKey where
  | got (k : Key)      -- it returned this key
  | raised             -- it raised
  deriving Repr, DecidableEq

/-- The outside step whose exception leaves the call. -/
inductive Step where
  | sysLookup          -- clause 2: the system store's get on the lookup name
  | localLookup        -- clause 3: the local store's get on the lookup name
  | setKeyTypes        -- clause 7: the assignment of the preferred key types
  | startClient        -- clause 8: the key exchange
  | serverKey          -- clause 9: the call for the server's key
  | policy             -- clause 10: the policy's call for an unknown host
  deriving Repr, DecidableEq

inductive Outcome where
  | rsaNoSha2                          -- clause 6: the bare Exception
  | raisedAt (s : Step)                -- clauses 2, 3 and 7 to 10: that step's own exception, unchanged
  | badHostKey (got expected : Nat)    -- clauses 12 and 13: BadHostKeyException, by the keys' labels
  | passed                             -- clauses 10 and 13: the call goes on past the block
  deriving Repr, DecidableEq

/-- `ssh-rsa`, as code points. -/
def rsaName : List Nat := [115, 115, 104, 45, 114, 115, 97]
/-- `rsa-sha2-512`, as code points. -/
def sha512Name : List Nat := [114, 115, 97, 45, 115, 104, 97, 50, 45, 53, 49, 50]
/-- `rsa-sha2-256`, as code points. -/
def sha256Name : List Nat := [114, 115, 97, 45, 115, 104, 97, 50, 45, 50, 53, 54]

structure Params where
  sysLookup   : List Nat → Lookup                    -- the system store's get on the lookup name
  localLookup : List Nat → Lookup                    -- the local store's get on the lookup name
  keyTypes    : Unit → List (List Nat)               -- the transport's preferred key types, as read: one row
  setKeyTypes : List (List Nat) → Bool               -- the assignment of a list: true, it returned
  startClient : Bool                                 -- the key exchange: true, it returned
  serverKey   : ServerKey                            -- the call for the server's key
  differ      : Key → Key → Bool                     -- our_key != server_key, for a stored key
  policy      : List Nat → Key → Bool                -- the policy's call: true, it returned

structure Asks where
  sysLookup   : List Nat → Option Lookup
  localLookup : List Nat → Option Lookup
  keyTypes    : Unit → Option (List (List Nat))
  setKeyTypes : List (List Nat) → Option Bool
  startClient : Option Bool
  serverKey   : Option ServerKey
  differ      : Key → Key → Option Bool
  policy      : List Nat → Key → Option Bool

/-- Clause 1: the name the stores are asked for. -/
def lookupName (host : List Nat) (port : Nat) : List Nat :=
  if port = 22 then host else [91] ++ host ++ [93, 58] ++ (Nat.toDigits 10 port).map Char.toNat

/-- Clause 11: the first stored key whose name is n. -/
def firstNamed (n : List Nat) : List Key → Option Key
  | [] => none
  | k :: r => if k.name = n then some k else firstNamed n r

/-- Clause 6: the key type put first; none where `ssh-rsa` has neither replacement. -/
def preferred (kts : List (List Nat)) (t : List Nat) : Option (List Nat) :=
  if t = rsaName then
    (if sha512Name ∈ kts then some sha512Name else if sha256Name ∈ kts then some sha256Name else none)
  else some t

/-- Clause 7: the list the transport is asked to take. -/
def written (kts : List (List Nat)) (t : List Nat) : List (List Nat) :=
  t :: kts.filter (fun x => decide (x ≠ t))

/-! ## The program, from the control flow of lines 405-460 -/

/-- Lines 443-450, with no view: the key exchange, the call for the server's key, then the policy. -/
def unknownHost (P : Params) (name : List Nat) : Outcome :=
  if P.startClient then
    match P.serverKey with
    | ServerKey.raised => Outcome.raisedAt Step.serverKey
    | ServerKey.got sk =>
      if P.policy name sk then Outcome.passed else Outcome.raisedAt Step.policy
  else Outcome.raisedAt Step.startClient

/-- Lines 427-460, with a view whose first key is `first`: the first type and its replacement, the
    assignment, the key exchange, the call for the server's key, the stored key of that type and the
    comparison. -/
def knownHost (P : Params) (first : Key) (rest : List Key) : Outcome :=
  match preferred (P.keyTypes ()) first.name with
  | none => Outcome.rsaNoSha2
  | some t =>
    if P.setKeyTypes (written (P.keyTypes ()) t) then
      if P.startClient then
        match P.serverKey with
        | ServerKey.raised => Outcome.raisedAt Step.serverKey
        | ServerKey.got sk =>
          match firstNamed sk.name (first :: rest) with
          | none => Outcome.badHostKey sk.id first.id
          | some k => if P.differ k sk then Outcome.badHostKey sk.id k.id else Outcome.passed
      else Outcome.raisedAt Step.startClient
    else Outcome.raisedAt Step.setKeyTypes

/-- The block: the lookup name, the system store, the local store where the system store answered None,
    then the path with a view or the path with none. -/
def hostKeyCheck (P : Params) (host : List Nat) (port : Nat) : Outcome :=
  match P.sysLookup (lookupName host port) with
  | Lookup.raised => Outcome.raisedAt Step.sysLookup
  | Lookup.got (some (first, rest)) => knownHost P first rest
  | Lookup.got none =>
    match P.localLookup (lookupName host port) with
    | Lookup.raised => Outcome.raisedAt Step.localLookup
    | Lookup.got (some (first, rest)) => knownHost P first rest
    | Lookup.got none => unknownHost P (lookupName host port)

/-! ## The Prop, from the statement's clauses -/

/-- Clause 4: the view the call goes on with is `v`: the system store's answer, or, where that is None,
    the local store's. -/
def ViewIs (P : Params) (n : List Nat) (v : Key × List Key) : Prop :=
  P.sysLookup n = Lookup.got (some v) ∨
    (P.sysLookup n = Lookup.got none ∧ P.localLookup n = Lookup.got (some v))

/-- Clause 4: there is no view: both stores answered None. -/
def NoView (P : Params) (n : List Nat) : Prop :=
  P.sysLookup n = Lookup.got none ∧ P.localLookup n = Lookup.got none

/-- Clause 6: the first type `t` becomes `u`: kept when it is not `ssh-rsa`, else `rsa-sha2-512` when that
    is among the preferred types, else `rsa-sha2-256` when that is. -/
def Replaced (kts : List (List Nat)) (t u : List Nat) : Prop :=
  (t ≠ rsaName ∧ u = t) ∨ (t = rsaName ∧ sha512Name ∈ kts ∧ u = sha512Name) ∨
    (t = rsaName ∧ sha512Name ∉ kts ∧ sha256Name ∈ kts ∧ u = sha256Name)

/-- Clause 6: the first type is `ssh-rsa` and neither replacement is among the preferred types. -/
def NoReplacement (kts : List (List Nat)) (t : List Nat) : Prop :=
  t = rsaName ∧ sha512Name ∉ kts ∧ sha256Name ∉ kts

/-- Clause 11: `k` is the first key of the list whose name is `n`. -/
inductive FirstOfName (n : List Nat) : List Key → Key → Prop where
  /-- Clause 11: the head has the name. -/
  | here (k : Key) (r : List Key) : k.name = n → FirstOfName n (k :: r) k
  /-- Clause 11: the head has another name, and the key is the first of the rest. -/
  | there (x k : Key) (r : List Key) : x.name ≠ n → FirstOfName n r k → FirstOfName n (x :: r) k

/-- Clause 11: no key of the list has the name `n`. -/
def NoneOfName (n : List Nat) (l : List Key) : Prop := ∀ x, x ∈ l → x.name ≠ n

/-- Clauses 4 to 7: the call reaches the key exchange: with no view, or with a view whose first type was
    replaced and whose assignment returned. -/
def ReachesKex (P : Params) (n : List Nat) : Prop :=
  NoView P n ∨ ∃ v u, ViewIs P n v ∧ Replaced (P.keyTypes ()) v.1.name u ∧
    P.setKeyTypes (written (P.keyTypes ()) u) = true

/-- The Prop: one case per exit, in the statement's order. -/
inductive ChecksHostKey (P : Params) (host : List Nat) (port : Nat) : Outcome → Prop where
  /-- Clauses 1 and 2: the system store's get on the lookup name raised. -/
  | sysRaised :
      P.sysLookup (lookupName host port) = Lookup.raised →
      ChecksHostKey P host port (Outcome.raisedAt Step.sysLookup)
  /-- Clauses 1 to 3: the system store answered None and the local store's get raised. -/
  | localRaised :
      P.sysLookup (lookupName host port) = Lookup.got none →
      P.localLookup (lookupName host port) = Lookup.raised →
      ChecksHostKey P host port (Outcome.raisedAt Step.localLookup)
  /-- Clauses 4 to 6: a view whose first type is `ssh-rsa` with neither replacement among the preferred types. -/
  | rsaNoSha2 (v : Key × List Key) :
      ViewIs P (lookupName host port) v →
      NoReplacement (P.keyTypes ()) v.1.name →
      ChecksHostKey P host port Outcome.rsaNoSha2
  /-- Clauses 4 to 7: a view, its first type replaced, and the assignment raised. -/
  | setRaised (v : Key × List Key) (u : List Nat) :
      ViewIs P (lookupName host port) v →
      Replaced (P.keyTypes ()) v.1.name u →
      P.setKeyTypes (written (P.keyTypes ()) u) = false →
      ChecksHostKey P host port (Outcome.raisedAt Step.setKeyTypes)
  /-- Clause 8: the key exchange raised, with no view or after the assignment returned. -/
  | kexRaised :
      ReachesKex P (lookupName host port) →
      P.startClient = false →
      ChecksHostKey P host port (Outcome.raisedAt Step.startClient)
  /-- Clause 9: the call for the server's key raised. -/
  | serverKeyRaised :
      ReachesKex P (lookupName host port) →
      P.startClient = true →
      P.serverKey = ServerKey.raised →
      ChecksHostKey P host port (Outcome.raisedAt Step.serverKey)
  /-- Clause 10: no view, and the policy's call raised. -/
  | policyRaised (sk : Key) :
      NoView P (lookupName host port) →
      P.startClient = true →
      P.serverKey = ServerKey.got sk →
      P.policy (lookupName host port) sk = false →
      ChecksHostKey P host port (Outcome.raisedAt Step.policy)
  /-- Clause 10: no view, and the policy's call returned. -/
  | policyPassed (sk : Key) :
      NoView P (lookupName host port) →
      P.startClient = true →
      P.serverKey = ServerKey.got sk →
      P.policy (lookupName host port) sk = true →
      ChecksHostKey P host port Outcome.passed
  /-- Clauses 11 and 12: a view with no key of the server's key's type; the expected key is the first. -/
  | noStored (v : Key × List Key) (u : List Nat) (sk : Key) :
      ViewIs P (lookupName host port) v →
      Replaced (P.keyTypes ()) v.1.name u →
      P.setKeyTypes (written (P.keyTypes ()) u) = true →
      P.startClient = true →
      P.serverKey = ServerKey.got sk →
      NoneOfName sk.name (v.1 :: v.2) →
      ChecksHostKey P host port (Outcome.badHostKey sk.id v.1.id)
  /-- Clauses 11 and 13: the stored key of the server's key's type differs. -/
  | storedDiffers (v : Key × List Key) (u : List Nat) (sk k : Key) :
      ViewIs P (lookupName host port) v →
      Replaced (P.keyTypes ()) v.1.name u →
      P.setKeyTypes (written (P.keyTypes ()) u) = true →
      P.startClient = true →
      P.serverKey = ServerKey.got sk →
      FirstOfName sk.name (v.1 :: v.2) k →
      P.differ k sk = true →
      ChecksHostKey P host port (Outcome.badHostKey sk.id k.id)
  /-- Clauses 11 and 13: the stored key of the server's key's type does not differ; the policy is not asked. -/
  | storedSame (v : Key × List Key) (u : List Nat) (sk k : Key) :
      ViewIs P (lookupName host port) v →
      Replaced (P.keyTypes ()) v.1.name u →
      P.setKeyTypes (written (P.keyTypes ()) u) = true →
      P.startClient = true →
      P.serverKey = ServerKey.got sk →
      FirstOfName sk.name (v.1 :: v.2) k →
      P.differ k sk = false →
      ChecksHostKey P host port Outcome.passed

/-! ## Helper lemmas: each relation of the Prop against its function -/

theorem firstNamed_some (n : List Nat) (l : List Key) (k : Key) :
    firstNamed n l = some k ↔ FirstOfName n l k := by
  induction l with
  | nil =>
    constructor
    · intro h; simp [firstNamed] at h
    · intro h; cases h
  | cons x r ih =>
    constructor
    · intro h
      by_cases hx : x.name = n
      · simp [firstNamed, hx] at h
        subst h
        exact FirstOfName.here x r hx
      · simp [firstNamed, hx] at h
        exact FirstOfName.there x k r hx (ih.mp h)
    · intro h
      cases h with
      | here _ _ hx => simp [firstNamed, hx]
      | there _ _ _ hx hr => simp [firstNamed, hx, ih.mpr hr]

theorem firstNamed_none (n : List Nat) (l : List Key) :
    firstNamed n l = none ↔ NoneOfName n l := by
  induction l with
  | nil => simp [firstNamed, NoneOfName]
  | cons x r ih =>
    by_cases hx : x.name = n
    · simp only [firstNamed, hx, ite_true, reduceCtorEq, false_iff]
      intro h
      exact h x (List.mem_cons_self) hx
    · simp only [firstNamed, hx, ite_false, ih, NoneOfName]
      constructor
      · intro h y hy
        rcases List.mem_cons.mp hy with h1 | h1
        · subst h1; exact hx
        · exact h y h1
      · intro h y hy
        exact h y (List.mem_cons_of_mem x hy)

theorem preferred_some (kts : List (List Nat)) (t u : List Nat) :
    preferred kts t = some u ↔ Replaced kts t u := by
  unfold preferred Replaced
  by_cases ht : t = rsaName
  · by_cases h5 : sha512Name ∈ kts
    · simp [ht, h5]
      constructor
      · intro h; exact h.symm
      · intro h; exact h.symm
    · by_cases h2 : sha256Name ∈ kts
      · simp [ht, h5, h2]
        constructor
        · intro h; exact h.symm
        · intro h; exact h.symm
      · simp [ht, h5, h2]
  · simp [ht]
    constructor
    · intro h; exact h.symm
    · intro h; exact h.symm

theorem preferred_none (kts : List (List Nat)) (t : List Nat) :
    preferred kts t = none ↔ NoReplacement kts t := by
  unfold preferred NoReplacement
  by_cases ht : t = rsaName
  · by_cases h5 : sha512Name ∈ kts
    · simp [ht, h5]
    · by_cases h2 : sha256Name ∈ kts
      · simp [ht, h5, h2]
      · simp [ht, h5, h2]
  · simp [ht]

theorem hostKeyCheck_view (P : Params) (host : List Nat) (port : Nat) (v : Key × List Key)
    (h : ViewIs P (lookupName host port) v) : hostKeyCheck P host port = knownHost P v.1 v.2 := by
  rcases v with ⟨f, r⟩
  rcases h with h | ⟨h1, h2⟩
  · simp only [hostKeyCheck, h]
  · simp only [hostKeyCheck, h1, h2]

theorem hostKeyCheck_noView (P : Params) (host : List Nat) (port : Nat)
    (h : NoView P (lookupName host port)) :
    hostKeyCheck P host port = unknownHost P (lookupName host port) := by
  rcases h with ⟨h1, h2⟩
  simp only [hostKeyCheck, h1, h2]

/-- The program's answer satisfies the Prop. -/
theorem hostKeyCheck_checks (P : Params) (host : List Nat) (port : Nat) :
    ChecksHostKey P host port (hostKeyCheck P host port) := by
  -- the path with a view, for either store
  have known : ∀ v : Key × List Key, ViewIs P (lookupName host port) v →
      ChecksHostKey P host port (knownHost P v.1 v.2) := by
    intro v hv
    unfold knownHost
    cases hp : preferred (P.keyTypes ()) v.1.name with
    | none => exact ChecksHostKey.rsaNoSha2 v hv ((preferred_none _ _).mp hp)
    | some u =>
      have hr := (preferred_some _ _ _).mp hp
      simp only []
      cases hs : P.setKeyTypes (written (P.keyTypes ()) u) with
      | false => exact ChecksHostKey.setRaised v u hv hr hs
      | true =>
        have hk : ReachesKex P (lookupName host port) := Or.inr ⟨v, u, hv, hr, hs⟩
        cases hc : P.startClient with
        | false => exact ChecksHostKey.kexRaised hk hc
        | true =>
          simp only [ite_true]
          cases hsk : P.serverKey with
          | raised => exact ChecksHostKey.serverKeyRaised hk hc hsk
          | got sk =>
            simp only []
            cases hf : firstNamed sk.name (v.1 :: v.2) with
            | none => exact ChecksHostKey.noStored v u sk hv hr hs hc hsk ((firstNamed_none _ _).mp hf)
            | some k =>
              have hfk := (firstNamed_some _ _ _).mp hf
              simp only []
              cases hd : P.differ k sk with
              | true => exact ChecksHostKey.storedDiffers v u sk k hv hr hs hc hsk hfk hd
              | false => exact ChecksHostKey.storedSame v u sk k hv hr hs hc hsk hfk hd
  cases h1 : P.sysLookup (lookupName host port) with
  | raised =>
    simp only [hostKeyCheck, h1]
    exact ChecksHostKey.sysRaised h1
  | got o =>
    cases o with
    | some v =>
      rw [hostKeyCheck_view P host port v (Or.inl h1)]
      exact known v (Or.inl h1)
    | none =>
      cases h2 : P.localLookup (lookupName host port) with
      | raised =>
        simp only [hostKeyCheck, h1, h2]
        exact ChecksHostKey.localRaised h1 h2
      | got o2 =>
        cases o2 with
        | some v =>
          rw [hostKeyCheck_view P host port v (Or.inr ⟨h1, h2⟩)]
          exact known v (Or.inr ⟨h1, h2⟩)
        | none =>
          have hn : NoView P (lookupName host port) := ⟨h1, h2⟩
          rw [hostKeyCheck_noView P host port hn]
          unfold unknownHost
          cases hc : P.startClient with
          | false => exact ChecksHostKey.kexRaised (Or.inl hn) hc
          | true =>
            simp only [ite_true]
            cases hsk : P.serverKey with
            | raised => exact ChecksHostKey.serverKeyRaised (Or.inl hn) hc hsk
            | got sk =>
              simp only []
              cases hp : P.policy (lookupName host port) sk with
              | false => exact ChecksHostKey.policyRaised sk hn hc hsk hp
              | true => exact ChecksHostKey.policyPassed sk hn hc hsk hp

/-- Where the call reaches the key exchange, the program goes on to the same steps. -/
theorem hostKeyCheck_kex (P : Params) (host : List Nat) (port : Nat)
    (h : ReachesKex P (lookupName host port)) :
    (P.startClient = false → hostKeyCheck P host port = Outcome.raisedAt Step.startClient) ∧
    (P.startClient = true → P.serverKey = ServerKey.raised →
      hostKeyCheck P host port = Outcome.raisedAt Step.serverKey) := by
  rcases h with hn | ⟨v, u, hv, hr, hs⟩
  · rw [hostKeyCheck_noView P host port hn]
    constructor
    · intro hc; simp [unknownHost, hc]
    · intro hc hsk; simp [unknownHost, hc, hsk]
  · rw [hostKeyCheck_view P host port v hv]
    have hp := (preferred_some _ _ _).mpr hr
    constructor
    · intro hc; simp [knownHost, hp, hs, hc]
    · intro hc hsk; simp [knownHost, hp, hs, hc, hsk]

/-- A case of the Prop gives the program's answer. -/
theorem checks_hostKeyCheck (P : Params) (host : List Nat) (port : Nat) (o : Outcome)
    (h : ChecksHostKey P host port o) : hostKeyCheck P host port = o := by
  cases h with
  | sysRaised h1 => simp [hostKeyCheck, h1]
  | localRaised h1 h2 => simp [hostKeyCheck, h1, h2]
  | rsaNoSha2 v hv hn =>
    rw [hostKeyCheck_view P host port v hv]
    simp [knownHost, (preferred_none _ _).mpr hn]
  | setRaised v u hv hr hs =>
    rw [hostKeyCheck_view P host port v hv]
    simp [knownHost, (preferred_some _ _ _).mpr hr, hs]
  | kexRaised hk hc => exact (hostKeyCheck_kex P host port hk).1 hc
  | serverKeyRaised hk hc hsk => exact (hostKeyCheck_kex P host port hk).2 hc hsk
  | policyRaised sk hn hc hsk hp =>
    rw [hostKeyCheck_noView P host port hn]
    simp [unknownHost, hc, hsk, hp]
  | policyPassed sk hn hc hsk hp =>
    rw [hostKeyCheck_noView P host port hn]
    simp [unknownHost, hc, hsk, hp]
  | noStored v u sk hv hr hs hc hsk hf =>
    rw [hostKeyCheck_view P host port v hv]
    simp [knownHost, (preferred_some _ _ _).mpr hr, hs, hc, hsk, (firstNamed_none _ _).mpr hf]
  | storedDiffers v u sk k hv hr hs hc hsk hf hd =>
    rw [hostKeyCheck_view P host port v hv]
    simp [knownHost, (preferred_some _ _ _).mpr hr, hs, hc, hsk, (firstNamed_some _ _ _).mpr hf, hd]
  | storedSame v u sk k hv hr hs hc hsk hf hd =>
    rw [hostKeyCheck_view P host port v hv]
    simp [knownHost, (preferred_some _ _ _).mpr hr, hs, hc, hsk, (firstNamed_some _ _ _).mpr hf, hd]

variable (P : Params) (Q : Asks) (host : List Nat) (port : Nat)

/-- The join: the program computes the Prop, for every parameter, host name and port. -/
theorem hostKeyCheck_iff (o : Outcome) :
    hostKeyCheck P host port = o ↔ ChecksHostKey P host port o := by
  constructor
  · intro h; subst h; exact hostKeyCheck_checks P host port
  · exact checks_hostKeyCheck P host port o

/-- The program over answers that may be absent. -/
def hostKeyCheckAsked (Q : Asks) (host : List Nat) (port : Nat) : Option Outcome :=
  let name := lookupName host port
  -- clauses 8 to 10: the key exchange, the call for the server's key, and the policy
  let unknown : Option Outcome :=
    match Q.startClient with
    | none => none
    | some false => some (Outcome.raisedAt Step.startClient)
    | some true =>
      match Q.serverKey with
      | none => none
      | some ServerKey.raised => some (Outcome.raisedAt Step.serverKey)
      | some (ServerKey.got sk) =>
        match Q.policy name sk with
        | none => none
        | some true => some Outcome.passed
        | some false => some (Outcome.raisedAt Step.policy)
  -- clauses 5 to 9 and 11 to 13: a view
  let known (first : Key) (rest : List Key) : Option Outcome :=
    -- clauses 5 and 6: the preferred key types, the one row keyed by the unit value
    match Q.keyTypes () with
    | none => none
    | some kts =>
      match preferred kts first.name with
      | none => some Outcome.rsaNoSha2
      | some t =>
        -- clause 7
        match Q.setKeyTypes (written kts t) with
        | none => none
        | some false => some (Outcome.raisedAt Step.setKeyTypes)
        | some true =>
          -- clauses 8, 9, 11, 12 and 13
          match Q.startClient with
          | none => none
          | some false => some (Outcome.raisedAt Step.startClient)
          | some true =>
            match Q.serverKey with
            | none => none
            | some ServerKey.raised => some (Outcome.raisedAt Step.serverKey)
            | some (ServerKey.got sk) =>
              match firstNamed sk.name (first :: rest) with
              | none => some (Outcome.badHostKey sk.id first.id)
              | some k =>
                match Q.differ k sk with
                | none => none
                | some true => some (Outcome.badHostKey sk.id k.id)
                | some false => some Outcome.passed
  -- clauses 2 to 4: the system store is asked first, the local store only where it answered None
  match Q.sysLookup name with
  | none => none
  | some Lookup.raised => some (Outcome.raisedAt Step.sysLookup)
  | some (Lookup.got (some (first, rest))) => known first rest
  | some (Lookup.got none) =>
    match Q.localLookup name with
    | none => none
    | some Lookup.raised => some (Outcome.raisedAt Step.localLookup)
    | some (Lookup.got (some (first, rest))) => known first rest
    | some (Lookup.got none) => unknown

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ n a, Q.sysLookup n = some a → P.sysLookup n = a) ∧ (∀ n a, Q.localLookup n = some a → P.localLookup n = a) ∧
  (∀ u a, Q.keyTypes u = some a → P.keyTypes u = a) ∧ (∀ l a, Q.setKeyTypes l = some a → P.setKeyTypes l = a) ∧
  (∀ a, Q.startClient = some a → P.startClient = a) ∧ (∀ a, Q.serverKey = some a → P.serverKey = a) ∧
  (∀ k s a, Q.differ k s = some a → P.differ k s = a) ∧ (∀ n s a, Q.policy n s = some a → P.policy n s = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { sysLookup := fun n => some (P.sysLookup n), localLookup := fun n => some (P.localLookup n),
    keyTypes := fun u => some (P.keyTypes u), setKeyTypes := fun l => some (P.setKeyTypes l),
    startClient := some P.startClient, serverKey := some P.serverKey,
    differ := fun k s => some (P.differ k s), policy := fun n s => some (P.policy n s) }

/-- The path with a view in `hostKeyCheckAsked`, as a function of its own (the same term as the `let`). -/
def knownAsked (Q : Asks) (first : Key) (rest : List Key) : Option Outcome :=
  match Q.keyTypes () with
  | none => none
  | some kts =>
    match preferred kts first.name with
    | none => some Outcome.rsaNoSha2
    | some t =>
      match Q.setKeyTypes (written kts t) with
      | none => none
      | some false => some (Outcome.raisedAt Step.setKeyTypes)
      | some true =>
        match Q.startClient with
        | none => none
        | some false => some (Outcome.raisedAt Step.startClient)
        | some true =>
          match Q.serverKey with
          | none => none
          | some ServerKey.raised => some (Outcome.raisedAt Step.serverKey)
          | some (ServerKey.got sk) =>
            match firstNamed sk.name (first :: rest) with
            | none => some (Outcome.badHostKey sk.id first.id)
            | some k =>
              match Q.differ k sk with
              | none => none
              | some true => some (Outcome.badHostKey sk.id k.id)
              | some false => some Outcome.passed

/-- The path with a view, over answers that may be absent, is sound. -/
theorem known_sound (Q : Asks) (P : Params) (hA : Agrees Q P) (first : Key) (rest : List Key) (o : Outcome)
    (h : knownAsked Q first rest = some o) :
    knownHost P first rest = o := by
  obtain ⟨_, _, hK, hS, hC, hSK, hD, _⟩ := hA
  unfold knownHost
  unfold knownAsked at h
  cases hk : Q.keyTypes () with
  | none => simp [hk] at h
  | some kts =>
    rw [hK () kts hk]
    simp only [hk] at h
    cases hp : preferred kts first.name with
    | none => simp [hp] at h; simp [h]
    | some t =>
      simp only [hp] at h
      simp only []
      cases hs : Q.setKeyTypes (written kts t) with
      | none => simp [hs] at h
      | some b =>
        rw [hS _ b hs]
        cases b with
        | false => simp [hs] at h; simp [h]
        | true =>
          simp only [hs] at h
          cases hc : Q.startClient with
          | none => simp [hc] at h
          | some c =>
            rw [hC c hc]
            cases c with
            | false => simp [hc] at h; simp [h]
            | true =>
              simp only [hc] at h
              cases hsk : Q.serverKey with
              | none => simp [hsk] at h
              | some a =>
                rw [hSK a hsk]
                cases a with
                | raised => simp [hsk] at h; simp [h]
                | got sk =>
                  simp only [hsk] at h
                  simp only [ite_true]
                  cases hf : firstNamed sk.name (first :: rest) with
                  | none => simp [hf] at h; simp [h]
                  | some k =>
                    simp only [hf] at h
                    simp only []
                    cases hd : Q.differ k sk with
                    | none => simp [hd] at h
                    | some d =>
                      rw [hD k sk d hd]
                      cases d with
                      | true => simp [hd] at h; simp [h]
                      | false => simp [hd] at h; simp [h]

/-- The path with a view, on the answers of a total P, answers as the program. -/
theorem known_total (P : Params) (first : Key) (rest : List Key) :
    knownAsked P.asks first rest = some (knownHost P first rest) := by
  unfold knownAsked knownHost Params.asks
  simp only []
  cases preferred (P.keyTypes ()) first.name with
  | none => rfl
  | some t =>
    simp only []
    cases P.setKeyTypes (written (P.keyTypes ()) t) with
    | false => rfl
    | true =>
      cases P.startClient with
      | false => rfl
      | true =>
        cases P.serverKey with
        | raised => rfl
        | got sk =>
          simp only [ite_true]
          cases firstNamed sk.name (first :: rest) with
          | none => rfl
          | some k =>
            simp only []
            cases P.differ k sk <;> rfl

theorem hostKeyCheckAsked_sound (o : Outcome) (h : hostKeyCheckAsked Q host port = some o)
    (hA : Agrees Q P) : hostKeyCheck P host port = o := by
  have hA' := hA
  obtain ⟨hSys, hLoc, _, _, hC, hSK, _, hPol⟩ := hA'
  unfold hostKeyCheckAsked at h
  simp only [] at h
  unfold hostKeyCheck
  generalize lookupName host port = name at h ⊢
  cases h1 : Q.sysLookup name with
  | none => simp [h1] at h
  | some a =>
    rw [hSys name a h1]
    rcases a with (_ | ⟨f, r⟩) | _
    · simp only [h1] at h
      cases h2 : Q.localLookup name with
      | none => simp [h2] at h
      | some b =>
        rw [hLoc name b h2]
        rcases b with (_ | ⟨f, r⟩) | _
        · simp only [h2] at h
          simp only []
          unfold unknownHost
          cases hc : Q.startClient with
          | none => simp [hc] at h
          | some c =>
            rw [hC c hc]
            cases c with
            | false => simp [hc] at h; simp [h]
            | true =>
              simp only [hc] at h
              cases hsk : Q.serverKey with
              | none => simp [hsk] at h
              | some s =>
                rw [hSK s hsk]
                cases s with
                | raised => simp [hsk] at h; simp [h]
                | got sk =>
                  simp only [hsk] at h
                  cases hp : Q.policy name sk with
                  | none => simp [hp] at h
                  | some p =>
                    cases p with
                    | true => simp [hp] at h; simp [hPol name sk true hp, h]
                    | false => simp [hp] at h; simp [hPol name sk false hp, h]
        · simp only [h2] at h
          exact known_sound Q P hA f r o h
        · simp [h2] at h; simp [h]
    · simp only [h1] at h
      exact known_sound Q P hA f r o h
    · simp [h1] at h; simp [h]

theorem hostKeyCheckAsked_total :
    hostKeyCheckAsked P.asks host port = some (hostKeyCheck P host port) := by
  unfold hostKeyCheckAsked hostKeyCheck
  simp only []
  generalize lookupName host port = name
  rcases h1 : P.sysLookup name with (_ | ⟨f, r⟩) | _
  · rcases h2 : P.localLookup name with (_ | ⟨f', r'⟩) | _
    · simp only [Params.asks, h1, h2]
      unfold unknownHost
      cases P.startClient with
      | false => rfl
      | true =>
        cases P.serverKey with
        | raised => rfl
        | got sk =>
          simp only [ite_true]
          cases P.policy name sk <;> rfl
    · simp only [Params.asks, h1, h2]
      exact known_total P f' r'
    · simp only [Params.asks, h1, h2]
  · simp only [Params.asks, h1]
    exact known_total P f r
  · simp only [Params.asks, h1]

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

-- a helper for hostKeyCheckRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons x r ih =>
    rcases x with ⟨k', a'⟩
    by_cases hk : k' = k
    · simp [ask, hk] at h
      subst hk; subst h
      exact List.mem_cons_self
    · simp [ask, hk] at h
      exact List.mem_cons_of_mem _ (ih h)

def hostKeyCheckRun (host : List Nat) (port : Nat)
    (sysLookup localLookup : List (List Nat × Lookup)) (keyTypes : List (Unit × List (List Nat)))
    (setKeyTypes : List (List (List Nat) × Bool)) (startClient : Option Bool) (serverKey : Option ServerKey)
    (differ : List ((Key × Key) × Bool)) (policy : List ((List Nat × Key) × Bool)) : Option Outcome :=
  hostKeyCheckAsked
    { sysLookup := ask sysLookup, localLookup := ask localLookup, keyTypes := ask keyTypes,
      setKeyTypes := ask setKeyTypes, startClient := startClient, serverKey := serverKey,
      differ := fun k s => ask differ (k, s), policy := fun n s => ask policy (n, s) } host port

/-- P gives each row's answer. -/
def Covers (sysLookup localLookup : List (List Nat × Lookup)) (keyTypes : List (Unit × List (List Nat)))
    (setKeyTypes : List (List (List Nat) × Bool)) (startClient : Option Bool) (serverKey : Option ServerKey)
    (differ : List ((Key × Key) × Bool)) (policy : List ((List Nat × Key) × Bool)) (P : Params) : Prop :=
  (∀ n a, (n, a) ∈ sysLookup → P.sysLookup n = a) ∧ (∀ n a, (n, a) ∈ localLookup → P.localLookup n = a) ∧
  (∀ u a, (u, a) ∈ keyTypes → P.keyTypes u = a) ∧ (∀ l a, (l, a) ∈ setKeyTypes → P.setKeyTypes l = a) ∧
  (∀ a, startClient = some a → P.startClient = a) ∧ (∀ a, serverKey = some a → P.serverKey = a) ∧
  (∀ k s a, ((k, s), a) ∈ differ → P.differ k s = a) ∧ (∀ n s a, ((n, s), a) ∈ policy → P.policy n s = a)

theorem hostKeyCheckRun_sound (sysLookup localLookup : List (List Nat × Lookup))
    (keyTypes : List (Unit × List (List Nat))) (setKeyTypes : List (List (List Nat) × Bool))
    (startClient : Option Bool) (serverKey : Option ServerKey)
    (differ : List ((Key × Key) × Bool)) (policy : List ((List Nat × Key) × Bool)) (o : Outcome)
    (h : hostKeyCheckRun host port sysLookup localLookup keyTypes setKeyTypes startClient serverKey differ policy
      = some o)
    (hC : Covers sysLookup localLookup keyTypes setKeyTypes startClient serverKey differ policy P) :
    hostKeyCheck P host port = o := by
  obtain ⟨c1, c2, c3, c4, c5, c6, c7, c8⟩ := hC
  refine hostKeyCheckAsked_sound P _ host port o h ⟨?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
  · intro n a ha; exact c1 n a (ask_mem _ _ _ ha)
  · intro n a ha; exact c2 n a (ask_mem _ _ _ ha)
  · intro u a ha; exact c3 u a (ask_mem _ _ _ ha)
  · intro l a ha; exact c4 l a (ask_mem _ _ _ ha)
  · exact c5
  · exact c6
  · intro k s a ha; exact c7 k s a (ask_mem _ _ _ ha)
  · intro n s a ha; exact c8 n s a (ask_mem _ _ _ ha)

theorem system_shadows_local (v : Key × List Key) (h : P.sysLookup (lookupName host port) = Lookup.got (some v))
    (l : List Nat → Lookup) :
    hostKeyCheck { P with localLookup := l } host port = hostKeyCheck P host port := by
  rcases v with ⟨f, r⟩
  simp only [hostKeyCheck, h]
  rfl

theorem known_never_asks_policy (v : Key × List Key)
    (hv : P.sysLookup (lookupName host port) = Lookup.got (some v) ∨
      P.localLookup (lookupName host port) = Lookup.got (some v))
    (pol : List Nat → Key → Bool) :
    hostKeyCheck { P with policy := pol } host port = hostKeyCheck P host port := by
  rcases v with ⟨f, r⟩
  unfold hostKeyCheck
  simp only []
  rcases h1 : P.sysLookup (lookupName host port) with (_ | ⟨f1, r1⟩) | _
  · rcases hv with hv | hv
    · rw [h1] at hv; simp at hv
    · simp only [hv]; rfl
  · rfl
  · rfl

theorem known_passed (v : Key × List Key)
    (hv : P.sysLookup (lookupName host port) = Lookup.got (some v) ∨
      (P.sysLookup (lookupName host port) = Lookup.got none ∧
        P.localLookup (lookupName host port) = Lookup.got (some v)))
    (h : hostKeyCheck P host port = Outcome.passed) :
    ∃ sk k, P.serverKey = ServerKey.got sk ∧
      firstNamed sk.name (v.1 :: v.2) = some k ∧ P.differ k sk = false ∧ P.startClient = true := by
  rw [hostKeyCheck_view P host port v hv] at h
  unfold knownHost at h
  cases hp : preferred (P.keyTypes ()) v.1.name with
  | none => simp [hp] at h
  | some t =>
    simp only [hp] at h
    cases hs : P.setKeyTypes (written (P.keyTypes ()) t) with
    | false => simp [hs] at h
    | true =>
      cases hc : P.startClient with
      | false => simp [hs, hc] at h
      | true =>
        cases hsk : P.serverKey with
        | raised => simp [hs, hc, hsk] at h
        | got sk =>
          cases hf : firstNamed sk.name (v.1 :: v.2) with
          | none => simp [hs, hc, hsk, hf] at h
          | some k =>
            cases hd : P.differ k sk with
            | true => simp [hs, hc, hsk, hf, hd] at h
            | false => exact ⟨sk, k, rfl, hf, hd, rfl⟩

theorem unknown_passed_iff (hs : P.sysLookup (lookupName host port) = Lookup.got none)
    (hl : P.localLookup (lookupName host port) = Lookup.got none) :
    hostKeyCheck P host port = Outcome.passed ↔
    P.startClient = true ∧ ∃ sk, P.serverKey = ServerKey.got sk ∧ P.policy (lookupName host port) sk = true := by
  rw [hostKeyCheck_noView P host port ⟨hs, hl⟩]
  unfold unknownHost
  cases hc : P.startClient with
  | false => simp
  | true =>
    cases hsk : P.serverKey with
    | raised => simp
    | got sk =>
      cases hp : P.policy (lookupName host port) sk with
      | false => simp [hp]
      | true => simp [hp]

theorem rsaNoSha2_iff :
    hostKeyCheck P host port = Outcome.rsaNoSha2 ↔
    ∃ v : Key × List Key, (P.sysLookup (lookupName host port) = Lookup.got (some v) ∨
      (P.sysLookup (lookupName host port) = Lookup.got none ∧
        P.localLookup (lookupName host port) = Lookup.got (some v))) ∧
      v.1.name = rsaName ∧ sha512Name ∉ P.keyTypes () ∧ sha256Name ∉ P.keyTypes () := by
  rw [hostKeyCheck_iff]
  constructor
  · intro h
    cases h with
    | rsaNoSha2 v hv hn => exact ⟨v, hv, hn⟩
  · intro ⟨v, hv, hn⟩
    exact ChecksHostKey.rsaNoSha2 v hv hn

-- stretch
theorem badHostKey_got (g e : Nat) (h : hostKeyCheck P host port = Outcome.badHostKey g e) :
    ∃ sk, P.serverKey = ServerKey.got sk ∧ sk.id = g := by
  rw [hostKeyCheck_iff] at h
  cases h with
  | noStored v u sk _ _ _ _ hsk _ => exact ⟨sk, hsk, rfl⟩
  | storedDiffers v u sk k _ _ _ _ hsk _ _ => exact ⟨sk, hsk, rfl⟩

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The host name has at most 255 code points, each a code point of the
    interpreter's text (below 1114112); the port is at most 65535. -/
def inDomain (host : List Nat) (port : Nat) : Bool :=
  decide (host.length ≤ 255) && host.all (fun c => decide (c < 1114112)) && decide (port ≤ 65535)

end Assure.ParamikoHostKey
