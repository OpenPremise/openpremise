import grammar.Sha256

/-!
# M-PY-HMAC: CPython 3.14.8 `hmac`, the RFC 2104 construction

The Python text of `Lib/hmac.py` at CPython 3.14.8: the one-shot construction
`_compute_digest_fallback` (clause 1) and the class form `HMAC._init_old`, `HMAC.update` and
`HMAC.digest` on an object `_init_old` built (clause 2). Sources: `premises/nodes/M-PY-HMAC/CITATION.json`.

The hash enters as two parameters (clause 0): `H`, the function from the bytes a hash object has
been given to what its `digest()` returns, and `bs`, the `block_size` attribute of its objects
(`none` when absent). A hash object is modelled as the bytes it has been given; `IsHashObj` states
that reading for an object with a state of its own.

`IsHmac` (the Prop) is written from clauses 1b to 1e, pointwise. `hmac` (the program) follows the
control flow of `_compute_digest_fallback`. `hmac_iff` joins them.
-/

namespace Assure.PyHmac

/-! ## Block sizes -/

/-- Clause 1a: the one-shot block size is the hash object's `block_size`, and 64 when the object has
no such attribute (`getattr(inner, 'block_size', 64)`). -/
def oneShotBlock (bs : Option Nat) : Nat :=
  match bs with
  | some b => b
  | none => 64

/-- Clause 2a: the class form's block size is the hash object's `block_size` when it is present and
16 or more; when it is present and below 16, or absent, a `RuntimeWarning` is issued and the class's
`blocksize`, 64 for `hmac.HMAC`, is used. -/
def classBlock (bs : Option Nat) : Nat :=
  match bs with
  | some b => if b < 16 then 64 else b
  | none => 64

/-- Clause 1a, stated pointwise and apart from the definition: an absent `block_size` gives 64, a present one
gives its value. -/
theorem oneShotBlock_spec (bs : Option Nat) :
    (bs = none → oneShotBlock bs = 64) ∧ (∀ b, bs = some b → oneShotBlock bs = b) := by
  refine ⟨?_, ?_⟩
  · intro h
    subst h
    rfl
  · intro b h
    subst h
    rfl

/-- Clause 2a, stated pointwise and apart from the definition: an absent `block_size` gives 64, a present one
below 16 gives 64, a present one of 16 or more gives its value. -/
theorem classBlock_spec (bs : Option Nat) :
    (bs = none → classBlock bs = 64) ∧
    (∀ b, bs = some b → b < 16 → classBlock bs = 64) ∧
    (∀ b, bs = some b → 16 ≤ b → classBlock bs = b) := by
  refine ⟨?_, ?_, ?_⟩
  · intro h
    subst h
    rfl
  · intro b h hb
    subst h
    simp [classBlock, hb]
  · intro b h hb
    subst h
    have hn : ¬ b < 16 := by omega
    simp [classBlock, hn]

/-! ## The Prop, from clauses 1b to 1e -/

/-- Clauses 1b to 1e, pointwise: `out` is the one-shot HMAC of `msg` under `key`, with hash `H` and
block size `B`. -/
def IsHmac (H : List UInt8 → List UInt8) (B : Nat) (key msg out : List UInt8) : Prop :=
  ∃ k0 k ipad opad : List UInt8,
    -- 1b: a key longer than B is replaced by its digest; otherwise it is kept
    (B < key.length → k0 = H key) ∧ (key.length ≤ B → k0 = key) ∧
    -- 1c: padded on the right with zero bytes up to B, never shortened
    k.length = max B k0.length ∧
    (∀ i, i < k0.length → k[i]? = k0[i]?) ∧
    (∀ i, k0.length ≤ i → i < k.length → k[i]? = some 0) ∧
    -- 1d: the inner pad, each byte xor 0x36
    ipad.length = k.length ∧ (∀ i (h : i < k.length), ipad[i]? = some (k[i] ^^^ 0x36)) ∧
    -- 1e: the outer pad, each byte xor 0x5C
    opad.length = k.length ∧ (∀ i (h : i < k.length), opad[i]? = some (k[i] ^^^ 0x5C)) ∧
    -- 1d and 1e: the inner object reads ipad then msg; the outer reads opad then the inner digest
    out = H (opad ++ H (ipad ++ msg))

/-! ## The program, from the control flow of the source text -/

/-- A 256-entry table whose entry `x` is `x xor c`, built by mapping the xor over `range(256)`. -/
def xorTable (c : UInt8) : List UInt8 := (List.range 256).map (fun x => x.toUInt8 ^^^ c)

/-- `trans_5C`. -/
def trans5C : List UInt8 := xorTable 0x5C

/-- `trans_36`. -/
def trans36 : List UInt8 := xorTable 0x36

/-- `bytes.translate(table)`: each byte replaced by the table's entry at its index. -/
def translate (table : List UInt8) (k : List UInt8) : List UInt8 :=
  k.map (fun b => table.getD b.toNat 0)

/-- `bytes.ljust(width, b'\0')`: zero bytes appended when shorter than `width`, else unchanged. -/
def ljust (k : List UInt8) (width : Nat) : List UInt8 :=
  if k.length < width then k ++ List.replicate (width - k.length) 0 else k

/-- `_compute_digest_fallback(key, msg, digest)` at block size `B`. -/
def hmac (H : List UInt8 → List UInt8) (B : Nat) (key msg : List UInt8) : List UInt8 :=
  let key1 := if key.length > B then H key else key
  let key2 := ljust key1 B
  let inner := translate trans36 key2 ++ msg
  let outer := translate trans5C key2 ++ H inner
  H outer

/-! ## The class form as a value -/

/-- An object `_init_old` built: the bytes given so far to its inner and to its outer hash object. -/
structure Obj where
  /-- the bytes given to the inner hash object -/
  inner : List UInt8
  /-- the bytes given to the outer hash object -/
  outer : List UInt8
deriving Repr, DecidableEq

/-- Clause 2b: `_init_old` at block size `classBlock bs`: the key is replaced by its digest when
longer than the block, padded with zero bytes up to the block, and the outer object is given it
translated through `trans_5C`, the inner through `trans_36`. A constructor `msg` that is not None is
the first `update` (clause 2c), so it is not taken here. -/
def Obj.init (H : List UInt8 → List UInt8) (bs : Option Nat) (key : List UInt8) : Obj :=
  let blocksize := classBlock bs
  let key1 := if key.length > blocksize then H key else key
  let key2 := ljust key1 blocksize
  { outer := translate trans5C key2, inner := translate trans36 key2 }

/-- Clause 2c: `update(m)` gives `m` to the inner hash object and nothing to the outer one. -/
def Obj.update (o : Obj) (d : List UInt8) : Obj := { o with inner := o.inner ++ d }

/-- Clause 2d: `digest()` gives a copy of the outer object the inner object's digest and returns the
copy's digest; the object itself is unchanged. -/
def Obj.digest (H : List UInt8 → List UInt8) (o : Obj) : List UInt8 := H (o.outer ++ H o.inner)

/-- `o` is `Obj.init H bs key` after reading the message `m`. -/
def Obj.Reads (H : List UInt8 → List UInt8) (bs : Option Nat) (key : List UInt8) (o : Obj) (m : List UInt8) : Prop :=
  o.inner = (Obj.init H bs key).inner ++ m ∧ o.outer = (Obj.init H bs key).outer

/-! ## The SHA-256 instance and the hash-object reading -/

/-- HMAC-SHA-256 at the block size 64. -/
def hmacSha256 (key msg : List UInt8) : List UInt8 := hmac Assure.Sha256.digest 64 key msg

/-- A hash object with a state of its own, as the statement reads one: constructed with data `d` and
then given the pieces `ds`, it digests to `H` of all the bytes given, in order. -/
def IsHashObj {σ : Type} (new : List UInt8 → σ) (update : σ → List UInt8 → σ) (digest : σ → List UInt8)
    (H : List UInt8 → List UInt8) : Prop :=
  ∀ (d : List UInt8) (ds : List (List UInt8)), digest (ds.foldl update (new d)) = H (d ++ ds.flatten)

/-! ## Entry points for the conformance run -/

/-- A hash function given as a finite table with a default. -/
def tableH (table : List (List UInt8 × List UInt8)) (dflt : List UInt8) (m : List UInt8) : List UInt8 :=
  (table.lookup m).getD dflt

/-- The one-shot construction with SHA-256, as lowercase hex. -/
def hmacSha256Hex (key msg : List UInt8) : String := Assure.Sha256.hex (hmacSha256 key msg)

/-- The class form with SHA-256 (`block_size` 64), fed `pieces` in order, as lowercase hex. -/
def objSha256Hex (key : List UInt8) (pieces : List (List UInt8)) : String :=
  Assure.Sha256.hex
    (Obj.digest Assure.Sha256.digest (pieces.foldl Obj.update (Obj.init Assure.Sha256.digest (some 64) key)))

/-- The one-shot construction with the hash given as a table, at `oneShotBlock bs`, as hex. -/
def hmacTableHex (table : List (List UInt8 × List UInt8)) (dflt : List UInt8) (bs : Option Nat)
    (key msg : List UInt8) : String :=
  Assure.Sha256.hex (hmac (tableH table dflt) (oneShotBlock bs) key msg)

/-- The class form with the hash given as a table, fed `pieces` in order, as hex. -/
def objTableHex (table : List (List UInt8 × List UInt8)) (dflt : List UInt8) (bs : Option Nat)
    (key : List UInt8) (pieces : List (List UInt8)) : String :=
  Assure.Sha256.hex
    (Obj.digest (tableH table dflt) (pieces.foldl Obj.update (Obj.init (tableH table dflt) bs key)))

/-! ## Facts about the pieces of the program -/

theorem xorTable_getD (c b : UInt8) : (xorTable c).getD b.toNat 0 = b ^^^ c := by
  rw [List.getD_eq_getElem?_getD, xorTable, List.getElem?_map, List.getElem?_range b.toNat_lt]
  simp

theorem length_translate (t k : List UInt8) : (translate t k).length = k.length := by
  simp [translate]

theorem getElem?_translate_xor (c : UInt8) (k : List UInt8) (i : Nat) (h : i < k.length) :
    (translate (xorTable c) k)[i]? = some (k[i] ^^^ c) := by
  rw [translate, List.getElem?_map, List.getElem?_eq_getElem h]
  exact congrArg some (xorTable_getD c k[i])

theorem length_ljust (k : List UInt8) (w : Nat) : (ljust k w).length = max w k.length := by
  unfold ljust
  split
  · simp
    omega
  · omega

theorem getElem?_ljust_lt (k : List UInt8) (w i : Nat) (h : i < k.length) : (ljust k w)[i]? = k[i]? := by
  unfold ljust
  split
  · rw [List.getElem?_append_left h]
  · rfl

theorem getElem?_ljust_ge (k : List UInt8) (w i : Nat) (h1 : k.length ≤ i) (h2 : i < max w k.length) :
    (ljust k w)[i]? = some 0 := by
  unfold ljust
  split
  · rw [List.getElem?_append_right h1, List.getElem?_replicate]
    simp
    omega
  · omega

theorem ljust_append_zeros (k : List UInt8) (n w : Nat) (h : k.length + n ≤ w) :
    ljust (k ++ List.replicate n 0) w = ljust k w := by
  unfold ljust
  simp only [List.length_append, List.length_replicate]
  by_cases h1 : k.length + n < w
  · have h2 : k.length < w := by omega
    simp only [h1, h2, ↓reduceIte, List.append_assoc, List.replicate_append_replicate]
    congr 2
    omega
  · have h3 : k.length + n = w := by omega
    simp only [h1, ↓reduceIte]
    by_cases h2 : k.length < w
    · simp only [h2, ↓reduceIte]
      congr 2
      omega
    · have : n = 0 := by omega
      subst this
      simp [h2]

/-! ## The join -/

theorem hmac_iff (H : List UInt8 → List UInt8) (B : Nat) (key msg out : List UInt8) :
    IsHmac H B key msg out ↔ hmac H B key msg = out := by
  constructor
  · rintro ⟨k0, k, ipad, opad, h1, h2, hkl, hklo, hkhi, hil, hi, hol, ho, hout⟩
    have hk0 : k0 = (if key.length > B then H key else key) := by
      by_cases hb : B < key.length
      · simp only [gt_iff_lt, hb, ↓reduceIte]; exact h1 hb
      · simp only [gt_iff_lt, hb, ↓reduceIte]; exact h2 (by omega)
    have hk : k = ljust k0 B := by
      apply List.ext_getElem?
      intro i
      by_cases hi0 : i < k0.length
      · rw [hklo i hi0, getElem?_ljust_lt _ _ _ hi0]
      · by_cases hik : i < k.length
        · rw [hkhi i (by omega) hik, getElem?_ljust_ge _ _ _ (by omega) (by omega)]
        · rw [List.getElem?_eq_none (by omega), List.getElem?_eq_none]
          rw [length_ljust]; omega
    have hip : ipad = translate trans36 k := by
      apply List.ext_getElem?
      intro i
      by_cases hik : i < k.length
      · rw [hi i hik, trans36, getElem?_translate_xor _ _ _ hik]
      · rw [List.getElem?_eq_none (by omega), List.getElem?_eq_none]
        rw [length_translate]; omega
    have hop : opad = translate trans5C k := by
      apply List.ext_getElem?
      intro i
      by_cases hik : i < k.length
      · rw [ho i hik, trans5C, getElem?_translate_xor _ _ _ hik]
      · rw [List.getElem?_eq_none (by omega), List.getElem?_eq_none]
        rw [length_translate]; omega
    rw [hout, hip, hop, hk, hk0]
    rfl
  · intro h
    let k0 := if key.length > B then H key else key
    let k := ljust k0 B
    refine ⟨k0, k, translate trans36 k, translate trans5C k, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_, ?_⟩
    · intro hb; simp [k0, hb]
    · intro hb; simp [k0]; omega
    · exact length_ljust _ _
    · intro i hi; exact getElem?_ljust_lt _ _ _ hi
    · intro i hi1 hi2; rw [length_ljust] at hi2; exact getElem?_ljust_ge _ _ _ hi1 hi2
    · exact length_translate _ _
    · intro i hi; exact getElem?_translate_xor _ _ _ hi
    · exact length_translate _ _
    · intro i hi; exact getElem?_translate_xor _ _ _ hi
    · rw [← h]; rfl

/-! ## The class form against the one-shot construction -/

theorem Obj.foldl_update (o : Obj) (ds : List (List UInt8)) :
    ds.foldl Obj.update o = { inner := o.inner ++ ds.flatten, outer := o.outer } := by
  induction ds generalizing o with
  | nil => simp
  | cons d ds ih => simp [ih, Obj.update, List.append_assoc]

theorem Obj.stream (H : List UInt8 → List UInt8) (bs : Option Nat) (key : List UInt8) (ds : List (List UInt8)) :
    Obj.digest H (ds.foldl Obj.update (Obj.init H bs key)) = hmac H (classBlock bs) key ds.flatten := by
  rw [Obj.foldl_update]
  rfl

theorem classBlock_eq_oneShotBlock (bs : Option Nat) (h : ∀ b, bs = some b → 16 ≤ b) :
    classBlock bs = oneShotBlock bs := by
  cases bs with
  | none => rfl
  | some b =>
    have hb := h b rfl
    simp [classBlock, oneShotBlock]
    omega

theorem Obj.stream_same (H : List UInt8 → List UInt8) (bs : Option Nat) (key : List UInt8) (ds : List (List UInt8))
    (h : ∀ b, bs = some b → 16 ≤ b) :
    Obj.digest H (ds.foldl Obj.update (Obj.init H bs key)) = hmac H (oneShotBlock bs) key ds.flatten := by
  rw [Obj.stream, classBlock_eq_oneShotBlock bs h]

theorem Obj.stream_small (H : List UInt8 → List UInt8) (b : Nat) (key : List UInt8) (ds : List (List UInt8))
    (h : b < 16) :
    Obj.digest H (ds.foldl Obj.update (Obj.init H (some b) key)) = hmac H 64 key ds.flatten := by
  rw [Obj.stream]
  simp [classBlock, h]

/-! ## Obj.Reads -/

theorem Obj.init_reads (H : List UInt8 → List UInt8) (bs : Option Nat) (key : List UInt8) :
    Obj.Reads H bs key (Obj.init H bs key) [] := by
  simp [Obj.Reads]

theorem Obj.update_reads (H : List UInt8 → List UInt8) (bs : Option Nat) (key : List UInt8) (o : Obj)
    (m d : List UInt8) (h : Obj.Reads H bs key o m) : Obj.Reads H bs key (o.update d) (m ++ d) := by
  obtain ⟨hi, ho⟩ := h
  simp [Obj.Reads, Obj.update, hi, ho, List.append_assoc]

theorem Obj.digest_reads (H : List UInt8 → List UInt8) (bs : Option Nat) (key : List UInt8) (o : Obj)
    (m : List UInt8) (h : Obj.Reads H bs key o m) : Obj.digest H o = hmac H (classBlock bs) key m := by
  obtain ⟨hi, ho⟩ := h
  rw [Obj.digest, hi, ho]
  rfl

/-! ## Properties of the construction -/

theorem length_hmacSha256 (key msg : List UInt8) : (hmacSha256 key msg).length = 32 :=
  Assure.Sha256.length_digest _

theorem hmac_longKey (H : List UInt8 → List UInt8) (B : Nat) (key msg : List UInt8)
    (hk : key.length > B) (hd : (H key).length ≤ B) :
    hmac H B key msg = hmac H B (H key) msg := by
  have hd' : ¬ (H key).length > B := by omega
  simp only [hmac, hk, hd', ↓reduceIte]

theorem hmac_zeroPad (H : List UInt8 → List UInt8) (B n : Nat) (key msg : List UInt8)
    (h : key.length + n ≤ B) :
    hmac H B (key ++ List.replicate n 0) msg = hmac H B key msg := by
  have h1 : ¬ (key ++ List.replicate n 0).length > B := by simp; omega
  have h2 : ¬ key.length > B := by omega
  simp only [hmac, h1, h2, ↓reduceIte, ljust_append_zeros key n B h]

theorem sha256_isHashObj :
    IsHashObj (fun d => Assure.Sha256.Reader.update Assure.Sha256.Reader.init d) Assure.Sha256.Reader.update
      Assure.Sha256.Reader.final Assure.Sha256.digest := by
  intro d ds
  simpa using Assure.Sha256.Reader.stream (d :: ds)

/-- The domain: the inputs for which agreement with the library is claimed and on which a counterexample counts.
    Read from the input alone. A block size that is present is at most 256; the key is at most 1024 bytes; there are
    at most 16 pieces; the pieces hold at most 1024 bytes in all. The one-shot form's message is one piece, and the
    SHA-256 entry points have no block size argument (`none`). -/
def inDomain (bs : Option Nat) (key : List UInt8) (pieces : List (List UInt8)) : Bool :=
  decide (bs.getD 0 ≤ 256) && decide (key.length ≤ 1024) && decide (pieces.length ≤ 16) &&
    decide (pieces.flatten.length ≤ 1024)

end Assure.PyHmac
