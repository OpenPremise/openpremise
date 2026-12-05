/-
M-GO-OAUTH2-EXCHANGE-RESPONSE: golang.org/x/oauth2 v0.37.0, the outcome a caller of `(*Config).Exchange`
sees for each response to its exchange request, as the unexported `doTokenRoundTrip` decides it from the
response's status code, its Content-Type header and its body.

The given block (the input's kinds, the bytes a run sends, and the model's own statement of the three
standard-library steps) comes first. Then the relation `Exchanges`, written from the statement's clauses, the
program `exchange`, written from the source's control flow, the join `exchange_iff` with its helper lemmas, the
entry point, the named theorems, and last the domain's definitions `safeByte`, `namesDistinct`, `valuesSafe` and
`inDomain`. The node has no parameter: the entry point is `some` of the program.
-/

namespace Assure.GoOauth2ExchangeResponse

inductive Field where
  | access_token
  | token_type
  | refresh_token
  | error
  | error_description
  | error_uri
  deriving Repr, DecidableEq

/-- The member's name, as bytes. -/
def Field.name : Field → List Nat
  | Field.access_token => [97, 99, 99, 101, 115, 115, 95, 116, 111, 107, 101, 110]
  | Field.token_type => [116, 111, 107, 101, 110, 95, 116, 121, 112, 101]
  | Field.refresh_token => [114, 101, 102, 114, 101, 115, 104, 95, 116, 111, 107, 101, 110]
  | Field.error => [101, 114, 114, 111, 114]
  | Field.error_description => [101, 114, 114, 111, 114, 95, 100, 101, 115, 99, 114, 105, 112, 116, 105, 111, 110]
  | Field.error_uri => [101, 114, 114, 111, 114, 95, 117, 114, 105]

/-- The response's Content-Type header, by its exact text. -/
inductive ContentType where
  | absent                   -- no Content-Type header
  | applicationJson          -- application/json
  | applicationJsonCharset   -- application/json; charset=utf-8
  | formUrlencoded           -- application/x-www-form-urlencoded
  | textPlain                -- text/plain
  | textPlainCharset         -- text/plain; charset=utf-8
  | textHtml                 -- text/html
  deriving Repr, DecidableEq

def formType : List Nat :=
  [97, 112, 112, 108, 105, 99, 97, 116, 105, 111, 110, 47, 120, 45, 119, 119, 119, 45, 102, 111, 114, 109, 45,
   117, 114, 108, 101, 110, 99, 111, 100, 101, 100]
def plainType : List Nat := [116, 101, 120, 116, 47, 112, 108, 97, 105, 110]
def jsonType : List Nat := [97, 112, 112, 108, 105, 99, 97, 116, 105, 111, 110, 47, 106, 115, 111, 110]
def htmlType : List Nat := [116, 101, 120, 116, 47, 104, 116, 109, 108]
def charsetParam : List Nat := [59, 32, 99, 104, 97, 114, 115, 101, 116, 61, 117, 116, 102, 45, 56]

/-- The header's exact bytes, the value the run's response carries; none: the response has no such header. -/
def ContentType.header : ContentType → Option (List Nat)
  | ContentType.absent => none
  | ContentType.applicationJson => some jsonType
  | ContentType.applicationJsonCharset => some (jsonType ++ charsetParam)
  | ContentType.formUrlencoded => some formType
  | ContentType.textPlain => some plainType
  | ContentType.textPlainCharset => some (plainType ++ charsetParam)
  | ContentType.textHtml => some htmlType

/-- The media type that `mime.ParseMediaType` returns for each header text, its error ignored: the empty text for
    an absent header, and the type without its parameter otherwise. The model's own statement of that step. -/
def mediaType : ContentType → List Nat
  | ContentType.absent => []
  | ContentType.applicationJson => jsonType
  | ContentType.applicationJsonCharset => jsonType
  | ContentType.formUrlencoded => formType
  | ContentType.textPlain => plainType
  | ContentType.textPlainCharset => plainType
  | ContentType.textHtml => htmlType

/-- The response body, by its kind. -/
inductive Body where
  | json (members : List (Field × List Nat))  -- one JSON object, its members in this order, each value a string
  | query (pairs : List (Field × List Nat))   -- a query string, its pairs in this order
  | malformed                                 -- the three bytes of a percent sign and two letters z
  deriving Repr, DecidableEq

/-- The lists joined, with `sep` between each two. -/
def joinWith (sep : List Nat) : List (List Nat) → List Nat
  | [] => []
  | [x] => x
  | x :: y :: r => x ++ sep ++ joinWith sep (y :: r)

def jsonMember (p : Field × List Nat) : List Nat :=
  [34] ++ p.1.name ++ [34, 58, 34] ++ p.2 ++ [34]

def queryPair (p : Field × List Nat) : List Nat :=
  p.1.name ++ [61] ++ p.2

/-- The body's exact bytes, the bytes the run's response carries. -/
def Body.bytes : Body → List Nat
  | Body.json ms => [123] ++ joinWith [44] (ms.map jsonMember) ++ [125]
  | Body.query ps => joinWith [38] (ps.map queryPair)
  | Body.malformed => [37, 122, 122]

/-- The value of the first pair named f, the empty text where none is (`url.Values.Get`). -/
def firstValue (f : Field) : List (Field × List Nat) → List Nat
  | [] => []
  | (g, v) :: r => if g = f then v else firstValue f r

/-- The value of the last member named f, the empty text where none is (a later member overwrites). -/
def lastValue (f : Field) (ms : List (Field × List Nat)) : List Nat :=
  firstValue f ms.reverse

/-- What `url.ParseQuery` and then `vals.Get` give on a body of the domain, by its kind; none: the parse returned
    an error. The model's own statement of that step. A JSON body of the domain holds no equals sign, no
    ampersand, no semicolon and no percent sign, so it parses as one key with an empty value, which no member's
    name equals. -/
def parseQuery : Body → Option (Field → List Nat)
  | Body.query ps => some (fun f => firstValue f ps)
  | Body.json _ => some (fun _ => [])
  | Body.malformed => none

/-- What `json.Unmarshal` into `tokenJSON` gives on a body of the domain, by its kind; none: it returned an error.
    The model's own statement of that step. -/
def parseJson : Body → Option (Field → List Nat)
  | Body.json ms => some (fun f => lastValue f ms)
  | Body.query _ => none
  | Body.malformed => none

/-- Clause 1: the parser the media type selects returned the members v. -/
def ParsedAs (ct : ContentType) (b : Body) (v : Field → List Nat) : Prop :=
  ((mediaType ct = formType ∨ mediaType ct = plainType) ∧ parseQuery b = some v) ∨
  (¬ (mediaType ct = formType ∨ mediaType ct = plainType) ∧ parseJson b = some v)

inductive Outcome where
  | retrieveError (ErrorCode ErrorDescription ErrorURI : List Nat)  -- clauses 3, 5 and 7
  | cannotParseResponse                                             -- clause 4
  | cannotParseJson                                                 -- clause 6
  | missingAccess                                            -- clause 8
  | returned (AccessToken TokenType RefreshToken : List Nat)        -- clause 9
  deriving Repr, DecidableEq

/-! ## The relation, written from the statement's clauses -/

/-- The outcome of `conf.Exchange(ctx, code)` on a response of this status, header kind and body (clause 0).
    One case per exit of the round trip, in the order the function runs its tests; each case carries its own
    test and the passing of every earlier one. -/
inductive Exchanges (status : Nat) (ct : ContentType) (b : Body) : Outcome → Prop where
  /-- Clauses 1, 2 and 3: the query parse is selected and returns an error, and the status is a failure. -/
  | queryFailed
      (hsel : mediaType ct = formType ∨ mediaType ct = plainType)  -- clause 1
      (hp : parseQuery b = none)                                     -- clause 3
      (hs : status < 200 ∨ 299 < status) :                           -- clause 2
      Exchanges status ct b (Outcome.retrieveError [] [] [])
  /-- Clauses 1, 2 and 4: the query parse is selected and returns an error, and the status is no failure. -/
  | cannotParseResponse
      (hsel : mediaType ct = formType ∨ mediaType ct = plainType)  -- clause 1
      (hp : parseQuery b = none)                                     -- clause 4
      (hs : 200 ≤ status ∧ status ≤ 299) :                           -- clause 2
      Exchanges status ct b Outcome.cannotParseResponse
  /-- Clauses 1, 2 and 5: the JSON parse is selected and returns an error, and the status is a failure. -/
  | jsonFailed
      (hsel : ¬ (mediaType ct = formType ∨ mediaType ct = plainType))  -- clause 1
      (hp : parseJson b = none)                                          -- clause 5
      (hs : status < 200 ∨ 299 < status) :                               -- clause 2
      Exchanges status ct b (Outcome.retrieveError [] [] [])
  /-- Clauses 1, 2 and 6: the JSON parse is selected and returns an error, and the status is no failure. -/
  | cannotParseJson
      (hsel : ¬ (mediaType ct = formType ∨ mediaType ct = plainType))  -- clause 1
      (hp : parseJson b = none)                                          -- clause 6
      (hs : 200 ≤ status ∧ status ≤ 299) :                               -- clause 2
      Exchanges status ct b Outcome.cannotParseJson
  /-- Clauses 1, 2 and 7: the selected parse returned the members v, and the status is a failure or the
      `error` member is not empty: the three error members are returned in a `RetrieveError`. -/
  | refused (v : Field → List Nat)
      (hP : ParsedAs ct b v)                                          -- clause 1
      (hr : (status < 200 ∨ 299 < status) ∨ v Field.error ≠ []) :     -- clauses 2 and 7
      Exchanges status ct b
        (Outcome.retrieveError (v Field.error) (v Field.error_description) (v Field.error_uri))
  /-- Clauses 1, 2, 7 and 8: a parse, no failure status, an empty `error` member, an empty `access_token`. -/
  | missingAccess (v : Field → List Nat)
      (hP : ParsedAs ct b v)                    -- clause 1
      (hs : 200 ≤ status ∧ status ≤ 299)        -- clause 2
      (he : v Field.error = [])                 -- clause 7
      (ha : v Field.access_token = []) :        -- clause 8
      Exchanges status ct b Outcome.missingAccess
  /-- Clauses 1, 2, 7, 8 and 9: a parse, no failure status, an empty `error` member and a non-empty
      `access_token`: the token's three members are returned. -/
  | returned (v : Field → List Nat)
      (hP : ParsedAs ct b v)                    -- clause 1
      (hs : 200 ≤ status ∧ status ≤ 299)        -- clause 2
      (he : v Field.error = [])                 -- clause 7
      (ha : v Field.access_token ≠ []) :        -- clauses 8 and 9
      Exchanges status ct b
        (Outcome.returned (v Field.access_token) (v Field.token_type) (v Field.refresh_token))

/-! ## The program, written from the source's control flow (`internal/token.go`, lines 269-332) -/

/-- Line 269: the failure status test. -/
def failureStatus (status : Nat) : Bool :=
  decide (status < 200) || decide (299 < status)

/-- Lines 326-332, after the switch: the refusal, the `access_token` test and the return, reading the members
    the parse filled in (288-296 on the query branch, 310-320 on the JSON branch). The `refresh_token` fill at
    `RetrieveToken` 250-254 reads the request's form, which holds no such name, so it leaves the member as is. -/
def afterParse (failure : Bool) (v : Field → List Nat) : Outcome :=
  if failure || decide (v Field.error ≠ []) then
    Outcome.retrieveError (v Field.error) (v Field.error_description) (v Field.error_uri)
  else if decide (v Field.access_token = []) then
    Outcome.missingAccess
  else
    Outcome.returned (v Field.access_token) (v Field.token_type) (v Field.refresh_token)

/-- The round trip's decision: the status test once (269), the media-type switch (277-279, 302), on each branch
    the parse and its failure exit by status (281-287, 303-309), then the steps after the switch. -/
def exchange (status : Nat) (ct : ContentType) (b : Body) : Outcome :=
  let failure := failureStatus status
  if decide (mediaType ct = formType) || decide (mediaType ct = plainType) then
    match parseQuery b with
    | none => if failure then Outcome.retrieveError [] [] [] else Outcome.cannotParseResponse
    | some v => afterParse failure v
  else
    match parseJson b with
    | none => if failure then Outcome.retrieveError [] [] [] else Outcome.cannotParseJson
    | some v => afterParse failure v

variable (status : Nat) (ct : ContentType) (b : Body)

/-! ## The join -/

theorem failureStatus_true_iff : failureStatus status = true ↔ (status < 200 ∨ 299 < status) := by
  simp [failureStatus]

theorem failureStatus_false_iff : failureStatus status = false ↔ (200 ≤ status ∧ status ≤ 299) := by
  simp [failureStatus]

theorem select_true_iff :
    (decide (mediaType ct = formType) || decide (mediaType ct = plainType)) = true ↔
      (mediaType ct = formType ∨ mediaType ct = plainType) := by
  simp

theorem select_false_iff :
    (decide (mediaType ct = formType) || decide (mediaType ct = plainType)) = false ↔
      ¬ (mediaType ct = formType ∨ mediaType ct = plainType) := by
  simp

/-- After a parse that returned v, the program is the steps after the switch. -/
theorem exchange_parsed (v : Field → List Nat) (hP : ParsedAs ct b v) :
    exchange status ct b = afterParse (failureStatus status) v := by
  rcases hP with ⟨hs, hp⟩ | ⟨hs, hp⟩
  · have hsel := (select_true_iff ct).mpr hs
    simp only [exchange, hsel, ite_true, hp]
  · have hsel := (select_false_iff ct).mpr hs
    simp only [exchange, hsel, Bool.false_eq_true, ite_false, hp]

theorem afterParse_spec (v : Field → List Nat) (hP : ParsedAs ct b v) :
    Exchanges status ct b (afterParse (failureStatus status) v) := by
  cases hf : failureStatus status
  · have hs := (failureStatus_false_iff status).mp hf
    by_cases he : v Field.error = []
    · by_cases ha : v Field.access_token = []
      · have h : afterParse false v = Outcome.missingAccess := by simp [afterParse, he, ha]
        rw [h]
        exact Exchanges.missingAccess v hP hs he ha
      · have h : afterParse false v =
            Outcome.returned (v Field.access_token) (v Field.token_type) (v Field.refresh_token) := by
          simp [afterParse, he, ha]
        rw [h]
        exact Exchanges.returned v hP hs he ha
    · have h : afterParse false v =
          Outcome.retrieveError (v Field.error) (v Field.error_description) (v Field.error_uri) := by
        simp [afterParse, he]
      rw [h]
      exact Exchanges.refused v hP (Or.inr he)
  · have hs := (failureStatus_true_iff status).mp hf
    have h : afterParse true v =
        Outcome.retrieveError (v Field.error) (v Field.error_description) (v Field.error_uri) := by
      simp [afterParse]
    rw [h]
    exact Exchanges.refused v hP (Or.inl hs)

/-- The program's outcome satisfies the relation. -/
theorem exchange_spec : Exchanges status ct b (exchange status ct b) := by
  cases hsel : (decide (mediaType ct = formType) || decide (mediaType ct = plainType))
  · have hs := (select_false_iff ct).mp hsel
    cases hp : parseJson b with
    | none =>
      cases hf : failureStatus status
      · have h : exchange status ct b = Outcome.cannotParseJson := by
          simp only [exchange, hsel, Bool.false_eq_true, ite_false, hp, hf]
        rw [h]
        exact Exchanges.cannotParseJson hs hp ((failureStatus_false_iff status).mp hf)
      · have h : exchange status ct b = Outcome.retrieveError [] [] [] := by
          simp only [exchange, hsel, Bool.false_eq_true, ite_false, hp, hf, ite_true]
        rw [h]
        exact Exchanges.jsonFailed hs hp ((failureStatus_true_iff status).mp hf)
    | some v =>
      have hP : ParsedAs ct b v := Or.inr ⟨hs, hp⟩
      rw [exchange_parsed status ct b v hP]
      exact afterParse_spec status ct b v hP
  · have hs := (select_true_iff ct).mp hsel
    cases hp : parseQuery b with
    | none =>
      cases hf : failureStatus status
      · have h : exchange status ct b = Outcome.cannotParseResponse := by
          simp only [exchange, hsel, ite_true, hp, hf, Bool.false_eq_true, ite_false]
        rw [h]
        exact Exchanges.cannotParseResponse hs hp ((failureStatus_false_iff status).mp hf)
      · have h : exchange status ct b = Outcome.retrieveError [] [] [] := by
          simp only [exchange, hsel, ite_true, hp, hf]
        rw [h]
        exact Exchanges.queryFailed hs hp ((failureStatus_true_iff status).mp hf)
    | some v =>
      have hP : ParsedAs ct b v := Or.inl ⟨hs, hp⟩
      rw [exchange_parsed status ct b v hP]
      exact afterParse_spec status ct b v hP

/-- The relation's outcome is the program's. -/
theorem exchange_of_Exchanges (o : Outcome) (h : Exchanges status ct b o) : exchange status ct b = o := by
  cases h with
  | queryFailed hsel hp hs =>
    have h1 := (select_true_iff ct).mpr hsel
    have h2 := (failureStatus_true_iff status).mpr hs
    simp only [exchange, h1, ite_true, hp, h2]
  | cannotParseResponse hsel hp hs =>
    have h1 := (select_true_iff ct).mpr hsel
    have h2 := (failureStatus_false_iff status).mpr hs
    simp only [exchange, h1, ite_true, hp, h2, Bool.false_eq_true, ite_false]
  | jsonFailed hsel hp hs =>
    have h1 := (select_false_iff ct).mpr hsel
    have h2 := (failureStatus_true_iff status).mpr hs
    simp only [exchange, h1, Bool.false_eq_true, ite_false, hp, h2, ite_true]
  | cannotParseJson hsel hp hs =>
    have h1 := (select_false_iff ct).mpr hsel
    have h2 := (failureStatus_false_iff status).mpr hs
    simp only [exchange, h1, Bool.false_eq_true, ite_false, hp, h2]
  | refused v hP hr =>
    rw [exchange_parsed status ct b v hP]
    rcases hr with hs | he
    · have h2 := (failureStatus_true_iff status).mpr hs
      simp [afterParse, h2]
    · simp [afterParse, he]
  | missingAccess v hP hs he ha =>
    rw [exchange_parsed status ct b v hP]
    have h2 := (failureStatus_false_iff status).mpr hs
    simp [afterParse, h2, he, ha]
  | returned v hP hs he ha =>
    rw [exchange_parsed status ct b v hP]
    have h2 := (failureStatus_false_iff status).mpr hs
    simp [afterParse, h2, he, ha]

/-- The join: the program computes the relation, on every status, header kind and body. -/
theorem exchange_iff (o : Outcome) : exchange status ct b = o ↔ Exchanges status ct b o := by
  constructor
  · intro h
    rw [← h]
    exact exchange_spec status ct b
  · exact exchange_of_Exchanges status ct b o

/-! ## The entry point -/

/-- The one entry point: the node has no parameter, so it is `some` of the program. -/
def exchangeRun (status : Nat) (ct : ContentType) (b : Body) : Option Outcome :=
  some (exchange status ct b)

theorem exchangeRun_sound (o : Outcome) (h : exchangeRun status ct b = some o) :
    exchange status ct b = o :=
  Option.some.inj h

/-! ## The theorems the unit names -/

/-- A `Token` is returned exactly when the status is in 200-299, the selected parse succeeds, the `error`
    member is empty and the `access_token` member is not. -/
theorem returned_iff (a t r : List Nat) :
    exchange status ct b = Outcome.returned a t r ↔
    200 ≤ status ∧ status ≤ 299 ∧
    ∃ v, ParsedAs ct b v ∧ v Field.error = [] ∧ v Field.access_token = a ∧ a ≠ [] ∧
      v Field.token_type = t ∧ v Field.refresh_token = r := by
  rw [exchange_iff]
  constructor
  · intro h
    cases h with
    | returned v hP hs he ha => exact ⟨hs.1, hs.2, v, hP, he, rfl, ha, rfl, rfl⟩
  · rintro ⟨h1, h2, v, hP, he, rfl, hne, rfl, rfl⟩
    exact Exchanges.returned v hP ⟨h1, h2⟩ he hne

/-- A failure status always ends in a `RetrieveError`, whatever the header and the body. -/
theorem failing_refused (h : status < 200 ∨ 299 < status) :
    ∃ c d u, exchange status ct b = Outcome.retrieveError c d u := by
  have hE := exchange_spec status ct b
  generalize exchange status ct b = o at hE ⊢
  cases hE with
  | queryFailed => exact ⟨[], [], [], rfl⟩
  | cannotParseResponse _ _ hs => omega
  | jsonFailed => exact ⟨[], [], [], rfl⟩
  | cannotParseJson _ _ hs => omega
  | refused v => exact ⟨_, _, _, rfl⟩
  | missingAccess _ _ hs => omega
  | returned _ _ hs => omega

/-- A parsed body with a non-empty `error` member ends in a `RetrieveError` carrying its three error members,
    whatever the status. -/
theorem errorField_refused (v : Field → List Nat) (hP : ParsedAs ct b v) (he : v Field.error ≠ []) :
    exchange status ct b =
      Outcome.retrieveError (v Field.error) (v Field.error_description) (v Field.error_uri) := by
  rw [exchange_parsed status ct b v hP]
  simp [afterParse, he]

/-- A JSON body under a header whose media type selects the query parse, with a 2xx status, ends in the
    missing `access_token` error. -/
theorem plainHeader_jsonBody (ms : List (Field × List Nat))
    (hq : mediaType ct = formType ∨ mediaType ct = plainType) (h1 : 200 ≤ status) (h2 : status ≤ 299) :
    exchange status ct (Body.json ms) = Outcome.missingAccess := by
  have hP : ParsedAs ct (Body.json ms) (fun _ => []) := Or.inl ⟨hq, rfl⟩
  rw [exchange_parsed status ct (Body.json ms) _ hP]
  have hf := (failureStatus_false_iff status).mpr ⟨h1, h2⟩
  simp [afterParse, hf]

/-! ## The domain -/

/-- A byte the domain lets a value hold: an ASCII letter or digit, a hyphen, a full stop, a low line or a tilde. -/
def safeByte (n : Nat) : Bool :=
  (decide (48 ≤ n) && decide (n ≤ 57)) || (decide (65 ≤ n) && decide (n ≤ 90)) ||
  (decide (97 ≤ n) && decide (n ≤ 122)) || n == 45 || n == 46 || n == 95 || n == 126

/-- No member's name is given twice. -/
def namesDistinct : List (Field × List Nat) → Bool
  | [] => true
  | (f, _) :: r => r.all (fun p => p.1 != f) && namesDistinct r

/-- Every value is at most 256 bytes long and holds only bytes `safeByte` lets through. -/
def valuesSafe (ps : List (Field × List Nat)) : Bool :=
  ps.all (fun p => decide (p.2.length ≤ 256) && p.2.all safeByte)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The status lies between 100 and 599 and is none of 301, 302, 303, 307 and 308; a
    body's members are named once each, and each value is at most 256 bytes of ASCII letters, digits, hyphen, full
    stop, low line and tilde. The Content-Type header is not read: no value of it is excluded. -/
def inDomain (status : Nat) (b : Body) : Bool :=
  decide (100 ≤ status) && decide (status ≤ 599) && !([301, 302, 303, 307, 308].contains status) &&
  (match b with
   | Body.json ms => namesDistinct ms && valuesSafe ms
   | Body.query ps => namesDistinct ps && valuesSafe ps
   | Body.malformed => true)

end Assure.GoOauth2ExchangeResponse
