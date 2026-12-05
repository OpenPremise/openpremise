# M-GO-KNOWNHOSTS-CHECK: a Lean model of the known_hosts callback of golang.org/x/crypto, for a key that is no certificate

File: `grammar/GoKnownhostsCheck.lean` (module `grammar.GoKnownhostsCheck`, namespace `Assure.GoKnownhostsCheck`,
no imports: core only). Library and release: `CITATION.json` (Go module `golang.org/x/crypto` at v0.58.0, its module
zip; the cited files are `golang.org/x/crypto@v0.58.0/ssh/knownhosts/knownhosts.go`, `ssh/certs.go`, `ssh/keys.go`
and `ssh/messages.go` under the same top directory). Proposed row: `ROWS.json`, one row for v0.58.0, alias
`P-LIB-GO-KNOWNHOSTS-CHECK-V0-58-0` (the release `v0.58.0` with its dots as hyphens, upper-cased).

Surface: the `ssh.HostKeyCallback` that `knownhosts.New` returns for one file, which is the method value
`(*ssh.CertChecker).CheckHostKey`, called with a hostname, a remote address and a key that is no
`*ssh.Certificate`, so that it hands on to `(*hostKeyDB).check`. Plain host patterns only: no hashed host, no
bracketed pattern, and every key an `ssh-ed25519` key.

## The statement

Lines are of `ssh/knownhosts/knownhosts.go` unless another file is named; every range is 1-based and inclusive and
is of v0.58.0. `CITATION.json` carries the same ranges, one entry per range.

0. The statement speaks of a call `cb(address, remote, key)` of the callback `cb` that `knownhosts.New(path)` returns with a nil error for one path, whose file is a list of lines, each ending in a line feed and holding, with one space between each two words, an optional marker word `@cert-authority` or `@revoked`, a host pattern field, the word `ssh-ed25519` and the standard base64 text of a key's 51 wire bytes, and nothing else; `cb` is the method value `CheckHostKey` of the `ssh.CertChecker` that `New` fills, whose fields `IsHostAuthority`, `IsRevoked` and `HostKeyFallback` hold, from the start of the call to its return, the method values `IsHostAuthority`, `IsRevoked` and `check` of the `*hostKeyDB` that `New` made and read the file into, and whose every other field holds the zero value of its type. `address` is a Go string; `remote` is a `*net.UnixAddr` that is not nil, whose field `Name` is the remote address's text and whose method `String` returns that field; `key` and every key `New` stores are of the type `ed25519PublicKey` that `ssh.ParsePublicKey` returns for wire bytes made of the 19-byte header (the length 11, the name `ssh-ed25519`, the length 32) and 32 further bytes, and whose method `Marshal` gives back those 51 bytes at each call the cited lines make of it, so `keyEq` and `plainKeyBlob` compare and give the wire bytes. From the start of the process to the return of `cb`, the names the cited lines read from their own package, from the Go standard library and from the language are bound as the release and the toolchain bind them. The standard-library functions the cited lines call are taken as the model's definitions of them say, and those are meant to be exact only on the statement's domain (that they are exact there is not established): each host pattern field is ASCII from 33 to 126 with no `[` and no `]`, is not empty, does not start with `@`, `|` or `#`, holds no part between commas that is `!` alone, and is at most 1024 bytes; `address` and the remote address's text are ASCII with no `[` and no `]`. The outcome is what `cb` returns: nil; a `*RevokedError`, by the line number and the key of its `Revoked`, as clause 3 gives them; a `*KeyError`, by its `Want` as clause 8 gives it and by its text; or an error of neither type, by its text alone. The text of the split's error is the text the method `Error` of the `*net.AddrError` that `net.SplitHostPort` returns gives when `fmt.Errorf` formats that error for `%v`, steps of the standard library taken as the model's definitions of them say. The remote address's text where the error's text is made is the text the method `String` of `remote` gives when `fmt.Errorf` formats `remote` for `%s`, a step of the standard library taken as the model's definitions of them say. The comparison of two keys' wire bytes is the call of `bytes.Equal` that `keyEq` makes on what the method `Marshal` of each key returns, a step of the standard library taken as the model's definitions of them say. The text of the key error is what the method `Error` of the returned `*KeyError` returns. The reading of the file's lines is the call of `os.Open` on the path by `New` and of `(*hostKeyDB).Read` on the file, which takes each line from the methods `Scan` and `Bytes` of a `bufio.Scanner` and trims it with `trimSpace`; `os.Open` and the scanner's two methods are steps of the standard library, `(*hostKeyDB).Read` and `trimSpace` are the release's own functions, and the model defines none of them. The standard base64 text is the text that `base64.StdEncoding.DecodeString`, called by the package function `parseLine`, decodes to the key's wire bytes, a step of the standard library that the model does not define. Clauses 1 and 3 to 8 stand in the order the call runs, each speaking only of a call that no earlier one of them has ended; clause 2 says what `New` stores, and clauses 9 to 12 when a line matches a host and a port. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (`ssh/certs.go` 358-363; 141-143, 217-217, 334-339, 359-359, 367-367, 401-418, 426-445, 558-560; `ssh/keys.go` 51-51, 78-108, 333-345, 793-793, 795-797, 799-814, 816-825; `ssh/messages.go` 607-620.)
1. Since `key` is no `*ssh.Certificate` and `New` sets `HostKeyFallback` to the method value `db.check`, `CheckHostKey` returns what `db.check(address, remote, key)` returns. (`ssh/certs.go` 359-363; 442-444.)
2. `New` reads the file's lines in order, counting them from 1, stores for an `@revoked` line its key and line number in the revoked map under the key's wire bytes, a later `@revoked` line with the same key replacing an earlier one, and appends every other line to the list of lines with its line number, its key, whether its marker is `@cert-authority`, and the matcher `newHostnameMatcher` makes from its host pattern field. (113-117, 127-139, 181-182, 184-191, 193-231, 233-270, 312-316, 401-418, 428-437, 558-560.)
3. When the revoked map holds an entry under the wire bytes of `key`, a `*RevokedError` is returned whose `Revoked` is that entry, with its line number and its key. (147-152, 342-344, 353-355.)
4. Otherwise, when `net.SplitHostPort` refuses `remote.String()`, an error is returned whose text is `knownhosts: SplitHostPort(`, the remote address's text, `): ` and the text of the split's error. (357-360.)
5. Otherwise, when `address` is not empty and `net.SplitHostPort` refuses it, an error is returned whose text is `knownhosts: SplitHostPort(`, `address`, `): ` and the text of the split's error. (363-368.)
6. Otherwise the host and port checked are the two parts `net.SplitHostPort` gives for `address` where it is not empty, and for the remote address's text where it is empty. (31-31, 362-373.)
7. `checkAddr` reads the stored lines in file order, `@cert-authority` lines among them, passes over each line that does not match the host and port checked, and returns nil at the first line that matches and whose key's wire bytes are those of `key`. (141-143, 379-395.)
8. Otherwise a `*KeyError` is returned whose `Want` lists, in file order, the line number and the key of every stored line that matches the host and port checked, and whose text is `knownhosts: key is unknown` when `Want` is empty and `knownhosts: key mismatch` otherwise. (326-339, 384-391, 397-397.)
9. A stored line matches a host and a port exactly when no negated part of its field matches them and some part that is not negated does, the parts being read in order and the first negated part that matches ending the reading as no match. (59-73, 123-125.)
10. A part matches a host and a port exactly when `wildcardMatch` holds of the part's host and the host, and the part's port is the port. (109-111.)
11. `wildcardMatch` holds of the empty pattern exactly for the empty text, never of a pattern that is not empty and the empty text, of a pattern that is one `*` for every text that is not empty, of a pattern `*` followed by more bytes for a text that is not empty exactly when the rest of the pattern holds of some suffix of the text that is not empty, and otherwise exactly when the pattern's first byte is `?` or the text's first byte and the rest of the pattern holds of the rest of the text. (78-107.)
12. `newHostnameMatcher` splits the field at every `,` with `strings.Split`, leaves out the empty parts, reads a first byte `!` as negation and drops it, and gives each part the host and port that `net.SplitHostPort` gives for what is left or, where the split fails, what is left as the host with the port `22`. (272-309.)

The cited files and their sha256 in the module zip (sha256 of the zip
`b0a45594cda20ddb4264d84aeff9b588b8570bf6a2833c51a0b821734a298d95`):

- `ssh/knownhosts/knownhosts.go` (560 lines): `be5cf474f045ed8d912daa50b69ddd46122f3ddfc5ee2a67bd7b560752f28357`
- `ssh/certs.go` (653 lines): `093b1448a7e8a17a5056e31e007bd10cda2e0a67a74b8548cede45068b4b1f2c`
- `ssh/keys.go` (1964 lines): `805c102eb987b391c6384fa3d4c31a025c7821e70a1a703d3d6443745881edb3`
- `ssh/messages.go` (893 lines): `fbeeb5fffa18f017609787d1ccf9d177c1d44f65ad784add5680e51000161c45`

### What was held against the cited lines

Each clause was read against the ranges that stand beside it above:

- Clause 0: `ssh/certs.go` 358-363; 141-143, 217-217, 334-339, 359-359, 367-367, 401-418, 426-445, 558-560; `ssh/keys.go` 51-51, 78-108, 333-345, 793-793, 795-797, 799-814, 816-825; `ssh/messages.go` 607-620.
- Clause 1: `ssh/certs.go` 359-363; 442-444.
- Clause 2: 113-117, 127-139, 181-182, 184-191, 193-231, 233-270, 312-316, 401-418, 428-437, 558-560.
- Clause 3: 147-152, 342-344, 353-355.
- Clause 4: 357-360.
- Clause 5: 363-368.
- Clause 6: 31-31, 362-373.
- Clause 7: 141-143, 379-395.
- Clause 8: 326-339, 384-391, 397-397.
- Clause 9: 59-73, 123-125.
- Clause 10: 109-111.
- Clause 11: 78-107.
- Clause 12: 272-309.

A reading of those lines that the clauses keep: `(*hostKeyDB).checkAddr` appends a matching line to `Want` before
it calls `keyEq`, so the line that accepts is appended too, but the call then returns nil and the error is not
seen; clause 8 speaks only of the error returned, where no matching line held the key.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from ssh/knownhosts/knownhosts.go 31-31, 59-73, 78-107, 109-111, 113-117, 123-125, 127-139, 141-143, 147-152, 181-182, 184-191, 193-231, 233-270, 272-309, 312-316, 326-339, 342-344, 353-355, 357-360, 362-373, 379-395, 397-397, 401-418, 426-445 and 558-560, ssh/certs.go 358-363, ssh/keys.go 51-51, 78-108, 333-345, 793-793, 795-797, 799-814 and 816-825 and ssh/messages.go 607-620 of the pinned v0.58.0 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call `cb(address, remote, key)` of the callback `cb` that `knownhosts.New(path)` returns with a nil error for one path," | condition, explicit: what the call is handed, the callback and the form of the file it was made from | knownhosts.go 426-445 is New |
| 1, last part | "`cb` is the method value `CheckHostKey` of the `ssh.CertChecker` that `New` fills," | shown, what New makes, fills and returns; that the three fields still hold those values from the start of the call to its return is a condition of the process | knownhosts.go 426-445 |
| 2, first part | "`address` is a Go string; `remote` is a `*net.UnixAddr` that is not nil," | condition, what the call is handed; that the method `String` of such a value returns its field is the standard library's own |  |
| 2, second part | "`key` and every key `New` stores are of the type `ed25519PublicKey` that `ssh.ParsePublicKey` returns for wire bytes made of the 19-byte header" | condition, what the call is handed, for `key`; for a stored key it follows from sentence 1's form of the file together with knownhosts.go 217-224 and keys.go 333-345, 78-108 and 799-814, given what the base64 decoder and the package's `Unmarshal` answer |  |
| 2, third part | "and whose method `Marshal` gives back those 51 bytes at each call the cited lines make of it," | condition, what an answer is: what the package's `Marshal` gives for the value built at keys.go 816-825 |  |
| 2, last part | "so `keyEq` and `plainKeyBlob` compare and give the wire bytes." | shown, for the calls the lines make; that what they compare and give are the wire bytes follows from those lines together with this sentence's condition on `Marshal` | knownhosts.go 141-143, 147-152 |
| 3 | "From the start of the process to the return of `cb`, the names the cited lines read from their own package," | condition, the process |  |
| 4, first part | "The standard-library functions the cited lines call are taken as the model's definitions of them say," | treatment |  |
| 4, last part | "and those are meant to be exact only on the statement's domain (that they are exact there is not established):" | condition, explicit: the domain, what the call is handed and what the file holds |  |
| 5 | "The outcome is what `cb` returns: nil; a `*RevokedError`," | definition |  |
| 6 | "The text of the split's error is the text the method `Error` of the `*net.AddrError` that `net.SplitHostPort` returns gives" | definition, the lines that make the text are knownhosts.go 357-360 and 363-368; the standard library's steps are taken as sentence 4 says |  |
| 7 | "The remote address's text where the error's text is made is the text the method `String` of `remote` gives" | definition, the line is knownhosts.go 359-359 |  |
| 8 | "The comparison of two keys' wire bytes is the call of `bytes.Equal` that `keyEq` makes" | definition, that `keyEq` makes that call is shown by knownhosts.go 141-143 |  |
| 9 | "The text of the key error is what the method `Error` of the returned `*KeyError` returns." | definition, the method is at knownhosts.go 334-339 |  |
| 10, first part | "The reading of the file's lines is the call of `os.Open` on the path by `New` and of `(*hostKeyDB).Read` on the file," | shown | knownhosts.go 426-437, 401-418, 558-560 |
| 10, last part | "`os.Open` and the scanner's two methods are steps of the standard library," | treatment |  |
| 11 | "The standard base64 text is the text that `base64.StdEncoding.DecodeString`, called by the package function `parseLine`," | definition, the call is at knownhosts.go 217-217 |  |
| 12 | "Clauses 1 and 3 to 8 stand in the order the call runs," | treatment |  |
| 13 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

Types: `Marker` (`none`, `certAuthority`, `revoked`), `Entry` (a line of the file: its marker, its host pattern
field's bytes and its key's wire bytes), and `Outcome` (`accepted`, `revoked line key`, `splitError text`,
`keyError want text`). Each of the three derives `Repr` and `DecidableEq`: the file holds 3 `deriving` clauses.

The standard-library definitions, each with its Not established item below: `splitOn` (`strings.Split` with a
one-byte separator: the item on the split at `,`), `splitHostPort` (`net.SplitHostPort` on text with no bracket:
the item on the split), `splitErrorText` (`fmt.Errorf` with the method `Error` of `*net.AddrError`: the item on the
error's text at a failed split). The equality of two lists of bytes stands in `keyEq`'s place (`bytes.Equal`: the
item on the comparison of wire bytes). `unknownText` and `mismatchText` are the two texts of `(*KeyError).Error`,
`defaultPort` the port `22` that `newHostnameMatcher` gives a part that does not split, and `ed25519Header` the
19-byte header of an `ssh-ed25519` key's wire form. Each is written by its bytes: for the texts, the ASCII code of
each character of the text its doc comment gives; for the header, the length 11 as four big-endian bytes, the
ASCII codes of `ssh-ed25519`, and the length 32 as four big-endian bytes.

The program, each function with the lines of the release it follows:

- `anySuffix`: the loop `for j := range str` of `wildcardMatch` (92-96).
- `wildcardMatch`: lines 78-107, on the pattern; the empty pattern (80-82), the empty text (83-85), the `*` alone
  and the `*` before more bytes through `anySuffix (wildcardMatch pat)` (87-98), and the step on `?` or an equal
  byte (100-105).
- `parsePart`: lines 279-301 of `newHostnameMatcher`, for one part (the `!` at 281-284, the split and the port `22`
  at 297-301); `partsLoop` and `parts`: lines 273-277 and 303-308 (the call of `strings.Split` at 274, the empty
  parts passed over at 275-277).
- `partMatch`: lines 109-111, `(*hostPattern).match`.
- `patternsLoop` and `patternsMatch`: lines 61-73, `hostPatterns.match` (and 123-125, `(*keyDBLine).match`).
- `revokedLoop` and `lastRevoked`: lines 233-247 of `(*hostKeyDB).parseLine` (the store under `plainKeyBlob` at
  239-246, a later store under the same key replacing the earlier) and 401-418 of `(*hostKeyDB).Read` (the count of
  lines from 1 at 404-406).
- `checkLoop` and `checkAddr`: lines 379-398, `(*hostKeyDB).checkAddr`, over the lines `(*hostKeyDB).parseLine`
  appends at 249-268; the `@revoked` lines, which are not appended, are passed over and counted.
- `check`: lines 352-374, `(*hostKeyDB).check`, in their order: the revoked test (353-355), the remote address's
  split (357-360), the hostname's test and split (363-371), and the call of `(*hostKeyDB).checkAddr` (373). The
  hand-on of clause 1 is the scope and has no step.

The Prop, `Checks`, is an inductive relation with one constructor per exit (clauses 2 and 3; 4; 5; 6 and 7; 6 and
8). It states the clauses through relations of its own: `Wild` (clause 11), `Negation`, `PartIs` and `PartsAre`
(clause 12), `Reading` (clauses 9 and 10, over the parts with the flag for a part already matched), `FieldMatches`
(clauses 9 and 12), `LastRev` (clause 2, which states the last revoked line without an accumulator), `Lines`
(clauses 7 and 8) and `Checked` (clause 6, the host and port given once by the two cases of the hostname): nine
relations. The part of the file that declares them and `Checks` names none of `anySuffix`, `wildcardMatch`,
`parsePart`, `partsLoop`, `parts`, `partMatch`, `patternsLoop`, `patternsMatch`, `revokedLoop`, `lastRevoked`,
`checkLoop`, `checkAddr` and `check`: 0 for each. Relation by relation:

- stated against a function of the program, by a lemma: `Wild` against `wildcardMatch` (`wild_iff`); `PartIs`
  against `parsePart` (`partIs_iff`); `PartsAre` against `partsLoop` (`partsAre_iff`); `Reading` against
  `patternsLoop` (`reading_iff`); `FieldMatches` against `patternsMatch` (`fieldMatches_iff`); `LastRev` against
  `lastRevoked` (`lastRevoked_iff`, with `revokedLoop_of_lastRev` against `revokedLoop`); `Lines` against
  `checkLoop` (`lines_iff`): 7 relations;
- stated against an expression and not a function of the program: `Negation`, by `negation_iff`, against the test
  of the first byte against `33` and the part with that byte dropped or kept: 1 relation;
- with neither a function nor a lemma: `Checked`, which `check_iff` takes apart by its two constructors: 1 relation.

This node has no parameter: there is no `Params`, no `Asks`, no `checkAsked` and no `checkAsked_sound` or
`checkAsked_total`, no `Agrees`, no `Covers` and no lookup, and the entry point `checkRun` is `some` of the program
on its plain data. `theorems` in `CITATION.json` leaves out `asked`, `asked_sound` and `asked_total`.

### The map from a call to the entry point's arguments

`db` is the file's lines in order, each its marker, its host pattern field's bytes and its key's wire bytes;
`address` is the hostname's bytes; `remote` is the bytes of the `Name` of the `*net.UnixAddr`; `key` is the remote
key's wire bytes.

### The map from the library's outcome to the entry point's

- nil: `some Outcome.accepted`.
- a `*knownhosts.RevokedError`: `some (Outcome.revoked n k)`, with `n` its `Revoked.Line` and `k` the bytes its
  `Revoked.Key.Marshal()` returns.
- a `*knownhosts.KeyError`: `some (Outcome.keyError w t)`, with `w` each member of `Want` in order as its `Line` and
  the bytes its `Key.Marshal()` returns, and `t` the bytes of the text its method `Error` returns.
- any other error: `some (Outcome.splitError t)`, with `t` the bytes of the text its method `Error` returns.
- a panic: no image.

### The functions the call reaches

The functions the cited lines call; the Not established item on the calls covers this list.
From the callback's frames: `(*CertChecker).CheckHostKey`, `(*hostKeyDB).check`, `plainKeyBlob`,
`(ed25519PublicKey).Marshal`, `(*net.UnixAddr).String`, `net.SplitHostPort`, `fmt.Errorf` with
`(*net.AddrError).Error`, `(*hostKeyDB).checkAddr`, `(*keyDBLine).match`, `hostPatterns.match`,
`(*hostPattern).match`, `wildcardMatch`, `keyEq` and `bytes.Equal`, with the release's own `Marshal`
(`ssh/messages.go`), which `(ed25519PublicKey).Marshal` calls at `ssh/keys.go` line 824. At the build: `New`,
`newHostKeyDB`, `os.Open`, `(*os.File).Close` (deferred at line 433), `(*hostKeyDB).Read`, `bufio.NewScanner`,
`(*bufio.Scanner).Scan`, `(*bufio.Scanner).Bytes` and `(*bufio.Scanner).Err` (lines 405, 407 and 417), `trimSpace`,
`bytes.Trim`, `(*hostKeyDB).parseLine`, the package function `parseLine`, `nextWord`, `bytes.IndexAny`,
`base64.StdEncoding.DecodeString`, `ssh.ParsePublicKey`, `parseString`, `binary.BigEndian.Uint32`
(`ssh/messages.go` line 611), `parsePubKey`, `parseED25519`, the release's own `Unmarshal` (`ssh/messages.go`),
which `parseED25519` calls at `ssh/keys.go` line 805, `(ed25519PublicKey).Type`, `plainKeyBlob` with
`(ed25519PublicKey).Marshal` for an `@revoked` line (line 240), `newHostnameMatcher` and `strings.Split`. The
lines of the release's `Marshal` and `Unmarshal` are not cited, so what those two call is not on this list.

### The Lean file, counted

Over `grammar/GoKnownhostsCheck.lean` (957 lines), its comments removed:

- The entry point `checkRun` reaches, through other definitions of the file and in the file's order, 20
  definitions: `splitOn`, `splitHostPort`, `splitErrorText`, `unknownText`, `mismatchText`, `defaultPort`,
  `anySuffix`, `wildcardMatch`, `parsePart`, `partsLoop`, `parts`, `partMatch`, `patternsLoop`, `patternsMatch`,
  `revokedLoop`, `lastRevoked`, `checkLoop`, `checkAddr`, `check` and `toEntry`.
- Of these, 7 call themselves, each on the tail of the list it matches: `splitOn` and `anySuffix` on the tail of
  the text, `wildcardMatch` on the tail of the pattern (directly, and as the function it hands to `anySuffix`),
  `partsLoop` and `patternsLoop` on the tail of the list of parts, and `revokedLoop` and `checkLoop` on the tail of
  the list of lines. The other 13 do not call themselves.
- The file holds 0 `partial`, 0 `termination_by`, 0 `decreasing_by` and 0 `let rec`.
- Proof lines that close a fact between literals. The rule: a proof line is listed where `decide`, `rfl`, `simp`,
  `omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in which no variable stands.
  A line whose goal or hypothesis holds a variable is not listed, though `simp` may decide a test between numerals on
  the way to closing it. The lines, each with what it closes and the theorem it stands in: 398, 408 and 409, `rfl`
  closing `42 = 42` against a hypothesis that the byte is no `*` (`wild_iff`); 426, `simp` closing that the empty
  list's first element is not `some 33` (`negation_iff`); 466, `rfl` closing `partsLoop [] = []` (`partsAre_iff`); 519,
  `rfl` closing `false = false` (`reading_iff`); 525, `rfl` closing `false = false` (`reading_iff`); 569, `rfl` closing
  `Option.none.or Option.none = Option.none`, one of the two goals `cases` leaves (`lastRevoked_iff`); 594 and 626,
  `rfl` closing `false = false` (`lines_iff`); 643, `rfl` closing `Outcome.accepted = Outcome.accepted`
  (`checkLoop_kind`); 682, `rfl` closing `[] = []` (`check_iff`); 759, `simp` closing `wildcardMatch [] [] = true ↔ []
  = []` (`wildcardMatch_nil`); 765, `simp` closing `wildcardMatch [42] [] = true ↔ [] ≠ []` (`wildcardMatch_star`);
  777, `rfl` closing the two texts' equality for the empty `Want`, one of the two goals `cases` leaves
  (`checkLoop_text`); 883, `rfl` closing `false = false` (`checkLoop_accepted_iff`); 905, `rfl` closing `Option.none =
  Option.none` inside angle brackets (`accepted_iff`); 946, `rfl` closing `false = false` (`patternsLoop_blocked`). 18
  lines, in 14 theorems. Of these theorems, `check_iff` is named in the theorems block of `CITATION.json`;
  `checkRun_sound`, the other theorem the block names, rests on none of the lines. `check_iff` rests on lines 682 (its
  own), 569 (`lastRevoked_iff`), 594 and 626 (`lines_iff`), 643 (`checkLoop_kind`), and, through `lines_iff`,
  `fieldMatches_iff`, `partsAre_iff`, `partIs_iff`, `reading_iff` and `partMatch_iff`, on 466 (`partsAre_iff`), 426
  (`negation_iff`), 519 and 525 (`reading_iff`) and 398, 408 and 409 (`wild_iff`): 12 lines. Of the theorems listed
  below and not in the block, `wildcardMatch_nil` rests on 759, `wildcardMatch_star` on 765, `keyError_text` on 777
  through `checkLoop_text`, `accepted_iff` on 905 and on 883 through `checkLoop_accepted_iff`, and `negation_blocks` on
  946 through `patternsLoop_blocked`; `address_preferred` and `revoked_wins` on none. Lines 350, 392 and 485 close that
  a cons is not the empty list by the lemma `List.cons_ne_nil` over variables, and line 665 that `some` is not `none`
  by `Option.some_ne_none` over a variable: no tactic of the rule closes them. Lines 421, 432 and 434 close the test of
  a first byte against `33` by `simp` over a goal that holds a variable; line 430 is a `simp only` that rewrites such a
  goal, which the `exact` of line 431 closes; and line 474 closes `q.isEmpty = false`, for a variable `q`, by `simp`
  from the hypothesis that `q` is not the empty list. Lines 785, 794, 796 and 799 refute an equation of two different
  `Outcome` constructors by `Outcome.noConfusion`. Lines 903 and 912 refute one inside a `simp only` over a goal with
  variables; and the `simp only` of line 843, of lines 916 to 917 and of line 921 refutes, over a goal with variables,
  an equation of `some` against `Option.none`. Line 908 refutes `some n = Option.none` by `cases`, a hypothesis that
  holds the variable `n`. None of these is listed. The list was made by a read of every proof line of the file by hand
  against the rule; no program of the tree makes it. Not established: that the list is whole. Work that would establish
  it: a listing by the checker itself, or a second read of the file against the rule.

## Theorems

No theorem is open: each of the nine names below is declared in the file, and each statement below is the file's
text.

The section that holds `address_preferred` and the theorems after it declares
`variable (db : List Entry) (address remote key : List Nat)`.

- `check_iff`:

  ```lean
  theorem check_iff (db : List Entry) (address remote key : List Nat) (o : Outcome) :
      check db address remote key = o ↔ Checks db address remote key o
  ```
- `checkRun_sound`:

  ```lean
  theorem checkRun_sound (db : List (Marker × List Nat × List Nat)) (address remote key : List Nat)
      (o : Outcome) (h : checkRun db address remote key = some o) :
      check (db.map toEntry) address remote key = o
  ```
- `address_preferred`:

  ```lean
  theorem address_preferred (r1 r2 : List Nat) (ha : address ≠ [])
      (h1 : splitHostPort r1 ≠ none) (h2 : splitHostPort r2 ≠ none) :
      check db address r1 key = check db address r2 key
  ```
- `wildcardMatch_nil`:

  ```lean
  theorem wildcardMatch_nil (p : List Nat) : wildcardMatch p [] = true ↔ p = []
  ```
- `wildcardMatch_star`:

  ```lean
  theorem wildcardMatch_star (s : List Nat) : wildcardMatch [42] s = true ↔ s ≠ []
  ```
- `keyError_text`:

  ```lean
  theorem keyError_text (want : List (Nat × List Nat)) (t : List Nat)
      (h : check db address remote key = Outcome.keyError want t) :
      t = (if want = [] then unknownText else mismatchText)
  ```
- `revoked_wins`:

  ```lean
  theorem revoked_wins (p : List Nat) (he : (⟨Marker.revoked, p, key⟩ : Entry) ∈ db) :
      ∃ n, check db address remote key = Outcome.revoked n key
  ```
- `accepted_iff`:

  ```lean
  theorem accepted_iff :
      check db address remote key = Outcome.accepted ↔
        (∀ e ∈ db, e.marker = Marker.revoked → e.key ≠ key) ∧ splitHostPort remote ≠ none ∧
        ∃ h p, (if address = [] then splitHostPort remote else splitHostPort address) = some (h, p) ∧
          ∃ e ∈ db, e.marker ≠ Marker.revoked ∧ patternsMatch e.pattern h p = true ∧ e.key = key
  ```
- `negation_blocks`:

  ```lean
  theorem negation_blocks (pattern host port : List Nat) (q : Bool × List Nat × List Nat)
      (hq : q ∈ parts pattern) (hn : q.1 = true) (hm : partMatch q host port = true) :
      patternsMatch pattern host port = false
  ```

The join `check_iff` carries no hypothesis on the input, so `inDomain` has no theorem of its own. Axioms, as the
Lean gate's report lists them for the file at this commit: `check_iff` uses `propext`, `Classical.choice` and `Quot.sound`; `revoked_wins` and `accepted_iff` use `propext` and `Quot.sound`; `checkRun_sound`, `address_preferred`, `keyError_text`, `wildcardMatch_nil`,
`wildcardMatch_star` and `negation_blocks` use `propext` alone.

## The domain

`inDomain`, with its doc comment: every line's pattern is in `patternForm` and every line's key and the remote key
are in `keyForm`; the hostname argument and the remote address's text are in `addrForm`. The markers are read by no
conjunct. Each conjunct has one Not established item below, in the domain's order (the host pattern fields, the
stored keys, the hostname argument, the remote address's text, the remote key), and one further item covers the
type restrictions, which have no conjunct.

Thresholds of the statement: a pattern `*` against the empty host and a host of one byte; `a*` against `a` and
`ab`; `*b` against `b` and `ab`; `?` against the empty host, one byte and two bytes; a pattern part with no port
against a port `22` and a port `2222`; a pattern part `h:22` and `h:2222` against the same host; the hostname
argument empty and of one byte; a text with no `:`, one `:` and two; `Want` empty and of one member; a host pattern
field of 1024 bytes. Bounds of the domain: a host pattern field of 1 byte and one of 1024 bytes; a field holding the
bytes 33 and 126; a hostname and a remote address's text holding the byte 127; a stored key and a remote key whose
32 further bytes hold the byte 255 and the byte 0. The node holds no case at this commit: 0 cases, and 0 on a bound.

## Not established

- Not established: The split: the model takes `net.SplitHostPort` to give, on text with no `[` and no `]`, the host before the one `:` and the port after it, the port possibly empty, and to fail where the text holds no `:` or more than one, as `splitHostPort` states; no release of the standard library is pinned here. Work that would establish it: A node for `net.SplitHostPort` with its source cited at the run's toolchain, brackets included.
- Not established: The error's text at a failed split: the model takes `fmt.Errorf` to write the text for `%s` and the text of the method `Error` for `%v`, the method `Error` of the `*net.AddrError` the split returns to give `address `, the text and `: ` before the reason where the text is not empty and the reason alone where it is empty, and the reason to be `too many colons in address` where the text holds a `:` and `missing port in address` where it holds none, as `splitErrorText` states, and the error's type to be the one `fmt.Errorf` gives with no `%w` verb; no release of the standard library is pinned here. Work that would establish it: A node for `net.SplitHostPort`'s errors and `(*net.AddrError).Error` with their source cited, and a cited reading of `fmt.Errorf`.
- Not established: The remote address's text: the model takes the method `String` of a `*net.UnixAddr` that is not nil to return its field `Name`; no release of the standard library is pinned here. Work that would establish it: A cited reading of `(*net.UnixAddr).String` at the run's toolchain.
- Not established: The split at `,`: the model takes `strings.Split` with a one-byte separator to give the parts between the separators in order, and one empty part for the empty text, as `splitOn` states; no release of the standard library is pinned here. Work that would establish it: A node for `strings.Split` with its source cited.
- Not established: The comparison of wire bytes: the model takes `bytes.Equal` to hold of two byte slices exactly when they have the same length and the same bytes, as the equality of the two lists of bytes states in `keyEq`'s place; no release of the standard library is pinned here. Work that would establish it: A node for `bytes.Equal` with its source cited at the run's toolchain.
- Not established: The key's wire bytes: that `ssh.ParsePublicKey`, through `parseString`, `parsePubKey` and `parseED25519` and the package's `Unmarshal`, returns for the header and 32 bytes an `ed25519PublicKey` whose `Marshal`, through the package's `Marshal`, gives back the same 51 bytes, so that `keyEq` is the equality of wire bytes and `plainKeyBlob` gives them; `Unmarshal` and `Marshal` of `ssh/messages.go` are not cited and not stated. Work that would establish it: A node for the wire form of an `ssh-ed25519` key, `Marshal` and `Unmarshal` cited, joined to this one.
- Not established: The file's reading: that `New`, for a file in the form clause 0 gives, stores each line's marker, host pattern field and key as the line's entry gives them and counts its lines from 1, through `os.Open`, the `bufio.Scanner`, `trimSpace`, `nextWord`, `base64.StdEncoding.DecodeString`, `ssh.ParsePublicKey` and the test of the key's type against the word before the key (`knownhosts: key type mismatch: found %q, want %q`, lines 226-228), none of which the model states; the model's input is the list of entries and not the file's text, and the file's content is set by the run from those entries and is not observed from any other writer. Work that would establish it: A node for `(*hostKeyDB).Read` and the package function `parseLine` over file text, with the scanner, the trim and the base64 decoding stated, joined to this one; and a recorded reading of files another program wrote.
- Not established: A host pattern field outside `patternForm`: the empty field, which a line cannot hold as a word, the line's next word being read as the field, so that the package function `parseLine` refuses the line with `knownhosts: missing key type pattern` at lines 210-213 and `New` fails; a byte below 33 or above 126, which a line written in clause 0's form cannot hold or whose handling by the scanner and the trim is not stated; a `[` or a `]`, so every bracketed pattern with a port, which on a line that is not `@revoked` `newHostnameMatcher` reads by the bracket rules of `net.SplitHostPort` at lines 291-295; a first byte `@`, which `parseLine` refuses at lines 203-205 with `knownhosts: unexpected marker: %q` so that `New` fails, whatever the line's marker; a first byte `|`, so every hashed host, which on a line that is not `@revoked` `newHashedHost` and `hashHost` read with HMAC-SHA1; a first byte `#`, which on a line with no marker makes `Read` pass over the line as a comment at lines 409-411; a part `!` alone, which on a line that is not `@revoked` `newHostnameMatcher` refuses at lines 286-288 with `knownhosts: negation without following hostname` so that `New` fails; the field of an `@revoked` line is read no further than the test of its first byte against `@`, `(*hostKeyDB).parseLine` returning at lines 239-247 before a matcher is made, and a first byte `#` after a marker is read as any other byte, so with these the domain leaves out lines the cited code reads without a refusal; and a field above 1024 bytes, the domain's bound on a field's length, which is not the limit on a line's length: `(*hostKeyDB).Read` sets no buffer on its `bufio.Scanner`, and the model takes that scanner's limit on a line's length to be `bufio.MaxScanTokenSize` bytes; no release of the standard library is pinned here. Work that would establish it: The hashed host as its own node, M-GO-KNOWNHOSTS-HASHED, with HMAC-SHA1 stated; the bracket rules of the split stated; `New`'s refusals as outcomes of a node whose surface is `New`; the domain widened to the fields an `@revoked` line and a line with a marker may hold; cases with longer fields.
- Not established: A stored key outside `keyForm`: every key type but `ssh-ed25519` and every certificate, whose wire form and whose `Marshal` the model does not state, and a list holding a number above 255, which is no byte string and which no file holds. Work that would establish it: The wire form of each key type stated, a node each; for a number above 255, none.
- Not established: A hostname argument outside `addrForm`: a byte above 127, where the outcome's text is no longer the same list as its code points, or a `[` or a `]`, so every bracketed IPv6 hostname. Work that would establish it: The bracket rules of `net.SplitHostPort` stated, and an outcome over bytes.
- Not established: A remote address's text outside `addrForm`: as the item before. Work that would establish it: The same.
- Not established: A remote key outside `keyForm`: every other key type, a list holding a number above 255, which is no byte string, and every `*ssh.Certificate`, which `CheckHostKey` does not hand to `HostKeyFallback` and checks through `IsHostAuthority`, `CheckCert` and `IsRevoked` with a clock. Work that would establish it: The certificate path as its own node, M-GO-KNOWNHOSTS-CERT, with its clock stated; the wire form of each key type for the plain path; for a number above 255, none.
- Not established: The input's type: more than one file given to `New`, a file with lines in another form (blank lines, comments, tabs, more than one space, a trailing carriage return, a comment after the key), a file `New` cannot open, a `remote` of another type (a `*net.TCPAddr`, whose method `String` the model does not define; a nil pointer of either type; or the nil interface, on which `(*hostKeyDB).check` calls `String`), a `remote` whose `Name` was changed after the call began, a key, the remote one or a stored one, whose bytes were changed in place after it was parsed (a key's type is a slice of bytes), a callback not made by `New`, and a `CertChecker` whose fields were changed after `New` returned: the model's input holds none of them. Work that would establish it: An input kind for each, and cases.
- Not established: The field `Filename` of each `KnownKey` in `Revoked` and in `Want`: it is the path given to `New`, which the run chooses, and the outcome does not carry it. Work that would establish it: An outcome that carries it, with a path the case gives.
- Not established: The text of a `*RevokedError`: its method `Error` returns `knownhosts: key is revoked` at lines 346-348 whatever its `Revoked` holds, and the outcome `revoked` does not carry that text. Work that would establish it: An outcome that carries it, read after the return as the text of a `*KeyError` is.
- Not established: The calls the surface makes: this node has no parameter and its replay can show none missing, but a Go driver cannot record the calls made from the callback's frame, so that it calls nothing beyond the functions NOTES.md lists is a reading of the cited lines alone. Work that would establish it: A call recorder for Go, or a node for each listed function joined to this one.
- Not established: Which exit returned a split error: clauses 4 and 5 give errors of one type whose texts are the same where `address` and the remote address's text are the same, so the outcome `splitError` stands for both exits and does not name the one taken. Work that would establish it: An outcome that names the exit, and a way to observe it at the library's surface.
- Not established: A build in which a name the cited lines read is bound otherwise than the release and the toolchain bind it (a replaced or vendored module, a changed standard library), and a process in which a variable of the release or of the standard library that those lines read was assigned after the program's start: the model is of the names as the release and the toolchain bind them. Work that would establish it: The run's record of every module by its zip's sha256 and the toolchain's own version line, compared with the release's `go.mod`.
- Not established: Any release of the package but v0.58.0: the statement is written from the lines of v0.58.0 alone. Work that would establish it: That release's own module zip pinned, its lines cited, and its own statement, in its own node.
- Not established: The Go language's own rules that the cited lines lean on: that a string is its bytes, that a map lookup of an absent key gives nil, that a later store under a key replaces the earlier, that ranging over a nil slice runs no step, and that a method value keeps its receiver, at the toolchain the run names. Work that would establish it: A cited reading of the language specification, or the run repeated on another toolchain.
- Not established: A field that holds many `*`, inside the domain's bound on a field's length: the model's `wildcardMatch` takes a number of steps that no kernel replay reaches, so no case shows agreement there. Work that would establish it: A bound on the count of `*` in the domain, with a case at the bound.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
