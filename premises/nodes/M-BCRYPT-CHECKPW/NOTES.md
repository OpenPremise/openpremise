# M-BCRYPT-CHECKPW: a Lean model of bcrypt `checkpw`

File: `grammar/BcryptCheckpw.lean` (module `grammar.BcryptCheckpw`, namespace `Assure.BcryptCheckpw`, no imports:
core only). Library and release: `CITATION.json` (PyPI `bcrypt` 5.0.0, its sdist
`bcrypt-5.0.0.tar.gz`, sha256 `f748f7c2d6fd375cc93d3fba7ef4a9e3a092421b8dbf34d8d4dc06be9492dfdd`). Proposed row:
`ROWS.json` (one row, `P-LIB-BCRYPT-CHECKPW-5-0-0`, premised, no edge).

Surface: what `bcrypt.checkpw(password, hashed_password)` gives for a password and a hash text, both of class exactly
`bytes`: the bool it returns, or the `ValueError` it raises, through the lines of the Rust function `hashpw` that it
calls. The package's functions are compiled code. The cited files are three members of the sdist, the Rust and the
Python source file that define the functions and the crate lock file that names the crates' releases, each named by its
member name and sha256:

| member | sha256 | lines |
|---|---|---|
| `bcrypt-5.0.0/src/_bcrypt/src/lib.rs` | `8ec7b06fcd7fcf391428cc51370a8e16331f391887486d4bb04e25798cbbff7f` | 224 |
| `bcrypt-5.0.0/src/bcrypt/__init__.py` | `72ff8dba9217e8fee8e80e0f2bf174babe886680ebdc69efcb314ef64d7ac0a4` | 43 |
| `bcrypt-5.0.0/src/_bcrypt/Cargo.lock` | `7ed23731480a808f74530c070c2a5a6d3e06a22be1de4ff8a29d3b5c784c34dc` | 374 |

Two more members are named in the items below, and no clause cites them:
`bcrypt-5.0.0/src/_bcrypt/Cargo.toml` (sha256 `c4f772f0c5f8b215669065fed003abdf500cd181ef012cdc044821b7660ea38f`,
28 lines) and `bcrypt-5.0.0/pyproject.toml` (sha256
`f1db63a88c9fb4c947257cccc2b1e672145222557a8679514d80122115d07dc4`, 79 lines).

## The statement

Bytes are Python `bytes`. Each clause below is the text of `CITATION.json` for that clause, word for word, with code
marks added; the parenthesis after it gives its cited ranges, and a range with no file named is of
`src/_bcrypt/src/lib.rs`. The line ranges are in the `citations` of `CITATION.json`.

- **C0.** The statement speaks of a call of the function `checkpw`, written `bcrypt.checkpw(password, hashed_password)`, on the module object `bcrypt` that the package's own import makes, an object of class exactly the language's module class, `types.ModuleType`, whose own dictionary holds under the name `checkpw`, from that import to the call, the compiled function `checkpw` of the compiled module `bcrypt._bcrypt` that the package's own import lines bind there, and on which the read `bcrypt.checkpw` gives what that dictionary holds under that name, where `password` and `hashed_password` are each an object of class exactly `bytes`, given by position. From the import of the package to the return of the call, the names the cited lines read from their own modules and from the language's built-in names are bound as the release's own lines and the language bind them, and the objects so bound are as those lines and the language made them: `checkpw` in `bcrypt` is the compiled function `checkpw`, exported by the compiled module `bcrypt._bcrypt` and imported from it by the package; that function calls the Rust function `hashpw` of the same source directly and reads no name of the module, so that no Python name `bcrypt.hashpw` is read by the call; and the crates the cited lines call are those of the releases the crate lock file names. What `BASE64_ENGINE.decode`, the `try_into` to sixteen bytes, `bcrypt::hash_with_salt` and `format_for_version` answer together, as `hashpw` runs them, for a password, a cost, a version and 22 salt bytes is taken as given: they raise `ValueError` with the message "Invalid salt", or they give an object of class exactly `bytes`. By "as `hashpw` runs them" the statement names the calls of those four that the Rust function `hashpw` makes in its own body, `hashpw` being called by `checkpw` with `password` as its argument `password` and `hashed_password` as its argument `salt`. Of those calls, `BASE64_ENGINE.decode` takes the first 22 bytes of the third piece, the `try_into` to sixteen bytes takes what the decode gives, `bcrypt::hash_with_salt` takes the password, the cost and those sixteen bytes and runs inside `py.detach`, and `format_for_version` takes the version and is called on what `bcrypt::hash_with_salt` gives. Their answer together is the one value `hashpw` ends with: the raise of `ValueError` with the message "Invalid salt" that the `map_err` after the decode, after the `try_into` or after `bcrypt::hash_with_salt` gives, which leaves `hashpw` at once, or else the `bytes` object `hashpw` returns. That object, which they give, is the one `pyo3::types::PyBytes::new` makes from the bytes, by `as_bytes`, of the text `format_for_version` gives. The bytes they give, in clause 7, are the bytes of that object, which `checkpw` reads by `as_bytes` and compares with `hashed_password` by `ct_eq`. Clauses 1 to 7 stand in the order the call runs them, and each of clauses 2 to 7 speaks only of a call that no earlier clause has ended. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (15-26, 68-73, 122-134, 137-143 and 193-198; `src/bcrypt/__init__.py` 13-25; `src/_bcrypt/Cargo.lock` 12-13, 18-19, 213-214 and 300-301)
- **C1.** When `password` is longer than 72 bytes, `ValueError` is raised with the message "password cannot be longer than 72 bytes, truncate manually if necessary (e.g. my_password[:72])", whatever `hashed_password` is. (85-89 and 139)
- **C2.** Otherwise `hashed_password` is cut at every byte `$` into pieces, the empty pieces are dropped, and when the pieces left are not exactly three, `ValueError` is raised with the message "Invalid salt". (94-99)
- **C3.** Otherwise, when the first piece is none of the four texts `2y`, `2b`, `2a` and `2x`, `ValueError` is raised with the message "Invalid salt". (101-109)
- **C4.** Otherwise, when the second piece is not one optional byte `+` followed by one or more ASCII digits whose decimal value is below 2 to the 32, as `std::str::from_utf8` and `parse::<u32>` require, `ValueError` is raised with the message "Invalid salt", and else that value is the cost. (110-113)
- **C5.** Otherwise, when the third piece is shorter than 22 bytes, `ValueError` is raised with the message "Invalid salt". (115-117)
- **C6.** Otherwise `BASE64_ENGINE.decode`, the `try_into` to sixteen bytes, `bcrypt::hash_with_salt` and `format_for_version` are run in that order, each at most once and each only where the one before it did not raise, on the password as given, with no byte of it tested by the release's own lines, a zero byte included, and with the cost, the version and the first 22 bytes of the third piece, and when one of them raises, that `ValueError` with the message "Invalid salt" leaves `checkpw`. (122-134 and 139)
- **C7.** Otherwise `checkpw` returns True when `ct_eq` finds the bytes they give equal to the whole of `hashed_password`, of one length and byte for byte, and False otherwise. (131-134 and 139-142)

### What was held against the cited lines

Each clause was read against these lines of `src/_bcrypt/src/lib.rs`, unless another member is named:

- **C0**: 15-26 (the `use` lines, among them `base64::Engine`, `pyo3::types::PyBytesMethods`,
  `std::convert::TryInto` and `subtle::ConstantTimeEq`, and the constant `BASE64_ENGINE`); 68-73 (the signature of
  `hashpw`, with its arguments `password` and `salt`); 122-134 (the calls `BASE64_ENGINE.decode(&remainder[..22])`,
  `try_into`, `bcrypt::hash_with_salt(password, cost, raw_salt)` inside `py.detach`, each followed by its `map_err`
  and `?`, and `pyo3::types::PyBytes::new` on `hashed.format_for_version(version).as_bytes()`); 137-143 (the
  function `checkpw`: its call `hashpw(py, password, hashed_password)?`, then `as_bytes`, `ct_eq(hashed_password)`
  and `into`); 193-198 (the module `_bcrypt` and its `#[pymodule_export]` of `checkpw`, `gensalt`, `hashpw` and
  `kdf`); `src/bcrypt/__init__.py` 13-25 (the import from `._bcrypt`, which binds the name `checkpw` at line 21, the
  one line of the package's `.py` files that binds it); `src/_bcrypt/Cargo.lock` 12-13, 18-19, 213-214 and
  300-301 (`base64` 0.22.1, `bcrypt` 0.17.1, `pyo3` 0.26.0 and `subtle` 2.6.1).
- **C1**: 85-89 (the test `password.len() > 72` and the `PyValueError` with the message), and 139.
- **C2**: 94-99 (`split(|&b| b == b'$')`, `filter(|s| !s.is_empty())`, `collect`, `try_into` to `[&[u8]; 3]` and
  its `map_err`).
- **C3**: 101-109 (the match on the byte texts `b"2y"`, `b"2b"`, `b"2a"` and `b"2x"` at 102-105, and the raise at
  107).
- **C4**: 110-113 (`std::str::from_utf8` and its `map_err` at 111; `parse::<u32>` and its `map_err` at 113).
- **C5**: 115-117 (the test `remainder.len() < 22`).
- **C6**: 122-134 (each of the `map_err` after `BASE64_ENGINE.decode`, after `try_into` and after
  `bcrypt::hash_with_salt` ends in `?`, at 124, 126 and 130, so that a step that raises ends the call and the
  steps after it do not run), and 139.
- **C7**: 131-134 and 139-142 (`as_bytes` at 140, `ct_eq(hashed_password)` at 141, `into` at 142).

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from src/_bcrypt/src/lib.rs 15-26, 66-74, 83-143, 191-198 and src/bcrypt/__init__.py 11-26 of the pinned 5.0.0 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call of the function checkpw, written bcrypt.checkpw(password, hashed_password)," | condition, explicit | lib.rs 137-143 name the function, 193-198 its export; __init__.py 13-25 its import |
| 2, first part | "From the import of the package to the return of the call, the names the cited lines read" | condition, the process |  |
| 2, second part | "checkpw in bcrypt is the compiled function checkpw, exported by the compiled module bcrypt._bcrypt" | shown | lib.rs 137-143, 193-198; __init__.py 13-25 |
| 2, third part | "that function calls the Rust function hashpw of the same source directly and reads no name of the module," | shown | lib.rs 137-143 |
| 2, fourth part | "and the crates the cited lines call are those of the releases the crate lock file names." | condition, the build's; Cargo.lock 12-13, 18-19, 213-214 and 300-301 name the releases |  |
| 3, first half | "What BASE64_ENGINE.decode, the try_into to sixteen bytes, bcrypt::hash_with_salt and format_for_version answer together," | treatment |  |
| 3, second half | "they raise ValueError with the message "Invalid salt", or they give an object of class exactly bytes." | condition, what the four answer together is of one of two kinds; sentence 6 gives the lines that make each |  |
| 4, first half | "By "as hashpw runs them" the statement names the calls of those four" | definition |  |
| 4, second half | "hashpw being called by checkpw with password as its argument password and hashed_password as its argument salt." | shown | lib.rs 139-139 |
| 5 | "Of those calls, BASE64_ENGINE.decode takes the first 22 bytes of the third piece," | shown | lib.rs 122-134 |
| 6 | "Their answer together is the one value hashpw ends with:" | shown | lib.rs 122-134 |
| 7 | "That object, which they give, is the one pyo3::types::PyBytes::new makes" | shown | lib.rs 131-134 |
| 8 | "The bytes they give, in clause 7, are the bytes of that object," | shown | lib.rs 139-142 |
| 9 | "Clauses 1 to 7 stand in the order the call runs them," | treatment |  |
| 10 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- `Version`, `Key`, `Outcome`, `Params` and `Asks`, as the types of the surface. Bytes are `List UInt8`; a cost is a
  `Nat`.
- `splitDollar`, `pieces`, `versionOf`, `digitsValue` and `parseCost` are clauses 2, 3 and 4 as functions. They are
  the statement's own vocabulary. `splitDollar` keeps the empty runs, which the model takes as what the `split` of
  `hashpw` gives. `pieces` drops them, as the `filter` of `hashpw` does. `parseCost` strips one leading byte 43 and
  then reads one or more digits below 4294967296.
- `Checks` (the Prop) is an inductive relation on outcomes with one constructor per way the call ends. Each
  constructor carries its own test and the passing of every earlier test, in the statement's order. Its doc
  comments name the clause:

  | constructor | clause | outcome |
  |---|---|---|
  | `tooLong` | 1 | `tooLong` |
  | `notThree` | 2 | `invalidSalt` |
  | `badVersion` | 3 | `invalidSalt` |
  | `badCost` | 4 | `invalidSalt` |
  | `shortSalt` | 5 | `invalidSalt` |
  | `hashRaises` | 6 | `invalidSalt` |
  | `compared` | 7 | `returned (decide (out = hashed))` |

  The source ends the call at ten places. Clause 4's two raises, the `map_err` after `std::str::from_utf8` (line
  111) and the `map_err` after `parse::<u32>` (line 113), fall to `badCost`. Clause 6's three raises, the `map_err`
  after `BASE64_ENGINE.decode` (line 124), after `try_into` (line 126) and after `bcrypt::hash_with_salt` (line
  130), fall to `hashRaises`. The Prop calls neither `checkpw` nor `checkpwAsked`.
- `checkpw` (the program) follows lines 85-142 in their order: the length test, the cut and the count of pieces,
  the version, the cost, the third piece's length, the parameter, then the comparison.
- `checkpwAsked` is the same program over answers that may be absent. It reads `Q.hash` once, at clause 6, on the
  key the program builds there, and nowhere else. A `none` there gives `none`.
- `ask`, `checkpwRun` (the entry point), `Agrees`, `Params.asks` and `Covers` are the interface over a table of
  answers: `ask` gives the answer of the first row whose key equals the question, and `none` where no row
  has it.
- `inDomain` is the domain: the password and the hash text each at most 1024 bytes. It reads the input alone.

The entry point takes the password and the hash text each as its bytes, and the parameter as a table whose keys are the
node's own structure `Key` (a password's bytes, a natural, a `Version` and a list of bytes of any length; the program
asks only with a list of 22, the first 22 bytes of a third piece that has at least 22) and whose answers are `Option
(List UInt8)`. It decodes nothing.

### The Lean file, by a count over it

The entry point `checkpwRun` reaches, through other definitions of the file, these declarations of the
file, in the file's order: `Version` (line 13), `Key` (21), `Outcome` (28), `Asks` (37), `splitDollar` (41),
`pieces` (50), `versionOf` (54), `digitsValue` (62), `parseCost` (68), `checkpwAsked` (120) and `ask` (146); and,
among the equality instances the file's own `deriving` lines make, the one for `Key` (line 26), which `ask` takes
at `K := Key` in `checkpwRun` (line 152), and through it the one for `Version` (line 18). The equality instance for
`Outcome` (line 32) and the declarations `Params`, `Checks`, `checkpw`, `Agrees`, `Params.asks`, `Covers` and
`inDomain` are not among them. Of the definitions reached, `splitDollar` calls itself on the tail of the list it
matches (lines 44 and 45), `ask` calls itself on the tail of the list it matches (line 148), and no other calls
itself. The file holds `partial`, `termination_by`, `decreasing_by` and `let rec` 0 times each.

Proof lines that close a fact between literals. The rule for the list that follows: a proof line is listed where
`decide`, `rfl`, `simp`, `omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in
which no variable stands. A line whose goal or hypothesis holds a variable is not listed, though `simp` may decide a
test between literals on the way to closing it. By the rule: lines 262, 265 and 271 (`rfl`: `some Outcome.invalidSalt`
is itself) and line 270 (`cases` then `rfl`, two goals: the one for the answer `none` is that same equation, and the
one for `some` names the answer's bytes), in `checkpwAsked_total`; line 335 (`rfl`: `Outcome.invalidSalt` is itself),
in `not_three_pieces`; lines 351, 353 and 357 (the same), in `password_only_through_hash`; and lines 310 to 315
(`cases`: a hypothesis that sets `Outcome.returned true` equal to `Outcome.tooLong` once and to `Outcome.invalidSalt`
five times), in `returns_true_iff`. That is 14 lines in four theorems. `checkpwAsked_total` is named under `theorems`
in `CITATION.json` (as `asked_total`); it states its fact of every input it names, and each of its four lines closes
one case inside its proof. The other three are not named there, and no other theorem uses any of the three, by a
program over the file. Beside the rule, eleven lines found by a traced run of the file (Lean 4.35.0, with the trace of
`simp`'s rewrites; the trace is not kept in the tree) and not by the hand read: lines 195, 198, 202, 204, 206 and 208,
in the join `checkpw_iff`; lines 257 and 268, in `checkpwAsked_total`; line 298, in `long_password_raises`; lines 346
and 355, in `password_only_through_hash`. Each is a `simp only` that starts on a goal naming an input and, after its
rewrites, ends by the core reflexivity lemma on an equation between two identical closed constructor terms
(`Outcome.tooLong`, `Outcome.invalidSalt`, or `some` of one). By the rule they are not listed, since the goal each
starts on holds a variable; they are named here because what each ends on is a fact between literals. `checkpw_iff` is
named under `theorems` as `join`; `long_password_raises` is not named there. Not listed, by the rule, since the goal or
hypothesis each closes holds a variable: line 239 (`cases` of `none = some o`), in `checkpwAsked_sound`
(`asked_sound`); line 277 (`cases` of `ask [] k = some a`, whose left side is `none` by the first line of `ask`), in
`ask_mem`, which `checkpwRun_sound` (`entry_sound`) uses; line 334 (a term `rfl`: `[v, c, r].length = 3`, against the
hypothesis that it is not 3), in `not_three_pieces`; and lines 210 and 356, where a `simp only` closes a goal whose two
sides name an input. Lines 317, 318 and 323, in `returns_true_iff`, are steps on terms with variables: `injection` (the
constructor's injectivity) on `Outcome.returned true = Outcome.returned (decide (out = hashed))`, `of_decide_eq_true`
on `true = decide (out = hashed)`, and `simp only [decide_true]` on `decide (hashed = hashed)`. By the same traced run
lines 199 and 200 are given no open goal: the `simp only` of line 198 closes its case. No proof line uses `decide` or
`native_decide` as a tactic, and no theorem's statement is an equation between closed terms. The list by the rule was
made by a read of every proof line of the file, lines 166 to 357, by hand against the rule, and held against the traced
run's lines; no program of the tree makes it. Not established: that the list is whole. Work that would establish it: a
listing by the checker itself, or a second read of the file against the rule.

## Outcomes, by the class and the argument of what the function returns or raises

Each outcome is matched by exact class, never by subclass:

- `Outcome.tooLong`: exactly `ValueError`, whose one argument is the message of clause 1.
- `Outcome.invalidSalt`: exactly `ValueError`, whose one argument is "Invalid salt".
- `Outcome.returned b`: the returned value, of class exactly `bool`, with `b = true` for True.

A raise of another class or with another message maps to no constructor.

The map from a call to the entry point's arguments:

- `password` is the bytes of the first argument, and `hashed` is the bytes of the second.
- Each row of the table has as its key:
  - the password's bytes;
  - the cost;
  - the version: `Version.twoY` for `2y`, `Version.twoB` for `2b`, `Version.twoA` for `2a`, `Version.twoX` for
    `2x`;
  - the 22 salt bytes.
- Each row has as its answer `some` of the bytes of the `bytes` object the parameter gives for that key, or `none`
  where its answer is the raise of `ValueError` with the message "Invalid salt". How a row's answer is obtained is
  the Not established item below on the place at which the parameter is observed.

## Theorems

Every theorem quantifies over every input it names. The axioms each name below depends on are `propext`, and for
`checkpwAsked_total` `propext` and `Quot.sound`. Variables: `P : Params`, `Q : Asks`, `password hashed : List UInt8`.

- `checkpw_iff (o : Outcome) : checkpw P password hashed = o ↔ Checks P password hashed o` (the join; no hypothesis
  on the input).
- `checkpwAsked_sound (o : Outcome) (h : checkpwAsked Q password hashed = some o) (hA : Agrees Q P) :
  checkpw P password hashed = o`.
- `checkpwAsked_total : checkpwAsked P.asks password hashed = some (checkpw P password hashed)`.
- `ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) : (k, a) ∈ t`
  (a helper).
- `checkpwRun_sound (hash : List (Key × Option (List UInt8))) (o : Outcome)
  (h : checkpwRun password hashed hash = some o) (hC : Covers hash P) : checkpw P password hashed = o`.
- `long_password_raises (h : 72 < password.length) : checkpw P password hashed = Outcome.tooLong`.
- `returns_true_iff : checkpw P password hashed = Outcome.returned true ↔ password.length ≤ 72 ∧
  ∃ v c r ver n, pieces hashed = [v, c, r] ∧ versionOf v = some ver ∧ parseCost c = some n ∧ 22 ≤ r.length ∧
  P.hash ⟨password, n, ver, r.take 22⟩ = some hashed`.
- `not_three_pieces (hl : password.length ≤ 72) (h : (pieces hashed).length ≠ 3) :
  checkpw P password hashed = Outcome.invalidSalt`.
- `password_only_through_hash (P' : Params) (password' : List UInt8) (hl : password'.length = password.length)
  (hh : ∀ n ver s, P'.hash ⟨password', n, ver, s⟩ = P.hash ⟨password, n, ver, s⟩) :
  checkpw P' password' hashed = checkpw P password hashed` (the stretch). No byte of the password, a zero byte
  included, is read by the modelled lines except through the parameter.

Open goals: none. Every named theorem is in the file and closed.

## Parameters (each a Not established item below)

One parameter, `Params.hash`. It stands for what `BASE64_ENGINE.decode`, the `try_into` to sixteen bytes,
`bcrypt::hash_with_salt` and `format_for_version` answer together at `src/_bcrypt/src/lib.rs` lines 122-134: `none`
where they raise "Invalid salt", else the bytes they make. It is keyed by the password, the cost, the version and
the first 22 bytes of the third piece.

Three theorems carry a hypothesis on the parameter's answers, by their binders: `checkpwAsked_sound`
carries `hA : Agrees Q P` (that `P` gives every answer `Q` gives); `checkpwRun_sound` carries `hC : Covers hash P`
(that `P` gives each row's answer); and `password_only_through_hash` carries
`hh : ∀ n ver s, P'.hash ⟨password', n, ver, s⟩ = P.hash ⟨password, n, ver, s⟩` (that `P'` answers for
`password'` as `P` answers for `password`, at every cost, version and salt). No other theorem of the file carries
a binder on `P.hash`, `Agrees` or `Covers`.

## The domain

`inDomain password hashed := decide (password.length ≤ 1024) && decide (hashed.length ≤ 1024)`. The join carries no
hypothesis on the input, so the domain needs no theorem of its own. Each of its two conjuncts has a Not established
item below: a password above 1024 bytes, and a hash text above 1024 bytes.

The thresholds the statement and the Lean file hold:

| threshold | value | statement | Lean file |
|---|---|---|---|
| the password's length | above 72 bytes raises | clause 1 | `checkpw`, line 104 |
| the count of pieces | exactly three | clause 2 | `checkpw`, line 106 (the list `[v, c, r]`) |
| the cost's value | below 4294967296, 2 to the 32 | clause 4 | `parseCost`, line 70 |
| the third piece's length | at least 22 bytes | clause 5 | `checkpw`, line 113 |
| the domain's two lengths | at most 1024 bytes each | the two domain items | `inDomain`, line 161 |

## Constants and the tool that gives them

The byte values are those the interpreter's `ord` gives, and the bound 4294967296 is what `2 ** 32` gives, under
`Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`:

| byte | value |
|---|---|
| `$` | 36 |
| `+` | 43 |
| the digits | 48 to 57 |
| `2` | 50 |
| `y` | 121 |
| `b` | 98 |
| `a` | 97 |
| `x` | 120 |

The file holds no table transcribed by hand from a data file. The four version texts in `versionOf` are the byte
strings of lines 102-105, written as numbers. The file holds no example.

## Not established

Each item below is the item of `CITATION.json`'s `not_established` list at the same place, in its words, with code
marks added and the first letter of the work set in capitals.

- Not established: the parameter: what the decode of 22 bytes under `BASE64_ENGINE` gives (which bytes it refuses, and what it does with the low bits of the last symbol), and what `bcrypt::hash_with_salt` and `format_for_version` give for a password, a cost and sixteen salt bytes (for which costs they refuse, what they do with a zero byte and with the password's length, and the text they write); none of it is read from a cited line, and the bytes of the `base64` crate 0.22.1 and of the `bcrypt` crate 0.17.1 are not in the artefact; the parameter stands at `src/_bcrypt/src/lib.rs` lines 122-134. Work that would establish it: Models of `Engine::decode` under the release's engine and of `hash_with_salt` and `format_for_version` at those crate releases, from those crates' own pinned source, composed with this node by a theorem that puts their function in the parameter's place.
- Not established: the release's own lines inside the parameter, 125-126 (the conversion `try_into` of the decoded bytes to sixteen, with its raise by `map_err`), 130 (the `map_err` of the error of `bcrypt::hash_with_salt`) and 131-134 (the bytes object `pyo3::types::PyBytes::new` makes): the model takes them with the parameter and states none of them; whether any 22 bytes that the decode accepts give other than sixteen bytes, and so reach the raise at 125-126, is not read from a cited line. Work that would establish it: The decode's model above, with a theorem that 22 symbols that decode give sixteen bytes, after which those lines are stated in this node.
- Not established: an answer of the parameter that is neither a raise of `ValueError` with the message "Invalid salt" nor a bytes object: a Rust panic inside `bcrypt::hash_with_salt`, `format_for_version` or the decode, which no cited line maps to a raise and whose passing to the caller of `checkpw` is taken as given, or a failure of `pyo3::types::PyBytes::new` to make the bytes object; clause 0 takes the answer as one of the two, and the model's answer type has no kind for another. Work that would establish it: A cited reading of the two crates at their releases and of `pyo3`'s handling of a panic, an answer kind and an outcome for it, and cases; until then a case that records such an answer is reported and is not counted as agreement.
- Not established: what `split` at the byte `$`, the `filter` of empty pieces, the `try_into` to an array of three, `std::str::from_utf8`, `parse::<u32>` and the slice `[..22]` answer, which the cited lines call on the bytes of `hashed_password` for clauses 2, 4 and 5: their answer is taken as given, in the form the model's `pieces`, `parseCost` and `List.take` state; no cited line carries it, and the sdist names two lower bounds for the Rust release, `1.74.0` at `src/_bcrypt/Cargo.toml` line 7 and `>=1.64.0` at `pyproject.toml` line 58, and not the release its compiled module was built with. Work that would establish it: A cited reading of the Rust core library's source at the release the build used, recorded by the build.
- Not established: the comparison: what `ct_eq` of the `subtle` crate 2.6.1 answers when `checkpw` calls it on the bytes of the parameter's answer and on `hashed_password` is taken as given, and the model states it as list equality, true exactly when they are of one length and equal byte for byte; and the time it takes, which nothing here states. Work that would establish it: A cited reading of `subtle`'s `ConstantTimeEq` for slices at 2.6.1; for the time, a model of the compiled code, which no node of this tree has.
- Not established: what a raise carries beyond its class and its one argument: `tooLong` and `invalidSalt` stand, by the map the notes give, for exactly `ValueError` with the one message of clause 1 and of clauses 2 to 6, and the model holds no message as data and nothing of the exception's cause, context, notes or traceback. Work that would establish it: The two messages as data in the outcome, the other fields in the record, and cases that read them.
- Not established: a `password` or `hashed_password` that is not of class exactly `bytes`: a `str`, a `bytearray`, a `memoryview`, a subclass of `bytes`, None or another object, each of which reaches the argument extraction of `pyo3` 0.26.0 for the `&[u8]` arguments of `checkpw`, whose answer is taken as given and whose code is outside the artefact; the model's input type holds a list of bytes; a type restriction. Work that would establish it: A cited reading of that crate's extraction of `&[u8]`, an input kind for each and cases.
- Not established: an argument given by keyword, or a call with too few or too many arguments: the extraction is `pyo3`'s. Work that would establish it: The same reading, and cases.
- Not established: a process in which a name the cited lines read was replaced or changed after import: the name `checkpw` in the module `bcrypt` or in `bcrypt._bcrypt`, or the compiled module itself; a replaced Python name `bcrypt.hashpw` changes nothing here, since line 139 calls the Rust function `hashpw` directly. Work that would establish it: A parameter for each, or a scope clause and cases.
- Not established: a call made on a module object `bcrypt` other than the one the package's own import makes, on one whose class is another than the language's module class (a subclass set on it after the import, for one, which may answer the read of `checkpw` itself), or on one whose own dictionary holds under the name `checkpw`, at any time from the import to the call, an object other than the compiled function `checkpw` of `bcrypt._bcrypt`: clause 0 leaves it out. Work that would establish it: A scope clause and a statement for each.
- Not established: that the compiled module the run imports is the compiled form of the cited lines: the artefact the citations name and the module the run imports are to be the same bytes, and the sdist holds Rust source that is compiled before any import. Work that would establish it: A recorded build from the pinned sdist and the crate archives `src/_bcrypt/Cargo.lock` pins by checksum, each by sha256, with the compiler's own version line, whose output the run imports and names by sha256.
- Not established: that the run observes the parameter at no place inside the call under test: lines 122-134 call Rust functions compiled into the module, and no attribute, global name or argument of the interpreter reaches them; each row is the answer of the module's public `hashpw` called by the run on the row's key, written as a hash text, and not an answer recorded inside the call of `checkpw`; the key of each row is computed by the run from the case's two arguments as clauses 2 to 5 give it, and is not a question the library was seen to ask, so that the removal of a row and a planted wrong question show what the model asks and not what lines 94-123 hand on, and a reading of the cut, the version, the cost or the 22 bytes that is wrong in the model and in the run's key alike shows only in a case whose outcome it changes. Work that would establish it: A recorder at the crate functions in a build made for it, or the models of the first item, after which the node has no parameter.
- Not established: `hashpw` as a function of its own (the bytes it returns), `gensalt` (lines 28-66, which reads a random source) and `kdf` (lines 145-191): this statement says nothing of them. Work that would establish it: A node for each.
- Not established: any release of the package but 5.0.0: the statement is written from the lines of 5.0.0 alone. Work that would establish it: That release's own sdist pinned, its lines cited, and its own statement, in its own node.
- Not established: a password above 1024 bytes: the theorems hold at every length, and the bound is where agreement with the library is claimed; the bound of 1024 bytes is 952 bytes above the 72 bytes of clause 1, so that clause 1's test lies inside the domain. Work that would establish it: A run and a kernel replay with longer passwords.
- Not established: a hash text above 1024 bytes: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: A run and a kernel replay with longer hash texts.
- Not established: agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.

## Conformance

No run is recorded in the node. Every conformance field of `CITATION.json` is empty, and `validated_releases` is
empty. The cited lines read no clock and no random source, and the surface is handed no function.
