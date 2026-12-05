/-
M-STARLETTE-SESSION-LOAD: the request side of Starlette's `SessionMiddleware` at releases 1.10.0 and 1.3.1.

Which session an incoming request carries (the value the middleware stores under the scope's `session` key) and the
flag `initial_session_was_empty` the response side reads, for a scope of another type, a cookie lookup that raises,
an absent session cookie, a cookie the signer accepts and a cookie it refuses. The statement, its clauses and the
cited lines of `starlette/middleware/sessions.py`, `starlette/requests.py` and `starlette/datastructures.py` are in
premises/nodes/M-STARLETTE-SESSION-LOAD/CITATION.json; line numbers below are the 1.10.0 lines, then the 1.3.1 lines
in brackets.

Four calls are delegated and are parameters of the model: the timestamp signer's `unsign` (line 53 [50]), then
`b64decode`, `json.loads` and the session class's constructor (line 54 [51], evaluated in that order). The session
class called with no argument (lines 57 and 59 [54 and 56]) is the parameter `empty`. The model is generic in the age
limit `A`, the parsed JSON value `J` and the session `S`, and puts no class constraint on any of them.

`Loads` is the Prop, a relation of equations written from the statement's clauses. `load` is the program, nested
matches written from lines 43-59 [40-56] in source order. `load_iff` joins them for every input.
-/

namespace Assure.StarletteSessionLoad

/-- The scope's type, as the test at line 43 [40] tells it apart. -/
inductive ScopeType where
  | http | websocket | other
  deriving Repr, DecidableEq

/-- What lines 47 to 51 [44 to 48] yield for the scope. -/
inductive Lookup where
  | raised                        -- an exception left those lines
  | absent                        -- no cookie under the session cookie's name
  | present (data : List UInt8)   -- the bytes line 51 [48] makes of the cookie's string
  deriving Repr, DecidableEq

/-- What a delegated call answers, as the handler at line 56 [53] tells answers apart. -/
inductive Answer (α : Type) where
  | value (a : α)   -- it returned `a`
  | refused         -- it raised the bad-signature error or a subclass
  | raised          -- it raised any other exception
  deriving Repr, DecidableEq

/-- The signer's answer: the payload bytes it returns, its refusal, or another exception. -/
abbrev SignerResult := Answer (List UInt8)

/-- What the middleware does with the request, as the conformance run reads it. -/
inductive Outcome (S : Type) where
  | passthrough                             -- application called, no session set
  | session (s : S) (initialEmpty : Bool)   -- application called with session `s` and this flag
  | error                                   -- an exception left; application not called, no session set
  deriving Repr, DecidableEq

/-- The program, from the control flow of lines 43-59 [40-56]: the scope test, then the lookup, then the four
    delegated calls inside the `try` at line 52 [49], each answer told apart as the handler at 56 [53] tells it. -/
def load {A J S : Type}
    (unsign : A → List UInt8 → SignerResult) (b64 : List UInt8 → Answer (List UInt8))
    (json : List UInt8 → Answer J) (mk : J → Answer S) (empty : S)
    (st : ScopeType) (maxAge : A) (lk : Lookup) : Outcome S :=
  match st with
  | ScopeType.other => Outcome.passthrough
  | ScopeType.http | ScopeType.websocket =>
    match lk with
    | Lookup.raised => Outcome.error
    | Lookup.present data =>
      match unsign maxAge data with
      | Answer.value b =>
        match b64 b with
        | Answer.value d =>
          match json d with
          | Answer.value j =>
            match mk j with
            | Answer.value s => Outcome.session s false
            | Answer.refused => Outcome.session empty true
            | Answer.raised => Outcome.error
          | Answer.refused => Outcome.session empty true
          | Answer.raised => Outcome.error
        | Answer.refused => Outcome.session empty true
        | Answer.raised => Outcome.error
      | Answer.refused => Outcome.session empty true
      | Answer.raised => Outcome.error
    | Lookup.absent => Outcome.session empty true

/-- A recorded answer as plain data: `some (some a)` a value, `some none` the bad-signature error or a subclass,
    `none` any other exception. -/
def answerOf {α : Type} : Option (Option α) → Answer α
  | some (some a) => Answer.value a
  | some none => Answer.refused
  | none => Answer.raised

/-- A recorded lookup answer as plain data: `none` raised, `some none` absent, `some (some d)` present `d`. -/
def lookupOf : Option (Option (List UInt8)) → Lookup
  | some (some d) => Lookup.present d
  | some none => Lookup.absent
  | none => Lookup.raised

/-- The scope's type as a number: 0 http, 1 websocket, any other number another type. -/
def scopeOf : Nat → ScopeType
  | 0 => ScopeType.http
  | 1 => ScopeType.websocket
  | _ => ScopeType.other

/-- A parameter given as a finite table: the answer recorded for the key, or the default where the table lacks it. -/
def tableFn {K α : Type} [BEq K] (t : List (K × Option (Option α))) (dflt : Option (Option α)) (k : K) :
    Answer α :=
  answerOf ((t.lookup k).getD dflt)

/-- The entry point for the conformance run: plain data in, every parameter a table. -/
def loadTable
    (scope : Nat)                              -- 0 http, 1 websocket, any other number another type
    (lk : Option (Option (List UInt8)))        -- none raised; some none absent; some (some d) present d
    (maxAge : Option Nat)                      -- the stored age limit: None or a natural number
    (unsignT : List ((Option Nat × List UInt8) × Option (Option (List UInt8))))
    (unsignD : Option (Option (List UInt8)))
    (b64T : List (List UInt8 × Option (Option (List UInt8)))) (b64D : Option (Option (List UInt8)))
    (jsonT : List (List UInt8 × Option (Option (List UInt8)))) (jsonD : Option (Option (List UInt8)))
    (mkT : List (List UInt8 × Option (Option (List UInt8)))) (mkD : Option (Option (List UInt8)))
    (empty : List UInt8) : Outcome (List UInt8) :=
  load (fun a d => tableFn unsignT unsignD (a, d)) (tableFn b64T b64D) (tableFn jsonT jsonD) (tableFn mkT mkD)
    empty (scopeOf scope) maxAge (lookupOf lk)

/-- The Prop, written from the statement's clauses: `Loads unsign b64 json mk empty st maxAge lk o` holds when the
    middleware, given a scope of type `st`, the stored age limit `maxAge` and the lookup answer `lk`, has outcome
    `o`. Clause 3 is the premise on `unsign maxAge data` that every constructor of clauses 4, 5 and 6 carries. -/
inductive Loads {A J S : Type}
    (unsign : A → List UInt8 → SignerResult) (b64 : List UInt8 → Answer (List UInt8))
    (json : List UInt8 → Answer J) (mk : J → Answer S) (empty : S) :
    ScopeType → A → Lookup → Outcome S → Prop where
  /-- Clause 1: a scope of another type is handed on as received, with no lookup and no session. -/
  | other (maxAge : A) (lk : Lookup) :
      Loads unsign b64 json mk empty ScopeType.other maxAge lk Outcome.passthrough
  /-- Clause 1a: an exception from the cookie lookup or the encoding leaves the middleware. -/
  | lookupRaised (st : ScopeType) (maxAge : A)
      (hst : st = ScopeType.http ∨ st = ScopeType.websocket) :
      Loads unsign b64 json mk empty st maxAge Lookup.raised Outcome.error
  /-- Clause 2: no session cookie gives the empty session with the flag true. -/
  | absent (st : ScopeType) (maxAge : A)
      (hst : st = ScopeType.http ∨ st = ScopeType.websocket) :
      Loads unsign b64 json mk empty st maxAge Lookup.absent (Outcome.session empty true)
  /-- Clauses 3 and 4: the signer, asked about the cookie's bytes with the stored limit, and the decoder, the parser
      and the session class each return a value; the last value is the session and the flag is false. -/
  | accepted (st : ScopeType) (maxAge : A) (data b d : List UInt8) (j : J) (s : S)
      (hst : st = ScopeType.http ∨ st = ScopeType.websocket)
      (hu : unsign maxAge data = Answer.value b) (hb : b64 b = Answer.value d)
      (hj : json d = Answer.value j) (hm : mk j = Answer.value s) :
      Loads unsign b64 json mk empty st maxAge (Lookup.present data) (Outcome.session s false)
  /-- Clauses 3 and 5: the signer, asked about the cookie's bytes with the stored limit, refuses. -/
  | signerRefused (st : ScopeType) (maxAge : A) (data : List UInt8)
      (hst : st = ScopeType.http ∨ st = ScopeType.websocket)
      (hu : unsign maxAge data = Answer.refused) :
      Loads unsign b64 json mk empty st maxAge (Lookup.present data) (Outcome.session empty true)
  /-- Clauses 3 and 5: the signer returns bytes and the decoder raises the bad-signature error. -/
  | decoderRefused (st : ScopeType) (maxAge : A) (data b : List UInt8)
      (hst : st = ScopeType.http ∨ st = ScopeType.websocket)
      (hu : unsign maxAge data = Answer.value b) (hb : b64 b = Answer.refused) :
      Loads unsign b64 json mk empty st maxAge (Lookup.present data) (Outcome.session empty true)
  /-- Clauses 3 and 5: the signer and the decoder return bytes and the parser raises the bad-signature error. -/
  | parserRefused (st : ScopeType) (maxAge : A) (data b d : List UInt8)
      (hst : st = ScopeType.http ∨ st = ScopeType.websocket)
      (hu : unsign maxAge data = Answer.value b) (hb : b64 b = Answer.value d)
      (hj : json d = Answer.refused) :
      Loads unsign b64 json mk empty st maxAge (Lookup.present data) (Outcome.session empty true)
  /-- Clauses 3 and 5: the first three calls return values and the session class raises the bad-signature error. -/
  | classRefused (st : ScopeType) (maxAge : A) (data b d : List UInt8) (j : J)
      (hst : st = ScopeType.http ∨ st = ScopeType.websocket)
      (hu : unsign maxAge data = Answer.value b) (hb : b64 b = Answer.value d)
      (hj : json d = Answer.value j) (hm : mk j = Answer.refused) :
      Loads unsign b64 json mk empty st maxAge (Lookup.present data) (Outcome.session empty true)
  /-- Clauses 3 and 6: the signer, asked about the cookie's bytes with the stored limit, raises another exception. -/
  | signerRaised (st : ScopeType) (maxAge : A) (data : List UInt8)
      (hst : st = ScopeType.http ∨ st = ScopeType.websocket)
      (hu : unsign maxAge data = Answer.raised) :
      Loads unsign b64 json mk empty st maxAge (Lookup.present data) Outcome.error
  /-- Clauses 3 and 6: the signer returns bytes and the decoder raises another exception. -/
  | decoderRaised (st : ScopeType) (maxAge : A) (data b : List UInt8)
      (hst : st = ScopeType.http ∨ st = ScopeType.websocket)
      (hu : unsign maxAge data = Answer.value b) (hb : b64 b = Answer.raised) :
      Loads unsign b64 json mk empty st maxAge (Lookup.present data) Outcome.error
  /-- Clauses 3 and 6: the signer and the decoder return bytes and the parser raises another exception. -/
  | parserRaised (st : ScopeType) (maxAge : A) (data b d : List UInt8)
      (hst : st = ScopeType.http ∨ st = ScopeType.websocket)
      (hu : unsign maxAge data = Answer.value b) (hb : b64 b = Answer.value d)
      (hj : json d = Answer.raised) :
      Loads unsign b64 json mk empty st maxAge (Lookup.present data) Outcome.error
  /-- Clauses 3 and 6: the first three calls return values and the session class raises another exception. -/
  | classRaised (st : ScopeType) (maxAge : A) (data b d : List UInt8) (j : J)
      (hst : st = ScopeType.http ∨ st = ScopeType.websocket)
      (hu : unsign maxAge data = Answer.value b) (hb : b64 b = Answer.value d)
      (hj : json d = Answer.value j) (hm : mk j = Answer.raised) :
      Loads unsign b64 json mk empty st maxAge (Lookup.present data) Outcome.error

variable {A J S : Type}
  (unsign : A → List UInt8 → SignerResult) (b64 : List UInt8 → Answer (List UInt8))
  (json : List UInt8 → Answer J) (mk : J → Answer S) (empty : S)

/-- The program's outcome satisfies the Prop, for every input. -/
theorem load_loads (st : ScopeType) (maxAge : A) (lk : Lookup) :
    Loads unsign b64 json mk empty st maxAge lk (load unsign b64 json mk empty st maxAge lk) := by
  cases st with
  | other => exact Loads.other maxAge lk
  | http | websocket =>
    cases lk with
    | raised => exact Loads.lookupRaised _ _ (by simp)
    | absent => exact Loads.absent _ _ (by simp)
    | present data =>
      cases hu : unsign maxAge data with
      | refused =>
        simp only [load, hu]
        exact Loads.signerRefused _ _ _ (by simp) hu
      | raised =>
        simp only [load, hu]
        exact Loads.signerRaised _ _ _ (by simp) hu
      | value b =>
        cases hb : b64 b with
        | refused =>
          simp only [load, hu, hb]
          exact Loads.decoderRefused _ _ _ _ (by simp) hu hb
        | raised =>
          simp only [load, hu, hb]
          exact Loads.decoderRaised _ _ _ _ (by simp) hu hb
        | value d =>
          cases hj : json d with
          | refused =>
            simp only [load, hu, hb, hj]
            exact Loads.parserRefused _ _ _ _ _ (by simp) hu hb hj
          | raised =>
            simp only [load, hu, hb, hj]
            exact Loads.parserRaised _ _ _ _ _ (by simp) hu hb hj
          | value j =>
            cases hm : mk j with
            | refused =>
              simp only [load, hu, hb, hj, hm]
              exact Loads.classRefused _ _ _ _ _ _ (by simp) hu hb hj hm
            | raised =>
              simp only [load, hu, hb, hj, hm]
              exact Loads.classRaised _ _ _ _ _ _ (by simp) hu hb hj hm
            | value s =>
              simp only [load, hu, hb, hj, hm]
              exact Loads.accepted _ _ _ _ _ _ _ (by simp) hu hb hj hm

/-- The Prop holds of at most one outcome: each of its constructors gives the program's outcome. -/
theorem loads_load (st : ScopeType) (maxAge : A) (lk : Lookup) (o : Outcome S)
    (h : Loads unsign b64 json mk empty st maxAge lk o) :
    load unsign b64 json mk empty st maxAge lk = o := by
  cases h with
  | other => rfl
  | lookupRaised st maxAge hst => rcases hst with rfl | rfl <;> rfl
  | absent st maxAge hst => rcases hst with rfl | rfl <;> rfl
  | accepted st maxAge data b d j s hst hu hb hj hm =>
    rcases hst with rfl | rfl <;> simp only [load, hu, hb, hj, hm]
  | signerRefused st maxAge data hst hu =>
    rcases hst with rfl | rfl <;> simp only [load, hu]
  | decoderRefused st maxAge data b hst hu hb =>
    rcases hst with rfl | rfl <;> simp only [load, hu, hb]
  | parserRefused st maxAge data b d hst hu hb hj =>
    rcases hst with rfl | rfl <;> simp only [load, hu, hb, hj]
  | classRefused st maxAge data b d j hst hu hb hj hm =>
    rcases hst with rfl | rfl <;> simp only [load, hu, hb, hj, hm]
  | signerRaised st maxAge data hst hu =>
    rcases hst with rfl | rfl <;> simp only [load, hu]
  | decoderRaised st maxAge data b hst hu hb =>
    rcases hst with rfl | rfl <;> simp only [load, hu, hb]
  | parserRaised st maxAge data b d hst hu hb hj =>
    rcases hst with rfl | rfl <;> simp only [load, hu, hb, hj]
  | classRaised st maxAge data b d j hst hu hb hj hm =>
    rcases hst with rfl | rfl <;> simp only [load, hu, hb, hj, hm]

/-- The join: the program computes the Prop, for every scope type, age limit, lookup answer, outcome and every
    choice of the five parameters. -/
theorem load_iff (st : ScopeType) (maxAge : A) (lk : Lookup) (o : Outcome S) :
    Loads unsign b64 json mk empty st maxAge lk o ↔ load unsign b64 json mk empty st maxAge lk = o := by
  constructor
  · exact loads_load unsign b64 json mk empty st maxAge lk o
  · intro h
    rw [← h]
    exact load_loads unsign b64 json mk empty st maxAge lk

/-- A cookie the signer refuses and an absent cookie give the same outcome. -/
theorem refused_eq_absent (st : ScopeType) (maxAge : A) (data : List UInt8)
    (h : unsign maxAge data = Answer.refused) :
    load unsign b64 json mk empty st maxAge (Lookup.present data) =
      load unsign b64 json mk empty st maxAge Lookup.absent := by
  cases st <;> simp only [load, h]

/-- The flag is false exactly when the scope is http or websocket, a cookie was found and all four calls returned a
    value; the session is then the session class's value. -/
theorem flag_false_iff (st : ScopeType) (maxAge : A) (lk : Lookup) (s : S) :
    load unsign b64 json mk empty st maxAge lk = Outcome.session s false ↔
      (st = ScopeType.http ∨ st = ScopeType.websocket) ∧
      ∃ data b d j, lk = Lookup.present data ∧ unsign maxAge data = Answer.value b ∧
        b64 b = Answer.value d ∧ json d = Answer.value j ∧ mk j = Answer.value s := by
  constructor
  · intro h
    have hl := (load_iff unsign b64 json mk empty st maxAge lk _).mpr h
    cases hl with
    | accepted st maxAge data b d j s hst hu hb hj hm =>
      exact ⟨hst, data, b, d, j, rfl, hu, hb, hj, hm⟩
  · rintro ⟨hst, data, b, d, j, rfl, hu, hb, hj, hm⟩
    exact (load_iff unsign b64 json mk empty st maxAge _ _).mp
      (Loads.accepted st maxAge data b d j s hst hu hb hj hm)

/-- A session other than the empty one needs the signer to have returned bytes for a cookie that was found. -/
theorem nonempty_needs_accept (st : ScopeType) (maxAge : A) (lk : Lookup) (s : S) (f : Bool)
    (h : load unsign b64 json mk empty st maxAge lk = Outcome.session s f) (hs : s ≠ empty) :
    ∃ data b, lk = Lookup.present data ∧ unsign maxAge data = Answer.value b := by
  have hl := (load_iff unsign b64 json mk empty st maxAge lk _).mpr h
  cases hl with
  | absent => exact absurd rfl hs
  | accepted st maxAge data b d j s hst hu hb hj hm => exact ⟨data, b, rfl, hu⟩
  | signerRefused => exact absurd rfl hs
  | decoderRefused => exact absurd rfl hs
  | parserRefused => exact absurd rfl hs
  | classRefused => exact absurd rfl hs

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. A session cookie's encoded string is at most 4096 bytes. The scope number and the age
    limit are not bounded. -/
def inDomain (_scope : Nat) (lk : Option (Option (List UInt8))) (_maxAge : Option Nat) : Bool :=
  match lk with
  | some (some d) => decide (d.length ≤ 4096)
  | _ => true

end Assure.StarletteSessionLoad
