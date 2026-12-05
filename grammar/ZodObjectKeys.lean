/-
M-ZOD-OBJECT-KEYS: zod 4.6.7, which input keys reach the output of safeParse on an object schema made by
z.object, z.strictObject or z.looseObject, or by strict, strip, loose, passthrough or catchall on one, when every
declared field is required. The statement, its citations and its limits are in
premises/nodes/M-ZOD-OBJECT-KEYS/NOTES.md and CITATION.json. Core only: this file imports nothing.

The run of a declared field's schema and the run of the catchall's schema are parameters (Params). The Prop
(ParsesObject, with the two loop relations ShapeRun and CatchRun) is written from the statement's clauses; the
program (parseObject, with shapePhase and catchPhase) is written from the control flow of the cited source.
-/

namespace Assure.ZodObjectKeys

/-- A JavaScript value as the model carries it. -/
inductive Val where
  | undef                 -- undefined
  | str (s : List Nat)    -- a string, by its UTF-16 code units
  deriving Repr, DecidableEq

/-- The schema's catchall, by the kind the cited lines test. -/
inductive Mode where
  | strip     -- def.catchall is undefined
  | strict    -- def.catchall is a schema whose def.type is never
  | other     -- def.catchall is any other schema
  deriving Repr, DecidableEq

/-- The value safeParse is given, by the kind the cited lines test. -/
inductive Input where
  | notObject                                -- not an object: null, an array, or no object at all
  | obj (entries : List (List Nat × Val))    -- a plain object: its own keys in enumeration order, each with its value
  deriving Repr, DecidableEq

/-- What one run of a schema did. -/
inductive Ans where
  | raised                                   -- the run threw
  | result (issues : Nat) (value : Val)      -- the run returned this many issues and this value
  deriving Repr, DecidableEq

/-- One issue of the parse, by the fields the model carries. -/
inductive Issue where
  | notObject                                -- clause 1: invalid_type, expected object
  | field (key : List Nat) (index : Nat)     -- clauses 3 and 10: the index-th issue of the run at key, its path prefixed with key
  | nonoptional (key : List Nat)             -- clause 4: invalid_type, expected nonoptional, path the key
  | unrecognized (keys : List (List Nat))    -- clause 11: unrecognized_keys, listing the keys
  deriving Repr, DecidableEq

/-- What safeParse gave. -/
inductive Outcome where
  | raised                                   -- clauses 2 and 10: an exception left safeParse
  | failed (issues : List Issue)             -- clause 12: success false, with these issues in order
  | parsed (out : List (List Nat × Val))     -- clause 12: success true, data with these own keys in order
  deriving Repr, DecidableEq

/-- The parameters: the runs the surface hands its decisions to. -/
structure Params where
  field    : List Nat → Val → Ans     -- the run of the schema declared at a key, on a value
  catchall : Val → Ans                -- the run of the catchall schema, on a value

/-- The parameters over answers that may be absent. -/
structure Asks where
  field    : List Nat → Val → Option Ans
  catchall : Val → Option Ans

/-- The key __proto__, by its UTF-16 code units. -/
def protoKey : List Nat := [95, 95, 112, 114, 111, 116, 111, 95, 95]

/-! ## The Prop, from the statement's clauses -/

/-- The issues a run that returned `n` issues contributes at key `k`, in the run's own order (clauses 3 and 10). -/
def keyIssues (k : List Nat) (n : Nat) : List Issue := (List.range n).map (Issue.field k)

/-- The shape phase (clauses 2 to 5), over the shape's keys still to run, relating the issues and the output
    before a key to the phase's end: `some` of the issues and the output, or `none` where a run threw. -/
inductive ShapeRun (P : Params) (entries : List (List Nat × Val)) :
    List (List Nat) → List Issue → List (List Nat × Val) → Option (List Issue × List (List Nat × Val)) → Prop where
  /-- Clause 2: the shape's keys are all run; the phase ends with the issues and the output as they stand. -/
  | done (iss : List Issue) (out : List (List Nat × Val)) : ShapeRun P entries [] iss out (some (iss, out))
  /-- Clause 2: the key __proto__ of the shape is passed over, no run asked. -/
  | proto (ks : List (List Nat)) (iss : List Issue) (out : List (List Nat × Val)) r :
      ShapeRun P entries ks iss out r → ShapeRun P entries (protoKey :: ks) iss out r
  /-- Clause 2: the run at a key the input holds (its first entry's value) threw; no later key is run. -/
  | raisedPresent (k : List Nat) (ks : List (List Nat)) (iss : List Issue) (out : List (List Nat × Val))
      (e : List Nat × Val) (hk : k ≠ protoKey)
      (hf : entries.find? (fun e => decide (e.1 = k)) = some e) (hr : P.field k e.2 = Ans.raised) :
      ShapeRun P entries (k :: ks) iss out none
  /-- Clause 2: the run at a key the input lacks, on undefined, threw; no later key is run. -/
  | raisedAbsent (k : List Nat) (ks : List (List Nat)) (iss : List Issue) (out : List (List Nat × Val))
      (hk : k ≠ protoKey) (hn : k ∉ entries.map Prod.fst) (hr : P.field k Val.undef = Ans.raised) :
      ShapeRun P entries (k :: ks) iss out none
  /-- Clauses 3 and 5: at a key the input holds, the run's issues are pushed with the key first in their path, and
      the output's key is set to the run's value, whatever the issues. -/
  | present (k : List Nat) (ks : List (List Nat)) (iss : List Issue) (out : List (List Nat × Val))
      (e : List Nat × Val) (n : Nat) (v : Val) r (hk : k ≠ protoKey)
      (hf : entries.find? (fun e => decide (e.1 = k)) = some e) (hr : P.field k e.2 = Ans.result n v) :
      ShapeRun P entries ks (iss ++ keyIssues k n) (out ++ [(k, v)]) r → ShapeRun P entries (k :: ks) iss out r
  /-- Clauses 3 and 4: at a key the input lacks, the run's issues are pushed, the issue for a missing key follows
      where the run returned none, and nothing is written. -/
  | absent (k : List Nat) (ks : List (List Nat)) (iss : List Issue) (out : List (List Nat × Val))
      (n : Nat) (v : Val) r (hk : k ≠ protoKey) (hn : k ∉ entries.map Prod.fst)
      (hr : P.field k Val.undef = Ans.result n v) :
      ShapeRun P entries ks (iss ++ keyIssues k n ++ (if n = 0 then [Issue.nonoptional k] else [])) out r →
      ShapeRun P entries (k :: ks) iss out r

/-- The catchall phase (clauses 7 to 10), over the input's entries still to walk, relating the issues, the output
    and the list of unrecognized keys before an entry to the phase's end, or to `none` where the catchall's run
    threw. -/
inductive CatchRun (P : Params) (shape : List (List Nat)) (mode : Mode) :
    List (List Nat × Val) → List Issue → List (List Nat × Val) → List (List Nat) →
    Option (List Issue × List (List Nat × Val) × List (List Nat)) → Prop where
  /-- Clause 11: after the last key the phase ends with what stands. -/
  | done (iss : List Issue) (out : List (List Nat × Val)) (un : List (List Nat)) :
      CatchRun P shape mode [] iss out un (some (iss, out, un))
  /-- Clause 7: a key the shape declares, __proto__ included, is passed over. -/
  | declared (k : List Nat) (v : Val) es iss out un r (hs : k ∈ shape) :
      CatchRun P shape mode es iss out un r → CatchRun P shape mode ((k, v) :: es) iss out un r
  /-- Clause 8: an undeclared __proto__ under a catchall of type never is listed as unrecognized. -/
  | protoNever (k : List Nat) (v : Val) es iss out un r (hs : k ∉ shape) (hp : k = protoKey)
      (hm : mode = Mode.strict) :
      CatchRun P shape mode es iss out (un ++ [k]) r → CatchRun P shape mode ((k, v) :: es) iss out un r
  /-- Clause 8: an undeclared __proto__ under any other catchall is passed over, no run asked. -/
  | protoSkip (k : List Nat) (v : Val) es iss out un r (hs : k ∉ shape) (hp : k = protoKey)
      (hm : mode ≠ Mode.strict) :
      CatchRun P shape mode es iss out un r → CatchRun P shape mode ((k, v) :: es) iss out un r
  /-- Clause 9: any other undeclared key under a catchall of type never is listed, no run asked. -/
  | never (k : List Nat) (v : Val) es iss out un r (hs : k ∉ shape) (hp : k ≠ protoKey)
      (hm : mode = Mode.strict) :
      CatchRun P shape mode es iss out (un ++ [k]) r → CatchRun P shape mode ((k, v) :: es) iss out un r
  /-- Clause 10: the catchall's run on an undeclared key's value threw. -/
  | raised (k : List Nat) (v : Val) es iss out un (hs : k ∉ shape) (hp : k ≠ protoKey)
      (hm : mode ≠ Mode.strict) (hr : P.catchall v = Ans.raised) :
      CatchRun P shape mode ((k, v) :: es) iss out un none
  /-- Clause 10: the catchall's issues are pushed with the key first in their path, and the output's key is set
      to the run's value. -/
  | run (k : List Nat) (v : Val) es iss out un (n : Nat) (w : Val) r (hs : k ∉ shape) (hp : k ≠ protoKey)
      (hm : mode ≠ Mode.strict) (hr : P.catchall v = Ans.result n w) :
      CatchRun P shape mode es (iss ++ keyIssues k n) (out ++ [(k, w)]) un r →
      CatchRun P shape mode ((k, v) :: es) iss out un r

/-- What safeParse returns on the schema, one case per exit. -/
inductive ParsesObject (P : Params) (shape : List (List Nat)) (mode : Mode) : Input → Outcome → Prop where
  /-- Clause 1: the input is not an object: one issue, and neither phase runs. -/
  | notObject : ParsesObject P shape mode Input.notObject (Outcome.failed [Issue.notObject])
  /-- Clause 2: a declared key's run threw. -/
  | shapeRaised (entries : List (List Nat × Val)) :
      ShapeRun P entries shape [] [] none → ParsesObject P shape mode (Input.obj entries) Outcome.raised
  /-- Clauses 6 and 12: no catchall, no issue: success with the output. -/
  | stripParsed (entries : List (List Nat × Val)) (out : List (List Nat × Val)) (hm : mode = Mode.strip) :
      ShapeRun P entries shape [] [] (some ([], out)) →
      ParsesObject P shape mode (Input.obj entries) (Outcome.parsed out)
  /-- Clauses 6 and 12: no catchall, some issue: failure with the issues. -/
  | stripFailed (entries : List (List Nat × Val)) (iss : List Issue) (out : List (List Nat × Val))
      (hm : mode = Mode.strip) (hi : iss ≠ []) :
      ShapeRun P entries shape [] [] (some (iss, out)) →
      ParsesObject P shape mode (Input.obj entries) (Outcome.failed iss)
  /-- Clause 10: the catchall's run threw. -/
  | catchRaised (entries : List (List Nat × Val)) (iss : List Issue) (out : List (List Nat × Val))
      (hm : mode ≠ Mode.strip) :
      ShapeRun P entries shape [] [] (some (iss, out)) → CatchRun P shape mode entries iss out [] none →
      ParsesObject P shape mode (Input.obj entries) Outcome.raised
  /-- Clauses 11 and 12: the catchall phase ended with no issue and no unrecognized key: success. -/
  | catchParsed (entries : List (List Nat × Val)) (iss : List Issue) (out out' : List (List Nat × Val))
      (hm : mode ≠ Mode.strip) :
      ShapeRun P entries shape [] [] (some (iss, out)) → CatchRun P shape mode entries iss out [] (some ([], out', [])) →
      ParsesObject P shape mode (Input.obj entries) (Outcome.parsed out')
  /-- Clauses 11 and 12: the catchall phase ended with some issue or some unrecognized key: failure, the issue for
      the unrecognized keys after every other. -/
  | catchFailed (entries : List (List Nat × Val)) (iss iss' : List Issue) (out out' : List (List Nat × Val))
      (un : List (List Nat)) (hm : mode ≠ Mode.strip) (hne : ¬ (iss' = [] ∧ un = [])) :
      ShapeRun P entries shape [] [] (some (iss, out)) → CatchRun P shape mode entries iss out [] (some (iss', out', un)) →
      ParsesObject P shape mode (Input.obj entries)
        (Outcome.failed (iss' ++ (if un = [] then [] else [Issue.unrecognized un])))

/-! ## The program, from the cited source's control flow -/

/-- `input[k]` together with `k in input`: the value of the first entry with key `k`, or none. -/
def lookup : List (List Nat × Val) → List Nat → Option Val
  | [], _ => none
  | (k', v) :: r, k => if k' = k then some v else lookup r k

/-- The value a run is given: the input's value at the key, undefined where there is none. -/
def valueOf : Option Val → Val
  | some v => v
  | none => Val.undef

/-- The issue list after one run's issues, each prefixed with the key, are pushed. -/
def pushIssues (iss : List Issue) (k : List Nat) : Nat → List Issue
  | 0 => iss
  | n + 1 => pushIssues iss k n ++ [Issue.field k n]

/-- The issues after a declared key's run returned `n` issues: the run's own, then the issue for a missing key
    where the key is absent and the run returned none. -/
def shapeIssues (iss : List Issue) (k : List Nat) (isPresent : Bool) (n : Nat) : List Issue :=
  let iss1 := pushIssues iss k n
  if !isPresent && n == 0 then iss1 ++ [Issue.nonoptional k] else iss1

/-- The output after a declared key's run: the key copied where the input holds it. -/
def shapeOut (out : List (List Nat × Val)) (k : List Nat) (isPresent : Bool) (v : Val) :
    List (List Nat × Val) :=
  if isPresent then out ++ [(k, v)] else out

/-- The generated fast pass over the shape's keys: `none` where a run threw. -/
def shapePhase (P : Params) (input : List (List Nat × Val)) :
    List (List Nat) → List Issue → List (List Nat × Val) → Option (List Issue × List (List Nat × Val))
  | [], iss, out => some (iss, out)
  | k :: ks, iss, out =>
    if k = protoKey then shapePhase P input ks iss out
    else
      match P.field k (valueOf (lookup input k)) with
      | Ans.raised => none
      | Ans.result n v =>
        let isPresent := (lookup input k).isSome
        shapePhase P input ks (shapeIssues iss k isPresent n) (shapeOut out k isPresent v)

/-- handleCatchall's loop over the input's keys, `never` being the test that the catchall's type is never:
    `none` where the catchall's run threw. -/
def catchPhase (P : Params) (keySet : List (List Nat)) (never : Bool) :
    List (List Nat × Val) → List Issue → List (List Nat × Val) → List (List Nat) →
    Option (List Issue × List (List Nat × Val) × List (List Nat))
  | [], iss, out, unrec => some (iss, out, unrec)
  | (k, v) :: rest, iss, out, unrec =>
    if k ∈ keySet then catchPhase P keySet never rest iss out unrec
    else if k = protoKey then
      if never then catchPhase P keySet never rest iss out (unrec ++ [k])
      else catchPhase P keySet never rest iss out unrec
    else if never then catchPhase P keySet never rest iss out (unrec ++ [k])
    else
      match P.catchall v with
      | Ans.raised => none
      | Ans.result n w => catchPhase P keySet never rest (pushIssues iss k n) (out ++ [(k, w)]) unrec

/-- safeParse's split of the parse's result. -/
def finish (iss : List Issue) (out : List (List Nat × Val)) : Outcome :=
  if iss.isEmpty then Outcome.parsed out else Outcome.failed iss

/-- The issues after the catchall phase: the issue for the unrecognized keys pushed where the list is not empty. -/
def withUnrecognized (iss : List Issue) (unrec : List (List Nat)) : List Issue :=
  if unrec.isEmpty then iss else iss ++ [Issue.unrecognized unrec]

/-- What safeParse returns on the object schema. -/
def parseObject (P : Params) (shape : List (List Nat)) (mode : Mode) (input : Input) : Outcome :=
  match input with
  | Input.notObject => Outcome.failed [Issue.notObject]
  | Input.obj entries =>
    match shapePhase P entries shape [] [] with
    | none => Outcome.raised
    | some (iss, out) =>
      if mode = Mode.strip then finish iss out
      else
        match catchPhase P shape (mode == Mode.strict) entries iss out [] with
        | none => Outcome.raised
        | some (iss', out', unrec) => finish (withUnrecognized iss' unrec) out'

/-! ## The program over answers that may be absent -/

/-- The fast pass over answers that may be absent: outer `none` where an answer read is absent. -/
def shapeAsked (Q : Asks) (input : List (List Nat × Val)) :
    List (List Nat) → List Issue → List (List Nat × Val) → Option (Option (List Issue × List (List Nat × Val)))
  | [], iss, out => some (some (iss, out))
  | k :: ks, iss, out =>
    if k = protoKey then shapeAsked Q input ks iss out
    else
      match Q.field k (valueOf (lookup input k)) with
      | none => none
      | some Ans.raised => some none
      | some (Ans.result n v) =>
        let isPresent := (lookup input k).isSome
        shapeAsked Q input ks (shapeIssues iss k isPresent n) (shapeOut out k isPresent v)

/-- handleCatchall's loop over answers that may be absent. -/
def catchAsked (Q : Asks) (keySet : List (List Nat)) (never : Bool) :
    List (List Nat × Val) → List Issue → List (List Nat × Val) → List (List Nat) →
    Option (Option (List Issue × List (List Nat × Val) × List (List Nat)))
  | [], iss, out, unrec => some (some (iss, out, unrec))
  | (k, v) :: rest, iss, out, unrec =>
    if k ∈ keySet then catchAsked Q keySet never rest iss out unrec
    else if k = protoKey then
      if never then catchAsked Q keySet never rest iss out (unrec ++ [k])
      else catchAsked Q keySet never rest iss out unrec
    else if never then catchAsked Q keySet never rest iss out (unrec ++ [k])
    else
      match Q.catchall v with
      | none => none
      | some Ans.raised => some none
      | some (Ans.result n w) => catchAsked Q keySet never rest (pushIssues iss k n) (out ++ [(k, w)]) unrec

/-- The program over answers that may be absent: `none` as soon as an answer it reads is absent. -/
def parseObjectAsked (Q : Asks) (shape : List (List Nat)) (mode : Mode) (input : Input) : Option Outcome :=
  match input with
  | Input.notObject => some (Outcome.failed [Issue.notObject])
  | Input.obj entries =>
    match shapeAsked Q entries shape [] [] with
    | none => none
    | some none => some Outcome.raised
    | some (some (iss, out)) =>
      if mode = Mode.strip then some (finish iss out)
      else
        match catchAsked Q shape (mode == Mode.strict) entries iss out [] with
        | none => none
        | some none => some Outcome.raised
        | some (some (iss', out', unrec)) => some (finish (withUnrecognized iss' unrec) out')

/-- P gives every answer Q gives. -/
def Agrees (Q : Asks) (P : Params) : Prop :=
  (∀ k v a, Q.field k v = some a → P.field k v = a) ∧ (∀ v a, Q.catchall v = some a → P.catchall v = a)

/-- The parameters that answer every question as P does. -/
def Params.asks (P : Params) : Asks :=
  { field := fun k v => some (P.field k v), catchall := fun v => some (P.catchall v) }

/-- A table: the first row whose key equals the question; no row, no answer. -/
def ask {K A : Type} [DecidableEq K] : List (K × A) → K → Option A
  | [], _ => none
  | (k', a) :: r, k => if k' = k then some a else ask r k

/-- The entry point: the program over the recorded tables. -/
def parseObjectRun (shape : List (List Nat)) (mode : Mode) (input : Input)
    (field : List ((List Nat × Val) × Ans)) (catchall : List (Val × Ans)) : Option Outcome :=
  parseObjectAsked { field := fun k v => ask field (k, v), catchall := ask catchall } shape mode input

/-- P gives each row's answer. -/
def Covers (field : List ((List Nat × Val) × Ans)) (catchall : List (Val × Ans)) (P : Params) : Prop :=
  (∀ k v a, ((k, v), a) ∈ field → P.field k v = a) ∧ (∀ v a, (v, a) ∈ catchall → P.catchall v = a)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. The shape's keys are distinct, at most 16, and none is a name Object.prototype
    holds other than __proto__; the input, where it is an object, has distinct keys and at most 32 of them; every
    key is at most 64 code units and is not a run of one or more decimal digits; every code unit is below 65536; a string
    value is at most 256 code units. The mode is not bounded. -/
def inDomain (shape : List (List Nat)) (_mode : Mode) (input : Input) : Bool :=
  let keyOk : List Nat → Bool := fun k =>
    decide (k.length ≤ 64) && k.all (fun c => decide (c < 65536)) &&
    !(decide (k ≠ []) && k.all (fun c => decide (48 ≤ c) && decide (c ≤ 57)))
  let inherited : List (List Nat) :=
    [[99, 111, 110, 115, 116, 114, 117, 99, 116, 111, 114],
     [95, 95, 100, 101, 102, 105, 110, 101, 71, 101, 116, 116, 101, 114, 95, 95],
     [95, 95, 100, 101, 102, 105, 110, 101, 83, 101, 116, 116, 101, 114, 95, 95],
     [104, 97, 115, 79, 119, 110, 80, 114, 111, 112, 101, 114, 116, 121],
     [95, 95, 108, 111, 111, 107, 117, 112, 71, 101, 116, 116, 101, 114, 95, 95],
     [95, 95, 108, 111, 111, 107, 117, 112, 83, 101, 116, 116, 101, 114, 95, 95],
     [105, 115, 80, 114, 111, 116, 111, 116, 121, 112, 101, 79, 102],
     [112, 114, 111, 112, 101, 114, 116, 121, 73, 115, 69, 110, 117, 109, 101, 114, 97, 98, 108, 101],
     [116, 111, 83, 116, 114, 105, 110, 103],
     [118, 97, 108, 117, 101, 79, 102],
     [116, 111, 76, 111, 99, 97, 108, 101, 83, 116, 114, 105, 110, 103]]
  decide shape.Nodup && decide (shape.length ≤ 16) &&
  shape.all (fun k => keyOk k && !(inherited.contains k)) &&
  (match input with
   | Input.notObject => true
   | Input.obj entries =>
     decide (entries.map Prod.fst).Nodup && decide (entries.length ≤ 32) &&
     entries.all (fun e => keyOk e.1 &&
       (match e.2 with
        | Val.undef => true
        | Val.str s => decide (s.length ≤ 256) && s.all (fun c => decide (c < 65536)))))

/-! ## Lemmas tying the program's helpers to the Prop's terms -/

theorem pushIssues_eq (iss : List Issue) (k : List Nat) (n : Nat) :
    pushIssues iss k n = iss ++ keyIssues k n := by
  induction n with
  | zero => simp [pushIssues, keyIssues]
  | succ n ih => simp [pushIssues, keyIssues, ih, List.range_succ]

theorem lookup_eq_find (entries : List (List Nat × Val)) (k : List Nat) :
    lookup entries k = (entries.find? (fun e => decide (e.1 = k))).map Prod.snd := by
  induction entries with
  | nil => rfl
  | cons e r ih =>
    obtain ⟨k', v⟩ := e
    by_cases h : k' = k
    · simp [lookup, h]
    · simp [lookup, h, ih]

theorem lookup_none_iff (entries : List (List Nat × Val)) (k : List Nat) :
    lookup entries k = none ↔ k ∉ entries.map Prod.fst := by
  induction entries with
  | nil => simp [lookup]
  | cons e r ih =>
    obtain ⟨k', v⟩ := e
    by_cases h : k' = k
    · simp [lookup, h]
    · simp [lookup, h, ih, Ne.symm h]

theorem lookup_some (entries : List (List Nat × Val)) (k : List Nat) (w : Val) (h : lookup entries k = some w) :
    ∃ e, entries.find? (fun e => decide (e.1 = k)) = some e ∧ e.2 = w := by
  rw [lookup_eq_find] at h
  cases hf : entries.find? (fun e => decide (e.1 = k)) with
  | none => simp [hf] at h
  | some e => exact ⟨e, rfl, by simpa [hf] using h⟩

/-! ## The join: the program computes the Prop -/

theorem shapePhase_run (P : Params) (entries : List (List Nat × Val)) (ks : List (List Nat)) :
    ∀ iss out, ShapeRun P entries ks iss out (shapePhase P entries ks iss out) := by
  induction ks with
  | nil => intro iss out; exact ShapeRun.done iss out
  | cons k ks ih =>
    intro iss out
    by_cases hk : k = protoKey
    · subst hk
      have e : shapePhase P entries (protoKey :: ks) iss out = shapePhase P entries ks iss out := by
        simp [shapePhase]
      rw [e]
      exact ShapeRun.proto _ _ _ _ (ih iss out)
    · cases hl : lookup entries k with
      | none =>
        have hn := (lookup_none_iff entries k).1 hl
        cases ha : P.field k Val.undef with
        | raised =>
          have e : shapePhase P entries (k :: ks) iss out = none := by simp [shapePhase, hk, hl, valueOf, ha]
          rw [e]
          exact ShapeRun.raisedAbsent k ks iss out hk hn ha
        | result n v =>
          have e : shapePhase P entries (k :: ks) iss out = shapePhase P entries ks
              (iss ++ keyIssues k n ++ (if n = 0 then [Issue.nonoptional k] else [])) out := by
            by_cases h0 : n = 0
            · subst h0; simp [shapePhase, hk, hl, valueOf, ha, shapeIssues, shapeOut, pushIssues_eq]
            · simp [shapePhase, hk, hl, valueOf, ha, shapeIssues, shapeOut, pushIssues_eq, h0]
          rw [e]
          exact ShapeRun.absent k ks iss out n v _ hk hn ha (ih _ _)
      | some w =>
        obtain ⟨e, hf, hw⟩ := lookup_some entries k w hl
        cases ha : P.field k w with
        | raised =>
          have e' : shapePhase P entries (k :: ks) iss out = none := by simp [shapePhase, hk, hl, valueOf, ha]
          rw [e']
          exact ShapeRun.raisedPresent k ks iss out e hk hf (by rw [hw]; exact ha)
        | result n v =>
          have e' : shapePhase P entries (k :: ks) iss out =
              shapePhase P entries ks (iss ++ keyIssues k n) (out ++ [(k, v)]) := by
            simp [shapePhase, hk, hl, valueOf, ha, shapeIssues, shapeOut, pushIssues_eq]
          rw [e']
          exact ShapeRun.present k ks iss out e n v _ hk hf (by rw [hw]; exact ha) (ih _ _)

theorem shapeRun_det (P : Params) (entries : List (List Nat × Val)) (ks : List (List Nat)) (iss : List Issue)
    (out : List (List Nat × Val)) r (h : ShapeRun P entries ks iss out r) : shapePhase P entries ks iss out = r := by
  induction h with
  | done iss out => rfl
  | proto ks iss out r _ ih => simpa [shapePhase] using ih
  | raisedPresent k ks iss out e hk hf hr =>
    have hl : lookup entries k = some e.2 := by rw [lookup_eq_find, hf]; rfl
    simp [shapePhase, hk, hl, valueOf, hr]
  | raisedAbsent k ks iss out hk hn hr =>
    have hl : lookup entries k = none := (lookup_none_iff entries k).2 hn
    simp [shapePhase, hk, hl, valueOf, hr]
  | present k ks iss out e n v r hk hf hr _ ih =>
    have hl : lookup entries k = some e.2 := by rw [lookup_eq_find, hf]; rfl
    simp [shapePhase, hk, hl, valueOf, hr, shapeIssues, shapeOut, pushIssues_eq, ih]
  | absent k ks iss out n v r hk hn hr _ ih =>
    have hl : lookup entries k = none := (lookup_none_iff entries k).2 hn
    by_cases h0 : n = 0
    · subst h0
      simp [shapePhase, hk, hl, valueOf, hr, shapeIssues, shapeOut, pushIssues_eq] at ih ⊢
      exact ih
    · simp [shapePhase, hk, hl, valueOf, hr, shapeIssues, shapeOut, pushIssues_eq, h0] at ih ⊢
      exact ih

theorem shapePhase_iff (P : Params) (entries : List (List Nat × Val)) (ks : List (List Nat)) (iss : List Issue)
    (out : List (List Nat × Val)) r :
    shapePhase P entries ks iss out = r ↔ ShapeRun P entries ks iss out r := by
  constructor
  · intro h; rw [← h]; exact shapePhase_run P entries ks iss out
  · exact shapeRun_det P entries ks iss out r

theorem catchPhase_run (P : Params) (shape : List (List Nat)) (mode : Mode) (es : List (List Nat × Val)) :
    ∀ iss out un, CatchRun P shape mode es iss out un (catchPhase P shape (mode == Mode.strict) es iss out un) := by
  induction es with
  | nil => intro iss out un; exact CatchRun.done iss out un
  | cons e es ih =>
    intro iss out un
    obtain ⟨k, v⟩ := e
    by_cases hs : k ∈ shape
    · have e : catchPhase P shape (mode == Mode.strict) ((k, v) :: es) iss out un =
          catchPhase P shape (mode == Mode.strict) es iss out un := by simp [catchPhase, hs]
      rw [e]
      exact CatchRun.declared k v es iss out un _ hs (ih iss out un)
    · by_cases hp : k = protoKey
      · subst hp
        by_cases hm : mode = Mode.strict
        · have e : catchPhase P shape (mode == Mode.strict) ((protoKey, v) :: es) iss out un =
              catchPhase P shape (mode == Mode.strict) es iss out (un ++ [protoKey]) := by simp [catchPhase, hs, hm]
          rw [e]
          exact CatchRun.protoNever protoKey v es iss out un _ hs rfl hm (ih _ _ _)
        · have e : catchPhase P shape (mode == Mode.strict) ((protoKey, v) :: es) iss out un =
              catchPhase P shape (mode == Mode.strict) es iss out un := by simp [catchPhase, hs, hm]
          rw [e]
          exact CatchRun.protoSkip protoKey v es iss out un _ hs rfl hm (ih _ _ _)
      · by_cases hm : mode = Mode.strict
        · have e : catchPhase P shape (mode == Mode.strict) ((k, v) :: es) iss out un =
              catchPhase P shape (mode == Mode.strict) es iss out (un ++ [k]) := by simp [catchPhase, hs, hp, hm]
          rw [e]
          exact CatchRun.never k v es iss out un _ hs hp hm (ih _ _ _)
        · cases ha : P.catchall v with
          | raised =>
            have e : catchPhase P shape (mode == Mode.strict) ((k, v) :: es) iss out un = none := by
              simp [catchPhase, hs, hp, hm, ha]
            rw [e]
            exact CatchRun.raised k v es iss out un hs hp hm ha
          | result n w =>
            have e : catchPhase P shape (mode == Mode.strict) ((k, v) :: es) iss out un =
                catchPhase P shape (mode == Mode.strict) es (iss ++ keyIssues k n) (out ++ [(k, w)]) un := by
              simp [catchPhase, hs, hp, hm, ha, pushIssues_eq]
            rw [e]
            exact CatchRun.run k v es iss out un n w _ hs hp hm ha (ih _ _ _)

theorem catchRun_det (P : Params) (shape : List (List Nat)) (mode : Mode) (es : List (List Nat × Val))
    (iss : List Issue) (out : List (List Nat × Val)) (un : List (List Nat)) r
    (h : CatchRun P shape mode es iss out un r) : catchPhase P shape (mode == Mode.strict) es iss out un = r := by
  induction h with
  | done => rfl
  | declared k v es iss out un r hs _ ih => simpa [catchPhase, hs] using ih
  | protoNever k v es iss out un r hs hp hm _ ih => subst hp; simpa [catchPhase, hs, hm] using ih
  | protoSkip k v es iss out un r hs hp hm _ ih => subst hp; simpa [catchPhase, hs, hm] using ih
  | never k v es iss out un r hs hp hm _ ih => simpa [catchPhase, hs, hp, hm] using ih
  | raised k v es iss out un hs hp hm hr => simp [catchPhase, hs, hp, hm, hr]
  | run k v es iss out un n w r hs hp hm hr _ ih => simpa [catchPhase, hs, hp, hm, hr, pushIssues_eq] using ih

theorem catchPhase_iff (P : Params) (shape : List (List Nat)) (mode : Mode) (es : List (List Nat × Val))
    (iss : List Issue) (out : List (List Nat × Val)) (un : List (List Nat)) r :
    catchPhase P shape (mode == Mode.strict) es iss out un = r ↔ CatchRun P shape mode es iss out un r := by
  constructor
  · intro h; rw [← h]; exact catchPhase_run P shape mode es iss out un
  · exact catchRun_det P shape mode es iss out un r


theorem withUnrecognized_eq (iss : List Issue) (un : List (List Nat)) :
    withUnrecognized iss un = iss ++ (if un = [] then [] else [Issue.unrecognized un]) := by
  cases un <;> simp [withUnrecognized]

theorem parseObject_iff (P : Params) (shape : List (List Nat)) (mode : Mode) (input : Input) (o : Outcome) :
    parseObject P shape mode input = o ↔ ParsesObject P shape mode input o := by
  constructor
  · intro h
    subst h
    cases input with
    | notObject => exact ParsesObject.notObject
    | obj es =>
      have hs := shapePhase_run P es shape [] []
      cases hsp : shapePhase P es shape [] [] with
      | none =>
        rw [hsp] at hs
        have e : parseObject P shape mode (Input.obj es) = Outcome.raised := by simp [parseObject, hsp]
        rw [e]
        exact ParsesObject.shapeRaised es hs
      | some r =>
        obtain ⟨iss, out⟩ := r
        rw [hsp] at hs
        by_cases hm : mode = Mode.strip
        · by_cases hi : iss = []
          · subst hi
            have e : parseObject P shape mode (Input.obj es) = Outcome.parsed out := by
              simp [parseObject, hsp, hm, finish]
            rw [e]
            exact ParsesObject.stripParsed es out hm hs
          · have e : parseObject P shape mode (Input.obj es) = Outcome.failed iss := by
              simp [parseObject, hsp, hm, finish, hi]
            rw [e]
            exact ParsesObject.stripFailed es iss out hm hi hs
        · have hc := catchPhase_run P shape mode es iss out []
          cases hcp : catchPhase P shape (mode == Mode.strict) es iss out [] with
          | none =>
            rw [hcp] at hc
            have e : parseObject P shape mode (Input.obj es) = Outcome.raised := by
              simp [parseObject, hsp, hm, hcp]
            rw [e]
            exact ParsesObject.catchRaised es iss out hm hs hc
          | some r' =>
            obtain ⟨iss', out', un⟩ := r'
            rw [hcp] at hc
            by_cases h1 : iss' = [] ∧ un = []
            · obtain ⟨h1, h2⟩ := h1
              subst h1; subst h2
              have e : parseObject P shape mode (Input.obj es) = Outcome.parsed out' := by
                simp [parseObject, hsp, hm, hcp, finish, withUnrecognized]
              rw [e]
              exact ParsesObject.catchParsed es iss out out' hm hs hc
            · have e : parseObject P shape mode (Input.obj es) =
                  Outcome.failed (iss' ++ (if un = [] then [] else [Issue.unrecognized un])) := by
                simp only [parseObject, hsp, hm, hcp, ↓reduceIte, withUnrecognized_eq, finish]
                have hne : (iss' ++ (if un = [] then [] else [Issue.unrecognized un])).isEmpty = false := by
                  by_cases hu : un = []
                  · subst hu
                    have : iss' ≠ [] := fun h => h1 ⟨h, rfl⟩
                    cases iss' with
                    | nil => exact absurd rfl this
                    | cons a l => rfl
                  · simp [hu]
                rw [hne]
                rfl
              rw [e]
              exact ParsesObject.catchFailed es iss iss' out out' un hm h1 hs hc
  · intro h
    cases h with
    | notObject => rfl
    | shapeRaised es hs => simp [parseObject, shapeRun_det P es shape [] [] none hs]
    | stripParsed es out hm hs => simp [parseObject, shapeRun_det P es shape [] [] _ hs, hm, finish]
    | stripFailed es iss out hm hi hs =>
      simp [parseObject, shapeRun_det P es shape [] [] _ hs, hm, finish, hi]
    | catchRaised es iss out hm hs hc =>
      simp [parseObject, shapeRun_det P es shape [] [] _ hs, hm, catchRun_det P shape mode es iss out [] none hc]
    | catchParsed es iss out out' hm hs hc =>
      simp [parseObject, shapeRun_det P es shape [] [] _ hs, hm, catchRun_det P shape mode es iss out [] _ hc,
        finish, withUnrecognized]
    | catchFailed es iss iss' out out' un hm hne hs hc =>
      simp only [parseObject, shapeRun_det P es shape [] [] _ hs, hm, catchRun_det P shape mode es iss out [] _ hc,
        ↓reduceIte, withUnrecognized_eq, finish]
      have h2 : (iss' ++ (if un = [] then [] else [Issue.unrecognized un])).isEmpty = false := by
        by_cases hu : un = []
        · subst hu
          have : iss' ≠ [] := fun h => hne ⟨h, rfl⟩
          cases iss' with
          | nil => exact absurd rfl this
          | cons a l => rfl
        · simp [hu]
      rw [h2]
      rfl

/-! ## The program over answers that may be absent, tied to the program -/

theorem shapeAsked_sound (Q : Asks) (P : Params) (hA : Agrees Q P) (es : List (List Nat × Val))
    (ks : List (List Nat)) : ∀ iss out r, shapeAsked Q es ks iss out = some r → shapePhase P es ks iss out = r := by
  induction ks with
  | nil => intro iss out r h; simp [shapeAsked] at h; simp [shapePhase, h]
  | cons k ks ih =>
    intro iss out r h
    by_cases hk : k = protoKey
    · subst hk
      simp only [shapeAsked, ↓reduceIte] at h
      simp only [shapePhase, ↓reduceIte]
      exact ih _ _ _ h
    · simp only [shapeAsked, hk, ↓reduceIte] at h
      simp only [shapePhase, hk, ↓reduceIte]
      cases hq : Q.field k (valueOf (lookup es k)) with
      | none => rw [hq] at h; cases h
      | some a =>
        rw [hq] at h
        rw [hA.1 _ _ _ hq]
        cases a with
        | raised => simp at h; exact h
        | result n v => exact ih _ _ _ h

theorem shapeAsked_total (P : Params) (es : List (List Nat × Val)) (ks : List (List Nat)) :
    ∀ iss out, shapeAsked P.asks es ks iss out = some (shapePhase P es ks iss out) := by
  induction ks with
  | nil => intro iss out; rfl
  | cons k ks ih =>
    intro iss out
    by_cases hk : k = protoKey
    · subst hk
      simp only [shapeAsked, shapePhase, ↓reduceIte]
      exact ih _ _
    · simp only [shapeAsked, shapePhase, hk, ↓reduceIte, Params.asks]
      cases P.field k (valueOf (lookup es k)) with
      | raised => rfl
      | result n v => exact ih _ _

theorem catchAsked_sound (Q : Asks) (P : Params) (hA : Agrees Q P) (shape : List (List Nat)) (never : Bool)
    (es : List (List Nat × Val)) :
    ∀ iss out un r, catchAsked Q shape never es iss out un = some r → catchPhase P shape never es iss out un = r := by
  induction es with
  | nil => intro iss out un r h; simp [catchAsked] at h; simp [catchPhase, h]
  | cons e es ih =>
    intro iss out un r h
    obtain ⟨k, v⟩ := e
    by_cases hs : k ∈ shape
    · simp only [catchAsked, hs, ↓reduceIte] at h
      simp only [catchPhase, hs, ↓reduceIte]
      exact ih _ _ _ _ h
    · by_cases hp : k = protoKey
      · subst hp
        cases never
        · simp only [catchAsked, hs, ↓reduceIte, Bool.false_eq_true] at h
          simp only [catchPhase, hs, ↓reduceIte, Bool.false_eq_true]
          exact ih _ _ _ _ h
        · simp only [catchAsked, hs, ↓reduceIte] at h
          simp only [catchPhase, hs, ↓reduceIte]
          exact ih _ _ _ _ h
      · cases never
        · simp only [catchAsked, hs, hp, ↓reduceIte, Bool.false_eq_true] at h
          simp only [catchPhase, hs, hp, ↓reduceIte, Bool.false_eq_true]
          cases hq : Q.catchall v with
          | none => rw [hq] at h; cases h
          | some a =>
            rw [hq] at h
            rw [hA.2 _ _ hq]
            cases a with
            | raised => simp at h; exact h
            | result n w => exact ih _ _ _ _ h
        · simp only [catchAsked, hs, hp, ↓reduceIte] at h
          simp only [catchPhase, hs, hp, ↓reduceIte]
          exact ih _ _ _ _ h

theorem catchAsked_total (P : Params) (shape : List (List Nat)) (never : Bool) (es : List (List Nat × Val)) :
    ∀ iss out un, catchAsked P.asks shape never es iss out un = some (catchPhase P shape never es iss out un) := by
  induction es with
  | nil => intro iss out un; rfl
  | cons e es ih =>
    intro iss out un
    obtain ⟨k, v⟩ := e
    by_cases hs : k ∈ shape
    · simp only [catchAsked, catchPhase, hs, ↓reduceIte]
      exact ih _ _ _
    · by_cases hp : k = protoKey
      · subst hp
        cases never
        · simp only [catchAsked, catchPhase, hs, ↓reduceIte, Bool.false_eq_true]
          exact ih _ _ _
        · simp only [catchAsked, catchPhase, hs, ↓reduceIte]
          exact ih _ _ _
      · cases never
        · simp only [catchAsked, catchPhase, hs, hp, ↓reduceIte, Bool.false_eq_true, Params.asks]
          cases P.catchall v with
          | raised => rfl
          | result n w => exact ih _ _ _
        · simp only [catchAsked, catchPhase, hs, hp, ↓reduceIte]
          exact ih _ _ _

theorem parseObjectAsked_sound (P : Params) (Q : Asks) (shape : List (List Nat)) (mode : Mode) (input : Input)
    (o : Outcome) (h : parseObjectAsked Q shape mode input = some o)
    (hA : Agrees Q P) : parseObject P shape mode input = o := by
  cases input with
  | notObject => simp [parseObjectAsked] at h; simp [parseObject, h]
  | obj es =>
    simp only [parseObjectAsked] at h
    simp only [parseObject]
    cases hq : shapeAsked Q es shape [] [] with
    | none => rw [hq] at h; cases h
    | some r =>
      rw [hq] at h
      rw [shapeAsked_sound Q P hA es shape [] [] r hq]
      cases r with
      | none => simp at h; exact h
      | some r =>
        obtain ⟨iss, out⟩ := r
        simp only at h ⊢
        by_cases hm : mode = Mode.strip
        · simp only [hm, ↓reduceIte] at h ⊢
          simp at h; exact h
        · simp only [hm, ↓reduceIte] at h ⊢
          cases hc : catchAsked Q shape (mode == Mode.strict) es iss out [] with
          | none => rw [hc] at h; cases h
          | some c =>
            rw [hc] at h
            rw [catchAsked_sound Q P hA shape _ es iss out [] c hc]
            cases c with
            | none => simp at h; exact h
            | some c =>
              obtain ⟨iss', out', un⟩ := c
              simp at h; exact h

theorem parseObjectAsked_total (P : Params) (shape : List (List Nat)) (mode : Mode) (input : Input) :
    parseObjectAsked P.asks shape mode input = some (parseObject P shape mode input) := by
  cases input with
  | notObject => rfl
  | obj es =>
    simp only [parseObjectAsked, parseObject, shapeAsked_total]
    cases shapePhase P es shape [] [] with
    | none => rfl
    | some r =>
      obtain ⟨iss, out⟩ := r
      by_cases hm : mode = Mode.strip
      · simp [hm]
      · simp only [hm, ↓reduceIte, catchAsked_total]
        cases catchPhase P shape (mode == Mode.strict) es iss out [] with
        | none => rfl
        | some c => rfl

-- a helper for parseObjectRun_sound: an answer the table gives is one of its rows
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t := by
  induction t with
  | nil => simp [ask] at h
  | cons row r ih =>
    obtain ⟨k', a'⟩ := row
    by_cases hk : k' = k
    · subst hk
      simp [ask] at h
      subst h
      exact List.mem_cons_self
    · simp [ask, hk] at h
      exact List.mem_cons_of_mem _ (ih h)

theorem parseObjectRun_sound (P : Params) (shape : List (List Nat)) (mode : Mode) (input : Input)
    (field : List ((List Nat × Val) × Ans)) (catchall : List (Val × Ans)) (o : Outcome)
    (h : parseObjectRun shape mode input field catchall = some o) (hC : Covers field catchall P) :
    parseObject P shape mode input = o := by
  refine parseObjectAsked_sound P _ shape mode input o h ⟨?_, ?_⟩
  · intro k v a hq
    exact hC.1 k v a (ask_mem field (k, v) a hq)
  · intro v a hq
    exact hC.2 v a (ask_mem catchall v a hq)

/-! ## Lemmas per loop for the named properties -/

theorem lookup_isSome_mem (es : List (List Nat × Val)) (k : List Nat) (h : (lookup es k).isSome = true) :
    k ∈ es.map Prod.fst := by
  by_cases hm : k ∈ es.map Prod.fst
  · exact hm
  · rw [(lookup_none_iff es k).2 hm] at h
    cases h

theorem pushIssues_nil (iss : List Issue) (k : List Nat) (n : Nat) (h : pushIssues iss k n = []) :
    iss = [] ∧ n = 0 := by
  rw [pushIssues_eq] at h
  simp only [List.append_eq_nil_iff, keyIssues, List.map_eq_nil_iff, List.range_eq_nil] at h
  exact h

theorem shape_empty_present (P : Params) (es : List (List Nat × Val)) (ks : List (List Nat)) :
    ∀ iss out iss' out', shapePhase P es ks iss out = some (iss', out') → iss' = [] →
      iss = [] ∧ ∀ k ∈ ks, k ≠ protoKey → k ∈ es.map Prod.fst := by
  induction ks with
  | nil => intro iss out iss' out' h he; simp [shapePhase] at h; exact ⟨h.1 ▸ he, by simp⟩
  | cons k ks ih =>
    intro iss out iss' out' h he
    by_cases hk : k = protoKey
    · subst hk
      simp only [shapePhase, ↓reduceIte] at h
      obtain ⟨h1, h2⟩ := ih _ _ _ _ h he
      refine ⟨h1, ?_⟩
      intro j hj hjp
      cases List.mem_cons.1 hj with
      | inl hj => exact absurd hj hjp
      | inr hj => exact h2 j hj hjp
    · simp only [shapePhase, hk, ↓reduceIte] at h
      cases ha : P.field k (valueOf (lookup es k)) with
      | raised => rw [ha] at h; cases h
      | result n v =>
        rw [ha] at h
        obtain ⟨h1, h2⟩ := ih _ _ _ _ h he
        have hp : (lookup es k).isSome = true := by
          cases hl : (lookup es k).isSome with
          | true => rfl
          | false =>
            exfalso
            simp only [shapeIssues, hl] at h1
            by_cases hn : n = 0
            · simp [hn] at h1
            · simp only [Bool.not_false, Bool.true_and, beq_iff_eq, hn, ↓reduceIte] at h1
              exact hn (pushIssues_nil _ _ _ h1).2
        have hpush : pushIssues iss k n = [] := by
          simp only [shapeIssues, hp, Bool.not_true, Bool.false_and, Bool.false_eq_true, ↓reduceIte] at h1
          exact h1
        refine ⟨(pushIssues_nil _ _ _ hpush).1, ?_⟩
        intro j hj hjp
        cases List.mem_cons.1 hj with
        | inl hj =>
          subst hj
          exact lookup_isSome_mem es j hp
        | inr hj => exact h2 j hj hjp

theorem shape_keys (P : Params) (es : List (List Nat × Val)) (ks : List (List Nat)) :
    ∀ iss out iss' out', shapePhase P es ks iss out = some (iss', out') →
      out'.map Prod.fst = out.map Prod.fst ++
        ks.filter (fun k => decide (k ≠ protoKey) && decide (k ∈ es.map Prod.fst)) := by
  induction ks with
  | nil => intro iss out iss' out' h; simp [shapePhase] at h; simp [h.2]
  | cons k ks ih =>
    intro iss out iss' out' h
    by_cases hk : k = protoKey
    · subst hk
      simp only [shapePhase, ↓reduceIte] at h
      rw [ih _ _ _ _ h]
      simp
    · simp only [shapePhase, hk, ↓reduceIte] at h
      cases ha : P.field k (valueOf (lookup es k)) with
      | raised => rw [ha] at h; cases h
      | result n v =>
        rw [ha] at h
        rw [ih _ _ _ _ h]
        cases hl : lookup es k with
        | none =>
          have hn := (lookup_none_iff es k).1 hl
          simp [shapeOut, hk, hn]
        | some w =>
          have hn : k ∈ es.map Prod.fst := lookup_isSome_mem es k (by rw [hl]; rfl)
          simp [shapeOut, hk, hn]

theorem catch_prefix (P : Params) (shape : List (List Nat)) (never : Bool) (es : List (List Nat × Val)) :
    ∀ iss out un iss' out' un', catchPhase P shape never es iss out un = some (iss', out', un') →
      (∃ t, iss' = iss ++ t) ∧ ∀ x ∈ un, x ∈ un' := by
  induction es with
  | nil =>
    intro iss out un iss' out' un' h
    simp [catchPhase] at h
    obtain ⟨h1, -, h3⟩ := h
    exact ⟨⟨[], by simp [h1]⟩, fun x hx => h3 ▸ hx⟩
  | cons e es ih =>
    intro iss out un iss' out' un' h
    obtain ⟨k, v⟩ := e
    have grow : ∀ x ∈ un, x ∈ un ++ [k] := fun x hx => List.mem_append_left _ hx
    by_cases hs : k ∈ shape
    · simp only [catchPhase, hs, ↓reduceIte] at h
      exact ih _ _ _ _ _ _ h
    · by_cases hp : k = protoKey
      · subst hp
        cases never
        · simp only [catchPhase, hs, ↓reduceIte, Bool.false_eq_true] at h
          exact ih _ _ _ _ _ _ h
        · simp only [catchPhase, hs, ↓reduceIte] at h
          obtain ⟨h1, h2⟩ := ih _ _ _ _ _ _ h
          exact ⟨h1, fun x hx => h2 x (List.mem_append_left _ hx)⟩
      · cases never
        · simp only [catchPhase, hs, hp, ↓reduceIte, Bool.false_eq_true] at h
          cases ha : P.catchall v with
          | raised => rw [ha] at h; cases h
          | result n w =>
            rw [ha] at h
            obtain ⟨⟨t, ht⟩, h2⟩ := ih _ _ _ _ _ _ h
            refine ⟨⟨keyIssues k n ++ t, ?_⟩, h2⟩
            rw [ht, pushIssues_eq, List.append_assoc]
        · simp only [catchPhase, hs, hp, ↓reduceIte] at h
          obtain ⟨h1, h2⟩ := ih _ _ _ _ _ _ h
          exact ⟨h1, fun x hx => h2 x (grow x hx)⟩

theorem catch_keys_other (P : Params) (shape : List (List Nat)) (es : List (List Nat × Val)) :
    ∀ iss out un iss' out' un', catchPhase P shape false es iss out un = some (iss', out', un') →
      out'.map Prod.fst = out.map Prod.fst ++
        (es.map Prod.fst).filter (fun k => decide (k ∉ shape) && decide (k ≠ protoKey)) := by
  induction es with
  | nil => intro iss out un iss' out' un' h; simp [catchPhase] at h; simp [h.2.1]
  | cons e es ih =>
    intro iss out un iss' out' un' h
    obtain ⟨k, v⟩ := e
    by_cases hs : k ∈ shape
    · simp only [catchPhase, hs, ↓reduceIte] at h
      rw [ih _ _ _ _ _ _ h]
      simp [hs]
    · by_cases hp : k = protoKey
      · subst hp
        simp only [catchPhase, hs, ↓reduceIte, Bool.false_eq_true] at h
        rw [ih _ _ _ _ _ _ h]
        simp
      · simp only [catchPhase, hs, hp, ↓reduceIte, Bool.false_eq_true] at h
        cases ha : P.catchall v with
        | raised => rw [ha] at h; cases h
        | result n w =>
          rw [ha] at h
          rw [ih _ _ _ _ _ _ h]
          simp [hs, hp]

theorem catch_keys_strict (P : Params) (shape : List (List Nat)) (es : List (List Nat × Val)) :
    ∀ iss out un iss' out' un', catchPhase P shape true es iss out un = some (iss', out', un') →
      out' = out ∧ iss' = iss ∧ ∀ e ∈ es, e.1 ∉ shape → e.1 ∈ un' := by
  induction es with
  | nil => intro iss out un iss' out' un' h; simp [catchPhase] at h; exact ⟨h.2.1.symm, h.1.symm, by simp⟩
  | cons e es ih =>
    intro iss out un iss' out' un' h
    obtain ⟨k, v⟩ := e
    by_cases hs : k ∈ shape
    · simp only [catchPhase, hs, ↓reduceIte] at h
      obtain ⟨h1, h2, h3⟩ := ih _ _ _ _ _ _ h
      refine ⟨h1, h2, ?_⟩
      intro e he hes
      cases List.mem_cons.1 he with
      | inl he => subst he; exact absurd hs hes
      | inr he => exact h3 e he hes
    · have step : catchPhase P shape true es iss out (un ++ [k]) = some (iss', out', un') := by
        by_cases hp : k = protoKey
        · subst hp; simpa [catchPhase, hs] using h
        · simpa [catchPhase, hs, hp] using h
      obtain ⟨h1, h2, h3⟩ := ih _ _ _ _ _ _ step
      refine ⟨h1, h2, ?_⟩
      intro e he hes
      cases List.mem_cons.1 he with
      | inl he =>
        subst he
        exact (catch_prefix P shape true es iss out (un ++ [k]) iss' out' un' step).2 k (by simp)
      | inr he => exact h3 e he hes

theorem finish_parsed (iss : List Issue) (out out' : List (List Nat × Val)) (h : finish iss out = Outcome.parsed out') :
    iss = [] ∧ out = out' := by
  cases iss with
  | nil => simp [finish] at h; exact ⟨rfl, h⟩
  | cons a l => simp [finish] at h

theorem withUnrecognized_nil (iss : List Issue) (un : List (List Nat)) (h : withUnrecognized iss un = []) :
    iss = [] ∧ un = [] := by
  cases un with
  | nil => simp [withUnrecognized] at h; exact ⟨h, rfl⟩
  | cons a l => simp [withUnrecognized] at h

theorem parsed_cases (P : Params) (shape : List (List Nat)) (mode : Mode) (es : List (List Nat × Val))
    (out : List (List Nat × Val)) (h : parseObject P shape mode (Input.obj es) = Outcome.parsed out) :
    ∃ iss o1, shapePhase P es shape [] [] = some (iss, o1) ∧
      ((mode = Mode.strip ∧ iss = [] ∧ o1 = out) ∨
       (mode ≠ Mode.strip ∧ ∃ un, catchPhase P shape (mode == Mode.strict) es iss o1 [] = some ([], out, un) ∧
         un = [])) := by
  simp only [parseObject] at h
  cases hs : shapePhase P es shape [] [] with
  | none => rw [hs] at h; cases h
  | some r =>
    obtain ⟨iss, o1⟩ := r
    rw [hs] at h
    refine ⟨iss, o1, rfl, ?_⟩
    by_cases hm : mode = Mode.strip
    · simp only [hm, ↓reduceIte] at h
      exact Or.inl ⟨hm, finish_parsed _ _ _ h⟩
    · simp only [hm, ↓reduceIte] at h
      cases hc : catchPhase P shape (mode == Mode.strict) es iss o1 [] with
      | none => rw [hc] at h; cases h
      | some c =>
        obtain ⟨iss', out', un⟩ := c
        rw [hc] at h
        obtain ⟨h1, h2⟩ := finish_parsed _ _ _ h
        obtain ⟨h3, h4⟩ := withUnrecognized_nil _ _ h1
        subst h2; subst h3
        exact Or.inr ⟨hm, un, rfl, h4⟩

/-! ## The named properties -/

theorem parsed_declared_present (P : Params) (shape : List (List Nat)) (mode : Mode)
    (entries : List (List Nat × Val)) (out : List (List Nat × Val))
    (h : parseObject P shape mode (Input.obj entries) = Outcome.parsed out)
    (k : List Nat) (hk : k ∈ shape) (hp : k ≠ protoKey) : k ∈ entries.map Prod.fst := by
  obtain ⟨iss, o1, hs, hc⟩ := parsed_cases P shape mode entries out h
  have hiss : iss = [] := by
    cases hc with
    | inl hc => exact hc.2.1
    | inr hc =>
      obtain ⟨_, un, hcp, _⟩ := hc
      obtain ⟨⟨t, ht⟩, _⟩ := catch_prefix P shape _ entries iss o1 [] [] out un hcp
      exact (List.append_eq_nil_iff.1 ht.symm).1
  exact (shape_empty_present P entries shape [] [] iss o1 hs hiss).2 k hk hp

theorem parsed_keys (P : Params) (shape : List (List Nat)) (mode : Mode)
    (entries : List (List Nat × Val)) (out : List (List Nat × Val))
    (h : parseObject P shape mode (Input.obj entries) = Outcome.parsed out) :
    out.map Prod.fst =
      shape.filter (fun k => decide (k ≠ protoKey) && decide (k ∈ entries.map Prod.fst)) ++
      (if mode = Mode.other then
         (entries.map Prod.fst).filter (fun k => decide (k ∉ shape) && decide (k ≠ protoKey))
       else []) := by
  obtain ⟨iss, o1, hs, hc⟩ := parsed_cases P shape mode entries out h
  have hk := shape_keys P entries shape [] [] iss o1 hs
  simp only [List.map_nil, List.nil_append] at hk
  cases hc with
  | inl hc =>
    obtain ⟨hm, _, ho⟩ := hc
    subst hm; subst ho
    simp [hk]
  | inr hc =>
    obtain ⟨hm, un, hcp, _⟩ := hc
    by_cases ho : mode = Mode.other
    · subst ho
      have := catch_keys_other P shape entries iss o1 [] [] out un hcp
      simp only [this, hk, ↓reduceIte]
    · have hst : mode = Mode.strict := by
        cases mode with
        | strip => exact absurd rfl hm
        | strict => rfl
        | other => exact absurd rfl ho
      subst hst
      have := (catch_keys_strict P shape entries iss o1 [] [] out un hcp).1
      subst this
      simp [hk]

theorem proto_never_out (P : Params) (shape : List (List Nat)) (mode : Mode)
    (entries : List (List Nat × Val)) (out : List (List Nat × Val))
    (h : parseObject P shape mode (Input.obj entries) = Outcome.parsed out) :
    protoKey ∉ out.map Prod.fst := by
  rw [parsed_keys P shape mode entries out h]
  by_cases ho : mode = Mode.other
  · simp [ho, List.mem_filter]
  · simp [ho, List.mem_filter]

theorem strict_unknown_not_parsed (P : Params) (shape : List (List Nat))
    (entries : List (List Nat × Val)) (k : List Nat) (v : Val)
    (hm : (k, v) ∈ entries) (hk : k ∉ shape) (out : List (List Nat × Val)) :
    parseObject P shape Mode.strict (Input.obj entries) ≠ Outcome.parsed out := by
  intro h
  obtain ⟨iss, o1, _, hc⟩ := parsed_cases P shape Mode.strict entries out h
  cases hc with
  | inl hc => cases hc.1
  | inr hc =>
    obtain ⟨_, un, hcp, hun⟩ := hc
    have := (catch_keys_strict P shape entries iss o1 [] [] out un hcp).2.2 (k, v) hm hk
    rw [hun] at this
    cases this

theorem lookup_filter (es : List (List Nat × Val)) (shape : List (List Nat)) (k : List Nat) (hk : k ∈ shape) :
    lookup (es.filter (fun e => decide (e.1 ∈ shape))) k = lookup es k := by
  induction es with
  | nil => rfl
  | cons e r ih =>
    obtain ⟨k', v⟩ := e
    by_cases hs : k' ∈ shape
    · by_cases he : k' = k
      · subst he
        simp [hs, lookup]
      · simp [hs, lookup, he, ih]
    · have he : k' ≠ k := fun he => hs (he ▸ hk)
      simp [hs, lookup, he, ih]

theorem shape_reads_declared (P : Params) (es : List (List Nat × Val)) (shape : List (List Nat))
    (ks : List (List Nat)) (hks : ∀ k ∈ ks, k ∈ shape) :
    ∀ iss out, shapePhase P es ks iss out =
      shapePhase P (es.filter (fun e => decide (e.1 ∈ shape))) ks iss out := by
  induction ks with
  | nil => intro iss out; rfl
  | cons k ks ih =>
    intro iss out
    have hrest : ∀ j ∈ ks, j ∈ shape := fun j hj => hks j (List.mem_cons_of_mem _ hj)
    have hl := lookup_filter es shape k (hks k List.mem_cons_self)
    simp only [shapePhase, hl]
    by_cases hk : k = protoKey
    · simp only [hk, ↓reduceIte]
      exact ih hrest _ _
    · simp only [hk, ↓reduceIte]
      cases P.field k (valueOf (lookup es k)) with
      | raised => rfl
      | result n v => exact ih hrest _ _

-- stretch
theorem strip_ignores_unknown (P : Params) (shape : List (List Nat)) (entries : List (List Nat × Val)) :
    parseObject P shape Mode.strip (Input.obj entries) =
      parseObject P shape Mode.strip (Input.obj (entries.filter (fun e => decide (e.1 ∈ shape)))) := by
  simp only [parseObject]
  rw [shape_reads_declared P entries shape shape (fun k hk => hk) [] []]
  cases shapePhase P (entries.filter (fun e => decide (e.1 ∈ shape))) shape [] [] with
  | none => rfl
  | some r => rfl

end Assure.ZodObjectKeys
