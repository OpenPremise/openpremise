/-
M-AIOHTTP-POST-URLENCODED: aiohttp's form parsing of a request body that is not multipart.

The behaviour of `aiohttp.web.Request.post` (defined as `BaseRequest.post` in `aiohttp/web_request.py`) on its
first call for a request whose content type is not `multipart/form-data`, at aiohttp 3.14.5. The statement's clauses
are numbered 0 to 11. Of the definitions and types below, twenty-four name in their doc comment the clause they are
written from; `Parsed` and `Outcome` name it at each field or constructor; `Decoded`, `Pairs`, `Asks`,
`afterReadAsked`, `afterParseAsked`, `postAsked`, `Agrees`, `Params.asks`, `ask`, `postRun`, `Covers`, `inDomain` and
`envInScope` name none. The content-type parse, the payload's chunks, the interpreter's `bytes.decode` and yarl's
`query_to_pairs` are parameters.
-/

namespace Assure.AiohttpPostUrlencoded

/-- What `parse_content_type` gave for the header's value: the content type, and the member "charset" of its
    parameters where there is one. -/
structure Parsed where
  ctype   : List Nat            -- clause 2: the first member of the pair, by its code points
  charset : Option (List Nat)   -- clause 2: the "charset" member, or none where the mapping has none
  deriving Repr, DecidableEq

/-- What the interpreter's `bytes.decode` did on the stripped body with the charset. -/
inductive Decoded where
  | text (s : List Nat)   -- it returned this text, by its code points
  | raised                -- it raised
  deriving Repr, DecidableEq

/-- What yarl's `query_to_pairs` did. -/
inductive Pairs where
  | pairs (l : List (List Nat × List Nat))   -- it returned these name and value pairs, in order
  | valueError                               -- it raised ValueError or a subclass of it
  | other                                    -- it raised anything else
  deriving Repr, DecidableEq

/-- The parameters (clause 0): three total functions, `parse`, `decode` and `pairs`, and the list of chunks `body`. -/
structure Params where
  parse  : List Nat → Parsed                          -- parse_content_type on the header's value
  body   : List (List UInt8)                          -- the answers of the payload's readany, in order
  decode : List UInt8 → List Nat → Decoded            -- bytes.decode on the stripped body and the charset
  pairs  : List Nat → Option Int → List Nat → Pairs   -- query_to_pairs on the query, max_fields, encoding

/-- The parameters as answers that may be absent. -/
structure Asks where
  parse  : List Nat → Option Parsed
  body   : Option (List (List UInt8))
  decode : List UInt8 → List Nat → Option Decoded
  pairs  : List Nat → Option Int → List Nat → Option Pairs

/-- What the first call of `post` ends with. -/
inductive Outcome where
  | returned (pairs : List (List Nat × List Nat))   -- clauses 1, 3, 6 and 11: the proxy's pairs, in order
  | multipartNotStated                              -- clause 4: the branch this node does not state
  | tooLarge (maxSize : Int)                        -- clause 5
  | decodeRaised                                    -- clause 8
  | tooManyFields (maxFields : Int)                 -- clause 9
  | pairsRaised                                     -- clause 10
  deriving Repr, DecidableEq

/-- Clause 1: the five texts of `POST_METHODS`, by their code points: PATCH, POST, PUT, TRACE, DELETE. -/
def postMethods : List (List Nat) :=
  [[80, 65, 84, 67, 72], [80, 79, 83, 84], [80, 85, 84], [84, 82, 65, 67, 69], [68, 69, 76, 69, 84, 69]]

/-- Clause 3: the text application/x-www-form-urlencoded. -/
def urlencoded : List Nat :=
  [97, 112, 112, 108, 105, 99, 97, 116, 105, 111, 110, 47, 120, 45, 119, 119, 119, 45, 102, 111, 114, 109, 45,
   117, 114, 108, 101, 110, 99, 111, 100, 101, 100]

/-- Clauses 3 and 4: the text multipart/form-data. -/
def multipart : List Nat :=
  [109, 117, 108, 116, 105, 112, 97, 114, 116, 47, 102, 111, 114, 109, 45, 100, 97, 116, 97]

/-- Clause 2: the text application/octet-stream. -/
def octetStream : List Nat :=
  [97, 112, 112, 108, 105, 99, 97, 116, 105, 111, 110, 47, 111, 99, 116, 101, 116, 45, 115, 116, 114, 101, 97, 109]

/-- Clause 7: the text utf-8. -/
def utf8 : List Nat := [117, 116, 102, 45, 56]

/-- Clause 2: the content type and charset the request reads, from the header's value or its absence. -/
def parsedOf (parse : List Nat → Parsed) : Option (List Nat) → Parsed
  | none => ⟨octetStream, none⟩
  | some h => parse h

/-- Clause 5: the bytes `read` joins, the peer's chunks before the first empty one. -/
def joined (body : List (List UInt8)) : List UInt8 := (body.takeWhile (fun c => !c.isEmpty)).flatten

/-! ## The Prop, written from the clauses -/

/-- Clause 7: the six bytes `bytes.rstrip()` with no argument removes: 9, 10, 11, 12, 13 and 32. -/
def strippedBytes : List UInt8 := [9, 10, 11, 12, 13, 32]

/-- Clause 5, the read. The first chunk of the list stands for the bytes joined so far, so that a chunk that is
    not empty and passes the limit is joined with the next chunk that is not empty. -/
inductive Reads : Int → List (List UInt8) → Option (List UInt8) → Prop where
  /-- Clause 5: the end of the list before any chunk ends the read with no bytes, the limit passed. -/
  | endPass (m : Int) (h : ¬(m ≠ 0 ∧ m < 0)) : Reads m [] (some [])
  /-- Clause 5: the end of the list before any chunk, the limit failed (a negative limit). -/
  | endFail (m : Int) (h0 : m ≠ 0) (h : m < 0) : Reads m [] none
  /-- Clause 5: an empty first chunk ends the read with no bytes, the limit passed. -/
  | emptyPass (m : Int) (rest : List (List UInt8)) (h : ¬(m ≠ 0 ∧ m < 0)) : Reads m ([] :: rest) (some [])
  /-- Clause 5: an empty first chunk, the limit failed (a negative limit). -/
  | emptyFail (m : Int) (rest : List (List UInt8)) (h0 : m ≠ 0) (h : m < 0) : Reads m ([] :: rest) none
  /-- Clause 5: bytes joined so far, not empty, whose length is above a limit that is not zero: the refusal. -/
  | fail (m : Int) (c : List UInt8) (rest : List (List UInt8)) (hc : c ≠ []) (h0 : m ≠ 0)
      (h : m < (c.length : Int)) : Reads m (c :: rest) none
  /-- Clause 5: bytes joined so far that pass the limit, and the end of the list: the read gives them. -/
  | last (m : Int) (c : List UInt8) (hc : c ≠ []) (h : ¬(m ≠ 0 ∧ m < (c.length : Int))) : Reads m [c] (some c)
  /-- Clause 5: bytes joined so far that pass the limit, then an empty chunk: the read gives them. -/
  | thenEmpty (m : Int) (c : List UInt8) (rest : List (List UInt8)) (hc : c ≠ [])
      (h : ¬(m ≠ 0 ∧ m < (c.length : Int))) : Reads m (c :: [] :: rest) (some c)
  /-- Clause 5: bytes joined so far that pass the limit, then a chunk that is not empty: the read goes on with the
      two joined. -/
  | goOn (m : Int) (c d : List UInt8) (rest : List (List UInt8)) (r : Option (List UInt8)) (hc : c ≠ [])
      (h : ¬(m ≠ 0 ∧ m < (c.length : Int))) (hd : d ≠ []) (hr : Reads m ((c ++ d) :: rest) r) :
      Reads m (c :: d :: rest) r

/-- Clause 7: the body is the query followed by bytes all among the six, and the query is empty or ends in a byte
    not among them. -/
inductive Strips : List UInt8 → List UInt8 → Prop where
  /-- Clause 7: the query `q` and the trailing bytes `t`. -/
  | mk (q t : List UInt8) (ht : ∀ b ∈ t, b ∈ strippedBytes)
      (hq : q = [] ∨ ∃ p x, q = p ++ [x] ∧ x ∉ strippedBytes) : Strips (q ++ t) q

/-- Clause 7: the charset used, from the parsed charset. -/
inductive CharsetUsed : Option (List Nat) → List Nat → Prop where
  /-- Clause 7: a parsed charset that is a text not empty is used. -/
  | given (c : List Nat) (hc : c ≠ []) : CharsetUsed (some c) c
  /-- Clause 7: no parsed charset: utf-8. -/
  | absent : CharsetUsed none utf8
  /-- Clause 7: an empty parsed charset: utf-8. -/
  | empty : CharsetUsed (some []) utf8

/-- Clauses 0 to 11: the outcome of the first call of `post`, one case per exit, each with the passing of every
    earlier test. -/
inductive Posts (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int) :
    Outcome → Prop where
  /-- Clause 1: a method outside `POST_METHODS` gives the empty mapping. -/
  | nonPost (hm : method ∉ postMethods) : Posts P method header maxSize maxFields (.returned [])
  /-- Clauses 2 and 3: a content type none of the empty text, urlencoded and multipart gives the empty mapping. -/
  | otherType (hm : method ∈ postMethods) (h1 : (parsedOf P.parse header).ctype ≠ [])
      (h2 : (parsedOf P.parse header).ctype ≠ urlencoded) (h3 : (parsedOf P.parse header).ctype ≠ multipart) :
      Posts P method header maxSize maxFields (.returned [])
  /-- Clause 4: the multipart branch, not stated here. -/
  | multipartBranch (hm : method ∈ postMethods) (h : (parsedOf P.parse header).ctype = multipart) :
      Posts P method header maxSize maxFields .multipartNotStated
  /-- Clause 5: the read refuses by size. -/
  | tooLarge (hm : method ∈ postMethods)
      (ht : (parsedOf P.parse header).ctype = [] ∨ (parsedOf P.parse header).ctype = urlencoded)
      (hr : Reads maxSize P.body none) : Posts P method header maxSize maxFields (.tooLarge maxSize)
  /-- Clause 6: the body read is empty: the empty mapping. -/
  | emptyBody (hm : method ∈ postMethods)
      (ht : (parsedOf P.parse header).ctype = [] ∨ (parsedOf P.parse header).ctype = urlencoded)
      (hr : Reads maxSize P.body (some [])) : Posts P method header maxSize maxFields (.returned [])
  /-- Clauses 7 and 8: the decode of the stripped body with the charset raises. -/
  | decodeRaised (hm : method ∈ postMethods)
      (ht : (parsedOf P.parse header).ctype = [] ∨ (parsedOf P.parse header).ctype = urlencoded)
      (body query : List UInt8) (charset : List Nat)
      (hr : Reads maxSize P.body (some body)) (hne : body ≠ []) (hs : Strips body query)
      (hc : CharsetUsed (parsedOf P.parse header).charset charset) (hd : P.decode query charset = .raised) :
      Posts P method header maxSize maxFields .decodeRaised
  /-- Clauses 7 and 9: `query_to_pairs` raises ValueError or a subclass of it: the field-count refusal. -/
  | tooManyFields (hm : method ∈ postMethods)
      (ht : (parsedOf P.parse header).ctype = [] ∨ (parsedOf P.parse header).ctype = urlencoded)
      (body query : List UInt8) (charset s : List Nat) (mf : Option Int)
      (hr : Reads maxSize P.body (some body)) (hne : body ≠ []) (hs : Strips body query)
      (hc : CharsetUsed (parsedOf P.parse header).charset charset) (hd : P.decode query charset = .text s)
      (hmf : (0 < maxFields ∧ mf = some maxFields) ∨ (maxFields ≤ 0 ∧ mf = none))
      (hp : P.pairs s mf charset = .valueError) : Posts P method header maxSize maxFields (.tooManyFields maxFields)
  /-- Clauses 7 and 10: `query_to_pairs` raises another exception, which leaves `post`. -/
  | pairsRaised (hm : method ∈ postMethods)
      (ht : (parsedOf P.parse header).ctype = [] ∨ (parsedOf P.parse header).ctype = urlencoded)
      (body query : List UInt8) (charset s : List Nat) (mf : Option Int)
      (hr : Reads maxSize P.body (some body)) (hne : body ≠ []) (hs : Strips body query)
      (hc : CharsetUsed (parsedOf P.parse header).charset charset) (hd : P.decode query charset = .text s)
      (hmf : (0 < maxFields ∧ mf = some maxFields) ∨ (maxFields ≤ 0 ∧ mf = none))
      (hp : P.pairs s mf charset = .other) : Posts P method header maxSize maxFields .pairsRaised
  /-- Clauses 7 and 11: `query_to_pairs` returns its pairs, which the proxy holds in order. -/
  | returned (hm : method ∈ postMethods)
      (ht : (parsedOf P.parse header).ctype = [] ∨ (parsedOf P.parse header).ctype = urlencoded)
      (body query : List UInt8) (charset s : List Nat) (mf : Option Int) (l : List (List Nat × List Nat))
      (hr : Reads maxSize P.body (some body)) (hne : body ≠ []) (hs : Strips body query)
      (hc : CharsetUsed (parsedOf P.parse header).charset charset) (hd : P.decode query charset = .text s)
      (hmf : (0 < maxFields ∧ mf = some maxFields) ∨ (maxFields ≤ 0 ∧ mf = none))
      (hp : P.pairs s mf charset = .pairs l) : Posts P method header maxSize maxFields (.returned l)

/-! ## The program, written from the source's control flow -/

/-- Clause 5, lines 752-761: the loop of `read`, the bytes joined so far as an argument. After each chunk is
    joined the limit is tested, and then the chunk is tested for being empty; the end of the list counts as an
    empty chunk. -/
def readLoop (maxSize : Int) : List (List UInt8) → List UInt8 → Option (List UInt8)
  | [], acc => if maxSize ≠ 0 ∧ maxSize < (acc.length : Int) then none else some acc
  | c :: rest, acc =>
    if maxSize ≠ 0 ∧ maxSize < ((acc ++ c).length : Int) then none
    else if c.isEmpty then some (acc ++ c)
    else readLoop maxSize rest (acc ++ c)

/-- Clause 7: a byte `bytes.rstrip()` removes. -/
def isStripped (b : UInt8) : Bool :=
  b == 32 || b == 9 || b == 10 || b == 13 || b == 11 || b == 12

/-- Clause 7: the reversed body with its leading stripped bytes dropped. -/
def dropRev : List UInt8 → List UInt8
  | [] => []
  | b :: r => if isStripped b then dropRev r else b :: r

/-- Clause 7: `bytes.rstrip()` with no argument, over the reversed bytes. -/
def rstrip (d : List UInt8) : List UInt8 := (dropRev d.reverse).reverse

/-- Clause 7: `self.charset or "utf-8"`. -/
def charsetOf : Option (List Nat) → List Nat
  | some (c :: cs) => c :: cs
  | _ => utf8

/-- Clause 9: `max_fields if max_fields > 0 else None`. -/
def maxArg (n : Int) : Option Int := if 0 < n then some n else none

/-- Clauses 9 to 11: what `post` does with the answer of `query_to_pairs`. -/
def afterPairs (maxFields : Int) : Pairs → Outcome
  | .pairs l => .returned l
  | .valueError => .tooManyFields maxFields
  | .other => .pairsRaised

/-- Clauses 5 to 11, lines 895-913: after the read. -/
def afterRead (P : Params) (charset : Option (List Nat)) (maxSize maxFields : Int) :
    Option (List UInt8) → Outcome
  | none => .tooLarge maxSize
  | some d =>
    if d.isEmpty then .returned []
    else
      match P.decode (rstrip d) (charsetOf charset) with
      | .raised => .decodeRaised
      | .text s => afterPairs maxFields (P.pairs s (maxArg maxFields) (charsetOf charset))

/-- Clauses 3 to 11, lines 796-913: after the content type is known. -/
def afterParse (P : Params) (pc : Parsed) (maxSize maxFields : Int) : Outcome :=
  if ¬(pc.ctype = [] ∨ pc.ctype = urlencoded ∨ pc.ctype = multipart) then .returned []
  else if pc.ctype = multipart then .multipartNotStated
  else afterRead P pc.charset maxSize maxFields (readLoop maxSize P.body [])

/-- Clauses 1 to 11, lines 791-913: the first call of `post`. -/
def post (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int) : Outcome :=
  if postMethods.contains method then afterParse P (parsedOf P.parse header) maxSize maxFields
  else .returned []

/-! ## The program over answers that may be absent -/

/-- Clause 2: the parse asked only where there is a header. -/
def parsedAsked (parse : List Nat → Option Parsed) : Option (List Nat) → Option Parsed
  | none => some ⟨octetStream, none⟩
  | some h => parse h

/-- `afterRead` over answers that may be absent. -/
def afterReadAsked (Q : Asks) (charset : Option (List Nat)) (maxSize maxFields : Int) :
    Option (List UInt8) → Option Outcome
  | none => some (.tooLarge maxSize)
  | some d =>
    if d.isEmpty then some (.returned [])
    else
      match Q.decode (rstrip d) (charsetOf charset) with
      | none => none
      | some .raised => some .decodeRaised
      | some (.text s) =>
        match Q.pairs s (maxArg maxFields) (charsetOf charset) with
        | none => none
        | some a => some (afterPairs maxFields a)

/-- `afterParse` over answers that may be absent. -/
def afterParseAsked (Q : Asks) (pc : Parsed) (maxSize maxFields : Int) : Option Outcome :=
  if ¬(pc.ctype = [] ∨ pc.ctype = urlencoded ∨ pc.ctype = multipart) then some (.returned [])
  else if pc.ctype = multipart then some .multipartNotStated
  else
    match Q.body with
    | none => none
    | some b => afterReadAsked Q pc.charset maxSize maxFields (readLoop maxSize b [])

/-- `post` over answers that may be absent: `none` wherever an answer it reads is absent. -/
def postAsked (Q : Asks) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int) :
    Option Outcome :=
  if postMethods.contains method then
    match parsedAsked Q.parse header with
    | none => none
    | some pc => afterParseAsked Q pc maxSize maxFields
  else some (.returned [])

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ h a, Q.parse h = some a → P.parse h = a) ∧ (∀ a, Q.body = some a → P.body = a) ∧
  (∀ b c a, Q.decode b c = some a → P.decode b c = a) ∧
  (∀ q m e a, Q.pairs q m e = some a → P.pairs q m e = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { parse := fun h => some (P.parse h), body := some P.body, decode := fun b c => some (P.decode b c),
    pairs := fun q m e => some (P.pairs q m e) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point for the conformance run: the program over the recorded tables. -/
def postRun (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int)
    (parse : List (List Nat × Parsed)) (body : Option (List (List UInt8)))
    (decode : List ((List UInt8 × List Nat) × Decoded))
    (pairs : List ((List Nat × Option Int × List Nat) × Pairs)) : Option Outcome :=
  postAsked { parse := ask parse, body := body, decode := fun b c => ask decode (b, c),
              pairs := fun q m e => ask pairs (q, m, e) } method header maxSize maxFields

/-- P gives each row's answer. -/
def Covers (parse : List (List Nat × Parsed)) (body : Option (List (List UInt8)))
    (decode : List ((List UInt8 × List Nat) × Decoded))
    (pairs : List ((List Nat × Option Int × List Nat) × Pairs)) (P : Params) : Prop :=
  (∀ h a, (h, a) ∈ parse → P.parse h = a) ∧ (∀ a, body = some a → P.body = a) ∧
  (∀ b c a, ((b, c), a) ∈ decode → P.decode b c = a) ∧
  (∀ q m e a, ((q, m, e), a) ∈ pairs → P.pairs q m e = a)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The method holds at most 64 code points, each at most 127 and none from 97 to 122;
    the header's value holds at most 1024, each at most 1114111 and none from 55296 to 57343; client_max_size and
    client_max_fields each lie between minus and plus 2 to the 63. An absent header is not bounded. -/
def inDomain (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int) : Bool :=
  decide (method.length ≤ 64) &&
  method.all (fun c => decide (c ≤ 127) && !(decide (97 ≤ c) && decide (c ≤ 122))) &&
  (match header with
   | none => true
   | some h => decide (h.length ≤ 1024) &&
       h.all (fun c => decide (c ≤ 1114111) && !(decide (55296 ≤ c) && decide (c ≤ 57343)))) &&
  decide (-(9223372036854775808 : Int) ≤ maxSize) && decide (maxSize ≤ 9223372036854775808) &&
  decide (-(9223372036854775808 : Int) ≤ maxFields) && decide (maxFields ≤ 9223372036854775808)

/-- The environment: the recorded answers for which agreement with the library is claimed, read from the
    recorded parse rows and the recorded chunks alone. No recorded parse gives the content type
    multipart/form-data; the chunks, where recorded, are at most 64 and hold at most 65536 bytes in all. No theorem
    takes this as a hypothesis. -/
def envInScope (parse : List (List Nat × Parsed)) (body : Option (List (List UInt8))) : Bool :=
  parse.all (fun r => !(r.2.ctype == multipart)) &&
  (match body with
   | none => true
   | some b => decide (b.length ≤ 64) && decide (b.flatten.length ≤ 65536))

/-! ## The read: the program's loop against `joined` and against `Reads` -/

theorem joined_empty (rest : List (List UInt8)) : joined ([] :: rest) = [] := by
  simp [joined]

theorem joined_cons (c : List UInt8) (rest : List (List UInt8)) (hc : c ≠ []) :
    joined (c :: rest) = c ++ joined rest := by
  have : c.isEmpty = false := by cases c <;> simp_all
  simp [joined, this]

theorem joined_single (c : List UInt8) : joined [c] = c := by
  cases c <;> simp [joined]

/-- The read refuses exactly when the limit is not zero and below the length of the bytes joined so far followed
    by `joined`, and otherwise gives those bytes. -/
theorem readLoop_eq (m : Int) (cs : List (List UInt8)) (acc : List UInt8) :
    readLoop m cs acc =
      if m ≠ 0 ∧ m < ((acc ++ joined cs).length : Int) then none else some (acc ++ joined cs) := by
  induction cs generalizing acc with
  | nil => simp [readLoop, joined]
  | cons c rest ih =>
    by_cases hc : c = []
    · subst hc
      simp [readLoop, joined_empty]
    · have hce : c.isEmpty = false := by cases c <;> simp_all
      rw [joined_cons c rest hc]
      simp only [readLoop, hce, ih]
      by_cases h1 : m ≠ 0 ∧ m < ((acc ++ c).length : Int)
      · have h2 : m ≠ 0 ∧ m < ((acc ++ (c ++ joined rest)).length : Int) := by
          simp only [List.length_append] at h1 ⊢
          omega
        simp only [eq_true h1, eq_true h2, ite_true]
      · simp only [eq_false h1, ite_false, Bool.false_eq_true, List.append_assoc]

theorem readLoop_nil (m : Int) (cs : List (List UInt8)) :
    readLoop m cs [] = if m ≠ 0 ∧ m < ((joined cs).length : Int) then none else some (joined cs) := by
  simpa using readLoop_eq m cs []

theorem reads_det {m : Int} {cs : List (List UInt8)} {r : Option (List UInt8)} (h : Reads m cs r) :
    readLoop m cs [] = r := by
  induction h with
  | endPass h => simp_all [readLoop]
  | endFail h0 h => simp_all [readLoop]
  | emptyPass rest h => simp_all [readLoop]
  | emptyFail rest h0 h => simp_all [readLoop]
  | fail c rest hc h0 h =>
    rw [readLoop_nil, joined_cons c rest hc]
    have : m ≠ 0 ∧ m < ((c ++ joined rest).length : Int) := by
      simp only [List.length_append]
      omega
    simp only [eq_true this, ite_true]
  | last c hc h =>
    rw [readLoop_nil, joined_single]
    simp [h]
  | thenEmpty c rest hc h =>
    rw [readLoop_nil, joined_cons c _ hc, joined_empty]
    simp only [List.append_nil]
    simp [h]
  | goOn c d rest r hc h hd hr ih =>
    rw [← ih, readLoop_nil, readLoop_nil, joined_cons c _ hc, joined_cons d _ hd,
      joined_cons (c ++ d) _ (by simp [hc]), List.append_assoc]

theorem reads_cons (m : Int) (rest : List (List UInt8)) :
    ∀ c : List UInt8, c ≠ [] → Reads m (c :: rest) (readLoop m (c :: rest) []) := by
  induction rest with
  | nil =>
    intro c hc
    rw [readLoop_nil, joined_single]
    by_cases h : m ≠ 0 ∧ m < (c.length : Int)
    · simp only [eq_true h, ite_true]
      exact Reads.fail m c [] hc h.1 h.2
    · simp only [eq_false h, ite_false]
      exact Reads.last m c hc h
  | cons d rest ih =>
    intro c hc
    by_cases h : m ≠ 0 ∧ m < (c.length : Int)
    · have : readLoop m (c :: d :: rest) [] = none := by
        rw [readLoop_nil, joined_cons c _ hc]
        have h2 : m ≠ 0 ∧ m < ((c ++ joined (d :: rest)).length : Int) := by
          simp only [List.length_append]
          omega
        simp only [eq_true h2, ite_true]
      rw [this]
      exact Reads.fail m c _ hc h.1 h.2
    · by_cases hd : d = []
      · subst hd
        have : readLoop m (c :: [] :: rest) [] = some c := by
          rw [readLoop_nil, joined_cons c _ hc, joined_empty]
          simp only [List.append_nil]
          simp [h]
        rw [this]
        exact Reads.thenEmpty m c rest hc h
      · have hcd : c ++ d ≠ [] := by simp [hc]
        have : readLoop m (c :: d :: rest) [] = readLoop m ((c ++ d) :: rest) [] := by
          rw [readLoop_nil, readLoop_nil, joined_cons c _ hc, joined_cons d _ hd, joined_cons (c ++ d) _ hcd,
            List.append_assoc]
        rw [this]
        exact Reads.goOn m c d rest _ hc h hd (ih (c ++ d) hcd)

theorem reads_ex (m : Int) (cs : List (List UInt8)) : Reads m cs (readLoop m cs []) := by
  cases cs with
  | nil =>
    by_cases h : m ≠ 0 ∧ m < 0
    · have : readLoop m [] [] = none := by simp [readLoop, h]
      rw [this]
      exact Reads.endFail m h.1 h.2
    · have : readLoop m [] [] = some [] := by simp only [readLoop]; simp [h]
      rw [this]
      exact Reads.endPass m h
  | cons c rest =>
    by_cases hc : c = []
    · subst hc
      by_cases h : m ≠ 0 ∧ m < 0
      · have : readLoop m ([] :: rest) [] = none := by simp [readLoop, h]
        rw [this]
        exact Reads.emptyFail m rest h.1 h.2
      · have : readLoop m ([] :: rest) [] = some [] := by simp only [readLoop]; simp [h]
        rw [this]
        exact Reads.emptyPass m rest h
    · exact reads_cons m rest c hc

/-- `Reads` and the program's loop agree. -/
theorem reads_iff (m : Int) (cs : List (List UInt8)) (r : Option (List UInt8)) :
    Reads m cs r ↔ readLoop m cs [] = r :=
  ⟨reads_det, fun h => h ▸ reads_ex m cs⟩

/-! ## The strip: the program's `rstrip` against `Strips` -/

theorem isStripped_iff (b : UInt8) : isStripped b = true ↔ b ∈ strippedBytes := by
  simp only [isStripped, strippedBytes, Bool.or_eq_true, beq_iff_eq, List.mem_cons, List.not_mem_nil, or_false]
  constructor
  · intro h
    rcases h with ((((h | h) | h) | h) | h) | h <;> simp [h]
  · intro h
    rcases h with h | h | h | h | h | h <;> simp [h]

theorem dropRev_of (t l : List UInt8) (ht : ∀ b ∈ t, b ∈ strippedBytes)
    (hl : l = [] ∨ ∃ x r, l = x :: r ∧ x ∉ strippedBytes) : dropRev (t ++ l) = l := by
  induction t with
  | nil =>
    rcases hl with hl | ⟨x, r, hl, hx⟩
    · subst hl
      rfl
    · subst hl
      have : isStripped x = false := by
        cases hh : isStripped x
        · rfl
        · exact absurd ((isStripped_iff x).1 hh) hx
      simp [dropRev, this]
  | cons b t ih =>
    have hb : isStripped b = true := (isStripped_iff b).2 (ht b (by simp))
    simp only [List.cons_append, dropRev, hb, ite_true]
    exact ih (fun x hx => ht x (by simp [hx]))

theorem dropRev_split (l : List UInt8) :
    ∃ t, l = t ++ dropRev l ∧ (∀ b ∈ t, b ∈ strippedBytes) ∧
      (dropRev l = [] ∨ ∃ x r, dropRev l = x :: r ∧ x ∉ strippedBytes) := by
  induction l with
  | nil => exact ⟨[], rfl, by simp, Or.inl rfl⟩
  | cons b r ih =>
    cases hb : isStripped b
    · refine ⟨[], ?_, by simp, Or.inr ⟨b, r, ?_, ?_⟩⟩
      · simp [dropRev, hb]
      · simp [dropRev, hb]
      · intro hm
        have := (isStripped_iff b).2 hm
        simp [hb] at this
    · obtain ⟨t, ht1, ht2, ht3⟩ := ih
      have hd : dropRev (b :: r) = dropRev r := by simp [dropRev, hb]
      refine ⟨b :: t, ?_, ?_, ?_⟩
      · rw [hd]
        simp only [List.cons_append]
        rw [← ht1]
      · intro x hx
        simp only [List.mem_cons] at hx
        rcases hx with hx | hx
        · subst hx
          exact (isStripped_iff x).1 hb
        · exact ht2 x hx
      · rw [hd]
        exact ht3

/-- `Strips` and the program's `rstrip` agree. -/
theorem strips_iff (body q : List UInt8) : Strips body q ↔ q = rstrip body := by
  constructor
  · intro h
    cases h with
    | mk q t ht hq =>
      unfold rstrip
      rw [List.reverse_append]
      have hq' : q.reverse = [] ∨ ∃ x r, q.reverse = x :: r ∧ x ∉ strippedBytes := by
        rcases hq with hq | ⟨p, x, hq, hx⟩
        · subst hq
          exact Or.inl rfl
        · subst hq
          exact Or.inr ⟨x, p.reverse, by simp, hx⟩
      rw [dropRev_of t.reverse q.reverse (fun b hb => ht b (List.mem_reverse.1 hb)) hq', List.reverse_reverse]
  · intro h
    subst h
    obtain ⟨t, ht1, ht2, ht3⟩ := dropRev_split body.reverse
    have hb : rstrip body ++ t.reverse = body := by
      unfold rstrip
      rw [← List.reverse_append, ← ht1, List.reverse_reverse]
    have hq : rstrip body = [] ∨ ∃ p x, rstrip body = p ++ [x] ∧ x ∉ strippedBytes := by
      unfold rstrip
      rcases ht3 with h3 | ⟨x, r, h3, hx⟩
      · rw [h3]
        exact Or.inl rfl
      · rw [h3]
        exact Or.inr ⟨r.reverse, x, by simp, hx⟩
    have key := Strips.mk (rstrip body) t.reverse (fun b hb' => ht2 b (List.mem_reverse.1 hb')) hq
    rw [hb] at key
    exact key

/-! ## The program over absent answers: soundness and totality -/

theorem parsedAsked_sound (Q : Asks) (P : Params) (header : Option (List Nat)) (pc : Parsed) (hA : Agrees Q P)
    (h : parsedAsked Q.parse header = some pc) : parsedOf P.parse header = pc := by
  cases header with
  | none => simpa [parsedAsked, parsedOf] using h
  | some hv => exact hA.1 hv pc h

theorem afterReadAsked_sound (Q : Asks) (P : Params) (charset : Option (List Nat)) (maxSize maxFields : Int)
    (r : Option (List UInt8)) (o : Outcome) (hA : Agrees Q P)
    (h : afterReadAsked Q charset maxSize maxFields r = some o) : afterRead P charset maxSize maxFields r = o := by
  cases r with
  | none => simpa [afterReadAsked, afterRead] using h
  | some d =>
    by_cases hd : d.isEmpty = true
    · simp only [afterReadAsked, hd, ite_true] at h
      simp only [afterRead, hd, ite_true]
      simpa using h
    · simp only [afterReadAsked, hd, Bool.false_eq_true, ite_false] at h
      simp only [afterRead, hd, Bool.false_eq_true, ite_false]
      split at h
      · simp at h
      · next hq =>
        rw [hA.2.2.1 _ _ _ hq]
        simpa using h
      · next s hq =>
        rw [hA.2.2.1 _ _ _ hq]
        simp only
        split at h
        · simp at h
        · next a hp =>
          rw [hA.2.2.2 _ _ _ _ hp]
          simpa using h

theorem afterParseAsked_sound (Q : Asks) (P : Params) (pc : Parsed) (maxSize maxFields : Int) (o : Outcome)
    (hA : Agrees Q P) (h : afterParseAsked Q pc maxSize maxFields = some o) :
    afterParse P pc maxSize maxFields = o := by
  unfold afterParseAsked at h
  unfold afterParse
  split
  · next h1 =>
    simp only [h1] at h
    simpa using h
  · next h1 =>
    simp only [h1, ite_false] at h
    split
    · next h2 =>
      simp only [h2, ite_true] at h
      simpa using h
    · next h2 =>
      simp only [h2, ite_false] at h
      split at h
      · simp at h
      · next b hb =>
        rw [hA.2.1 b hb]
        exact afterReadAsked_sound Q P _ _ _ _ o hA h

theorem postAsked_sound (P : Params) (Q : Asks) (method : List Nat) (header : Option (List Nat))
    (maxSize maxFields : Int) (o : Outcome) (h : postAsked Q method header maxSize maxFields = some o)
    (hA : Agrees Q P) : post P method header maxSize maxFields = o := by
  unfold postAsked at h
  unfold post
  split
  · next hm =>
    simp only [hm, ite_true] at h
    split at h
    · simp at h
    · next pc hpc =>
      rw [parsedAsked_sound Q P header pc hA hpc]
      exact afterParseAsked_sound Q P pc _ _ o hA h
  · next hm =>
    simp only [hm] at h
    simpa using h

theorem afterReadAsked_total (P : Params) (charset : Option (List Nat)) (maxSize maxFields : Int)
    (r : Option (List UInt8)) :
    afterReadAsked P.asks charset maxSize maxFields r = some (afterRead P charset maxSize maxFields r) := by
  cases r with
  | none => rfl
  | some d =>
    by_cases hd : d.isEmpty = true
    · simp only [afterReadAsked, afterRead, hd, ite_true]
    · simp only [afterReadAsked, afterRead, hd, Bool.false_eq_true, ite_false, Params.asks]
      cases P.decode (rstrip d) (charsetOf charset) with
      | raised => rfl
      | text s => rfl

theorem postAsked_total (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int) :
    postAsked P.asks method header maxSize maxFields = some (post P method header maxSize maxFields) := by
  unfold postAsked post
  split
  · have hp : parsedAsked P.asks.parse header = some (parsedOf P.parse header) := by
      cases header <;> rfl
    rw [hp]
    simp only
    unfold afterParseAsked afterParse
    split
    · rfl
    · split
      · rfl
      · exact afterReadAsked_total P _ _ _ _
  · rfl

/-! ## The entry point -/

-- a helper for postRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    unfold ask at h
    split at h
    · next hk =>
      subst hk
      simp only [Option.some.injEq] at h
      subst h
      exact List.mem_cons_self
    · exact List.mem_cons_of_mem _ (ih h)

theorem postRun_sound (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int)
    (parse : List (List Nat × Parsed)) (body : Option (List (List UInt8)))
    (decode : List ((List UInt8 × List Nat) × Decoded))
    (pairs : List ((List Nat × Option Int × List Nat) × Pairs)) (o : Outcome)
    (h : postRun method header maxSize maxFields parse body decode pairs = some o)
    (hC : Covers parse body decode pairs P) : post P method header maxSize maxFields = o := by
  refine postAsked_sound P _ method header maxSize maxFields o h ?_
  obtain ⟨h1, h2, h3, h4⟩ := hC
  refine ⟨?_, ?_, ?_, ?_⟩
  · intro hv a ha
    exact h1 hv a (ask_mem parse hv a ha)
  · exact h2
  · intro b c a ha
    exact h3 b c a (ask_mem decode (b, c) a ha)
  · intro q m e a ha
    exact h4 q m e a (ask_mem pairs (q, m, e) a ha)

/-! ## The join -/

theorem contains_iff (m : List Nat) : postMethods.contains m = true ↔ m ∈ postMethods := by
  simp

theorem multipart_ne_nil : multipart ≠ [] := by
  simp [multipart]

theorem multipart_ne_urlencoded : multipart ≠ urlencoded := by
  simp [multipart, urlencoded]

theorem charset_iff (c : Option (List Nat)) (cs : List Nat) : CharsetUsed c cs ↔ cs = charsetOf c := by
  constructor
  · intro h
    cases h with
    | given _ hc =>
      cases cs with
      | nil => exact absurd rfl hc
      | cons x r => rfl
    | absent => rfl
    | empty => rfl
  · intro h
    subst h
    cases c with
    | none => exact CharsetUsed.absent
    | some c =>
      cases c with
      | nil => exact CharsetUsed.empty
      | cons x r => exact CharsetUsed.given (x :: r) (by simp)

theorem maxArg_iff (n : Int) (mf : Option Int) :
    ((0 < n ∧ mf = some n) ∨ (n ≤ 0 ∧ mf = none)) ↔ mf = maxArg n := by
  unfold maxArg
  split
  · next h =>
    constructor
    · intro hh
      rcases hh with ⟨_, hh⟩ | ⟨hh, _⟩
      · exact hh
      · omega
    · intro hh
      exact Or.inl ⟨h, hh⟩
  · next h =>
    constructor
    · intro hh
      rcases hh with ⟨hh, _⟩ | ⟨_, hh⟩
      · exact absurd hh h
      · exact hh
    · intro hh
      exact Or.inr ⟨by omega, hh⟩

theorem post_pass (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int)
    (hm : postMethods.contains method = true)
    (ht : (parsedOf P.parse header).ctype = [] ∨ (parsedOf P.parse header).ctype = urlencoded) :
    post P method header maxSize maxFields =
      afterRead P (parsedOf P.parse header).charset maxSize maxFields (readLoop maxSize P.body []) := by
  have h3 : (parsedOf P.parse header).ctype ≠ multipart := by
    intro h
    rcases ht with ht | ht
    · exact multipart_ne_nil (h ▸ ht)
    · exact multipart_ne_urlencoded (h ▸ ht)
  have h4 : (parsedOf P.parse header).ctype = [] ∨ (parsedOf P.parse header).ctype = urlencoded ∨
      (parsedOf P.parse header).ctype = multipart := by
    rcases ht with ht | ht
    · exact Or.inl ht
    · exact Or.inr (Or.inl ht)
  unfold post afterParse
  simp only [hm, ite_true]
  split
  · next h => exact absurd h4 h
  · rfl

theorem afterRead_raised (P : Params) (charset : Option (List Nat)) (maxSize maxFields : Int) (d : List UInt8)
    (hd : d ≠ []) (h : P.decode (rstrip d) (charsetOf charset) = .raised) :
    afterRead P charset maxSize maxFields (some d) = .decodeRaised := by
  have : d.isEmpty = false := by cases d <;> simp_all
  simp only [afterRead, this, Bool.false_eq_true, ite_false, h]

theorem afterRead_text (P : Params) (charset : Option (List Nat)) (maxSize maxFields : Int) (d : List UInt8)
    (s : List Nat) (hd : d ≠ []) (h : P.decode (rstrip d) (charsetOf charset) = .text s) :
    afterRead P charset maxSize maxFields (some d) =
      afterPairs maxFields (P.pairs s (maxArg maxFields) (charsetOf charset)) := by
  have : d.isEmpty = false := by cases d <;> simp_all
  simp only [afterRead, this, Bool.false_eq_true, ite_false, h]

/-- The program's outcome satisfies the Prop. -/
theorem post_posts (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int) :
    Posts P method header maxSize maxFields (post P method header maxSize maxFields) := by
  cases hc : postMethods.contains method
  · have hn : method ∉ postMethods := by
      intro hm
      rw [(contains_iff method).2 hm] at hc
      cases hc
    have : post P method header maxSize maxFields = .returned [] := by simp [post, hn]
    rw [this]
    exact Posts.nonPost hn
  · have hm := (contains_iff method).1 hc
    by_cases h3 : (parsedOf P.parse header).ctype = multipart
    · have : post P method header maxSize maxFields = .multipartNotStated := by
        simp [post, afterParse, hm, h3, multipart_ne_nil, multipart_ne_urlencoded]
      rw [this]
      exact Posts.multipartBranch hm h3
    by_cases ht : (parsedOf P.parse header).ctype = [] ∨ (parsedOf P.parse header).ctype = urlencoded
    · rw [post_pass P method header maxSize maxFields hc ht]
      have hR := reads_ex maxSize P.body
      generalize readLoop maxSize P.body [] = r at hR ⊢
      cases r with
      | none => exact Posts.tooLarge hm ht hR
      | some d =>
        by_cases hd : d = []
        · subst hd
          exact Posts.emptyBody hm ht hR
        have hs : Strips d (rstrip d) := (strips_iff _ _).2 rfl
        have hcs := (charset_iff (parsedOf P.parse header).charset _).2 rfl
        cases hdec : P.decode (rstrip d) (charsetOf (parsedOf P.parse header).charset) with
        | raised =>
          rw [afterRead_raised P _ maxSize maxFields d hd hdec]
          exact Posts.decodeRaised hm ht d _ _ hR hd hs hcs hdec
        | text s =>
          rw [afterRead_text P _ maxSize maxFields d s hd hdec]
          have hmf := (maxArg_iff maxFields (maxArg maxFields)).2 rfl
          cases hp : P.pairs s (maxArg maxFields) (charsetOf (parsedOf P.parse header).charset) with
          | pairs l => exact Posts.returned hm ht d _ _ s _ l hR hd hs hcs hdec hmf hp
          | valueError => exact Posts.tooManyFields hm ht d _ _ s _ hR hd hs hcs hdec hmf hp
          | other => exact Posts.pairsRaised hm ht d _ _ s _ hR hd hs hcs hdec hmf hp
    · have h1 : (parsedOf P.parse header).ctype ≠ [] := fun h => ht (Or.inl h)
      have h2 : (parsedOf P.parse header).ctype ≠ urlencoded := fun h => ht (Or.inr h)
      have : post P method header maxSize maxFields = .returned [] := by
        simp [post, afterParse, hm, h1, h2, h3]
      rw [this]
      exact Posts.otherType hm h1 h2 h3

/-- An outcome the Prop allows is the program's. -/
theorem posts_post (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int)
    (o : Outcome) (h : Posts P method header maxSize maxFields o) : post P method header maxSize maxFields = o := by
  cases h with
  | nonPost hm =>
    simp [post, hm]
  | otherType hm h1 h2 h3 =>
    simp [post, afterParse, hm, h1, h2, h3]
  | multipartBranch hm h3 =>
    simp [post, afterParse, hm, h3, multipart_ne_nil, multipart_ne_urlencoded]
  | tooLarge hm ht hr =>
    rw [post_pass P method header maxSize maxFields ((contains_iff method).2 hm) ht, (reads_iff _ _ _).1 hr]
    rfl
  | emptyBody hm ht hr =>
    rw [post_pass P method header maxSize maxFields ((contains_iff method).2 hm) ht, (reads_iff _ _ _).1 hr]
    rfl
  | decodeRaised hm ht body query charset hr hne hs hc hd =>
    rw [post_pass P method header maxSize maxFields ((contains_iff method).2 hm) ht, (reads_iff _ _ _).1 hr]
    rw [(strips_iff _ _).1 hs, (charset_iff _ _).1 hc] at hd
    exact afterRead_raised P _ maxSize maxFields body hne hd
  | tooManyFields hm ht body query charset s mf hr hne hs hc hd hmf hp =>
    rw [post_pass P method header maxSize maxFields ((contains_iff method).2 hm) ht, (reads_iff _ _ _).1 hr]
    rw [(strips_iff _ _).1 hs, (charset_iff _ _).1 hc] at hd
    rw [(maxArg_iff _ _).1 hmf, (charset_iff _ _).1 hc] at hp
    rw [afterRead_text P _ maxSize maxFields body s hne hd, hp]
    rfl
  | pairsRaised hm ht body query charset s mf hr hne hs hc hd hmf hp =>
    rw [post_pass P method header maxSize maxFields ((contains_iff method).2 hm) ht, (reads_iff _ _ _).1 hr]
    rw [(strips_iff _ _).1 hs, (charset_iff _ _).1 hc] at hd
    rw [(maxArg_iff _ _).1 hmf, (charset_iff _ _).1 hc] at hp
    rw [afterRead_text P _ maxSize maxFields body s hne hd, hp]
    rfl
  | returned hm ht body query charset s mf l hr hne hs hc hd hmf hp =>
    rw [post_pass P method header maxSize maxFields ((contains_iff method).2 hm) ht, (reads_iff _ _ _).1 hr]
    rw [(strips_iff _ _).1 hs, (charset_iff _ _).1 hc] at hd
    rw [(maxArg_iff _ _).1 hmf, (charset_iff _ _).1 hc] at hp
    rw [afterRead_text P _ maxSize maxFields body s hne hd, hp]
    rfl

/-- The join: the program computes the Prop, for every input and every parameter. -/
theorem post_iff (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int)
    (o : Outcome) : post P method header maxSize maxFields = o ↔ Posts P method header maxSize maxFields o :=
  ⟨fun h => h ▸ post_posts P method header maxSize maxFields,
   fun h => posts_post P method header maxSize maxFields o h⟩

/-! ## The named theorems -/

theorem tooLarge_iff (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int)
    (m : Int) :
    post P method header maxSize maxFields = Outcome.tooLarge m ↔
    m = maxSize ∧ postMethods.contains method = true ∧
    ((parsedOf P.parse header).ctype = [] ∨ (parsedOf P.parse header).ctype = urlencoded) ∧
    maxSize ≠ 0 ∧ maxSize < ((joined P.body).length : Int) := by
  constructor
  · intro h
    have hp := (post_iff P method header maxSize maxFields _).1 h
    cases hp with
    | tooLarge hm ht hr =>
      have hl := (reads_iff _ _ _).1 hr
      rw [readLoop_nil] at hl
      by_cases hc : maxSize ≠ 0 ∧ maxSize < ((joined P.body).length : Int)
      · exact ⟨rfl, (contains_iff method).2 hm, ht, hc.1, hc.2⟩
      · simp only [eq_false hc, ite_false] at hl
        cases hl
  · intro ⟨hm, hc, ht, h0, hl⟩
    subst hm
    refine (post_iff P method header m maxFields _).2 (Posts.tooLarge ((contains_iff method).1 hc) ht ?_)
    refine (reads_iff _ _ _).2 ?_
    rw [readLoop_nil]
    simp only [eq_true (And.intro h0 hl), ite_true]

theorem nonPost_empty (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int)
    (h : postMethods.contains method = false) :
    post P method header maxSize maxFields = Outcome.returned [] := by
  unfold post
  simp only [h, Bool.false_eq_true, ite_false]

theorem unlimited (P : Params) (method : List Nat) (header : Option (List Nat)) (maxFields : Int) (m : Int) :
    post P method header 0 maxFields ≠ Outcome.tooLarge m := by
  intro h
  exact ((tooLarge_iff P method header 0 maxFields m).1 h).2.2.2.1 rfl

theorem joined_all (cs : List (List UInt8)) (h : ∀ c ∈ cs, c ≠ []) : joined cs = cs.flatten := by
  induction cs with
  | nil => rfl
  | cons c rest ih =>
    rw [joined_cons c rest (h c (by simp)), ih (fun x hx => h x (by simp [hx]))]
    simp

theorem chunking_irrelevant (P : Params) (method : List Nat) (header : Option (List Nat))
    (maxSize maxFields : Int) (h : ∀ c ∈ P.body, c ≠ []) :
    post P method header maxSize maxFields =
      post { P with body := [P.body.flatten] } method header maxSize maxFields := by
  have hr : readLoop maxSize P.body [] = readLoop maxSize [P.body.flatten] [] := by
    rw [readLoop_nil, readLoop_nil, joined_all P.body h, joined_single]
  unfold post afterParse
  rw [hr]
  rfl

theorem fields_message (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int)
    (m : Int) (h : post P method header maxSize maxFields = Outcome.tooManyFields m) : m = maxFields := by
  have hp := (post_iff P method header maxSize maxFields _).1 h
  cases hp
  rfl

-- stretch
theorem negative_limit (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int)
    (hm : postMethods.contains method = true)
    (hc : (parsedOf P.parse header).ctype = [] ∨ (parsedOf P.parse header).ctype = urlencoded)
    (hneg : maxSize < 0) : post P method header maxSize maxFields = Outcome.tooLarge maxSize :=
  (tooLarge_iff P method header maxSize maxFields maxSize).2 ⟨rfl, hm, hc, by omega, by omega⟩

end Assure.AiohttpPostUrlencoded
