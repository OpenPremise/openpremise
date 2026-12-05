# M-MULTIPART-OPTIONS-HEADER: a Lean model of python-multipart `parse_options_header`

File: `grammar/MultipartOptionsHeader.lean` (module `grammar.MultipartOptionsHeader`, namespace
`Assure.MultipartOptionsHeader`, no imports: core only). Library and release: `CITATION.json` (PyPI
`python-multipart` 0.0.32, its sdist, the cited file `python_multipart-0.0.32/python_multipart/multipart.py`).
Proposed row: `ROWS.json`.

Surface: what `parse_options_header(value)` returns for a header value: the test of a value that counts as false,
the latin-1 decode of bytes, the path with no semicolon, the split into parts by the module-private helper
`_parseparam`, which a semicolon inside a double-quoted string does not end, the writing of each part around its
first `=`, and, for each option, the skip of a key holding `*`, the removal of the quotes and of two escapes, the cut
of a `filename` value that looks like a Windows path, and the dict's last-wins assignment.

## The statement

The clauses are in `CITATION.json` (`statement`), clause 0 setting the scope; each clause's lines are its
`citations`. Lines of `python_multipart/multipart.py`:

| clause | lines |
|---|---|
| 0 | 188-191, 194-198, 201-202, 159-185 |
| 1 | 190-191 |
| 2 | 194-198 |
| 3 | 201-202 |
| 4 | 164-177, 184-185 |
| 5 | 178-183 |
| 6 | 204-206 |
| 7 | 206-207 |
| 8 | 212-213 |
| 9 | 214-215 |
| 10 | 218-219 |
| 11 | 220-221 |

### Where the statement differs from the draft

The clauses were read against the bytes of the cited file (sha256
`3b3cb7649a83cc96ba7f80a0b22538c4ef4339be4f3d5c944ab4fbd9185f9fa2`, 1925 lines), and each of the twelve states what
its cited lines do.

The differences found, both of form:

- the line references that ended each clause moved into `citations`;
- the quotation marks around latin-1 were dropped from the clause text.

On clause 4 the reading was checked step by step against lines 167-177: after an odd count the reassignment of `end` and `ind` at
line 175 alternates a turn over an empty range (`ind` past `end`, or a
start of minus one, which the count reads from the last code point, past `end` as well) with a turn over the next
stretch between two semicolons, so the count is taken over the whole part so far, and the first semicolon at an even
count ends the part, as the clause says. A pair of a backslash and a double quote cannot straddle the stretches,
since they meet at a semicolon.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from python_multipart/multipart.py 159-159, 164-185, 188-191, 194-195, 198-198, 201-202, 204-207, 212-215 and 218-221 of the pinned 0.0.32 archive, comment-only and blank lines apart.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call `parse_options_header(value)` of the function in the module `python_multipart.multipart` as imported," | condition, explicit: what the call is handed, and the process (the module as imported) | multipart.py 188-191 opens the function |
| 2, first part | "The function's one helper is `_parseparam`, which clauses 4 and 5 state;" | shown, for the lines the node cites of the function, whose one call of a function of the module is at multipart.py 204-206 | multipart.py 188-191, 194-198, 201-202, 204-206, 206-207, 212-213, 214-215, 218-219, 220-221, 159-185 |
| 2, last part | "every other step is the interpreter's own on code points below 256," | condition, the interpreter's own, and the process's interpreter at the run's release; that each value the lines call those methods on is of class exactly `str`, `bytes`, `list` or `dict` follows from the cited lines together with sentence 1's restriction |  |
| 3, first part | "Every return is a pair of bytes and a dict whose keys and values are bytes," | shown, the three returns; that the items are read in the dict's own order is a treatment | multipart.py 190-191, 201-202, 220-221 |
| 3, last part | "inside this scope no line of the function raises," | condition, the interpreter's own: what the latin-1 codec does with bytes and with code points below 256; with it and sentence 1's restriction, that no line raises follows from the cited lines of the function and of its helper (multipart.py 159-185) |  |
| 4 | "Clauses 1 to 3 stand in the order the call runs them;" | treatment |  |
| 5 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- A text is `List UInt8`: the code points of a str, each below 256, or the values of bytes; the decode of clause 2
  makes the same list, so `valueText` reads both kinds alike, and None reads as the empty text. The encode and the
  decode with latin-1 are the identity on this type and are not written.
- `Arg` (`none`, `str`, `bytes`) and `Outcome` (`returned ctype options`), each deriving `Repr` and `DecidableEq`.
  The dict is `Dict`, the list of its items in the dict's own order.
- `isSpace`, `lowerByte`, `lower`, `lstrip`, `rstrip`, `strip` and `filenameKey` are the two sets of clause 0, the
  lowering, the three strips and the key of clause 10. The two
  sets in `isSpace` and `lowerByte` are constants computed with a tool: the standard library of CPython 3.14.8
  (`python3.14 -VV`: `Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`), over the code points below 256,
  `str.isspace` (and, checked beside it, the code points that `str.strip`, `str.lstrip` and `str.rstrip` with no
  argument remove: the same twelve) and `str.lower` (each changed code point goes to itself plus 32, as one code
  point). They were not transcribed by hand and no package module was used.

### The Prop

`ParsesOptionsHeader a o`, an inductive relation with one constructor for each of the three returns, in the
statement's order: `empty` (clauses 1 and 2: the text is empty), `noSemicolon` (clauses 2 and 3: the text is not
empty and holds no 59) and `options` (clauses 4 to 11: the text holds 59). Its helpers, written from the clauses
and calling no function of the program:

- clause 4: `pairCount` (the pairs 92, 34), `EvenQuotes` (the count of 34 less `pairCount` is even), `CutAt`
  (a part ends at the first 59 before which the part's count is even: the least such cut by length), `NoCut` (no 59
  meets the test, so the part runs to the end) and `Parts`, the closed rule that collects the parts in order, the
  last one ending at the end of the text;
- clause 5: `Written`, over a decomposition at the first 61, and `AllWritten` over a list of parts;
- clause 7: `Partitioned`; clause 9: `Replaced` (a left-to-right replacement without overlap, as an inductive
  relation) and `Unquoted`; clause 10: `PathLike` and `PathCut` (the text after the last 92, as a decomposition);
  clause 11: `SetEntry` (a new key at the end, or a key present at its first place, keeping that place); clauses 7
  to 11 on one option: `OptionStep`; clause 6: `Options`, from the empty dict over the options in order.

### The program

`parseOptionsHeader` follows lines 190-221 in their order: the test of an empty text, the test for 59, the call of
`parseparam` (the program's `_parseparam`, lines 164-185), the media type and, for each option, `optionStep`
(`partition`, the skip, `unquote`, `pathCut`, `setItem`) through `optionLoop`. `splitEq` stands for the find of the
first `=`, `rep` for `str.replace` of a two-code-point text, and `afterLast` for `split` at the backslash and the
last piece.

The source's loop at lines 167-184 moves indices over the text and is not structural. `cutScan` stands for it: one
structural scan over the text after the semicolon of line 164, carrying the part so far (reversed) and the parity of
its quote count. A 59 at an even count ends the part; a 92 followed by a 34 is read as one step and leaves the parity
as it is (the pair adds one double quote and one pair); any other 34 flips the parity. That this is the count the inner
loop of `_parseparam`, `while end > 0:` at lines 171-175, keeps, so that the scan's first 59 at an even count is that
loop's `end`, is a reading of the cited lines (the reassignments of `end` and `ind` at line 175 alternate with passes
over empty ranges, which add nothing to the count; the account of clause 4 above gives it step by step): the file
holds no definition of that loop and no theorem states it. What the join proves is that `cutScan` gives exactly the
parts of `Parts`, clause 4's closed rule (`cutScan_parts`, `parts_unique`, `parts_iff`).

The recursive definitions the entry point reaches are six: `cutScan`, `splitEq`, `rep`, `afterLast`, `setItem` and
`optionLoop`; the other fifteen definitions it reaches do not call themselves. None of the six states a measure: the
file holds no `partial`, no `termination_by` and no `decreasing_by`. `pairCount`, which also calls itself, is not
reached by the entry point: the Prop's `EvenQuotes` and lemmas call it. A step over two code points is written with
the pattern `c :: d :: r` and a recursive call on `d :: r` (`cutScan`, `rep`). The program's arm for an empty list
of parts (Lean line 235) follows no cited line, and `parseparam_cons` shows that it is never taken.

### The interface for the conformance run (form 1)

The node has no parameter: `_parseparam` is the release's own and clauses 4 and 5 state it, and every other step is
the interpreter's own. So, as form 1 of the ruling on two forms (which rule 12 does not name) says, the node has no
`Params`, no `Asks`, no program over answers that may be absent and no `Agrees`, `Params.asks` or `Covers`;
`CITATION.json` leaves out `asked`, `asked_sound` and `asked_total`. The entry point is
`parseOptionsHeaderRun a = some (parseOptionsHeader a)`. `ask` is the table lookup of form 1, with its doc comment: the signature
`{K A : Type} [DecidableEq K] : List (K × A) → K → Option A`, a first arm `| [], _ => Option.none`, which names
`Option.none` in full, and a second arm that answers at the first row whose key equals the question. Nothing in the
node calls it.
The entry point takes the node's own `Arg` and decodes nothing: it differs from the list of plain data in that kind,
which is the node's own small inductive kind of the argument.

Map from a call to the entry point's argument, by exact type: None is `Arg.none`; a str of class exactly `str` is
`Arg.str` of its code points; bytes of class exactly `bytes` is `Arg.bytes` of its values.

Map from the library's observed outcome to the constructor: a returned pair is `Outcome.returned`, its first
member's bytes as `ctype` and its second member's items, in the dict's order, as `options`, each key and value its
bytes. A raise maps to no constructor: inside the domain the statement has none, so a raise is a disagreement.

Clauses 1, 3 and 11 are three exits with the one constructor: clause 1 (line 191) is reached by None, the empty str
and the empty bytes; clause 3 (line 202) by a non-empty text with no 59; clause 11 (line 221) by a text holding 59.

### The domain

`inDomain a = decide ((valueText a).length ≤ 4224)`. The join carries no hypothesis on the
input, so the domain has no theorem of its own. The one conjunct has its Not established item below.

### The Conformance paragraph: the functions called

The run records, for each case, the names of the functions called from the frames of `parse_options_header` and
`_parseparam`. The list expected is, from the frame of `parse_options_header`, `isinstance`, `bytes.decode`,
`str.lower`, `str.strip`, `str.encode`, `_parseparam`, `str.partition`, `str.replace`, `str.split` and `len`, and from
the frame of `_parseparam`, `str.find`, `str.count`, `str.rstrip`, `str.lower`, `str.lstrip`, `str.strip`,
`list.append` and `len`; a name off that list is a finding and the node gets a parameter for it.

### Thresholds, for the case list

- the length of the text against the domain's bound: a text of 4224 code points, on the bound, in each kind (two
  cases belong on the bound, one a str and one bytes; the tree holds no case list at this commit);
- the count of clause 4 before a semicolon: even, and odd, at each of one, two and three semicolons;
- the length of a value against two in clause 9: one double quote alone, and two;
- the second and third code points of a `filename` value in clause 10: `:` and a backslash, and `:` and a slash.

Every other test has a class on each side.

## The theorems

All in namespace `Assure.MultipartOptionsHeader`, with `variable (a : Arg)`. None is left open. Each depends on the
axioms propext, Classical.choice and Quot.sound at most (`#print axioms` on Lean 4.35.0).

- `parseOptionsHeader_iff (o : Outcome) : parseOptionsHeader a = o ↔ ParsesOptionsHeader a o` (the join).
- `parseOptionsHeaderRun_sound (o : Outcome) (h : parseOptionsHeaderRun a = some o) : parseOptionsHeader a = o`.
- `by_text : parseOptionsHeader a = parseOptionsHeader (Arg.str (valueText a))` (clauses 1 and 2).
- `no_semicolon (v : List UInt8) (h : (59 : UInt8) ∉ v) : parseOptionsHeader (Arg.str v) = Outcome.returned (strip (lower v)) []`
  (clauses 1 and 3; the empty text included).
- `keys_nodup (c : List UInt8) (opts : List (List UInt8 × List UInt8)) (h : parseOptionsHeader a = Outcome.returned c opts) : (opts.map Prod.fst).Nodup`
  (clause 11).
- `no_star_key (c : List UInt8) (opts : List (List UInt8 × List UInt8)) (h : parseOptionsHeader a = Outcome.returned c opts) (k w : List UInt8) (hm : (k, w) ∈ opts) : (42 : UInt8) ∉ k`
  (clause 8).
- `filename_path (c : List UInt8) (opts : List (List UInt8 × List UInt8)) (h : parseOptionsHeader a = Outcome.returned c opts) (w : List UInt8) (hm : (filenameKey, w) ∈ opts) (hb : (92 : UInt8) ∈ w) : (w.drop 1).take 2 ≠ [58, 92] ∧ w.take 2 ≠ [92, 92]`
  (clause 10; the stretch name).

Lemmas on the way, which name nothing in the acceptance: `written_iff`, `allWritten_iff`, `partitioned_iff`,
`replaced_iff`, `unquoted_iff`, `pathCut_iff`, `setEntry_iff`, `optionStep_iff`, `options_iff` (each helper
relation of the Prop holds exactly of the program's helper), `cutScan_parts`, `parts_unique` and `parts_iff` (the
scan against clause 4's closed rule), `parseOptionsHeader_spec` and `parseOptionsHeader_unique` (the two directions
of the join), and `setItem_mem`, `setItem_nodup`, `optionLoop_nodup`, `optionLoop_inv` and `afterLast_no_backslash`
(the returned dict).

One side condition is closed by `decide` over closed constants, and it is the only `decide` among the proofs: inside
the lemma `cutScan_parts`, that 59 is no member of the list 92, 34. Of the seven theorems above, `parseOptionsHeader_iff`
and `no_semicolon` use `cutScan_parts`, through `parts_cutScan` and `parts_iff`; `parseOptionsHeaderRun_sound`, `by_text`, `keys_nodup`,
`no_star_key` and `filename_path` do not.

Open goals: none.

No double quote is written as a character in the Lean file: the double quote is the code point 34 throughout.

## Limits

The node has no parameter, so no item names a parameter's model.

- Not established: A str holding a code point above 255: the model's input type cannot hold it; there `str.lower` and `str.strip` act by the full Unicode tables (a lowering can bring a code point above 255 below 256, or make two code points of one), and the encode with "latin-1" raises `UnicodeEncodeError` at line 202, 220 or 221 for a code point above 255 that reaches it, while one inside an option clause 8 skips raises nothing. Work that would establish it: An input kind for such a text with `str.lower` and `str.strip` stated from the interpreter's Unicode tables, an outcome for the raise, and cases.
- Not established: A `value` of another type: one that tests false (0, False, an empty list, an empty bytearray) returns as clause 1 says, and one that tests true and is neither bytes nor a str (an int, a bytearray, a memoryview) fails the assertion at line 198, `assert isinstance(value, str), "Value should be a string by now"`, which raises `AssertionError` with that message, or, where the interpreter runs with assertions taken out, goes on to line 201 with a value that is not a str. The model's `Arg` holds None, a str and bytes only. Work that would establish it: An input kind for each and cases, with the interpreter's flag named.
- Not established: A subclass of `str` or of `bytes`: its truth test and its methods may be its own, and `isinstance` at line 194 or 198 takes it. Work that would establish it: A scope clause and cases on a subclass.
- Not established: The interpreter's own rules, which clauses 0 to 11 lean on and no cited line carries: the truth test of None, a str and bytes; the decode and the encode with "latin-1"; `str.find` and `str.count` over a range, a start of minus one and a range that is empty included, which the reassignments at line 175 reach; `in`, slicing, `str.partition`, `str.replace` and `str.split`; `isinstance` and `len`; `list.append` and the starred unpacking of a list at line 204; `str.lower`, `str.strip`, `str.lstrip` and `str.rstrip` on code points below 256, whose two sets clause 0 gives as the standard library of CPython 3.14.8 computes them; a dict's assignment, which keeps the place of a key already present; the release's metadata allows Python 3.10 and later (`pyproject.toml` line 11). Work that would establish it: A cited reading of the interpreter's source for these types, or a model of them; for another interpreter release, the run repeated on it.
  - Lines it bears on: `pyproject.toml` of the sdist (sha256 `d54230ddd90b8d43233e60ea2bc85bc9d0d3351e961e4ed01076ac28c72ebc19`, 124 lines), line 11, `requires-python`.
- Not established: The two sets of clause 0 against the interpreter: that `isSpace` holds exactly the code points below 256 that `str.strip` with no argument removes, and `lowerByte` exactly what `str.lower` does to each code point below 256, on the pinned interpreter; both sets were computed with that interpreter's standard library and are shared by the Prop and the program, so no theorem of this node can show a wrong member, and only the cases of clause 3 that reach each of the twelve stripped code points and the whole lowered range do, with, for a code point either set wrongly leaves out, the cases of clause 3 that carry each other code point below 256 but 59, which no text of clause 3 can hold. Work that would establish it: A model of the interpreter's two functions with a theorem for each set.
- Not established: That the call reaches no function beyond the ones its clauses state: the node has no parameter, so no row's removal can show a missing one; the run lists the functions called from the two frames, by the author's kit, and a name off the list in the Conformance paragraph would be a finding and a parameter. Work that would establish it: The conformance job's own account of what ran, the files the interpreter opened and, once the job has a trace, the lines run, which the interface ruling's fourth addendum names for this (D3); the tree's program makes no such listing, a trace of the calls made from a frame being never a place for its recorder.
  - Lines it bears on: the import the conformance run makes runs `python_multipart/__init__.py` (sha256 `aabe42368f87e12de550253ad7f876fc57334ae51d8f32bfd44e1a6b4ea414fa`, 35 lines) first, whose one import, at line 17, is from `.multipart`; the list of the functions expected is in the Conformance paragraph above.
- Not established: The callers: `FormParser`'s nested `on_headers_finished` at lines 1725-1739, which hands the function a part's Content-Disposition value as bytes, or None, and for a part whose options hold no `name` raises `FormParserError` with the message that `f'Field name not found in Content-Disposition: "{content_disp!r}"'` builds (lines 1738-1739); `create_form_parser` at lines 1835-1870, which raises `ValueError("No Content-Type header given!")` where `headers.get("Content-Type")` is None (lines 1853-1856) and so never hands the function None, hands it the Content-Type value otherwise and takes the boundary from its options; and a caller outside the release, such as a web framework's form reader; this statement says nothing of what any of them does with the result. Work that would establish it: The nodes M-MULTIPART-PART-DISPOSITION and M-MULTIPART-CREATE-FORM-PARSER, each composed with this one, neither of which is in the tree at this base.
  - Lines it bears on: `python_multipart/multipart.py` 1725-1739 (`on_headers_finished`, nested in `FormParser.__init__`, which reads `options.get(b"name")` and `options.get(b"filename")`) and 1835-1870 (`create_form_parser`, which reads `params.get(b"boundary")`); no clause is written from them or cites them.
- Not established: Which of the three returns ended a call: clauses 1, 3 and 11 return the same kind of pair, and the empty text, a text of white space alone and a text whose parts all clause 8 skips after an empty media type return the same pair, so the model's outcome is the returned pair and no case shows the exit. Work that would establish it: None for a caller, who sees only the pair; a reading of the exit would need a recorder inside the release, which the interface ruling does not admit.
- Not established: The dict's identity: each call returns a new dict, and the model carries its items and not the object. Work that would establish it: An identity label on the returned dict under the interface ruling's identity rule, and cases that call twice.
- Not established: The footing by the tree's program: the returned dict has keys that are bytes, which the interface ruling's closed set of values does not hold (its object has string keys), so every return with an option would be counted unencodable; the model is footed by its author's kit. Work that would establish it: A ruling that adds a mapping with keys of bytes to the closed set, which needs two nodes that return one.
- Not established: The entry and the reading over the neutral types: the tree's Lean file of those types is not on the base, so the model's entry takes the node's own `Arg` and gives its `Outcome`, and the two definitions the interface ruling asks for, read with its six addenda, are not written: the entry, which by the second addendum's B1 is a function from a case's input to an ask tree over the outcome type, handed neither the log nor a function to apply, and which for this node, with no recorded function, is the one outcome and no question; and the reading function from the record to that same outcome type. Work that would establish it: Those two definitions beside the model, once that file lands.
- Not established: A text of more than 4224 code points: the theorems hold at every length, and the bound is where agreement with the library is claimed; it is the default limit the library's multipart parser sets on one header line (`DEFAULT_MAX_HEADER_SIZE` at line 147 of `python_multipart/multipart.py`, 4096 plus 128, which `FormParser.DEFAULT_CONFIG` holds as `"MAX_HEADER_SIZE"` at line 1556 and `FormParser.__init__` hands to its `MultipartParser` as `max_header_size` at line 1797), chosen so that a Content-Disposition value as that parser keeps it under its defaults is meant to lie inside; that the parser's count does bound the value so is not stated here, and a Content-Type value has no such bound in the release. Work that would establish it: A run and a kernel replay with longer texts.
  - Lines it bears on, all of `python_multipart/multipart.py`, none of which a clause is written from or cites: 147-148 (`DEFAULT_MAX_HEADER_SIZE` and its docstring); 1009 and 1026 (`MultipartParser.__init__` takes it as the default of `max_header_size` and keeps it); 1091-1095 (`advance_header_size`, nested in `MultipartParser._internal_write`, which raises `MultipartParseError("Maximum header size exceeded", offset=i)` when its count passes `self.max_header_size`); 1556 (the entry `"MAX_HEADER_SIZE"` of `FormParser.DEFAULT_CONFIG`); 1797 (`max_header_size=self.config["MAX_HEADER_SIZE"]`, in the `MultipartParser` that `FormParser.__init__` makes).
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
