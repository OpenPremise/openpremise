/- The neutral types of a footing: values, records, the log, the ask tree, and the one run of a tree against a
log. -/
namespace Assure.Footing

/-- A value over the closed set: null, a Boolean, an integer, a string by its code points, a byte string, a list,
a tuple, an object with string keys in the record's order; any other value is its type's full name alone. -/
inductive Value where
  | null
  | bool (b : Bool)
  | int (i : Int)
  | str (codePoints : List Nat)
  | bytes (b : List UInt8)
  | list (items : List Value)
  | tuple (items : List Value)
  | object (fields : List (List Nat × Value))
  | other (typeName : String)

/-- True exactly when two values are equal: the same constructor with equal fields, value by value, order counting.
Defined by structural recursion over the first value and over the lists it holds; every match lists each case. -/
def Value.decEq : Value → Value → Bool
  | Value.null, b =>
    match b with
    | Value.null => true
    | Value.bool _ => false
    | Value.int _ => false
    | Value.str _ => false
    | Value.bytes _ => false
    | Value.list _ => false
    | Value.tuple _ => false
    | Value.object _ => false
    | Value.other _ => false
  | Value.bool x, b =>
    match b with
    | Value.null => false
    | Value.bool y => decide (x = y)
    | Value.int _ => false
    | Value.str _ => false
    | Value.bytes _ => false
    | Value.list _ => false
    | Value.tuple _ => false
    | Value.object _ => false
    | Value.other _ => false
  | Value.int x, b =>
    match b with
    | Value.null => false
    | Value.bool _ => false
    | Value.int y => decide (x = y)
    | Value.str _ => false
    | Value.bytes _ => false
    | Value.list _ => false
    | Value.tuple _ => false
    | Value.object _ => false
    | Value.other _ => false
  | Value.str x, b =>
    match b with
    | Value.null => false
    | Value.bool _ => false
    | Value.int _ => false
    | Value.str y => decide (x = y)
    | Value.bytes _ => false
    | Value.list _ => false
    | Value.tuple _ => false
    | Value.object _ => false
    | Value.other _ => false
  | Value.bytes x, b =>
    match b with
    | Value.null => false
    | Value.bool _ => false
    | Value.int _ => false
    | Value.str _ => false
    | Value.bytes y => decide (x = y)
    | Value.list _ => false
    | Value.tuple _ => false
    | Value.object _ => false
    | Value.other _ => false
  | Value.list x, b =>
    match b with
    | Value.null => false
    | Value.bool _ => false
    | Value.int _ => false
    | Value.str _ => false
    | Value.bytes _ => false
    | Value.list y => decList x y
    | Value.tuple _ => false
    | Value.object _ => false
    | Value.other _ => false
  | Value.tuple x, b =>
    match b with
    | Value.null => false
    | Value.bool _ => false
    | Value.int _ => false
    | Value.str _ => false
    | Value.bytes _ => false
    | Value.list _ => false
    | Value.tuple y => decList x y
    | Value.object _ => false
    | Value.other _ => false
  | Value.object x, b =>
    match b with
    | Value.null => false
    | Value.bool _ => false
    | Value.int _ => false
    | Value.str _ => false
    | Value.bytes _ => false
    | Value.list _ => false
    | Value.tuple _ => false
    | Value.object y => decFields x y
    | Value.other _ => false
  | Value.other x, b =>
    match b with
    | Value.null => false
    | Value.bool _ => false
    | Value.int _ => false
    | Value.str _ => false
    | Value.bytes _ => false
    | Value.list _ => false
    | Value.tuple _ => false
    | Value.object _ => false
    | Value.other y => decide (x = y)
  termination_by structural v _ => v
  where
    decList : List Value → List Value → Bool
      | [], ys =>
        match ys with
        | [] => true
        | _ :: _ => false
      | x :: xs, ys =>
        match ys with
        | [] => false
        | y :: ys => Value.decEq x y && decList xs ys
      termination_by structural xs _ => xs
    decFields : List (List Nat × Value) → List (List Nat × Value) → Bool
      | [], ys =>
        match ys with
        | [] => true
        | _ :: _ => false
      | (k, x) :: xs, ys =>
        match ys with
        | [] => false
        | (l, y) :: ys => decide (k = l) && Value.decEq x y && decFields xs ys
      termination_by structural xs _ => xs

/-- `Value.decEq` answers true exactly for two equal values. -/
theorem Value.decEq_iff : (a b : Value) → (Value.decEq a b = true ↔ a = b)
  | Value.null, b => by cases b <;> simp [Value.decEq]
  | Value.bool x, b => by cases b <;> simp [Value.decEq]
  | Value.int x, b => by cases b <;> simp [Value.decEq]
  | Value.str x, b => by cases b <;> simp [Value.decEq]
  | Value.bytes x, b => by cases b <;> simp [Value.decEq]
  | Value.list xs, b => by
      cases b with
      | list ys => simp only [Value.decEq, Value.list.injEq]; exact listIff xs ys
      | _ => simp [Value.decEq]
  | Value.tuple xs, b => by
      cases b with
      | tuple ys => simp only [Value.decEq, Value.tuple.injEq]; exact listIff xs ys
      | _ => simp [Value.decEq]
  | Value.object xs, b => by
      cases b with
      | object ys => simp only [Value.decEq, Value.object.injEq]; exact fieldsIff xs ys
      | _ => simp [Value.decEq]
  | Value.other x, b => by cases b <;> simp [Value.decEq]
  termination_by structural a _ => a
  where
    listIff : (xs ys : List Value) → (Value.decEq.decList xs ys = true ↔ xs = ys)
      | [], [] => by simp [Value.decEq.decList]
      | [], _ :: _ => by simp [Value.decEq.decList]
      | _ :: _, [] => by simp [Value.decEq.decList]
      | x :: xs, y :: ys => by
          simp only [Value.decEq.decList, Bool.and_eq_true, List.cons.injEq]
          rw [Value.decEq_iff x y, listIff xs ys]
      termination_by structural xs _ => xs
    fieldsIff : (xs ys : List (List Nat × Value)) → (Value.decEq.decFields xs ys = true ↔ xs = ys)
      | [], [] => by simp [Value.decEq.decFields]
      | [], _ :: _ => by simp [Value.decEq.decFields]
      | _ :: _, [] => by simp [Value.decEq.decFields]
      | (k, x) :: xs, (l, y) :: ys => by
          simp only [Value.decEq.decFields, Bool.and_eq_true, decide_eq_true_eq, List.cons.injEq, Prod.mk.injEq]
          rw [Value.decEq_iff x y, fieldsIff xs ys, and_assoc]
      termination_by structural xs _ => xs

/-- Decidable equality of values, made from `Value.decEq` and `Value.decEq_iff`. -/
instance : DecidableEq Value := fun a b => decidable_of_iff (Value.decEq a b = true) (Value.decEq_iff a b)

/-- An argument of a call: by position, or by keyword with its name. -/
inductive Arg where
  | pos (v : Value)
  | kw (name : String) (v : Value)
  deriving DecidableEq

/-- A raise: the full name of what was raised, its arguments, its own attributes sorted by name, and the place in
the log of the recorded call that raised that same object, or none. -/
structure Raise where
  className : String
  args : List Value
  attrs : List (String × Value)
  raisedAt : Option Nat
  deriving DecidableEq

/-- The forms a record takes: a return, a raise, and the two promise forms, settled and rejected. -/
inductive Form where
  | returned (v : Value)
  | raised (r : Raise)
  | settled (v : Value)
  | rejected (r : Raise)
  deriving DecidableEq

/-- A warning a call gave: its category's full name and its message by code points. -/
structure Warning where
  category : String
  message : List Nat
  deriving DecidableEq

/-- The record of a call: its form and the warnings it gave, in order. -/
structure Record where
  form : Form
  warnings : List Warning
  deriving DecidableEq

/-- Who made a recorded call: a function of the release, one outside it, or not read on this runtime. -/
inductive CalledFrom where
  | release
  | outside
  | notRead

/-- One row of the log for a recorded function: its full name, its arguments, its answer, and who called it. -/
structure Call where
  function : String
  args : List Arg
  answer : Record
  called_from : CalledFrom

/-- True exactly when two values are the same constructor with the same fields, value by value, order counting. -/
def Value.same : Value → Value → Bool
  | Value.null, Value.null => true
  | Value.bool a, Value.bool b => a == b
  | Value.int a, Value.int b => a == b
  | Value.str a, Value.str b => a == b
  | Value.bytes a, Value.bytes b => a == b
  | Value.list a, Value.list b => sameList a b
  | Value.tuple a, Value.tuple b => sameList a b
  | Value.object a, Value.object b => sameFields a b
  | Value.other a, Value.other b => a == b
  | _, _ => false
  where
    sameList : List Value → List Value → Bool
      | [], [] => true
      | x :: xs, y :: ys => Value.same x y && sameList xs ys
      | _, _ => false
    sameFields : List (List Nat × Value) → List (List Nat × Value) → Bool
      | [], [] => true
      | (k, x) :: xs, (l, y) :: ys => k == l && Value.same x y && sameFields xs ys
      | _, _ => false

/-- True exactly when two argument lists have the same length and each pair is the same kind, with the same
keyword name where it has one, and the same value; keyword order counts. -/
def sameArgs : List Arg → List Arg → Bool
  | [], [] => true
  | Arg.pos x :: xs, Arg.pos y :: ys => Value.same x y && sameArgs xs ys
  | Arg.kw m x :: xs, Arg.kw n y :: ys => m == n && Value.same x y && sameArgs xs ys
  | _, _ => false

/-- A form with the place of its raise set to none; a return or a settled value is given back unchanged. -/
def Form.unplaced : Form → Form
  | Form.raised r => Form.raised { r with raisedAt := none }
  | Form.rejected r => Form.rejected { r with raisedAt := none }
  | f => f

/-- A record with the place of its raise set to none, its warnings unchanged. -/
def Record.unplaced (r : Record) : Record :=
  { r with form := r.form.unplaced }

/-- One sequence of a stand-in's rows: the stand-in's name, the receiver's label or none, and its rows'
arguments, callers and answers in the order the release asked. -/
structure StandIn where
  name : String
  receiver : Option Nat
  rows : List (List Arg × CalledFrom × Record)

/-- The log of a case: the recorded functions' rows in the log's order, and one sequence for each stand-in name
and receiver. -/
structure Log where
  calls : List Call
  standIns : List StandIn

/-- The answer of the first row, in the log's order, with this name and these arguments, or none. -/
def answerOf : List Call → String → List Arg → Option Record
  | [], _, _ => none
  | c :: rest, function, args =>
    if c.function == function && sameArgs c.args args then some c.answer else answerOf rest function args

/-- The place of the first sequence with this name and this receiver, or none. -/
def standInIndex : List StandIn → String → Option Nat → Option Nat
  | [], _, _ => none
  | s :: rest, function, receiver =>
    if s.name == function && s.receiver == receiver then some 0
    else (standInIndex rest function receiver).map (fun k => k + 1)

/-- The row of sequence i at the place given by the count of its rows handed out so far, or none where the
sequence or the row is not there. -/
def nextRow (log : Log) (handed : List Nat) (i : Nat) : Option (List Arg × CalledFrom × Record) :=
  match log.standIns.drop i |>.head? with
  | some s => (s.rows.drop (handed.getD i 0)).head?
  | none => none

/-- An ask tree over an outcome type: an outcome, or a question with a function's name, a receiver's label or
none, and arguments, together with what to do with its answer. -/
inductive AskTree (Outcome : Type) where
  | done (outcome : Outcome)
  | ask (function : String) (receiver : Option Nat) (args : List Arg) (next : Record → AskTree Outcome)

/-- The run of a tree against a log, carrying for each stand-in sequence how many of its rows were handed out;
none where a question finds no row. A count list shorter than the list of sequences is read with 0 at each
missing place, and setting a count at a missing place lengthens the list to hold it. -/
def runWith {Outcome : Type} (log : Log) : List Nat → AskTree Outcome → Option Outcome
  | _, AskTree.done o => some o
  | handed, AskTree.ask f r a next =>
    match standInIndex log.standIns f r with
    | some i =>
      match nextRow log handed i with
      | some (b, _, ans) =>
        if sameArgs b a then
          runWith log
            ((handed ++ List.replicate (log.standIns.length - handed.length) 0).set i (handed.getD i 0 + 1))
            (next ans.unplaced)
        else none
      | none => none
    | none =>
      match answerOf log.calls f a with
      | some ans => runWith log handed (next ans.unplaced)
      | none => none

/-- The one run of an ask tree against a log, with no stand-in row handed out at its start. It does not read
any row's called_from field. -/
def run {Outcome : Type} (log : Log) (t : AskTree Outcome) : Option Outcome :=
  runWith log (log.standIns.map (fun _ => 0)) t

/-- A tree that is an outcome runs to that outcome. -/
theorem run_done {Outcome : Type} (log : Log) (o : Outcome) : run log (AskTree.done o) = some o := rfl

/-- A question against a log with no recorded row and no stand-in sequence ends the run with no outcome. -/
theorem run_miss {Outcome : Type} (function : String) (receiver : Option Nat) (args : List Arg)
    (next : Record → AskTree Outcome) : run (Log.mk [] []) (AskTree.ask function receiver args next) = none := rfl

/-- One case of `runWith`, stated whole below. -/
theorem runWith_counts :
    runWith (Log.mk [] [StandIn.mk "s" none
      [([], CalledFrom.release, Record.mk (Form.returned (Value.int 1)) []),
       ([], CalledFrom.release, Record.mk (Form.returned (Value.int 2)) [])]]) []
      (AskTree.ask "s" none [] (fun r1 => AskTree.ask "s" none [] (fun r2 => AskTree.done (r1.form, r2.form))))
      = some (Form.returned (Value.int 1), Form.returned (Value.int 2)) := rfl

end Assure.Footing
