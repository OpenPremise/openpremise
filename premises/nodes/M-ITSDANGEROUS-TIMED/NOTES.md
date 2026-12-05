# M-ITSDANGEROUS-TIMED: a Lean model of itsdangerous 2.2.0 `TimestampSigner.unsign`, the accepting side

File: `grammar/ItsdangerousTimed.lean` (module `grammar.ItsdangerousTimed`, namespace `Assure.ItsdangerousTimed`),
importing `grammar.ItsdangerousUnsign` (on main) and nothing else. Library and release: `CITATION.json` (PyPI
`itsdangerous` 2.2.0, its sdist; the cited files are `itsdangerous-2.2.0/src/itsdangerous/timed.py`, `exc.py`,
`signer.py` and `encoding.py`). Proposed row: `ROWS.json`.

## The surface

When `TimestampSigner.unsign` (`src/itsdangerous/timed.py`) returns a value and what it raises otherwise: what it does
with the parent signer's answer, the split of the timestamp field from the value, what it does with the decoded field,
the two age tests, and what it does with the answer of the conversion of the timestamp to a datetime.

## The statement

The clauses are in `CITATION.json` under `statement`, with their line ranges under `citations` (all at 2.2.0; a range
with no file named below is of `timed.py`). In short:

- C0, the scope: an instance as its constructor returns it (so the separator is bytes, not empty and no contiguous
  run of the alphabet; class line 22, parameters 72-77, separator 95; `signer.py` 129-151; `encoding.py` 11-17 and
  41-42; `exc.py` 7-19, 22-33, 36-57 and 60-63).
- C1 and C2, the parent call and its handler (88-93; `exc.py` 22-33).
- C3, no separator in the working value (95, 102-106; `exc.py` 36-57).
- C4, the split at the last separator and the decode (108-115).
- C5 and C6, the exits after a kept refusal (119-128, 119-130; `exc.py` 7-19, 36-57).
- C7, the unknown timestamp (134-135; `exc.py` 36-57).
- C8 and C9, the two age tests (138-146, 138-139 and 148-153; `exc.py` 36-57 and 60-63).
- C10, the two returns (155-158).
- C11, the conversion's raise in the place of an exit (121-123, 145, 152, 156).

### How the clauses word the source

Every clause was read against the cited bytes of 2.2.0 and found to agree with them. Three points of form: each
clause's `text` holds no line number (each clause's ranges are
its `citations` entries); the fixed messages are written in backticks (`timestamp missing`, `Malformed timestamp`,
`Signature age {age} > {max_age} seconds`, `Signature age {age} < 0 seconds`), not in double quotes; and single lines
are cited as ranges of one line (`22-22`, `95-95`, `145-145`, `152-152`, `156-156`).

Points checked against the bytes: the handler `except BadSignature as e:` at 91-93 keeps the refusal and takes
`e.payload or b""`, so a payload
of None and an empty payload both give the empty working value (the model's `refusalWorking`), while the outcome
`parentRefusal` keeps the payload as it was; line 103 tests the kept refusal by its truth value and line 119 by
identity with None, which agree for the library's classes (none defines `__bool__`; C0); line 108 is
`rsplit(sep, 1)`, the occurrence that starts latest (`IsLastSplit` of the imported file); line 114 catches any
`Exception` from `bytes_to_int(base64_decode(ts_bytes))`; the messages `Signature age {age} > {max_age} seconds` (143)
and `Signature age {age} < 0 seconds` (150) are built before `timestamp_to_datetime` is called at 145 and 152 (the
keyword arguments are evaluated in order), so the conversion's raise there is clause 11's; the `BadTimeSignature` of
126-128 is raised `from exc`, and those of 130 and 135 outside any handler, so with no cause and no context.

### The parameters' lines (no clause is written from them or cites them)

- the parent call `Signer.unsign`: `signer.py` 244-256 (what it returns and the two refusals it raises, the first with
  no payload and the second with the value as its payload);
- the decode of the field: `encoding.py` 28-38 (`base64_decode`) and 44-54 (`bytes_to_int`);
- the clock: `timed.py` 29-33 (`get_timestamp`);
- the conversion: `timed.py` 35-43 (`timestamp_to_datetime`).

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from src/itsdangerous/timed.py 22-22, 72-77, 88-93, 95-95, 102-106, 108-115, 119-130, 134-135, 138-146, 148-153 and 155-158, src/itsdangerous/signer.py 129-151, src/itsdangerous/encoding.py 11-17 and 41-42 and src/itsdangerous/exc.py 7-19, 22-33, 36-57 and 60-63 of the pinned 2.2.0 archive, comment-only and blank lines apart.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call `unsign(signed_value, max_age, return_timestamp)` on a `TimestampSigner` as its constructor returns it" | condition, explicit: what the call is handed; that the default separator is the one byte is shown by signer.py 129-151 | timed.py 22-22 names the class; 72-77 is the method's head; signer.py 129-151 the constructor |
| 1, last part | "so its separator is bytes, is not empty and is no contiguous run of the library's alphabet" | shown, for an instance as the first part has it; it follows from those lines together with the interpreter's own test of one bytes value inside another | signer.py 129-151, encoding.py 11-17, 41-42 |
| 2 | "`signed_value` is bytes." | condition, what the call is handed |  |
| 3 | "`max_age` is None or an int of class exactly `int`," | condition, what the call is handed; of the age, what an answer is |  |
| 4, first part | "`return_timestamp` is an object whose truth test returns," | condition, what the call is handed |  |
| 4, last part | "and only its truth value is read." | shown, for the lines the node cites of the method | timed.py 72-77, 155-158 |
| 5 | "The clock is the instance's `get_timestamp()` and the conversion is its `timestamp_to_datetime(t)` on the decoded timestamp t." | definition, the calls are at timed.py 138-139 and at 121-123, 145-145, 152-152 and 156-156 |  |
| 6 | "What the parent call answers, what the timestamp field decodes to, the clock's one reading and what the conversion does are taken as given." | treatment, that the call reads the clock once is shown by timed.py 138-139 |  |
| 7, first part | "A refusal the parent call raises is taken to carry a payload that is bytes or None," | treatment |  |
| 7, last part | "every exception of the library's classes `BadData`, `BadSignature`, `BadTimeSignature` and `SignatureExpired` counts as true," | shown, that no class of the four defines a truth value or a length of its own; that such an object counts as true is the interpreter's own | exc.py 7-19, 22-33, 36-57, 60-63 |
| 8 | "Clauses 1 to 10 stand in the order the call runs them," | treatment |  |
| 9 | "Each of clauses 2 to 10 speaks only of a call that no earlier clause has ended" | treatment |  |
| 10 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

Types: bytes are `List UInt8`; a timestamp is a `Nat`; an age, `max_age` and the clock's reading are `Int`.

- `Parent`: `returned v`, `refused payload` (an instance of `BadSignature`, a subclass included, with its payload as
  `Option (List UInt8)`, None as `none`), `raised` (anything else).
- `Conv`: `ok` (returned a datetime), `refused` (raised `ValueError`, `OSError` or `OverflowError`, a subclass
  included), `other` (raised anything else).
- `Params`: the four parameters as total functions (`parent`, `decode`, `now`, `conv`); `Asks`: the same, each answer
  an `Option`.
- `Unsigns P sep signed maxAge withTime : Outcome → Prop` (the Prop), an inductive relation with one constructor for
  each exit but the exit of C6, which has one for each of its two shapes (fifteen constructors for fourteen exits),
  each carrying its own test and the passing of every earlier test, its clause number in its doc comment:
  `parentRaised` (C1), `refusalAgain` and `missing` (C2, C3), `malformedAfterRefusal` (C5), `otherAfterRefusal` (C11 in
  the place of C5 and C6), `refusedUnknown` and `refusedConverted` (the two shapes of C6), `malformed` (C7),
  `expiredOver` and `overConvRaised` (C8 and C11 in its place), `expiredNegative` and `negativeConvRaised` (C9 and C11),
  `returned`, `returnedWithTime` and `returnConvRaised` (C10 and C11 in the place of C10 with the flag true). Clause
  3's test is `¬ sep <:+: w` and clause 4's split is `IsLastSplit`; the Prop calls neither `occurs` nor `splitLast`.
  The age is `P.now - t`, read only under `maxAge = some m`.
- `unsign` (the program), written from lines 88-158 in their order: the parent's answer; `afterParent`, which tests
  `occurs` (line 102), splits by `splitLast` (108), reads the decode `bytes_to_int(base64_decode(ts_bytes))` (113), then the exits after a refusal (119-130),
  the unknown timestamp (134-135), the age tests (138-153) and `finish`, the return (155-158). Where `splitLast` gives
  `none` although `occurs` is true (only the empty separator with an empty working value, outside C0) it gives the
  outcome of the branch in which the separator does not occur (`noSepExit`), and `unsignAsked` gives `some` of the
  same outcome there.
- `unsignAsked`, `Agrees`, `Params.asks`, `ask`, `unsignRun`, `Covers`: the interface below.
- `inDomain` and `nowInScope`: the domain and the environment below.

Imported from `grammar/ItsdangerousUnsign.lean` and not written again: `IsLastSplit`, `splitLast`, `splitLast_iff`,
`occurs`, `occurs_iff`, and in `inDomain` alone `occursIn` and `alphabet`.

## Outcomes as the caller of the real function observes them

The outcome of `unsign` is read by exact class, never by subclass, and where class and message do not decide, by
what the exception itself carries; no constructor is chosen from the recorded tables alone.

- `parentRaised`: the very exception object the parent call raised, no instance of `BadSignature`.
- `parentRefusal payload`: the very exception object the parent call raised, with the payload it was raised with
  (None and the empty bytes kept apart); for the class's own parent it is of class exactly `BadSignature`.
- `timestampMissing payload`: exactly `BadTimeSignature` with the message `timestamp missing`.
- `malformedAfterRefusal payload` and `malformed payload`: exactly `BadTimeSignature` with the message
  `Malformed timestamp`, `date_signed` None; the first has the conversion's exception as its `__cause__` and the
  second has no cause, and the map tells them apart by that.
- `refusedWithMessage payload dateSigned`: exactly `BadTimeSignature` with no cause, whose message is the text of the
  exception the parent call raised (the class's own parent writes neither of the two fixed messages).
- `expiredOver payload age maxAge ts` and `expiredNegative payload age ts`: exactly `SignatureExpired`, told apart by
  the message form; `age` and `maxAge` are the integers written in the message.
- `conversionRaised`: the very exception object the conversion raised.
- `returned value`: the returned bytes; `returnedWithTime value ts`: the returned pair.

Each constructor's `payload` is the exception's `payload`. A `dateSigned` of `none` says that `date_signed` is None,
and a `dateSigned` of `some t` or a `ts` says that the exception's `date_signed`, or the pair's second member, is the
datetime the conversion gave for t. The recorded answers of the parent call and of the conversion are classed as the
library's own handlers class them, a subclass included (`Parent.refused` for any instance of `BadSignature`,
`Conv.refused` for any instance of the three classes of clause 5); only the outcome of `unsign` is read by exact
class.

## The interface for the conformance run

- `unsignAsked Q sep signed maxAge withTime : Option Outcome` follows the program's control flow and reads the
  parameters in the same order: `Q.parent signed` first; `Q.decode field` only after the split; `Q.conv t` only where
  the program converts (clauses 5 and 6 with a known timestamp, the two expiry exits, the return with time); `Q.now`
  only where `maxAge` is `some`, no refusal is kept and the timestamp is known. Where an answer it reads is `none` it
  returns `none`.
- `ask`: the first row whose key equals the question; no row, `none`; there is no default.
- `unsignRun sep signed maxAge withTime parent decode now conv` is `unsignAsked` over `ask parent`, `ask decode`, the
  reading `now` and `ask conv`. Its arguments are `List UInt8` for bytes, `Option Int` for `max_age` and for the
  reading (an age and a `max_age` can be below zero, so integers, not naturals), `Bool` for the flag, and tables whose
  answers are the Lean file's `Parent` and `Conv` (and `Option Nat` for the decode); it decodes nothing. The answers
  of two tables are that file's own small inductive kinds, not plain data. The
  question asked of the clock has no key (line 139 calls `get_timestamp` with no argument), so its table is the one
  reading or `none`.
- Every definition the entry point reaches is by structural recursion or by no recursion: `ask`, `splitLast` and
  `occurs` recurse structurally on a list; nothing is `partial` or by well-founded recursion. The model holds no
  double quote as a character.

The reading, in four sentences. Its type and form: the reading is an int of class exactly `int`, a count of whole
seconds (`get_timestamp` returns `int(time.time())`, line 33), which is the model's `Int`; a stand-in for the clock
answers in that type and form, and the class of cases on the real clock shows it. Its count: the call reads the clock
once, at line 139, where no refusal is kept, the timestamp is known and `max_age` is not None, and not at all
otherwise; the model takes that one reading, and the entry point's `now` is `none` where there was no read. Its bound:
`nowInScope`, below. Set or observed: in every case that reads the clock but those of the class on the real clock the
run sets the reading, and the Not established item on the set reading says so; the count of such cases is the run's
to record.

Thresholds of the surface, for the case list: the age against `max_age` (equal to it, and one above it, line 141) and
the age against zero (zero, and minus one, line 148). Bounds of the domain and of the environment that a case should
sit on: a separator of 16 bytes, a signed value of 2048 bytes, `max_age` equal to 2 to the 63 and to minus 2 to the 63
(four for `inDomain`), and a reading equal to 2 to the 63 and to minus 2 to the 63 (two for `nowInScope`).

## The domain

`Assure.ItsdangerousTimed.inDomain sep signed maxAge withTime` (in `CITATION.json` as `theorems.domain`): the
separator is not empty, is at most 16 bytes and does not occur in the alphabet as a contiguous run; the signed value
is at most 2048 bytes; a `max_age`, where given, lies between minus and plus 2 to the 63; the flag is not bounded. It
reads the input alone. `inDomain_sep` proves that it implies the one hypothesis the joins carry, `sep ≠ []`.

`Assure.ItsdangerousTimed.nowInScope now`, the environment, beside the domain: a reading, where the call took one,
lies between minus and plus 2 to the 63, and a call that took no reading passes. Its reason: with a timestamp below 2
to the 64 (the decode's integer read takes at most eight bytes) the age then has at most 20 decimal digits, inside
the interpreter's limit for writing an int as text (4300 digits by default), as clause 0 assumes; without it a clock
reading of thousands of digits would make the library raise `ValueError` while it writes the message of clause 8 or
9, an outcome the model does not have. No theorem takes `nowInScope` as a hypothesis: the theorems hold at every
reading. The run's kernel replay evaluates it on each case's recorded reading, and a case whose reading fails it is
recorded as outside the environment in which agreement with the library is claimed and not as agreement.
`nowInScope` has no key under `theorems` in the citation.

Each conjunct of the domain and `nowInScope` has its Not established item below.

## Values recomputed (illustration; no theorem rests on them)

With the standard library of CPython `3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]` (`base64`, `struct`,
`string` and the built-in bytes methods; the library itself was neither imported nor run):

- `b"x...".rsplit(b"..", 1)` is `[b"x.", b""]` (a separator that overlaps itself: the split falls at the occurrence
  that starts latest), and `b"a.b.c".rsplit(b".", 1)` is `[b"a.b", b"c"]`.
- An empty field decodes to 0 through `urlsafe_b64decode` and a big-endian read of the bytes padded to eight; the field
  `AAAAAAAAAAE` decodes to 1; a field of one alphabet byte (`A`, padded to `A===`) makes the decoder raise
  `binascii.Error`; a field of nine decoded bytes makes the eight-byte read raise `struct.error`.
- The alphabet `ascii_letters + digits + "-_="` is 65 bytes; `b"" in b"abc"` is true (so the constructor refuses the
  empty separator); `2**63` is 9223372036854775808; `2**64 + 2**63` has 20 decimal digits; the interpreter's default
  limit for writing an int as text is 4300 digits.

## Theorems (each over every input and every parameter it names; axioms at most propext, Quot.sound, Classical.choice)

Every theorem below closed; there is no open goal. With `variable (P : Params) (Q : Asks) (sep signed : List UInt8)
(maxAge : Option Int) (withTime : Bool)`:

```lean
theorem unsign_iff (hsep : sep ≠ []) (o : Outcome) :
    unsign P sep signed maxAge withTime = o ↔ Unsigns P sep signed maxAge withTime o
```

```lean
theorem unsignAsked_sound (o : Outcome) (h : unsignAsked Q sep signed maxAge withTime = some o)
    (hA : Agrees Q P) : unsign P sep signed maxAge withTime = o
```

```lean
theorem unsignAsked_total :
    unsignAsked P.asks sep signed maxAge withTime = some (unsign P sep signed maxAge withTime)
```

```lean
theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t
```

```lean
theorem unsignRun_sound (parent : List (List UInt8 × Parent)) (decode : List (List UInt8 × Option Nat))
    (now : Option Int) (conv : List (Nat × Conv)) (o : Outcome)
    (h : unsignRun sep signed maxAge withTime parent decode now conv = some o)
    (hC : Covers parent decode now conv P) : unsign P sep signed maxAge withTime = o
```

```lean
theorem inDomain_sep (h : inDomain sep signed maxAge withTime = true) : sep ≠ []
```

```lean
theorem refusal_never_returns (p : Option (List UInt8)) (h : P.parent signed = Parent.refused p) :
    (∀ v, unsign P sep signed maxAge withTime ≠ Outcome.returned v) ∧
    (∀ v t, unsign P sep signed maxAge withTime ≠ Outcome.returnedWithTime v t)
```

```lean
theorem returns_iff (hsep : sep ≠ []) :
    ((∃ v, unsign P sep signed maxAge withTime = Outcome.returned v) ∨
     (∃ v t, unsign P sep signed maxAge withTime = Outcome.returnedWithTime v t)) ↔
    ∃ w v field t, P.parent signed = Parent.returned w ∧ Assure.ItsdangerousUnsign.IsLastSplit sep w v field ∧
      P.decode field = some t ∧ (∀ m, maxAge = some m → 0 ≤ P.now - (t : Int) ∧ P.now - (t : Int) ≤ m) ∧
      (withTime = true → P.conv t = Conv.ok)
```

```lean
theorem no_clock_without_maxAge (n : Int) :
    unsign { P with now := n } sep signed none withTime = unsign P sep signed none withTime
```

`CITATION.json` lists under `theorems` the prop `Unsigns`, the function `unsign`, the join `unsign_iff`, the domain
`inDomain`, and `unsignAsked`, `unsignAsked_sound`, `unsignAsked_total`, `unsignRun` and `unsignRun_sound`. The other
named theorems are `inDomain_sep`, `returns_iff`, `refusal_never_returns` and `no_clock_without_maxAge`; `ask_mem` is a
helper for `unsignRun_sound`. Helpers on the way to the join and the interface: `refusalWorking_eq`, `split_of`,
`not_occurs_of`, `conv_ne_ok_refused`, `conv_ne_ok_other`, `after_none`, `after_some`, `afterAsked_sound`,
`afterAsked_total`, `after_some_not_returned`.

`unsign_iff` and `returns_iff` carry `sep ≠ []`, which rules out the one input where `occurs` and `splitLast`
disagree; `refusal_never_returns`, `no_clock_without_maxAge`, `unsignAsked_sound`, `unsignAsked_total` and
`unsignRun_sound` carry no hypothesis on `sep`.

## Not established

- Not established: The parent call (parameter `parent`; its lines: `src/itsdangerous/signer.py` 244-256, `Signer.unsign`): that `Signer.unsign` returns exactly for a value whose signature verifies under a key of the list. Work that would establish it: The node M-ITSDANGEROUS-UNSIGN, composed with this one by a theorem that puts its function in this parameter's place.
- Not established: A refusal from the parent call whose payload is neither bytes nor None, whose class defines a truth value of its own that can be false, or whose text cannot be taken (a message that is no text, or a class whose own text conversion raises): clause 3 tests the kept refusal by its truth value and the later clauses by identity with None, and the two agree for every exception of the library's own classes; clause 6 takes the refusal's text. Work that would establish it: The parent node's statement of the classes, payloads and messages it raises, or an outcome for each.
- Not established: The decode of the timestamp field (parameter `decode`; its lines: `src/itsdangerous/encoding.py` 28-38, `base64_decode`, and 44-54, `bytes_to_int`): the padding arithmetic, what the interpreter's URL-safe base64 decoder accepts, and the big-endian read of at most eight bytes. Work that would establish it: A node for `base64_decode` and `bytes_to_int` over the tree's base64 model, with the decoder's leniency stated.
- Not established: The clock (parameter `now`; its lines: `src/itsdangerous/timed.py` 29-33, `get_timestamp`): that `get_timestamp` is the system time in whole seconds. Work that would establish it: None in a model; a run can only record it.
- Not established: The conversion (parameter `conv`; its lines: `src/itsdangerous/timed.py` 35-43, `timestamp_to_datetime`): for which timestamps the interpreter's `datetime.fromtimestamp` returns and for which it raises, and with which class. Work that would establish it: A cited reading of the pinned interpreter's conversion, or a drawn case set over the timestamp range.
- Not established: A conversion that raises an exception outside the three classes of clause 5: the model carries that answer (`Conv.other`) and its exit under clause 11, and no case has the conversion give it, since the class's own conversion is not known to raise such an exception for a natural below 2 to the 64; it would change the outcome only with a kept refusal, where the three classes give clause 5's exit. Work that would establish it: A cited reading of the pinned interpreter's conversion, or cases on an instance whose conversion is replaced.
- Not established: The datetime itself: the model carries the timestamp whose datetime is returned or attached as `date_signed`, and not the datetime. Work that would establish it: A model of the conversion's value.
- Not established: The message text of clause 6 and of the refusal raised again under clause 3: the model says the message is the kept refusal's and does not carry the text. Work that would establish it: The parent node's two message forms as data in both nodes: the form of the refusal that carries a payload for clause 6, both forms for clause 3.
- Not established: The class and the message of the exception that leaves under clauses 1 and 11: the model says only that it is the parent call's own exception or the conversion's. Work that would establish it: The parent node's outcomes for clause 1; a cited reading of the interpreter's conversion for clause 11.
- Not established: The cause and the context an exception carries: clause 5's exception has the conversion's exception as its cause, the model has no field for it, and the run reads it only where the map names it: present for clause 5's exit, absent for clause 6's and clause 7's. Work that would establish it: A field on the outcome and cases.
- Not established: A `signed_value` that is not bytes: a text, which the parent encodes, and what it encodes to is the parent's; a bytearray or a memoryview, which the call takes and the model's input type (`List UInt8`, read as bytes) cannot hold. Work that would establish it: The parent node's encoding clause and a case set with texts; an input kind and cases for the others.
- Not established: A `max_age` that is neither None nor an int of class exactly `int`: a bool, another subclass of int, a float, or a value that cannot be ordered against an int, which raises `TypeError` at the first age test after every earlier test has passed; the model's input type (`Option Int`) holds an integer or nothing. Work that would establish it: An input kind for it and cases.
- Not established: An age or a `max_age` of more decimal digits than the interpreter's limit for writing an int as text (4300 digits by default), where the message of clause 8 or 9 has to write it: the library raises `ValueError` while it builds that message, before the conversion is called and before any exception of its own is raised, and the model has no outcome for it; inside the domain it takes a clock reading of at least that many digits, which `nowInScope` refuses, so that such a case is outside the environment in which agreement with the library is claimed. Work that would establish it: An outcome for the message's construction with the limit as a parameter, and cases beyond the limit.
- Not established: A `return_timestamp` whose truth test raises: the model's flag (`Bool`) is its truth value. Work that would establish it: An input kind for it and a case.
- Not established: A `sep` argument to the constructor that is neither bytes nor a text: the constructor stores it as it is, so an int from 0 to 255 whose byte is outside the alphabet, or a bytearray that is no run of the alphabet, passes its test and the instance's separator is not bytes; the model's separator is `List UInt8`, read as bytes. Work that would establish it: An input kind for it and cases.
- Not established: An instance whose `sep`, `get_timestamp` or `timestamp_to_datetime` was replaced after construction or by a subclass, other than by the run's recorders, which have their own item below; an empty separator and one that occurs in the alphabet are among these. Work that would establish it: A scope clause and cases for a subclass.
- Not established: `validate`, `TimedSerializer.loads` and `loads_unsafe`, which call this function. Work that would establish it: A node for each.
- Not established: Signing: `TimestampSigner.sign`, which writes the value, the separator, the encoded clock reading, the separator and the signature; nothing here says that a value it writes is accepted. Work that would establish it: A model of `sign` and a round-trip theorem with this function, as the node M-ITSDANGEROUS-UNSIGN has for the parent.
- Not established: That the run observes the parent call, the decode, the clock and the conversion by putting recording functions in their place after construction, no argument of the constructor or of the call carrying any of them, which changes nothing only if the library reads them where the run replaced them. Work that would establish it: Recording from the interpreter's own call events.
- Not established: That the clock's reading is one the run set and not one observed from the system's clock, in every case that reads the clock but those of the one class run on the real clock. Work that would establish it: Further classes on the real clock whose exit is the same at any reading it gives, a timestamp far in the future among them; an age on a threshold can be had only from a set reading.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
- Not established: The empty separator (the domain's conjunct `sep ≠ []`): the constructor refuses it and no case can hold it. Work that would establish it: None for an instance as its constructor returns it; an instance given one after construction falls under the item on replaced attributes.
- Not established: A separator above 16 bytes (the domain's conjunct `sep.length ≤ 16`): the theorems hold at every length, and the bound is where agreement with the library is claimed; it is the bound the node M-ITSDANGEROUS-UNSIGN gives its separator, so the two nodes compose over one domain. Work that would establish it: A run and a kernel replay with longer separators.
- Not established: A separator that occurs in the alphabet as a contiguous run (the domain's conjunct on `occursIn sep alphabet`): the constructor refuses it and no case can hold it. Work that would establish it: None for an instance as its constructor returns it; an instance given one after construction falls under the item on replaced attributes.
- Not established: A signed value above 2048 bytes (the domain's conjunct `signed.length ≤ 2048`): the theorems hold at every length, and the bound is where agreement with the library is claimed; it is the bound the node M-ITSDANGEROUS-UNSIGN gives its bytes input, so the two nodes compose over one domain. Work that would establish it: A run and a kernel replay at larger sizes.
- Not established: A `max_age` below minus 2 to the 63 or above 2 to the 63 (the domain's conjunct on `maxAge`): the theorems hold for every integer, and the bound is where agreement with the library is claimed; it takes in every count of seconds a signed 64-bit integer holds and keeps the `max_age` that the message of clause 8 writes far inside the interpreter's limit for writing an int as text; the age that the messages of clauses 8 and 9 write is bounded through the clock's reading, which the domain does not read and `nowInScope` bounds. Work that would establish it: A run and a kernel replay with larger integers.
- Not established: A clock reading below minus 2 to the 63 or above 2 to the 63 (`nowInScope`): the theorems hold for every integer reading, and the bound is where agreement with the library is claimed; with a timestamp below 2 to the 64 (the decode's integer read takes at most eight bytes) it keeps the age that the messages of clauses 8 and 9 write within 20 decimal digits, far inside the interpreter's limit for writing an int as text; a case whose reading fails `nowInScope` is recorded as outside the environment in which agreement with the library is claimed and not as agreement. Work that would establish it: A run and a kernel replay with larger readings.

## Conformance

None yet. Every conformance field of `CITATION.json` is empty and `validated_releases` is empty; the case list and
the run's record are later commits.
