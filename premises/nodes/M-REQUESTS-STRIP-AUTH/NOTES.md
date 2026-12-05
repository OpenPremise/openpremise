# M-REQUESTS-STRIP-AUTH: a Lean model of requests' `should_strip_auth`

File: `grammar/RequestsStripAuth.lean` (module `grammar.RequestsStripAuth`, namespace `Assure.RequestsStripAuth`, no
imports: core only). Library and release: `CITATION.json` (PyPI `requests` 2.34.2, its sdist; the cited files are
`requests-2.34.2/src/requests/sessions.py`, `requests-2.34.2/src/requests/utils.py` and
`requests-2.34.2/src/requests/compat.py`). Proposed row: `ROWS.json`.

Surface: `requests.Session` and the method `should_strip_auth(old_url, new_url)` it inherits from
`SessionRedirectMixin` (class line 127; `Session` at line 395 is a subclass whose body defines no method of that
name), and the bool that method returns for the two URLs of a redirect: when it returns True, when it returns False,
and what leaves it otherwise. The node is of the returned bool. What the caller `rebuild_auth` does with that bool is
under the Not established item on the callers.

## The statement

Lines are of `src/requests/sessions.py` (sha256 `96fbb30bbbf06a59a5268d13b57885149756aa3f31695b5c15e41dd7bb2f67a6`,
920 lines) unless another file is named; `src/requests/utils.py` has sha256
`657fd02343b2586bbd138a4ec0f03ceeb7610c2712f96ac54f28a708bf7d079c` (1155 lines) and `src/requests/compat.py` sha256
`5d79ba289690b5015044341a1f7bc7d24134fc13a2db3efcf852515bf9aa18b4` (113 lines). The clause texts are those of
`CITATION.json`; the lines in brackets are its citations.

0. The statement speaks of a call `should_strip_auth(old_url, new_url)` on an instance of the class `Session` and of
   no subclass, as `requests.Session()` returns it, whose own dictionary holds what its constructor's own lines put
   there, the class and its base `SessionRedirectMixin` being as the release's own lines made them, so that
   `should_strip_auth` is the function the lines of `SessionRedirectMixin` define, in the module as imported, where
   `old_url` and `new_url` are each a str of class exactly str; the method's body reads nothing of the instance. The
   parse of a URL is the call `urlparse(url)` that the method's first two statements make, one for `old_url` and one
   for `new_url`, `urlparse` being the name the module `requests.sessions` binds from `requests.compat`, which binds
   it from the interpreter's `urllib.parse`. What the parse answers for each URL is taken as given: it raises, or it
   returns a result whose `scheme` is a str of class exactly str and whose `hostname` is a str of class exactly str or
   None, each of the two answering the same at every read of one result; and what a read of that result's `port`
   property answers is taken as given, at each place where the method reads it: None, an int of class exactly int and
   of zero or more, or a raise of `ValueError`. The statement speaks only of calls in which, where old_url and new_url
   are one text, the two parses give one answer: both raise, or both return results of one scheme and one hostname.
   Clauses 4 to 8 speak of a call in which every read of one URL's port gives one answer, on whichever result of that
   URL's parse and wherever it is read; a call in which two reads of one URL's port differ is outside the statement.
   The mapping of default ports is the module's mapping, which maps the scheme text http to 80 and https to 443 and
   holds nothing else, unchanged. Clauses 1 to 8 stand in the order of the first place at which each can end the call,
   and each of clauses 2 to 8 speaks only of a call that no earlier clause has ended. A port is read first in the
   special case's test where that test's earlier conditions reach the read, and else where the method computes whether
   the port changed; a read that raises ends the call at the first of those reads, so that a raise in the computation
   of whether the port changed comes after the special case's test has failed at a scheme or at the old port's value,
   and before the default-port test. Each sentence of this clause that says something is so of the call, of the
   process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is
   a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (23,
   48-49, 127, 154-184, 395 and 442-503; `utils.py` 85; `compat.py` 88-99.)
1. The first action is the parse of `old_url`, and an exception from it leaves the method unchanged, before
   `new_url` is parsed. (156.)
2. Otherwise the parse of `new_url` follows, and an exception from it leaves the method unchanged. (157.)
3. When the two results' `hostname` values differ, None against a str included, the method returns True, whatever
   the schemes and the ports are and whether a port read would raise. (158-159.)
4. Otherwise, when reading the old result's `port` raises `ValueError`, that exception leaves the method, whatever
   the new result's port is. (164-166 and 173.)
5. Otherwise, when reading the new result's `port` raises `ValueError`, that exception leaves the method. (164-168
   and 173.)
6. Otherwise, when the old scheme is `http` with port 80 or None and the new scheme is `https` with port 443 or None,
   the method returns False. (164-170.)
7. Otherwise, when the two schemes are equal and each port is None or the old scheme's default port from the
   module's mapping of default ports, the method returns False, so that for a scheme the mapping does not hold only
   two ports of None pass. (172-181; `utils.py` 85.)
8. Otherwise the method returns True when the two ports differ or the two schemes differ, and False when both are
   equal. (173-174 and 183-184.)

### What was held against the cited lines

Each clause was read against the lines its citations name, in the three files at the sha256 values above:

- Clause 0: line 23 (the import of `urlparse` from the package's `compat` module), lines 48-49 (the import of
  `DEFAULT_PORTS` from its `utils` module), line 127 (the class line of `SessionRedirectMixin`), lines 154-184
  (`should_strip_auth`, the one definition of that name in the file), line 395 (the class line of `Session`, a subclass
  of `SessionRedirectMixin` whose body defines no method of that name), lines 442-503 (the constructor of `Session`,
  which sets twelve attributes on the instance, none of that name); `utils.py` line 85 (`DEFAULT_PORTS`, which maps the
  scheme text http to 80 and https to 443 and holds nothing else); `compat.py` lines 88-99 (the import from
  `urllib.parse`, the name `urlparse` at line 96).
- Clause 1: line 156 (the parse of `old_url`).
- Clause 2: line 157 (the parse of `new_url`).
- Clause 3: lines 158-159 (the test of the two `hostname` values and the return of True).
- Clause 4: lines 164-166 (the special case's test through its read of the old result's `port`) and line 173 (the
  comparison of the two ports, the old one read first).
- Clause 5: lines 164-168 (the special case's test through its read of the new result's `port`) and line 173.
- Clause 6: lines 164-170 (the special case's whole test and its return of False).
- Clause 7: lines 172-181 (the two bools, the pair of default ports built from the old scheme with `DEFAULT_PORTS`,
  the default-port test and its return of False); `utils.py` line 85.
- Clause 8: lines 173-174 (the two bools `changed_port` and `changed_scheme`) and lines 183-184 (the last return).

Why the order of clauses 4 and 5 is right on the source: the old port is read at line 166 (scheme `http`) or else at
173, and in either path before any read of the new port (168 only after 166 has returned, and at 173 the left
operand first). So an old port read that raises always ends the call before the new port is read, whatever the new
port is, and a new port read that raises ends it only once the old one has returned.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from src/requests/sessions.py 21-24, 46-50, 125-128, 152-185, 393-396, 440-445, 500-504, src/requests/utils.py 84-86 and src/requests/compat.py 86-100 of the pinned 2.34.2 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call should_strip_auth(old_url, new_url) on an instance of the class Session and of no subclass," | condition, explicit, its process conditions included | sessions.py 154-184 name the method; 127-127 and 395-395 the classes |
| 1, last part | "the method's body reads nothing of the instance." | shown | sessions.py 154-184 |
| 2, first part | "The parse of a URL is the call urlparse(url) that the method's first two statements make," | definition, the two statements are sessions.py 156-156 and 157-157 |  |
| 2, second part | "urlparse being the name the module requests.sessions binds from requests.compat," | shown | sessions.py 23-23; compat.py 88-99 |
| 3, first part | "What the parse answers for each URL is taken as given:" | treatment |  |
| 3, second part | "it raises, or it returns a result whose scheme is a str of class exactly str" | condition, what an answer is, and that scheme and hostname answer the same at every read of one result |  |
| 3, third part | "and what a read of that result's port property answers is taken as given," | treatment |  |
| 3, fourth part | "None, an int of class exactly int and of zero or more, or a raise of ValueError." | condition, what an answer is |  |
| 4 | "The statement speaks only of calls in which, where old_url and new_url are one text, the two parses give one answer:" | condition, explicit |  |
| 5 | "Clauses 4 to 8 speak of a call in which every read of one URL's port gives one answer," | condition, explicit |  |
| 6 | "The mapping of default ports is the module's mapping," | condition, the process: that the mapping is unchanged at the call; what the module's own line makes it is shown by utils.py 85-85 |  |
| 7 | "Clauses 1 to 8 stand in the order of the first place at which each can end the call," | treatment |  |
| 8, first part | "A port is read first in the special case's test where that test's earlier conditions reach the read," | shown | sessions.py 164-170, 172-181 |
| 8, second part | "a read that raises ends the call at the first of those reads," | condition, the interpreter's own: an exception that no line catches leaves the method; that no line of the method catches one is shown by sessions.py 154-184 |  |
| 9 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- A URL, a scheme and a host name are `List Nat` (code points); a port is a `Nat`. `Port` (`absent`, `num n`,
  `invalid`), `Parsed` (scheme, host or none), `Parse` (`raised`, `ok`), `Side` (`old`, `new`) and `Outcome`
  (`parseRaised side`, `portRaised side`, `returned strip`), each deriving `Repr` and `DecidableEq`.
- `Port.read` (clause 0's port read: `none` where the read raises), `httpScheme` = [104, 116, 116, 112],
  `httpsScheme` = [104, 116, 116, 112, 115], and `defaultPort` (clause 7's mapping, `DEFAULT_PORTS`, as a
  function).
- The two parameters are the fields of `Params`: `parse : List Nat → Parse` (the parse with its `scheme` and
  `hostname` properties) and `port : List Nat → Port` (a read of the `port` property on the result of that URL's
  parse, keyed by the URL). `Asks` holds the same two as `Option`.
- The Prop, `StripsAuth P old new : Outcome → Prop`, is an inductive relation with one constructor per exit, in the
  statement's order, each carrying its own test and the passing of every earlier one: `oldParseRaised` (1),
  `newParseRaised` (2), `hostChanged` (3), `oldPortRaised` (4), `newPortRaised` (5), `special` (6), `defaults` (7)
  and `last` (8), whose outcome is `returned (decide (a ≠ b ∨ po.scheme ≠ pn.scheme))`. It is written over the two
  results' fields and the two port answers `P.port old` and `P.port new`, with two Props of its own for the tests of
  clauses 6 and 7, `SpecialCase` and `DefaultPorts`. It calls nothing of the program. The ten places at which the
  source can end the call map to the eight cases: the old port's raise at 166 or 173 is clause 4, the new port's at
  168 or 173 is clause 5.
- The program, `shouldStripAuth`, with `afterParse` (lines 158-184) and `afterSpecial`, which holds the lines after
  the special case (173-184), with Bool tests (`!=`, `==`, `||`, `&&`): the host test, then the special case's four
  tests with the old port read where line 166 reads it and the new one where line 168 reads it, then the two reads
  of line 173 (old, then new), the two bools, the default-port test and the last return. The program returns
  `portRaised` of a side at the first read that gives `none`.
- The asked program, `shouldStripAuthAsked`, with `afterParseAsked` and `afterSpecialAsked`, the same lines over port
  answers that may be absent: a port answer is read exactly where the program reads that port, and `none` there
  gives `none`. No port answer is read where clause 1, 2 or 3 ends the call, and the new port's answer is not read
  where the old port's read raises; `afterParseAsked_hostChanged_noPorts` and `afterParseAsked_oldRaised_noNewPort`
  state it for clause 3 and for the old port's raise.
- The entry point, `shouldStripAuthRun old new parse port`, is `shouldStripAuthAsked` on the two tables read by
  `ask` (the first row whose key equals the question; no row, `none`; no default). It takes each URL as its code
  points, the parse's table with answers in this model's `Parse` and the port's table with answers in this model's
  `Port`; it decodes nothing. It departs from plain data (lists of naturals, naturals, booleans, options, pairs and
  lists of them) in that the answers are this model's own small inductive kinds `Parse` (holding `Parsed`) and
  `Port`.
- `inDomain old new`: each URL at most 2048 code points and each code point below 1114112. No theorem of the file
  takes a hypothesis on `old` or `new` alone. The hypotheses that name them name a parameter's answer at them, the
  Prop at them or the asked program or the entry point on them, in `afterSpecial_spec`, `stripsAuth_unique`,
  `shouldStripAuthAsked_sound`, `shouldStripAuthRun_sound`, `host_change_strips`, `same_parse_keeps` and
  `downgrade_strips`. So the domain has no theorem of its own.
- The entry point reaches, through the definitions of this file and in the file's order, the types `Port`,
  `Parsed`, `Parse`, `Side`, `Asks` and `Outcome` and the definitions `Port.read`, `httpScheme`, `httpsScheme`,
  `defaultPort`, `afterSpecialAsked`, `afterParseAsked`, `shouldStripAuthAsked` and `ask`. Of these, `ask` calls
  itself on the tail of the list it matches; none of the others, and not the entry point itself, calls itself. The
  file holds no `partial`, no `termination_by`, no `decreasing_by` and no `let rec`.

The constants a tool recomputed are the code points of `http` and `https`, recomputed with `ord` on Python 3.14.8
(`Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`), the standard library alone: [104, 116, 116, 112] and
[104, 116, 116, 112, 115]; the file's other numbers (80, 443, 2048, 1114112) are written in it as they stand. The
Lean file holds no double quote character.

## Theorems (all in `Assure.RequestsStripAuth`, all closed)

With `variable (P : Params) (Q : Asks) (old new : List Nat)`:

- `shouldStripAuth_iff (o : Outcome) : shouldStripAuth P old new = o ↔ StripsAuth P old new o` (the join). Through
  `shouldStripAuth_spec : StripsAuth P old new (shouldStripAuth P old new)` and
  `stripsAuth_unique (o o' : Outcome) (h : StripsAuth P old new o) (h' : StripsAuth P old new o') : o = o'`.
- `shouldStripAuthAsked_sound (o : Outcome) (h : shouldStripAuthAsked Q old new = some o) (hA : Agrees Q P) :
  shouldStripAuth P old new = o`, through `afterParseAsked_sound` and `afterSpecialAsked_sound` (where the asked
  lines give `some o` on two port answers, the program's lines give `o` on every two ports that agree with them).
- `shouldStripAuthAsked_total : shouldStripAuthAsked P.asks old new = some (shouldStripAuth P old new)`, through
  `afterParseAsked_some (po pn : Parsed) (ro rn : Port) : afterParseAsked po pn (some ro) (some rn) = some
  (afterParse po pn ro rn)` and `afterSpecialAsked_some` (the same for lines 173-184).
- `afterParseAsked_hostChanged_noPorts (po pn : Parsed) (h : po.host ≠ pn.host) : afterParseAsked po pn none none =
  some (Outcome.returned true)`, and `afterParseAsked_oldRaised_noNewPort (po pn : Parsed) (h : po.host = pn.host) :
  afterParseAsked po pn (some Port.invalid) none = some (Outcome.portRaised Side.old)`: the asked program reads no
  port where clause 3 ends the call, and not the new port where the old one's read raises.
- `ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) : (k, a) ∈ t`.
- `shouldStripAuthRun_sound (parse : List (List Nat × Parse)) (port : List (List Nat × Port)) (o : Outcome) (h :
  shouldStripAuthRun old new parse port = some o) (hC : Covers parse port P) : shouldStripAuth P old new = o`.
- `shouldStripAuthRun_nil (port : List (List Nat × Port)) : shouldStripAuthRun old new [] port = none`.
- `host_change_strips (po pn : Parsed) (ho : P.parse old = Parse.ok po) (hn : P.parse new = Parse.ok pn) (h :
  po.host ≠ pn.host) : shouldStripAuth P old new = Outcome.returned true`.
- `keeps_iff : shouldStripAuth P old new = Outcome.returned false ↔ ∃ po pn a b, P.parse old = Parse.ok po ∧
  P.parse new = Parse.ok pn ∧ po.host = pn.host ∧ (P.port old).read = some a ∧ (P.port new).read = some b ∧
  ((po.scheme = httpScheme ∧ (a = some 80 ∨ a = none) ∧ pn.scheme = httpsScheme ∧ (b = some 443 ∨ b = none)) ∨
  (po.scheme = pn.scheme ∧ (a = defaultPort po.scheme ∨ a = none) ∧ (b = defaultPort po.scheme ∨ b = none)) ∨
  (po.scheme = pn.scheme ∧ a = b))`.
- `same_parse_keeps (po : Parsed) (ho : P.parse old = Parse.ok po) (hn : P.parse new = Parse.ok po) (hq : P.port new
  = P.port old) (hp : P.port old ≠ Port.invalid) : shouldStripAuth P old new = Outcome.returned false`.
- `downgrade_strips (po pn : Parsed) (ho : P.parse old = Parse.ok po) (hn : P.parse new = Parse.ok pn) (hh : po.host
  = pn.host) (hs : po.scheme = httpsScheme) (hs' : pn.scheme = httpScheme) (hpo : P.port old ≠ Port.invalid) (hpn :
  P.port new ≠ Port.invalid) : shouldStripAuth P old new = Outcome.returned true` (the stretch), with
  `https_ne_http : httpsScheme ≠ httpScheme`.
- Helpers: `portTest_eq`, `defaultTest_iff`, `defaultTest_false`, `lastTest_eq` (each Bool test of the program
  against its Prop), `afterSpecial_spec`.

In the names, `strips` stands for a returned True and `keeps` for a returned False; no theorem speaks of what a
caller then does. No open goal remains.

### Side facts about closed constants and literals

`https_ne_http` (line 652) is a side fact about two closed constants, `httpsScheme` and `httpScheme`, closed at
lines 653-654 by `unfold` and `simp`; the theorem that uses it is `downgrade_strips`, at lines 676 and 677. Neither
`https_ne_http` nor `downgrade_strips` is named in the theorems block of `CITATION.json`.

Other proof lines close a side fact about literals by `simp`, inside theorems over every input:

- that `false = true` fails, by `simp only [Bool.false_eq_true, ite_false]`: lines 219 (`afterSpecial_spec`), 237,
  268, 276, 280 and 288 (`shouldStripAuth_spec`) and 531 (`afterParseAsked_oldRaised_noNewPort`);
- that two constructors differ (`some` against `none` after `Port.read`, and in line 298 also two constructors of
  `Outcome` or of `Parse`), by `simp_all [Port.read]`: lines 203 and 209 (`afterSpecial_spec`), 245 and 259
  (`shouldStripAuth_spec`) and 298 (`stripsAuth_unique`);
- that `none` and `some n` differ, by `cases a <;> simp`: line 170 (`portTest_eq`).

None of `afterSpecial_spec`, `shouldStripAuth_spec`, `afterParseAsked_oldRaised_noNewPort`, `stripsAuth_unique` and
`portTest_eq` is named in the theorems block of `CITATION.json`; the join `shouldStripAuth_iff`, which is, uses
`shouldStripAuth_spec` and `stripsAuth_unique`. No proof line of the file uses the tactic `decide`.

The axioms of each theorem of the file, as the Lean gate (`ci/tools/lean_check.py`, Lean 4.35.0) reports them for
this file: `portTest_eq` [propext, Classical.choice, Quot.sound]; `defaultTest_iff` [propext, Quot.sound];
`defaultTest_false` [propext, Quot.sound]; `lastTest_eq` [propext, Quot.sound]; `afterSpecial_spec` [propext,
Classical.choice, Quot.sound]; `shouldStripAuth_spec` [propext, Classical.choice, Quot.sound]; `stripsAuth_unique`
[propext]; `shouldStripAuth_iff` [propext, Classical.choice, Quot.sound]; `afterSpecialAsked_sound` [propext];
`afterParseAsked_sound` [propext]; `shouldStripAuthAsked_sound` [propext]; `afterSpecialAsked_some` [none];
`afterParseAsked_some` [none]; `shouldStripAuthAsked_total` [none]; `afterParseAsked_hostChanged_noPorts` [propext,
Quot.sound]; `afterParseAsked_oldRaised_noNewPort` [propext, Quot.sound]; `ask_mem` [propext];
`shouldStripAuthRun_sound` [propext]; `shouldStripAuthRun_nil` [propext]; `host_change_strips` [propext,
Quot.sound]; `keeps_iff` [propext, Classical.choice, Quot.sound]; `same_parse_keeps` [propext, Classical.choice,
Quot.sound]; `https_ne_http` [propext]; `downgrade_strips` [propext, Classical.choice, Quot.sound]. Every one is
among `propext`, `Quot.sound` and `Classical.choice`.

## The map from the library to the model

Outcomes, by exact class and never by subclass, and where class does not decide, by what the exception is:

- `parseRaised s`: the very exception object the parse of side s's URL raised, the old one where both would (the
  old URL is parsed first, and its exception leaves before the new one is parsed).
- `portRaised s`: exactly `ValueError` raised by a read of the `port` property; its side is the result on which
  that property was read (the two results are distinct objects even where the URLs are equal, since each call of
  the parse builds its own result).
- `returned b`: the returned value, of class exactly `bool`; True is `true`, False is `false`.

A call to the entry point's arguments: each URL is the list of its code points. Each row of the parse's table has
as its key the code points of a URL the parse was called with, and as its answer `Parse.raised` where the call
raised, and else `Parse.ok` of the scheme's code points and the host name's code points, or `none` for None. Each
row of the port's table has as its key the code points of the URL whose parse returned the result the property was
read on, and as its answer `Port.absent` for None, `Port.num n` for the int n, which is zero or more, and
`Port.invalid` for a read that raised `ValueError`.

Both parameters are keyed tables read with `ask`, since the method asks each with two different keys: the parse with
its two arguments, the port read on the results of two URLs. Tables that answer every question the method asks hold
one parse row for each URL the method parsed and one port row for each URL whose result's port the method read, and
no port row where clause 1, 2 or 3 ends the call. The method reads no clock and no random source. The thresholds
are the two standard ports: 80 against the old port in clause 6 (line 166) and against each port in clause 7 under
`http` (lines 178 and 179), and 443 against the new port in clause 6 (line 168) and against each port in clause 7
under `https` (lines 178 and 179). The domain has four conjuncts, each a bound: the old URL and the new URL each of
at most 2048 code points, and each code point of the old URL and of the new URL below 1114112; on the bounds stand a
URL of exactly 2048 code points and a URL holding the code point 1114111. This folder holds no case list; the
conformance fields of `CITATION.json` are empty and `validated_releases` is empty.

## Not established

Each item is also in `CITATION.json`.

- Not established: the parse: that `urlparse` and the properties `scheme` and `hostname` give, for a URL, the scheme
  lowered to small letters and the host name lowered as the property lowers it or None, and for which URLs the parse
  itself raises; none of it is read from a cited line. The parse is called at lines 156 and 157 of
  `src/requests/sessions.py`; the name is the standard library's `urllib.parse.urlparse` (`src/requests/compat.py`
  lines 88-99, the name at line 96). Work that would establish it: a model of the standard library's
  `urllib.parse.urlsplit`, `urlparse` and the properties `scheme` and `hostname` at CPython 3.14.8, composed with
  this node by a theorem that puts its function in the parse's place.
- Not established: the port read: that the property `port` gives the port as the interpreter's own rules read it
  (None for an empty port after the colon; `ValueError` for a port that is not ASCII digits or lies outside 0 to
  65535); none of it is read from a cited line. The method reads it at lines 166, 168, 173, 178 and 179 of
  `src/requests/sessions.py`. Work that would establish it: a model of the property `port` of the standard library's
  parse result at CPython 3.14.8, composed with this node by a theorem that puts its function in the port read's
  place.
- Not established: that `scheme` and `hostname` each answer the same at every read of one result: the method reads
  the old result's `scheme` up to three times (lines 165, 174 and 175) and the new one's up to twice (lines 167 and
  174), and each `hostname` once (line 158), and the model takes one answer for each of the two properties of each
  result, as the recorder read them straight after the parse returned. The `port` property is no part of this item,
  and has the next one. Work that would establish it: recording each of those reads as its own row, as the port's
  are, or the same model of the properties, which are functions of the result's stored fields.
- Not established: an outside function that answers one question two ways: `urlparse`, which the method calls twice
  with one text where the two URLs are equal, and the `port` property, which the method reads on the old result up
  to three times (lines 166, 173 and 178) and on the new one up to twice (lines 168 and 173, or lines 173 and 179:
  line 168 is reached only with the old scheme `http` and the new scheme `https`, and line 179 only with equal
  schemes). Each call and each read is recorded as it happens, keyed by the URL; the model takes one answer of each
  of the two for each URL, and a case in which one URL's parse or one URL's port was answered two ways, at two
  calls, at two reads or on the two results of equal URLs, is void, stays in the list and is counted as void. Work
  that would establish it: the models of `urlparse` and of the `port` property that the first two items name, each
  with a theorem that its answer is a function of the URL's text.
- Not established: a `hostname` or `scheme` read that raises: the model's parse answer has no kind for it. Work that
  would establish it: an answer kind and an outcome for it, and cases.
- Not established: a `port` read that gives an int below zero: the model's `Port.num` holds a natural and the
  statement takes the port as None, an int of class exactly int and of zero or more, or a read that raises; no cited
  line bounds what the property gives, and a case whose recorded port is below zero is reported and is not counted
  as agreement. Work that would establish it: the statement, in the model of the `port` property, of the range it
  returns, or an answer kind for it and cases.
- Not established: a `port` read that raises an exception other than `ValueError`, or gives a value that is neither
  None nor an int of class exactly int: the statement takes a read as None, an int of class exactly int and of zero
  or more, or a raise of `ValueError`, the model's `Port` has no kind for another answer, and a case that records
  one is reported and is not counted as agreement. Work that would establish it: an answer kind and an outcome for
  it, and cases.
- Not established: the class and the text of the exception that leaves under clauses 1, 2, 4 and 5: the model says
  only which URL's parse or port read raised it. Work that would establish it: the classes and messages of the
  parse's model and of the `port` property's model, as data in those nodes and in this one.
- Not established: an `old_url` or `new_url` that is not a str of class exactly str: bytes, which the parse takes
  and under which the scheme is bytes, never equal to the text `http`, and the mapping's lookup misses; None or
  another object. The model's input type holds a list of code points. Work that would establish it: an input kind
  for each and cases.
- Not established: a process in which the name `urlparse` in `requests.sessions`, or the mapping of default ports,
  or the `port` property of the class of the result the parse returns, was replaced or changed after import, other
  than by the run's two recorders, which have their own item below; and a subclass or an instance that replaces the
  method. Work that would establish it: a scope clause and cases.
- Not established: the callers: `rebuild_auth` (`src/requests/sessions.py` lines 309-332) calls the method only
  where the request carries the credentials header `"Authorization"` it tests at line 324; what it does with the
  answer, at line 327 (the body of that test, lines 325-327), and its netrc step at lines 330-332 (`get_netrc_auth`,
  then `prepare_auth`), which reads nothing of the answer, are its own; `resolve_redirects` (lines 186-307) calls
  `rebuild_auth` at line 273. This statement says nothing of any of them, and nothing of the credentials header: it
  is of the returned bool. Work that would establish it: a node for `rebuild_auth`, with the netrc lookup and the
  header's preparation as its parameters, composed with this one.
- Not established: that the run observes the parse by putting a recorder in the place of the name `urlparse` in
  `requests.sessions`, and the port read by putting a recorder in the place of the `port` property on the class of
  the result the parse returns, no argument of the call carrying either, which changes nothing only if the method
  reads the parse by that name at each call and reaches each port read through that class's property. Work that
  would establish it: recording from the interpreter's own call events.
- Not established: the interpreter's own rules, which clauses 0 and 3 to 8 lean on and no cited line carries: that
  `!=` and `==` between two str values of class exactly str compare them code point by code point and a str against
  None is unequal, that `in` on a pair finds an int of class exactly int or None by equality, that `!=` between two
  ports compares them so, and that `or` of two bools gives a bool. The library's own metadata allows Python 3.10 and
  later (`pyproject.toml` line 17). Work that would establish it: a cited reading of the pinned interpreter's source
  for these types, or a model of them; for another interpreter release, the run repeated on it.
- Not established: a value of a subclass of str or of int in one of those places (a URL, a scheme, a host name, a
  port; a bool is of a subclass of int): the model's types cannot hold it, and a cited comparison would run its
  class's own method; a type restriction. Work that would establish it: an input kind for it and cases.
- Not established: an instance of a subclass of `Session`, or one whose own dictionary holds the name
  `should_strip_auth`, or one made while the class or its base `SessionRedirectMixin` is not as the release's own lines
  made it (the method assigned on one of them, deleted, or changed in place): clause 0 leaves it out. Work that would
  establish it: a scope clause and a statement for each.
- Not established: an old URL above 2048 code points: the theorems hold at every length, and the bound is where
  agreement with the library is claimed. Work that would establish it: a run and a kernel replay with longer URLs.
- Not established: a new URL above 2048 code points: the theorems hold at every length, and the bound is where
  agreement with the library is claimed, as for the old URL. Work that would establish it: a run and a kernel replay
  with longer URLs.
- Not established: an old URL holding a code point of 1114112 or more: the interpreter's str holds no such code
  point, so no URL that clause 0 speaks of holds one. Work that would establish it: none for a str; the model's
  input type is wider than the library's.
- Not established: a new URL holding a code point of 1114112 or more: as for the old URL. Work that would establish
  it: none for a str.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited
  source with a proof against it, or a drawn case set of a stated size.
