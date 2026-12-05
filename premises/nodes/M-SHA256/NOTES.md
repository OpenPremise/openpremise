# M-SHA256: a Lean model of FIPS 180-4 SHA-256, the digest as 64 lowercase hex digits

File: `grammar/Sha256.lean` (module `grammar.Sha256`, namespace `Assure.Sha256`, no imports). Source and release:
`CITATION.json` (FIPS PUB 180-4, August 2015; CPython 3.14.8 `hashlib.sha256` for the conformance examples).

## The model (stated from FIPS 180-4)

- Words are `UInt32` (§2.2.1, §3.1: addition modulo 2^32), bytes `UInt8`. `rotr` is ROTR^n (§2.2.2, §3.2).
- `ch`, `maj`, `bigSigma0`, `bigSigma1`, `smallSigma0`, `smallSigma1`: §4.1.2 (4.2)-(4.7).
- `K`: §4.2.2, the 64 constants. `H0`: §5.3.3, the initial hash value (a `State` of eight words).
- `padZeros`, `padTail`, `pad`: §5.1.1 in bytes (0x80, the least k zero bytes with ℓ + 1 + k ≡ 56 mod 64, the bit
  length 8ℓ as 8 big-endian bytes). `beBytes k n` writes `n` as `k` big-endian bytes; `fromBE` reads them back.
- `blocksN`, `blocks`: §5.2.1, parsing into 64-byte blocks (structural recursion on the block count).
- `wordAt`, `nextWord`, `scheduleFrom`, `schedule`: §6.2.2 step 1 (sixteen big-endian words, then W_t =
  σ₁(W_{t−2}) + W_{t−7} + σ₀(W_{t−15}) + W_{t−16}).
- `round`: §6.2.2 step 3, one round. `compress`: steps 2-4 (the 64 rounds over `K` and the schedule, then the
  feed-forward). `hashBlocks`: the fold over the blocks. `output`: H₀ ‖ … ‖ H₇, each word big-endian.
- `digest m := output (hashBlocks H0 (pad m))`.
- `hexDigit`, `hexChars`, `hex`: two lowercase digits per byte, high nibble first. `hexDigest m := hex (digest m)`,
  the shape of `hashlib.sha256(m).hexdigest()` and of sha256.rs's `hex(data)` (which hashes, then writes hex).
- `IsLowerHex c`: `('0' ≤ c ∧ c ≤ '9') ∨ ('a' ≤ c ∧ c ≤ 'f')`.

## Theorems (each over every input it names; axioms at most propext, Quot.sound, Classical.choice)

- `pad_spec (m)`: `(pad m).length % 64 = 0 ∧ 0 < (pad m).length ∧ ∃ k, pad m = m ++ [0x80] ++ List.replicate k 0 ++
  beBytes 8 (8 * m.length) ∧ (beBytes 8 (8 * m.length)).length = 8 ∧ (m.length + 1 + k) % 64 = 56 ∧ ∀ k', k' < k →
  (m.length + 1 + k') % 64 ≠ 56`.
- `pad_lengthField (m) (h : m.length < 2 ^ 61)`: `fromBE ((pad m).drop ((pad m).length - 8)) = 8 * m.length`.
- `fromBE_beBytes (k n)`: `fromBE (beBytes k n) = n % 256 ^ k`; `length_beBytes (k n)`: `(beBytes k n).length = k`.
- `pad_inj (m₁ m₂) (h₁ : m₁.length < 2 ^ 61) (h₂ : m₂.length < 2 ^ 61) (h : pad m₁ = pad m₂)`: `m₁ = m₂`.
- `blocks_spec (l) (h : l.length % 64 = 0)`: `(blocks l).flatten = l ∧ (∀ b ∈ blocks l, b.length = 64) ∧ ∀ bs,
  (∀ b ∈ bs, b.length = 64) → bs.flatten = l → bs = blocks l`.
- `blocks_append (l₁ l₂) (h : l₁.length % 64 = 0)`: `blocks (l₁ ++ l₂) = blocks l₁ ++ blocks l₂`.
- `schedule_spec (b)`: `(schedule b).length = 64 ∧ (∀ t, t < 16 → (schedule b).getD t 0 = wordAt b (4 * t)) ∧ ∀ t,
  16 ≤ t → t < 64 → (schedule b).getD t 0 = smallSigma1 ((schedule b).getD (t - 2) 0) + (schedule b).getD (t - 7) 0 +
  smallSigma0 ((schedule b).getD (t - 15) 0) + (schedule b).getD (t - 16) 0`.
- `hashBlocks_append (s l₁ l₂) (h : l₁.length % 64 = 0)`: `hashBlocks s (l₁ ++ l₂) = hashBlocks (hashBlocks s l₁) l₂`.
- `digest_blocks (m bs) (hb : ∀ b ∈ bs, b.length = 64) (hf : bs.flatten = pad m)`: `digest m = output (bs.foldl
  compress H0)` (the block equation, for any division of `pad m` into 64-byte blocks).
- `Reader.stream (ds)`: `(ds.foldl Reader.update Reader.init).final = digest ds.flatten` (a streaming reader fed any
  pieces, one after another, finishes with the digest of their concatenation). Its steps: `Reader.init_reads`,
  `Reader.update_reads`, `Reader.final_reads`.
- `length_digest (m)`: `(digest m).length = 32`; `length_hex (l)`: `(hex l).length = 2 * l.length`;
  `length_hex_digest (m)`: `(hex (digest m)).length = 64`.
- `hex_chars (l)`: `∀ c ∈ (hex l).toList, IsLowerHex c`; `isLowerHex_iff (c)` gives the code-point ranges.
- `hex_inj (l₁ l₂) (h : hex l₁ = hex l₂)`: `l₁ = l₂`.
- `digest_eq (m)`: `digest m = output ((blocks (m ++ (0x80 :: List.replicate (padZeros m.length) 0) ++ beBytes 8 (8 *
  m.length))).foldl compress H0)`.
- `RustMeetsModel rustDigest rustHex : Prop` (a definition, no proof): on every input, `rustDigest data = output
  ((blocks (data ++ padTail data.length)).foldl compress H0)` and `rustHex data = String.ofList ((output …).flatMap fun
  b => [hexDigit (b.toNat / 16), hexDigit (b.toNat % 16)])`; `rustMeetsModel_iff` proves it is `(∀ data, rustDigest
  data = digest data) ∧ ∀ data, rustHex data = hexDigest data`.

Conformance `example`s (evidence, not certificates; each `by rfl` on one closed message under `set_option
maxRecDepth 100000 in`, which only raises the elaborator's recursion limit): "abc" (one block) and the 448-bit
message (two blocks) against NIST's published FIPS 180-4 example values; the empty message, the 896-bit message of
NIST's SHA-384/SHA-512 examples, and `bytes(i % 256 for i in range(n))` for n = 55, 56, 63, 64, 65, 119, 120 (the
padding boundaries) against CPython 3.14.8 `hashlib.sha256(m).hexdigest()`. The whole file elaborates in about
35 s. NIST's one-million-'a' example is not one of them: it is 15 625 blocks of closed evaluation.

No `decide`, `native_decide` or `rfl` is the basis of any theorem: the only `rfl`s inside proofs close definitional
unfoldings over variables (`length_beBytes`'s base case, `hexDigit_toNat` after unfolding `Char.ofNat`, list
re-association), and `omega` does the arithmetic for all values. No bounded `decide` lemma is used.

## Per premise

### P-K1-SHA256 (8e6b5629bced6029dfaa423734ee3dd969d05fd288bbab72a0978aacdf8958c8)
- Discharged (the Lean half of the external-pin child "the Lean FIPS 180-4 SHA-256 model with hex as 64 lowercase
  digits equals hashlib.sha256(..).hexdigest() of CPython 3.14.8"): the model itself, stated from FIPS 180-4, with
  `pad_spec`, `pad_lengthField`, `pad_inj`, `blocks_spec`, `schedule_spec`, `digest_blocks`, `Reader.stream`,
  `length_hex_digest`, `hex_chars`, `hex_inj`. The pin itself (CPython 3.14.8 is FIPS 180-4) is a bottom: an external
  pin, with the conformance examples as evidence.
- Open: the Rust child, now stated against a named model: `RustMeetsModel` for sha256.rs's `digest` and `hex` under
  the Lean semantics of Rust 1.99.1 (M-RUST-SEM). The call-site child (every digest P-K1-EXTRACT names is a
  `sha256::hex` call; no second hash under kernel/src) and the cargo CAVP waypoint need no model and are not this
  unit's.
- Statement a later `refined_by` claim would cite (the model-pin child): "For every byte string m,
  grammar/Sha256.lean's Assure.Sha256.hexDigest m (Assure.Sha256.hex (Assure.Sha256.digest m)) is CPython 3.14.8's
  hashlib.sha256(m).hexdigest(): both are FIPS 180-4 (August 2015) SHA-256, the model stated from its sections 4.1.2,
  4.2.2, 5.1.1, 5.2.1, 5.3.3 and 6.2.2, with the 32 digest bytes written as 64 lowercase hexadecimal digits, high
  nibble first." The open child's statement: ROWS.json `P-K1-SHA256-RUST-MODEL`.

### P-K1-DECODE (32f2b49d17e40fdb09663d01e6da2e08f08fb71809e7c95aca8376c27ada9b8f), the snapshot sha256 clause
- Discharged: nothing whole. The read_snapshot child ("each entry checked against its base64 and sha256, given M-B64
  and M-SHA256") now has its SHA-256 half named: the comparison at kernel/src/k1/mod.rs:124 is to be
  `Assure.Sha256.hexDigest` of the decoded bytes, and `hex_inj` with `length_hex_digest` say the comparison is
  exact (64 lowercase digits, injective in the digest).
- Open: M-RUST-SEM (read_snapshot and sha256.rs under Rust semantics) and M-B64 (the base64 half).
- Statement a later claim would cite: ROWS.json `P-K1-DECODE-SNAPSHOT-SHA256`.

### P-K1-ENCODE (shares the model)
- Its clause "kernel/src/sha256.rs `hex` is SHA-256 of its bytes as 64 lowercase hex" is the same open Rust child:
  `RustMeetsModel`'s second conjunct, which `rustMeetsModel_iff` turns into `∀ data, rustHex data = hexDigest data`.

## ROWS.json

A proposal only: three rows, each `premised`, none with a refinement edge. Ids are tree_check's content key of
{pin, statement}. `P-K1-SHA256-MODEL-PIN` pins grammar/Sha256.lean by its sha256; `P-K1-SHA256-RUST-MODEL` keeps
the kernel/src/sha256.rs pin; `P-K1-DECODE-SNAPSHOT-SHA256` keeps the kernel/src/k1 git-tree pin.
