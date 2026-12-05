# M-UTF8: a Lean model of UTF-8 and the maximal-subpart error report

File: `grammar/Utf8.lean` (module `grammar.Utf8`, namespace `Assure.Utf8`). Sources and releases: `CITATION.json`
(The Unicode Standard 16.0.0 chapter 3 section 3.9; RFC 3629).

## The model (stated from the standards, not from Table 3-7)

- `IsScalar c`: §3.9 D76, `c < 0x110000` and not a surrogate.
- `encode c`: §3.9 Table 3-6 / RFC 3629 §3, the 1-4 byte bit distribution.
- `EncodesChar s`: the bytes are `encode c` of one scalar value (D85a, D92).
- `WellFormed l`: the bytes are the concatenation of `encode` over a list of scalar values (D92; RFC 3629 §4
  `UTF8-octets = *( UTF8-char )`).
- `IsCharPrefix s`: a non-empty initial subsequence of one well-formed sequence (D93b's wording).
- `IsErrorStart l p`: `take p` is well-formed and no longer prefix is: the first offset where no well-formed prefix
  extends.
- `IsReport l p len`: the bytes are ill-formed, `p` is the error start, and `len = none` exactly when the bytes from
  `p` to the end are a character prefix (end of data), otherwise `some k`, `k` the maximal subpart's length (the
  longest character prefix at `p`, or 1).

Table 3-7's ranges (`K1Spec.contRanges`) are not part of the model; `encodesChar_iff` proves them equal to Table 3-6
over scalar values, and every later theorem goes through that.

## Theorems (all quantified over every byte list / ByteArray)

- `encodesChar_iff (w xs)`: `EncodesChar (w :: xs) ↔ ∃ rs, K1Spec.contRanges w.toNat = some rs ∧ xs.length =
  rs.length ∧ contOk rs xs = true` (Table 3-6 over scalars = Table 3-7).
- `wellFormed_cons`: one-step unique decoding (the lead byte fixes the length).
- `decodeScan_none_iff (f l p)`: `l.length ≤ f → (K1Spec.decodeScan f l p = none ↔ WellFormed l)`.
- `validateUTF8_iff (d)`: `d.validateUTF8 = true ↔ WellFormed d.toList`.
- `utf8DecodeError_none_iff (d)`: `K1Spec.utf8DecodeError d = none ↔ WellFormed d.toList`.
- `fromUTF8?_isSome_iff (d)`: `(String.fromUTF8? d).isSome ↔ WellFormed d.toList`.
- `fromUTF8?_toUTF8 (d s)`: `String.fromUTF8? d = some s → s.toUTF8 = d`.
- `fromUTF8?_spec (d)`: well-formed → `∃ s, String.fromUTF8? d = some s ∧ s.toUTF8 = d`; ill-formed → `none`.
- `char_isScalar (c)`: `IsScalar c.toNat`; `utf8EncodeChar_eq (c)`: `(String.utf8EncodeChar c).map UInt8.toNat =
  encode c.toNat` (core's Char encoding is Table 3-6).
- `fromUTF8?_chars (d s)`: `String.fromUTF8? d = some s → (∀ c ∈ s.toList.map Char.toNat, IsScalar c) ∧
  ((s.toList.map Char.toNat).map encode).flatten = d.toList.map UInt8.toNat` (with `wellFormed_iff_unique`, the
  string's characters are the bytes' unique scalar list).
- `encodeAll_inj`, `wellFormed_iff_unique (l)`: `WellFormed l ↔ ∃ cs, (scalars ∧ (cs.map encode).flatten =
  l.map UInt8.toNat) ∧ ∀ cs', (scalars ∧ same bytes) → cs' = cs` (a well-formed sequence decodes to exactly one list
  of scalar values, which re-encodes to it).
- `decodeScan_report (f l p)`: `l.length ≤ f → K1Spec.decodeScan f l p = some (q, len, r) → p ≤ q ∧
  IsReport l (q - p) len`.
- `errorStart_unique`, `report_unique (l p₁ p₂ len₁ len₂)`: `IsReport l p₁ len₁ → IsReport l p₂ len₂ → p₁ = p₂ ∧
  len₁ = len₂`.
- `utf8DecodeError_report (d p len r)`: `K1Spec.utf8DecodeError d = some (p, len, r) → IsReport d.toList p len`.
- `report_exists (d)`: `¬ WellFormed d.toList → ∃ p len r, K1Spec.utf8DecodeError d = some (p, len, r) ∧
  IsReport d.toList p len`.
- `utf8DecodeError_spec (d)`: `(utf8DecodeError d = none ↔ d.validateUTF8 = true) ∧ ∀ p len r, utf8DecodeError d =
  some (p, len, r) → IsReport d.toList p len ∧ ∀ p' len', IsReport d.toList p' len' → p' = p ∧ len' = len`.
- `utf8ErrorMatches_iff (validUpTo errorLen)`: `K1Texts.utf8ErrorMatches validUpTo errorLen ↔ ∀ d, d.validateUTF8 =
  false → IsReport d.toList (validUpTo d) (errorLen d)`.

Conformance `example`s (evidence, not certificates; closed `rfl` computations): §3.9 Tables 3-8 (non-shortest
forms), 3-9 (surrogates), 3-10 (other ill-formed), 3-11 (truncated) as the division of the bytes into kept runs and
maximal subparts (`substitute`, iterating K1Spec's scan, each step the model's report by `decodeScan_report`); §3.9's
worked example 61 F1 80 80 E1 80 C2 62 80 63 80 BF 64 (first report at 1, length 3); a truncated E1 80 (end of
data); RFC 3629 §7's four examples well-formed, and the model's encoding of U+0041 U+2262 U+0391 U+002E.
These `example … := by rfl` checks in grammar/Utf8.lean are illustrations over closed byte lists: each evaluates the
model on one fixed input and certifies nothing about any other input, and no theorem, premise or claim depends on
them. What certifies the model is the theorems above, each quantified over every byte list it names.

No `decide`, `native_decide` or `rfl` is the basis of any theorem. `decide_eq_true_eq` and the like are simp lemmas
over `decide` of a hypothesis, not evaluation of a closed constant. `omega` closes the bit arithmetic (division and
remainder by constants) for all values.

No lakefile change: the lakefile's `AssureCore` library has `globs = ["grammar.+", ...]`, which is how the existing
grammar files (K1Spec, K1Texts, ...) are included; its `roots` list only the Layout modules. `grammar.Utf8` is built
by the same glob.

## Per premise

### P-RUST-UTF8-ERROR (23543a6d06d1abb53560ca297dd9206cf0951c8c9a83e1bc5f2c1f338d088c15)
- Discharged: the proof child "grammar/K1Texts.lean's utf8ErrorMatches and K1Spec.utf8DecodeError compute the
  maximal-subpart report of the Lean UTF-8 model for every ByteArray": `Assure.Utf8.utf8ErrorMatches_iff` and
  `Assure.Utf8.utf8DecodeError_spec`.
- Open: the two external pins, Rust 1.99.1 `std::str::from_utf8`'s `Utf8Error` (`valid_up_to`, `error_len`) =
  `IsReport`, and CPython 3.14.8's 'utf-8' decoder's first error = `IsReport` with K1Spec's reason text. Both are now
  stated against one model, so with both pins the parent follows.
- `refined_by` statement: "For every ByteArray d with `ByteArray.validateUTF8 d = false`, `K1Spec.utf8DecodeError d`
  is `some (p, len, r)` with `(p, len)` the unique Unicode 16.0.0 §3.9 maximal-subpart report of the bytes
  (`Assure.Utf8.IsReport`), and `K1Texts.utf8ErrorMatches validUpTo errorLen` holds exactly when `(validUpTo d,
  errorLen d)` is that report for every such d (`Assure.Utf8.utf8ErrorMatches_iff`, `Assure.Utf8.utf8DecodeError_spec`)."

### P-PY-TEXT-SEMANTICS (9d870868114050bd7b26a728ec2cbbc8f1a5f1fff0f627df49feb2356e3a2761)
- The ids in this file's headings are the ledger's (premises/PREMISES.json) at the commit this change lands on;
  the id each premise had when this account was written is recorded in that premise's `source` field.
- Discharged: the Lean half of the decode-error child, "on bytes that are not UTF-8, K1Spec.utf8DecodeError is the
  maximal-subpart report of the Lean UTF-8 model": `Assure.Utf8.utf8DecodeError_spec` (and `utf8DecodeError_report`).
  `K1Spec.utf8Message` is by definition `K1Spec.utf8Text` over that report (`utf8Message`'s match on
  `utf8DecodeError`), and K1Texts' `decodeScan_reason` already fixes the reason text from the start byte and length.
- Open: the CPython 3.14.8 pin (`str()` of UnicodeDecodeError over the report, cut to 120 characters); the
  splitLines/pySlice and pyRepr/textOf children (M-PY-TEXT, M-PY-JSON).
- `refined_by` statement: "For every ByteArray d that is not UTF-8, K1Spec.utf8DecodeError d gives the unique
  maximal-subpart report of the Lean UTF-8 model (`Assure.Utf8.utf8DecodeError_spec`)."

### P-K1-INGEST-TRANSCRIPTION (3c5bf959b00fe1d512a872d5397b0e5ad800022864f42c8b709bf8917c5c1cec)
- Discharged: the proof half of the from_utf8 std child, "ByteArray.validateUTF8 decides that model":
  `Assure.Utf8.validateUTF8_iff`.
- Open: the Rust 1.99.1 pin (from_utf8 accepts exactly `WellFormed`); the per-definition equations under M-RUST-SEM.
- `refined_by` statement: "For every ByteArray d, `ByteArray.validateUTF8 d = true` exactly when d's bytes are
  well-formed UTF-8 in the sense of Unicode 16.0.0 §3.9 D92 / RFC 3629 §4 (`Assure.Utf8.validateUTF8_iff`)."

### P-K1-OUTPUT-TRANSCRIPTION (4254cd43166e52e46ba4ef43bd9a1e3d8986ec348a1cf495c5dbae6f14e74bf7)
- Discharged: the proof half of "std::str::from_utf8 is String.fromUTF8?: the Lean UTF-8 model's acceptance, with
  fromUTF8? decoding it": `Assure.Utf8.fromUTF8?_isSome_iff` (acceptance), `Assure.Utf8.fromUTF8?_spec` (the
  string's UTF-8 form is the bytes), `Assure.Utf8.fromUTF8?_chars` (its characters, as numbers, are scalar values
  whose `encode` is the bytes) and `Assure.Utf8.wellFormed_iff_unique` (that list is unique).
- Open: the Rust 1.99.1 pin (from_utf8 accepts exactly `WellFormed` and yields the same characters).
- `refined_by` statement: "For every ByteArray d, `String.fromUTF8? d` is some string exactly when d is well-formed
  UTF-8 (Unicode 16.0.0 §3.9 D92), and then that string's characters are the unique list of scalar values whose
  UTF-8 form is d (`Assure.Utf8.fromUTF8?_isSome_iff`, `Assure.Utf8.fromUTF8?_chars`,
  `Assure.Utf8.wellFormed_iff_unique`)."

### P-K1-JSON (d9d54ec55d55b8616b12b63ff9e604a8e364af89c0a51ef99449a283c489309a)
- Discharged: nothing whole. The child "the Lean JSON model has the properties ... its refusal set (... not UTF-8
  ...)" is M-K1-JSON + M-UTF8; this unit supplies the "not UTF-8" clause's meaning: `validateUTF8_iff`,
  `fromUTF8?_isSome_iff` (whichever the JSON model reads with), and `utf8DecodeError_spec` for its reason/position.
- Open: the JSON model itself (M-K1-JSON) and the reader under Rust semantics.
- Statement a later claim would cite: "`ByteArray.validateUTF8` and `String.fromUTF8?` accept exactly the Unicode
  §3.9 well-formed UTF-8 (`Assure.Utf8.validateUTF8_iff`, `Assure.Utf8.fromUTF8?_isSome_iff`)."

### P-K1-DECODE (32f2b49d17e40fdb09663d01e6da2e08f08fb71809e7c95aca8376c27ada9b8f)
- Discharged: nothing whole. The subset-agreement child (M-K1-JSON + M-PY-JSON + M-UTF8) can use
  `validateUTF8_iff` / `fromUTF8?_spec` for the reader's UTF-8 step. The clause "lone surrogate or encoded surrogate
  bytes" is covered at the byte level: `IsScalar` excludes 0xD800..0xDFFF and Table 3-9's example (ED A0 80 ...) is
  checked as ill-formed; json.loads's `\uD800` escapes are M-PY-JSON's.
- Open: the reader model, the json.loads model, CPython's loads pin, read_snapshot, the table parse.
- Statement a later claim would cite: as for P-K1-JSON.
