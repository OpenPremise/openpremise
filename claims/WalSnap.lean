/-
WalSnap: a model of what reads return when one reader connection and one writer
connection share an SQLite database in WAL mode.
A model written for this build by model sessions, for the runtime differential of
tools/diff_oracle_v2.py. The module defines no program entry point: the differential and the
red-team judge each append their own driver, which parses the schedule and calls the bound
decision function WalSnap.readsLatest by name. Core Lean only.

The database is three keys (1, 2, 3), each holding a value or nothing. The reader's
transaction is deferred: its snapshot is taken by its first read, not by its BEGIN.
The writer's transaction is immediate; its writes are seen by itself only until COMMIT.
-/
namespace WalSnap

/-- A database state: the value held by each key, if any. -/
abbrev Db := Nat → Option Nat

/-- The state with key `k` set to `v`. -/
def Db.set (d : Db) (k : Nat) (v : Option Nat) : Db := fun j => if j == k then v else d j

/-- The reader: outside a transaction, inside one before its first read, or holding a snapshot. -/
inductive Reader where
  | idle
  | begun
  | snap (d : Db)

/-- The operations of a schedule. -/
inductive Op where
  | rBegin
  | rRead (k : Nat)
  | rEnd
  | wBegin
  | wWrite (k v : Nat)
  | wDelete (k : Nat)
  | wRead (k : Nat)
  | wCommit
  | wRollback
  | checkpoint

/-- What a read returns. A reader read also carries the latest committed value at that moment. -/
inductive Obs where
  | r (v latest : Option Nat)
  | w (v : Option Nat)

structure St where
  committed : Db
  reader : Reader
  pending : Option Db

/-- One operation: the next state and the read it returns, if it is a read. -/
def step (s : St) : Op → St × Option Obs
  | .rBegin => ({ s with reader := .begun }, none)
  | .rRead k =>
    match s.reader with
    | .idle => (s, some (.r (s.committed k) (s.committed k)))
    | .begun => ({ s with reader := .snap s.committed }, some (.r (s.committed k) (s.committed k)))
    | .snap d => (s, some (.r (d k) (s.committed k)))
  | .rEnd => ({ s with reader := .idle }, none)
  | .wBegin => ({ s with pending := some s.committed }, none)
  | .wWrite k v =>
    match s.pending with
    | none => ({ s with committed := s.committed.set k (some v) }, none)
    | some p => ({ s with pending := some (p.set k (some v)) }, none)
  | .wDelete k =>
    match s.pending with
    | none => ({ s with committed := s.committed.set k none }, none)
    | some p => ({ s with pending := some (p.set k none) }, none)
  | .wRead k =>
    match s.pending with
    | none => (s, some (.w (s.committed k)))
    | some p => (s, some (.w (p k)))
  | .wCommit =>
    match s.pending with
    | none => (s, none)
    | some p => ({ s with committed := p, pending := none }, none)
  | .wRollback => ({ s with pending := none }, none)
  | .checkpoint => (s, none)

/-- Every read of a schedule, in order. -/
def run (s : St) : List Op → List Obs
  | [] => []
  | o :: rest =>
    let (s', out) := step s o
    match out with
    | none => run s' rest
    | some x => x :: run s' rest

/-- The decision: every reader read returned the latest committed value. -/
def readsLatest (init : Db) (ops : List Op) : Bool :=
  (run { committed := init, reader := .idle, pending := none } ops).all fun o =>
    match o with
    | .r v latest => v == latest
    | .w _ => true

/-- The writer's operations. -/
def isWriterOp : Op → Bool
  | .wBegin | .wWrite _ _ | .wDelete _ | .wRead _ | .wCommit | .wRollback => true
  | _ => false

/-- No writer operation changes the reader's state, so a snapshot once taken stays. -/
theorem writer_step_keeps_reader (s : St) (o : Op) (h : isWriterOp o = true) :
    (step s o).1.reader = s.reader := by
  cases o <;> simp [isWriterOp] at h <;> simp only [step] <;> split <;> rfl

/-- A reader holding a snapshot reads the snapshot, whatever has been committed since. -/
theorem snap_read (s : St) (d : Db) (k : Nat) (h : s.reader = .snap d) :
    (step s (.rRead k)).2 = some (.r (d k) (s.committed k)) := by
  simp [step, h]

/-- A commit publishes exactly the writer's view. -/
theorem commit_publishes (s : St) (p : Db) (h : s.pending = some p) :
    (step s .wCommit).1.committed = p := by
  simp [step, h]

end WalSnap
