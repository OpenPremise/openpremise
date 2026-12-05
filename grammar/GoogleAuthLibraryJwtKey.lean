/-
M-GOOGLE-AUTH-LIBRARY-JWT-KEY: google-auth-library (npm, releases 9.15.1 and 10.9.1), the first decision of
`OAuth2Client.verifySignedJwtWithCertsAsync`: the cut of a JWT at its full stops, the count of its parts, the
decode and the parse of the header and of the payload with the truth test of each, the conversion of the header's
member `kid` to a property key, and the choice of the certificate by that key among the own properties of `certs`.

A string, a part, a decoded text, a key and a certificate are lists of UTF-16 code units (`List Nat`); the full
stop is 46. The decode and the parse are the two parameters (`Params`). `FindsPem` is written from the statement's
clauses; `findPem` is written from the source's control flow; `findPem_iff` joins them.
-/

namespace Assure.GoogleAuthLibraryJwtKey

/-- What the parse of a decoded part gave, with the reads the cited lines make of its value. -/
inductive Parsed where
  | raised                                              -- the parse raised
  | value (truthy : Bool) (kid : Option (List Nat))     -- it returned a value of this truth value; for a true
                                                        -- value, the property key of its kid member as UTF-16
                                                        -- code units, or none where converting it to a key raised
  deriving Repr, DecidableEq

structure Params where
  decode : List Nat → List Nat    -- the crypto object's base64 decode to text, on one part
  parse  : List Nat → Parsed      -- the parse of a decoded text, with its reads

structure Asks where
  decode : List Nat → Option (List Nat)
  parse  : List Nat → Option Parsed

inductive Outcome where
  | wrongSegments                     -- clause 1
  | envelopeUnparsed (first : List Nat)   -- clause 2: the message writes the first part
  | envelopeFalsy (first : List Nat)      -- clause 3: the message writes the first part
  | payloadUnparsed (first : List Nat)    -- clause 4: the message writes the first part, not the second
  | payloadFalsy (second : List Nat)      -- clause 5: the message writes the second part
  | kidRaised                         -- clause 6: the key conversion raised
  | noPem                             -- clause 7
  | keyFound (cert : List Nat)        -- clause 8: the call goes on with this certificate
  deriving Repr, DecidableEq

/-- Clause 1: the JWT is the three parts a, b and c joined by two full stops (code unit 46), none of which holds one. -/
def Cut3 (jwt a b c : List Nat) : Prop :=
  jwt = a ++ 46 :: (b ++ 46 :: c) ∧ 46 ∉ a ∧ 46 ∉ b ∧ 46 ∉ c

/-! ## The Prop, written from the statement's clauses -/

/-- The outcome the statement gives for a call on `jwt` and `certs`, with the decode and the parse of `P`
    (clause 0: the clauses in the order the call runs them, each case carrying the passing of every earlier test). -/
inductive FindsPem (P : Params) (jwt : List Nat) (certs : List (List Nat × List Nat)) : Outcome → Prop where
  /-- Clause 1: the JWT is not three parts joined by two full stops. -/
  | wrongSegments : (¬ ∃ a b c, Cut3 jwt a b c) → FindsPem P jwt certs Outcome.wrongSegments
  /-- Clause 2: three parts, and the parse of what the first part decodes to raised. -/
  | envelopeUnparsed (a b c : List Nat) :
      Cut3 jwt a b c → P.parse (P.decode a) = Parsed.raised →
      FindsPem P jwt certs (Outcome.envelopeUnparsed a)
  /-- Clause 3: three parts, and the header parsed to a false value (its key is not read). -/
  | envelopeFalsy (a b c : List Nat) (k : Option (List Nat)) :
      Cut3 jwt a b c → P.parse (P.decode a) = Parsed.value false k →
      FindsPem P jwt certs (Outcome.envelopeFalsy a)
  /-- Clause 4: three parts, a true header, and the parse of what the second part decodes to raised. -/
  | payloadUnparsed (a b c : List Nat) (k : Option (List Nat)) :
      Cut3 jwt a b c → P.parse (P.decode a) = Parsed.value true k →
      P.parse (P.decode b) = Parsed.raised →
      FindsPem P jwt certs (Outcome.payloadUnparsed a)
  /-- Clause 5: three parts, a true header, and the payload parsed to a false value. -/
  | payloadFalsy (a b c : List Nat) (k k' : Option (List Nat)) :
      Cut3 jwt a b c → P.parse (P.decode a) = Parsed.value true k →
      P.parse (P.decode b) = Parsed.value false k' →
      FindsPem P jwt certs (Outcome.payloadFalsy b)
  /-- Clause 6: three parts, a true header and payload, and converting the header's member `kid` raised. -/
  | kidRaised (a b c : List Nat) (k' : Option (List Nat)) :
      Cut3 jwt a b c → P.parse (P.decode a) = Parsed.value true none →
      P.parse (P.decode b) = Parsed.value true k' →
      FindsPem P jwt certs Outcome.kidRaised
  /-- Clause 7: as clause 6 but the key is `k`, and no entry of `certs` has the key `k`. -/
  | noPem (a b c k : List Nat) (k' : Option (List Nat)) :
      Cut3 jwt a b c → P.parse (P.decode a) = Parsed.value true (some k) →
      P.parse (P.decode b) = Parsed.value true k' →
      (∀ e ∈ certs, e.1 ≠ k) →
      FindsPem P jwt certs Outcome.noPem
  /-- Clause 8: as clause 7 but `certs` has an entry of key `k` with certificate `cert`, no earlier entry
      having that key; the third part decides nothing. -/
  | keyFound (a b c k : List Nat) (k' : Option (List Nat)) (cert : List Nat)
      (pre post : List (List Nat × List Nat)) :
      Cut3 jwt a b c → P.parse (P.decode a) = Parsed.value true (some k) →
      P.parse (P.decode b) = Parsed.value true k' →
      certs = pre ++ (k, cert) :: post → (∀ e ∈ pre, e.1 ≠ k) →
      FindsPem P jwt certs (Outcome.keyFound cert)

/-! ## The program, written from the source's control flow -/

/-- The cut of a string at every full stop, as the engine's `split` with a one-unit separator gives it: the empty
    string gives one empty part. -/
def splitDots : List Nat → List (List Nat)
  | [] => [[]]
  | u :: r =>
    if u = 46 then [] :: splitDots r
    else
      match splitDots r with
      | [] => [[u]]
      | p :: ps => (u :: p) :: ps

/-- The certificate filed under a key: the first entry whose key equals it. -/
def certFor : List (List Nat × List Nat) → List Nat → Option (List Nat)
  | [], _ => none
  | (k', c) :: r, k => if k' = k then some c else certFor r k

/-- The method from the cut to the choice of the certificate: the cut, the count of three, the header's decode and
    parse, its truth test, the payload's decode and parse, its truth test, the key, the own-property test, the
    certificate. -/
def findPem (P : Params) (jwt : List Nat) (certs : List (List Nat × List Nat)) : Outcome :=
  match splitDots jwt with
  | [a, b, _] =>
    match P.parse (P.decode a) with
    | Parsed.raised => Outcome.envelopeUnparsed a
    | Parsed.value false _ => Outcome.envelopeFalsy a
    | Parsed.value true kid =>
      match P.parse (P.decode b) with
      | Parsed.raised => Outcome.payloadUnparsed a
      | Parsed.value false _ => Outcome.payloadFalsy b
      | Parsed.value true _ =>
        match kid with
        | none => Outcome.kidRaised
        | some k =>
          match certFor certs k with
          | none => Outcome.noPem
          | some cert => Outcome.keyFound cert
  | _ => Outcome.wrongSegments

/-- The program over answers that may be absent. -/
def findPemAsked (Q : Asks) (jwt : List Nat) (certs : List (List Nat × List Nat)) : Option Outcome :=
  match splitDots jwt with
  | [a, b, _] =>
    match Q.decode a with
    | none => none
    | some ta =>
      match Q.parse ta with
      | none => none
      | some Parsed.raised => some (Outcome.envelopeUnparsed a)
      | some (Parsed.value false _) => some (Outcome.envelopeFalsy a)
      | some (Parsed.value true kid) =>
        match Q.decode b with
        | none => none
        | some tb =>
          match Q.parse tb with
          | none => none
          | some Parsed.raised => some (Outcome.payloadUnparsed a)
          | some (Parsed.value false _) => some (Outcome.payloadFalsy b)
          | some (Parsed.value true _) =>
            match kid with
            | none => some Outcome.kidRaised
            | some k =>
              match certFor certs k with
              | none => some Outcome.noPem
              | some cert => some (Outcome.keyFound cert)
  | _ => some Outcome.wrongSegments

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ s a, Q.decode s = some a → P.decode s = a) ∧ (∀ t a, Q.parse t = some a → P.parse t = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { decode := fun s => some (P.decode s), parse := fun t => some (P.parse t) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

def findPemRun (jwt : List Nat) (certs : List (List Nat × List Nat))
    (decode : List (List Nat × List Nat)) (parse : List (List Nat × Parsed)) : Option Outcome :=
  findPemAsked { decode := ask decode, parse := ask parse } jwt certs

/-- P gives each row's answer. -/
def Covers (decode : List (List Nat × List Nat)) (parse : List (List Nat × Parsed)) (P : Params) : Prop :=
  (∀ s a, (s, a) ∈ decode → P.decode s = a) ∧ (∀ t a, (t, a) ∈ parse → P.parse t = a)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The JWT is at most 8192 UTF-16 code units; certs holds at most 16 entries, with
    distinct keys, each key at most 256 code units and each certificate at most 8192; every code unit is below
    65536. -/
def inDomain (jwt : List Nat) (certs : List (List Nat × List Nat)) : Bool :=
  decide (jwt.length ≤ 8192) && jwt.all (fun u => decide (u < 65536)) &&
  decide (certs.length ≤ 16) &&
  certs.all (fun e => decide (e.1.length ≤ 256) && e.1.all (fun u => decide (u < 65536)) &&
    decide (e.2.length ≤ 8192) && e.2.all (fun u => decide (u < 65536))) &&
  decide (certs.map Prod.fst).Nodup

/-! ## The cut -/

/-- The parts joined with a full stop between each two. -/
def joinDots : List (List Nat) → List Nat
  | [] => []
  | [p] => p
  | p :: q :: ps => p ++ 46 :: joinDots (q :: ps)

theorem splitDots_ne_nil (l : List Nat) : splitDots l ≠ [] := by
  cases l with
  | nil => simp [splitDots]
  | cons u r =>
    unfold splitDots
    split
    · simp
    · split <;> simp

theorem splitDots_no46 (l : List Nat) : ∀ p ∈ splitDots l, 46 ∉ p := by
  induction l with
  | nil => simp [splitDots]
  | cons u r ih =>
    unfold splitDots
    split
    · intro p hp
      simp only [List.mem_cons] at hp
      rcases hp with hp | hp
      · subst hp; simp
      · exact ih p hp
    · rename_i hu
      split
      · intro p hp
        simp only [List.mem_cons, List.not_mem_nil, or_false] at hp
        subst hp
        simp only [List.mem_cons, List.not_mem_nil, or_false]
        omega
      · rename_i p0 ps heq
        intro p hp
        simp only [List.mem_cons] at hp
        rcases hp with hp | hp
        · subst hp
          have h0 : 46 ∉ p0 := ih p0 (by rw [heq]; simp)
          simp only [List.mem_cons, not_or]
          exact ⟨fun h => hu h.symm, h0⟩
        · exact ih p (by rw [heq]; simp [hp])

theorem joinDots_splitDots (l : List Nat) : joinDots (splitDots l) = l := by
  induction l with
  | nil => simp [splitDots, joinDots]
  | cons u r ih =>
    unfold splitDots
    split
    · rename_i hu
      subst hu
      have hne := splitDots_ne_nil r
      revert ih hne
      cases splitDots r with
      | nil => intro _ h; exact absurd rfl h
      | cons q qs => intro ih _; simp [joinDots, ih]
    · split
      · rename_i heq
        exact absurd heq (splitDots_ne_nil r)
      · rename_i p ps heq
        rw [heq] at ih
        cases ps with
        | nil => simp [joinDots] at ih ⊢; exact ih
        | cons q qs => simp [joinDots] at ih ⊢; exact ih

theorem splitDots_of_no46 (a : List Nat) (ha : 46 ∉ a) : splitDots a = [a] := by
  induction a with
  | nil => simp [splitDots]
  | cons u r ih =>
    have hu : ¬ u = 46 := by intro h; subst h; simp at ha
    have hr : 46 ∉ r := by intro h; exact ha (List.mem_cons_of_mem u h)
    simp [splitDots, hu, ih hr]

theorem splitDots_append (a r : List Nat) (ha : 46 ∉ a) : splitDots (a ++ 46 :: r) = a :: splitDots r := by
  induction a with
  | nil => simp [splitDots]
  | cons u t ih =>
    have hu : ¬ u = 46 := by intro h; subst h; simp at ha
    have ht : 46 ∉ t := by intro h; exact ha (List.mem_cons_of_mem u h)
    simp [splitDots, hu, ih ht]

theorem splitDots_eq3 (jwt a b c : List Nat) : splitDots jwt = [a, b, c] ↔ Cut3 jwt a b c := by
  constructor
  · intro h
    have hj := joinDots_splitDots jwt
    rw [h] at hj
    have hn := splitDots_no46 jwt
    rw [h] at hn
    refine ⟨?_, hn a (by simp), hn b (by simp), hn c (by simp)⟩
    rw [← hj]
    simp [joinDots]
  · intro ⟨hj, ha, hb, hc⟩
    rw [hj, splitDots_append a _ ha, splitDots_append b _ hb, splitDots_of_no46 c hc]

theorem splitDots_length (l : List Nat) : (splitDots l).length = l.count 46 + 1 := by
  induction l with
  | nil => simp [splitDots]
  | cons u r ih =>
    unfold splitDots
    split
    · rename_i hu
      subst hu
      simp [ih]
    · rename_i hu
      have hc : (u :: r).count 46 = r.count 46 := by simp [hu]
      rw [hc]
      split
      · rename_i heq
        exact absurd heq (splitDots_ne_nil r)
      · rename_i p ps heq
        rw [heq] at ih
        simpa using ih

/-! ## The lookup -/

theorem certFor_some (certs : List (List Nat × List Nat)) (k c : List Nat) :
    certFor certs k = some c ↔ ∃ pre post, certs = pre ++ (k, c) :: post ∧ ∀ e ∈ pre, e.1 ≠ k := by
  induction certs with
  | nil =>
    simp only [certFor, reduceCtorEq, false_iff]
    intro ⟨pre, post, h, _⟩
    cases pre <;> simp at h
  | cons e r ih =>
    obtain ⟨k', c'⟩ := e
    simp only [certFor]
    by_cases hk : k' = k
    · subst hk
      simp only [ite_true, Option.some.injEq]
      constructor
      · intro h; subst h; exact ⟨[], r, by simp, by simp⟩
      · intro ⟨pre, post, h, hpre⟩
        cases pre with
        | nil => simp at h; exact h.1
        | cons x xs =>
          simp only [List.cons_append, List.cons.injEq] at h
          exact absurd (by rw [← h.1]) (hpre x (by simp))
    · simp only [hk, ite_false]
      rw [ih]
      constructor
      · intro ⟨pre, post, h, hpre⟩
        refine ⟨(k', c') :: pre, post, by simp [h], ?_⟩
        intro e he
        simp only [List.mem_cons] at he
        rcases he with he | he
        · subst he; exact hk
        · exact hpre e he
      · intro ⟨pre, post, h, hpre⟩
        cases pre with
        | nil => simp at h; exact absurd h.1.1 hk
        | cons x xs =>
          simp only [List.cons_append, List.cons.injEq] at h
          refine ⟨xs, post, h.2, fun e he => hpre e (by simp [he])⟩

theorem certFor_none (certs : List (List Nat × List Nat)) (k : List Nat) :
    certFor certs k = none ↔ ∀ e ∈ certs, e.1 ≠ k := by
  induction certs with
  | nil => simp [certFor]
  | cons e r ih =>
    obtain ⟨k', c'⟩ := e
    simp only [certFor]
    by_cases hk : k' = k
    · subst hk; simp
    · simp only [hk, ite_false, ih, List.mem_cons, forall_eq_or_imp]
      simp [hk]

/-! ## The join -/

variable (P : Params) (Q : Asks) (jwt : List Nat) (certs : List (List Nat × List Nat))

theorem findPem_iff (o : Outcome) : findPem P jwt certs = o ↔ FindsPem P jwt certs o := by
  constructor
  · intro h
    subst h
    unfold findPem
    split
    · rename_i a b c hs
      have hcut := (splitDots_eq3 jwt a b c).1 hs
      split
      · rename_i hp; exact FindsPem.envelopeUnparsed a b c hcut hp
      · rename_i k hp; exact FindsPem.envelopeFalsy a b c k hcut hp
      · rename_i kid hp
        split
        · rename_i hq; exact FindsPem.payloadUnparsed a b c kid hcut hp hq
        · rename_i k' hq; exact FindsPem.payloadFalsy a b c kid k' hcut hp hq
        · rename_i k' hq
          split
          · exact FindsPem.kidRaised a b c k' hcut hp hq
          · rename_i k
            split
            · rename_i hn
              exact FindsPem.noPem a b c k k' hcut hp hq ((certFor_none certs k).1 hn)
            · rename_i cert hf
              obtain ⟨pre, post, he, hpre⟩ := (certFor_some certs k cert).1 hf
              exact FindsPem.keyFound a b c k k' cert pre post hcut hp hq he hpre
    · rename_i hs
      apply FindsPem.wrongSegments
      intro ⟨a, b, c, hcut⟩
      exact hs a b c ((splitDots_eq3 jwt a b c).2 hcut)
  · intro h
    cases h with
    | wrongSegments hn =>
      unfold findPem
      split
      · rename_i a b c hs
        exact absurd ⟨a, b, c, (splitDots_eq3 jwt a b c).1 hs⟩ hn
      · rfl
    | envelopeUnparsed a b c hcut hp =>
      simp [findPem, (splitDots_eq3 jwt a b c).2 hcut, hp]
    | envelopeFalsy a b c k hcut hp =>
      simp [findPem, (splitDots_eq3 jwt a b c).2 hcut, hp]
    | payloadUnparsed a b c k hcut hp hq =>
      simp [findPem, (splitDots_eq3 jwt a b c).2 hcut, hp, hq]
    | payloadFalsy a b c k k' hcut hp hq =>
      simp [findPem, (splitDots_eq3 jwt a b c).2 hcut, hp, hq]
    | kidRaised a b c k' hcut hp hq =>
      simp [findPem, (splitDots_eq3 jwt a b c).2 hcut, hp, hq]
    | noPem a b c k k' hcut hp hq hn =>
      simp [findPem, (splitDots_eq3 jwt a b c).2 hcut, hp, hq, (certFor_none certs k).2 hn]
    | keyFound a b c k k' cert pre post hcut hp hq he hpre =>
      simp [findPem, (splitDots_eq3 jwt a b c).2 hcut, hp, hq,
        (certFor_some certs k cert).2 ⟨pre, post, he, hpre⟩]

/-! ## The interface for the conformance run -/

theorem findPemAsked_sound (o : Outcome) (h : findPemAsked Q jwt certs = some o) (hA : Agrees Q P) :
    findPem P jwt certs = o := by
  obtain ⟨hd, hp⟩ := hA
  unfold findPemAsked at h
  unfold findPem
  split at h
  · rename_i a b c hs
    split at h
    · exact absurd h (by simp)
    · rename_i ta hqa
      rw [hd a ta hqa]
      split at h
      · exact absurd h (by simp)
      · rename_i hqp; rw [hp ta _ hqp]; simpa using h
      · rename_i k hqp; rw [hp ta _ hqp]; simpa using h
      · rename_i kid hqp
        rw [hp ta _ hqp]
        simp only
        split at h
        · exact absurd h (by simp)
        · rename_i tb hqb
          rw [hd b tb hqb]
          split at h
          · exact absurd h (by simp)
          · rename_i hqq; rw [hp tb _ hqq]; simpa using h
          · rename_i k' hqq; rw [hp tb _ hqq]; simpa using h
          · rename_i k' hqq
            rw [hp tb _ hqq]
            simp only
            split at h
            · simpa using h
            · split at h
              · simpa using h
              · simpa using h
  · simpa using h

theorem findPemAsked_total : findPemAsked P.asks jwt certs = some (findPem P jwt certs) := by
  unfold findPemAsked findPem Params.asks
  split
  · simp only
    cases P.parse (P.decode _) with
    | raised => rfl
    | value t kid =>
      cases t with
      | false => rfl
      | true =>
        simp only
        cases P.parse (P.decode _) with
        | raised => rfl
        | value t' k' =>
          cases t' with
          | false => rfl
          | true =>
            simp only
            cases kid with
            | none => rfl
            | some k =>
              simp only
              cases certFor certs k <;> rfl
  · rfl

-- a helper for findPemRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons e r ih =>
    obtain ⟨k', a'⟩ := e
    simp only [ask] at h
    by_cases hk : k' = k
    · simp only [hk, ite_true, Option.some.injEq] at h
      subst hk; subst h
      simp
    · simp only [hk, ite_false] at h
      exact List.mem_cons_of_mem _ (ih h)

theorem findPemRun_sound (decode : List (List Nat × List Nat)) (parse : List (List Nat × Parsed)) (o : Outcome)
    (h : findPemRun jwt certs decode parse = some o) (hC : Covers decode parse P) :
    findPem P jwt certs = o := by
  apply findPemAsked_sound P { decode := ask decode, parse := ask parse } jwt certs o h
  obtain ⟨hd, hp⟩ := hC
  exact ⟨fun s a hs => hd s a (ask_mem decode s a hs), fun t a ht => hp t a (ask_mem parse t a ht)⟩

/-! ## The named theorems -/

theorem wrongSegments_iff : findPem P jwt certs = Outcome.wrongSegments ↔ jwt.count 46 ≠ 2 := by
  have hl := splitDots_length jwt
  unfold findPem
  split
  · rename_i a b c hs
    rw [hs] at hl
    simp only [List.length_cons, List.length_nil] at hl
    have h2 : jwt.count 46 = 2 := by omega
    simp only [h2, ne_eq, not_true_eq_false, iff_false]
    split
    · simp
    · simp
    · split
      · simp
      · simp
      · split
        · simp
        · split <;> simp
  · rename_i hs
    simp only [ne_eq, true_iff]
    intro h2
    rw [h2] at hl
    match hm : splitDots jwt, hl with
    | [a, b, c], _ => exact hs a b c hm

theorem payloadUnparsed_first (s : List Nat) (h : findPem P jwt certs = Outcome.payloadUnparsed s) :
    ∃ b c, Cut3 jwt s b c := by
  rw [findPem_iff] at h
  cases h with
  | payloadUnparsed a b c k hcut _ _ => exact ⟨b, c, hcut⟩

theorem keyFound_key (cert : List Nat) (h : findPem P jwt certs = Outcome.keyFound cert) :
    ∃ a b c k, Cut3 jwt a b c ∧ P.parse (P.decode a) = Parsed.value true (some k) ∧ (k, cert) ∈ certs := by
  rw [findPem_iff] at h
  cases h with
  | keyFound a b c k k' _ pre post hcut hp _ he _ =>
    exact ⟨a, b, c, k, hcut, hp, by rw [he]; simp⟩

theorem keyFound_mem (cert : List Nat) (h : findPem P jwt certs = Outcome.keyFound cert) :
    ∃ k, (k, cert) ∈ certs := by
  obtain ⟨_, _, _, k, _, _, hm⟩ := keyFound_key P jwt certs cert h
  exact ⟨k, hm⟩

-- stretch
theorem signature_part_unread (a b c c' : List Nat) (ha : 46 ∉ a) (hb : 46 ∉ b) (hc : 46 ∉ c) (hc' : 46 ∉ c') :
    findPem P (a ++ 46 :: (b ++ 46 :: c)) certs = findPem P (a ++ 46 :: (b ++ 46 :: c')) certs := by
  have h1 : splitDots (a ++ 46 :: (b ++ 46 :: c)) = [a, b, c] :=
    (splitDots_eq3 _ a b c).2 ⟨rfl, ha, hb, hc⟩
  have h2 : splitDots (a ++ 46 :: (b ++ 46 :: c')) = [a, b, c'] :=
    (splitDots_eq3 _ a b c').2 ⟨rfl, ha, hb, hc'⟩
  simp only [findPem, h1, h2]

end Assure.GoogleAuthLibraryJwtKey
