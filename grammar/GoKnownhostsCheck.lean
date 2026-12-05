namespace Assure.GoKnownhostsCheck

/-! M-GO-KNOWNHOSTS-CHECK: the Go module golang.org/x/crypto at v0.58.0, the host key callback that
`knownhosts.New` returns, called with a key that is no certificate: `(*ssh.CertChecker).CheckHostKey` handing
on to `(*hostKeyDB).check`. The statement's clauses are in the node's NOTES.md; each clause number below is
the statement's. Texts and wire bytes are lists of naturals, one per byte. -/

/-- The marker word a line of the file starts with, where it has one. -/
inductive Marker where
  | none            -- no marker: a host key line
  | certAuthority   -- the word @cert-authority
  | revoked         -- the word @revoked
  deriving Repr, DecidableEq

/-- One line of the known_hosts file, as the run writes it: the marker, the host pattern field and the key. -/
structure Entry where
  marker : Marker
  pattern : List Nat    -- the host pattern field, its bytes
  key : List Nat        -- the key's wire bytes, as the method Marshal gives them
  deriving Repr, DecidableEq

/-- What the callback returns, as a caller sees it. -/
inductive Outcome where
  | accepted                                                  -- clause 7: nil
  | revoked (line : Nat) (key : List Nat)                     -- clause 3: *RevokedError, its Revoked's Line and Key
  | splitError (text : List Nat)                              -- clauses 4 and 5: the error's text
  | keyError (want : List (Nat × List Nat)) (text : List Nat) -- clause 8: *KeyError, each Want's Line and Key, and its text
  deriving Repr, DecidableEq

/-! ## The standard-library definitions -/

/-- strings.Split with a one-byte separator: the parts between the separators, in order; the empty text
    gives one empty part. -/
def splitOn (sep : Nat) : List Nat → List (List Nat)
  | [] => [[]]
  | b :: r =>
    match splitOn sep r with
    | [] => [[b]]
    | w :: ws => if b = sep then [] :: w :: ws else (b :: w) :: ws

/-- net.SplitHostPort on text that holds no '[' and no ']': the host before the one ':' and the port after
    it; none, the split's error, where the text holds no ':' or more than one. -/
def splitHostPort (s : List Nat) : Option (List Nat × List Nat) :=
  match splitOn 58 s with
  | [h, p] => some (h, p)
  | _ => none

/-- The text of the error that fmt.Errorf makes at the two failed splits, for text that holds no '[' and no
    ']' and that net.SplitHostPort refuses: knownhosts: SplitHostPort(s): then the text of the
    *net.AddrError, which is address s: before its reason unless s is empty, and the reason too many colons
    in address where s holds a ':' and missing port in address where it holds none. -/
def splitErrorText (s : List Nat) : List Nat :=
  [107, 110, 111, 119, 110, 104, 111, 115, 116, 115, 58, 32, 83, 112, 108, 105, 116, 72, 111, 115, 116, 80,
   111, 114, 116, 40] ++ s ++ [41, 58, 32] ++
  (if s = [] then [] else [97, 100, 100, 114, 101, 115, 115, 32] ++ s ++ [58, 32]) ++
  (if s.contains 58 then
     [116, 111, 111, 32, 109, 97, 110, 121, 32, 99, 111, 108, 111, 110, 115, 32, 105, 110, 32, 97, 100, 100,
      114, 101, 115, 115]
   else
     [109, 105, 115, 115, 105, 110, 103, 32, 112, 111, 114, 116, 32, 105, 110, 32, 97, 100, 100, 114, 101,
      115, 115])

/-- The text of a *KeyError whose Want is empty: knownhosts: key is unknown. -/
def unknownText : List Nat :=
  [107, 110, 111, 119, 110, 104, 111, 115, 116, 115, 58, 32, 107, 101, 121, 32, 105, 115, 32, 117, 110, 107,
   110, 111, 119, 110]

/-- The text of a *KeyError whose Want is not empty: knownhosts: key mismatch. -/
def mismatchText : List Nat :=
  [107, 110, 111, 119, 110, 104, 111, 115, 116, 115, 58, 32, 107, 101, 121, 32, 109, 105, 115, 109, 97, 116,
   99, 104]

/-- The port newHostnameMatcher gives a pattern part that does not split: 22. -/
def defaultPort : List Nat := [50, 50]

/-- Whether f holds of some suffix of the text that is not empty, the longest first: the loop over j in
    range str of wildcardMatch. -/
def anySuffix (f : List Nat → Bool) : List Nat → Bool
  | [] => false
  | x :: r => f (x :: r) || anySuffix f r

/-! ## The program: the library's own logic, written from the cited lines' control flow -/

/-- Clause 11 as a function: wildcardMatch on the pattern's bytes and the host's bytes. -/
def wildcardMatch : List Nat → List Nat → Bool
  | [], str => str.isEmpty
  | c :: pat, str =>
    match str with
    | [] => false
    | x :: rest =>
      if c = 42 then
        (match pat with
         | [] => true
         | _ :: _ => anySuffix (wildcardMatch pat) (x :: rest))
      else if c = 63 ∨ c = x then wildcardMatch pat rest
      else false

/-- Clause 12 as a function: one part of a host pattern as newHostnameMatcher reads it: whether it is
    negated, its host and its port. -/
def parsePart (q : List Nat) : Bool × List Nat × List Nat :=
  let negate := q.head? == some 33
  let p := if negate then q.tail else q
  match splitHostPort p with
  | some (h, port) => (negate, h, port)
  | none => (negate, p, defaultPort)

/-- The loop over the parts strings.Split gives, the empty ones passed over. -/
def partsLoop : List (List Nat) → List (Bool × List Nat × List Nat)
  | [] => []
  | p :: ps => if p.isEmpty then partsLoop ps else parsePart p :: partsLoop ps

/-- Clause 12 as a function: the parts of a host pattern field, in order, the empty ones left out. -/
def parts (pattern : List Nat) : List (Bool × List Nat × List Nat) :=
  partsLoop (splitOn 44 pattern)

/-- Clause 10 as a function: whether one part matches a host and a port. -/
def partMatch (q : Bool × List Nat × List Nat) (host port : List Nat) : Bool :=
  wildcardMatch q.2.1 host && q.2.2 == port

/-- The loop of hostPatterns.match, with the flag matched. -/
def patternsLoop (host port : List Nat) : List (Bool × List Nat × List Nat) → Bool → Bool
  | [], matched => matched
  | p :: ps, matched =>
    if !partMatch p host port then patternsLoop host port ps matched
    else if p.1 then false
    else patternsLoop host port ps true

/-- Clause 9 as a function: whether a line's host pattern field matches a host and a port. -/
def patternsMatch (pattern host port : List Nat) : Bool :=
  patternsLoop host port (parts pattern) false

/-- The reading of the file's lines into the revoked map, keyed by the key: each @revoked line stores its
    line number, a later one replacing an earlier one. -/
def revokedLoop (key : List Nat) : Nat → List Entry → Option Nat → Option Nat
  | _, [], stored => stored
  | n, e :: es, stored =>
    revokedLoop key (n + 1) es (if e.marker = Marker.revoked ∧ e.key = key then some n else stored)

/-- Clause 2 as a function: the line of the last @revoked entry whose key is the given one, the first line
    being 1; none where there is no such entry. -/
def lastRevoked (db : List Entry) (key : List Nat) : Option Nat :=
  revokedLoop key 1 db none

/-- The loop of checkAddr over the stored lines, numbered as the file numbers them, with Want so far; the
    @revoked lines are not stored and are passed over. -/
def checkLoop (host port key : List Nat) : Nat → List Entry → List (Nat × List Nat) → Outcome
  | _, [], want => Outcome.keyError want (if want.isEmpty then unknownText else mismatchText)
  | n, e :: es, want =>
    if e.marker = Marker.revoked then checkLoop host port key (n + 1) es want
    else if !patternsMatch e.pattern host port then checkLoop host port key (n + 1) es want
    else if e.key = key then Outcome.accepted
    else checkLoop host port key (n + 1) es (want ++ [(n, e.key)])

/-- Clauses 7 and 8 as a function: checkAddr over the file's lines for a host and a port. -/
def checkAddr (db : List Entry) (host port key : List Nat) : Outcome :=
  checkLoop host port key 1 db []

/-- The program: `(*hostKeyDB).check` in the order of its lines. -/
def check (db : List Entry) (address remote key : List Nat) : Outcome :=
  match lastRevoked db key with
  | some n => Outcome.revoked n key
  | none =>
    match splitHostPort remote with
    | none => Outcome.splitError (splitErrorText remote)
    | some (h, p) =>
      if address ≠ [] then
        match splitHostPort address with
        | none => Outcome.splitError (splitErrorText address)
        | some (h', p') => checkAddr db h' p' key
      else checkAddr db h p key

/-! ## The Prop, written from the statement -/

/-- Clause 11: when a host pattern holds of a text. -/
inductive Wild : List Nat → List Nat → Prop
  /-- Clause 11: the empty pattern holds of the empty text. -/
  | empty : Wild [] []
  /-- Clause 11: the pattern of one `*` holds of a text that is not empty. -/
  | starLast (x : Nat) (s : List Nat) : Wild [42] (x :: s)
  /-- Clause 11: a `*` followed by more bytes holds of a text that is not empty when the rest holds of a
      suffix of the text that is not empty. -/
  | starMore (p s t : List Nat) : p ≠ [] → t ≠ [] → (∃ u, u ++ t = s) → Wild p t → Wild (42 :: p) s
  /-- Clause 11: a first byte that is no `*` and is `?` or the text's first byte, and the rests. -/
  | step (c x : Nat) (p s : List Nat) : c ≠ 42 → (c = 63 ∨ c = x) → Wild p s → Wild (c :: p) (x :: s)

/-- Clause 12: the first byte `!` read as negation and dropped. -/
inductive Negation : List Nat → Bool → List Nat → Prop
  /-- Clause 12: a part starting with `!`. -/
  | bang (r : List Nat) : Negation (33 :: r) true r
  /-- Clause 12: a part not starting with `!`. -/
  | plain (q : List Nat) : q.head? ≠ some 33 → Negation q false q

/-- Clause 12: one part between commas, read as a negation flag, a host and a port. -/
inductive PartIs : List Nat → Bool × List Nat × List Nat → Prop
  /-- Clause 12: what is left splits into a host and a port. -/
  | split (q r h p : List Nat) (n : Bool) : Negation q n r → splitHostPort r = some (h, p) → PartIs q (n, h, p)
  /-- Clause 12: what is left does not split, and is the host with the port 22. -/
  | whole (q r : List Nat) (n : Bool) : Negation q n r → splitHostPort r = none → PartIs q (n, r, defaultPort)

/-- Clause 12: the parts of the pieces strings.Split gives, the empty pieces left out. -/
inductive PartsAre : List (List Nat) → List (Bool × List Nat × List Nat) → Prop
  /-- Clause 12: no piece. -/
  | none : PartsAre [] []
  /-- Clause 12: an empty piece is left out. -/
  | skip (qs : List (List Nat)) (ps : List (Bool × List Nat × List Nat)) : PartsAre qs ps → PartsAre ([] :: qs) ps
  /-- Clause 12: a piece that is not empty gives a part. -/
  | part (q : List Nat) (qs : List (List Nat)) (x : Bool × List Nat × List Nat)
      (ps : List (Bool × List Nat × List Nat)) :
      q ≠ [] → PartIs q x → PartsAre qs ps → PartsAre (q :: qs) (x :: ps)

/-- Clause 9: the reading of the parts in order, with a flag for a part already matched, giving whether the
    field matches. -/
inductive Reading (host port : List Nat) : List (Bool × List Nat × List Nat) → Bool → Bool → Prop
  /-- Clause 9: at the end, the field matches when some part not negated has matched. -/
  | done (m : Bool) : Reading host port [] m m
  /-- Clauses 9 and 10: a part whose host does not hold of the host or whose port is not the port. -/
  | miss (n : Bool) (h p : List Nat) (qs : List (Bool × List Nat × List Nat)) (m r : Bool) :
      ¬ (Wild h host ∧ p = port) → Reading host port qs m r → Reading host port ((n, h, p) :: qs) m r
  /-- Clauses 9 and 10: a part not negated that matches. -/
  | hit (h p : List Nat) (qs : List (Bool × List Nat × List Nat)) (m r : Bool) :
      Wild h host → p = port → Reading host port qs true r → Reading host port ((false, h, p) :: qs) m r
  /-- Clauses 9 and 10: a negated part that matches ends the reading as no match. -/
  | blocked (h p : List Nat) (qs : List (Bool × List Nat × List Nat)) (m : Bool) :
      Wild h host → p = port → Reading host port ((true, h, p) :: qs) m false

/-- Clauses 9 and 12: a line's host pattern field matches a host and a port. -/
def FieldMatches (field host port : List Nat) : Prop :=
  ∃ ps, PartsAre (splitOn 44 field) ps ∧ Reading host port ps false true

/-- Clause 2: over the lines numbered from n, the number of the last @revoked line holding the key. -/
inductive LastRev (key : List Nat) : Nat → List Entry → Option Nat → Prop
  /-- Clause 2: no line. -/
  | none (n : Nat) : LastRev key n [] Option.none
  /-- Clause 2: a later line is the last one. -/
  | later (n m : Nat) (e : Entry) (es : List Entry) : LastRev key (n + 1) es (some m) → LastRev key n (e :: es) (some m)
  /-- Clause 2: this line holds the key and is @revoked, and no later one is. -/
  | here (n : Nat) (e : Entry) (es : List Entry) :
      e.marker = Marker.revoked → e.key = key → LastRev key (n + 1) es Option.none → LastRev key n (e :: es) (some n)
  /-- Clause 2: neither this line nor a later one. -/
  | not (n : Nat) (e : Entry) (es : List Entry) :
      ¬ (e.marker = Marker.revoked ∧ e.key = key) → LastRev key (n + 1) es Option.none →
      LastRev key n (e :: es) Option.none

/-- Clauses 7 and 8: the reading of the stored lines, numbered from n, with the matching lines so far. -/
inductive Lines (host port key : List Nat) : Nat → List Entry → List (Nat × List Nat) → Outcome → Prop
  /-- Clause 8: no line left: a *KeyError with the matching lines, its text unknown when there is none. -/
  | finish (n : Nat) (want : List (Nat × List Nat)) :
      Lines host port key n [] want (Outcome.keyError want (if want = [] then unknownText else mismatchText))
  /-- Clause 2: an @revoked line is not among the stored lines. -/
  | revokedLine (n : Nat) (e : Entry) (es : List Entry) (want : List (Nat × List Nat)) (o : Outcome) :
      e.marker = Marker.revoked → Lines host port key (n + 1) es want o → Lines host port key n (e :: es) want o
  /-- Clause 7: a stored line that does not match is passed over. -/
  | passed (n : Nat) (e : Entry) (es : List Entry) (want : List (Nat × List Nat)) (o : Outcome) :
      e.marker ≠ Marker.revoked → ¬ FieldMatches e.pattern host port →
      Lines host port key (n + 1) es want o → Lines host port key n (e :: es) want o
  /-- Clause 7: a stored line that matches and holds the key: nil. -/
  | found (n : Nat) (e : Entry) (es : List Entry) (want : List (Nat × List Nat)) :
      e.marker ≠ Marker.revoked → FieldMatches e.pattern host port → e.key = key →
      Lines host port key n (e :: es) want Outcome.accepted
  /-- Clause 8: a stored line that matches and holds another key joins the matching lines. -/
  | other (n : Nat) (e : Entry) (es : List Entry) (want : List (Nat × List Nat)) (o : Outcome) :
      e.marker ≠ Marker.revoked → FieldMatches e.pattern host port → e.key ≠ key →
      Lines host port key (n + 1) es (want ++ [(n, e.key)]) o → Lines host port key n (e :: es) want o

/-- Clause 6: the host and port checked. -/
inductive Checked (address remote : List Nat) : List Nat → List Nat → Prop
  /-- Clause 6: the hostname is not empty: its two parts. -/
  | address (h p : List Nat) : address ≠ [] → splitHostPort address = some (h, p) → Checked address remote h p
  /-- Clause 6: the hostname is empty: the two parts of the remote address's text. -/
  | remote (h p : List Nat) : address = [] → splitHostPort remote = some (h, p) → Checked address remote h p

/-- The statement as a Prop: the outcome of the callback on the file's lines, the hostname, the remote
    address's text and the key, one case per exit. Clause 1 is its scope: the call is that of the fallback. -/
inductive Checks (db : List Entry) (address remote key : List Nat) : Outcome → Prop
  /-- Clauses 2 and 3: an @revoked line holds the key; the last such line. -/
  | revoked (n : Nat) : LastRev key 1 db (some n) → Checks db address remote key (Outcome.revoked n key)
  /-- Clause 4: the remote address's text does not split. -/
  | remoteSplit : LastRev key 1 db Option.none → splitHostPort remote = Option.none →
      Checks db address remote key (Outcome.splitError (splitErrorText remote))
  /-- Clause 5: the hostname is not empty and does not split. -/
  | addressSplit : LastRev key 1 db Option.none → splitHostPort remote ≠ Option.none → address ≠ [] →
      splitHostPort address = Option.none → Checks db address remote key (Outcome.splitError (splitErrorText address))
  /-- Clauses 6 and 7: a stored line that matches the host and port checked holds the key. -/
  | accepted (h p : List Nat) : LastRev key 1 db Option.none → splitHostPort remote ≠ Option.none →
      Checked address remote h p → Lines h p key 1 db [] Outcome.accepted →
      Checks db address remote key Outcome.accepted
  /-- Clauses 6 and 8: no stored line that matches holds the key. -/
  | keyError (h p : List Nat) (want : List (Nat × List Nat)) (t : List Nat) :
      LastRev key 1 db Option.none → splitHostPort remote ≠ Option.none →
      Checked address remote h p → Lines h p key 1 db [] (Outcome.keyError want t) →
      Checks db address remote key (Outcome.keyError want t)

/-! ## The entry point -/

/-- One line of the file as the entry point takes it. -/
def toEntry (e : Marker × List Nat × List Nat) : Entry :=
  { marker := e.1, pattern := e.2.1, key := e.2.2 }

/-- The one entry point: the file's lines, the hostname argument, the remote address's text and the key's
    wire bytes as plain data, and what the callback returns, which is all a caller sees. This node has no
    parameter, so the entry point is `some` of the program. -/
def checkRun (db : List (Marker × List Nat × List Nat)) (address remote key : List Nat) : Option Outcome :=
  some (check (db.map toEntry) address remote key)

/-! ## The domain -/

/-- The 19 bytes every ssh-ed25519 key's wire form starts with: the length 11, the name ssh-ed25519, and the
    length 32. -/
def ed25519Header : List Nat :=
  [0, 0, 0, 11, 115, 115, 104, 45, 101, 100, 50, 53, 53, 49, 57, 0, 0, 0, 32]

/-- The wire form of an ssh-ed25519 key: the header, then 32 bytes. -/
def keyForm (k : List Nat) : Bool :=
  k.length == 51 && k.take 19 == ed25519Header && k.all (fun b => b < 256)

/-- A host pattern field the statement speaks of: not empty, at most 1024 bytes, each an ASCII byte from 33
    to 126 other than '[' and ']'; not starting with '@', '|' or '#'; and no part between commas that is the
    one byte '!'. -/
def patternForm (s : List Nat) : Bool :=
  !s.isEmpty && decide (s.length ≤ 1024) &&
  s.all (fun b => 33 ≤ b && b ≤ 126 && b != 91 && b != 93) &&
  s.head? != some 64 && s.head? != some 124 && s.head? != some 35 &&
  (splitOn 44 s).all (fun q => q != [33])

/-- ASCII text with no '[' and no ']'. -/
def addrForm (s : List Nat) : Bool := s.all (fun b => b < 128 && b != 91 && b != 93)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. Every line's pattern is in `patternForm` and every line's key and the remote
    key are in `keyForm`; the hostname argument and the remote address's text are ASCII with no '[' and no
    ']'. The markers are not bounded, and neither the number of lines nor a text's length is, but for the
    pattern's. -/
def inDomain (db : List (Marker × List Nat × List Nat)) (address remote key : List Nat) : Bool :=
  db.all (fun e => patternForm e.2.1 && keyForm e.2.2) && addrForm address && addrForm remote && keyForm key

/-! ## Lemmas: the relations of the Prop agree with the functions of the program -/

theorem anySuffix_iff (f : List Nat → Bool) (s : List Nat) :
    anySuffix f s = true ↔ ∃ u t, u ++ t = s ∧ t ≠ [] ∧ f t = true := by
  induction s with
  | nil =>
    simp only [anySuffix, Bool.false_eq_true, false_iff]
    intro ⟨u, t, h, ht, _⟩
    exact ht (List.append_eq_nil_iff.mp h).2
  | cons x r ih =>
    simp only [anySuffix, Bool.or_eq_true]
    constructor
    · intro h
      cases h with
      | inl h => exact ⟨[], x :: r, rfl, List.cons_ne_nil x r, h⟩
      | inr h =>
        obtain ⟨u, t, hu, ht, hf⟩ := ih.mp h
        exact ⟨x :: u, t, by rw [List.cons_append, hu], ht, hf⟩
    · intro ⟨u, t, hu, ht, hf⟩
      cases u with
      | nil =>
        simp only [List.nil_append] at hu
        subst hu
        exact Or.inl hf
      | cons y u =>
        simp only [List.cons_append, List.cons.injEq] at hu
        exact Or.inr (ih.mpr ⟨u, t, hu.2, ht, hf⟩)

theorem wild_iff (p s : List Nat) : wildcardMatch p s = true ↔ Wild p s := by
  induction p generalizing s with
  | nil =>
    cases s with
    | nil => simp only [wildcardMatch, List.isEmpty_nil, true_iff]; exact Wild.empty
    | cons x r =>
      simp only [wildcardMatch, List.isEmpty_cons, Bool.false_eq_true, false_iff]
      intro h
      cases h
  | cons c pat ih =>
    cases s with
    | nil =>
      simp only [wildcardMatch, Bool.false_eq_true, false_iff]
      intro h
      cases h with
      | starMore _ _ t _ ht hu _ =>
        obtain ⟨u, hu⟩ := hu
        exact ht (List.append_eq_nil_iff.mp hu).2
    | cons x rest =>
      by_cases hc : c = 42
      · subst hc
        cases pat with
        | nil => simp only [wildcardMatch, ite_true, true_iff]; exact Wild.starLast x rest
        | cons y pat' =>
          simp only [wildcardMatch, ite_true]
          rw [anySuffix_iff]
          constructor
          · intro ⟨u, t, hu, ht, hf⟩
            exact Wild.starMore (y :: pat') (x :: rest) t (List.cons_ne_nil y pat') ht ⟨u, hu⟩ ((ih t).mp hf)
          · intro h
            cases h with
            | starMore _ _ t _ ht hu hw =>
              obtain ⟨u, hu⟩ := hu
              exact ⟨u, t, hu, ht, (ih t).mpr hw⟩
            | step _ _ _ _ hne _ _ => exact absurd rfl hne
      · simp only [wildcardMatch, hc, ite_false]
        constructor
        · intro h
          by_cases hq : c = 63 ∨ c = x
          · simp only [hq, ite_true] at h
            exact Wild.step c x pat rest hc hq ((ih rest).mp h)
          · simp only [hq, ite_false, Bool.false_eq_true] at h
        · intro h
          cases h with
          | starLast => exact absurd rfl hc
          | starMore => exact absurd rfl hc
          | step _ _ _ _ _ hq hw =>
            simp only [hq, ite_true]
            exact (ih rest).mpr hw

theorem negation_iff (q : List Nat) (n : Bool) (r : List Nat) :
    Negation q n r ↔ n = (q.head? == some 33) ∧ r = (if (q.head? == some 33) = true then q.tail else q) := by
  constructor
  · intro h
    cases h with
    | bang r => simp
    | plain q hq =>
      have : (q.head? == some 33) = false := by simp [hq]
      simp [this]
  · intro ⟨hn, hr⟩
    subst hn hr
    cases q with
    | nil => exact Negation.plain [] (by simp)
    | cons y r =>
      by_cases hy : y = 33
      · subst hy
        simp only [List.head?_cons, beq_self_eq_true, ite_true, List.tail_cons]
        exact Negation.bang r
      · have : (some y == some 33) = false := by simp [hy]
        simp only [List.head?_cons, this, Bool.false_eq_true, ite_false]
        exact Negation.plain (y :: r) (by simp [hy])

theorem partIs_iff (q : List Nat) (x : Bool × List Nat × List Nat) : PartIs q x ↔ parsePart q = x := by
  have hneg := (negation_iff q (q.head? == some 33)
    (if (q.head? == some 33) = true then q.tail else q)).mpr ⟨rfl, rfl⟩
  constructor
  · intro h
    cases h with
    | split r h p n hn hs =>
      obtain ⟨h1, h2⟩ := (negation_iff q n r).mp hn
      subst h1 h2
      simp only [parsePart] at hs ⊢
      rw [hs]
    | whole r n hn hs =>
      obtain ⟨h1, h2⟩ := (negation_iff q n r).mp hn
      subst h1 h2
      simp only [parsePart] at hs ⊢
      rw [hs]
  · intro h
    subst h
    simp only [parsePart]
    cases hs : splitHostPort (if (q.head? == some 33) = true then q.tail else q) with
    | none => exact PartIs.whole q _ _ hneg hs
    | some hp =>
      obtain ⟨h, p⟩ := hp
      exact PartIs.split q _ h p _ hneg hs

theorem partsAre_iff (qs : List (List Nat)) (ps : List (Bool × List Nat × List Nat)) :
    PartsAre qs ps ↔ partsLoop qs = ps := by
  induction qs generalizing ps with
  | nil =>
    constructor
    · intro h; cases h; rfl
    · intro h; simp only [partsLoop] at h; subst h; exact PartsAre.none
  | cons q qs ih =>
    constructor
    · intro h
      cases h with
      | skip _ _ h => simp only [partsLoop, List.isEmpty_nil, ite_true]; exact (ih ps).mp h
      | part _ _ x ps hq hx h =>
        have : q.isEmpty = false := by simp [hq]
        simp only [partsLoop, this, Bool.false_eq_true, ite_false]
        rw [(partIs_iff q x).mp hx, (ih ps).mp h]
    · intro h
      cases q with
      | nil =>
        simp only [partsLoop, List.isEmpty_nil, ite_true] at h
        exact PartsAre.skip qs ps ((ih ps).mpr h)
      | cons y r =>
        simp only [partsLoop, List.isEmpty_cons, Bool.false_eq_true, ite_false] at h
        subst h
        exact PartsAre.part (y :: r) qs _ _ (List.cons_ne_nil y r) ((partIs_iff _ _).mpr rfl) ((ih _).mpr rfl)

theorem partMatch_iff (n : Bool) (h p host port : List Nat) :
    partMatch (n, h, p) host port = true ↔ Wild h host ∧ p = port := by
  simp only [partMatch, Bool.and_eq_true, beq_iff_eq]
  rw [wild_iff]

theorem reading_iff (host port : List Nat) (ps : List (Bool × List Nat × List Nat)) (m r : Bool) :
    Reading host port ps m r ↔ patternsLoop host port ps m = r := by
  induction ps generalizing m r with
  | nil =>
    constructor
    · intro h; cases h; rfl
    · intro h; simp only [patternsLoop] at h; subst h; exact Reading.done m
  | cons q qs ih =>
    obtain ⟨n, h, p⟩ := q
    by_cases hm : Wild h host ∧ p = port
    · have hpm : partMatch (n, h, p) host port = true := (partMatch_iff n h p host port).mpr hm
      cases n with
      | false =>
        simp only [patternsLoop, hpm, Bool.not_true, Bool.false_eq_true, ite_false]
        constructor
        · intro hr
          cases hr with
          | miss _ _ _ _ _ _ hn _ => exact absurd hm hn
          | hit _ _ _ _ _ _ _ hr => exact (ih true r).mp hr
        · intro hr
          exact Reading.hit h p qs m r hm.1 hm.2 ((ih true r).mpr hr)
      | true =>
        simp only [patternsLoop, hpm, Bool.not_true, Bool.false_eq_true, ite_false, ite_true]
        constructor
        · intro hr
          cases hr with
          | miss _ _ _ _ _ _ hn _ => exact absurd hm hn
          | blocked => rfl
        · intro hr
          subst hr
          exact Reading.blocked h p qs m hm.1 hm.2
    · have hpm : partMatch (n, h, p) host port = false := by
        cases hb : partMatch (n, h, p) host port with
        | false => rfl
        | true => exact absurd ((partMatch_iff n h p host port).mp hb) hm
      simp only [patternsLoop, hpm, Bool.not_false, ite_true]
      constructor
      · intro hr
        cases hr with
        | miss _ _ _ _ _ _ _ hr => exact (ih m r).mp hr
        | hit _ _ _ _ _ hw hp _ => exact absurd ⟨hw, hp⟩ hm
        | blocked _ _ _ _ hw hp => exact absurd ⟨hw, hp⟩ hm
      · intro hr
        exact Reading.miss n h p qs m r hm ((ih m r).mpr hr)

theorem fieldMatches_iff (field host port : List Nat) :
    FieldMatches field host port ↔ patternsMatch field host port = true := by
  constructor
  · intro ⟨ps, hps, hr⟩
    have h1 := (partsAre_iff _ ps).mp hps
    simp only [patternsMatch, parts, h1]
    exact (reading_iff host port ps false true).mp hr
  · intro h
    exact ⟨parts field, (partsAre_iff _ _).mpr rfl, (reading_iff _ _ _ _ _).mpr h⟩

theorem revokedLoop_of_lastRev (key : List Nat) (n : Nat) (es : List Entry) (R : Option Nat)
    (h : LastRev key n es R) (acc : Option Nat) : revokedLoop key n es acc = R.or acc := by
  induction h generalizing acc with
  | none n => rfl
  | later n m e es _ ih => simp only [revokedLoop]; rw [ih]; rfl
  | here n e es h1 h2 _ ih => simp only [revokedLoop, h1, h2, and_self, ite_true]; rw [ih]; rfl
  | not n e es hn _ ih => simp only [revokedLoop, hn, ite_false]; rw [ih]

theorem lastRev_exists (key : List Nat) (es : List Entry) (n : Nat) : ∃ R, LastRev key n es R := by
  induction es generalizing n with
  | nil => exact ⟨Option.none, LastRev.none n⟩
  | cons e es ih =>
    obtain ⟨R, hR⟩ := ih (n + 1)
    cases R with
    | some m => exact ⟨some m, LastRev.later n m e es hR⟩
    | none =>
      by_cases he : e.marker = Marker.revoked ∧ e.key = key
      · exact ⟨some n, LastRev.here n e es he.1 he.2 hR⟩
      · exact ⟨Option.none, LastRev.not n e es he hR⟩

theorem lastRevoked_iff (db : List Entry) (key : List Nat) (R : Option Nat) :
    lastRevoked db key = R ↔ LastRev key 1 db R := by
  have hor : ∀ R : Option Nat, R.or Option.none = R := by intro R; cases R <;> rfl
  constructor
  · intro h
    obtain ⟨R', hR'⟩ := lastRev_exists key db 1
    have h2 := revokedLoop_of_lastRev key 1 db R' hR' Option.none
    rw [hor] at h2
    simp only [lastRevoked] at h
    rw [h2] at h
    subst h
    exact hR'
  · intro h
    have h2 := revokedLoop_of_lastRev key 1 db R h Option.none
    rw [hor] at h2
    exact h2

theorem lines_iff (host port key : List Nat) (n : Nat) (es : List Entry) (want : List (Nat × List Nat))
    (o : Outcome) : Lines host port key n es want o ↔ checkLoop host port key n es want = o := by
  constructor
  · intro h
    induction h with
    | finish n want => cases want <;> rfl
    | revokedLine n e es want o he _ ih => simp only [checkLoop, he, ite_true]; exact ih
    | passed n e es want o he hm _ ih =>
      have : patternsMatch e.pattern host port = false := by
        cases hb : patternsMatch e.pattern host port with
        | false => rfl
        | true => exact absurd ((fieldMatches_iff _ _ _).mpr hb) hm
      simp only [checkLoop, he, this, Bool.not_false, ite_true, ite_false]
      exact ih
    | found n e es want he hm hk =>
      have : patternsMatch e.pattern host port = true := (fieldMatches_iff _ _ _).mp hm
      simp only [checkLoop, he, this, hk, Bool.not_true, Bool.false_eq_true, ite_true, ite_false]
    | other n e es want o he hm hk _ ih =>
      have : patternsMatch e.pattern host port = true := (fieldMatches_iff _ _ _).mp hm
      simp only [checkLoop, he, this, hk, Bool.not_true, Bool.false_eq_true, ite_false]
      exact ih
  · intro h
    induction es generalizing n want o with
    | nil =>
      simp only [checkLoop] at h
      subst h
      cases want with
      | nil => exact Lines.finish n []
      | cons w ws => exact Lines.finish n (w :: ws)
    | cons e es ih =>
      by_cases he : e.marker = Marker.revoked
      · simp only [checkLoop, he, ite_true] at h
        exact Lines.revokedLine n e es want o he (ih (n + 1) want o h)
      · by_cases hm : patternsMatch e.pattern host port = true
        · by_cases hk : e.key = key
          · simp only [checkLoop, he, hm, hk, Bool.not_true, Bool.false_eq_true, ite_true, ite_false] at h
            subst h
            exact Lines.found n e es want he ((fieldMatches_iff _ _ _).mpr hm) hk
          · simp only [checkLoop, he, hm, hk, Bool.not_true, Bool.false_eq_true, ite_false] at h
            exact Lines.other n e es want o he ((fieldMatches_iff _ _ _).mpr hm) hk (ih _ _ o h)
        · have hf : patternsMatch e.pattern host port = false := by
            cases hb : patternsMatch e.pattern host port with
            | false => rfl
            | true => exact absurd hb hm
          simp only [checkLoop, he, hf, Bool.not_false, ite_true, ite_false] at h
          exact Lines.passed n e es want o he (fun hx => hm ((fieldMatches_iff _ _ _).mp hx)) (ih _ _ o h)

theorem checkLoop_kind (host port key : List Nat) (n : Nat) (es : List Entry) (want : List (Nat × List Nat)) :
    checkLoop host port key n es want = Outcome.accepted ∨
      ∃ w t, checkLoop host port key n es want = Outcome.keyError w t := by
  induction es generalizing n want with
  | nil => exact Or.inr ⟨want, _, rfl⟩
  | cons e es ih =>
    simp only [checkLoop]
    split
    · exact ih _ _
    · split
      · exact ih _ _
      · split
        · exact Or.inl rfl
        · exact ih _ _

/-! ## The join -/

theorem check_iff (db : List Entry) (address remote key : List Nat) (o : Outcome) :
    check db address remote key = o ↔ Checks db address remote key o := by
  constructor
  · intro h
    subst h
    cases hr : lastRevoked db key with
    | some n =>
      simp only [check, hr]
      exact Checks.revoked n ((lastRevoked_iff db key _).mp hr)
    | none =>
      have hl := (lastRevoked_iff db key _).mp hr
      cases hs : splitHostPort remote with
      | none =>
        simp only [check, hr, hs]
        exact Checks.remoteSplit hl hs
      | some hp =>
        obtain ⟨h0, p0⟩ := hp
        have hs' : splitHostPort remote ≠ Option.none := by rw [hs]; exact Option.some_ne_none _
        have finish : ∀ h p, Checked address remote h p → Checks db address remote key (checkAddr db h p key) := by
          intro h p hc
          have hlines := (lines_iff h p key 1 db [] (checkAddr db h p key)).mpr rfl
          cases checkLoop_kind h p key 1 db [] with
          | inl ha =>
            have ha' : checkAddr db h p key = Outcome.accepted := ha
            rw [ha'] at hlines ⊢
            exact Checks.accepted h p hl hs' hc hlines
          | inr hk =>
            obtain ⟨w, t, hk⟩ := hk
            have hk' : checkAddr db h p key = Outcome.keyError w t := hk
            rw [hk'] at hlines ⊢
            exact Checks.keyError h p w t hl hs' hc hlines
        by_cases ha : address = []
        · subst ha
          simp only [check, hr, hs, ne_eq, not_true_eq_false, ite_false]
          exact finish h0 p0 (Checked.remote h0 p0 rfl hs)
        · simp only [check, hr, hs, ha, ne_eq, not_false_eq_true, ite_true]
          cases hsa : splitHostPort address with
          | none => exact Checks.addressSplit hl hs' ha hsa
          | some hp' =>
            obtain ⟨h1, p1⟩ := hp'
            exact finish h1 p1 (Checked.address h1 p1 ha hsa)
  · intro h
    have hdone : ∀ h p o, LastRev key 1 db Option.none → splitHostPort remote ≠ Option.none →
        Checked address remote h p → Lines h p key 1 db [] o → check db address remote key = o := by
      intro h p o hl hs hc hlines
      have hr := (lastRevoked_iff db key _).mpr hl
      have hco := (lines_iff h p key 1 db [] o).mp hlines
      cases hsr : splitHostPort remote with
      | none => exact absurd hsr hs
      | some hp =>
        obtain ⟨h0, p0⟩ := hp
        cases hc with
        | address ha hsa =>
          simp only [check, hr, hsr, ha, hsa, ne_eq, not_false_eq_true, ite_true]
          exact hco
        | remote ha hsa =>
          rw [hsr] at hsa
          simp only [Option.some.injEq, Prod.mk.injEq] at hsa
          obtain ⟨e1, e2⟩ := hsa
          subst e1 e2
          simp only [check, hr, hsr, ha, ne_eq, not_true_eq_false, ite_false]
          exact hco
    cases h with
    | revoked n hl =>
      have hr := (lastRevoked_iff db key _).mpr hl
      simp only [check, hr]
    | remoteSplit hl hs =>
      have hr := (lastRevoked_iff db key _).mpr hl
      simp only [check, hr, hs]
    | addressSplit hl hs ha hsa =>
      have hr := (lastRevoked_iff db key _).mpr hl
      cases hsr : splitHostPort remote with
      | none => exact absurd hsr hs
      | some hp =>
        simp only [check, hr, hsr, ha, hsa, ne_eq, not_false_eq_true, ite_true]
    | accepted h p hl hs hc hlines => exact hdone h p _ hl hs hc hlines
    | keyError h p w t hl hs hc hlines => exact hdone h p _ hl hs hc hlines

/-! ## The entry point's soundness -/

theorem checkRun_sound (db : List (Marker × List Nat × List Nat)) (address remote key : List Nat)
    (o : Outcome) (h : checkRun db address remote key = some o) :
    check (db.map toEntry) address remote key = o := by
  simp only [checkRun, Option.some.injEq] at h
  exact h

/-! ## The named theorems -/

section
variable (db : List Entry) (address remote key : List Nat)

-- with a hostname given, the remote address changes nothing once its text splits
theorem address_preferred (r1 r2 : List Nat) (ha : address ≠ [])
    (h1 : splitHostPort r1 ≠ none) (h2 : splitHostPort r2 ≠ none) :
    check db address r1 key = check db address r2 key := by
  cases hr : lastRevoked db key with
  | some n => simp only [check, hr]
  | none =>
    cases hs1 : splitHostPort r1 with
    | none => exact absurd hs1 h1
    | some a =>
      cases hs2 : splitHostPort r2 with
      | none => exact absurd hs2 h2
      | some b =>
        obtain ⟨_, _⟩ := a
        obtain ⟨_, _⟩ := b
        simp only [check, hr, hs1, hs2, ha, ne_eq, not_false_eq_true, ite_true]

-- the empty host is matched by the empty pattern alone
theorem wildcardMatch_nil (p : List Nat) : wildcardMatch p [] = true ↔ p = [] := by
  cases p with
  | nil => simp [wildcardMatch]
  | cons c p => simp [wildcardMatch]

-- the pattern of one '*' matches every host but the empty one
theorem wildcardMatch_star (s : List Nat) : wildcardMatch [42] s = true ↔ s ≠ [] := by
  cases s with
  | nil => simp [wildcardMatch]
  | cons x r => simp [wildcardMatch]

theorem checkLoop_text (host port key : List Nat) (n : Nat) (es : List Entry) (want0 : List (Nat × List Nat))
    (want : List (Nat × List Nat)) (t : List Nat)
    (h : checkLoop host port key n es want0 = Outcome.keyError want t) :
    t = (if want = [] then unknownText else mismatchText) := by
  induction es generalizing n want0 with
  | nil =>
    simp only [checkLoop, Outcome.keyError.injEq] at h
    obtain ⟨h1, h2⟩ := h
    subst h1 h2
    cases want0 <;> rfl
  | cons e es ih =>
    simp only [checkLoop] at h
    split at h
    · exact ih _ _ h
    · split at h
      · exact ih _ _ h
      · split at h
        · exact Outcome.noConfusion h
        · exact ih _ _ h

-- the text of a *KeyError says unknown exactly when its Want is empty
theorem keyError_text (want : List (Nat × List Nat)) (t : List Nat)
    (h : check db address remote key = Outcome.keyError want t) :
    t = (if want = [] then unknownText else mismatchText) := by
  simp only [check] at h
  split at h
  · exact Outcome.noConfusion h
  · split at h
    · exact Outcome.noConfusion h
    · split at h
      · split at h
        · exact Outcome.noConfusion h
        · exact checkLoop_text _ _ _ _ _ _ _ _ h
      · exact checkLoop_text _ _ _ _ _ _ _ _ h

theorem revokedLoop_some (key : List Nat) (es : List Entry) (n m : Nat) :
    ∃ m', revokedLoop key n es (some m) = some m' := by
  induction es generalizing n m with
  | nil => exact ⟨m, rfl⟩
  | cons e es ih =>
    simp only [revokedLoop]
    split
    · exact ih _ _
    · exact ih _ _

theorem revokedLoop_found (key p : List Nat) (es : List Entry) (he : (⟨Marker.revoked, p, key⟩ : Entry) ∈ es)
    (n : Nat) (acc : Option Nat) : ∃ m, revokedLoop key n es acc = some m := by
  induction es generalizing n acc with
  | nil => cases he
  | cons e es ih =>
    cases List.mem_cons.mp he with
    | inl h =>
      subst h
      simp only [revokedLoop, and_self, ite_true]
      exact revokedLoop_some key es (n + 1) n
    | inr h =>
      simp only [revokedLoop]
      exact ih h _ _

-- a key that an @revoked line holds is refused as revoked, whatever the host and the other lines
theorem revoked_wins (p : List Nat) (he : (⟨Marker.revoked, p, key⟩ : Entry) ∈ db) :
    ∃ n, check db address remote key = Outcome.revoked n key := by
  obtain ⟨m, hm⟩ := revokedLoop_found key p db he 1 Option.none
  have hr : lastRevoked db key = some m := hm
  exact ⟨m, by simp only [check, hr]⟩

theorem revokedLoop_none_iff (key : List Nat) (es : List Entry) (n : Nat) (acc : Option Nat) :
    revokedLoop key n es acc = Option.none ↔
      acc = Option.none ∧ ∀ e ∈ es, e.marker = Marker.revoked → e.key ≠ key := by
  induction es generalizing n acc with
  | nil => simp [revokedLoop]
  | cons e es ih =>
    simp only [revokedLoop]
    rw [ih]
    by_cases he : e.marker = Marker.revoked ∧ e.key = key
    · simp only [he, and_self, ite_true, reduceCtorEq, false_and, false_iff, not_and]
      intro _ hall
      exact hall e List.mem_cons_self he.1 he.2
    · simp only [he, ite_false, List.mem_cons, forall_eq_or_imp]
      constructor
      · intro ⟨h1, h2⟩
        exact ⟨h1, fun hm hk => he ⟨hm, hk⟩, h2⟩
      · intro ⟨h1, _, h3⟩
        exact ⟨h1, h3⟩

theorem checkLoop_accepted_iff (host port key : List Nat) (n : Nat) (es : List Entry)
    (want : List (Nat × List Nat)) :
    checkLoop host port key n es want = Outcome.accepted ↔
      ∃ e ∈ es, e.marker ≠ Marker.revoked ∧ patternsMatch e.pattern host port = true ∧ e.key = key := by
  induction es generalizing n want with
  | nil => simp [checkLoop]
  | cons e es ih =>
    by_cases he : e.marker = Marker.revoked
    · simp only [checkLoop, he, ite_true]
      rw [ih]
      constructor
      · intro ⟨x, hx, h⟩; exact ⟨x, List.mem_cons_of_mem e hx, h⟩
      · intro ⟨x, hx, h⟩
        cases List.mem_cons.mp hx with
        | inl hxe => subst hxe; exact absurd he h.1
        | inr hx => exact ⟨x, hx, h⟩
    · by_cases hm : patternsMatch e.pattern host port = true
      · by_cases hk : e.key = key
        · simp only [checkLoop, he, hm, hk, Bool.not_true, Bool.false_eq_true, ite_true, ite_false, true_iff]
          exact ⟨e, List.mem_cons_self, he, hm, hk⟩
        · simp only [checkLoop, he, hm, hk, Bool.not_true, Bool.false_eq_true, ite_false]
          rw [ih]
          constructor
          · intro ⟨x, hx, h⟩; exact ⟨x, List.mem_cons_of_mem e hx, h⟩
          · intro ⟨x, hx, h⟩
            cases List.mem_cons.mp hx with
            | inl hxe => subst hxe; exact absurd h.2.2 hk
            | inr hx => exact ⟨x, hx, h⟩
      · have hf : patternsMatch e.pattern host port = false := by
          cases hb : patternsMatch e.pattern host port with
          | false => rfl
          | true => exact absurd hb hm
        simp only [checkLoop, he, hf, Bool.not_false, ite_true, ite_false]
        rw [ih]
        constructor
        · intro ⟨x, hx, h⟩; exact ⟨x, List.mem_cons_of_mem e hx, h⟩
        · intro ⟨x, hx, h⟩
          cases List.mem_cons.mp hx with
          | inl hxe => subst hxe; exact absurd h.2.1 hm
          | inr hx => exact ⟨x, hx, h⟩

-- the key is accepted exactly when no @revoked line holds it, the texts split, and some line that is not
-- @revoked, @cert-authority lines included, matches the host and port checked and holds the key
theorem accepted_iff :
    check db address remote key = Outcome.accepted ↔
      (∀ e ∈ db, e.marker = Marker.revoked → e.key ≠ key) ∧ splitHostPort remote ≠ none ∧
      ∃ h p, (if address = [] then splitHostPort remote else splitHostPort address) = some (h, p) ∧
        ∃ e ∈ db, e.marker ≠ Marker.revoked ∧ patternsMatch e.pattern h p = true ∧ e.key = key := by
  cases hr : lastRevoked db key with
  | some n =>
    simp only [check, hr, reduceCtorEq, false_iff]
    intro ⟨hall, _⟩
    have := (revokedLoop_none_iff key db 1 Option.none).mpr ⟨rfl, hall⟩
    have hr' : lastRevoked db key = Option.none := this
    rw [hr] at hr'
    cases hr'
  | none =>
    have hall := ((revokedLoop_none_iff key db 1 Option.none).mp hr).2
    cases hs : splitHostPort remote with
    | none => simp only [check, hr, hs, reduceCtorEq, ne_eq, not_true_eq_false, false_and, and_false]
    | some hp =>
      obtain ⟨h0, p0⟩ := hp
      by_cases ha : address = []
      · simp only [check, hr, hs, ha, ne_eq, not_true_eq_false, ite_false, ite_true, checkAddr,
          checkLoop_accepted_iff, reduceCtorEq, not_false_eq_true, Option.some.injEq, Prod.mk.injEq]
        constructor
        · intro hx; exact ⟨hall, trivial, h0, p0, ⟨rfl, rfl⟩, hx⟩
        · intro ⟨_, _, h, p, ⟨e1, e2⟩, hx⟩; subst e1 e2; exact hx
      · simp only [check, hr, hs, ha, ne_eq, not_false_eq_true, ite_true, ite_false, reduceCtorEq]
        cases hsa : splitHostPort address with
        | none => simp
        | some hp' =>
          obtain ⟨h1, p1⟩ := hp'
          simp only [checkAddr, checkLoop_accepted_iff, Option.some.injEq, Prod.mk.injEq]
          constructor
          · intro hx; exact ⟨hall, trivial, h1, p1, ⟨rfl, rfl⟩, hx⟩
          · intro ⟨_, _, h, p, ⟨e1, e2⟩, hx⟩; subst e1 e2; exact hx

theorem patternsLoop_blocked (host port : List Nat) (q : Bool × List Nat × List Nat)
    (hn : q.1 = true) (hm : partMatch q host port = true) (ps : List (Bool × List Nat × List Nat))
    (hq : q ∈ ps) (m : Bool) : patternsLoop host port ps m = false := by
  induction ps generalizing m with
  | nil => cases hq
  | cons x ps ih =>
    cases List.mem_cons.mp hq with
    | inl hx =>
      subst hx
      simp only [patternsLoop, hm, hn, Bool.not_true, Bool.false_eq_true, ite_false, ite_true]
    | inr hx =>
      simp only [patternsLoop]
      split
      · exact ih hx _
      · split
        · rfl
        · exact ih hx _

-- stretch: a negated part that matches makes the whole field fail to match, wherever it stands
theorem negation_blocks (pattern host port : List Nat) (q : Bool × List Nat × List Nat)
    (hq : q ∈ parts pattern) (hn : q.1 = true) (hm : partMatch q host port = true) :
    patternsMatch pattern host port = false :=
  patternsLoop_blocked host port q hn hm (parts pattern) hq false

end

end Assure.GoKnownhostsCheck
