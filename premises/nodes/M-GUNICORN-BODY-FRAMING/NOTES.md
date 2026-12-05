# M-GUNICORN-BODY-FRAMING: a Lean model of gunicorn's body framing of a parsed request

File: `grammar/GunicornBodyFraming.lean` (module `grammar.GunicornBodyFraming`, namespace
`Assure.GunicornBodyFraming`, no imports: core only). Library and releases: `CITATION.json` (PyPI `gunicorn`
23.0.0 and 26.2.0, each release's sdist, the cited files `gunicorn/http/message.py`, `gunicorn/http/errors.py`
and `gunicorn/http/body.py` below the sdist's top directory). Proposed rows: `ROWS.json`, one per release.

Surface: the body framing decision of the constructor `gunicorn.http.message.Request(cfg, unreader, peer_addr)`.
The constructor parses the request line and the header block, then calls `self.set_body_reader()` as its last
step (`Message.__init__`). `Request.set_body_reader` calls `Message.set_body_reader` and then puts a
`LengthReader` of length 0 in place of an `EOFReader`. `Message.set_body_reader` scans the header fields in order,
keeps one `CONTENT-LENGTH` value, reads each comma-separated piece of every `TRANSFER-ENCODING` value, and then
chooses a `ChunkedReader`, a `LengthReader` or an `EOFReader`, or raises `InvalidHeader` or
`UnsupportedTransferCoding`. The two methods, `Message.force_close`, the four constructors of
`gunicorn/http/body.py` and the two exception classes are the same text in both releases at different lines;
`Message.__init__` and `Request.__init__` are not the same text in the two. Each of the 45 cited ranges at 26.2.0
holds, line for line, the text of its pair at 23.0.0; the parse that runs before the two methods differs between
the releases.

## The statement

Clause numbers are those of `CITATION.json` (`C0` to `C12`). Each clause's ranges at each release, 1-based and
inclusive, follow it; a path is below the sdist's top directory (`gunicorn-23.0.0/`, `gunicorn-26.2.0/`), which
`CITATION.json` and `ROWS.json` include.

0. The statement speaks of the call `Request(cfg, unreader, peer_addr)` in the module `gunicorn.http.message` as imported, with `cfg` what the call `gunicorn.config.Config()` returns, an object of class exactly `Config` whose settings are all at their defaults, `unreader` an object of class exactly `gunicorn.http.unreader.IterUnreader` made over a list of class exactly `list` that holds the request's bytes, of class exactly `bytes`, as its one member, `peer_addr` a tuple of class exactly `tuple` holding a str of class exactly `str` and an int of class exactly `int`, and the request inside the model's domain, and of what the constructor's last step, `self.set_body_reader()`, does with the version `(1, d)` and the header fields the parse left in `self.version` and `self.headers`. The statement speaks only of a call in which the parse leaves `self.headers` a list of class exactly `list` whose members are pairs of class exactly `tuple`, each a field's name and its value, both of class exactly `str`, and leaves `self.version` a tuple of class exactly `tuple` of two ints of class exactly `int`. Each field's name is `CONTENT-LENGTH`, `TRANSFER-ENCODING` or `X-PAD`, and each value is a str of 1 to 256 characters, each a tab or from code point 32 to 126, with no space or tab at either end. The object the call constructs is of class exactly `Request`, and from the start of the call to its return its own dictionary holds nothing under the name `set_body_reader` or `force_close`, so that the constructor's call `self.set_body_reader()` runs `Request.set_body_reader` and that method's call `self.force_close()` runs `Message.force_close`. From the start of the call to its return `cfg`, `unreader`, the list, the bytes and `peer_addr` are those objects, as this clause says them. From the loading of the modules to the return of the call, the names the cited lines read from their own modules and from the language's built-in names are bound as the release's own lines and the language bind them, and the objects so bound, and the language's own methods those lines call on a field's name, on a field's value, on the list of fields or on the version, are each as those lines and the language made them; every read those methods make of such a value gives what the language gives for an object of its class. `InvalidHeader` and `UnsupportedTransferCoding` are the library's classes of those names, each a subclass of `ParseException` and so of `Exception`, and each keeps its first argument as its `hdr` attribute. An outcome is either the class raised, with its `hdr`, or the constructed object's `body.reader`, its kind and for a `LengthReader` its `length`, with the object's `must_close`, which the constructor sets False before the parse. Clause 1 says how the fields are scanned and clause 3 how a `TRANSFER-ENCODING` value's pieces are read. Clauses 2, 4 and 5 each speak of the first field or piece, in the scan's order, at which the scan ends. Clause 6 says what a piece that does not end the scan changes. Clauses 7 to 12 stand in the order the call runs its tests after a scan that ended at no field, and each speaks only of a call that no earlier one of them has ended. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call.
   - 23.0.0: `gunicorn/http/message.py` 34-34, `gunicorn/http/message.py` 60-62, `gunicorn/http/message.py` 169-171, `gunicorn/http/message.py` 173-173, `gunicorn/http/message.py` 244-244, `gunicorn/http/message.py` 259-259, `gunicorn/http/message.py` 44-44, `gunicorn/http/message.py` 64-65, `gunicorn/http/message.py` 197-197, `gunicorn/http/message.py` 460-463, `gunicorn/http/errors.py` 12-13, `gunicorn/http/errors.py` 58-64, `gunicorn/http/errors.py` 83-89
   - 26.2.0: `gunicorn/http/message.py` 292-292, `gunicorn/http/message.py` 319-321, `gunicorn/http/message.py` 404-406, `gunicorn/http/message.py` 408-408, `gunicorn/http/message.py` 479-479, `gunicorn/http/message.py` 506-506, `gunicorn/http/message.py` 302-302, `gunicorn/http/message.py` 323-324, `gunicorn/http/message.py` 432-432, `gunicorn/http/message.py` 936-939, `gunicorn/http/errors.py` 12-13, `gunicorn/http/errors.py` 66-72, `gunicorn/http/errors.py` 91-97
1. The scan reads the fields one at a time in the order the parse left them: a `CONTENT-LENGTH` field's value is kept, a `TRANSFER-ENCODING` field's pieces are read as clauses 3 to 6 say, a field of any other name is passed over, and one record of whether a piece read as chunked, and one kept length value, serve every field of the request.
   - 23.0.0: `gunicorn/http/message.py` 170-174, `gunicorn/http/message.py` 177-178
   - 26.2.0: `gunicorn/http/message.py` 405-409, `gunicorn/http/message.py` 412-413
2. When a `CONTENT-LENGTH` field comes after an earlier one, `InvalidHeader` is raised with `hdr` the str `CONTENT-LENGTH`, whatever the two values are.
   - 23.0.0: `gunicorn/http/message.py` 174-176
   - 26.2.0: `gunicorn/http/message.py` 409-411
3. A `TRANSFER-ENCODING` value is cut at every comma, empty pieces kept, each piece has white space taken off both ends, which inside the domain is spaces and tabs, and is lowered, and it then reads as chunked, as identity, as one of compress, deflate or gzip, or as no known coding.
   - 23.0.0: `gunicorn/http/message.py` 181-183, `gunicorn/http/message.py` 188-188, `gunicorn/http/message.py` 193-193, `gunicorn/http/message.py` 198-198
   - 26.2.0: `gunicorn/http/message.py` 416-418, `gunicorn/http/message.py` 423-423, `gunicorn/http/message.py` 428-428, `gunicorn/http/message.py` 433-433
4. When a piece reads as chunked, as identity, or as compress, deflate or gzip after a piece of this or an earlier `TRANSFER-ENCODING` field has read as chunked, `InvalidHeader` is raised with `hdr` the str `TRANSFER-ENCODING`.
   - 23.0.0: `gunicorn/http/message.py` 183-196
   - 26.2.0: `gunicorn/http/message.py` 418-431
5. When a piece reads as no known coding, `UnsupportedTransferCoding` is raised with `hdr` the whole value of that field, not the piece, whatever the earlier pieces that did not end the scan read as.
   - 23.0.0: `gunicorn/http/message.py` 198-199
   - 26.2.0: `gunicorn/http/message.py` 433-434
6. A piece that reads as compress, deflate or gzip before any piece has read as chunked calls `force_close`, which sets `must_close` to True, a piece that reads as chunked first is recorded, and a piece that reads as identity before any chunked one changes nothing.
   - 23.0.0: `gunicorn/http/message.py` 187-188, `gunicorn/http/message.py` 193-193, `gunicorn/http/message.py` 197-197, `gunicorn/http/message.py` 44-44, `gunicorn/http/message.py` 64-65
   - 26.2.0: `gunicorn/http/message.py` 422-423, `gunicorn/http/message.py` 428-428, `gunicorn/http/message.py` 432-432, `gunicorn/http/message.py` 302-302, `gunicorn/http/message.py` 323-324
7. After a scan in which a piece read as chunked, when the version is below `(1, 1)`, which inside the domain is the version 1.0, `InvalidHeader` is raised with `hdr` the str `TRANSFER-ENCODING`.
   - 23.0.0: `gunicorn/http/message.py` 201-201, `gunicorn/http/message.py` 205-207
   - 26.2.0: `gunicorn/http/message.py` 436-436, `gunicorn/http/message.py` 440-442
8. Otherwise, after a scan in which a piece read as chunked, when a `CONTENT-LENGTH` field was kept, `InvalidHeader` is raised with `hdr` the str `CONTENT-LENGTH`, whatever its value is.
   - 23.0.0: `gunicorn/http/message.py` 208-211
   - 26.2.0: `gunicorn/http/message.py` 443-446
9. Otherwise, after a scan in which a piece read as chunked, the body's reader is a `ChunkedReader`, which the override keeps, and `must_close` is what clause 6 left.
   - 23.0.0: `gunicorn/http/message.py` 212-212, `gunicorn/http/message.py` 460-463, `gunicorn/http/body.py` 13-16, `gunicorn/http/body.py` 184-186
   - 26.2.0: `gunicorn/http/message.py` 447-447, `gunicorn/http/message.py` 936-939, `gunicorn/http/body.py` 13-16, `gunicorn/http/body.py` 190-192
10. With no piece read as chunked and a `CONTENT-LENGTH` value kept that `str.isnumeric` does not hold of, which inside the domain is a value that is not a run of the digits 0 to 9, `InvalidHeader` is raised with `hdr` the str `CONTENT-LENGTH`; the refusal when `int` raises `ValueError` and the refusal of a length below zero are reached by no input inside the domain.
   - 23.0.0: `gunicorn/http/message.py` 213-223
   - 26.2.0: `gunicorn/http/message.py` 448-458
11. Otherwise, with no piece read as chunked and a `CONTENT-LENGTH` value kept, the body's reader is a `LengthReader` whose `length` is that run of digits read as a decimal number, leading zeros allowed, and `must_close` is what clause 6 left.
   - 23.0.0: `gunicorn/http/message.py` 216-216, `gunicorn/http/message.py` 225-225, `gunicorn/http/message.py` 460-463, `gunicorn/http/body.py` 116-118, `gunicorn/http/body.py` 184-186
   - 26.2.0: `gunicorn/http/message.py` 451-451, `gunicorn/http/message.py` 460-460, `gunicorn/http/message.py` 936-939, `gunicorn/http/body.py` 122-124, `gunicorn/http/body.py` 190-192
12. Otherwise, with no piece read as chunked and no `CONTENT-LENGTH` field, `Message.set_body_reader` sets an `EOFReader`, which the override replaces by a `LengthReader` whose `length` is 0, and `must_close` is what clause 6 left.
   - 23.0.0: `gunicorn/http/message.py` 226-227, `gunicorn/http/message.py` 460-463, `gunicorn/http/body.py` 116-118, `gunicorn/http/body.py` 146-149, `gunicorn/http/body.py` 184-186
   - 26.2.0: `gunicorn/http/message.py` 461-462, `gunicorn/http/message.py` 936-939, `gunicorn/http/body.py` 122-124, `gunicorn/http/body.py` 152-155, `gunicorn/http/body.py` 190-192

### What was held against the cited lines

Each clause was held against the lines cited under it above, at each release. A range written with no file is
of `gunicorn/http/message.py`, first at 23.0.0 and then, after a slash, at 26.2.0; in `CITATION.json` a single
line N is the range `N-N`.

- Clause 0: the head of `Message.__init__`, the parse and the call of `self.set_body_reader()` (34, 60-62 / 292,
  319-321); the head of `Message.set_body_reader`, its two starting assignments and its loop head (169-171, 173 /
  404-406, 408); the parameters of `Request.__init__` and its call of the base constructor (244, 259 / 479, 506);
  in `gunicorn/http/errors.py`, `ParseException`, `InvalidHeader` and `UnsupportedTransferCoding` (12-13, 58-64,
  83-89 / 12-13, 66-72, 91-97). The constructor's setting of `must_close` to False before the parse (44 / 302),
  `Message.force_close` (64-65 / 323-324), the call `self.force_close()` (197 / 432) and `Request.set_body_reader`
  (460-463 / 936-939), each of which clause 0 names, are cited under clause 0 as well as under the clauses that
  read them; clauses 9, 11 and 12 read the value clause 6 leaves from that start.
- Clause 1: the two starting assignments, the loop head and the test of the name `CONTENT-LENGTH` (170-174), the
  keeping of the value and the test of the name `TRANSFER-ENCODING` (177-178); 405-409, 412-413 at 26.2.0. The test
  of a kept value is line 175 / 410, in clause 2's range.
- Clause 2: the test of the name, the test of a kept value and the raise of `InvalidHeader` (174-176 / 409-411).
- Clause 3: the list comprehension that cuts the value at each comma and strips each piece, the loop over the
  pieces and the test of a lowered piece against `chunked`, `identity` and the three compressions, and the last
  branch (181-183, 188, 193, 198 / 416-418, 423, 428, 433). `str.strip()` with no argument takes off more
  characters than the space and the tab, and a value inside the domain holds no other white space, which is why
  the clause says "which inside the domain is spaces and tabs".
- Clause 4: the three tests of a known piece after chunked, each with its raise of `InvalidHeader` (183-196 /
  418-431).
- Clause 5: the last branch and its raise of `UnsupportedTransferCoding` with the field's whole value (198-199 /
  433-434). An earlier piece that ends the scan by clause 4 is reached first, which is why the clause speaks of
  "the earlier pieces that did not end the scan".
- Clause 6: the assignment that records chunked, the identity branch and the compression branch with its call of
  `self.force_close()` (187-188, 193, 197 / 422-423, 428, 432), the start of `must_close` at False (44 / 302) and
  `Message.force_close` (64-65 / 323-324).
- Clause 7: the test of chunked after the loop and the version test with its raise (201, 205-207 / 436, 440-442).
- Clause 8: the test of a kept length beside chunked and its raise (208-211 / 443-446).
- Clause 9: the `ChunkedReader` body (212 / 447), `Request.set_body_reader` (460-463 / 936-939), and in
  `gunicorn/http/body.py` `ChunkedReader.__init__` and `Body.__init__` (13-16, 184-186 / 13-16, 190-192).
- Clause 10: the branch for a kept length, the `str.isnumeric` test, the `int` call, the two refusals and the test
  of a length below zero with its refusal (213-223 / 448-458).
- Clause 11: the `int` call and the `LengthReader` body (216, 225 / 451, 460), `Request.set_body_reader`, and in
  `gunicorn/http/body.py` `LengthReader.__init__` and `Body.__init__` (116-118, 184-186 / 122-124, 190-192).
  `int` reads the value `0012` as 12, which the words "leading zeros allowed" say.
- Clause 12: the `EOFReader` branch (226-227 / 461-462), `Request.set_body_reader`, and in `gunicorn/http/body.py`
  `LengthReader.__init__`, `EOFReader.__init__` and `Body.__init__` (116-118, 146-149, 184-186 / 122-124, 152-155,
  190-192); `Body.__init__` stores the reader the outcome reads as `body.reader`, as for clauses 9 and 11.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from gunicorn/http/message.py 34-34, 44-44, 60-62, 64-65, 169-178, 181-199, 201-201, 205-223, 225-227, 244-244, 259-259 and 460-463, gunicorn/http/errors.py 12-13, 58-64 and 83-89 and gunicorn/http/body.py 13-16, 116-118, 146-149 and 184-186 of the pinned 23.0.0 archive, comment-only and blank lines apart; the lines given are that release's, and each range the node cites of it is cited at the like range of 26.2.0, where it is the same text.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of the call `Request(cfg, unreader, peer_addr)` in the module `gunicorn.http.message` as imported," | condition, explicit: what the call is handed, and the process (the module as imported) | message.py 244-244 and 259-259 are the constructor of `Request`; 34-34 and 60-62 its base's, whose last step is 62-62 |
| 2 | "The statement speaks only of a call in which the parse leaves `self.headers` a list of class exactly `list`" | condition, explicit |  |
| 3 | "Each field's name is `CONTENT-LENGTH`, `TRANSFER-ENCODING` or `X-PAD`," | condition, what the call is handed: the model's domain of the request's fields |  |
| 4, first part | "The object the call constructs is of class exactly `Request`," | condition, the process: the class as the module's lines made it, and what the object's own dictionary holds over the call |  |
| 4, last part | "so that the constructor's call `self.set_body_reader()` runs `Request.set_body_reader` and that method's call `self.force_close()` runs `Message.force_close`." | shown, for the calls and the definitions the lines hold; that those are the functions run follows from those lines together with this sentence's condition on the object's class and its own dictionary | message.py 60-62, 64-65, 169-171, 197-197, 460-463 |
| 5 | "From the start of the call to its return `cfg`, `unreader`, the list, the bytes and `peer_addr` are those objects," | condition, the process |  |
| 6 | "From the loading of the modules to the return of the call, the names the cited lines read from their own modules and from the language's built-in names are bound as the release's own lines and the language bind them," | condition, the process, and the interpreter's own |  |
| 7, first part | "`InvalidHeader` and `UnsupportedTransferCoding` are the library's classes of those names," | condition, the process, by sentence 6: that the names the lines raise are bound to the classes that errors.py 58-64 and 83-89 define |  |
| 7, last part | "each a subclass of `ParseException` and so of `Exception`, and each keeps its first argument as its `hdr` attribute." | shown | errors.py 12-13, 58-64, 83-89 |
| 8, first part | "An outcome is either the class raised, with its `hdr`," | definition |  |
| 8, last part | "which the constructor sets False before the parse." | shown | message.py 44-44, 60-62 |
| 9 | "Clause 1 says how the fields are scanned and clause 3 how a `TRANSFER-ENCODING` value's pieces are read." | treatment |  |
| 10 | "Clauses 2, 4 and 5 each speak of the first field or piece, in the scan's order, at which the scan ends." | treatment |  |
| 11 | "Clause 6 says what a piece that does not end the scan changes." | treatment |  |
| 12 | "Clauses 7 to 12 stand in the order the call runs its tests after a scan that ended at no field," | treatment |  |
| 13 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

### Types

A byte or a code point is a `Nat`, a value is the list of its code points (inside the domain, its bytes), and a
length is a `Nat`. `Hdr`, `Name`, `Field`, `Req`, `Outcome` and `Coding` are as named, each deriving `Repr` and
`DecidableEq`. `splitOn`, `strip` and `lowerAscii` state the interpreter's `str.split`, `str.strip` and `str.lower`
on the domain's characters; they are no text of the library. `codingOf` (clause 3) and `digitsValue` (clauses 10
and 11) are the program's readings.

### The Prop

`FramesBody (r : Req) : Outcome → Prop` is an inductive relation with one constructor per exit: `scanEnded`
(clauses 2, 4, 5), `oldVersion` (7), `lengthBesideChunked` (8), `chunked` (9), `badLength` (10), `length` (11),
`noLength` (12). Each constructor carries the end the scan reached and its own test; a later test's passing of an
earlier one is carried by the scan's end (a scan that ends at a field is `ScanEnd.ended`, one that does not is
`ScanEnd.done`) and by the version hypothesis. The scan of clause 1 is the relation `FieldsScan` over the fields
and the scan's state (whether a piece read as chunked, the kept length value, whether `force_close` was called),
with one constructor per step of clauses 1 and 2; the pieces of one `TRANSFER-ENCODING` value are the relation
`PiecesScan`, with one constructor per step of clauses 3 to 6. The Prop states clause 3 by the relation
`PieceReads` (one constructor per name, compress, deflate and gzip each its own, and one for none of the five),
over the stripped and lowered piece against the five names `wordChunked`, `wordIdentity`, `wordCompress`,
`wordDeflate` and `wordGzip`, and the digit reading of clauses 10 and 11 by `DigitsRead`: a nonempty value of the
digits 0 to 9, and its value `decimalValue`, each digit times ten to the count of digits after it. Neither calls
`codingOf` or `digitsValue`. `PieceReads`, `DigitsRead`, `PiecesScan`, `FieldsScan` and `ScanEnd` are helpers.

### The program

`bodyFraming` follows `Message.set_body_reader` and `Request.set_body_reader` in their order: `readFields`, the
outer loop over the fields with the state `Scan` (the method's two locals `chunked` and `content_length`, and
whether a call of `force_close` on the object has set `must_close` to True), checking the name `CONTENT-LENGTH` first and `TRANSFER-ENCODING` second as the source
does; `readPieces`, the inner loop over `splitOn 44` of a value, through `codingOf`; then the version test, the
test for a kept length beside chunked, the chunked return, the digit reading through `digitsValue` and the
length of 0, which is the override's replacement of the `EOFReader`. Its result type `Step` is a state or a raise.
The definitions the entry point `bodyFramingRun` reaches through other definitions of the file, a name that
stands after a dot counted as a use too, are sixteen, in the file's order: `splitOn`, `isBlank`, `strip`,
`lowerAscii`, `codingOf`, `digitsValue`, `readPieces`, `readFields`, `bodyFraming`, `splitCRLF`,
`contentLengthName`, `transferEncodingName`, `nameOf`, `fieldOf`, `fieldsOf` and `decode`. Of them, `splitOn`,
`readPieces`, `readFields` and `fieldsOf` each call themselves on the tail of the list they match; `splitCRLF`
calls itself on the tail of the list it matches, or, where that list begins with 13 and 10, on what follows
those two; the other eleven do not call themselves. The file holds no `partial`, no `termination_by`, no
`decreasing_by` and no `let rec`.

### The interface for the conformance run

This node has no parameter: every call the decision makes is a builtin (`str.split`, `str.strip`, `str.lower`,
`str.isnumeric`, `str`, `int`, `isinstance`, `super`) or a constructor or method of the release whose lines are
cited (`InvalidHeader`, `UnsupportedTransferCoding`, `Body`, `ChunkedReader`, `LengthReader`, `EOFReader`,
`Message.force_close`). One call is made beneath them, from the cited constructors and not from the two methods:
`ChunkedReader.__init__`, `EOFReader.__init__` and `Body.__init__` each call `io.BytesIO()` with no argument and
store what it returns as `buf` (`gunicorn/http/body.py` 16, 148, 186 at 23.0.0; 16, 154, 192 at 26.2.0); no clause
reads `buf` and no outcome holds it, so it is not a parameter, and the item on the calls below names it.
`ChunkedReader.__init__` calls the generator function `parse_chunked`, whose body does not run at the call. So
the node has no `Asks`, no asked program and no lookup; `CITATION.json` leaves out `asked`, `asked_sound` and
`asked_total`. The entry point is
`bodyFramingRun request = some (bodyFraming (decode request))`, and `bodyFramingRun_sound` is by unfolding.

Map from a call to the entry point's argument: the request's bytes, the one member of the list handed to
`IterUnreader`, as a list of naturals. `peer_addr` is not an argument and the domain does not read it; `cfg` is
`Config()` at its defaults; `req_number` is not passed.

`decode` is the model's own reading of the domain's form, not a text of the library: it cuts the bytes at each
carriage return and line feed pair (`splitCRLF`), takes the request line's last byte less 48 as the minor version,
and reads each line after it up to the first empty one as a field (`fieldOf`: the name before the first colon,
one of the three or `Name.other`, and the value after the colon and the one space after it). The item on the
parse says what it stands for.

Map from the library's observed outcome to a constructor, by exact class and never by subclass:

- `Outcome.invalidHeader Hdr.contentLength` is a raise of exactly `gunicorn.http.errors.InvalidHeader` with `hdr`
  the str `CONTENT-LENGTH`, and `Outcome.invalidHeader Hdr.transferEncoding` the same class with `hdr` the str
  `TRANSFER-ENCODING`. The method raises `InvalidHeader` at several lines; they are told apart only by `hdr`,
  and the outcome does not say which line raised.
- `Outcome.unsupported v` is a raise of exactly `gunicorn.http.errors.UnsupportedTransferCoding` with `hdr` the
  str whose code points are `v`.
- `Outcome.chunked c` is a return whose `body.reader` is of type `gunicorn.http.body.ChunkedReader` and whose
  `must_close` is `c`; no attribute of the `ChunkedReader` is read.
- `Outcome.length n c` is a return whose `body.reader` is of type `gunicorn.http.body.LengthReader` with `length`
  `n`, and whose `must_close` is `c`.
- A record of any other form (another class raised, another reader type) maps to no constructor.

`body`, `must_close`, `reader` and `length` are stored state of their instances, set by plain assignment in the
cited constructors, and none is a property.

### The domain

`inDomain request`, with its doc comment, reads: the request line `GET / HTTP/1.` and
one digit, then at most 32 header lines each one of the three names, a colon, one space and a value of 1 to 256
bytes, each a tab or from 32 to 126, the first and the last neither a space nor a tab, then an empty line, each
line ended by a carriage return and a line feed, and nothing after the empty line. It reads the input alone.
No theorem's statement names `inDomain`, so the domain has no theorem of its own. By a program over the binders of
the eight theorems named below, with the comments removed: the join `bodyFraming_iff` takes no hypothesis;
`duplicate_content_length_refused` takes one on its input; and `bodyFramingRun_sound`, `chunked_without_content_length`, `chunked_needs_minor`, `length_without_chunked`, `length_value` and `unsupported_value`
each take one on what the function or the entry point gives for the input. Each
conjunct has its item below: the request line and the version (the item on the version), the bound on header
lines (more than 32), the three names (other names), the colon and the one space (a line of another form), a
value's length (an empty value and one of more than 256), a value's characters and its ends (other characters),
the lower end of the count of lines, `2 ≤ ls.length`, which leaves out a request that ends before its empty line,
and nothing after the empty line (both in the item on bytes after it). The domain does not read `peer_addr`, and no value of a pair of
a str and an int is excluded by it. An input the real call accepts and the Lean input cannot hold: a `peer_addr`,
a `cfg`, an `unreader` and a `req_number` of another value or type; each has its item below.

The conjuncts that bound a size or a value by an inequality are eight, in four pairs of a lower and an upper
end: in `inDomain`, the request line's last byte from 48 to 57 (the versions 1.0 and 1.9) and the count of the
lines after the request line from 2 to 34 (0 to 32 header lines, beside the empty line and the empty last line
that `splitCRLF` leaves after the final pair); in `valueOk`, a value's length from 1 to 256; in `valueByteOk`, a
byte other than the tab from 32 to 126. One more conjunct fixes a size by an equality: the request line's length,
14.

### Thresholds inside the domain

The outcome changes across four thresholds inside the domain:

- one `CONTENT-LENGTH` field against two (clause 2);
- a piece read as chunked after another known piece against before it (clauses 4 and 6): `gzip, chunked`
  against `chunked, gzip`;
- the version 1.0 against 1.1 with chunked (clause 7);
- a `CONTENT-LENGTH` value of digits against one holding another character (clauses 10 and 11).

### Lines the domain leans on, cited by no clause (the item on the parse)

At 23.0.0 in `gunicorn/http/message.py`: `TOKEN_RE` at 26, `RFC9110_5_5_INVALID_AND_DANGEROUS` at 30,
`Message.parse_headers` at 70-167 (the trust test of the peer, on `cfg.forwarded_allow_ips` and
`self.peer_addr`, at 85-87, the `TOKEN_RE.fullmatch(name)` test at 105, `name.upper()` at 112,
`value.strip(" \t")` at 114, the `RFC9110_5_5_INVALID_AND_DANGEROUS.search(value)` test at 129, the
`secure_scheme_headers` test at 135, the test of an underscore in the name at 150), `Request.__init__` at 244-259,
`Request.get_data` at 261-267, `Request.parse` at 269-312 (the call of `Request.proxy_protocol`, 332-351, at 277,
whose test of `cfg.proxy_protocol` is at 339-340; the test `if done:` for no header line at 304; `self.headers`
stored at 308), `Request.read_line` at 314-330 and `Request.parse_request_line` at 405-458 (`self.version` set at
454 and its range tested at 455).

At 26.2.0 in the same file: `_check_fast_parser` at 35-95 (called in `Request.__init__`, 479-506, at 504),
`TOKEN_RE` at 129, `RFC9110_5_5_INVALID_AND_DANGEROUS` at 136, `RFC9110_5_3_SINGLETON_FIELDS` at 154-157,
`_ip_in_allow_list` at 160-177, `HeaderPolicy._peer_is_trusted_proxy` at 199-204 and
`HeaderPolicy._peer_trusted_for_forwarded` at 206-216 (the trust test of the peer, called at 343),
`HeaderPolicy._apply_header_policy` at 218-288 (the `RFC9110_5_3_SINGLETON_FIELDS` test at 237-239, the `EXPECT`
test at 242-256, the `secure_scheme_headers` test at 258, the test of an underscore in the name at 273),
`Message.parse_headers` at 329-402 (the `TOKEN_RE.fullmatch(name)` test at 359, `name.upper()` at 366,
`value.strip(" \t")` at 372, the `RFC9110_5_5_INVALID_AND_DANGEROUS.search(value)` test at 387), `Request.parse`
at 516-529 (the test of `cfg.proxy_protocol` at 521-522, the test of `self._use_fast` at 526),
`Request._parse_python` at 619-649 (the test `if done:` for no header line at 642, `self.headers` stored at 646),
`Request.read_into` at 651-658, `Request.read_line` at 660-677 and `Request.parse_request_line` at 868-934
(`self.version` set at 930 and its range tested at 931).

The defaults those lines read are in `gunicorn/config.py` (23.0.0: sha256
`b77042870328059c1f574e48cbf9f7a21db7db1be2d5239190e25f1c52ff73ef`; 26.2.0: sha256
`d666729982adc80a628962e8aded1bab929d9db3d14ee00c6299948b95b6965d`): `limit_request_fields` 100 at 871 / 944,
`forwarded_allow_ips` at 1277 / 1373, `proxy_protocol` at 2057 / 2177, `permit_obsolete_folding` at 2275 / 2681,
`strip_header_spaces` at 2296 / 2702, `header_map` at 2420 / 2826, and at 26.2.0 alone `http_parser` at 2968.
At 26.2.0 `RFC9110_5_3_SINGLETON_FIELDS` holds `HOST` and `CONTENT-TYPE` and
not `CONTENT-LENGTH`, so a second `CONTENT-LENGTH` field reaches the decision at both releases.

### Constants

The code points in `contentLengthName`, `transferEncodingName`, `padName`, `requestLinePrefix`, the five coding
names in `codingOf` and `wordChunked` to `wordGzip`, and 44 (comma), 58 (colon), 65 to 90 (the capitals), 32 (the
offset of the lowercase letters) and 48 to 57 (the digits), equal the ASCII text of each as the standard library
of the interpreter `Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]` (`python3.14 -VV`) gives it, with
no module of the package. The file holds no table taken from a data file, and no double quote as a character.

## The theorems

All in namespace `Assure.GunicornBodyFraming`. None is left open. On Lean 4.35.0 each depends on the axioms
propext, Classical.choice and Quot.sound at most.

```lean
theorem bodyFraming_iff (r : Req) (o : Outcome) : bodyFraming r = o ↔ FramesBody r o
```

```lean
theorem bodyFramingRun_sound (request : List Nat) (o : Outcome) (h : bodyFramingRun request = some o) :
    bodyFraming (decode request) = o
```

```lean
theorem chunked_without_content_length (r : Req) (c : Bool) (h : bodyFraming r = Outcome.chunked c) :
    ∀ f ∈ r.fields, f.name ≠ Name.contentLength
```

```lean
theorem chunked_needs_minor (r : Req) (c : Bool) (h : bodyFraming r = Outcome.chunked c) : 1 ≤ r.minor
```

```lean
theorem length_without_chunked (r : Req) (n : Nat) (c : Bool) (h : bodyFraming r = Outcome.length n c) :
    ∀ f ∈ r.fields, f.name = Name.transferEncoding →
      ∀ e ∈ splitOn 44 f.value, codingOf e ≠ Coding.chunked
```

```lean
theorem length_value (r : Req) (n : Nat) (c : Bool) (h : bodyFraming r = Outcome.length n c) :
    (n = 0 ∧ ∀ f ∈ r.fields, f.name ≠ Name.contentLength) ∨
    ∃ f ∈ r.fields, f.name = Name.contentLength ∧ digitsValue f.value = some n
```

```lean
theorem duplicate_content_length_refused (r : Req)
    (h : 2 ≤ r.fields.countP (fun f => decide (f.name = Name.contentLength))) :
    (∀ c, bodyFraming r ≠ Outcome.chunked c) ∧ (∀ n c, bodyFraming r ≠ Outcome.length n c)
```

```lean
theorem unsupported_value (r : Req) (v : List Nat) (h : bodyFraming r = Outcome.unsupported v) :
    ∃ f ∈ r.fields, f.name = Name.transferEncoding ∧ f.value = v ∧
      ∃ e ∈ splitOn 44 v, codingOf e = Coding.unknown
```

What the proofs name, from a program over the file with its comments removed (for each theorem, the theorems of the file its proof names):

- the proof of `pieceReads_iff` names no theorem of the file;
- the proof of `foldl_decimal` names no theorem of the file;
- the proof of `digitsRead_iff` names `foldl_decimal`;
- the proof of `readPieces_sound` names `pieceReads_iff`;
- the proof of `readPieces_complete` names `pieceReads_iff`;
- the proof of `readFields_sound` names `readPieces_sound`;
- the proof of `readFields_complete` names `readPieces_complete`;
- the proof of `bodyFraming_iff` names `digitsRead_iff`, `readFields_sound` and `readFields_complete`;
- the proof of `bodyFramingRun_sound` names no theorem of the file;
- the proof of `readPieces_raised` names no theorem of the file;
- the proof of `readPieces_go` names no theorem of the file;
- the proof of `readFields_raised` names `readPieces_raised`;
- the proof of `readFields_go` names `readPieces_go`;
- the proof of `bodyFraming_go` names no theorem of the file;
- the proof of `chunked_without_content_length` names `readFields_raised`, `readFields_go` and `bodyFraming_go`;
- the proof of `chunked_needs_minor` names `readFields_raised` and `bodyFraming_go`;
- the proof of `length_without_chunked` names `readFields_raised`, `readFields_go` and `bodyFraming_go`;
- the proof of `length_value` names `readFields_raised`, `readFields_go` and `bodyFraming_go`;
- the proof of `duplicate_content_length_refused` names `readFields_raised` and `readFields_go`;
- the proof of `unsupported_value` names `readFields_raised` and `bodyFraming_go`.

- Proof lines that close a fact between literals. (1) The rule: a proof line is listed where `decide`, `rfl`, `simp`, `omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in which no variable stands. A line whose goal or hypothesis holds a variable is not listed, though `simp` may decide a test between literals on the way to closing it. A step at a hypothesis is read by that hypothesis.
  (2) The lines by that rule, by their line numbers in the Lean file, each with what it closes and the theorem it stands in; what a goal or a hypothesis reads after a `split`, a `rw`, a `cases` or a `simp only` is said by a reading of the proof and by no run:
  - `readPieces_sound`, lines 353, 358 and 363: `by simp` closes `Coding.chunked ≠ Coding.unknown`, `Coding.identity ≠ Coding.unknown` and `Coding.compressed ≠ Coding.unknown`, the last argument of `PiecesScan.afterChunked`.
  - `readPieces_complete`, line 381: `rfl` closes `Coding.unknown = Coding.unknown`, which `absurd` sets against `hu`.
  - `readPieces_raised`, lines 657, 662 and 667: after `cases h`, `rfl` closes `Outcome.invalidHeader Hdr.transferEncoding = Outcome.invalidHeader Hdr.transferEncoding`, the left part of the goal; the `cases h` of each of these lines is on a hypothesis that names the variable `o`.
  - `readPieces_go`, line 693: `cases hf` closes the hypothesis `true = false`; lines 701 and 710: after `rw [hc]`, `simp` closes `Coding.identity ≠ Coding.chunked` and `Coding.compressed ≠ Coding.chunked`.
  - `readFields_raised`, line 724: after `cases h`, `rfl` closes `Outcome.invalidHeader Hdr.contentLength = Outcome.invalidHeader Hdr.contentLength`; its `cases h` is on a hypothesis that names `o`.
  - `readFields_go`, line 757: of the two goals that `cases s'.contentLength` opens, `simp` closes the one for `none`, in which no variable stands, its only name `f` being bound by the `fun` inside `List.countP` over the empty list; the goal for `some` names the value the `cases` brings in; line 777: `cases hn'` closes the hypothesis `Name.contentLength = Name.transferEncoding`; line 794: `simp` closes `Name.transferEncoding ≠ Name.contentLength`; line 806: `rfl` closes `false = false`; line 807: `cases h5` closes the hypothesis `true = false`; line 822: `simp` closes `Name.other ≠ Name.contentLength`; line 834: `cases hn'` closes the hypothesis `Name.other = Name.transferEncoding`.
  - `length_value`, line 949: `rfl` closes `0 = 0`, the first part of the term in angle brackets.

  The count: 19 lines in 7 theorems (`readPieces_sound`, `readPieces_complete`, `readPieces_raised`, `readPieces_go`, `readFields_raised`, `readFields_go` and `length_value`). None of the 7 is named in the theorems block of `CITATION.json`. Of the theorems the block names, `bodyFraming_iff` rests on `readPieces_sound` through `readFields_sound`, and on `readPieces_complete` through `readFields_complete`; `bodyFramingRun_sound` rests on none of them. Of the named theorems the block does not name, `chunked_without_content_length`, `length_without_chunked` and `length_value` rest on `readFields_raised` and `readFields_go`, and through them on `readPieces_raised` and `readPieces_go`; `chunked_needs_minor` and `unsupported_value` rest on `readFields_raised` and through it on `readPieces_raised`; `duplicate_content_length_refused` rests on `readFields_raised` and `readFields_go`, and through them on `readPieces_raised` and `readPieces_go`; `length_value` holds line 949 itself.

  Beside the list, a goal in which no variable stands, closed by something outside the five and by no hypothesis that names a variable: line 960 of `duplicate_content_length_refused`, where `exact And.intro (fun _ hh => by cases hh) (fun _ _ hh => by cases hh)` closes the three goals the `rcases` of line 959 leaves. Two of them, for the refusals `Outcome.invalidHeader Hdr.contentLength` and `Outcome.invalidHeader Hdr.transferEncoding`, set the refusal against every outcome of the two other kinds, and their only names are bound by their own quantifiers; the third, for `Outcome.unsupported`, names the field's value. `exact` is none of the five. The `by cases hh` inside it are in the class of `cases` below. No other such line was found.

  The lines not listed, by class, each class with why:
  - `rfl` closing a goal that holds a variable: lines 373, 427 and 614.
  - a term `rfl`, or an `rfl` pattern, whose type names a variable: lines 321, 346, 673, 682, 692 and 979 (line 682 also holds `by cases he` on a hypothesis `e ∈ []` that names `e`).
  - `cases` on a hypothesis that names a variable, among them every vacuous case whose hypothesis names one: lines 331, 333, 443, 448, 456, 457, 495, 503, 504, 510, 512, 519, 521, 529, 531, 539, 541, 550, 552, 559, 561, 613, 652, 672, 681, 688, 696, 705, 712, 719, 732, 755, 763, 771, 783, 866, 872, 874, 877, 878, 887, 892, 895, 896, 908, 914, 915, 930, 936, 937, 942, 944, 946, 948, 960, 976, 977, 978, 984, 985, 987 and 988. Lines 456 and 503 also hold an `rfl` on a goal that names a variable; lines 512, 521, 531, 541, 552 and 561 also hold a `simp only [endOf] at hq` on a hypothesis that names one; line 771 also holds a term `rfl` whose type names `f`; on lines 866, 877, 887, 895, 908, 915, 930, 937, 985 and 987, which close several goals at once, every goal names a variable; on line 960 each `cases hh` closes the goal `False` from a hypothesis `hh` that names a variable.
  - `simp` or `simpa` on a goal or a hypothesis that names a variable: lines 281, 282, 283, 284, 285, 287, 288, 292, 312, 315, 323, 325, 330, 332, 378, 379, 380, 385, 389, 393, 397, 413, 430, 433, 436, 440, 447, 453, 472, 475, 477, 478, 484, 488, 513, 523, 533, 543, 553, 562, 756, 766, 768, 779, 812, 836, 917 and 963 (line 756 also holds `by cases hf` on a hypothesis `f ∈ []` that names `f`).
  - `omega` on a goal that names a variable: lines 479, 522, 532, 780, 893 and 964.
  - `decide` as a function inside a definition or a statement, where it closes nothing: lines 88, 322, 618, 624, 640, 641, 642, 751 and 953; lines 88, 618, 624 and 640 to 642 are of the definitions `digitsValue`, `valueByteOk`, `valueOk` and `inDomain`, and lines 322, 751 and 953 are of the statements of a `have` and of `readFields_go` and `duplicate_content_length_refused`.
  - a `cases ... with` that only opens a split: lines 280, 349, 352, 357, 362, 377, 406, 408, 415, 442, 455, 467, 473, 480, 485, 489, 497, 502, 509, 518, 528, 538, 542, 549, 558, 700, 709, 776, 793, 805, 809, 821, 833, 861, 882, 903, 925, 955 and 970.

  (3) The list was made by a read of every proof line of the file by hand against the rule; no program of the tree makes it. Not established: that the list is whole. Work that would establish it: a listing by the checker itself, or a second read of the file against the rule.

Names under `theorems` in `CITATION.json`: `prop` `FramesBody`, `function` `bodyFraming`, `join`
`bodyFraming_iff`, `domain` `inDomain`, `entry` `bodyFramingRun`, `entry_sound` `bodyFramingRun_sound`. The other
named theorems are `chunked_without_content_length`, `chunked_needs_minor`, `length_without_chunked`,
`length_value`, `duplicate_content_length_refused` and `unsupported_value`.

## Limits

The node has no parameter, so no item names a parameter's model.

- Not established: The parse: that on a request inside the domain `Request.parse` returns and leaves `self.version` as `(1, d)` for the request line's last digit d and `self.headers` as the list of the header lines' names and values in their order, each name as written (`name.upper()` changes none of the three) and each value with the spaces and tabs at its two ends taken off (`value.strip(" \t")`), which inside the domain is the one space after the colon alone and is what `decode` gives; at 26.2.0 that `HeaderPolicy._apply_header_policy` refuses none of the domain's fields and that the parse taken is `Request._parse_python` and not `Request._parse_fast`; at 23.0.0 and at 26.2.0 that the peer's trust test changes nothing for the three names. The lines that carry this are listed in NOTES.md and no clause cites them. Work that would establish it: A node for `Request.parse` with `Message.parse_headers` and `Request.parse_request_line` at each release, joined to this one.
- Not established: A header name other than the three: among them each name in lower or mixed case, which the parse turns to upper case; `HOST` and `CONTENT-TYPE`, a second field of which `HeaderPolicy._apply_header_policy` of 26.2.0 refuses with `InvalidHeader` before the decision (`RFC9110_5_3_SINGLETON_FIELDS`) and 23.0.0 does not; `EXPECT`, which the same method of 26.2.0 refuses with `ExpectationFailed` where its value lowered is not `100-continue` and 23.0.0 does not; a name holding an underscore, which under the default `header_map` of `drop` the parse of each release leaves out of `self.headers` unless the peer is one that `forwarded_allow_ips` trusts and `forwarder_headers` holds the name or `*`; and the names in `secure_scheme_headers`, which the parse reads for a peer that `forwarded_allow_ips` trusts. Work that would establish it: The parse node, and cases for each at both releases.
- Not established: A header line of another form than a name, a colon, one space and the value: no space after the colon, more than one, a tab there, or white space between the name and the colon. The parse of each release cuts the line at its first colon and takes spaces and tabs off both ends of what follows (`value.strip(" \t")`), and it refuses a name with white space before the colon under the default `strip_header_spaces` (the `TOKEN_RE.fullmatch(name)` test), where `decode` drops exactly the two characters after the name. Work that would establish it: The parse node, and cases of each form.
- Not established: A value holding a byte outside the tab and 32 to 126, or a space or a tab at either end: the parse decodes the bytes as latin-1, and `str.strip`, `str.lower` and `str.isnumeric` each act on more characters than the model's `strip`, `lowerAscii` and `digitsValue` do (`str.isnumeric` holds of the latin-1 characters for the small fractions and the superscript digits, for which `int` raises `ValueError` and the refusal of clause 10 is reached that way); the two releases' `RFC9110_5_5_INVALID_AND_DANGEROUS` patterns also differ, 23.0.0's refusing the code points 0, 10 and 13 alone and 26.2.0's refusing 0 to 8, 10 to 31 and 127. Work that would establish it: An input kind for latin-1 values with the interpreter's str methods stated over it, and cases at both releases.
- Not established: An empty value, and a value of more than 256 characters: the bound keeps a run of digits below the interpreter's limit for reading decimal text as an int (4300 digits by default), past which `int` raises `ValueError` and clause 10 refuses where the model would give a length. Work that would establish it: An outcome for that limit with the limit as a parameter, and cases beyond it.
- Not established: More than 32 header lines: the bound lies below the default of `limit_request_fields`, 100, which the parse holds with `LimitRequestHeaders`. Work that would establish it: The parse node, and cases up to its limit.
- Not established: A version other than 1.0 to 1.9, or a request line other than `GET / HTTP/1.` and one digit: the parse refuses a version outside `(1, 0)` to below `(2, 0)` under the default settings. Work that would establish it: The parse node.
- Not established: Bytes after the empty line, a request in more than one chunk, an `unreader` of another class than `IterUnreader`, and a request that ends before its empty line: the decision reads none of the body, and the model says nothing of how the reader later reads it. Work that would establish it: A node for `ChunkedReader` and `LengthReader` reading a body, and cases with chunks.
- Not established: A `cfg` other than `Config()` at its defaults, among them `permit_unconventional_http_version`, `header_map`, `strip_header_spaces`, `permit_obsolete_folding`, `proxy_protocol` (False by default at 23.0.0, the str `off` at 26.2.0), `limit_request_line`, `limit_request_fields`, `limit_request_field_size`, `secure_scheme_headers`, `forwarder_headers`, `forwarded_allow_ips` with the environment's `FORWARDED_ALLOW_IPS`, and at 26.2.0 alone `http_parser`, whose default `auto` makes `_check_fast_parser` return True, and `Request.parse` take `Request._parse_fast`, where the module `gunicorn_h1c` is importable, has an attribute `LimitRequestLine`, and neither `permit_obsolete_folding` nor `strip_header_spaces` is set; 23.0.0 has no such setting and one parse. Work that would establish it: Cases per setting; a run with that distribution on the import path.
- Not established: A call that passes a fourth argument, `req_number`: the entry's input holds none, so it is 1, its default in both releases; 23.0.0 reads it in `Request.proxy_protocol` (line 342) and 26.2.0 in `Request.parse` (line 522), each only where `proxy_protocol` is off its default. Work that would establish it: An input kind for it, with the `proxy_protocol` cases.
- Not established: A `peer_addr` that is not a tuple of a str and an int: the model's input type holds no peer, and inside the domain no value of such a pair changes the outcome. Work that would establish it: An input kind for the peer and cases.
- Not established: The state of the request a refusal carries in its `req` attribute, and `must_close` on a refusal: the outcome of a raise is its class and `hdr` alone. Work that would establish it: Listed attributes of the carried request in the outcome.
- Not established: What the library does with the framing after the call: `Message.should_close`, the `Connection` field, keep-alive, the mapping of header names into the WSGI environ, and the trust of `forwarded_allow_ips` and `secure_scheme_headers`. Work that would establish it: A model of each at these releases, each a further node of this package.
- Not established: A process in which, between the loading of the modules and the return of the call, a name the cited lines read from their own modules or a built-in name those lines read is bound to another object, among them `InvalidHeader`, `UnsupportedTransferCoding`, `Body`, `ChunkedReader`, `LengthReader` and `EOFReader`, or an object so bound or a method of the language those lines call is changed: clause 0 leaves it out. Work that would establish it: A scope clause and cases.
- Not established: An object of another class than clause 0 says: a `cfg`, an `unreader`, a list, bytes or a `peer_addr` that is an instance of a subclass; a call of a subclass of `Request`; an object under construction whose own dictionary holds `set_body_reader` or `force_close`; a parse that leaves `self.headers` or `self.version` of another class; and other code that changes one of these objects between the start of the call and its return: clause 0 leaves each out. Work that would establish it: A scope clause and a statement for each.
- Not established: The interpreter's own rules, which clauses 1, 3, 7, 10 and 11 lean on and no cited line carries: `str.split` on a comma with empty pieces kept, `str.strip` with no argument, `str.lower`, `str.isnumeric`, `int` on a run of ASCII digits, the order of two tuples, each on the domain's characters at CPython 3.14.8; the library's metadata allows Python 3.7 and later at 23.0.0 and 3.10 and later at 26.2.0 (`pyproject.toml` line 38 and line 36). Work that would establish it: A cited reading of that interpreter's source for these methods, or a model of them; for another interpreter release, the run repeated on it.
- Not established: The calls the method makes: this node has no parameter, so no replay shows a call it did not state, and that the surface takes no step outside the release beyond the builtins named and `io.BytesIO()` in the three constructors `ChunkedReader.__init__`, `EOFReader.__init__` and `Body.__init__`, whose answer no clause reads, is the reading of the cited lines alone. Work that would establish it: For a travelling run, the driver's listing of the calls made from the frames of `Request.set_body_reader` and `Message.set_body_reader`, held against the calls the cited lines make there: `super`, `Message.set_body_reader`, `str.split`, `str.strip`, `str.lower`, `Message.force_close`, `UnsupportedTransferCoding`, `InvalidHeader`, `ChunkedReader`, `Body`, `str`, `str.isnumeric`, `int`, `LengthReader`, `EOFReader` and `isinstance`, a name off that list being a call the statement does not state, and a parameter for it; `str.split` and `str.strip` are called inside the list comprehension at line 181 at 23.0.0 and 416 at 26.2.0, which CPython 3.14.8 runs in the frame of `Message.set_body_reader` itself; where the driver cannot list them, the listing by one profiler hook; for the tree's own program, the job's own account of what ran: the files the interpreter opened and the lines run.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
