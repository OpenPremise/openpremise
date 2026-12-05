# M-WERKZEUG-CHECKPW: a Lean model of Werkzeug `check_password_hash`

File: `grammar/WerkzeugCheckPw.lean` (module `grammar.WerkzeugCheckPw`, namespace `Assure.WerkzeugCheckPw`, no
imports: core only). Library and releases: `CITATION.json` (PyPI `werkzeug` 3.1.9 and 3.1.8, each its own sdist,
the cited file `werkzeug-<release>/src/werkzeug/security.py`). Proposed rows: `ROWS.json`.

Surface: what `werkzeug.security.check_password_hash(pwhash, password)` gives for each stored hash string and
password, both of type str: false, the comparison's answer, or an error. `check_password_hash` is the same text in
both releases; `_hash_internal` differs by four lines that 3.1.9 adds (three comment lines and one blank line), so each release carries its own cited
lines.

## The statement

Each clause speaks of Werkzeug's own cited lines only. What the encoder, the integer parser, the two key derivations
and the comparison do is not stated: they are parameters (below). The language's own operations on the cited lines
(splitting a str, unpacking into names, length, indexing, equality, integer arithmetic) are read as the interpreter
defines them: the model defines them itself, and that it does so rightly is a Not established item. Lines are given
as 3.1.9; 3.1.8.

0. The statement speaks of one call `check_password_hash(pwhash, password)` in CPython, of the function the module
   `werkzeug.security` defines under that name, with `pwhash` and `password` each of class exactly `str`. From the
   import of the module to the return of the call, `check_password_hash`, `_hash_internal` and
   `DEFAULT_PBKDF2_ITERATIONS` are what the module's own lines bound, and `map`, `len`, `ValueError` and the methods
   of `str`, `list` and `bytes` that the cited lines call are the interpreter's, each replaced by nobody. The five
   parameters stand at five places. The encoder is `str.encode`, the interpreter's own method of a `str` of exact
   class. The other four are the expressions `int`, `hashlib.scrypt`, `hashlib.pbkdf2_hmac` and `hmac.compare_digest`
   as the module's lines evaluate them, and at each the statement speaks of whatever callable stands there during the
   call, through its answers alone, on these conditions: it is called as the cited lines call it; the integer parser
   returns a value of class exactly `int` or raises; each key derivation returns a value of class exactly `bytes` or
   raises; the comparison returns True or False or raises; and none changes a name this clause fixes or what stands at
   another of the places. Each of the five gives one input one answer at each of its calls in the call. From the start
   of the call to its return, code that changes one of those names or what stands at one of those places, another
   thread's included, is left out, whatever it changes. Each sentence of this clause that says something is so of the
   call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not
   themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any
   other call. (3-4, 10, 36-39, 52, 58-60, 74, 79-81, 127 and 141-146; 3-4, 10, 36-39, 48, 54-56, 70, 75-77, 123 and
   137-142.)
1. A stored string with fewer than two dollar signs gives false, whatever else it and the password hold; otherwise
   it is split at the first two dollar signs into method, salt and hash, and the hash keeps any further dollar
   signs. (141-144; 137-140.)
2. The method is split at every colon into a name, the first part, and arguments, the rest; then the salt and then
   the password are passed to the encoder. (37-39; 37-39.)
   2a. An exception from either encoding is the encoding error, and it comes before the name is examined, so it wins
   over every error of clauses 3 to 7. (38-39 before 45, 63 and 84; 38-39 before 41, 59 and 80.)
3. The name scrypt with no argument uses n = 2^15, r = 8 and p = 1; with arguments, where the integer parser answers
   with a value or a ValueError, exactly three arguments each answered with a value are n, r and p, while a
   ValueError from the parser or any other count of arguments is the scrypt-arguments error. (45-54; 41-50.)
   3a. The scrypt key derivation is called with the encoded password, the encoded salt, n, r, p and a memory limit
   of 132 * n * r * p; Werkzeug checks none of these values before the call. (56-60; 52-56.)
4. The name pbkdf2 with no argument uses the hash name sha256 and 1,000,000 iterations; with one argument, that
   argument as the hash name and 1,000,000 iterations; with two, the first as the hash name and the integer parser's
   reading of the second as the iteration count; with three or more, the result is the pbkdf2-arguments error and
   the parser is not called. (10 and 63-76; 10 and 59-72.)
   4a. With two arguments, an exception from the integer parser, of any class, is the result unchanged (the parser
   error); with no argument, with one, and with two when the parser answers with a value, the PBKDF2 key derivation
   is called with the hash name, the encoded password, the encoded salt and the iteration count, none of them
   checked by Werkzeug first. (64-71 and 72-81; 60-67 and 68-77.)
5. Any other name, the empty one included, is the unknown-method error, and not false. (45, 63, 84-85 and 141-146;
   41, 59, 80-81 and 137-142.)
6. The result is the comparison's answer on the text the key derivation yields and the stored hash, in that order;
   an exception from the comparison is the comparison error. (146; 142.)
7. An exception from the key-derivation call of either branch is the derivation error, and it comes before the
   comparison is attempted. (57-62, 78-83 and 146; 53-58, 74-79 and 142.)

### The clauses against the cited lines

- 2: "then" follows the source's order: the colon split (line 37) stands before the salt's encoding (38) and the
  password's (39), in both releases.
- 3: the clause reads "with arguments, where the integer parser answers with a value or a ValueError, exactly three
  arguments each answered with a value are n, r and p, while a ValueError from the parser or any other count of
  arguments is the scrypt-arguments error". It does not say that every argument is answered: the source is
  `n, r, p = map(int, args)` under a handler that names ValueError (lines 52-53; 3.1.8: 48-49), and how many of the
  arguments the parser meets, and in which order, is the interpreter's unpacking and not Werkzeug's text. The clause
  states neither that order nor that bound. They are in the model (`ScryptArgs` and `unpack3`: in order, the first
  four at most, the first answer that is not a value decides) under the Not established item on the scrypt branch,
  and they change an outcome only when the parser raises an exception that is not a ValueError.
- 3 and 4: `scrypt`, `pbkdf2` and `sha256` are written without code markup in CITATION.json's text; they are the
  source's string literals (lines 45, 63 and 67; 3.1.8: 41, 59 and 63).
- 4a: the clause names its cases, "with no argument, with one, and with two when the parser answers with a value",
  where "otherwise" would take in three or more arguments. The call (lines 78-81; 3.1.8: 74-77) runs in those cases
  and in no other: three or more arguments raise before it (75-76; 71-72). So 4a cites lines 64-71 (3.1.8: 60-67),
  which hold the count of the arguments and the cases of none and of one, beside 72-81 (68-77).
- 5: "Any other name" rests on the two name tests at lines 45 and 63 (3.1.8: 41 and 59), and "not false" on lines
  141-146 (137-142): the call of `_hash_internal` at 146 (142) stands after the try statement, outside it, so the
  handler at 143-144 (139-140), which returns False, does not catch the ValueError raised at 85 (81). So 5 cites
  45, 63 and 141-146 (41, 59 and 137-142) beside 84-85 (80-81).
- Each clause above is followed by its lines in brackets; in CITATION.json the lines are the citations.
- No clause is turned into a Not established item: every clause separates outcomes that a str input reaches.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from src/werkzeug/security.py 3-4, 10-10, 36-39, 52-52, 58-60, 74-74, 79-81, 127-127, 141-146 of the pinned 3.1.9 archive; the lines given are that release's, and for each of them the node's citations give the like range of 3.1.8, whose lines are the same text.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of one call `check_password_hash(pwhash, password)` in CPython," | condition, explicit | security.py 127-127 names the function |
| 2 | "From the import of the module to the return of the call, `check_password_hash`, `_hash_internal` and `DEFAULT_PBKDF2_ITERATIONS` are what the module's own lines bound," | condition, the process |  |
| 3 | "The five parameters stand at five places." | treatment |  |
| 4 | "The encoder is `str.encode`, the interpreter's own method of a `str` of exact class." | shown, for the calls the lines make; that the method is the interpreter's own follows from those lines together with sentence 1's restriction of the two arguments to class exactly `str` | security.py 36-39 |
| 5, first part | "The other four are the expressions `int`, `hashlib.scrypt`, `hashlib.pbkdf2_hmac` and `hmac.compare_digest` as the module's lines evaluate them," | shown | security.py 52-52, 58-60, 74-74, 79-81, 141-146 |
| 5, second part | "and at each the statement speaks of whatever callable stands there during the call, through its answers alone, on these conditions:" | treatment |  |
| 5, third part | "it is called as the cited lines call it; the integer parser returns a value of class exactly `int` or raises;" | condition, explicit, what each answer is, to the end of the sentence |  |
| 6 | "Each of the five gives one input one answer at each of its calls in the call." | condition |  |
| 7 | "From the start of the call to its return, code that changes one of those names or what stands at one of those places," | condition, explicit, the process |  |
| 8 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- `Text := List Nat` (a str as code points, surrogates allowed), `Bytes := List UInt8`, `SInt := Bool × Nat` with
  `toInt`. No `String` appears in the model. The Prop and the program both pass through `toInt` (and through the
  three name constants), and so does the table lookup. Two theorems state `toInt` apart from its definition, each
  over every magnitude m: `toInt_nonneg` (the pair (false, m) is the integer m) and `toInt_neg` (the pair (true, m)
  is the integer minus m).
- `IntAnswer` (`value`, `valueError`, `otherError`) and `Outcome` (`noSplit`, `answer`, `encodeError`,
  `scryptArgsError`, `parserError`, `pbkdf2ArgsError`, `unknownMethodError`, `deriveError`, `compareError`), each
  deriving `Repr` and `DecidableEq`. `returned : Outcome → Option Bool`.
- `Params`: the five parameters `utf8`, `parseInt`, `scrypt`, `pbkdf2`, `compare`; `none` is the function raising.
- `scryptName`, `pbkdf2Name`, `sha256Name`, and the code points 36 (`$`) and 58 (`:`): recomputed with Python's own
  `str.encode`, and they match the file. The default memory limit 132 * 2^15 * 8 * 1 = 34603008 was recomputed with
  Python's own integer arithmetic (it is not a constant of the model, which computes it).
- Splits: `SplitsDollar s m salt h` (the Prop: `s = m ++ [36] ++ salt ++ [36] ++ h ∧ 36 ∉ m ∧ 36 ∉ salt`) and the
  program `splitDollar` (two calls of `breakAt 36`, written for this file); `SplitsColon s parts` (the Prop:
  non-empty, no part holds 58, the parts joined by `[58]` are `s`) and the program `splitColon := List.splitOn 58`.
- The Prop: `Checks P stored password o`, an inductive relation with one constructor per clause path, each with its
  clause numbers in its doc comment. Its declaration is
  `inductive Checks (P : Params) (stored password : Text) : Outcome → Prop where`: an inductive family with the
  outcome as its index, not a `def` with the outcome as a fourth binder. Its type is
  `Params → Text → Text → Outcome → Prop` either way, `check_iff` reads the same, and nothing in the file unfolds
  it. It uses `ScryptArgs` (clause 3; the order of the parser's answers and the bound of four in its `count`,
  `valueError` and `otherError` constructors are the interpreter's unpacking, which clause 3 does not state; its
  `otherError` constructor is the Not established item on the integer parser, labelled so in its doc comment),
  `FirstNonValue` (the first answer that is not a value), `Pbkdf2Args` (clauses 4 and 4a), `Derived` (clause 7) and
  `Derives` (clauses 3 to 7).
- The program: `check` (lines 141-146; 3.1.8: 137-142: the dollar split, `_hash_internal`, the comparison),
  `hashInternal` (lines 37-39 in both releases: the colon split, the salt's encoding, then the password's),
  `methodBranch` (the name tests, in the source's order), `scryptInput` and `unpack3` with `pullInt` (lines 46-54;
  3.1.8: 42-50: the defaults, or the lazy unpacking of `map(int, args)` with the ValueError handler), `pbkdf2Input`
  (lines 64-76; 3.1.8: 60-72: by `len(args)`), `kdf` (the derivation's exception). Written from the source's control
  flow, not from `Checks`.
- The entry point for the conformance run: `checkTable utf8T intT scryptT pbkdf2T compareT stored password : Outcome`,
  which is `check` over `tableParams`: each parameter read from its table by `lookupBy`, the first row whose key
  matches winning (texts and byte lists equal; an integer component matches when its `toInt` equals the argument),
  an absent key taking the raising answer (`none`, or `IntAnswer.otherError`). Every definition it reaches is by
  structural recursion (`breakAt`, `lookupBy`, core's `List.splitOn` through `List.splitOnPPrepend`, and
  non-recursive matches); none uses well-founded recursion, `partial` or `termination_by`.
- The file holds four double quotes, all in two doc comments: `splitDollar`'s (line 100) and `splitColon`'s (line
  214), each quoting the source's `str.split` call. None is in a character literal, a raw string or a guillemet
  name, and the model uses no double quote as a character.

## Outcomes as the caller of the real function observes them

- `noSplit`: `check_password_hash` returns False (the ValueError of the three-name unpacking at line 142, 3.1.8: 138,
  caught at 143-144, 3.1.8: 139-140).
- `answer b`: returns `b` (True or False), the comparison's answer. The run compares returned values through
  `returned`: `noSplit` and `answer false` both give `some false`, `answer true` gives `some true`.
- `scryptArgsError`: Werkzeug's own ValueError with message `'scrypt' takes 3 arguments.` (line 54; 3.1.8: 50).
- `pbkdf2ArgsError`: Werkzeug's own ValueError with message `'pbkdf2' takes 2 arguments.` (line 76; 3.1.8: 72).
- `unknownMethodError`: Werkzeug's own ValueError with message `Invalid hash method '<name>'.` (line 85; 3.1.8: 81).
  These three are ValueErrors told apart by their message text.
- `encodeError`: the exception raised by `salt.encode()` or `password.encode()` (a UnicodeEncodeError for a lone
  surrogate), unchanged.
- `parserError`: the exception raised by `int(...)`, unchanged: at line 74 (3.1.8: 70) of any class; in the scrypt
  branch only one that is not a ValueError (the third answer, which no known case reaches).
- `deriveError`: the exception raised by `hashlib.scrypt` or `hashlib.pbkdf2_hmac` (or their `.hex()`), unchanged.
- `compareError`: the exception raised by `hmac.compare_digest`, unchanged.
  These four are the parameter's own exception and are told apart by which recorded parameter call raised.

## Theorems (each over every input it names; axioms at most propext, Quot.sound, Classical.choice)

The join and nine theorems beside it, each statement as the Lean file has it:

```lean
theorem toInt_nonneg (m : Nat) : toInt (false, m) = Int.ofNat m

theorem toInt_neg (m : Nat) : toInt (true, m) = -(Int.ofNat m)

theorem splitDollar_iff (s m salt h : Text) :
    splitDollar s = some (m, salt, h) ↔ SplitsDollar s m salt h

theorem splitDollar_eq_none_iff (s : Text) : splitDollar s = none ↔ s.count 36 < 2

theorem splitColon_iff (s : Text) (parts : List Text) : splitColon s = parts ↔ SplitsColon s parts

theorem check_iff (P : Params) (stored password : Text) (o : Outcome) :
    check P stored password = o ↔ Checks P stored password o

theorem false_iff (P : Params) (stored password : Text) :
    check P stored password = Outcome.noSplit ↔ stored.count 36 < 2

theorem returned_false_iff (P : Params) (stored password : Text) :
    returned (check P stored password) = some false ↔
      (stored.count 36 < 2 ∨ check P stored password = Outcome.answer false)

theorem unknown_method_not_false (P : Params) (stored password m salt h name : Text) (args : List Text)
    (hs : splitDollar stored = some (m, salt, h)) (hc : splitColon m = name :: args)
    (h1 : name ≠ scryptName) (h2 : name ≠ pbkdf2Name) :
    check P stored password =
      if (P.utf8 salt).isSome && (P.utf8 password).isSome then Outcome.unknownMethodError
      else Outcome.encodeError

theorem scrypt_limit (P : Params) (scrypt' : Bytes → Bytes → Int → Int → Int → Int → Option Text)
    (h : ∀ pw salt n r p, P.scrypt pw salt n r p (132 * n * r * p) = scrypt' pw salt n r p (132 * n * r * p))
    (stored password : Text) :
    check P stored password = check { P with scrypt := scrypt' } stored password
```

`splitColon_iff` rests on `splitColon_no_sep`, proved here: no part of core's `splitOn` result holds the separator.
`check_iff` is the join, from `check_sound` and `check_complete`.

Supporting lemmas, each quantified over all its inputs: `breakAt_eq_none`, `breakAt_eq_some`, `count_eq_of_break`,
`splitOnPPrepend_no_sep` (under `splitColon_no_sep`), `splitColon_ne_nil`, `methodBranch_limit`,
`hashInternal_limit`, `pullInt_ne`, `unpack3_ne`, `kdf_ne`, `methodBranch_ne`, `hashInternal_ne`, `check_ne_noSplit`,
`firstNonValue_iff` (with the proof device `firstBad`), `firstBad_none`, `firstBad_not_value`, `scryptInput_bad`,
`scryptInput_count`, `scryptInput_sound`, `scryptInput_complete`, `scryptInput_iff`, `pbkdf2Input_sound`,
`pbkdf2Input_complete`, `pbkdf2Input_iff`, `kdf_iff`, `scryptName_ne_pbkdf2Name` (by `simp` over the two literal
lists), `methodBranch_sound`, `methodBranch_complete`, `check_sound`, `check_complete`.

No theorem assumes a property of a parameter: nothing assumes a derived text is ASCII or hex, or that the comparison
is equality. No theorem is a general statement tested at one instance: where a step closes a goal over closed constants, it is one branch of a case split or the theorem's own statement is that closed fact. `rfl` appears
as a tactic, as a term and in patterns; as a tactic or a term, each use closes one branch, or one step inside a
branch, of a theorem quantified over all its inputs (in `toInt_nonneg` and `toInt_neg` that branch is the whole
proof). In three branches the goal as written holds no variable (`kdf none` in `kdf_iff`; `[] = []` in `scryptInput_bad`
and `scryptInput_count`). The file holds no `example`.

Open goals: none.

## Parameters (each a Not established item below)

`utf8` (`str.encode()`), `parseInt` (`int` on a str: a value, a ValueError, or an exception of another class, since
the handler at line 53, 3.1.8: 49, tells ValueError apart), `scrypt` (the whole expression `hashlib.scrypt(...).hex()`),
`pbkdf2` (the whole expression `hashlib.pbkdf2_hmac(...).hex()`), `compare` (`hmac.compare_digest`).

## The domain

`inDomain` is the set of inputs for which agreement with the library is claimed and on which a counterexample counts. The stored value and the password are each at most 1024 code points, each below 1114112; a lone surrogate is inside the domain. It reads the input alone, and CITATION.json names it as `theorems.domain`. No theorem takes it as a hypothesis: the theorems hold for every input.

Its four conjuncts, as the Lean file has them, each beside the item that goes with it in the list under "Not established" below:

| Conjunct | What it keeps | Its item |
| --- | --- | --- |
| `decide (stored.length ≤ 1024)` | the stored value is at most 1024 code points | Inputs outside `inDomain` by size |
| `stored.all (fun c => decide (c < 1114112))` | every number in the stored value is below 1114112 | Inputs outside `inDomain` by a number of 1114112 or above |
| `decide (password.length ≤ 1024)` | the password is at most 1024 code points | Inputs outside `inDomain` by size |
| `password.all (fun c => decide (c < 1114112))` | every number in the password is below 1114112 | Inputs outside `inDomain` by a number of 1114112 or above |

The surface's thresholds inside these bounds, which a case list has to straddle: two dollar signs in the stored value (fewer, exactly two, more); three scrypt arguments (none, fewer, three, more); the pbkdf2 argument count (none, one, two, three); the key derivation's own refusal of its arguments; and equality of the derived and the stored hash.

## Not established

The interpreter files named here are not inputs of this unit and no clause is written from them; they are named so
that each item points at exact bytes (CPython 3.14.8 source tarball `Python-3.14.8.tar.xz`, sha256
`c2215904f02b175596dc49351585104f4bc20341e1c47378b26a2c274360ce73`; `Modules/_hashopenssl.c` sha256
`70727f1311b9a2021ab4327e8d74fcbaf6d3d916b1b32fb1c76e2446c5893a77`; `Lib/hmac.py` sha256
`10e8952ae06300f63a1a8f4898f7f828e8e5ad17bf29240d4e2d106418f0226b`; `Python/ceval.c` sha256
`7b0206ef3aee2369cfa7c952fb31de2a3aa4b438ccdc0d7fae85b25642b28fe2`). These digests were not re-hashed in this unit,
because no interpreter file is among its inputs.

- Not established: scrypt itself (the parameter scrypt). The library computes it inside OpenSSL through hashlib; the model takes it, with its hex, as a parameter. Work that would establish it: A model of scrypt, meeting the real code through a pin of the interpreter and of the OpenSSL build it links, with a run as evidence.
- Not established: PBKDF2 itself (the parameter pbkdf2). The library computes it inside OpenSSL through hashlib; the model takes it, with its hex, as a parameter. Work that would establish it: A model of PBKDF2 over a model of the HMAC construction, which the tree does not hold at the base, meeting the real code through a pin of the interpreter and of the OpenSSL build it links, with a run as evidence.
- Not established: Which values the key derivations refuse. The interpreter's wrapper converts n, r and p to a C unsigned long and the memory limit and the iteration count to a C long (CPython 3.14.8 Modules/_hashopenssl.c, sha256 70727f1311b9a2021ab4327e8d74fcbaf6d3d916b1b32fb1c76e2446c5893a77, lines 1415-1418 and 1323-1325), tests n and the limit (1447-1460) and the iteration count (1350-1359), resolves the hash name (1333), and leaves the rest to OpenSSL (1469-1475). None of this is Werkzeug's text. Work that would establish it: A pin of those lines and of the OpenSSL build, and a model of the bounds.
- Not established: The integer parser (the parameter parseInt): which texts int accepts (signs, surrounding spaces, underscores, digits outside ASCII, the digit-count limit) and that it raises nothing but ValueError on a str. Work that would establish it: A model of int on a str with a pin of the interpreter (CPython 3.14.8, source tarball Python-3.14.8.tar.xz, sha256 c2215904f02b175596dc49351585104f4bc20341e1c47378b26a2c274360ce73).
- Not established: What the scrypt branch does when the integer parser raises an exception of another class. The handler names ValueError alone, so the model lets such an exception leave unchanged (the parser error), at the place the interpreter's unpacking of an iterable into three names would meet it (Python/ceval.c, sha256 7b0206ef3aee2369cfa7c952fb31de2a3aa4b438ccdc0d7fae85b25642b28fe2, lines 2412-2460: the items in order, and one past the third). So the model applies the parser to the arguments in order, to the first four at most, and the first answer that is not a value decides. That order and that bound are read from the unpacking routine, not from Werkzeug's lines, and clause 3 does not state them: they change an outcome only when the parser raises such an exception. No str is known to make int raise one, so no case reaches these arms. Work that would establish it: The model of int above, after which the parser's third answer and these arms are removed.
- Not established: The strict encoding of text (the parameter utf8). It stays a parameter although the tree holds a UTF-8 model (M-UTF8) and a model of the strict encoder over code-point lists (encodeUtf8 in M-PY-JSON), because a pin of str.encode at the pinned interpreter to either is not in the tree. Work that would establish it: M-PY-JSON's encodeUtf8, or M-UTF8, plus a pin of str.encode at the pinned interpreter to it.
- Not established: The comparison (the parameter compare). Which function hmac.compare_digest is bound to depends on the build (Lib/hmac.py, sha256 10e8952ae06300f63a1a8f4898f7f828e8e5ad17bf29240d4e2d106418f0226b, lines 6-13); the OpenSSL-backed one refuses a str holding a non-ASCII character (Modules/_hashopenssl.c lines 2092-2098). Work that would establish it: A model of the comparison with a pin of those lines.
- Not established: That the text a key-derivation parameter yields is the lowercase hex of the derived key. The parameter stands for the whole expression including .hex(), and the model assumes nothing about the text. Work that would establish it: A model of bytes.hex beside the key-derivation models.
- Not established: That building the second element of the pair _hash_internal returns (lines 61 and 82; 3.1.8: 57 and 78), which the check discards, raises nothing. Work that would establish it: A read of the interpreter's integer formatting against the values the parser can return.
- Not established: That the language's own operations on the cited lines are what the model takes them to be on code-point lists and integers: str.split with a count and without one (lines 142 and 37; 3.1.8: 138 and 37); unpacking a list into three names (142; 138), into one name and a starred rest (37; 37), and unpacking the map iterator into three names (52; 48), where a count mismatch raises ValueError (the interpreter's unpacking routine, Python/ceval.c lines 2389-2491: fewer items than names at 2418-2421, a fourth item at 2437 and 2446-2459, the starred rest at 2462-2483); the truth of a list, len and indexing of a list, and indexing of the returned pair (146; 142); == on str and on int; integer * and **. The model defines splitDollar, splitColon, list matching and Int arithmetic for them; the run observes them only through the outcome. Work that would establish it: A model of those operations at the pinned interpreter.
- Not established: An argument that is not a str. The model's input type is a list of code points and holds no other kind of argument. A stored value that is not a str is outside the statement (the split at line 142, 3.1.8: 138, is then not the str method). A password that is not a str still gives false when the stored string has fewer than two dollar signs (the password is first touched at line 146; 3.1.8: 142), and otherwise meets the encode at line 39 (both releases) once the salt's encode at line 38 has returned. Work that would establish it: An input type with one constructor per argument kind, and cases.
- Not established: The interpreter digests named in these items (the CPython 3.14.8 source tarball and the files Modules/_hashopenssl.c, Lib/hmac.py and Python/ceval.c) were not re-hashed in this unit: no interpreter file is among its inputs, and no clause is written from them. Work that would establish it: Re-hash the named files from the pinned source tarball and read the cited lines.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the cited source with a proof against it, or a drawn case set of a stated size.
- Not established: Inputs outside `inDomain` by size: a stored value or a password above 1024 code points. The reason for the bound is the cost of evaluating a case in the kernel. The theorems hold at every size; the bound is where agreement with the library is claimed. Work that would establish it: A run and a kernel replay at larger sizes.
- Not established: Inputs outside `inDomain` by a number of 1114112 or above in the stored value or in the password. These two conjuncts only keep the Lean type, a list of natural numbers, to lists that stand for a str: every code point of a str is below 1114112, a lone surrogate included, so no str is excluded by them, and a list holding a larger number stands for no str. Work that would establish it: None: no real input is excluded.
- Not established: That on a case which ends in a recorded raise the model asked the function for the key the library gave it. The entry point reads each of the five functions from the run's table, and a key the table lacks takes the same raising answer as a recorded raise. So where the library's outcome is a raise from one of those functions, the case's equation closes whichever key the model asked for. That is 43 of the 92 agreeing cases at each release: a derivation error in 30, the encoder's error in 10, the parser's error in 2, the comparison's error in 1. For those 43 the equation shows that the model reached that step with every earlier lookup answered, and not the question it asked there. In particular the six recorded derivation calls that carry a negative integer all raise, so no equation checks the sign of an integer handed to a derivation. The other 49 cases need every lookup to hit. Work that would establish it: A replay in which a table miss is its own answer, one the library never gives; or, with this entry point, one more equation for each such case in which that one row is turned from the raise into a value and the outcome must change.
- Not established: How the run records what the functions outside the cited lines answer: the travelling driver puts a recording object in the place of each such function and, where a function cannot be replaced, records one call up or by its own call after the library returned. A replaced object can change the path the library takes, so each table holds the answers on the path the driver's objects gave. Work that would establish it: Observation from the interpreter's own call and return events, with nothing put in a callable's place, under a call description that the base's own harness runs.
- Not established: A stored value or a password that is an instance of a subclass of str. Clause 0 leaves each out; the release calls the value's own split and encode (lines 142 and 37 to 39; 3.1.8: 138 and 37 to 39). Work that would establish it: A statement over the value's own methods, with cases.
- Not established: A callable at one of the four places that answers with another kind of value than clause 0 lists, that answers one input two ways within a call, or that changes a name clause 0 fixes; a cited name bound again after import; and code that changes a name or a place while the call runs. Clause 0 leaves each out, whatever it changes. Work that would establish it: A statement of the call over the state at each of its steps, with cases.
- Not established: That the model agrees with the release's function called with every cited name its own. In every call the recorded runs made, _hash_internal stood replaced by a wrapper that noted the entry and called the release's function, so each recorded call stands outside clause 0, and the runs' figures are figures of calls made with that replacement. Work that would establish it: A run that makes, beside each recorded call, a plain call with nothing in the place of a cited name, and writes its record only where the two outcomes are equal.

## The recorded runs

Every call these runs recorded was made with the release's own helper `_hash_internal` replaced, in the module, by a
wrapper that noted the entry and called the release's function with the same arguments, beside the recording
stand-ins at the four parameter places. Clause 0 speaks of a call in which every cited name is what the module's own
lines bound, so every recorded call stands outside the statement: each figure below is a figure of those runs, made
with that replacement, and none shows agreement of the model with the release's function called as clause 0 says.
`CITATION.json` lists no validated release and its conformance values are empty; a Not established item says what
would bring a run inside.

`CASES.json` holds 92 cases, inputs only. `CONFORMANCE.json` names each release's record and observed tables, which
are in this folder as the run wrote them. The run was made once, on a host, at the commit that added the case list
as it now stands; the Lean file and the case list are the same bytes there as here. For each release and each case
it made one call of `check_password_hash`, with that replacement, and had Lean's kernel decide one equation on the
outcome, which is
`checkTable` applied to the case's literals and the parameter tables the run recorded, and one on the domain. In those
runs all 92 cases agree at 3.1.9 and at 3.1.8, and all are inside the domain; 43 of the 92 close on a recorded raise, which a
table miss also gives (a limit above says what that leaves unchecked). Five cases sit at the domain's bounds: three
at 1024 code points and two at the code point 1114111. A planted equation that must fail is in each replay file and
outside the counts. The two releases answered alike on every case, so their replay files are the same bytes. A row
of `ROWS.json` holds its release, the row and that release's citations, and no list.

Two runs were made. The first ran the first 90 of these cases at both releases and agreed on all of them. Its list
reached the bound on length and stopped short of the bound on code points, so two cases were added, its record was
withdrawn, and the run this folder records was made on the 92. The case list says so of itself. Before either run
the list was dry-run on a Mac against a stand-in for the library's side, written by hand, and against the built
model; no call of the library was made there. A Mac run is an illustration and no evidence.

What the run reaches thinly. One case ends in the comparison's error, two in the parser's error and two in a
PBKDF2 argument error. Of the 16 cases labelled with clause 6's comparison, 15 end in a derivation error before any
comparison is made. No case reaches an `otherError` arm of the model. The encoder's table is made by the driver's
own call of `str.encode` on the case's salt and password after the library returned, since that method cannot be
replaced; the last limit above says so.
