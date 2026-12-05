/-! A model of SHA-256 stated from FIPS PUB 180-4 (Secure Hash Standard, August 2015), with the digest printed as
64 lowercase hexadecimal digits.

The model is the standard's: the logical functions Ch, Maj, Σ₀, Σ₁, σ₀ and σ₁ (§4.1.2), the 64 constants (§4.2.2),
padding (§5.1.1), parsing into 512-bit blocks (§5.2.1), the initial hash value (§5.3.3), and the hash computation
(§6.2.2): the message schedule, the 64 rounds, and the feed-forward into the intermediate hash value. Words are
`UInt32` (§3.1, §2.2.1: addition is modulo 2^32), bytes are `UInt8`, and a word is written and read big-endian
(§3.1 item 2). `hex` writes each byte as two lowercase digits, high nibble first.

The theorems are over every byte list: the padding's shape and injectivity, the digest's and hex's lengths and
alphabet, hex's injectivity, and the block equation with its streaming form. The `example`s at the end evaluate the
model on fixed messages (FIPS 180-4's example values and CPython 3.14.8 `hashlib.sha256` outputs); they are
evidence, not certificates. -/

namespace Assure.Sha256

/-! ## Words and bytes -/

/-- §2.2.2 and §3.2 item 4, ROTR^n(x) = (x >> n) ∨ (x << 32 − n), for 0 < n < 32. -/
def rotr (n : UInt32) (x : UInt32) : UInt32 := (x >>> n) ||| (x <<< (32 - n))

/-- §4.1.2 (4.2), Ch(x, y, z) = (x ∧ y) ⊕ (¬x ∧ z). -/
def ch (x y z : UInt32) : UInt32 := (x &&& y) ^^^ (~~~x &&& z)

/-- §4.1.2 (4.3), Maj(x, y, z) = (x ∧ y) ⊕ (x ∧ z) ⊕ (y ∧ z). -/
def maj (x y z : UInt32) : UInt32 := (x &&& y) ^^^ (x &&& z) ^^^ (y &&& z)

/-- §4.1.2 (4.4), Σ₀(x) = ROTR²(x) ⊕ ROTR¹³(x) ⊕ ROTR²²(x). -/
def bigSigma0 (x : UInt32) : UInt32 := rotr 2 x ^^^ rotr 13 x ^^^ rotr 22 x

/-- §4.1.2 (4.5), Σ₁(x) = ROTR⁶(x) ⊕ ROTR¹¹(x) ⊕ ROTR²⁵(x). -/
def bigSigma1 (x : UInt32) : UInt32 := rotr 6 x ^^^ rotr 11 x ^^^ rotr 25 x

/-- §4.1.2 (4.6), σ₀(x) = ROTR⁷(x) ⊕ ROTR¹⁸(x) ⊕ SHR³(x). -/
def smallSigma0 (x : UInt32) : UInt32 := rotr 7 x ^^^ rotr 18 x ^^^ (x >>> 3)

/-- §4.1.2 (4.7), σ₁(x) = ROTR¹⁷(x) ⊕ ROTR¹⁹(x) ⊕ SHR¹⁰(x). -/
def smallSigma1 (x : UInt32) : UInt32 := rotr 17 x ^^^ rotr 19 x ^^^ (x >>> 10)

/-- §4.2.2, the 64 constants K₀ … K₆₃: the first 32 bits of the fractional parts of the cube roots of the first 64
prime numbers. -/
def K : List UInt32 := [
  0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
  0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
  0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
  0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
  0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
  0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
  0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
  0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2]

/-- `k` bytes holding `n` big-endian, most significant byte first (§3.1 item 2); `n` is taken modulo 256^k. -/
def beBytes : Nat → Nat → List UInt8
  | 0, _ => []
  | k + 1, n => beBytes k (n / 256) ++ [(n % 256).toUInt8]

/-- The number a byte list denotes read big-endian. -/
def fromBE (l : List UInt8) : Nat := l.foldl (fun acc b => acc * 256 + b.toNat) 0

/-- §3.1 item 2, a word as four big-endian bytes. -/
def be32 (w : UInt32) : List UInt8 := beBytes 4 w.toNat

/-- §5.2.1 with §3.1 item 2, the word at byte offset `i` of a block, read big-endian. -/
def wordAt (b : List UInt8) (i : Nat) : UInt32 :=
  ((b.getD i 0).toUInt32 <<< 24) ||| ((b.getD (i + 1) 0).toUInt32 <<< 16) |||
    ((b.getD (i + 2) 0).toUInt32 <<< 8) ||| (b.getD (i + 3) 0).toUInt32

/-! ## Padding and parsing (§5.1.1, §5.2.1) -/

/-- §5.1.1, the number k of zero bytes after the 0x80 byte: the least k ≥ 0 with ℓ + 1 + k ≡ 56 (mod 64) for a
message of ℓ bytes (the standard's ℓ + 1 + k ≡ 448 (mod 512) in bits, with the one bit and seven zero bits of the
0x80 byte). -/
def padZeros (len : Nat) : Nat := (119 - len % 64) % 64

/-- §5.1.1, what padding appends to a message of `len` bytes: the byte 0x80, `padZeros len` zero bytes, and the
message's length in bits as a 64-bit big-endian number. -/
def padTail (len : Nat) : List UInt8 :=
  (0x80 :: List.replicate (padZeros len) 0) ++ beBytes 8 (8 * len)

/-- §5.1.1, the padded message. -/
def pad (m : List UInt8) : List UInt8 := m ++ padTail m.length

/-- §5.2.1, the first `n` 64-byte blocks of a byte list. -/
def blocksN : Nat → List UInt8 → List (List UInt8)
  | 0, _ => []
  | n + 1, l => l.take 64 :: blocksN n (l.drop 64)

/-- §5.2.1, a byte list parsed into 64-byte (512-bit) blocks M⁽¹⁾ … M⁽ᴺ⁾ (a padded message has no remainder). -/
def blocks (l : List UInt8) : List (List UInt8) := blocksN (l.length / 64) l

/-! ## The hash computation (§5.3.3, §6.2) -/

/-- The eight working variables a … h, and an intermediate hash value H₀ … H₇. -/
structure State where
  a : UInt32
  b : UInt32
  c : UInt32
  d : UInt32
  e : UInt32
  f : UInt32
  g : UInt32
  h : UInt32

/-- §5.3.3, the initial hash value H⁽⁰⁾: the first 32 bits of the fractional parts of the square roots of the first
eight prime numbers. -/
def H0 : State :=
  ⟨0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a, 0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19⟩

/-- §6.2.2 step 1 for 16 ≤ t ≤ 63, the word W_t after the schedule's words W₀ … W_{t−1}:
W_t = σ₁(W_{t−2}) + W_{t−7} + σ₀(W_{t−15}) + W_{t−16}. -/
def nextWord (w : List UInt32) : UInt32 :=
  smallSigma1 (w.getD (w.length - 2) 0) + w.getD (w.length - 7) 0 + smallSigma0 (w.getD (w.length - 15) 0) +
    w.getD (w.length - 16) 0

/-- §6.2.2 step 1, `n` more words of the schedule. -/
def scheduleFrom : Nat → List UInt32 → List UInt32
  | 0, w => w
  | n + 1, w => scheduleFrom n (w ++ [nextWord w])

/-- §6.2.2 step 1, the message schedule W₀ … W₆₃ of a block: its sixteen big-endian words (§5.2.1), then 48 more. -/
def schedule (b : List UInt8) : List UInt32 :=
  scheduleFrom 48 ((List.range 16).map fun j => wordAt b (4 * j))

/-- §6.2.2 step 3, one round t with constant K_t and schedule word W_t. -/
def round (s : State) (k w : UInt32) : State :=
  let t1 := s.h + bigSigma1 s.e + ch s.e s.f s.g + k + w
  let t2 := bigSigma0 s.a + maj s.a s.b s.c
  ⟨t1 + t2, s.a, s.b, s.c, s.d + t1, s.e, s.f, s.g⟩

/-- §6.2.2 steps 2-4, one block: the working variables start at H⁽ⁱ⁻¹⁾ (step 2), run the 64 rounds (step 3), and
are added word by word to H⁽ⁱ⁻¹⁾ to give H⁽ⁱ⁾ (step 4, the feed-forward). -/
def compress (s : State) (b : List UInt8) : State :=
  let r := (K.zip (schedule b)).foldl (fun v kw => round v kw.1 kw.2) s
  ⟨s.a + r.a, s.b + r.b, s.c + r.c, s.d + r.d, s.e + r.e, s.f + r.f, s.g + r.g, s.h + r.h⟩

/-- §6.2.2, the hash value after the blocks of a byte list, from the hash value `s`. -/
def hashBlocks (s : State) (l : List UInt8) : State := (blocks l).foldl compress s

/-- §6.2.2's final line, the 256-bit digest H₀ ‖ H₁ ‖ … ‖ H₇, each word big-endian. -/
def output (s : State) : List UInt8 := [s.a, s.b, s.c, s.d, s.e, s.f, s.g, s.h].flatMap be32

/-- **SHA-256** (§6.2): the digest of a message. -/
def digest (m : List UInt8) : List UInt8 := output (hashBlocks H0 (pad m))

/-! ## Lowercase hexadecimal -/

/-- The lowercase hexadecimal digit of a nibble `n < 16`: '0' … '9' (code points 48 … 57), then 'a' … 'f'
(97 … 102). -/
def hexDigit (n : Nat) : Char := Char.ofNat (if n < 10 then 48 + n else 87 + n)

/-- Each byte as two lowercase hexadecimal digits, high nibble first. -/
def hexChars (l : List UInt8) : List Char :=
  l.flatMap fun b => [hexDigit (b.toNat / 16), hexDigit (b.toNat % 16)]

/-- A byte list in lowercase hexadecimal, two digits per byte, high nibble first. -/
def hex (l : List UInt8) : String := String.ofList (hexChars l)

/-- A lowercase hexadecimal digit: '0' … '9' or 'a' … 'f'. -/
def IsLowerHex (c : Char) : Prop := ('0' ≤ c ∧ c ≤ '9') ∨ ('a' ≤ c ∧ c ≤ 'f')

/-! ## Proofs: bytes, padding and parsing -/

theorem toNat_toUInt8_mod (n : Nat) : (n % 256).toUInt8.toNat = n % 256 := by
  simp [Nat.toUInt8, UInt8.toNat_ofNat']

theorem length_beBytes (k n : Nat) : (beBytes k n).length = k := by
  induction k generalizing n with
  | zero => rfl
  | succ k ih => simp [beBytes, ih]

theorem fromBE_append (l : List UInt8) (b : UInt8) : fromBE (l ++ [b]) = fromBE l * 256 + b.toNat := by
  simp [fromBE, List.foldl_append]

theorem fromBE_beBytes (k n : Nat) : fromBE (beBytes k n) = n % 256 ^ k := by
  induction k generalizing n with
  | zero => simp [beBytes, fromBE, Nat.mod_one]
  | succ k ih =>
    rw [beBytes, fromBE_append, ih, toNat_toUInt8_mod, Nat.pow_succ, Nat.mul_comm (256 ^ k) 256, Nat.mod_mul]
    omega

theorem hexDigit_toNat (n : Nat) (h : n < 16) :
    (hexDigit n).toNat = if n < 10 then 48 + n else 87 + n := by
  have hv : Nat.isValidChar (if n < 10 then 48 + n else 87 + n) := by
    left; split <;> omega
  simp only [hexDigit, Char.ofNat, dite_eq_left hv]
  rfl

theorem fromBE_beBytes_of_lt (k n : Nat) (h : n < 256 ^ k) : fromBE (beBytes k n) = n := by
  rw [fromBE_beBytes, Nat.mod_eq_of_lt h]

theorem padZeros_spec (len : Nat) :
    padZeros len < 64 ∧ (len + 1 + padZeros len + 8) % 64 = 0 ∧
      ∀ k, k < padZeros len → (len + 1 + k + 8) % 64 ≠ 0 := by
  unfold padZeros
  refine ⟨by omega, by omega, fun k hk => by omega⟩

theorem length_padTail (len : Nat) : (padTail len).length = 1 + padZeros len + 8 := by
  simp [padTail, length_beBytes]; omega

theorem length_pad (m : List UInt8) : (pad m).length = m.length + 1 + padZeros m.length + 8 := by
  simp [pad, length_padTail]; omega

/-- **Padding** (§5.1.1), over every message: the padded message is the message, the byte 0x80, the least number
`k` of zero bytes that brings the length to 56 modulo 64, and the bit length `8 * m.length` as 8 big-endian bytes;
its length is a positive multiple of 64. -/
theorem pad_spec (m : List UInt8) :
    (pad m).length % 64 = 0 ∧ 0 < (pad m).length ∧
    ∃ k, pad m = m ++ [0x80] ++ List.replicate k 0 ++ beBytes 8 (8 * m.length) ∧
      (beBytes 8 (8 * m.length)).length = 8 ∧
      (m.length + 1 + k) % 64 = 56 ∧ ∀ k', k' < k → (m.length + 1 + k') % 64 ≠ 56 := by
  obtain ⟨h1, h2, h3⟩ := padZeros_spec m.length
  refine ⟨by rw [length_pad]; exact h2, by rw [length_pad]; omega, padZeros m.length, ?_, length_beBytes _ _,
    by omega, fun k' hk' => by have := h3 k' hk'; omega⟩
  simp [pad, padTail]

/-- **The length field** (§5.1.1): for a message shorter than 2^61 bytes (2^64 bits), the last 8 bytes of the
padded message read big-endian are the message's length in bits. -/
theorem pad_lengthField (m : List UInt8) (h : m.length < 2 ^ 61) :
    fromBE ((pad m).drop ((pad m).length - 8)) = 8 * m.length := by
  have hd : (pad m).drop ((pad m).length - 8) = beBytes 8 (8 * m.length) := by
    have e : pad m = (m ++ (0x80 :: List.replicate (padZeros m.length) 0)) ++ beBytes 8 (8 * m.length) := by
      simp [pad, padTail]
    have hl : (pad m).length - 8 = (m ++ (0x80 :: List.replicate (padZeros m.length) 0)).length := by
      rw [length_pad]; simp; omega
    rw [hl, e, List.drop_left]
  rw [hd, fromBE_beBytes_of_lt]
  omega

/-- **Padding is injective** on messages shorter than 2^61 bytes (2^64 bits, §5.1.1's bound). -/
theorem pad_inj (m₁ m₂ : List UInt8) (h₁ : m₁.length < 2 ^ 61) (h₂ : m₂.length < 2 ^ 61)
    (h : pad m₁ = pad m₂) : m₁ = m₂ := by
  have e : ∀ m : List UInt8, pad m =
      (m ++ (0x80 :: List.replicate (padZeros m.length) 0)) ++ beBytes 8 (8 * m.length) := by
    intro m; simp [pad, padTail]
  rw [e, e] at h
  obtain ⟨hp, hb⟩ := List.append_inj' h (by simp [length_beBytes])
  have hb' := congrArg fromBE hb
  rw [fromBE_beBytes_of_lt _ _ (by omega), fromBE_beBytes_of_lt _ _ (by omega)] at hb'
  have hlen : m₁.length = m₂.length := by omega
  rw [hlen] at hp
  exact (List.append_inj' hp (by simp)).1

/-! ## Parsing into blocks -/

theorem blocksN_append (n j : Nat) (l₁ l₂ : List UInt8) (h : l₁.length = 64 * n) :
    blocksN (n + j) (l₁ ++ l₂) = blocksN n l₁ ++ blocksN j l₂ := by
  induction n generalizing l₁ with
  | zero =>
    have : l₁ = [] := List.eq_nil_of_length_eq_zero (by omega)
    subst this; simp [blocksN]
  | succ n ih =>
    rw [Nat.add_right_comm, blocksN, blocksN, List.take_append_of_le_length (by omega),
      List.drop_append_of_le_length (by omega), ih _ (by simp; omega)]
    rfl

theorem blocks_append (l₁ l₂ : List UInt8) (h : l₁.length % 64 = 0) :
    blocks (l₁ ++ l₂) = blocks l₁ ++ blocks l₂ := by
  unfold blocks
  have : (l₁ ++ l₂).length / 64 = l₁.length / 64 + l₂.length / 64 := by simp; omega
  rw [this, blocksN_append _ _ _ _ (by omega)]

theorem blocksN_spec (n : Nat) (l : List UInt8) (h : l.length = 64 * n) :
    (blocksN n l).flatten = l ∧ ∀ b ∈ blocksN n l, b.length = 64 := by
  induction n generalizing l with
  | zero =>
    have : l = [] := List.eq_nil_of_length_eq_zero (by omega)
    subst this; simp [blocksN]
  | succ n ih =>
    obtain ⟨ih1, ih2⟩ := ih (l.drop 64) (by simp; omega)
    refine ⟨by simp [blocksN, ih1], ?_⟩
    intro b hb
    simp only [blocksN, List.mem_cons] at hb
    rcases hb with rfl | hb
    · simp; omega
    · exact ih2 b hb

theorem blocks_flatten (bs : List (List UInt8)) (hb : ∀ b ∈ bs, b.length = 64) : blocks bs.flatten = bs := by
  induction bs with
  | nil => simp [blocks, blocksN]
  | cons b bs ih =>
    have hb64 : b.length = 64 := hb b (by simp)
    rw [List.flatten_cons, blocks_append _ _ (by omega), ih (fun c hc => hb c (by simp [hc]))]
    have : blocks b = [b] := by
      simp [blocks, hb64, blocksN, List.take_of_length_le (Nat.le_of_eq hb64)]
    rw [this]; rfl

/-- **Parsing** (§5.2.1): a byte list whose length is a multiple of 64 is the concatenation of its blocks, each of
64 bytes, and they are the only such division. -/
theorem blocks_spec (l : List UInt8) (h : l.length % 64 = 0) :
    (blocks l).flatten = l ∧ (∀ b ∈ blocks l, b.length = 64) ∧
      ∀ bs : List (List UInt8), (∀ b ∈ bs, b.length = 64) → bs.flatten = l → bs = blocks l := by
  obtain ⟨h1, h2⟩ := blocksN_spec (l.length / 64) l (by omega)
  refine ⟨h1, h2, fun bs hb hf => ?_⟩
  rw [← hf, blocks_flatten bs hb]

/-! ## The message schedule -/

theorem scheduleFrom_prefix (n : Nat) (w : List UInt32) : ∃ r, scheduleFrom n w = w ++ r ∧ r.length = n := by
  induction n generalizing w with
  | zero => exact ⟨[], by simp [scheduleFrom], rfl⟩
  | succ n ih =>
    obtain ⟨r, hr, hl⟩ := ih (w ++ [nextWord w])
    refine ⟨nextWord w :: r, ?_, by simp [hl]⟩
    rw [scheduleFrom, hr]; simp

theorem getD_append_left (l r : List UInt32) (i : Nat) (h : i < l.length) : (l ++ r).getD i 0 = l.getD i 0 := by
  simp [List.getD_eq_getElem?_getD, List.getElem?_append_left h]

theorem scheduleFrom_rec (n : Nat) (w : List UInt32) (t : Nat) (hw16 : 16 ≤ w.length) (hw : w.length ≤ t)
    (ht : t < w.length + n) :
    (scheduleFrom n w).getD t 0 = smallSigma1 ((scheduleFrom n w).getD (t - 2) 0) +
      (scheduleFrom n w).getD (t - 7) 0 + smallSigma0 ((scheduleFrom n w).getD (t - 15) 0) +
      (scheduleFrom n w).getD (t - 16) 0 := by
  induction n generalizing w with
  | zero => omega
  | succ n ih =>
    rw [scheduleFrom]
    by_cases e : t = w.length
    · obtain ⟨r, hr, -⟩ := scheduleFrom_prefix n (w ++ [nextWord w])
      rw [hr]
      subst e
      rw [getD_append_left _ _ _ (by simp), getD_append_left _ _ (w.length - 2) (by simp; omega),
        getD_append_left _ _ (w.length - 7) (by simp; omega), getD_append_left _ _ (w.length - 15) (by simp; omega),
        getD_append_left _ _ (w.length - 16) (by simp; omega),
        getD_append_left _ _ (w.length - 2) (by omega), getD_append_left _ _ (w.length - 7) (by omega),
        getD_append_left _ _ (w.length - 15) (by omega), getD_append_left _ _ (w.length - 16) (by omega)]
      simp [List.getD_eq_getElem?_getD, nextWord]
    · exact ih _ (by simp; omega) (by simp; omega) (by simp; omega)

theorem getD_scheduleFrom_left (n : Nat) (w : List UInt32) (t : Nat) (h : t < w.length) :
    (scheduleFrom n w).getD t 0 = w.getD t 0 := by
  obtain ⟨r, hr, -⟩ := scheduleFrom_prefix n w
  rw [hr, getD_append_left _ _ _ h]

/-- **The message schedule** (§6.2.2 step 1), for every block: 64 words, the first sixteen the block's big-endian
words, and each later one W_t = σ₁(W_{t−2}) + W_{t−7} + σ₀(W_{t−15}) + W_{t−16}. -/
theorem schedule_spec (b : List UInt8) :
    (schedule b).length = 64 ∧ (∀ t, t < 16 → (schedule b).getD t 0 = wordAt b (4 * t)) ∧
      ∀ t, 16 ≤ t → t < 64 → (schedule b).getD t 0 = smallSigma1 ((schedule b).getD (t - 2) 0) +
        (schedule b).getD (t - 7) 0 + smallSigma0 ((schedule b).getD (t - 15) 0) + (schedule b).getD (t - 16) 0 := by
  refine ⟨?_, fun t ht => ?_, fun t h1 h2 => scheduleFrom_rec _ _ _ (by simp) (by simp; omega) (by simp; omega)⟩
  · obtain ⟨r, hr, hl⟩ := scheduleFrom_prefix 48 ((List.range 16).map fun j => wordAt b (4 * j))
    rw [schedule, hr]; simp [hl]
  · rw [schedule, getD_scheduleFrom_left _ _ _ (by simp; omega)]
    simp [List.getD_eq_getElem?_getD, ht]

/-! ## The block equation and streaming -/

/-- Hashing a byte list in two parts, the first a whole number of blocks, is hashing the first part and then the
second from the hash value it leaves. -/
theorem hashBlocks_append (s : State) (l₁ l₂ : List UInt8) (h : l₁.length % 64 = 0) :
    hashBlocks s (l₁ ++ l₂) = hashBlocks (hashBlocks s l₁) l₂ := by
  simp only [hashBlocks, blocks_append _ _ h, List.foldl_append]

/-- **The block equation** (§6.2): the digest is the big-endian output of folding the compression function over the
64-byte blocks of the padded message from the initial hash value, for any division of the padded message into
64-byte blocks. -/
theorem digest_blocks (m : List UInt8) (bs : List (List UInt8)) (hb : ∀ b ∈ bs, b.length = 64)
    (hf : bs.flatten = pad m) : digest m = output (bs.foldl compress H0) := by
  have := (blocks_spec (pad m) (pad_spec m).1).2.2 bs hb hf
  rw [digest, hashBlocks, ← this]

/-- A streaming reader: the hash value over the whole blocks read so far, the bytes not yet a whole block, and the
number of bytes read. -/
structure Reader where
  h : State
  buf : List UInt8
  len : Nat

/-- The reader before any byte. -/
def Reader.init : Reader := ⟨H0, [], 0⟩

/-- Read more bytes: compress every whole block now available, keep the rest. -/
def Reader.update (r : Reader) (d : List UInt8) : Reader :=
  let all := r.buf ++ d
  let n := all.length / 64 * 64
  ⟨hashBlocks r.h (all.take n), all.drop n, r.len + d.length⟩

/-- Finish: pad after the bytes read (§5.1.1), compress the last one or two blocks, and output. -/
def Reader.final (r : Reader) : List UInt8 := output (hashBlocks r.h (r.buf ++ padTail r.len))

/-- What a reader has read `m`: `m` is a whole number of blocks `p`, already compressed into `h`, then `buf`. -/
def Reader.Reads (r : Reader) (m : List UInt8) : Prop :=
  r.len = m.length ∧ ∃ p, m = p ++ r.buf ∧ p.length % 64 = 0 ∧ r.h = hashBlocks H0 p

theorem Reader.init_reads : Reader.init.Reads [] := ⟨rfl, [], by simp [Reader.init], rfl, by simp [Reader.init, hashBlocks, blocks, blocksN]⟩

theorem Reader.update_reads (r : Reader) (m d : List UInt8) (hr : r.Reads m) : (r.update d).Reads (m ++ d) := by
  obtain ⟨hlen, p, hm, hp, hh⟩ := hr
  refine ⟨by simp [Reader.update, hlen], p ++ (r.buf ++ d).take ((r.buf ++ d).length / 64 * 64), ?_, ?_, ?_⟩
  · simp only [Reader.update]; rw [hm, List.append_assoc, List.append_assoc, List.take_append_drop]
  · have : ((r.buf ++ d).take ((r.buf ++ d).length / 64 * 64)).length = (r.buf ++ d).length / 64 * 64 := by
      rw [List.length_take]; omega
    rw [List.length_append, this]; omega
  · simp only [Reader.update]; rw [hh, hashBlocks_append _ _ _ hp]

theorem Reader.final_reads (r : Reader) (m : List UInt8) (hr : r.Reads m) : r.final = digest m := by
  obtain ⟨hlen, p, hm, hp, hh⟩ := hr
  rw [Reader.final, digest, pad, hh, ← hashBlocks_append _ _ _ hp, hlen, hm, List.append_assoc]

/-- **Streaming** (§6.2): a reader fed the message in any pieces, one after another, finishes with the digest of
their concatenation. -/
theorem Reader.stream (ds : List (List UInt8)) : (ds.foldl Reader.update Reader.init).final = digest ds.flatten := by
  suffices ∀ (r : Reader) (m : List UInt8), r.Reads m → (ds.foldl Reader.update r).Reads (m ++ ds.flatten) by
    have := this _ _ Reader.init_reads
    rw [List.nil_append] at this
    exact Reader.final_reads _ _ this
  induction ds with
  | nil => intro r m h; simpa using h
  | cons d ds ih =>
    intro r m h
    rw [List.foldl_cons, List.flatten_cons, ← List.append_assoc]
    exact ih _ _ (Reader.update_reads r m d h)

/-! ## Lengths and the hex alphabet -/

theorem length_output (s : State) : (output s).length = 32 := by
  simp [output, be32, length_beBytes]

/-- **The digest has 32 bytes**, for every message. -/
theorem length_digest (m : List UInt8) : (digest m).length = 32 := length_output _

theorem length_hexChars (l : List UInt8) : (hexChars l).length = 2 * l.length := by
  induction l with
  | nil => rfl
  | cons b l ih => simp [hexChars] at ih ⊢; omega

theorem length_hex (l : List UInt8) : (hex l).length = 2 * l.length := by
  rw [hex, String.length_ofList, length_hexChars]

/-- **The hex digest has 64 characters**, for every message. -/
theorem length_hex_digest (m : List UInt8) : (hex (digest m)).length = 64 := by
  rw [length_hex, length_digest]

theorem isLowerHex_iff (c : Char) :
    IsLowerHex c ↔ (48 ≤ c.toNat ∧ c.toNat ≤ 57) ∨ (97 ≤ c.toNat ∧ c.toNat ≤ 102) := by
  simp [IsLowerHex, Char.le_def, UInt32.le_iff_toNat_le, Char.toNat_val]

theorem isLowerHex_hexDigit (n : Nat) (h : n < 16) : IsLowerHex (hexDigit n) := by
  rw [isLowerHex_iff, hexDigit_toNat n h]; split <;> omega

/-- **Every character of a hex string is a lowercase hex digit** ('0' … '9', 'a' … 'f'). -/
theorem hex_chars (l : List UInt8) : ∀ c ∈ (hex l).toList, IsLowerHex c := by
  rw [hex, String.toList_ofList]
  intro c hc
  simp only [hexChars, List.mem_flatMap, List.mem_cons, List.not_mem_nil, or_false] at hc
  obtain ⟨b, -, hc⟩ := hc
  have := UInt8.toNat_lt b
  rcases hc with rfl | rfl
  · exact isLowerHex_hexDigit _ (by omega)
  · exact isLowerHex_hexDigit _ (by omega)

theorem hexDigit_inj (x y : Nat) (hx : x < 16) (hy : y < 16) (h : hexDigit x = hexDigit y) : x = y := by
  have := congrArg Char.toNat h
  rw [hexDigit_toNat x hx, hexDigit_toNat y hy] at this
  split at this <;> split at this <;> omega

theorem hexChars_inj (l₁ l₂ : List UInt8) (h : hexChars l₁ = hexChars l₂) : l₁ = l₂ := by
  induction l₁ generalizing l₂ with
  | nil => cases l₂ with
    | nil => rfl
    | cons b l => simp [hexChars] at h
  | cons a l₁ ih => cases l₂ with
    | nil => simp [hexChars] at h
    | cons b l₂ =>
      simp only [hexChars, List.flatMap_cons, List.cons_append, List.nil_append, List.cons.injEq] at h
      obtain ⟨h1, h2, h3⟩ := h
      have ha := UInt8.toNat_lt a
      have hb := UInt8.toNat_lt b
      have e1 := hexDigit_inj _ _ (by omega) (by omega) h1
      have e2 := hexDigit_inj _ _ (by omega) (by omega) h2
      have hab : a = b := UInt8.toNat_inj.mp (by omega)
      rw [hab, ih l₂ h3]

/-- **`hex` is injective**: distinct byte lists have distinct hex strings. -/
theorem hex_inj (l₁ l₂ : List UInt8) (h : hex l₁ = hex l₂) : l₁ = l₂ := by
  apply hexChars_inj
  have := congrArg String.toList h
  simpa [hex, String.toList_ofList] using this

/-! ## What kernel/src/sha256.rs would have to satisfy -/

/-- **The digest, unfolded** (§5.1.1, §5.2.1, §5.3.3, §6.2.2): pad, parse into blocks, and from H⁽⁰⁾ compress each
block (schedule, 64 rounds, feed-forward), then write H₀ … H₇ big-endian. -/
theorem digest_eq (m : List UInt8) :
    digest m = output ((blocks (m ++ (0x80 :: List.replicate (padZeros m.length) 0) ++
      beBytes 8 (8 * m.length))).foldl compress H0) := by
  simp [digest, hashBlocks, pad, padTail]

/-- `hashlib.sha256(m).hexdigest()`'s shape: the digest of `m` in lowercase hexadecimal. -/
def hexDigest (m : List UInt8) : String := hex (digest m)

/-- The statement kernel/src/sha256.rs's `pub fn digest(data: &[u8]) -> [u8; 32]` and `pub fn hex(data: &[u8]) ->
String` (the lowercase hex of the digest of `data`) would have to satisfy to be this model, given their meanings
`rustDigest` and `rustHex` under a semantics of Rust (bytes as `UInt8`, the 32-byte array as its list of bytes, the
`String` as its characters): on every input, `digest` pads (§5.1.1: 0x80, the least number of zero bytes, the 64-bit
big-endian bit length), parses into 64-byte blocks (§5.2.1), and from H⁽⁰⁾ (§5.3.3) compresses each block with the
schedule (§6.2.2 step 1), the 64 rounds (step 3) and the feed-forward (step 4), then writes the eight words
big-endian; and `hex` writes each byte of that digest as two lowercase digits, high nibble first. No proof is given
here: it is the target a Rust-semantics model would discharge. -/
def RustMeetsModel (rustDigest : List UInt8 → List UInt8) (rustHex : List UInt8 → String) : Prop :=
  (∀ data : List UInt8, rustDigest data =
      output ((blocks (data ++ padTail data.length)).foldl compress H0)) ∧
    ∀ data : List UInt8, rustHex data =
      String.ofList ((output ((blocks (data ++ padTail data.length)).foldl compress H0)).flatMap
        fun b => [hexDigit (b.toNat / 16), hexDigit (b.toNat % 16)])

/-- `RustMeetsModel` is the statement that the two Rust functions are `digest` and `hexDigest` on every input. -/
theorem rustMeetsModel_iff (rustDigest : List UInt8 → List UInt8) (rustHex : List UInt8 → String) :
    RustMeetsModel rustDigest rustHex ↔
      (∀ data, rustDigest data = digest data) ∧ ∀ data, rustHex data = hexDigest data := by
  simp [RustMeetsModel, hexDigest, digest, hashBlocks, pad, hex, hexChars]

/-! ## Conformance examples (evidence, not certificates)

Each `example` evaluates the model on one fixed message by `rfl` and certifies nothing about any other message; no
theorem depends on them. The expected digests of "abc" and of the 448-bit message are NIST's published SHA-256
example values for FIPS 180-4 (Cryptographic Standards and Guidelines, Examples with Intermediate Values,
SHA256.pdf). The others are the outputs of CPython 3.14.8 `hashlib.sha256(m).hexdigest()`: the empty message, the
112-byte (896-bit) message of NIST's SHA-384/SHA-512 examples, and `bytes(i % 256 for i in range(n))` for the
padding-boundary lengths n = 55, 56, 63, 64, 65, 119 and 120. -/

/-- The bytes of an ASCII string. -/
def ascii (s : String) : List UInt8 := s.toList.map fun c => c.toNat.toUInt8

/-- The message 0, 1, 2, … of `n` bytes (each byte its index modulo 256). -/
def counting (n : Nat) : List UInt8 := (List.range n).map Nat.toUInt8

set_option maxRecDepth 100000 in
/-- FIPS 180-4 example: the one-block message "abc". -/
example : hex (digest (ascii "abc")) = "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad" := by rfl

set_option maxRecDepth 100000 in
/-- FIPS 180-4 example: the two-block 448-bit message. -/
example : hex (digest (ascii "abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq")) =
    "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1" := by rfl

set_option maxRecDepth 100000 in
/-- The empty message. -/
example : hex (digest []) = "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855" := by rfl

set_option maxRecDepth 100000 in
/-- The 896-bit message: 112 bytes, two blocks after padding (112 + 9 ≤ 128). -/
example : hex (digest (ascii ("abcdefghbcdefghicdefghijdefghijkefghijklfghijklmghijklmnhijklmno" ++
    "ijklmnopjklmnopqklmnopqrlmnopqrsmnopqrstnopqrstu"))) =
    "cf5b16a778af8380036ce59e7b0492370b249b11e8f07a51afac45037afee9d1" := by rfl

set_option maxRecDepth 100000 in
example : hex (digest (counting 55)) = "463eb28e72f82e0a96c0a4cc53690c571281131f672aa229e0d45ae59b598b59" := by rfl

set_option maxRecDepth 100000 in
example : hex (digest (counting 56)) = "da2ae4d6b36748f2a318f23e7ab1dfdf45acdc9d049bd80e59de82a60895f562" := by rfl

set_option maxRecDepth 100000 in
example : hex (digest (counting 63)) = "29af2686fd53374a36b0846694cc342177e428d1647515f078784d69cdb9e488" := by rfl

set_option maxRecDepth 100000 in
example : hex (digest (counting 64)) = "fdeab9acf3710362bd2658cdc9a29e8f9c757fcf9811603a8c447cd1d9151108" := by rfl

set_option maxRecDepth 100000 in
example : hex (digest (counting 65)) = "4bfd2c8b6f1eec7a2afeb48b934ee4b2694182027e6d0fc075074f2fabb31781" := by rfl

set_option maxRecDepth 100000 in
example : hex (digest (counting 119)) = "da18797ed7c3a777f0847f429724a2d8cd5138e6ed2895c3fa1a6d39d18f7ec6" := by rfl

set_option maxRecDepth 100000 in
example : hex (digest (counting 120)) = "f52b23db1fbb6ded89ef42a23ce0c8922c45f25c50b568a93bf1c075420bbb7c" := by rfl

end Assure.Sha256
