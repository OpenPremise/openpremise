/-
M-REQUESTS-STRIP-AUTH: requests 2.34.2, the bool `SessionRedirectMixin.should_strip_auth(old_url, new_url)` returns
for the two URLs of a redirect, as `requests.Session` inherits it, and what leaves the method otherwise.

A URL, a scheme and a host name are each a list of code points; a port is a natural. The parse of a URL (with its
scheme and hostname properties) and the read of the port property of its result are the two parameters, the fields
of `Params`. `StripsAuth` is written from the statement's clauses; `shouldStripAuth` with `afterParse` is written
from the source's control flow; `shouldStripAuth_iff` joins them. The node is of the returned bool: what a caller
does with it, the credentials header included, is outside it.
-/

namespace Assure.RequestsStripAuth

/-- The port a parsed URL gives when its port property is read. -/
inductive Port where
  | absent            -- the property gives None
  | num (n : Nat)     -- the property gives this int
  | invalid           -- reading the property raises ValueError
  deriving Repr, DecidableEq

/-- What the parse of one URL gives: its scheme and its host name, each as its property reads it. -/
structure Parsed where
  scheme : List Nat            -- the scheme property, as code points
  host   : Option (List Nat)   -- the hostname property, as code points, or none where it gives None
  deriving Repr, DecidableEq

/-- What the parse of one URL did. -/
inductive Parse where
  | raised            -- the parse raised
  | ok (p : Parsed)   -- the parse returned
  deriving Repr, DecidableEq

/-- Which of the two URLs. -/
inductive Side where
  | old               -- the first argument, the URL redirected from
  | new               -- the second argument, the URL redirected to
  deriving Repr, DecidableEq

/-- Clause 0: a read of the port property; none where the read raises, else the port, or none for no port. -/
def Port.read : Port → Option (Option Nat)
  | Port.absent => some none
  | Port.num n => some (some n)
  | Port.invalid => none

/-- The scheme text http, by code point. -/
def httpScheme : List Nat := [104, 116, 116, 112]

/-- The scheme text https, by code point. -/
def httpsScheme : List Nat := [104, 116, 116, 112, 115]

/-- Clause 7: the default port of a scheme, as the module's mapping of default ports gives it, or none. -/
def defaultPort (s : List Nat) : Option Nat :=
  if s = httpScheme then some 80 else if s = httpsScheme then some 443 else none

structure Params where
  parse : List Nat → Parse            -- the parse of a URL
  port  : List Nat → Port             -- a read of the port property on the result of that URL's parse

structure Asks where
  parse : List Nat → Option Parse     -- the parse of a URL, or none where it was not recorded
  port  : List Nat → Option Port      -- a read of that URL's port, or none where it was not recorded

inductive Outcome where
  | parseRaised (side : Side)   -- clauses 1 and 2: the parse of that URL raised, and its exception leaves
  | portRaised (side : Side)    -- clauses 4 and 5: reading that URL's port raised ValueError, which leaves
  | returned (strip : Bool)     -- clauses 3 and 6 to 8: the returned bool
  deriving Repr, DecidableEq

/-! The Prop, written from the statement's clauses. -/

/-- Clause 6, the special case: the old scheme is http with port 80 or no port, and the new scheme is https with
    port 443 or no port. -/
def SpecialCase (po pn : Parsed) (a b : Option Nat) : Prop :=
  po.scheme = httpScheme ∧ (a = some 80 ∨ a = none) ∧ pn.scheme = httpsScheme ∧ (b = some 443 ∨ b = none)

/-- Clause 7, the default-port test: one scheme, and each port is that scheme's default port or no port. -/
def DefaultPorts (po pn : Parsed) (a b : Option Nat) : Prop :=
  po.scheme = pn.scheme ∧ (a = defaultPort po.scheme ∨ a = none) ∧ (b = defaultPort po.scheme ∨ b = none)

/-- The behaviour of the method, one case per exit, in the order of clauses 1 to 8; each case carries its own test
    and the passing of every earlier one. -/
inductive StripsAuth (P : Params) (old new : List Nat) : Outcome → Prop where
  /-- Clause 1: the parse of the old URL raised, and its exception leaves. -/
  | oldParseRaised (ho : P.parse old = Parse.raised) :
      StripsAuth P old new (Outcome.parseRaised Side.old)
  /-- Clause 2: the old URL parsed, and the parse of the new URL raised. -/
  | newParseRaised (po : Parsed) (ho : P.parse old = Parse.ok po) (hn : P.parse new = Parse.raised) :
      StripsAuth P old new (Outcome.parseRaised Side.new)
  /-- Clause 3: both parsed and the host names differ: true. -/
  | hostChanged (po pn : Parsed) (ho : P.parse old = Parse.ok po) (hn : P.parse new = Parse.ok pn)
      (hh : po.host ≠ pn.host) :
      StripsAuth P old new (Outcome.returned true)
  /-- Clause 4: the host names are equal and the old port read raises. -/
  | oldPortRaised (po pn : Parsed) (ho : P.parse old = Parse.ok po) (hn : P.parse new = Parse.ok pn)
      (hh : po.host = pn.host) (hpo : P.port old = Port.invalid) :
      StripsAuth P old new (Outcome.portRaised Side.old)
  /-- Clause 5: the old port read returns and the new port read raises. -/
  | newPortRaised (po pn : Parsed) (a : Option Nat) (ho : P.parse old = Parse.ok po)
      (hn : P.parse new = Parse.ok pn) (hh : po.host = pn.host) (hpo : (P.port old).read = some a)
      (hpn : P.port new = Port.invalid) :
      StripsAuth P old new (Outcome.portRaised Side.new)
  /-- Clause 6: both port reads return and the special case holds: false. -/
  | special (po pn : Parsed) (a b : Option Nat) (ho : P.parse old = Parse.ok po)
      (hn : P.parse new = Parse.ok pn) (hh : po.host = pn.host) (hpo : (P.port old).read = some a)
      (hpn : (P.port new).read = some b) (hs : SpecialCase po pn a b) :
      StripsAuth P old new (Outcome.returned false)
  /-- Clause 7: the special case fails and the default-port test holds: false. -/
  | defaults (po pn : Parsed) (a b : Option Nat) (ho : P.parse old = Parse.ok po)
      (hn : P.parse new = Parse.ok pn) (hh : po.host = pn.host) (hpo : (P.port old).read = some a)
      (hpn : (P.port new).read = some b) (hs : ¬ SpecialCase po pn a b) (hd : DefaultPorts po pn a b) :
      StripsAuth P old new (Outcome.returned false)
  /-- Clause 8: both tests fail: true exactly when the ports differ or the schemes differ. -/
  | last (po pn : Parsed) (a b : Option Nat) (ho : P.parse old = Parse.ok po)
      (hn : P.parse new = Parse.ok pn) (hh : po.host = pn.host) (hpo : (P.port old).read = some a)
      (hpn : (P.port new).read = some b) (hs : ¬ SpecialCase po pn a b) (hd : ¬ DefaultPorts po pn a b) :
      StripsAuth P old new (Outcome.returned (decide (a ≠ b ∨ po.scheme ≠ pn.scheme)))

/-! The program, written from the source's control flow. -/

/-- Lines 173-184, reached once the special case's test has failed: the two port reads of line 173 (old, then
    new), the two bools, the default-port test and the last return. -/
def afterSpecial (po pn : Parsed) (ro rn : Port) : Outcome :=
  match ro.read with
  | none => Outcome.portRaised Side.old
  | some a =>
    match rn.read with
    | none => Outcome.portRaised Side.new
    | some b =>
      let changedPort := a != b
      let changedScheme := po.scheme != pn.scheme
      let dflt := defaultPort po.scheme
      if !changedScheme && (a == dflt || a == none) && (b == dflt || b == none) then
        Outcome.returned false
      else
        Outcome.returned (changedPort || changedScheme)

/-- Lines 158-184 on the two parse results and the two port answers, the old URL's and the new one's. -/
def afterParse (po pn : Parsed) (ro rn : Port) : Outcome :=
  if po.host != pn.host then Outcome.returned true
  else if po.scheme == httpScheme then
    match ro.read with
    | none => Outcome.portRaised Side.old
    | some a =>
      if a == some 80 || a == none then
        if pn.scheme == httpsScheme then
          match rn.read with
          | none => Outcome.portRaised Side.new
          | some b =>
            if b == some 443 || b == none then Outcome.returned false
            else afterSpecial po pn ro rn
        else afterSpecial po pn ro rn
      else afterSpecial po pn ro rn
  else afterSpecial po pn ro rn

def shouldStripAuth (P : Params) (old new : List Nat) : Outcome :=
  match P.parse old with      -- clause 1: the old URL is parsed first
  | Parse.raised => Outcome.parseRaised Side.old
  | Parse.ok po =>
    match P.parse new with    -- clause 2: then the new URL
    | Parse.raised => Outcome.parseRaised Side.new
    | Parse.ok pn => afterParse po pn (P.port old) (P.port new)

variable (P : Params) (Q : Asks) (old new : List Nat)

/-! The join. -/

/-- The test of a port against a standard port or no port, as a decision. -/
theorem portTest_eq (a : Option Nat) (n : Nat) : (a == some n || a == none) = decide (a = some n ∨ a = none) := by
  rw [Bool.eq_iff_iff]
  cases a <;> simp

/-- The default-port test of lines 176-181 holds exactly when clause 7's test does. -/
theorem defaultTest_iff (po pn : Parsed) (a b : Option Nat) :
    (!(po.scheme != pn.scheme) && (a == defaultPort po.scheme || a == none) &&
      (b == defaultPort po.scheme || b == none)) = true ↔ DefaultPorts po pn a b := by
  unfold DefaultPorts
  simp [Bool.and_assoc]

/-- The default-port test of lines 176-181 fails where clause 7's test fails. -/
theorem defaultTest_false (po pn : Parsed) (a b : Option Nat) (hd : ¬ DefaultPorts po pn a b) :
    (!(po.scheme != pn.scheme) && (a == defaultPort po.scheme || a == none) &&
      (b == defaultPort po.scheme || b == none)) = false := by
  cases h : (!(po.scheme != pn.scheme) && (a == defaultPort po.scheme || a == none) &&
      (b == defaultPort po.scheme || b == none)) with
  | false => rfl
  | true => exact absurd ((defaultTest_iff po pn a b).mp h) hd

/-- The last return of line 184, as a decision. -/
theorem lastTest_eq (po pn : Parsed) (a b : Option Nat) :
    (a != b || po.scheme != pn.scheme) = decide (a ≠ b ∨ po.scheme ≠ pn.scheme) := by
  rw [Bool.eq_iff_iff]
  simp

theorem afterSpecial_spec (po pn : Parsed) (ro rn : Port) (ho : P.parse old = Parse.ok po)
    (hn : P.parse new = Parse.ok pn) (hh : po.host = pn.host) (hro : P.port old = ro) (hrn : P.port new = rn)
    (hs : ∀ a b, ro.read = some a → rn.read = some b → ¬ SpecialCase po pn a b) :
    StripsAuth P old new (afterSpecial po pn ro rn) := by
  subst hro hrn
  unfold afterSpecial
  cases hra : (P.port old).read with
  | none =>
    have hinv : P.port old = Port.invalid := by
      cases hp : P.port old <;> simp_all [Port.read]
    exact StripsAuth.oldPortRaised po pn ho hn hh hinv
  | some a =>
    cases hrb : (P.port new).read with
    | none =>
      have hinv : P.port new = Port.invalid := by
        cases hp : P.port new <;> simp_all [Port.read]
      exact StripsAuth.newPortRaised po pn a ho hn hh hra hinv
    | some b =>
      have hns := hs a b hra hrb
      simp only
      by_cases hd : DefaultPorts po pn a b
      · rw [(defaultTest_iff po pn a b).mpr hd]
        simp only [ite_true]
        exact StripsAuth.defaults po pn a b ho hn hh hra hrb hns hd
      · rw [defaultTest_false po pn a b hd]
        simp only [Bool.false_eq_true, ite_false]
        rw [lastTest_eq]
        exact StripsAuth.last po pn a b ho hn hh hra hrb hns hd

/-- The Prop holds of the program's own outcome. -/
theorem shouldStripAuth_spec : StripsAuth P old new (shouldStripAuth P old new) := by
  unfold shouldStripAuth
  cases ho : P.parse old with
  | raised => exact StripsAuth.oldParseRaised ho
  | ok po =>
    cases hn : P.parse new with
    | raised => exact StripsAuth.newParseRaised po ho hn
    | ok pn =>
      simp only
      unfold afterParse
      by_cases hh : po.host = pn.host
      · have hb : (po.host != pn.host) = false := by simp [hh]
        rw [hb]
        simp only [Bool.false_eq_true, ite_false]
        by_cases hs1 : po.scheme = httpScheme
        · have hb1 : (po.scheme == httpScheme) = true := by simp [hs1]
          rw [hb1]
          simp only [ite_true]
          cases hra : (P.port old).read with
          | none =>
            have hinv : P.port old = Port.invalid := by
              cases hp : P.port old <;> simp_all [Port.read]
            exact StripsAuth.oldPortRaised po pn ho hn hh hinv
          | some a =>
            simp only
            by_cases ha : a = some 80 ∨ a = none
            · rw [portTest_eq, decide_eq_true ha]
              simp only [ite_true]
              by_cases hs2 : pn.scheme = httpsScheme
              · have hb2 : (pn.scheme == httpsScheme) = true := by simp [hs2]
                rw [hb2]
                simp only [ite_true]
                cases hrb : (P.port new).read with
                | none =>
                  have hinv : P.port new = Port.invalid := by
                    cases hp : P.port new <;> simp_all [Port.read]
                  exact StripsAuth.newPortRaised po pn a ho hn hh hra hinv
                | some b =>
                  simp only
                  by_cases hb : b = some 443 ∨ b = none
                  · rw [portTest_eq, decide_eq_true hb]
                    simp only [ite_true]
                    exact StripsAuth.special po pn a b ho hn hh hra hrb ⟨hs1, ha, hs2, hb⟩
                  · rw [portTest_eq, decide_eq_false hb]
                    simp only [Bool.false_eq_true, ite_false]
                    exact afterSpecial_spec P old new po pn _ _ ho hn hh rfl rfl
                      (fun a' b' h1 h2 hsp => by
                        rw [hrb] at h2
                        cases h2
                        exact hb hsp.2.2.2)
              · have hb2 : (pn.scheme == httpsScheme) = false := by simp [hs2]
                rw [hb2]
                simp only [Bool.false_eq_true, ite_false]
                exact afterSpecial_spec P old new po pn _ _ ho hn hh rfl rfl
                  (fun _ _ _ _ hsp => hs2 hsp.2.2.1)
            · rw [portTest_eq, decide_eq_false ha]
              simp only [Bool.false_eq_true, ite_false]
              exact afterSpecial_spec P old new po pn _ _ ho hn hh rfl rfl
                (fun a' _ h1 _ hsp => by
                  rw [hra] at h1
                  cases h1
                  exact ha hsp.2.1)
        · have hb1 : (po.scheme == httpScheme) = false := by simp [hs1]
          rw [hb1]
          simp only [Bool.false_eq_true, ite_false]
          exact afterSpecial_spec P old new po pn _ _ ho hn hh rfl rfl (fun _ _ _ _ hsp => hs1 hsp.1)
      · have hb : (po.host != pn.host) = true := by simp [hh]
        rw [hb]
        simp only [ite_true]
        exact StripsAuth.hostChanged po pn ho hn hh

/-- The Prop names one outcome at most. -/
theorem stripsAuth_unique (o o' : Outcome) (h : StripsAuth P old new o) (h' : StripsAuth P old new o') :
    o = o' := by
  cases h <;> cases h' <;> simp_all [Port.read]

theorem shouldStripAuth_iff (o : Outcome) :
    shouldStripAuth P old new = o ↔ StripsAuth P old new o := by
  constructor
  · intro h
    rw [← h]
    exact shouldStripAuth_spec P old new
  · intro h
    exact stripsAuth_unique P old new _ _ (shouldStripAuth_spec P old new) h

/-! The program over answers that may be absent, for the conformance run. -/

/-- Lines 173-184 over port answers that may be absent: the old port answer is read first, then the new one. -/
def afterSpecialAsked (po pn : Parsed) (qo qn : Option Port) : Option Outcome :=
  match qo with
  | none => none
  | some ro =>
    match ro.read with
    | none => some (Outcome.portRaised Side.old)
    | some a =>
      match qn with
      | none => none
      | some rn =>
        match rn.read with
        | none => some (Outcome.portRaised Side.new)
        | some b =>
          let changedPort := a != b
          let changedScheme := po.scheme != pn.scheme
          let dflt := defaultPort po.scheme
          if !changedScheme && (a == dflt || a == none) && (b == dflt || b == none) then
            some (Outcome.returned false)
          else
            some (Outcome.returned (changedPort || changedScheme))

/-- Lines 158-184 over port answers that may be absent: each is read where the program reads that port. -/
def afterParseAsked (po pn : Parsed) (qo qn : Option Port) : Option Outcome :=
  if po.host != pn.host then some (Outcome.returned true)
  else if po.scheme == httpScheme then
    match qo with
    | none => none
    | some ro =>
      match ro.read with
      | none => some (Outcome.portRaised Side.old)
      | some a =>
        if a == some 80 || a == none then
          if pn.scheme == httpsScheme then
            match qn with
            | none => none
            | some rn =>
              match rn.read with
              | none => some (Outcome.portRaised Side.new)
              | some b =>
                if b == some 443 || b == none then some (Outcome.returned false)
                else afterSpecialAsked po pn qo qn
          else afterSpecialAsked po pn qo qn
        else afterSpecialAsked po pn qo qn
  else afterSpecialAsked po pn qo qn

/-- The program over answers that may be absent. -/
def shouldStripAuthAsked (Q : Asks) (old new : List Nat) : Option Outcome :=
  match Q.parse old with      -- clause 1: the old URL is parsed first
  | none => none
  | some Parse.raised => some (Outcome.parseRaised Side.old)
  | some (Parse.ok po) =>
    match Q.parse new with    -- clause 2: then the new URL
    | none => none
    | some Parse.raised => some (Outcome.parseRaised Side.new)
    | some (Parse.ok pn) => afterParseAsked po pn (Q.port old) (Q.port new)

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ s a, Q.parse s = some a → P.parse s = a) ∧ (∀ s r, Q.port s = some r → P.port s = r)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { parse := fun s => some (P.parse s), port := fun s => some (P.port s) }

/-- Where the asked lines 173-184 give an outcome, the program's lines give it on every two ports that agree. -/
theorem afterSpecialAsked_sound (po pn : Parsed) (qo qn : Option Port) (ro rn : Port) (o : Outcome)
    (h : afterSpecialAsked po pn qo qn = some o) (hro : ∀ r, qo = some r → ro = r)
    (hrn : ∀ r, qn = some r → rn = r) : afterSpecial po pn ro rn = o := by
  unfold afterSpecialAsked at h
  split at h
  · cases h
  · next ro' =>
    rw [hro ro' rfl]
    unfold afterSpecial
    split at h
    · cases h; rfl
    · next a hr =>
      split at h
      · cases h
      · next rn' =>
        rw [hrn rn' rfl]
        split at h
        · cases h; rfl
        · next b hr' =>
          simp only at h ⊢
          split at h
          · next hc => simp only [hc, ↓reduceIte]; cases h; rfl
          · next hc => simp only [hc]; cases h; rfl

/-- Where the asked lines 158-184 give an outcome, the program's lines give it on every two ports that agree. -/
theorem afterParseAsked_sound (po pn : Parsed) (qo qn : Option Port) (ro rn : Port) (o : Outcome)
    (h : afterParseAsked po pn qo qn = some o) (hro : ∀ r, qo = some r → ro = r)
    (hrn : ∀ r, qn = some r → rn = r) : afterParse po pn ro rn = o := by
  unfold afterParseAsked at h
  unfold afterParse
  split at h
  · next hc => simp only [hc, ↓reduceIte]; cases h; rfl
  · next hc =>
    simp only [hc]
    split at h
    · next hs =>
      simp only [hs, ↓reduceIte]
      split at h
      · cases h
      · next ro' =>
        rw [hro ro' rfl]
        split at h
        · cases h; rfl
        · next a hr =>
          split at h
          · next ha =>
            simp only [ha, ↓reduceIte]
            split at h
            · next hs' =>
              simp only [hs', ↓reduceIte]
              split at h
              · cases h
              · next rn' =>
                rw [hrn rn' rfl]
                split at h
                · cases h; rfl
                · next b hr' =>
                  split at h
                  · next hb => simp only [hb, ↓reduceIte]; cases h; rfl
                  · next hb =>
                    simp only [hb]
                    exact afterSpecialAsked_sound po pn _ _ _ _ o h (fun r e => by cases e; rfl) (fun r e => by cases e; rfl)
            · next hs' =>
              simp only [hs']
              exact afterSpecialAsked_sound po pn _ _ _ _ o h (fun r e => by cases e; rfl) hrn
          · next ha =>
            simp only [ha]
            exact afterSpecialAsked_sound po pn _ _ _ _ o h (fun r e => by cases e; rfl) hrn
    · next hs =>
      simp only [hs]
      exact afterSpecialAsked_sound po pn _ _ _ _ o h hro hrn

theorem shouldStripAuthAsked_sound (o : Outcome) (h : shouldStripAuthAsked Q old new = some o)
    (hA : Agrees Q P) : shouldStripAuth P old new = o := by
  unfold shouldStripAuthAsked at h
  unfold shouldStripAuth
  split at h
  · cases h
  · next hq => rw [hA.1 old _ hq]; cases h; rfl
  · next po hq =>
    rw [hA.1 old _ hq]
    simp only
    split at h
    · cases h
    · next hq' => rw [hA.1 new _ hq']; cases h; rfl
    · next pn hq' =>
      rw [hA.1 new _ hq']
      simp only
      exact afterParseAsked_sound po pn _ _ _ _ o h (hA.2 old) (hA.2 new)

/-- The asked lines 173-184 on two present port answers are the program's lines on them. -/
theorem afterSpecialAsked_some (po pn : Parsed) (ro rn : Port) :
    afterSpecialAsked po pn (some ro) (some rn) = some (afterSpecial po pn ro rn) := by
  unfold afterSpecialAsked afterSpecial
  dsimp only
  cases ro.read with
  | none => rfl
  | some a =>
    cases rn.read with
    | none => rfl
    | some b =>
      simp only
      split <;> rfl

/-- The asked lines 158-184 on two present port answers are the program's lines on them. -/
theorem afterParseAsked_some (po pn : Parsed) (ro rn : Port) :
    afterParseAsked po pn (some ro) (some rn) = some (afterParse po pn ro rn) := by
  unfold afterParseAsked afterParse
  split
  · rfl
  · split
    · dsimp only
      cases ro.read with
      | none => rfl
      | some a =>
        simp only
        split
        · split
          · cases rn.read with
            | none => rfl
            | some b =>
              simp only
              split
              · rfl
              · exact afterSpecialAsked_some po pn ro rn
          · exact afterSpecialAsked_some po pn ro rn
        · exact afterSpecialAsked_some po pn ro rn
    · exact afterSpecialAsked_some po pn ro rn

theorem shouldStripAuthAsked_total :
    shouldStripAuthAsked P.asks old new = some (shouldStripAuth P old new) := by
  unfold shouldStripAuthAsked shouldStripAuth Params.asks
  simp only
  cases P.parse old with
  | raised => rfl
  | ok po =>
    cases P.parse new with
    | raised => rfl
    | ok pn => exact afterParseAsked_some po pn _ _

/-- Where the host names differ the asked program gives true with no port answer at all. -/
theorem afterParseAsked_hostChanged_noPorts (po pn : Parsed) (h : po.host ≠ pn.host) :
    afterParseAsked po pn none none = some (Outcome.returned true) := by
  unfold afterParseAsked
  have hb : (po.host != pn.host) = true := by simp [h]
  rw [hb]
  rfl

/-- Where the host names are equal and the old port read raises, the asked program needs no new port answer. -/
theorem afterParseAsked_oldRaised_noNewPort (po pn : Parsed) (h : po.host = pn.host) :
    afterParseAsked po pn (some Port.invalid) none = some (Outcome.portRaised Side.old) := by
  unfold afterParseAsked
  have hb : (po.host != pn.host) = false := by simp [h]
  rw [hb]
  simp only [Bool.false_eq_true, ite_false]
  split <;> rfl

/-! The entry point. -/

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

-- a helper for shouldStripAuthRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => cases h
  | cons hd r ih =>
    obtain ⟨k', a'⟩ := hd
    unfold ask at h
    by_cases hk : k' = k
    · simp only [hk, ↓reduceIte] at h
      cases h
      cases hk
      exact List.Mem.head _
    · simp only [hk, ↓reduceIte] at h
      exact List.Mem.tail _ (ih h)

def shouldStripAuthRun (old new : List Nat) (parse : List (List Nat × Parse)) (port : List (List Nat × Port)) :
    Option Outcome :=
  shouldStripAuthAsked { parse := ask parse, port := ask port } old new

/-- P gives each row's answer. -/
def Covers (parse : List (List Nat × Parse)) (port : List (List Nat × Port)) (P : Params) : Prop :=
  (∀ s a, (s, a) ∈ parse → P.parse s = a) ∧ (∀ s r, (s, r) ∈ port → P.port s = r)

theorem shouldStripAuthRun_sound (parse : List (List Nat × Parse)) (port : List (List Nat × Port)) (o : Outcome)
    (h : shouldStripAuthRun old new parse port = some o) (hC : Covers parse port P) :
    shouldStripAuth P old new = o :=
  shouldStripAuthAsked_sound P _ old new o h
    ⟨fun s a hs => hC.1 s a (ask_mem parse s a hs), fun s r hs => hC.2 s r (ask_mem port s r hs)⟩

-- clause 1 on the entry point: with no parse row there is no outcome, on every input and every port table
theorem shouldStripAuthRun_nil (port : List (List Nat × Port)) : shouldStripAuthRun old new [] port = none := by
  unfold shouldStripAuthRun shouldStripAuthAsked
  simp only [ask]

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. Each URL is at most 2048 code points, and each of its code points is below
    1114112, the bound of the interpreter's text type. -/
def inDomain (old new : List Nat) : Bool :=
  decide (old.length ≤ 2048) && decide (new.length ≤ 2048) &&
  old.all (fun c => decide (c < 1114112)) && new.all (fun c => decide (c < 1114112))

/-! The named theorems. Each is over every input but `https_ne_http`, a side fact about two closed constants. -/

theorem host_change_strips (po pn : Parsed) (ho : P.parse old = Parse.ok po) (hn : P.parse new = Parse.ok pn)
    (h : po.host ≠ pn.host) : shouldStripAuth P old new = Outcome.returned true := by
  unfold shouldStripAuth
  rw [ho, hn]
  simp only
  unfold afterParse
  have hb : (po.host != pn.host) = true := by simp [h]
  rw [hb]
  rfl

theorem keeps_iff :
    shouldStripAuth P old new = Outcome.returned false ↔
    ∃ po pn a b, P.parse old = Parse.ok po ∧ P.parse new = Parse.ok pn ∧ po.host = pn.host ∧
      (P.port old).read = some a ∧ (P.port new).read = some b ∧
      ((po.scheme = httpScheme ∧ (a = some 80 ∨ a = none) ∧ pn.scheme = httpsScheme ∧ (b = some 443 ∨ b = none)) ∨
       (po.scheme = pn.scheme ∧ (a = defaultPort po.scheme ∨ a = none) ∧ (b = defaultPort po.scheme ∨ b = none)) ∨
       (po.scheme = pn.scheme ∧ a = b)) := by
  rw [shouldStripAuth_iff]
  constructor
  · intro h
    generalize hq : Outcome.returned false = q at h
    cases h with
    | oldParseRaised => cases hq
    | newParseRaised => cases hq
    | hostChanged => cases hq
    | oldPortRaised => cases hq
    | newPortRaised => cases hq
    | special po pn a b ho hn hh hpo hpn hs => exact ⟨po, pn, a, b, ho, hn, hh, hpo, hpn, Or.inl hs⟩
    | defaults po pn a b ho hn hh hpo hpn _ hd => exact ⟨po, pn, a, b, ho, hn, hh, hpo, hpn, Or.inr (Or.inl hd)⟩
    | last po pn a b ho hn hh hpo hpn _ _ =>
      injection hq with hq
      have hf : decide (a ≠ b ∨ po.scheme ≠ pn.scheme) = false := hq.symm
      simp only [decide_eq_false_iff_not, not_or, Classical.not_not] at hf
      exact ⟨po, pn, a, b, ho, hn, hh, hpo, hpn, Or.inr (Or.inr ⟨hf.2, hf.1⟩)⟩
  · intro h
    obtain ⟨po, pn, a, b, ho, hn, hh, hpo, hpn, hk⟩ := h
    by_cases hs : SpecialCase po pn a b
    · exact StripsAuth.special po pn a b ho hn hh hpo hpn hs
    · by_cases hd : DefaultPorts po pn a b
      · exact StripsAuth.defaults po pn a b ho hn hh hpo hpn hs hd
      · have he : po.scheme = pn.scheme ∧ a = b := by
          cases hk with
          | inl h1 => exact absurd h1 hs
          | inr h2 =>
            cases h2 with
            | inl h3 => exact absurd h3 hd
            | inr h4 => exact h4
        have hf : decide (a ≠ b ∨ po.scheme ≠ pn.scheme) = false := by
          simp only [decide_eq_false_iff_not, not_or, Classical.not_not]
          exact ⟨he.2, he.1⟩
        have hl := StripsAuth.last po pn a b ho hn hh hpo hpn hs hd
        rw [hf] at hl
        exact hl

theorem same_parse_keeps (po : Parsed) (ho : P.parse old = Parse.ok po) (hn : P.parse new = Parse.ok po)
    (hq : P.port new = P.port old) (hp : P.port old ≠ Port.invalid) :
    shouldStripAuth P old new = Outcome.returned false := by
  rw [keeps_iff]
  have hr : ∃ a, (P.port old).read = some a := by
    cases h : P.port old with
    | absent => exact ⟨none, rfl⟩
    | num n => exact ⟨some n, rfl⟩
    | invalid => exact absurd h hp
  obtain ⟨a, ha⟩ := hr
  exact ⟨po, po, a, a, ho, hn, rfl, ha, by rw [hq]; exact ha, Or.inr (Or.inr ⟨rfl, rfl⟩)⟩

/-- The scheme texts https and http differ. -/
theorem https_ne_http : httpsScheme ≠ httpScheme := by
  unfold httpsScheme httpScheme
  simp

-- stretch
theorem downgrade_strips (po pn : Parsed) (ho : P.parse old = Parse.ok po) (hn : P.parse new = Parse.ok pn)
    (hh : po.host = pn.host) (hs : po.scheme = httpsScheme) (hs' : pn.scheme = httpScheme)
    (hpo : P.port old ≠ Port.invalid) (hpn : P.port new ≠ Port.invalid) :
    shouldStripAuth P old new = Outcome.returned true := by
  rw [shouldStripAuth_iff]
  have hro : ∃ a, (P.port old).read = some a := by
    cases h : P.port old with
    | absent => exact ⟨none, rfl⟩
    | num n => exact ⟨some n, rfl⟩
    | invalid => exact absurd h hpo
  have hrn : ∃ b, (P.port new).read = some b := by
    cases h : P.port new with
    | absent => exact ⟨none, rfl⟩
    | num n => exact ⟨some n, rfl⟩
    | invalid => exact absurd h hpn
  obtain ⟨a, ha⟩ := hro
  obtain ⟨b, hb⟩ := hrn
  have hne : po.scheme ≠ pn.scheme := by
    rw [hs, hs']
    exact https_ne_http
  have hns : ¬ SpecialCase po pn a b := fun h => https_ne_http (hs.symm.trans h.1)
  have hnd : ¬ DefaultPorts po pn a b := fun h => hne h.1
  have hl := StripsAuth.last po pn a b ho hn hh ha hb hns hnd
  have ht : decide (a ≠ b ∨ po.scheme ≠ pn.scheme) = true := decide_eq_true (Or.inr hne)
  rw [ht] at hl
  exact hl
