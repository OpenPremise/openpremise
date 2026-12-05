# M-B64: a Lean model of RFC 4648 section 4 base64 (standard alphabet, `=` padding) and its canonical decode

File: `grammar/Base64.lean` (module `grammar.Base64`, namespace `Assure.Base64`). Sources and releases:
`CITATION.json` (RFC 4648, October 2006, sections 4, 3.5 and 10; CPython 3.14.8 `base64.b64encode` as the encoder
pin).

## The model (stated from RFC 4648 section 4)

- `alphabet`: §4 Table 1, the 64 characters in value order (`A`-`Z`, `a`-`z`, `0`-`9`, `+`, `/`); `pad` is `=`.
- `sym v`: the Table 1 character of a 6-bit value (`v % 64`); `val c`: its inverse, `none` for every character outside
  Table 1 (`=` included).
- `group a b c`: §4's 24-bit input group, `a * 65536 + b * 256 + c`, first byte most significant.
- `encodeChars` / `encode : List UInt8 → String`: each 24-bit group as four 6-bit groups, most significant first; a
  final 8-bit quantum as two characters and `==`, a final 16-bit quantum as three characters and `=`, the missing low
  bits zero (§4's three final-quantum cases).
- `decodeLast`, `decodeChars` / `decode : String → Option (List UInt8)`: groups of four characters; every group but
  the last four Table 1 characters; the last four Table 1 characters, or two and `==` with the second value's low 4
  bits zero, or three and `=` with the third value's low 2 bits zero; `none` for a length not a multiple of 4 and for
  anything else. The pad-bit checks are §3.5 (Canonical Encoding: "a decoder MAY reject an encoding if the pad bits
  have not been set to zero"); this model rejects.
- `decodeLastLax`, `decodeCharsLax` / `decodeLax`: the same reading with the two pad-bit checks left out (a final
  group's non-zero pad bits are dropped). This is the permissive reading CPython's
  `binascii.a2b_base64(strict_mode=True)` and (from reading its source, as the earlier node's hand-back found) base64.rs
  take.

The refusal set is the earlier node's sharper statement: `decode` refuses exactly the strings that are not
`encode bs` for any `bs`, and among strings of Table 1 characters with correct padding those are exactly the ones with
a non-zero pad bit in the final group (`QR==`, `Zm9=`).

## Theorems (all quantified over every byte list / string / character)

1. `decode_encode (bs : List UInt8) : decode (encode bs) = some bs`
2. `encode_of_decode {s : String} {bs : List UInt8} (h : decode s = some bs) : s = encode bs`
   - with 1: `decode_eq_some_iff (s : String) (bs : List UInt8) : decode s = some bs ↔ s = encode bs`
   - `decode_eq_none_iff (s : String) : decode s = none ↔ ∀ (bs : List UInt8), s ≠ encode bs`
3. `encode_length (bs : List UInt8) : (encode bs).length = 4 * ((bs.length + 2) / 3)` and
   `encode_mem (bs : List UInt8) : ∀ c ∈ (encode bs).toList, c ∈ alphabet ∨ c = pad`
- Pad bits (the sharper statement's non-canonical final groups, over every prefix `cs`):
  - `decode_pad2_refuses (cs : List Char) (c1 c2 : Char) (v2 : Nat) (h2 : val c2 = some v2) (hb : v2 % 16 ≠ 0) :
    decode (String.ofList (cs ++ [c1, c2, pad, pad])) = none`
  - `decode_pad1_refuses (cs : List Char) (c1 c2 c3 : Char) (v3 : Nat) (h3 : val c3 = some v3) (hb : v3 % 4 ≠ 0) :
    decode (String.ofList (cs ++ [c1, c2, c3, pad])) = none`
- Permissive decode: `decodeLax_of_decode {s : String} {bs : List UInt8} (h : decode s = some bs) :
  decodeLax s = some bs` (so `decodeLax (encode bs) = some bs` by 1).
- Table 1: `alphabet_length : alphabet.length = 64`, `alphabet_nodup : alphabet.Nodup`,
  `val_sym (v : Nat) : val (sym v) = some (v % 64)`, `val_some {c : Char} {v : Nat} (h : val c = some v) : v < 64 ∧
  sym v = c`, `val_pad : val pad = none`, `sym_ne_pad (v : Nat) : sym v ≠ pad`, `sym_mem (v : Nat) : sym v ∈ alphabet`.
- Steps: `ofNat_eq`, `bytes3_group`, `decodeChars_last`, `decodeChars_cons4`, `decodeLast_two`, `decodeLast_three`,
  `decodeLast_four`, `decodeChars_encodeChars`, `decodeLast_some`, `encodeChars_bytes3_append`,
  `decodeChars_some`, `decodeLast_pad2`, `decodeLast_pad1`, `decodeChars_append_none`, `encodeChars_length`,
  `encodeChars_mem`, `decodeLastLax_of_decodeLast`, `decodeCharsLax_of_decodeChars`.

Every theorem's axioms are within propext, Quot.sound, Classical.choice (`#print axioms`, checked outside the tree).

Bounded `decide`s, both on the closed 64-entry Table 1 and inside a proof, never the basis of a statement about
inputs:
- `alphabet_nodup` (`by decide`): Table 1's 64 characters are pairwise distinct. It is a fact about the table itself
  (a constant of the standard), used by `val_sym` to read a value back from its character.
- inside `val_pad` (`decide` on `¬ '=' ∈ alphabet`): the pad character is not a Table 1 character, again a fact about
  the closed table.
No `native_decide`; no `rfl` over a closed constant is the basis of a theorem (the `rfl`s close structural goals such as
`decodeChars [] = some []` or a pattern-match equation).

## Theorem 4: `encode` is CPython 3.14.8's `base64.b64encode` (a pin, not a proof)

This half is a citation plus conformance examples, not a theorem. CPython 3.14.8's `Lib/base64.py` names RFC 4648 in
its module docstring and defines `b64encode(s)` as `binascii.b2a_base64(s, newline=False)` (read from the installed
3.14.8 file, sha256 `87fca266896d1069fa218eafd976be35bca402b29fdf24bc2863f855e60c2027`); `Modules/binascii.c` was not
read here. The evidence is:
- `example`s in grammar/Base64.lean: RFC 4648 §10's seven vectors, and nine byte lists whose encodings
  python3.14 (3.14.8) `base64.b64encode` printed (`[0]`, `[255]`, `[0, 0]`, `[255, 255]`, `[0, 0, 0]`,
  `[255, 255, 255]`, `[20, 251, 156, 3, 217, 126]`, `[251, 255]`, `[65, 10]`), plus decode examples (accepted, the
  non-canonical `QR==` / `Zm9=` refused by `decode` and read by `decodeLax`, and seven refusals).
- outside the tree (not a gate, not committed): the model's definitions, compiled with `lean --run`, against
  python3.14 on 5500 generated cases: 1000 random byte lists of length 0..39 (model `encode` = `base64.b64encode`)
  and 4500 strings (model `decode` = `a2b_base64(strict_mode=True)` where `b64encode` of the result gives the string
  back, else none; model `decodeLax` = `a2b_base64(strict_mode=True)`): 0 differences, 2155 strings accepted by the
  strict CPython decoder, 201 of them non-canonical.
These are illustrations: each certifies nothing about any other input.

## The Rust statement (a definition, no proof)

`kernel/src/base64.rs`: `pub fn decode(s: &str) -> Option<Vec<u8>>` (signature read; the Rust is not modelled).

- `RustDecodeIsModel (rustDecode : String → Option (List UInt8)) : Prop := ∀ s : String, rustDecode s = decode s`:
  base64.rs's `decode`, as a Lean function under a semantics of Rust 1.99.1, is this model.
- `RustDecodeIsLaxModel (rustDecode : String → Option (List UInt8)) : Prop :=
  ∀ s : String, rustDecode s = decodeLax s`: the permissive counterpart.

Finding: base64.rs does not check a final group's pad bits (the earlier node's hand-back: it returns `A` for `QR==` and
`fo` for `Zm9=`). So under a faithful semantics `RustDecodeIsModel` is expected to be false of the current file, and
`RustDecodeIsLaxModel` is the statement it would meet. Either the Rust child cites `RustDecodeIsLaxModel` together with
`decodeLax_of_decode` (agreement wherever the canonical decode answers, which is every string base64.b64encode writes,
by `decode_encode`), or base64.rs gains the pad-bit check and the child cites `RustDecodeIsModel`. That choice belongs to
the Rust unit; nothing here changes base64.rs.

## Premises served

### P-K1-BASE64 (`449f1b2d80999aff5e3c5686345b711f08a89c52886ac10bca84cc4c3b3e7fff`, at this base unchanged)

- Child 1 (proof + external pin: "the Lean RFC 4648 §4 padded standard-alphabet decode model returns exactly the bytes
  a canonical padded string encodes and none otherwise ... and inverts base64.b64encode of CPython 3.14.8"):
  discharged on the proof side by `decode_eq_some_iff` (with `decode_eq_none_iff`, `decode_pad2_refuses` and
  `decode_pad1_refuses` for the non-canonical final groups) and `decode_encode`; the b64encode half is the pin above.
  The statement a later `refined_by` claim would cite: "For every string s and byte list bs, Assure.Base64.decode s =
  some bs ↔ s = Assure.Base64.encode bs (grammar/Base64.lean, decode_eq_some_iff); Assure.Base64.encode is RFC 4648
  §4 base64 (Table 1, = padding, zero pad bits) and is pinned to CPython 3.14.8's base64.b64encode (conformance
  examples, not a proof)."
- Child 2 (open, M-RUST-SEM): "Under the Lean semantics of Rust 1.99.1, the denotation f of kernel/src/base64.rs's
  decode satisfies Assure.Base64.RustDecodeIsModel f" — or, as the Rust stands, `RustDecodeIsLaxModel f` (finding
  above). Open: no Rust semantics exists.
- Remains open: child 2; the CPython pin is a citation.

### P-K1-DECODE (snapshot base64 clause; the plan's id `654630b3…`, at this base `32f2b49d17e40fdb09663d01e6da2e08f08fb71809e7c95aca8376c27ada9b8f`)

- The snapshot child ("read_snapshot ... each entry checked against its base64 and sha256 — under the Lean semantics of
  Rust 1.99.1, given M-B64 and M-SHA256") stays open (M-RUST-SEM, M-SHA256). What M-B64 now gives it: the base64
  clause can cite `decode_encode` (each entry's content_b64, as base64.b64encode wrote it, decodes to its bytes) and
  `encode_of_decode` (an entry whose content decodes was written by encode), through `RustDecodeIsLaxModel` or
  `RustDecodeIsModel` for the Rust call.

## Kernel note

lean_check runs Lean with `-j1 -s8192`. Under that stack the first proof of `decodeChars_encodeChars` (simp unfolding
`decodeChars` on the encoded characters) hit the kernel's deep-recursion guard: the kernel unfolded `sym` into Table
1's 64-entry list while checking the simp step. The proof now rewrites with the variable-level lemmas
`decodeChars_last`, `decodeChars_cons4` and `decodeLast_two/three/four`, so no step asks the kernel to evaluate `val`
or `sym`.

## Proposed ledger rows

`ROWS.json`: a proposal only (every row `premised`, `proof` null, no refinement edge); premises/PREMISES.json is not
edited. Of the two Rust rows, P-K1-BASE64-RUST is not taken (its `not_taken` field says so): the decoder's policy is
ruled to be the lax one, so that row, which states the strict decode, is false of kernel/src/base64.rs; the row
P-K1-BASE64-RUST-LAX is the open Rust child.
