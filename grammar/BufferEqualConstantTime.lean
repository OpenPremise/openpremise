/-
M-BUFFER-EQUAL-CONSTANT-TIME: the value that `bufferEq(a, b)`, the function the npm package
buffer-equal-constant-time 1.0.1 exports from `index.js`, returns for each kind of its two arguments.

The statement is in premises/nodes/M-BUFFER-EQUAL-CONSTANT-TIME/NOTES.md and CITATION.json. Clause 0 sets the
scope; clauses 1 to 4 stand in the order the call runs its tests. The cited function has three exits, its three
return statements: clauses 1 and 2 end the call at the first, clause 3 at the second and clause 4 at the third.
The node has no parameter: there is no asked program and no table, and the entry point is `some` of the program.
-/

namespace Assure.BufferEqualConstantTime

/-- One argument of the call, by its kind. -/
inductive Arg where
  | buffer (bytes : List UInt8)   -- a Buffer of Node.js's own buffer module, holding these bytes in order
  | other                         -- any value for which Buffer.isBuffer is false, an argument left out included
  deriving Repr, DecidableEq

/-- The outcome is the boolean the call returns. One constructor stands for the three exits of the cited
    function, at which clauses 1 to 4 end the call, since the returned value does not tell them apart. -/
inductive Outcome where
  | returned (r : Bool)           -- clauses 1, 2, 3 and 4: the call returned r
  deriving Repr, DecidableEq

/-! ## The program, from the control flow of the cited lines -/

/-- Clause 4's fold: from the accumulator c, the OR, over the indices in order, of the XOR of the two bytes
    there. It stops where either list ends. -/
def orXor : Nat → List UInt8 → List UInt8 → Nat
  | c, x :: xs, y :: ys => orXor (c ||| (x.toNat ^^^ y.toNat)) xs ys
  | c, _, _ => c

/-- The program: the kind of `a`, then the kind of `b` (the two tests joined by `||`), then the length test,
    then the loop's fold and the test of the accumulator against zero. -/
def bufferEq (a b : Arg) : Outcome :=
  match a, b with
  | Arg.other, _ => Outcome.returned false
  | Arg.buffer _, Arg.other => Outcome.returned false
  | Arg.buffer x, Arg.buffer y =>
    if x.length ≠ y.length then Outcome.returned false
    else Outcome.returned (decide (orXor 0 x y = 0))

/-! ## The Prop, from the statement's clauses -/

/-- The behaviour of the call: five cases for the three exits of the cited function, two for the first exit
    (clauses 1 and 2), one for the second (clause 3) and two for the third (clause 4, its true and its false
    side), each case carrying its own test and the passing of every earlier test. -/
inductive BufferEq (a b : Arg) : Outcome → Prop where
  /-- Clause 1: `a` is no Buffer; the call returns false, whatever `b` is. -/
  | notBufferA (ha : a = Arg.other) : BufferEq a b (Outcome.returned false)
  /-- Clause 2: `a` is a Buffer and `b` is none; the call returns false. -/
  | notBufferB (x : List UInt8) (ha : a = Arg.buffer x) (hb : b = Arg.other) :
      BufferEq a b (Outcome.returned false)
  /-- Clause 3: two Buffers whose lengths differ; the call returns false. -/
  | lengthDiffers (x y : List UInt8) (ha : a = Arg.buffer x) (hb : b = Arg.buffer y)
      (hl : x.length ≠ y.length) : BufferEq a b (Outcome.returned false)
  /-- Clause 4, true side: two Buffers of one length holding the same byte at every index; the call returns
      true. -/
  | sameBytes (x y : List UInt8) (ha : a = Arg.buffer x) (hb : b = Arg.buffer y)
      (hl : x.length = y.length)
      (hs : ∀ (i : Nat) (hx : i < x.length) (hy : i < y.length), x[i] = y[i]) :
      BufferEq a b (Outcome.returned true)
  /-- Clause 4, false side: two Buffers of one length that differ at some index; the call returns false. -/
  | byteDiffers (x y : List UInt8) (ha : a = Arg.buffer x) (hb : b = Arg.buffer y)
      (hl : x.length = y.length)
      (hd : ∃ (i : Nat) (hx : i < x.length) (hy : i < y.length), x[i] ≠ y[i]) :
      BufferEq a b (Outcome.returned false)

/-- The entry point. The node has no parameter, so it is the program's outcome. -/
def bufferEqRun (a b : Arg) : Option Outcome :=
  some (bufferEq a b)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. An argument that is a Buffer holds at most 2048 bytes. An argument that is no
    Buffer is not bounded. -/
def inDomain (a b : Arg) : Bool :=
  (match a with
   | Arg.buffer x => decide (x.length ≤ 2048)
   | Arg.other => true) &&
  (match b with
   | Arg.buffer y => decide (y.length ≤ 2048)
   | Arg.other => true)

/-! ## The fold -/

/-- A natural XOR is zero exactly when its two sides are equal. -/
theorem nat_xor_eq_zero_iff (m n : Nat) : m ^^^ n = 0 ↔ m = n := by
  constructor
  · intro h
    have e : m = (m ^^^ n) ^^^ n := by
      rw [Nat.xor_assoc, Nat.xor_self, Nat.xor_zero]
    rw [e, h, Nat.zero_xor]
  · intro h
    rw [h, Nat.xor_self]

/-- For every accumulator, the fold over two lists of one length is zero exactly when the accumulator is zero
    and the two lists are equal. -/
theorem orXor_eq_zero_iff (c : Nat) (x y : List UInt8) (h : x.length = y.length) :
    orXor c x y = 0 ↔ c = 0 ∧ x = y := by
  induction x generalizing c y with
  | nil =>
    cases y with
    | nil => simp [orXor]
    | cons y ys => simp at h
  | cons x xs ih =>
    cases y with
    | nil => simp at h
    | cons y ys =>
      have hl : xs.length = ys.length := by simpa using h
      rw [orXor, ih _ ys hl, Nat.or_eq_zero_iff, nat_xor_eq_zero_iff, UInt8.toNat_inj,
        List.cons.injEq]
      constructor
      · intro ⟨⟨h1, h2⟩, h3⟩
        exact ⟨h1, h2, h3⟩
      · intro ⟨h1, h2, h3⟩
        exact ⟨⟨h1, h2⟩, h3⟩

-- the fold is zero exactly on equal bytes, for two lists of one length
theorem orXor_zero_iff (x y : List UInt8) (h : x.length = y.length) : orXor 0 x y = 0 ↔ x = y := by
  rw [orXor_eq_zero_iff 0 x y h]
  simp

/-- Two lists of one length are equal exactly when they agree at every index. -/
theorem eq_iff_getElem (x y : List UInt8) (h : x.length = y.length) :
    x = y ↔ ∀ (i : Nat) (hx : i < x.length) (hy : i < y.length), x[i] = y[i] := by
  constructor
  · intro e
    subst e
    intro i hx hy
    rfl
  · intro hs
    exact List.ext_getElem h hs

/-! ## The join -/

variable (a b : Arg)

theorem bufferEq_iff (o : Outcome) : bufferEq a b = o ↔ BufferEq a b o := by
  constructor
  · intro h
    subst h
    cases a with
    | other => exact BufferEq.notBufferA rfl
    | buffer x =>
      cases b with
      | other => exact BufferEq.notBufferB x rfl rfl
      | buffer y =>
        by_cases hl : x.length = y.length
        · by_cases hz : orXor 0 x y = 0
          · have hxy : x = y := (orXor_zero_iff x y hl).mp hz
            have hr : bufferEq (Arg.buffer x) (Arg.buffer y) = Outcome.returned true := by
              simp [bufferEq, hl, hz]
            rw [hr]
            exact BufferEq.sameBytes x y rfl rfl hl ((eq_iff_getElem x y hl).mp hxy)
          · have hxy : ¬ x = y := fun e => hz ((orXor_zero_iff x y hl).mpr e)
            have hr : bufferEq (Arg.buffer x) (Arg.buffer y) = Outcome.returned false := by
              simp [bufferEq, hl, hz]
            rw [hr]
            refine BufferEq.byteDiffers x y rfl rfl hl ?_
            have hn : ¬ ∀ (i : Nat) (hx : i < x.length) (hy : i < y.length), x[i] = y[i] :=
              fun hs => hxy ((eq_iff_getElem x y hl).mpr hs)
            refine Classical.byContradiction (fun hne => hn ?_)
            intro i hx hy
            exact Classical.byContradiction (fun hd => hne ⟨i, hx, hy, hd⟩)
        · have hr : bufferEq (Arg.buffer x) (Arg.buffer y) = Outcome.returned false := by
            simp [bufferEq, hl]
          rw [hr]
          exact BufferEq.lengthDiffers x y rfl rfl hl
  · intro h
    cases h with
    | notBufferA ha => subst ha; rfl
    | notBufferB x ha hb => subst ha; subst hb; rfl
    | lengthDiffers x y ha hb hl =>
      subst ha; subst hb
      simp [bufferEq, hl]
    | sameBytes x y ha hb hl hs =>
      subst ha; subst hb
      have hxy : x = y := (eq_iff_getElem x y hl).mpr hs
      have hz : orXor 0 x y = 0 := (orXor_zero_iff x y hl).mpr hxy
      simp [bufferEq, hl, hz]
    | byteDiffers x y ha hb hl hd =>
      subst ha; subst hb
      have hxy : ¬ x = y := by
        intro e
        obtain ⟨i, hx, hy, hne⟩ := hd
        exact hne ((eq_iff_getElem x y hl).mp e i hx hy)
      have hz : ¬ orXor 0 x y = 0 := fun z => hxy ((orXor_zero_iff x y hl).mp z)
      simp [bufferEq, hl, hz]

/-! ## The entry point -/

theorem bufferEqRun_sound (o : Outcome) (h : bufferEqRun a b = some o) : bufferEq a b = o := by
  unfold bufferEqRun at h
  exact Option.some.inj h

/-! ## The named consequences -/

theorem returns_true_iff :
    bufferEq a b = Outcome.returned true ↔ ∃ x, a = Arg.buffer x ∧ b = Arg.buffer x := by
  constructor
  · intro h
    cases a with
    | other => simp [bufferEq] at h
    | buffer x =>
      cases b with
      | other => simp [bufferEq] at h
      | buffer y =>
        by_cases hl : x.length = y.length
        · have hz : orXor 0 x y = 0 := by
            simpa [bufferEq, hl] using h
          have hxy : x = y := (orXor_zero_iff x y hl).mp hz
          subst hxy
          exact ⟨x, rfl, rfl⟩
        · simp [bufferEq, hl] at h
  · intro ⟨x, ha, hb⟩
    subst ha; subst hb
    have hz : orXor 0 x x = 0 := (orXor_zero_iff x x rfl).mpr rfl
    simp [bufferEq, hz]

theorem not_buffer_false (h : a = Arg.other ∨ b = Arg.other) :
    bufferEq a b = Outcome.returned false := by
  cases h with
  | inl ha => subst ha; rfl
  | inr hb =>
    subst hb
    cases a with
    | other => rfl
    | buffer x => rfl

theorem length_differs_false (x y : List UInt8) (h : x.length ≠ y.length) :
    bufferEq (Arg.buffer x) (Arg.buffer y) = Outcome.returned false := by
  simp [bufferEq, h]

/-- The returned value is a boolean: an outcome that is not `returned true` is `returned false`. -/
theorem returned_false_of_ne_true (o : Outcome) (h : o ≠ Outcome.returned true) :
    o = Outcome.returned false := by
  cases o with
  | returned r =>
    cases r with
    | false => rfl
    | true => exact absurd rfl h

theorem byte_differs_false (x y : List UInt8) (i : Nat) (hx : i < x.length) (hy : i < y.length)
    (hd : x[i] ≠ y[i]) : bufferEq (Arg.buffer x) (Arg.buffer y) = Outcome.returned false := by
  apply returned_false_of_ne_true
  intro ht
  obtain ⟨z, hxz, hyz⟩ := (returns_true_iff (Arg.buffer x) (Arg.buffer y)).mp ht
  have ex : x = z := Arg.buffer.inj hxz
  have ey : y = z := Arg.buffer.inj hyz
  subst ex
  subst ey
  exact hd rfl

-- stretch
theorem bufferEq_symm : bufferEq a b = bufferEq b a := by
  by_cases ht : bufferEq a b = Outcome.returned true
  · obtain ⟨x, ha, hb⟩ := (returns_true_iff a b).mp ht
    rw [ht]
    exact ((returns_true_iff b a).mpr ⟨x, hb, ha⟩).symm
  · have hf : bufferEq a b = Outcome.returned false := returned_false_of_ne_true _ ht
    have ht' : bufferEq b a ≠ Outcome.returned true := by
      intro h'
      obtain ⟨x, hb, ha⟩ := (returns_true_iff b a).mp h'
      exact ht ((returns_true_iff a b).mpr ⟨x, ha, hb⟩)
    rw [hf, returned_false_of_ne_true _ ht']

end Assure.BufferEqualConstantTime
