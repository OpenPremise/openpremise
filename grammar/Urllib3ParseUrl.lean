/-
M-URLLIB3-PARSE-URL: urllib3's URL parser, the scheme, the userinfo, the host and the port.

A model of `urllib3.util.parse_url` at release 2.8.0 (`src/urllib3/util/url.py`, lines 471-577): when the call
returns and what it raises otherwise, and, where it returns, the `scheme`, `auth`, `host` and `port` fields of the
returned `Url`. The full match of the host-and-port pattern, the userinfo encode and the host normalisation are
parameters. A text is a list of code points. The statement is in premises/nodes/M-URLLIB3-PARSE-URL/NOTES.md.
-/

namespace Assure.Urllib3ParseUrl

/-- What the full match of the host-and-port pattern gave for a text. -/
inductive HostPort where
  | noMatch                                               -- the pattern did not match the whole text
  | matched (host : List Nat) (port : Option (List Nat))  -- its host group, and its port group where the colon matched
  deriving Repr, DecidableEq

/-- What the host normalisation did. -/
inductive Norm where
  | ok (host : Option (List Nat))   -- it returned this host, or None
  | raised                          -- it raised, whatever the class
  deriving Repr, DecidableEq

/-- The functions the call hands a decision to. -/
structure Params where
  hostPort : List Nat → HostPort                           -- the full match on the text after the last at sign
  encode   : List Nat → List Nat                           -- the userinfo encode of a non-empty userinfo
  norm     : Option (List Nat) → Option (List Nat) → Norm  -- the host normalisation of a host, under a scheme

/-- The same functions, each of whose answers may be absent. -/
structure Asks where
  hostPort : List Nat → Option HostPort
  encode   : List Nat → Option (List Nat)
  norm     : Option (List Nat) → Option (List Nat) → Option Norm

/-- How the call ends. -/
inductive Outcome where
  | invalidChar (hostPort : List Nat) (c : Nat)   -- clause 8: the text after the last at sign, and its first code point 0-32 or 127
  | invalidHostOrPort (hostPort : List Nat)       -- clause 8
  | portOutOfRange (url : List Nat)               -- clause 10: the url after the prefix of clause 2
  | hostRaised                                    -- clause 11
  | returned (scheme auth host : Option (List Nat)) (port : Option Nat)  -- clauses 1 and 12
  deriving Repr, DecidableEq

/-! ## The Prop, written from the statement's clauses -/

/-- A letter: `A` to `Z` or `a` to `z`. -/
def Letter (c : Nat) : Prop := (65 ≤ c ∧ c ≤ 90) ∨ (97 ≤ c ∧ c ≤ 122)

/-- Clause 2: a code point of the run after the first letter of the prefix test: a letter, a digit, `+` or `-`. -/
def TestClass (d : Nat) : Prop := Letter d ∨ (48 ≤ d ∧ d ≤ 57) ∨ d = 43 ∨ d = 45

/-- Clause 3: a code point of the scheme after its first letter: as clause 2's run, and `.` also. -/
def SchemeClass (d : Nat) : Prop := TestClass d ∨ d = 46

/-- Clause 4: the code points that end the authority: `\`, `/`, `?` and `#`. -/
def AuthorityStop (d : Nat) : Prop := d = 92 ∨ d = 47 ∨ d = 63 ∨ d = 35

/-- Clause 8: a code point that is at most 32 or is 127. -/
def Invalid (d : Nat) : Prop := d ≤ 32 ∨ d = 127

/-- Clause 2: the url starts with `/`, or with a letter, a run of letters, digits, `+` and `-`, and a `:`. -/
def PassesPrefixTest (url : List Nat) : Prop :=
  (∃ t, url = 47 :: t) ∨
  ∃ c run t, url = c :: run ++ 58 :: t ∧ Letter c ∧ ∀ d ∈ run, TestClass d

/-- Clause 2: the url of the later clauses. -/
def Prefixed (url u : List Nat) : Prop :=
  (PassesPrefixTest url ∧ u = url) ∨ (¬ PassesPrefixTest url ∧ u = 47 :: 47 :: url)

/-- Clause 3: the scheme and the rest. -/
def SchemeAndRest (u : List Nat) (s : Option (List Nat)) (rest : List Nat) : Prop :=
  (∃ c run, u = c :: run ++ 58 :: rest ∧ Letter c ∧ (∀ d ∈ run, SchemeClass d) ∧ s = some (c :: run)) ∨
  ((¬ ∃ c run t, u = c :: run ++ 58 :: t ∧ Letter c ∧ ∀ d ∈ run, SchemeClass d) ∧ s = none ∧ rest = u)

/-- Clause 4: the authority, the longest run free of `\`, `/`, `?` and `#` after a leading `//`, or None. -/
def AuthorityOf (rest : List Nat) (a : Option (List Nat)) : Prop :=
  (∃ t post, rest = 47 :: 47 :: (t ++ post) ∧ (∀ d ∈ t, ¬ AuthorityStop d) ∧
      (post = [] ∨ ∃ e post', post = e :: post' ∧ AuthorityStop e) ∧ a = some t) ∨
  ((¬ ∃ t, rest = 47 :: 47 :: t) ∧ a = none)

/-- Clause 5: the lowering of a text. -/
def lowering (s : List Nat) : List Nat := s.map (fun c => if 65 ≤ c ∧ c ≤ 90 then c + 32 else c)

/-- Clause 5: the scheme counts for normalisation: None, or lowered to `http` or `https`. -/
def Counts (s : Option (List Nat)) : Prop :=
  s = none ∨ ∃ x, s = some x ∧ (lowering x = [104, 116, 116, 112] ∨ lowering x = [104, 116, 116, 112, 115])

/-- Clause 6: the split of the authority at its last `@`. -/
def SplitAt (a ui t : List Nat) : Prop :=
  (a = ui ++ 64 :: t ∧ 64 ∉ t) ∨ (64 ∉ a ∧ ui = [] ∧ t = a)

/-- Clause 6: an empty userinfo is None. -/
def UserinfoOf (ui : List Nat) (o : Option (List Nat)) : Prop :=
  (ui = [] ∧ o = none) ∨ (ui ≠ [] ∧ o = some ui)

/-- Clause 9: the userinfo after the encode, which is asked only for a userinfo under a scheme that counts. -/
def Encoded (P : Params) (cnt : Prop) (uo ao : Option (List Nat)) : Prop :=
  (uo = none ∧ ao = none) ∨ ∃ x, uo = some x ∧ ((cnt ∧ ao = some (P.encode x)) ∨ (¬ cnt ∧ ao = some x))

/-- Clause 10: the port's value: none for no port group and for an empty one, the decimal value otherwise. -/
def PortValue (p : Option (List Nat)) (v : Option Nat) : Prop :=
  (p = none ∧ v = none) ∨ (p = some [] ∧ v = none) ∨
  ∃ ds, p = some ds ∧ ds ≠ [] ∧ v = some (ds.foldl (fun a d => a * 10 + (d - 48)) 0)

/-- Clauses 2 to 5, and the url is not empty: the url after the prefix, its lowered scheme, whether it counts,
    and the authority. -/
def Front (url u : List Nat) (s : Option (List Nat)) (cnt : Prop) (a : Option (List Nat)) : Prop :=
  url ≠ [] ∧ ∃ s0 rest, Prefixed url u ∧ SchemeAndRest u s0 rest ∧ AuthorityOf rest a ∧
    s = s0.map lowering ∧ (cnt ↔ Counts s0)

/-- Clauses 6 and 7: a non-empty authority, its split and the text the match is asked for. -/
def Split (a : Option (List Nat)) (ui t : List Nat) : Prop :=
  ∃ x, a = some x ∧ x ≠ [] ∧ SplitAt x ui t

/-- Clauses 2 to 10: the call reaches the host normalisation with this scheme, userinfo, host and port. -/
def Reaches (P : Params) (url : List Nat) (s auth host : Option (List Nat)) (port : Option Nat) : Prop :=
  ∃ u cnt a, Front url u s cnt a ∧
    (-- clause 6: an authority that is None or empty
     ((a = none ∨ a = some []) ∧ auth = none ∧ host = none ∧ port = none) ∨
     -- clauses 6, 7, 9 and 10: the match, the encode and a port that passes the range test
     ∃ ui t h p uo, Split a ui t ∧ P.hostPort t = HostPort.matched h p ∧ UserinfoOf ui uo ∧
       Encoded P cnt uo auth ∧ host = some h ∧ PortValue p port ∧ ∀ v, port = some v → v ≤ 65535)

/-- The behaviour of `parse_url`, one case per exit. -/
inductive ParsesUrl (P : Params) (url : List Nat) : Outcome → Prop where
  /-- Clause 1: the empty url. -/
  | empty (h : url = []) : ParsesUrl P url (Outcome.returned none none none none)
  /-- Clauses 2 to 7 and 8: no match, and the text holds a code point at most 32 or 127; the first is named. -/
  | invalidChar (u : List Nat) (s : Option (List Nat)) (cnt : Prop) (a : Option (List Nat)) (ui t : List Nat)
      (c : Nat) (pre post : List Nat)
      (hf : Front url u s cnt a) (hs : Split a ui t) (hm : P.hostPort t = HostPort.noMatch)
      (ht : t = pre ++ c :: post) (hc : Invalid c) (hpre : ∀ d ∈ pre, ¬ Invalid d) :
      ParsesUrl P url (Outcome.invalidChar t c)
  /-- Clauses 2 to 7 and 8: no match, and the text holds no such code point. -/
  | invalidHostOrPort (u : List Nat) (s : Option (List Nat)) (cnt : Prop) (a : Option (List Nat))
      (ui t : List Nat)
      (hf : Front url u s cnt a) (hs : Split a ui t) (hm : P.hostPort t = HostPort.noMatch)
      (hn : ∀ d ∈ t, ¬ Invalid d) :
      ParsesUrl P url (Outcome.invalidHostOrPort t)
  /-- Clauses 2 to 7, 9 and 10: a match whose port's value is above 65535; the location is the url of clause 2. -/
  | portOutOfRange (u : List Nat) (s : Option (List Nat)) (cnt : Prop) (a : Option (List Nat)) (ui t h : List Nat)
      (p : Option (List Nat)) (uo auth : Option (List Nat)) (v : Nat)
      (hf : Front url u s cnt a) (hs : Split a ui t) (hm : P.hostPort t = HostPort.matched h p)
      (hu : UserinfoOf ui uo) (he : Encoded P cnt uo auth) (hp : PortValue p (some v)) (hv : 65535 < v) :
      ParsesUrl P url (Outcome.portOutOfRange u)
  /-- Clause 11: the host normalisation raised. -/
  | hostRaised (s auth host : Option (List Nat)) (port : Option Nat)
      (hr : Reaches P url s auth host port) (hn : P.norm host s = Norm.raised) :
      ParsesUrl P url Outcome.hostRaised
  /-- Clause 12: the normalisation returned, and so does the call. -/
  | returned (s auth host : Option (List Nat)) (port : Option Nat) (h : Option (List Nat))
      (hr : Reaches P url s auth host port) (hn : P.norm host s = Norm.ok h) :
      ParsesUrl P url (Outcome.returned s auth h port)

/-! ## The program, written from the source's control flow (lines 499-577) -/

/-- An ASCII letter. -/
def isLetter (c : Nat) : Bool := (65 ≤ c && c ≤ 90) || (97 ≤ c && c ≤ 122)

/-- The class `[a-zA-Z0-9+-]` of line 19. -/
def schemeTestChar (c : Nat) : Bool := isLetter c || (48 ≤ c && c ≤ 57) || c == 43 || c == 45

/-- The class `[a-zA-Z0-9+.-]` of line 22. -/
def schemeChar (c : Nat) : Bool := schemeTestChar c || c == 46

/-- Put a code point before the first part of a pair, where there is one. -/
def consFst (c : Nat) : Option (List Nat × List Nat) → Option (List Nat × List Nat)
  | none => none
  | some (p, q) => some (c :: p, q)

/-- A run of the class up to the first `:`, and what follows that `:`; none where the run meets another code point
    or the text ends first. -/
def runToColon (f : Nat → Bool) : List Nat → Option (List Nat × List Nat)
  | [] => none
  | c :: r => if c = 58 then some ([], r) else if f c then consFst c (runToColon f r) else none

/-- Line 503: `_SCHEME_RE.search(url)`. -/
def schemeTest : List Nat → Bool
  | [] => false
  | c :: r => c == 47 || (isLetter c && (runToColon schemeTestChar r).isSome)

/-- Lines 503-504: the url, prefixed with `//` where the test fails. -/
def prefixed (url : List Nat) : List Nat := if schemeTest url then url else 47 :: 47 :: url

/-- Line 516: the scheme group of the URI pattern and the text after its colon. -/
def splitScheme : List Nat → Option (List Nat) × List Nat
  | [] => (none, [])
  | c :: r =>
    if isLetter c then
      match runToColon schemeChar r with
      | some (p, q) => (some (c :: p), q)
      | none => (none, c :: r)
    else (none, c :: r)

/-- Line 516: the longest run with none of `\`, `/`, `?` and `#`. -/
def authorityRun : List Nat → List Nat
  | [] => []
  | c :: r => if c = 92 ∨ c = 47 ∨ c = 63 ∨ c = 35 then [] else c :: authorityRun r

/-- Line 516: the authority group: after a leading `//`, or None. -/
def authorityGroup : List Nat → Option (List Nat)
  | 47 :: 47 :: r => some (authorityRun r)
  | _ => none

/-- The lowering of one code point. -/
def lowerChar (c : Nat) : Nat := if 65 ≤ c ∧ c ≤ 90 then c + 32 else c

/-- Lines 519-520: `scheme.lower()` on the scheme's ASCII code points. -/
def lowerText : List Nat → List Nat
  | [] => []
  | c :: r => lowerChar c :: lowerText r

/-- Lines 519-520: the scheme after the lowering. -/
def lowerScheme : Option (List Nat) → Option (List Nat)
  | none => none
  | some x => some (lowerText x)

/-- Line 517: `scheme is None or scheme.lower() in _NORMALIZABLE_SCHEMES`. -/
def normalizable : Option (List Nat) → Bool
  | none => true
  | some x => lowerText x == [104, 116, 116, 112] || lowerText x == [104, 116, 116, 112, 115]

/-- Line 523: `rpartition("@")`: the text before the last `@` and after it, or none where there is no `@`. -/
def splitLastAt : List Nat → Option (List Nat × List Nat)
  | [] => none
  | c :: r =>
    match splitLastAt r with
    | some (p, q) => some (c :: p, q)
    | none => if c = 64 then some ([], r) else none

/-- Line 524: `auth or None`. -/
def nonEmpty : List Nat → Option (List Nat)
  | [] => none
  | c :: r => some (c :: r)

/-- Lines 523-524: the userinfo of the authority. -/
def userinfo (a : List Nat) : Option (List Nat) :=
  match splitLastAt a with
  | some (p, _) => nonEmpty p
  | none => none

/-- Line 523: the host-and-port text of the authority. -/
def hostPortText (a : List Nat) : List Nat :=
  match splitLastAt a with
  | some (_, q) => q
  | none => a

/-- Line 527: `_HOST_INVALID_CHAR_RE.search(host_port)`: the first code point at most 32 or 127. -/
def firstInvalid : List Nat → Option Nat
  | [] => none
  | c :: r => if c ≤ 32 ∨ c = 127 then some c else firstInvalid r

/-- Line 543: `int(port)` on a run of ASCII digits, with an accumulator. -/
def decimal (acc : Nat) : List Nat → Nat
  | [] => acc
  | d :: r => decimal (acc * 10 + (d - 48)) r

/-- Lines 537-538: an empty port group is None. -/
def dropEmptyPort : Option (List Nat) → Option (List Nat)
  | some [] => none
  | p => p

/-- Lines 535-536: the encode of a non-empty userinfo under a scheme that counts. -/
def encodeUserinfo (P : Params) (cnt : Bool) : Option (List Nat) → Option (List Nat)
  | none => none
  | some x => if cnt then some (P.encode x) else some x

/-- Lines 549 and 569-577: the host normalisation and the return. -/
def normalizeStep (P : Params) (s auth host : Option (List Nat)) (port : Option Nat) : Outcome :=
  match P.norm host s with
  | Norm.ok h => Outcome.returned s auth h port
  | Norm.raised => Outcome.hostRaised

/-- Lines 542-547: the port's read and range test, then the normalisation. -/
def portStep (P : Params) (u : List Nat) (s auth host : Option (List Nat)) : Option (List Nat) → Outcome
  | none => normalizeStep P s auth host none
  | some ds => if decimal 0 ds ≤ 65535 then normalizeStep P s auth host (some (decimal 0 ds))
               else Outcome.portOutOfRange u

/-- Lines 525-538: the full match, its two refusals, the groups, the encode and the empty port. -/
def matchStep (P : Params) (u : List Nat) (s : Option (List Nat)) (cnt : Bool) (a : List Nat) : Outcome :=
  match P.hostPort (hostPortText a) with
  | HostPort.noMatch =>
    match firstInvalid (hostPortText a) with
    | some c => Outcome.invalidChar (hostPortText a) c
    | none => Outcome.invalidHostOrPort (hostPortText a)
  | HostPort.matched h p => portStep P u s (encodeUserinfo P cnt (userinfo a)) (some h) (dropEmptyPort p)

/-- Lines 516-549 on the url after the prefix. -/
def afterPrefix (P : Params) (u : List Nat) : Outcome :=
  match authorityGroup (splitScheme u).2 with
  | none => normalizeStep P (lowerScheme (splitScheme u).1) none none none
  | some [] => normalizeStep P (lowerScheme (splitScheme u).1) none none none
  | some (c :: r) => matchStep P u (lowerScheme (splitScheme u).1) (normalizable (splitScheme u).1) (c :: r)

/-- `parse_url(url)`, lines 499-577. -/
def parseUrl (P : Params) (url : List Nat) : Outcome :=
  match url with
  | [] => Outcome.returned none none none none
  | c :: r => afterPrefix P (prefixed (c :: r))

/-! ## The program over answers that may be absent -/

/-- Line 549 over a table. -/
def normalizeAsked (Q : Asks) (s auth host : Option (List Nat)) (port : Option Nat) : Option Outcome :=
  match Q.norm host s with
  | none => none
  | some (Norm.ok h) => some (Outcome.returned s auth h port)
  | some Norm.raised => some Outcome.hostRaised

/-- Lines 542-547 over a table. -/
def portAsked (Q : Asks) (u : List Nat) (s auth host : Option (List Nat)) : Option (List Nat) → Option Outcome
  | none => normalizeAsked Q s auth host none
  | some ds => if decimal 0 ds ≤ 65535 then normalizeAsked Q s auth host (some (decimal 0 ds))
               else some (Outcome.portOutOfRange u)

/-- Lines 535-536 over a table. -/
def encodeAsked (Q : Asks) (cnt : Bool) : Option (List Nat) → Option (Option (List Nat))
  | none => some none
  | some x => if cnt then (match Q.encode x with
                           | none => none
                           | some e => some (some e))
              else some (some x)

/-- Lines 525-538 over a table. -/
def matchAsked (Q : Asks) (u : List Nat) (s : Option (List Nat)) (cnt : Bool) (a : List Nat) : Option Outcome :=
  match Q.hostPort (hostPortText a) with
  | none => none
  | some HostPort.noMatch =>
    match firstInvalid (hostPortText a) with
    | some c => some (Outcome.invalidChar (hostPortText a) c)
    | none => some (Outcome.invalidHostOrPort (hostPortText a))
  | some (HostPort.matched h p) =>
    match encodeAsked Q cnt (userinfo a) with
    | none => none
    | some au => portAsked Q u s au (some h) (dropEmptyPort p)

/-- Lines 516-549 over a table. -/
def afterPrefixAsked (Q : Asks) (u : List Nat) : Option Outcome :=
  match authorityGroup (splitScheme u).2 with
  | none => normalizeAsked Q (lowerScheme (splitScheme u).1) none none none
  | some [] => normalizeAsked Q (lowerScheme (splitScheme u).1) none none none
  | some (c :: r) => matchAsked Q u (lowerScheme (splitScheme u).1) (normalizable (splitScheme u).1) (c :: r)

/-- `parse_url(url)` over answers that may be absent: none where an answer it reads is absent. -/
def parseUrlAsked (Q : Asks) (url : List Nat) : Option Outcome :=
  match url with
  | [] => some (Outcome.returned none none none none)
  | c :: r => afterPrefixAsked Q (prefixed (c :: r))

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ t a, Q.hostPort t = some a → P.hostPort t = a) ∧ (∀ t a, Q.encode t = some a → P.encode t = a) ∧
  (∀ h s a, Q.norm h s = some a → P.norm h s = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { hostPort := fun t => some (P.hostPort t), encode := fun t => some (P.encode t),
    norm := fun h s => some (P.norm h s) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point of the conformance run: the url's code points and the three recorded tables. -/
def parseUrlRun (url : List Nat) (hostPort : List (List Nat × HostPort)) (encode : List (List Nat × List Nat))
    (norm : List ((Option (List Nat) × Option (List Nat)) × Norm)) : Option Outcome :=
  parseUrlAsked { hostPort := ask hostPort, encode := ask encode, norm := fun h s => ask norm (h, s) } url

/-- P gives each row's answer. -/
def Covers (hostPort : List (List Nat × HostPort)) (encode : List (List Nat × List Nat))
    (norm : List ((Option (List Nat) × Option (List Nat)) × Norm)) (P : Params) : Prop :=
  (∀ t a, (t, a) ∈ hostPort → P.hostPort t = a) ∧ (∀ t a, (t, a) ∈ encode → P.encode t = a) ∧
  (∀ h s a, ((h, s), a) ∈ norm → P.norm h s = a)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The url is at most 2048 code points, each at most 1114111, the largest code point
    a text of the interpreter can hold. -/
def inDomain (url : List Nat) : Bool :=
  decide (url.length ≤ 2048) && url.all (fun c => decide (c ≤ 1114111))

/-- The environment: the recorded answers of the host-and-port match for which agreement with the library is
    claimed, read from the recorded table alone. Every port group a recorded match gives is a run of ASCII digits,
    the empty run included, which is every port group the pattern can give; the program reads such a run as its
    decimal value, as the interpreter's int does. No theorem takes this as a hypothesis. -/
def portsInScope (hostPort : List (List Nat × HostPort)) : Bool :=
  hostPort.all (fun r => match r.2 with
    | HostPort.matched _ (some ds) => ds.all (fun d => decide (48 ≤ d) && decide (d ≤ 57))
    | _ => true)

/-! ## The interface for the conformance run -/

theorem normalizeAsked_sound (P : Params) (Q : Asks) (s auth host : Option (List Nat)) (port : Option Nat)
    (o : Outcome) (h : normalizeAsked Q s auth host port = some o) (hA : Agrees Q P) :
    normalizeStep P s auth host port = o := by
  unfold normalizeAsked at h
  unfold normalizeStep
  split at h
  · cases h
  · rename_i h' hq
    rw [hA.2.2 _ _ _ hq]
    cases h
    rfl
  · rename_i hq
    rw [hA.2.2 _ _ _ hq]
    cases h
    rfl

theorem portAsked_sound (P : Params) (Q : Asks) (u : List Nat) (s auth host : Option (List Nat))
    (p : Option (List Nat)) (o : Outcome) (h : portAsked Q u s auth host p = some o) (hA : Agrees Q P) :
    portStep P u s auth host p = o := by
  cases p with
  | none => exact normalizeAsked_sound P Q _ _ _ _ _ h hA
  | some ds =>
    simp only [portAsked] at h
    simp only [portStep]
    by_cases hle : decimal 0 ds ≤ 65535
    · simp only [hle, ite_true] at h ⊢
      exact normalizeAsked_sound P Q _ _ _ _ _ h hA
    · simp only [hle, ite_false, Option.some.injEq] at h ⊢
      exact h

theorem encodeAsked_sound (P : Params) (Q : Asks) (cnt : Bool) (uo : Option (List Nat))
    (au : Option (List Nat)) (h : encodeAsked Q cnt uo = some au) (hA : Agrees Q P) :
    encodeUserinfo P cnt uo = au := by
  cases uo with
  | none => cases h; rfl
  | some x =>
    unfold encodeAsked at h
    unfold encodeUserinfo
    cases cnt with
    | false => simp only [Bool.false_eq_true, ite_false, Option.some.injEq] at h ⊢; exact h
    | true =>
      simp only [ite_true] at h ⊢
      split at h
      · cases h
      · rename_i e hq
        rw [hA.2.1 _ _ hq]
        cases h
        rfl

theorem matchAsked_sound (P : Params) (Q : Asks) (u : List Nat) (s : Option (List Nat)) (cnt : Bool)
    (a : List Nat) (o : Outcome) (h : matchAsked Q u s cnt a = some o) (hA : Agrees Q P) :
    matchStep P u s cnt a = o := by
  unfold matchAsked at h
  unfold matchStep
  split at h
  · cases h
  · rename_i hq
    rw [hA.1 _ _ hq]
    simp only
    split at h <;> (cases h; simp only [*])
  · rename_i h0 p hq
    rw [hA.1 _ _ hq]
    simp only
    split at h
    · cases h
    · rename_i au he
      rw [encodeAsked_sound P Q _ _ _ he hA]
      exact portAsked_sound P Q _ _ _ _ _ _ h hA

theorem afterPrefixAsked_sound (P : Params) (Q : Asks) (u : List Nat) (o : Outcome)
    (h : afterPrefixAsked Q u = some o) (hA : Agrees Q P) : afterPrefix P u = o := by
  unfold afterPrefixAsked at h
  unfold afterPrefix
  split at h
  · rename_i hg
    exact normalizeAsked_sound P Q _ _ _ _ _ h hA
  · rename_i hg
    exact normalizeAsked_sound P Q _ _ _ _ _ h hA
  · rename_i c r hg
    exact matchAsked_sound P Q _ _ _ _ _ h hA

variable (P : Params) (Q : Asks) (url : List Nat)

theorem parseUrlAsked_sound (o : Outcome) (h : parseUrlAsked Q url = some o) (hA : Agrees Q P) :
    parseUrl P url = o := by
  cases url with
  | nil => cases h; rfl
  | cons c r => exact afterPrefixAsked_sound P Q _ o h hA

theorem normalizeAsked_total (s auth host : Option (List Nat)) (port : Option Nat) :
    normalizeAsked P.asks s auth host port = some (normalizeStep P s auth host port) := by
  unfold normalizeAsked normalizeStep Params.asks
  simp only
  cases P.norm host s <;> rfl

theorem portAsked_total (u : List Nat) (s auth host : Option (List Nat)) (p : Option (List Nat)) :
    portAsked P.asks u s auth host p = some (portStep P u s auth host p) := by
  cases p with
  | none => exact normalizeAsked_total P _ _ _ _
  | some ds =>
    simp only [portAsked, portStep]
    by_cases hle : decimal 0 ds ≤ 65535
    · simp only [hle, ite_true]
      exact normalizeAsked_total P _ _ _ _
    · simp only [hle, ite_false]

theorem encodeAsked_total (cnt : Bool) (uo : Option (List Nat)) :
    encodeAsked P.asks cnt uo = some (encodeUserinfo P cnt uo) := by
  cases uo with
  | none => rfl
  | some x => cases cnt <;> rfl

theorem matchAsked_total (u : List Nat) (s : Option (List Nat)) (cnt : Bool) (a : List Nat) :
    matchAsked P.asks u s cnt a = some (matchStep P u s cnt a) := by
  unfold matchAsked matchStep
  simp only [Params.asks]
  cases P.hostPort (hostPortText a) with
  | noMatch => simp only; cases firstInvalid (hostPortText a) <;> rfl
  | matched h p =>
    simp only
    have he := encodeAsked_total P cnt (userinfo a)
    simp only [Params.asks] at he
    rw [he]
    exact portAsked_total P _ _ _ _ _

theorem parseUrlAsked_total : parseUrlAsked P.asks url = some (parseUrl P url) := by
  cases url with
  | nil => rfl
  | cons c r =>
    unfold parseUrlAsked parseUrl afterPrefixAsked afterPrefix
    simp only
    split
    · exact normalizeAsked_total P _ _ _ _
    · exact normalizeAsked_total P _ _ _ _
    · exact matchAsked_total P _ _ _ _

-- a helper for parseUrlRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => cases h
  | cons r t ih =>
    obtain ⟨k', a'⟩ := r
    unfold ask at h
    split at h
    · rename_i hk
      cases h
      rw [hk]
      exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (ih h)

theorem parseUrlRun_sound (hostPort : List (List Nat × HostPort)) (encode : List (List Nat × List Nat))
    (norm : List ((Option (List Nat) × Option (List Nat)) × Norm)) (o : Outcome)
    (h : parseUrlRun url hostPort encode norm = some o) (hC : Covers hostPort encode norm P) :
    parseUrl P url = o := by
  refine parseUrlAsked_sound P _ url o h ⟨?_, ?_, ?_⟩
  · intro t a ha
    exact hC.1 t a (ask_mem _ _ _ ha)
  · intro t a ha
    exact hC.2.1 t a (ask_mem _ _ _ ha)
  · intro h' s a ha
    exact hC.2.2 h' s a (ask_mem _ _ _ ha)

-- clause 1: the empty url returns every field None, and on the entry point it asks no table
theorem parseUrl_empty : parseUrl P [] = Outcome.returned none none none none := rfl

theorem parseUrlRun_empty (hostPort : List (List Nat × HostPort)) (encode : List (List Nat × List Nat))
    (norm : List ((Option (List Nat) × Option (List Nat)) × Norm)) :
    parseUrlRun [] hostPort encode norm = some (Outcome.returned none none none none) := rfl

/-! ## What a returned outcome carries -/

theorem normalizeStep_ret (s auth host : Option (List Nat)) (port : Option Nat) (s' a' h' : Option (List Nat))
    (p' : Option Nat) (hr : normalizeStep P s auth host port = Outcome.returned s' a' h' p') :
    s' = s ∧ P.norm host s = Norm.ok h' ∧ p' = port := by
  unfold normalizeStep at hr
  split at hr
  · rename_i h0 hn
    cases hr
    exact ⟨rfl, hn, rfl⟩
  · cases hr

theorem portStep_ret (u : List Nat) (s auth host : Option (List Nat)) (p : Option (List Nat))
    (s' a' h' : Option (List Nat)) (p' : Option Nat)
    (hr : portStep P u s auth host p = Outcome.returned s' a' h' p') :
    s' = s ∧ (∃ h0, P.norm h0 s = Norm.ok h') ∧ ∀ v, p' = some v → v ≤ 65535 := by
  cases p with
  | none =>
    obtain ⟨h1, h2, h3⟩ := normalizeStep_ret P _ _ _ _ _ _ _ _ hr
    exact ⟨h1, ⟨_, h2⟩, fun v hv => by rw [h3] at hv; cases hv⟩
  | some ds =>
    simp only [portStep] at hr
    by_cases hle : decimal 0 ds ≤ 65535
    · simp only [hle, ite_true] at hr
      obtain ⟨h1, h2, h3⟩ := normalizeStep_ret P _ _ _ _ _ _ _ _ hr
      refine ⟨h1, ⟨_, h2⟩, fun v hv => ?_⟩
      rw [h3, Option.some.injEq] at hv
      rw [← hv]
      exact hle
    · simp only [hle, ite_false] at hr
      cases hr

theorem matchStep_ret (u : List Nat) (s : Option (List Nat)) (cnt : Bool) (a : List Nat)
    (s' a' h' : Option (List Nat)) (p' : Option Nat)
    (hr : matchStep P u s cnt a = Outcome.returned s' a' h' p') :
    s' = s ∧ (∃ h0, P.norm h0 s = Norm.ok h') ∧ ∀ v, p' = some v → v ≤ 65535 := by
  unfold matchStep at hr
  split at hr
  · split at hr <;> cases hr
  · exact portStep_ret P _ _ _ _ _ _ _ _ _ hr

theorem afterPrefix_ret (u : List Nat) (s' a' h' : Option (List Nat)) (p' : Option Nat)
    (hr : afterPrefix P u = Outcome.returned s' a' h' p') :
    s' = lowerScheme (splitScheme u).1 ∧ (∃ h0, P.norm h0 s' = Norm.ok h') ∧ ∀ v, p' = some v → v ≤ 65535 := by
  have key : s' = lowerScheme (splitScheme u).1 ∧ (∃ h0, P.norm h0 (lowerScheme (splitScheme u).1) = Norm.ok h') ∧
      ∀ v, p' = some v → v ≤ 65535 := by
    unfold afterPrefix at hr
    split at hr
    · obtain ⟨h1, h2, h3⟩ := normalizeStep_ret P _ _ _ _ _ _ _ _ hr
      exact ⟨h1, ⟨_, h2⟩, fun v hv => by rw [h3] at hv; cases hv⟩
    · obtain ⟨h1, h2, h3⟩ := normalizeStep_ret P _ _ _ _ _ _ _ _ hr
      exact ⟨h1, ⟨_, h2⟩, fun v hv => by rw [h3] at hv; cases hv⟩
    · exact matchStep_ret P _ _ _ _ _ _ _ _ hr
  obtain ⟨h1, h2, h3⟩ := key
  exact ⟨h1, by rw [h1]; exact h2, h3⟩

theorem returned_facts (c : Nat) (r : List Nat) (s' a' h' : Option (List Nat)) (p' : Option Nat)
    (hr : parseUrl P (c :: r) = Outcome.returned s' a' h' p') :
    s' = lowerScheme (splitScheme (prefixed (c :: r))).1 ∧ (∃ h0, P.norm h0 s' = Norm.ok h') ∧
      ∀ v, p' = some v → v ≤ 65535 :=
  afterPrefix_ret P _ _ _ _ _ hr

theorem port_le (s a h : Option (List Nat)) (p : Nat)
    (hr : parseUrl P url = Outcome.returned s a h (some p)) : p ≤ 65535 := by
  cases url with
  | nil => cases hr
  | cons c r => exact (returned_facts P c r _ _ _ _ hr).2.2 p rfl

theorem host_from_norm (s a h : Option (List Nat)) (p : Option Nat) (hne : url ≠ [])
    (hr : parseUrl P url = Outcome.returned s a h p) : ∃ h0, P.norm h0 s = Norm.ok h := by
  cases url with
  | nil => exact absurd rfl hne
  | cons c r => exact (returned_facts P c r _ _ _ _ hr).2.1

theorem lowerChar_not_upper (c : Nat) : ¬ (65 ≤ lowerChar c ∧ lowerChar c ≤ 90) := by
  unfold lowerChar
  by_cases hc : 65 ≤ c ∧ c ≤ 90
  · simp only [hc, and_self, ite_true]
    omega
  · have e : (if 65 ≤ c ∧ c ≤ 90 then c + 32 else c) = c := ite_eq_right_iff.mpr (fun h => absurd h hc)
    rw [e]
    exact hc

theorem lowerText_not_upper (x : List Nat) : ∀ c ∈ lowerText x, ¬ (65 ≤ c ∧ c ≤ 90) := by
  induction x with
  | nil => intro c hc; cases hc
  | cons d r ih =>
    intro c hc
    unfold lowerText at hc
    cases hc with
    | head => exact lowerChar_not_upper d
    | tail _ hm => exact ih c hm

theorem scheme_lower (s : List Nat) (a h : Option (List Nat)) (p : Option Nat)
    (hr : parseUrl P url = Outcome.returned (some s) a h p) : ∀ c ∈ s, ¬ (65 ≤ c ∧ c ≤ 90) := by
  cases url with
  | nil => cases hr
  | cons c r =>
    have h1 := (returned_facts P c r _ _ _ _ hr).1
    revert h1
    cases (splitScheme (prefixed (c :: r))).1 with
    | none => intro h1; cases h1
    | some x =>
      intro h1
      simp only [lowerScheme, Option.some.injEq] at h1
      rw [h1]
      exact lowerText_not_upper x

/-! ## The first invalid code point -/

theorem firstInvalid_some (t : List Nat) (c : Nat) (h : firstInvalid t = some c) :
    ∃ pre post, t = pre ++ c :: post ∧ (c ≤ 32 ∨ c = 127) ∧ ∀ d ∈ pre, ¬ (d ≤ 32 ∨ d = 127) := by
  induction t with
  | nil => cases h
  | cons d r ih =>
    unfold firstInvalid at h
    by_cases hd : d ≤ 32 ∨ d = 127
    · simp only [hd, ite_true, Option.some.injEq] at h
      subst h
      exact ⟨[], r, rfl, hd, fun e he => by cases he⟩
    · simp only [hd, ite_false] at h
      obtain ⟨pre, post, h1, h2, h3⟩ := ih h
      refine ⟨d :: pre, post, by rw [h1]; rfl, h2, ?_⟩
      intro e he
      cases he with
      | head => exact hd
      | tail _ hm => exact h3 e hm

theorem firstInvalid_none (t : List Nat) (h : firstInvalid t = none) : ∀ d ∈ t, ¬ (d ≤ 32 ∨ d = 127) := by
  induction t with
  | nil => intro d hd; cases hd
  | cons d r ih =>
    unfold firstInvalid at h
    by_cases hd : d ≤ 32 ∨ d = 127
    · simp only [hd, ite_true] at h
      cases h
    · simp only [hd, ite_false] at h
      intro e he
      cases he with
      | head => exact hd
      | tail _ hm => exact ih h e hm

theorem matchStep_invalidChar (u : List Nat) (s : Option (List Nat)) (cnt : Bool) (a : List Nat) (t : List Nat)
    (c : Nat) (hr : matchStep P u s cnt a = Outcome.invalidChar t c) :
    t = hostPortText a ∧ P.hostPort t = HostPort.noMatch ∧ firstInvalid t = some c := by
  unfold matchStep at hr
  split at hr
  · rename_i hm
    split at hr
    · rename_i c' hc
      cases hr
      exact ⟨rfl, hm, hc⟩
    · cases hr
  · rename_i h0 p0 hm
    unfold portStep at hr
    split at hr
    · unfold normalizeStep at hr
      split at hr <;> cases hr
    · split at hr
      · unfold normalizeStep at hr
        split at hr <;> cases hr
      · cases hr

theorem invalidChar_first (t : List Nat) (c : Nat) (hr : parseUrl P url = Outcome.invalidChar t c) :
    P.hostPort t = HostPort.noMatch ∧ c ∈ t ∧ (c ≤ 32 ∨ c = 127) ∧
    ∃ pre post, t = pre ++ c :: post ∧ ∀ d ∈ pre, ¬ (d ≤ 32 ∨ d = 127) := by
  have key : P.hostPort t = HostPort.noMatch ∧ firstInvalid t = some c := by
    cases url with
    | nil => cases hr
    | cons c0 r =>
      unfold parseUrl afterPrefix at hr
      simp only at hr
      split at hr
      · unfold normalizeStep at hr
        split at hr <;> cases hr
      · unfold normalizeStep at hr
        split at hr <;> cases hr
      · exact (matchStep_invalidChar P _ _ _ _ _ _ hr).2
  obtain ⟨pre, post, h1, h2, h3⟩ := firstInvalid_some t c key.2
  refine ⟨key.1, ?_, h2, pre, post, h1, h3⟩
  rw [h1]
  exact List.mem_append_right _ List.mem_cons_self

/-! ## The join: each step of the Prop holds exactly where the program's helper gives it -/

theorem runToColon_some (f : Nat → Bool) (hf : f 58 = false) (l p q : List Nat) :
    runToColon f l = some (p, q) ↔ l = p ++ 58 :: q ∧ ∀ d ∈ p, f d = true := by
  induction l generalizing p q with
  | nil =>
    simp only [runToColon, reduceCtorEq, false_iff]
    intro ⟨h, _⟩
    cases p <;> cases h
  | cons c r ih =>
    simp only [runToColon]
    by_cases hc : c = 58
    · subst hc
      simp only [ite_true, Option.some.injEq, Prod.mk.injEq]
      constructor
      · intro ⟨h1, h2⟩
        subst h1
        subst h2
        exact ⟨rfl, fun d hd => by cases hd⟩
      · intro ⟨h1, h2⟩
        cases p with
        | nil =>
          simp only [List.nil_append, List.cons.injEq, true_and] at h1
          exact ⟨rfl, h1⟩
        | cons d p' =>
          simp only [List.cons_append, List.cons.injEq] at h1
          have h3 := h2 d List.mem_cons_self
          rw [← h1.1, hf] at h3
          cases h3
    · simp only [hc, ite_false]
      by_cases hfc : f c = true
      · simp only [hfc, ite_true]
        cases hr : runToColon f r with
        | none =>
          simp only [consFst, reduceCtorEq, false_iff]
          intro ⟨h1, h2⟩
          cases p with
          | nil =>
            simp only [List.nil_append, List.cons.injEq] at h1
            exact hc h1.1
          | cons d p' =>
            simp only [List.cons_append, List.cons.injEq] at h1
            have h3 := (ih p' q).mpr ⟨h1.2, fun e he => h2 e (List.mem_cons_of_mem _ he)⟩
            rw [hr] at h3
            cases h3
        | some pq =>
          obtain ⟨p0, q0⟩ := pq
          have h0 := (ih p0 q0).mp hr
          simp only [consFst, Option.some.injEq, Prod.mk.injEq]
          constructor
          · intro ⟨h1, h2⟩
            subst h1
            subst h2
            refine ⟨by rw [h0.1]; rfl, ?_⟩
            intro d hd
            cases hd with
            | head => exact hfc
            | tail _ hm => exact h0.2 d hm
          · intro ⟨h1, h2⟩
            cases p with
            | nil =>
              simp only [List.nil_append, List.cons.injEq] at h1
              exact absurd h1.1 hc
            | cons d p' =>
              simp only [List.cons_append, List.cons.injEq] at h1
              obtain ⟨e1, e2⟩ := h1
              have h3 := (ih p' q).mpr ⟨e2, fun e he => h2 e (List.mem_cons_of_mem _ he)⟩
              rw [hr, Option.some.injEq, Prod.mk.injEq] at h3
              exact ⟨by rw [e1, h3.1], h3.2⟩
      · have hfc' : f c = false := by
          cases h : f c
          · rfl
          · exact absurd h hfc
        simp only [hfc', Bool.false_eq_true, ite_false, reduceCtorEq, false_iff]
        intro ⟨h1, h2⟩
        cases p with
        | nil =>
          simp only [List.nil_append, List.cons.injEq] at h1
          exact hc h1.1
        | cons d p' =>
          simp only [List.cons_append, List.cons.injEq] at h1
          have h3 := h2 d List.mem_cons_self
          rw [← h1.1] at h3
          exact hfc h3

theorem colon_iff (f : Nat → Bool) (C : Nat → Prop) (hf : f 58 = false) (hC : ∀ d, f d = true ↔ C d)
    (l p q : List Nat) : runToColon f l = some (p, q) ↔ l = p ++ 58 :: q ∧ ∀ d ∈ p, C d := by
  rw [runToColon_some f hf]
  constructor
  · intro ⟨h1, h2⟩
    exact ⟨h1, fun d hd => (hC d).mp (h2 d hd)⟩
  · intro ⟨h1, h2⟩
    exact ⟨h1, fun d hd => (hC d).mpr (h2 d hd)⟩

theorem isLetter_iff (c : Nat) : isLetter c = true ↔ Letter c := by
  simp only [isLetter, Letter, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq]

theorem schemeTestChar_iff (c : Nat) : schemeTestChar c = true ↔ TestClass c := by
  simp only [schemeTestChar, TestClass, Bool.or_eq_true, Bool.and_eq_true, decide_eq_true_eq, beq_iff_eq,
    isLetter_iff, or_assoc]

theorem schemeChar_iff (c : Nat) : schemeChar c = true ↔ SchemeClass c := by
  simp only [schemeChar, SchemeClass, Bool.or_eq_true, beq_iff_eq, schemeTestChar_iff]

theorem schemeTestChar_colon : schemeTestChar 58 = false := by
  simp only [schemeTestChar, isLetter]
  decide

theorem schemeChar_colon : schemeChar 58 = false := by
  simp only [schemeChar, schemeTestChar_colon]
  decide

theorem schemeTest_iff (url : List Nat) : schemeTest url = true ↔ PassesPrefixTest url := by
  cases url with
  | nil =>
    simp only [schemeTest, Bool.false_eq_true, false_iff, PassesPrefixTest]
    intro h
    rcases h with ⟨t, ht⟩ | ⟨c, run, t, ht, _, _⟩
    · cases ht
    · cases run <;> cases ht
  | cons c r =>
    simp only [schemeTest, Bool.or_eq_true, beq_iff_eq, Bool.and_eq_true, PassesPrefixTest, isLetter_iff]
    constructor
    · rintro (h | ⟨hl, hs⟩)
      · exact Or.inl ⟨r, by rw [h]⟩
      · cases hr : runToColon schemeTestChar r with
        | none =>
          rw [hr] at hs
          cases hs
        | some pq =>
          obtain ⟨p, q⟩ := pq
          have h0 := (colon_iff _ _ schemeTestChar_colon schemeTestChar_iff r p q).mp hr
          exact Or.inr ⟨c, p, q, by rw [h0.1]; rfl, hl, h0.2⟩
    · rintro (⟨t, ht⟩ | ⟨c', run, t, ht, hl, hrun⟩)
      · simp only [List.cons.injEq] at ht
        exact Or.inl ht.1
      · simp only [List.cons_append, List.cons.injEq] at ht
        obtain ⟨h1, h2⟩ := ht
        subst h1
        refine Or.inr ⟨hl, ?_⟩
        rw [(colon_iff _ _ schemeTestChar_colon schemeTestChar_iff r run t).mpr ⟨h2, hrun⟩]
        rfl

theorem prefixed_iff (url u : List Nat) : Prefixed url u ↔ u = prefixed url := by
  unfold Prefixed prefixed
  rw [← schemeTest_iff]
  cases schemeTest url <;> simp

theorem splitScheme_iff (u : List Nat) (s : Option (List Nat)) (rest : List Nat) :
    SchemeAndRest u s rest ↔ splitScheme u = (s, rest) := by
  have hC := colon_iff schemeChar SchemeClass schemeChar_colon schemeChar_iff
  cases u with
  | nil =>
    simp only [splitScheme, SchemeAndRest, Prod.mk.injEq]
    constructor
    · rintro (⟨c, run, h, _⟩ | ⟨_, h1, h2⟩)
      · cases h
      · exact ⟨h1.symm, h2.symm⟩
    · rintro ⟨h1, h2⟩
      refine Or.inr ⟨?_, h1.symm, h2.symm⟩
      rintro ⟨c, run, t, h, _⟩
      cases h
  | cons c r =>
    unfold SchemeAndRest splitScheme
    by_cases hl : Letter c
    · simp only [(isLetter_iff c).mpr hl, ite_true]
      cases hr : runToColon schemeChar r with
      | none =>
        have hno : ∀ run t, ¬ (r = run ++ 58 :: t ∧ ∀ d ∈ run, SchemeClass d) := fun run t h => by
          rw [(hC r run t).mpr h] at hr
          cases hr
        simp only [Prod.mk.injEq]
        constructor
        · rintro (⟨c', run, h, _, hrun, _⟩ | ⟨_, h1, h2⟩)
          · simp only [List.cons_append, List.cons.injEq] at h
            exact absurd ⟨h.2, hrun⟩ (hno run rest)
          · exact ⟨h1.symm, h2.symm⟩
        · rintro ⟨h1, h2⟩
          refine Or.inr ⟨?_, h1.symm, h2.symm⟩
          rintro ⟨c', run, t, h, _, hrun⟩
          simp only [List.cons_append, List.cons.injEq] at h
          exact hno run t ⟨h.2, hrun⟩
      | some pq =>
        obtain ⟨p, q⟩ := pq
        have hd := (hC r p q).mp hr
        simp only [Prod.mk.injEq]
        constructor
        · rintro (⟨c', run, h, _, hrun, hs⟩ | ⟨hn, _, _⟩)
          · simp only [List.cons_append, List.cons.injEq] at h
            obtain ⟨h1, h2⟩ := h
            subst h1
            have h3 := (hC r run rest).mpr ⟨h2, hrun⟩
            rw [hr, Option.some.injEq, Prod.mk.injEq] at h3
            obtain ⟨e1, e2⟩ := h3
            subst e1
            subst e2
            exact ⟨hs.symm, rfl⟩
          · exact absurd ⟨c, p, q, by rw [hd.1]; rfl, hl, hd.2⟩ hn
        · rintro ⟨h1, h2⟩
          subst h1
          subst h2
          exact Or.inl ⟨c, p, by rw [hd.1]; rfl, hl, hd.2, rfl⟩
    · have hl' : isLetter c = false := by
        cases h : isLetter c
        · rfl
        · exact absurd ((isLetter_iff c).mp h) hl
      simp only [hl', Bool.false_eq_true, ite_false, Prod.mk.injEq]
      constructor
      · rintro (⟨c', run, h, hl2, _⟩ | ⟨_, h1, h2⟩)
        · simp only [List.cons_append, List.cons.injEq] at h
          exact absurd (by rw [h.1]; exact hl2) hl
        · exact ⟨h1.symm, h2.symm⟩
      · rintro ⟨h1, h2⟩
        refine Or.inr ⟨?_, h1.symm, h2.symm⟩
        rintro ⟨c', run, t, h, hl2, _⟩
        simp only [List.cons_append, List.cons.injEq] at h
        exact hl (by rw [h.1]; exact hl2)

theorem authorityRun_spec (l : List Nat) : ∃ post, l = authorityRun l ++ post ∧
    (∀ d ∈ authorityRun l, ¬ AuthorityStop d) ∧ (post = [] ∨ ∃ e post', post = e :: post' ∧ AuthorityStop e) := by
  induction l with
  | nil => exact ⟨[], rfl, (fun d hd => by cases hd), Or.inl rfl⟩
  | cons c r ih =>
    by_cases hc : AuthorityStop c
    · have e : authorityRun (c :: r) = [] := by
        unfold AuthorityStop at hc
        simp [authorityRun, hc]
      refine ⟨c :: r, (by rw [e]; rfl), (by rw [e]; intro d hd; cases hd), Or.inr ⟨c, r, rfl, hc⟩⟩
    · obtain ⟨post, h1, h2, h3⟩ := ih
      have e : authorityRun (c :: r) = c :: authorityRun r := by
        unfold AuthorityStop at hc
        simp [authorityRun, hc]
      refine ⟨post, ?_, ?_, h3⟩
      · rw [e, List.cons_append, ← h1]
      · rw [e]
        intro d hd
        cases hd with
        | head => exact hc
        | tail _ hm => exact h2 d hm

theorem authorityRun_unique (t post : List Nat) (ht : ∀ d ∈ t, ¬ AuthorityStop d)
    (hp : post = [] ∨ ∃ e post', post = e :: post' ∧ AuthorityStop e) : authorityRun (t ++ post) = t := by
  induction t with
  | nil =>
    rcases hp with h | ⟨e, post', h, he⟩
    · subst h
      rfl
    · subst h
      unfold AuthorityStop at he
      simp [authorityRun, he]
  | cons d t ih =>
    have hd := ht d List.mem_cons_self
    unfold AuthorityStop at hd
    have e : authorityRun (d :: (t ++ post)) = d :: authorityRun (t ++ post) := by
      simp [authorityRun, hd]
    rw [List.cons_append, e, ih (fun x hx => ht x (List.mem_cons_of_mem _ hx))]

theorem authority_iff (rest : List Nat) (a : Option (List Nat)) : AuthorityOf rest a ↔ a = authorityGroup rest := by
  unfold AuthorityOf authorityGroup
  split
  · rename_i r
    constructor
    · rintro (⟨t, post, h, ht, hp, ha⟩ | ⟨hn, _⟩)
      · simp only [List.cons.injEq, true_and] at h
        rw [ha, h, authorityRun_unique t post ht hp]
      · exact absurd ⟨r, rfl⟩ hn
    · intro ha
      obtain ⟨post, h1, h2, h3⟩ := authorityRun_spec r
      exact Or.inl ⟨authorityRun r, post, by rw [← h1], h2, h3, ha⟩
  · rename_i hne
    constructor
    · rintro (⟨t, post, h, _⟩ | ⟨_, ha⟩)
      · exact absurd h (hne _)
      · exact ha
    · intro ha
      exact Or.inr ⟨fun ⟨t, h⟩ => hne t h, ha⟩

theorem lowerText_eq (x : List Nat) : lowerText x = lowering x := by
  induction x with
  | nil => rfl
  | cons c r ih =>
    unfold lowering at ih ⊢
    rw [lowerText, ih, List.map_cons]
    rfl

theorem lowerScheme_eq (s0 : Option (List Nat)) : lowerScheme s0 = s0.map lowering := by
  cases s0 with
  | none => rfl
  | some x => simp only [lowerScheme, lowerText_eq, Option.map_some]

theorem normalizable_iff (s0 : Option (List Nat)) : normalizable s0 = true ↔ Counts s0 := by
  cases s0 with
  | none => simp [normalizable, Counts]
  | some x => simp [normalizable, Counts, lowerText_eq]

theorem front_iff (u : List Nat) (s : Option (List Nat)) (cnt : Prop) (a : Option (List Nat)) :
    Front url u s cnt a ↔ url ≠ [] ∧ u = prefixed url ∧ s = lowerScheme (splitScheme u).1 ∧
      a = authorityGroup (splitScheme u).2 ∧ (cnt ↔ normalizable (splitScheme u).1 = true) := by
  unfold Front
  constructor
  · rintro ⟨hne, s0, rest, hp, hs, ha, hs', hc⟩
    rw [prefixed_iff] at hp
    rw [splitScheme_iff] at hs
    rw [authority_iff] at ha
    rw [hs]
    exact ⟨hne, hp, by rw [hs', lowerScheme_eq], ha, by rw [hc, normalizable_iff]⟩
  · rintro ⟨hne, hp, hs, ha, hc⟩
    exact ⟨hne, (splitScheme u).1, (splitScheme u).2, (prefixed_iff _ _).mpr hp, (splitScheme_iff _ _ _).mpr rfl,
      (authority_iff _ _).mpr ha, by rw [hs, lowerScheme_eq], by rw [hc, normalizable_iff]⟩

theorem splitLastAt_none (a : List Nat) : splitLastAt a = none ↔ 64 ∉ a := by
  induction a with
  | nil => simp [splitLastAt]
  | cons c r ih =>
    unfold splitLastAt
    cases hr : splitLastAt r with
    | some pq =>
      obtain ⟨p, q⟩ := pq
      simp only [reduceCtorEq, false_iff, Decidable.not_not]
      exact List.mem_cons_of_mem _ (Decidable.byContradiction fun h => by rw [ih.mpr h] at hr; cases hr)
    | none =>
      have h0 := ih.mp hr
      by_cases hc : c = 64
      · subst hc
        simp
      · simp only [hc, ite_false, List.mem_cons, not_or, true_iff]
        exact ⟨fun h => hc h.symm, h0⟩

theorem splitLastAt_some (a u t : List Nat) (h : splitLastAt a = some (u, t)) : a = u ++ 64 :: t ∧ 64 ∉ t := by
  induction a generalizing u with
  | nil => cases h
  | cons c r ih =>
    unfold splitLastAt at h
    cases hr : splitLastAt r with
    | some pq =>
      obtain ⟨p, q⟩ := pq
      rw [hr] at h
      simp only [Option.some.injEq, Prod.mk.injEq] at h
      obtain ⟨h1, h2⟩ := h
      subst h1
      subst h2
      obtain ⟨e1, e2⟩ := ih p hr
      exact ⟨by rw [e1]; rfl, e2⟩
    | none =>
      rw [hr] at h
      by_cases hc : c = 64
      · simp only [hc, ite_true, Option.some.injEq, Prod.mk.injEq] at h
        obtain ⟨h1, h2⟩ := h
        subst h1
        subst h2
        exact ⟨by rw [hc]; rfl, (splitLastAt_none _).mp hr⟩
      · simp only [hc, ite_false, reduceCtorEq] at h

theorem splitLastAt_of (u t : List Nat) (ht : 64 ∉ t) : splitLastAt (u ++ 64 :: t) = some (u, t) := by
  induction u with
  | nil =>
    simp only [List.nil_append]
    unfold splitLastAt
    rw [(splitLastAt_none t).mpr ht]
    simp
  | cons d u ih =>
    rw [List.cons_append]
    unfold splitLastAt
    rw [ih]

theorem split_facts (x ui t : List Nat) (h : SplitAt x ui t) : hostPortText x = t ∧ userinfo x = nonEmpty ui := by
  unfold SplitAt at h
  rcases h with ⟨h1, h2⟩ | ⟨h1, h2, h3⟩
  · have e := splitLastAt_of ui t h2
    rw [← h1] at e
    unfold hostPortText userinfo
    rw [e]
    exact ⟨rfl, rfl⟩
  · have e := (splitLastAt_none x).mpr h1
    unfold hostPortText userinfo
    rw [e, h2, h3]
    exact ⟨rfl, rfl⟩

theorem split_exists (x : List Nat) : ∃ ui, SplitAt x ui (hostPortText x) ∧ userinfo x = nonEmpty ui := by
  unfold hostPortText userinfo
  cases hs : splitLastAt x with
  | none => exact ⟨[], Or.inr ⟨(splitLastAt_none x).mp hs, rfl, rfl⟩, rfl⟩
  | some pq =>
    obtain ⟨p, q⟩ := pq
    exact ⟨p, Or.inl (splitLastAt_some x p q hs), rfl⟩

theorem userinfo_iff (ui : List Nat) (uo : Option (List Nat)) : UserinfoOf ui uo ↔ uo = nonEmpty ui := by
  cases ui <;> simp [UserinfoOf, nonEmpty]

theorem encoded_iff (cnt : Prop) (b : Bool) (hb : cnt ↔ b = true) (uo ao : Option (List Nat)) :
    Encoded P cnt uo ao ↔ ao = encodeUserinfo P b uo := by
  cases uo with
  | none => simp [Encoded, encodeUserinfo]
  | some x => cases b <;> simp [Encoded, encodeUserinfo, hb]

theorem decimal_eq (acc : Nat) (ds : List Nat) :
    decimal acc ds = ds.foldl (fun a d => a * 10 + (d - 48)) acc := by
  induction ds generalizing acc with
  | nil => rfl
  | cons d r ih =>
    rw [List.foldl_cons, ← ih]
    rfl

theorem portValue_iff (p : Option (List Nat)) (v : Option Nat) :
    PortValue p v ↔ v = (dropEmptyPort p).map (decimal 0) := by
  unfold PortValue
  cases p with
  | none => simp [dropEmptyPort]
  | some ds =>
    cases ds with
    | nil => simp [dropEmptyPort]
    | cons d r =>
      have e : dropEmptyPort (some (d :: r)) = some (d :: r) := rfl
      rw [e]
      simp [decimal_eq]

theorem firstInvalid_of (pre post : List Nat) (c : Nat) (hc : Invalid c) (hpre : ∀ d ∈ pre, ¬ Invalid d) :
    firstInvalid (pre ++ c :: post) = some c := by
  induction pre with
  | nil =>
    unfold Invalid at hc
    simp [firstInvalid, hc]
  | cons d pre ih =>
    have hd := hpre d List.mem_cons_self
    unfold Invalid at hd
    rw [List.cons_append]
    unfold firstInvalid
    simp only [hd, ite_false]
    exact ih (fun e he => hpre e (List.mem_cons_of_mem _ he))

theorem firstInvalid_of_none (t : List Nat) (h : ∀ d ∈ t, ¬ Invalid d) : firstInvalid t = none := by
  induction t with
  | nil => rfl
  | cons d t ih =>
    have hd := h d List.mem_cons_self
    unfold Invalid at hd
    unfold firstInvalid
    simp only [hd, ite_false]
    exact ih (fun e he => h e (List.mem_cons_of_mem _ he))

/-! ## The join: the two directions -/

theorem reaches_norm (s auth host : Option (List Nat)) (port : Option Nat) (hr : Reaches P url s auth host port) :
    parseUrl P url = normalizeStep P s auth host port := by
  obtain ⟨u, cnt, a, hf, hcase⟩ := hr
  obtain ⟨hne, hu, hs, ha, hcnt⟩ := (front_iff url u s cnt a).mp hf
  cases url with
  | nil => exact absurd rfl hne
  | cons c0 r =>
    show afterPrefix P (prefixed (c0 :: r)) = _
    rw [← hu]
    unfold afterPrefix
    rw [← ha, ← hs]
    rcases hcase with ⟨ha0 | ha0, h1, h2, h3⟩ | ⟨ui, t, h, p, uo, ⟨x, hx, hxne, hsp⟩, hm, hui, he, hh, hp, hle⟩
    · rw [ha0, h1, h2, h3]
    · rw [ha0, h1, h2, h3]
    · rw [hx]
      cases x with
      | nil => exact absurd rfl hxne
      | cons x0 xs =>
        simp only
        obtain ⟨e1, e2⟩ := split_facts _ _ _ hsp
        unfold matchStep
        rw [e1, hm]
        simp only
        rw [(userinfo_iff ui uo).mp hui] at he
        rw [e2, ← (encoded_iff P cnt _ hcnt _ _).mp he, ← hh]
        rw [portValue_iff] at hp
        cases hd : dropEmptyPort p with
        | none =>
          rw [hd] at hp
          rw [hp]
          rfl
        | some ds =>
          rw [hd] at hp
          rw [hp] at hle ⊢
          have hle' := hle (decimal 0 ds) rfl
          simp only [portStep, hle', ite_true]
          rfl

theorem parsesUrl_det (o : Outcome) (h : ParsesUrl P url o) : parseUrl P url = o := by
  cases h with
  | empty h =>
    subst h
    rfl
  | invalidChar u s cnt a ui t c pre post hf hs hm ht hc hpre =>
    obtain ⟨hne, hu, hs', ha, _⟩ := (front_iff url u s cnt a).mp hf
    obtain ⟨x, hx, hxne, hsp⟩ := hs
    obtain ⟨e1, _⟩ := split_facts x ui t hsp
    have hfi : firstInvalid t = some c := by
      rw [ht]
      exact firstInvalid_of pre post c hc hpre
    cases url with
    | nil => exact absurd rfl hne
    | cons c0 r =>
      show afterPrefix P (prefixed (c0 :: r)) = _
      rw [← hu]
      unfold afterPrefix
      rw [← ha, hx]
      cases x with
      | nil => exact absurd rfl hxne
      | cons x0 xs =>
        simp only
        unfold matchStep
        rw [e1, hm]
        simp only
        rw [hfi]
  | invalidHostOrPort u s cnt a ui t hf hs hm hn =>
    obtain ⟨hne, hu, hs', ha, _⟩ := (front_iff url u s cnt a).mp hf
    obtain ⟨x, hx, hxne, hsp⟩ := hs
    obtain ⟨e1, _⟩ := split_facts x ui t hsp
    have hfi : firstInvalid t = none := firstInvalid_of_none t hn
    cases url with
    | nil => exact absurd rfl hne
    | cons c0 r =>
      show afterPrefix P (prefixed (c0 :: r)) = _
      rw [← hu]
      unfold afterPrefix
      rw [← ha, hx]
      cases x with
      | nil => exact absurd rfl hxne
      | cons x0 xs =>
        simp only
        unfold matchStep
        rw [e1, hm]
        simp only
        rw [hfi]
  | portOutOfRange u s cnt a ui t h p uo auth v hf hs hm hui he hp hv =>
    obtain ⟨hne, hu, hs', ha, hcnt⟩ := (front_iff url u s cnt a).mp hf
    obtain ⟨x, hx, hxne, hsp⟩ := hs
    obtain ⟨e1, e2⟩ := split_facts x ui t hsp
    cases url with
    | nil => exact absurd rfl hne
    | cons c0 r =>
      show afterPrefix P (prefixed (c0 :: r)) = _
      rw [← hu]
      unfold afterPrefix
      rw [← ha, hx]
      cases x with
      | nil => exact absurd rfl hxne
      | cons x0 xs =>
        simp only
        unfold matchStep
        rw [e1, hm]
        simp only
        rw [portValue_iff] at hp
        cases hd : dropEmptyPort p with
        | none =>
          rw [hd] at hp
          cases hp
        | some ds =>
          rw [hd] at hp
          simp only [Option.map_some, Option.some.injEq] at hp
          have hgt : ¬ decimal 0 ds ≤ 65535 := by omega
          simp only [portStep, hgt, ite_false]
  | hostRaised s auth host port hr hn =>
    rw [reaches_norm P url s auth host port hr]
    unfold normalizeStep
    rw [hn]
  | returned s auth host port h hr hn =>
    rw [reaches_norm P url s auth host port hr]
    unfold normalizeStep
    rw [hn]

theorem norm_complete (s auth host : Option (List Nat)) (port : Option Nat) (hr : Reaches P url s auth host port) :
    ParsesUrl P url (normalizeStep P s auth host port) := by
  unfold normalizeStep
  cases hn : P.norm host s with
  | ok h => exact ParsesUrl.returned s auth host port h hr hn
  | raised => exact ParsesUrl.hostRaised s auth host port hr hn

theorem afterPrefix_complete (u : List Nat)
    (hf : Front url u (lowerScheme (splitScheme u).1) (normalizable (splitScheme u).1 = true)
      (authorityGroup (splitScheme u).2)) :
    ParsesUrl P url (afterPrefix P u) := by
  unfold afterPrefix
  generalize hA : authorityGroup (splitScheme u).2 = A at hf ⊢
  generalize hS : lowerScheme (splitScheme u).1 = S at hf ⊢
  generalize hB : normalizable (splitScheme u).1 = B at hf ⊢
  cases A with
  | none => exact norm_complete P url _ _ _ _ ⟨u, _, none, hf, Or.inl ⟨Or.inl rfl, rfl, rfl, rfl⟩⟩
  | some x =>
    cases x with
    | nil => exact norm_complete P url _ _ _ _ ⟨u, _, some [], hf, Or.inl ⟨Or.inr rfl, rfl, rfl, rfl⟩⟩
    | cons x0 xs =>
      simp only
      obtain ⟨ui, hsp, hui⟩ := split_exists (x0 :: xs)
      have hSplit : Split (some (x0 :: xs)) ui (hostPortText (x0 :: xs)) :=
        ⟨x0 :: xs, rfl, (fun h => by cases h), hsp⟩
      unfold matchStep
      cases hm : P.hostPort (hostPortText (x0 :: xs)) with
      | noMatch =>
        simp only
        cases hfi : firstInvalid (hostPortText (x0 :: xs)) with
        | some c =>
          obtain ⟨pre, post, h1, h2, h3⟩ := firstInvalid_some _ c hfi
          exact ParsesUrl.invalidChar u S (B = true) _ ui _ c pre post hf hSplit hm h1 h2 h3
        | none =>
          exact ParsesUrl.invalidHostOrPort u S (B = true) _ ui _ hf hSplit hm (firstInvalid_none _ hfi)
      | matched h p =>
        simp only
        have hU : UserinfoOf ui (nonEmpty ui) := (userinfo_iff ui _).mpr rfl
        have hE : Encoded P (B = true) (nonEmpty ui) (encodeUserinfo P B (userinfo (x0 :: xs))) :=
          (encoded_iff P (B = true) B Iff.rfl _ _).mpr (by rw [hui])
        cases hd : dropEmptyPort p with
        | none =>
          have hP : PortValue p none := (portValue_iff p none).mpr (by rw [hd]; rfl)
          exact norm_complete P url _ _ _ _
            ⟨u, _, _, hf, Or.inr ⟨ui, _, h, p, _, hSplit, hm, hU, hE, rfl, hP, fun v hv => by cases hv⟩⟩
        | some ds =>
          have hP : PortValue p (some (decimal 0 ds)) := (portValue_iff p _).mpr (by rw [hd]; rfl)
          by_cases hle : decimal 0 ds ≤ 65535
          · simp only [portStep, hle, ite_true]
            exact norm_complete P url _ _ _ _
              ⟨u, _, _, hf, Or.inr ⟨ui, _, h, p, _, hSplit, hm, hU, hE, rfl, hP,
                fun v hv => by
                  simp only [Option.some.injEq] at hv
                  rw [← hv]
                  exact hle⟩⟩
          · simp only [portStep, hle, ite_false]
            exact ParsesUrl.portOutOfRange u S (B = true) _ ui _ h p _ _ (decimal 0 ds) hf hSplit hm hU hE hP
              (by omega)

theorem parsesUrl_complete : ParsesUrl P url (parseUrl P url) := by
  cases url with
  | nil => exact ParsesUrl.empty rfl
  | cons c0 r =>
    exact afterPrefix_complete P (c0 :: r) (prefixed (c0 :: r))
      ((front_iff (c0 :: r) _ _ _ _).mpr ⟨(fun h => by cases h), rfl, rfl, rfl, Iff.rfl⟩)

/-- The join: the program computes the Prop, for every url and every value of the parameters. -/
theorem parseUrl_iff (o : Outcome) : parseUrl P url = o ↔ ParsesUrl P url o := by
  constructor
  · intro h
    rw [← h]
    exact parsesUrl_complete P url
  · exact parsesUrl_det P url o

/-! ## A port refusal stands whatever the normalisation would do -/

theorem normalizeStep_ne (P : Params) (s auth host : Option (List Nat)) (port : Option Nat) (t : List Nat) :
    normalizeStep P s auth host port ≠ Outcome.portOutOfRange t := by
  unfold normalizeStep
  split <;> exact fun h => by cases h

theorem portStep_norm (n : Option (List Nat) → Option (List Nat) → Norm) (u : List Nat)
    (s auth host p : Option (List Nat)) (t : List Nat)
    (hr : portStep P u s auth host p = Outcome.portOutOfRange t) :
    portStep { P with norm := n } u s auth host p = Outcome.portOutOfRange t := by
  cases p with
  | none => exact absurd hr (normalizeStep_ne P _ _ _ _ t)
  | some ds =>
    simp only [portStep] at hr ⊢
    by_cases hle : decimal 0 ds ≤ 65535
    · simp only [hle, ite_true] at hr
      exact absurd hr (normalizeStep_ne P _ _ _ _ t)
    · simp only [hle, ite_false] at hr ⊢
      exact hr

theorem matchStep_norm (n : Option (List Nat) → Option (List Nat) → Norm) (u : List Nat)
    (s : Option (List Nat)) (cnt : Bool) (a t : List Nat)
    (hr : matchStep P u s cnt a = Outcome.portOutOfRange t) :
    matchStep { P with norm := n } u s cnt a = Outcome.portOutOfRange t := by
  unfold matchStep at hr ⊢
  simp only
  split at hr
  · split at hr <;> cases hr
  · have e : encodeUserinfo { P with norm := n } cnt (userinfo a) = encodeUserinfo P cnt (userinfo a) := by
      cases userinfo a <;> rfl
    rw [e]
    exact portStep_norm P n _ _ _ _ _ t hr

theorem portOutOfRange_before_host (t : List Nat) (n : Option (List Nat) → Option (List Nat) → Norm)
    (hr : parseUrl P url = Outcome.portOutOfRange t) :
    parseUrl { P with norm := n } url = Outcome.portOutOfRange t := by
  cases url with
  | nil => cases hr
  | cons c r =>
    unfold parseUrl afterPrefix at hr ⊢
    simp only at hr ⊢
    split at hr
    · exact absurd hr (normalizeStep_ne P _ _ _ _ t)
    · exact absurd hr (normalizeStep_ne P _ _ _ _ t)
    · exact matchStep_norm P n _ _ _ _ t hr

/-! ## A returned scheme holds no `.` -/

theorem splitScheme_slash (r : List Nat) : (splitScheme (47 :: r)).1 = none := by
  have e : isLetter 47 = false := by decide
  simp only [splitScheme, e, Bool.false_eq_true, ite_false]

theorem testClass_ne (d : Nat) (h : TestClass d) : d ≠ 46 := by
  unfold TestClass Letter at h
  omega

theorem splitScheme_prefixed_dot (x : List Nat) (h : (splitScheme (prefixed url)).1 = some x) : 46 ∉ x := by
  unfold prefixed at h
  cases ht : schemeTest url with
  | false =>
    rw [ht] at h
    simp only [Bool.false_eq_true, ite_false, splitScheme_slash, reduceCtorEq] at h
  | true =>
    rw [ht] at h
    simp only [ite_true] at h
    rcases (schemeTest_iff url).mp ht with ⟨t, h1⟩ | ⟨c, run, t, h1, hl, hrun⟩
    · rw [h1, splitScheme_slash] at h
      cases h
    · have hs : SchemeAndRest url (some (c :: run)) t :=
        Or.inl ⟨c, run, h1, hl, fun d hd => Or.inl (hrun d hd), rfl⟩
      rw [(splitScheme_iff url _ _).mp hs] at h
      simp only [Option.some.injEq] at h
      rw [← h]
      intro hm
      cases hm with
      | head =>
        unfold Letter at hl
        omega
      | tail _ hm => exact testClass_ne 46 (hrun 46 hm) rfl

theorem lowerText_dot (x : List Nat) (h : 46 ∉ x) : 46 ∉ lowerText x := by
  induction x with
  | nil => intro hm; cases hm
  | cons c r ih =>
    intro hm
    unfold lowerText at hm
    rcases List.mem_cons.mp hm with h0 | h0
    · apply h
      have e : lowerChar c = 46 → c = 46 := by
        unfold lowerChar
        split <;> omega
      rw [← e h0.symm]
      exact List.mem_cons_self
    · exact ih (fun h' => h (List.mem_cons_of_mem _ h')) h0

theorem scheme_no_dot (s : List Nat) (a h : Option (List Nat)) (p : Option Nat)
    (hr : parseUrl P url = Outcome.returned (some s) a h p) : 46 ∉ s := by
  cases url with
  | nil => cases hr
  | cons c r =>
    have h1 := (returned_facts P c r _ _ _ _ hr).1
    revert h1
    cases hx : (splitScheme (prefixed (c :: r))).1 with
    | none => intro h1; cases h1
    | some x =>
      intro h1
      simp only [lowerScheme, Option.some.injEq] at h1
      rw [h1]
      exact lowerText_dot x (splitScheme_prefixed_dot (c :: r) x hx)

end Assure.Urllib3ParseUrl
