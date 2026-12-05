# M-PY-HMAC: CPython 3.14.8 `hmac`, the RFC 2104 construction, with SHA-256

File: `grammar/PyHmac.lean` (module `grammar.PyHmac`, namespace `Assure.PyHmac`), importing `grammar.Sha256` only
(M-SHA256, in the tree at this base). Citation: `CITATION.json` beside this file. Proposed row: `ROWS.json`.
Status: **complete** for the names below; no open goal. One run of the node's own driver at release 3.14.8 agreed with
the model on all 148 listed cases, none of them on a recorded raise. `validated_releases` is empty: a release stands
on that list only when the tree's own footing job has made its footing, and that job has not run for this node. What
the case list and the runs are is under "The case list and the runs" below.

## Source

CPython 3.14.8, `Python-3.14.8/Lib/hmac.py` inside the source tarball
`https://www.python.org/ftp/python/3.14.8/Python-3.14.8.tar.xz`, file sha256
`10e8952ae06300f63a1a8f4898f7f828e8e5ad17bf29240d4e2d106418f0226b` (269 lines, re-hashed in this unit). The tarball's
sha256 `c2215904f02b175596dc49351585104f4bc20341e1c47378b26a2c274360ce73` was **not re-hashed in this unit**: the
tarball is not among its inputs, only the cited file taken from it. That python.org's SPDX SBOM states this sha256
for the tarball is given as received; `registry_digest` repeats it with its kind, written `sha256:` and then the same
hex.

`Lib/hashlib.py` (sha256 `88fa624821fbdee7eb2ef87c2437b207afe328cf117c7463367e2db5eb1af492`) was read only to see
where `_get_digest_constructor`'s `str` arm lands (`hashlib.new`); no clause cites it.

The surface names no public entry point (`hmac.new`, `HMAC(...)`, `hmac.digest`): it is the Python text of
`_compute_digest_fallback`, and of `HMAC._init_old`, `HMAC.update` and `HMAC.digest` on an object `_init_old` built.
`HMAC.update` and `HMAC.digest` are public methods, stated only for such an object. Which text a public call runs is
Not established item 2.

## The statement (as in CITATION.json; lines of `Lib/hmac.py` at 3.14.8)

- C0 (29-39, 42, 52-54, 108, 109, 111, 113, 114-115, 116, 118-119, 132, 136, 137-138, 149, 172, 180, 184, 257, 258,
  259-261, 263-264, 265-267). The preamble, in two parts after its subject: the calls the statement speaks of, which
  run the Python text only (one `_compute_digest_fallback`; one `_init_old`, then `update` and `digest`, with the
  `_current` that `digest` calls, on one object of class exactly `HMAC`, whose class declares slots and whose `_hmac`
  is None); the names the cited lines read, the module's and the interpreter's, replaced by nobody; a key and message
  pieces of class exactly bytes, and a digest argument of which the isinstance test returns; the hash at one place,
  the constructor `_get_digest_constructor` makes of the digest argument in the form its two tests fix, and
  `warnings.warn` at a second, on the module the import statement of `_init_old` binds, each spoken of through its
  answers alone, on conditions (hash-object calls that return; `digest()` of class exactly bytes; for the class form,
  a `digest_size` that can be read); the hash objects come from that constructor, the copy of 2d apart; the parameters
  `H` and `bs`, with `bs` one value for every object and every read and a block size at which the padded key can be
  built; and code that changes any of these is left out.
- C1a (259, 261; with 21-22, 29-39, 258). One-shot block size: `block_size` of an object made with no data, else 64.
- C1b (262-263; with 21-22, 29-39, 258). A key longer than B becomes the digest of an object made with the key.
- C1c (264; with 21-22, 29-39). `ljust(B, b'\0')`: zero bytes up to B, never shortened.
- C1d (265, 267; with 21-22, 29-39, 258-259). Inner object: key through `trans_36`, then the message.
- C1e (266, 268-269; with 21-22, 29-39, 258, 260). Outer object: key through `trans_5C`, then the inner digest; the
  result is the outer digest.
- C2a (118-120, 121-123, 124, 126-128, 129; with 21-22, 29-39, 50, 111, 113-115). Class block size: `block_size`
  when present and at least 16, else (after `warnings.warn` returns) the class's `blocksize`, 64.
- C2b (131-132, 136, 137-138; with the same heading and object lines). The key as in 1b and 1c at that B; outer
  through `trans_5C`, inner through `trans_36`.
- C2c (139-140, 149-152; same). A constructor `msg` not None is the first `update`; `update` feeds the inner only.
- C2d (172-192; same). `digest()`: a copy of the outer, given the inner digest, digested.

### Checks of the statement against the source

Clause C0 is the scope of the statement and holds several sentences, each checked against the lines C0 cites.

Clause `0` is the preamble. It names the calls the statement speaks of by their functions: `_compute_digest_fallback`
(257), and `_init_old` (108), `update` (149), `_current` (172) and `digest` (184) on one object of class exactly
`HMAC`, whose class declares slots that hold none of those four names (52-54), so that each is found on the class, and
whose `_hmac` is None (113). Its first part fixes the names the cited lines read as the module's and the
interpreter's, replaced by nobody. Its second part puts the hash at one place, the constructor
`_get_digest_constructor` makes of the digest argument in the form the tests of lines 30 and 32 fix, read anew at each
call of the wrapper in the second and third forms (34-35, 38), and `warnings.warn` at a second place (121, 126), on
the module the import statement of line 109 binds, and speaks of whatever stands at each through its answers alone. It
names the hash objects and the parameters `H` and `bs`. It carries the conditions the clauses are stated under: a key
and message pieces of class exactly bytes; a digest argument of which the isinstance test of line 32 returns; an
import statement that returns; hash-object calls that return; hash objects whose `digest()` returns bytes; for the
class form, hash objects whose `digest_size` can be read, as `_init_old` does on the inner one at 116, before the
block size at 118; one `block_size` for every object and every read; and a block size at which the padded key can be
built (the `ljust` call at 264 and at 136 returns). Its last sentence but one leaves out code that changes any of
these, and its last says which of its sentences are conditions. Each sub-clause opens with its subject ("The one-shot
construction", "The class form") and holds no line number.

Checked against the source: the one-shot form reads `block_size` with `getattr(..., 64)` from the first object it
makes (259, 261) and has no lower bound (so `oneShotBlock` keeps any natural number, 0 included); the class form reads
it from the inner object, the second it makes (115, 118-119), and updates the outer before the inner (137 then 138),
an order the model does not see since the two objects are separate; `_current` tests `self._hmac` for truth (177),
which None fails; the copy at 180 is a hash object no constructor call returned, and clause 0 sets it apart;
`HMAC.copy` (160-169) also makes an object whose `_hmac` is None, from copies of the two hash objects, and the
statement does not speak of it, since `_init_old` did not build it.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of a call the clause names, of the process those calls are made in, or of an answer one of them is given, which no cited line shows; by the clause's last sentence the statement speaks only of a one-shot construction, or a class form, of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer one of those calls is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The lines were read from Lib/hmac.py 6-24, 29-39, 42-56, 108-140, 149-152, 172-192 and 257-269 of the pinned 3.14.8 archive, comment-only and blank lines apart.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of calls that run the Python text of CPython's module hmac and of no other text:" | condition, explicit: the calls the statement speaks of, and what they are handed | hmac.py 257-257 is the function's head; 42-42 names the class; 108-108, 149-149, 172-172 and 184-184 are the four methods' heads |
| 1, last part | "which with the _current that digest calls is the class form." | definition, that digest calls _current is shown by hmac.py 172-192 |  |
| 2, first part | "The class declares slots, and the names _init_old, update, _current and digest are none of them," | shown, that an object of a class that declares slots has no dictionary of its own, and so finds a name that is no slot on its class, is the interpreter's own | hmac.py 52-54 |
| 2, last part | "its _hmac is None, as _init_old leaves it." | shown, set there, and assigned by no cited line of the three other methods | hmac.py 113-113, 149-152, 172-192 |
| 3 | "From the import of the module to the return of the last of those calls, _compute_digest_fallback, _get_digest_constructor," | condition, the process |  |
| 4 | "The key, the msg of the one-shot construction and each m are of class exactly bytes," | condition, what the calls are handed; the test is at hmac.py 32-32 |  |
| 5 | "The hash stands at one place, the constructor that _get_digest_constructor makes of the digest argument," | shown, the three forms and the two tests that fix which; that this is the place the hash stands at is a definition | hmac.py 29-39 |
| 6 | "In the second and third forms what stands there, hashlib.new or the argument's new," | shown | hmac.py 33-35, 37-38 |
| 7 | "A second place is warnings.warn, as the lines of _init_old evaluate it on the module that the method's import statement binds." | definition, the import statement is hmac.py 109-109, and the lines that evaluate it are 121-123 and 126-128 |  |
| 8 | "At each place the statement speaks of whatever callable stands there during those calls, through its answers alone, on these conditions:" | condition, explicit: what an answer is; the calls, the import and the read are at hmac.py 109-109, 114-115, 116-116, 121-123, 126-128, 132-132, 137-138, 149-152, 172-192, 259-261, 263-264, 265-267 and 268-269 |  |
| 9 | "The reads the cited lines make of a hash object's block_size are spoken of with the parameter bs below." | treatment |  |
| 10, first part | "Each hash object, other than the copy of 2d, is what the constructor returns when called with no data or with the key;" | shown | hmac.py 114-115, 132-132, 259-260, 263-263 |
| 10, last part | "the copy of 2d counts as given the bytes the outer hash object has been given." | condition, what an answer is: what the copy of a hash object holds; the copy is made at hmac.py 180-180 |  |
| 11 | "The hash enters as two parameters:" | condition, what an answer is: that a hash object's digest is a function of the bytes it was given, and that the block size read is one value for every object and every read; the reads of it are at hmac.py 118-119 and 261-261; that the ljust call then returns is the interpreter's own |  |
| 12 | "From the start of the first of those calls to the return of the last, code that changes one of those names," | condition, the process, explicit in what it leaves out |  |
| 13 | "Each sentence of this clause that says something is so of a call it names," | treatment |  |

## The model

- `oneShotBlock bs` (C1a): `b` for `some b`, 64 for `none`. `classBlock bs` (C2a): 64 for `none` or `some b` with
  `b < 16`, else `b`. Each clause is also stated pointwise, apart from its definition: C1a by `oneShotBlock_spec`,
  C2a by `classBlock_spec`.
- **The Prop** `IsHmac H B key msg out` (C1b to C1e), written pointwise and sharing no definition with the program:
  there are `k0 k ipad opad` with (1b) `B < key.length → k0 = H key` and `key.length ≤ B → k0 = key`; (1c)
  `k.length = max B k0.length`, `k[i]? = k0[i]?` below `k0.length` and `k[i]? = some 0` from there to `k.length`;
  (1d) `ipad.length = k.length` and `ipad[i]? = some (k[i] ^^^ 0x36)`; (1e) the same for `opad` with `0x5C`, and
  `out = H (opad ++ H (ipad ++ msg))`.
- **The program** `hmac H B key msg`, from the control flow of 257-269: the test `key.length > B` (262) choosing
  `H key`; `ljust` (264: append `B - length` zero bytes when shorter, else unchanged); `translate` (a table lookup by
  the byte's index, `getD`); the tables `trans5C`/`trans36` built as at 21-22 as `xorTable c`, the xor mapped over
  `List.range 256`; the inner bytes `translate trans36 key2 ++ msg`, the outer `translate trans5C key2 ++ H inner`,
  the result `H outer`.
- **The class form** as a value, `Obj` (the bytes given so far to the inner and the outer object). Clause 2 has no
  Prop of its own: C2a is `classBlock`, C2b `Obj.init` (111-138 at `classBlock bs`, key digest at 132 as `H key`, no
  message), C2c `Obj.update` (149-152: inner only; the constructor `msg`, 139-140, is the first piece), C2d
  `Obj.digest` (`H (o.outer ++ H o.inner)`; the copy at 180 is the value itself), each with its clause number in a doc
  comment. `Obj.stream` with `hmac_iff` ties C2b, C2c and C2d to `IsHmac` at `classBlock bs`. It has `classBlock` on
  both of its sides and holds whatever `classBlock` returns, so it says nothing of C2a: C2a rests on
  `classBlock_spec`, and C1a, the block size of `hmacTableHex`, on `oneShotBlock_spec`.
- `Obj.Reads H bs key o m`: `o.inner = (Obj.init H bs key).inner ++ m ∧ o.outer = (Obj.init H bs key).outer`.
- `hmacSha256 key msg := hmac Assure.Sha256.digest 64 key msg`: the block size 64 is what the interpreter's SHA-256
  object reports, which is Not established item 5.
- `IsHashObj new update digest H`: constructed with `d`, then fed `ds`, the object digests to `H (d ++ ds.flatten)`.

## Parameters

`H : List UInt8 → List UInt8` (what a hash object's `digest()` returns for the bytes it was given) and
`bs : Option Nat` (its `block_size` attribute) are parameters of the Prop and the program. No theorem assumes a
property of `H` silently: `hmac_longKey` states its hypothesis on the digest's length (`hd : (H key).length ≤ B`),
and no other theorem restricts `H`. In this model a hash object is the bytes it was given, and Not established item
3 is the place that reading is stated. `bs` is one value for every object and every read, and Not established item
13 is the place that reading is stated. The tree's SHA-256 model instantiates `H` (`hmacSha256`, `objSha256Hex`);
Not established items 4 and 5 are what would close that instance against the interpreter.

## Theorems (all proved; axioms at most propext and Quot.sound)

Each statement below is the Lean file's text, from `theorem` to the `:=` that opens its proof.

```lean
theorem hmac_iff (H : List UInt8 → List UInt8) (B : Nat) (key msg out : List UInt8) :
    IsHmac H B key msg out ↔ hmac H B key msg = out

theorem oneShotBlock_spec (bs : Option Nat) :
    (bs = none → oneShotBlock bs = 64) ∧ (∀ b, bs = some b → oneShotBlock bs = b)

theorem classBlock_spec (bs : Option Nat) :
    (bs = none → classBlock bs = 64) ∧
    (∀ b, bs = some b → b < 16 → classBlock bs = 64) ∧
    (∀ b, bs = some b → 16 ≤ b → classBlock bs = b)

theorem Obj.stream (H : List UInt8 → List UInt8) (bs : Option Nat) (key : List UInt8) (ds : List (List UInt8)) :
    Obj.digest H (ds.foldl Obj.update (Obj.init H bs key)) = hmac H (classBlock bs) key ds.flatten

theorem Obj.stream_same (H : List UInt8 → List UInt8) (bs : Option Nat) (key : List UInt8) (ds : List (List UInt8))
    (h : ∀ b, bs = some b → 16 ≤ b) :
    Obj.digest H (ds.foldl Obj.update (Obj.init H bs key)) = hmac H (oneShotBlock bs) key ds.flatten

theorem Obj.stream_small (H : List UInt8 → List UInt8) (b : Nat) (key : List UInt8) (ds : List (List UInt8))
    (h : b < 16) :
    Obj.digest H (ds.foldl Obj.update (Obj.init H (some b) key)) = hmac H 64 key ds.flatten

theorem length_hmacSha256 (key msg : List UInt8) : (hmacSha256 key msg).length = 32

theorem hmac_longKey (H : List UInt8 → List UInt8) (B : Nat) (key msg : List UInt8)
    (hk : key.length > B) (hd : (H key).length ≤ B) :
    hmac H B key msg = hmac H B (H key) msg

theorem hmac_zeroPad (H : List UInt8 → List UInt8) (B n : Nat) (key msg : List UInt8)
    (h : key.length + n ≤ B) :
    hmac H B (key ++ List.replicate n 0) msg = hmac H B key msg

theorem sha256_isHashObj :
    IsHashObj (fun d => Assure.Sha256.Reader.update Assure.Sha256.Reader.init d) Assure.Sha256.Reader.update
      Assure.Sha256.Reader.final Assure.Sha256.digest

theorem Obj.init_reads (H : List UInt8 → List UInt8) (bs : Option Nat) (key : List UInt8) :
    Obj.Reads H bs key (Obj.init H bs key) []

theorem Obj.update_reads (H : List UInt8 → List UInt8) (bs : Option Nat) (key : List UInt8) (o : Obj)
    (m d : List UInt8) (h : Obj.Reads H bs key o m) : Obj.Reads H bs key (o.update d) (m ++ d)

theorem Obj.digest_reads (H : List UInt8 → List UInt8) (bs : Option Nat) (key : List UInt8) (o : Obj)
    (m : List UInt8) (h : Obj.Reads H bs key o m) : Obj.digest H o = hmac H (classBlock bs) key m
```

Helper lemmas in the file, the same way:

```lean
theorem xorTable_getD (c b : UInt8) : (xorTable c).getD b.toNat 0 = b ^^^ c

theorem length_translate (t k : List UInt8) : (translate t k).length = k.length

theorem getElem?_translate_xor (c : UInt8) (k : List UInt8) (i : Nat) (h : i < k.length) :
    (translate (xorTable c) k)[i]? = some (k[i] ^^^ c)

theorem length_ljust (k : List UInt8) (w : Nat) : (ljust k w).length = max w k.length

theorem getElem?_ljust_lt (k : List UInt8) (w i : Nat) (h : i < k.length) : (ljust k w)[i]? = k[i]?

theorem getElem?_ljust_ge (k : List UInt8) (w i : Nat) (h1 : k.length ≤ i) (h2 : i < max w k.length) :
    (ljust k w)[i]? = some 0

theorem ljust_append_zeros (k : List UInt8) (n w : Nat) (h : k.length + n ≤ w) :
    ljust (k ++ List.replicate n 0) w = ljust k w

theorem Obj.foldl_update (o : Obj) (ds : List (List UInt8)) :
    ds.foldl Obj.update o = { inner := o.inner ++ ds.flatten, outer := o.outer }

theorem classBlock_eq_oneShotBlock (bs : Option Nat) (h : ∀ b, bs = some b → 16 ≤ b) :
    classBlock bs = oneShotBlock bs
```

`xorTable_getD` (the table's entry at every byte `b` is `b ^^^ c`) is proved by `List.getElem?_range`, not by
evaluation over the 256 bytes. No theorem rests on `decide`, `rfl` or evaluation over a closed constant taken as a
sample of its inputs. Where `rfl` closes a goal:

- in `hmac_iff` (both directions), `Obj.stream` and `Obj.digest_reads`, the goal is over free variables, after
  rewriting;
- in `getElem?_ljust_lt`, the goal is `k[i]? = k[i]?`, in the branch where `ljust` leaves the key unchanged;
- in `oneShotBlock_spec`, the goals are `oneShotBlock none = 64` and `oneShotBlock (some b) = b`; in
  `classBlock_spec`, the goal is `classBlock none = 64`; in `classBlock_eq_oneShotBlock`, the `none` arm is
  `classBlock none = oneShotBlock none`. The three goals at `none` are closed equations, 64 = 64 once the
  definitions unfold. Each is one arm of a full case split on the block size, not a sample.

In `classBlock_eq_oneShotBlock`, `rfl` is also the proof of `some b = some b` handed to the hypothesis. The only
`decide` in the file is in the body of `inDomain`, a definition.

Open goals: none.

## The case list and the runs

The run recorded here was made by the node's own driver. It put nothing in the place of a name the cited lines read:
it called the cited functions as each case says and handed them a Python function as the digest argument, which in 72
of the 148 cases returns a wrapper over the interpreter's SHA-256 object that reports the case's block size, or none,
and records the bytes given and the digest at every `digest()`; a copy of the wrapper is a new wrapper given the same
bytes. Each case ran with every warning let through and kept, and 19 of the 148 recorded one. So no recorded call
stands outside clause 0 on account of a replaced name. Each figure below is a figure of that run. `CITATION.json`
lists no validated release and its conformance values are empty, since the run was not made by the tree's own footing
job.

`CASES.json` holds 148 cases, inputs only. `CONFORMANCE.json` names the run's record and its observed tables, which
are in this folder as the run wrote them. The run was made once, on a host, at the commit that added the case list;
the Lean file and the case list are the same bytes there as here. For each case it called the interpreter's own
`hmac` text, checked byte for byte against the cited file, and had Lean's kernel decide the case's equations against
the entry points below: 199 on outcomes (a case that reads several digests has one for each) and 148 on the domain.
In that run all 148 cases agree and all are inside the domain. Six cases sit at the domain's bounds, and two have a block size
of 0. A planted equation that must fail is in the replay file and outside the counts.

What agreement shows here. No recorded function raised in any case, so no case closes on a recorded raise: 0 of
148. In the 72 cases whose hash is a recording wrapper the model reads the hash from the run's table, and a key the
table lacks answers the empty digest. Each of the 247 recorded digests is 32 bytes and none is empty, so a miss is
told from every recorded answer, and the last lookup of a case must hit for its digest to come out.

This is the list's second conformance run. The first was made on 146 of these cases under an earlier wording of the
case list, which said of itself that it was written before any run, and all 146 agreed. That wording was false.
Before any commit of the list it had been dry-run on a Mac against that machine's own interpreter, release 3.14.6,
whose `Lib/hmac.py` is the cited file byte for byte. A list of 140 cases ran first and all 140 agreed. The clause
labels were then respelt and the six cases at the bounds added; the inputs of the 140 did not change. The 146 cases
then ran twice. With each equation closed by `rfl`, 144 agreed and the two largest did not close: the elaborator
reached its step limit, and with the limit lifted a file of those cases passed the Mac's 8 GB memory cap. With each
equation decided by the kernel directly, the form the runs use, all 146 agreed. The two cases at a block size of 0
were added after the first conformance run, at a reviewer's suggestion, and were dry-run on the same Mac before the
second. A Mac run is an illustration and no evidence. The list is committed anew with a sentence that is true of
it, and the record in this folder is the second run's.

## Entry points for the conformance run

All return lowercase hex through `Assure.Sha256.hex`:

- `hmacSha256Hex (key msg : List UInt8) : String`: `hex (hmacSha256 key msg)` (clause 1 with SHA-256).
- `objSha256Hex (key : List UInt8) (pieces : List (List UInt8)) : String`: `Obj.digest` after
  `Obj.init Assure.Sha256.digest (some 64) key` is fed `pieces` in order (clause 2 with SHA-256).
- `hmacTableHex (table : List (List UInt8 × List UInt8)) (dflt : List UInt8) (bs : Option Nat) (key msg : List UInt8) : String`:
  `hex (hmac H (oneShotBlock bs) key msg)` with `H m = (table.lookup m).getD dflt` (`tableH`).
- `objTableHex (table : List (List UInt8 × List UInt8)) (dflt : List UInt8) (bs : Option Nat) (key : List UInt8) (pieces : List (List UInt8)) : String`:
  `Obj.digest H` after `Obj.init H bs key` is fed `pieces`, with the same `H`.

The unit's own definitions are non-recursive. The list functions an entry point reaches, among them `List.map`, `List.foldl`,
`List.lookup` (with the list equality it calls on its keys), `List.range`, `List.replicate`, `List.getD`, `List.length`
and `++`, are structural. `inDomain`, which the kernel also evaluates on each case, reaches `List.flatten`,
`Option.getD` and the decision of `≤` on natural numbers. The byte xor in
`xorTable` (`x.toUInt8 ^^^ c`) is not one of them: it reaches core's xor on natural numbers, one of the operations
the kernel evaluates natively on literals, as the SHA-256 node's xor does. The conversion beside it, `Nat.toUInt8`,
reaches core's modulo on natural numbers. Core's definitions of that xor and of that modulo were not read in this
unit, and neither is claimed to be structural. The entry points also reach the SHA-256 node's `digest` and `hex`;
that node's file holds no `partial`, `termination_by` or `decreasing_by`.

**Outcomes.** Clause C0 states both texts for hash objects whose `digest()` returns a value of the exact type bytes. Under that condition the
one-shot construction returns bytes (269) and so does the class form's `digest()` (192), so this model has no
outcome type: a returned `bytes` value `v` maps to the hex string of `v`. A `digest()` that returns another type is
Not established item 16. Outside the statement, and no case of this model: a missing digest
argument (`TypeError`, 74-75, through `HMAC(...)`); a key or message of another type, which raises for some types and
returns a value for others (expected from the Python text, not run: a `bytearray` key or message returns a value,
and a `memoryview` key no longer than the block raises `AttributeError` at 264 or 136, having no `ljust`; Not
established items 8, 11 and 14); a hash object without `digest_size` (`AttributeError` at 116, class form only); a
`RuntimeWarning` raised as an error under a filter (121-123, 126-128); a hash-object call that raises.

For the class form, a constructor `msg` that is not None is passed as the first element of `pieces`.

## Tools

No `example` is in the Lean file and no constant was computed outside Lean: the tables are built in Lean from their
definition at 21-22 and their entries proved for every byte. No table was transcribed by hand from a data file.

## The domain

`inDomain` is the set of inputs for which agreement with the library is claimed and on which a counterexample counts. A block size that is present is at most 256; the key is at most 1024 bytes; there are at most 16 pieces; the pieces hold at most 1024 bytes in all. The one-shot form's message is one piece, and the SHA-256 entry points have no block size argument. It reads the input alone, and CITATION.json names it as `theorems.domain`. No theorem takes it as a hypothesis: the theorems hold for every input.

The conjuncts of `inDomain`, as they stand in the Lean file, each beside the Not established item that goes with it:

- `decide (bs.getD 0 ≤ 256)`: a block size that is present is at most 256. Item 12.
- `decide (key.length ≤ 1024)`: the key is at most 1024 bytes. Item 12.
- `decide (pieces.length ≤ 16)`: there are at most 16 pieces. Item 12.
- `decide (pieces.flatten.length ≤ 1024)`: the pieces hold at most 1024 bytes in all. Item 12.

The four are size bounds of one kind and share item 12, which names each of them.

The surface's thresholds inside these bounds, each of which the cases are to straddle: a block size present or
absent; a present block size of 15 against 16 in the class form; a key of B bytes against B+1; a key shorter than B;
a digest longer than the block; and SHA-256's padding boundary (messages of 55 and 56 bytes).

## Not established

1. Not established: Agreement of the real library with the model beyond the listed cases. Work that would establish it: A model of the cited source with a proof against it, or a drawn case set of a stated size.

2. Not established: Which text a public call runs: no clause states it (the dispatch in HMAC.__init and in hmac.digest). Read from the source: a digest argument that is neither a str nor an instance of the built-in function type fails both type tests and reaches the Python text whichever C modules import (through HMAC(...), once its key and digest checks pass: a bytes or bytearray key and a truthy digest argument). Not established: the text reached for a str or a built-in function, which depends on which C modules import and on what they raise. Work that would establish it: The dispatch node, with one kind of digest argument per case the type tests tell apart, and classes for a Python function, a name, a built-in function that the OpenSSL module does not hold as a constructor, and an interpreter without each C module.

3. Not established: The reading of a hash object as a store of the bytes it is given: a constructor called with data yields a fresh object given that data; two constructed objects do not affect each other; copy() yields an independent object given the same bytes; digest() returns H of the bytes given and changes nothing; and the object has a digest_size (without one the class form raises AttributeError where the one-shot form returns a value). IsHashObj states the constructor-and-update part for a pure object. Work that would establish it: For each hash, a read of the pinned source of its object; the conformance run is evidence.

4. Not established: That the interpreter's SHA-256, called once on a message, is the SHA-256 node's digest. An external pin, already a proposed row of that node (P-K1-SHA256-MODEL-PIN), which states the one-call hex digest and nothing else. Work that would establish it: As that row says; the run is evidence.

5. Not established: That the interpreter's SHA-256 object reports block_size 64 and meets the reading of the hash-object item with H the SHA-256 node's digest (constructor data, several update calls, copy(), a repeated digest()). The SHA-256 node's one-call pin does not state this. Work that would establish it: A read of the pinned C source of that object, proposed as its own pin; the run is evidence.

6. Not established: That the OpenSSL and the built-in HMAC implementations, one-shot and streaming, return the value of clauses 1 and 2 on every input (external pins). Work that would establish it: A model of either C path.

7. Not established: Every hash other than SHA-256, the SHA-1, SHA-384 and SHA-512 instances among them. Work that would establish it: A model of each hash; the construction is reused unchanged.

8. Not established: That len, the length comparison against the block size, bytes.ljust and bytes.translate are as clauses 1b to 1e read them; and a key that is a bytearray rather than bytes. Work that would establish it: A read of the pinned C source (stringlib_ljust_impl in Objects/stringlib/transmogrify.h, bytes_translate_impl in Objects/bytesobject.c, and the bytearray counterparts; these names are given as received, not read in this unit), with classes for a bytearray key.

9. Not established: A block_size that is negative, not an integer, or too large for the padded key to be built. Work that would establish it: An integer-valued block size in the model (a negative value makes the length test true for every key, the empty one included), an outcome for the padding call raising, and wrapper classes at -1 and above the platform's size limit.

10. Not established: Construction when warnings.warn raises (a filter that turns RuntimeWarning into an error): the class form then raises where the one-shot form returns a value. Work that would establish it: An outcome type with a raised case, a parameter for whether the call returns, and a class under an error filter.

11. Not established: A hash object whose constructor, update, copy or digest raises; a message that is not bytes; a subclass of HMAC with another blocksize. Work that would establish it: An outcome type carrying the exception, and a class for each.

12. Not established: Inputs outside `inDomain`: a block size above 256, a key above 1024 bytes, more than 16 pieces, or more than 1024 message bytes. The theorems hold at every size; the bound is where agreement with the library is claimed, and it is set by the cost of evaluating a case in the kernel. Work that would establish it: A run and a kernel replay at larger sizes.

13. Not established: The parameter bs as one value: that every hash object a constructor returns reports the same block_size, and the same on each read. The one-shot construction reads it once, from the first object it constructs; the class form tests for it and then reads it, on the second object it constructs. A constructor whose objects report different block sizes is accepted by the Python text and cannot be held by one bs. Work that would establish it: A block size per object and per read in the model, with wrapper classes whose objects report different block sizes; and for each hash, a read of the pinned source of its object.

14. Not established: A key that is neither bytes nor bytearray: the Lean key is a list of bytes, and neither text checks the key's type (the check on the key is in HMAC.__init__, which no clause speaks of). Expected from the Python text, and not established: a memoryview key no longer than the block reaches the padding call, which raises AttributeError since a memoryview has no ljust; a longer one is first replaced by the digest of a hash object constructed with it, and where that digest is bytes a value is returned. Work that would establish it: A key type in the model and an outcome type with a raised case, with classes for a memoryview key on each side of the block size and for the other buffer types.

15. Not established: That bytes((x ^ 0x5C) for x in range(256)) and bytes((x ^ 0x36) for x in range(256)) build the 256-entry tables that clauses 1d, 1e and 2b name, and that getattr with the default 64 and hasattr tell an absent block_size from a present one as clauses 1a and 2a read them. A block_size that is a property whose read raises an exception other than AttributeError, and, for the class form, a digest_size whose read raises, are outside the statement. Work that would establish it: A read of the pinned C source of the bytes constructor, range, the integer xor, getattr and hasattr (not read in this unit), or a model of the interpreter's evaluation of these expressions, with an outcome for an attribute read that raises; the conformance run is evidence.

16. Not established: A hash object whose digest() returns a value that is not bytes (a str, a bytearray, None): the model's `H` returns a byte list and cannot carry the value's type. Work that would establish it: A result type for H that carries the kind of value, an outcome type with a raised case, and wrapper classes for each kind.

17. Not established: `update` and `digest` on an object that `HMAC.copy` built (hmac.py 160-169), which the statement does not speak of. Work that would establish it: A clause for `HMAC.copy` and a case class that copies between updates.

18. Not established: A key, a message piece or a digest() value that is an instance of a subclass of bytes overriding __len__, ljust or translate: the Python text calls the override, and the model's byte lists cannot hold it. Work that would establish it: Wrapper classes for each, with an outcome for what the override returns.

19. Not established: That the interpreter a run uses is a build of the pinned source tarball. A run checks the bytes of the Lib/hmac.py it imports against the cited file's sha256 and records the interpreter's version line; it does not re-hash the tarball, so the artefact's sha256 in a run's record is the pinned value and not one the run computed. Work that would establish it: A build of the interpreter from the pinned tarball inside the run, or a published record of the build that ties the interpreter in use to that tarball.

20. Not established: That a case's equation would fail if the model asked the hash for a key the library did not give it, shown by an equation and not only read. No recorded function raised in any of the 148 cases, so no case closes on a recorded raise: 0 of 148. In the 72 cases whose hash is a recording wrapper, a key the run's table lacks answers the empty digest, and each of the 247 recorded digests is 32 bytes, so a miss at a case's last lookup cannot give the library's digest. That a miss at an earlier lookup cannot either is read from the construction, where the earlier digest is part of the later key; no equation removes a row to show it. Work that would establish it: A replay with one more equation for each recorded row, the row taken out and the outcome required to change; or an entry point in which a miss is its own answer.

21. Not established: How the run records what the functions outside the cited lines answer: the travelling driver puts a recording object in the place of each such function and, where a function cannot be replaced, records one call up or by its own call after the library returned. A replaced object can change the path the library takes, so each table holds the answers on the path the driver's objects gave. Work that would establish it: Observation from the interpreter's own call and return events, with nothing put in a callable's place, under a call description that the base's own harness runs.

22. Not established: A call that clause 0 leaves out by its sentences on the names, on the digest argument, on the two places and on other code: a name it fixes bound otherwise than the module's own lines and the interpreter bind it; a digest argument on which the isinstance test raises; an import of warnings in _init_old that raises, or a warn that is no callable; a callable at a place that changes such a name, the object, the key, a message piece or what stands at the other place; other code that changes one of them during the calls; or an object of a subclass of HMAC. Work that would establish it: A node whose clause 0 takes such a call, stated by the reads and the calls the cited lines make.

23. Not established: That every recorded call of the run stands inside the conditions clause 0 puts on the two places (each constructor call returning a hash object, each digest() a value of class exactly bytes, warnings.warn returning), shown by a program over the recorded cases and not only read from the account of the run above. Work that would establish it: A program that holds each case's recorded answers against each condition of clause 0, or the tree's own footing job on this statement.

The C function and file names in item 8 (`stringlib_ljust_impl`, `Objects/stringlib/transmogrify.h`,
`bytes_translate_impl`, `Objects/bytesobject.c`) are given as received, not read in this unit. Items 4 and 5 name
M-SHA256's proposed row `P-K1-SHA256-MODEL-PIN` (in that node's ROWS.json at this base) only for item 4. Item 12
is the domain's. Items 13 to 16 and 18 are limits that clause 0 and clauses 1a, 1d, 1e, 2a and 2b rest on. Item 17 is the object
`HMAC.copy` builds; item 19 is what a run can re-hash of the interpreter; item 20 is how the run records answers.
