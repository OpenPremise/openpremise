# M-EXPRESS-REQ-PROTOCOL: a Lean model of express `req.protocol` under a trust proxy function

The getter `protocol` that `defineGetter` puts on express's request prototype (`req.protocol`, `lib/request.js`),
at express 5.2.1, read on a request made from an application's `app.request` after the caller set `trust proxy` to a
function of their own. Lean file: `grammar/ExpressReqProtocol.lean`, namespace `Assure.ExpressReqProtocol`, importing
nothing. Release artefact: the npm registry tarball `express-5.2.1.tgz`, sha256
`1773a16c02b4422653479b9c4d211268f7022bdac0d817b5698535bb485dd005`; every cited file is named below its one top
directory `package/`. Cited files (sha256 of each file's bytes, lines counted on the line feed):

| File | sha256 | Lines |
| --- | --- | --- |
| `package/lib/request.js` | `c6915039cdb51527eb70c14f13a8a481e87500bdcb187e9895645c002417b887` | 514 |
| `package/lib/application.js` | `93933d053fb70337594e0826536acfe0e9787007e199878dbd357b99f026e5c7` | 631 |
| `package/lib/utils.js` | `4bd3bf9c911e086d1911954708de7a6c384ed924360e3fd1d4a43c98bd68b112` | 271 |
| `package/lib/express.js` | `4f35e8273a5e78c35e778d14e4a8c80a81ca3e1fc8047dc87d2077b860404572` | 81 |
| `package/index.js` | `4d2f5afc192178c5b0dc418d2da5826d52a8b6998771b011aede7fdba9118140` | 11 |

`package/package.json` (sha256 `2980b885bad92f757a2d44674e905cf875867d5685111d8ab8f285635b11367d`, 99 lines) is
read by the Not established item on the runtime's rules (`engines` at 82-84) and by a conformance run (its
`dependencies` at 34-63); no clause is written from it or cites it.

## The statement

A string is taken by its UTF-16 code units. The clause texts are those of CITATION.json; the cited line ranges, of
`lib/request.js` where no file is named, are given beside each.

- **C0** (scope). The statement speaks of a read of the property `protocol` on an object `r` made as
  `Object.create(app.request)`, where `app` is what the package's export returns when called with no argument and the
  caller has called `app.set('trust proxy', f)` with a function `f`, nothing has written the setting `trust proxy` or
  `trust proxy fn` since that call, and the caller has not mounted `app` on another application. `app.request` is as
  the line that makes it left it: its prototype is the request prototype of `lib/request.js`, and its one own property
  is the data property `app`, which holds `app`; and `app.settings` is the object the application's own lines made,
  which has no prototype, written by those lines alone. The own properties of `r` are exactly two data properties,
  `socket` and `headers`, each holding an object. The getter's one read of `encrypted` on that `socket` gives `true`,
  `false` or undefined, and its one read of `remoteAddress` gives a string or undefined; the one read of
  `x-forwarded-proto` that `req.get` makes on that `headers` gives a string or undefined; none of the three reads
  raises. `f` returns `true` or `false` and does not throw. From the start of the read to its return `r`,
  `app.request`, `app.settings` and the two settings are as this clause says; code that runs in that time and changes
  one of them, `f` or an accessor of `socket` or of `headers` included, is left out, whatever it changes. What `f`
  answers is taken as given. From the loading of the package to the return of the read, the getter, `req.get`,
  `app.get`, `app.set`, `compileTrust` and the string methods `toLowerCase`, `indexOf`, `substring` and `trim` are the
  ones the release's lines and the runtime define, replaced by nobody. A string, here and in every clause, is a
  primitive string, taken by its UTF-16 code units. Clauses 1 to 6 stand in the order the getter runs, each of clauses
  4 to 6 speaking only of a read that clause 3 has not ended, and clause 7 says what the trim of clauses 5 and 6
  removes. Each sentence of this clause that says something is so of the read, of the process the read is made in, or
  of an answer the read is given, and that the cited lines do not themselves show, is a condition: the statement
  speaks only of reads of which each is so, and says nothing of any other read. Cited: 30, 37, 63-83, 284-302 and
  508-514; `lib/express.js` 20, 27 and 36-56; `index.js` 11; `lib/application.js` 64, 351-355, 360, 370-371 and
  471-476; `lib/utils.js` 194-195.
- **C1**. The getter's fallback value, proto, is `'https'` when `this.socket.encrypted` is truthy and `'http'`
  otherwise. Cited: 285-287.
- **C2**. The trust function is the setting `trust proxy fn` that `this.app.get('trust proxy fn')` returns, which is
  `f` itself, because `app.set('trust proxy', f)` stores `compileTrust(f)` and `compileTrust` returns a function
  argument unchanged. Cited: 288; `lib/application.js` 351-355, 360, 370-371 and 471-476; `lib/utils.js` 194-195.
- **C3**. The trust function is called once, as `trust(this.socket.remoteAddress, 0)`, before any header is read, and
  when its answer is falsy the getter returns proto, whatever the `X-Forwarded-Proto` header holds. Cited: 290-292.
- **C4**. Otherwise the working value is `this.get('X-Forwarded-Proto')`, which `req.get` lower-cases to the key
  `x-forwarded-proto` and reads from `this.headers`, and proto when that value is absent or the empty string.
  Cited: 296; 63-83.
- **C5**. When the working value holds a comma, whose first index `header.indexOf(',')` gives, the getter returns
  `header.substring(0, index).trim()`, the part before that first comma trimmed as clause 7 says, so that a value
  that starts with a comma gives the empty string. Cited: 297 and 299-300.
- **C6**. Otherwise the getter returns `header.trim()`, the whole working value trimmed as clause 7 says, so that a
  value of white space alone gives the empty string. Cited: 297, 299 and 301.
- **C7**. The runtime's `trim` removes from both ends every code unit among U+0009 to U+000D, U+0020, U+00A0,
  U+1680, U+2000 to U+200A, U+2028, U+2029, U+202F, U+205F, U+3000 and U+FEFF, which are ECMA-262's WhiteSpace and
  LineTerminator, and keeps every other code unit, a lone surrogate included. Cited: 300-301.

### Where the statement differs from the draft it started from

Each clause was read against the cited bytes of the 5.2.1 tarball; the source agrees with every clause of the draft,
so no behaviour was changed. Two changes of form only: the line ranges that ended each draft clause are moved out of
the clause texts into the citations (clause texts hold no line number and no file name), and the draft's preamble
sentence, that a string is taken by its UTF-16 code units, is carried into C0, so that the statement's text says it.

`req.get` is the library's own function and is stated by clause 4 (its two `TypeError` refusals of a name, at
65-71, are never reached by the getter's constant name); it is not a parameter. `compileTrust` is stated only for a
function argument (`lib/utils.js` 194-195): its other branches are a Not established item below.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the read, of the process the read is made in, or of an answer the read is given, which no cited line shows; by the clause's last sentence the statement speaks only of reads of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the read is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the read runs them is shown by the clauses' own cited lines together. The lines were read from lib/request.js 28-38, 61-84, 282-303, 506-514, lib/express.js 18-57, lib/application.js 57-66, 349-372, 469-477 and lib/utils.js 192-196 of the pinned 5.2.1 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a read of the property `protocol` on an object `r` made as `Object.create(app.request)`," | condition, explicit | request.js 284-302 name the getter; express.js 27-27 and 36-56 the export |
| 2, first part | "`app.request` is as the line that makes it left it:" | condition, the process |  |
| 2, second part | "its prototype is the request prototype of `lib/request.js`, and its one own property is the data property `app`," | shown | express.js 20-20, 36-56; request.js 30-30, 37-37 |
| 2, third part | "and `app.settings` is the object the application's own lines made, which has no prototype," | shown | application.js 64-64 |
| 2, fourth part | "written by those lines alone." | condition, the process |  |
| 3 | "The own properties of `r` are exactly two data properties, `socket` and `headers`," | condition, what the read is handed |  |
| 4 | "The getter's one read of `encrypted` on that `socket` gives `true`, `false` or undefined," | condition, what the caller's objects give; that the getter and `req.get` make each read once is shown by request.js 284-302 and 63-83 |  |
| 5 | "`f` returns `true` or `false` and does not throw." | condition, what the caller's function answers |  |
| 6, first part | "From the start of the read to its return `r`, `app.request`, `app.settings` and the two settings are as this clause says;" | condition, the process |  |
| 6, second part | "code that runs in that time and changes one of them," | condition, explicit |  |
| 7 | "What `f` answers is taken as given." | treatment |  |
| 8 | "From the loading of the package to the return of the read, the getter, `req.get`, `app.get`, `app.set`, `compileTrust`" | condition, the process |  |
| 9 | "A string, here and in every clause, is a primitive string," | definition |  |
| 10 | "Clauses 1 to 6 stand in the order the getter runs," | treatment |  |
| 11 | "Each sentence of this clause that says something is so of the read," | treatment |  |

## The model

- `httpsUnits`, `httpUnits`, `comma`, `jsSpace`: data, the code units of `https`, `http`, the comma, and the set of
  clause 7.
- `Params` (one field, `trust : Option (List Nat) → Nat → Bool`, the truth value of the trust function's answer for
  the remote address, `none` where it is absent, and the hop index) and `Asks` (the same with `Option Bool`).
- `Outcome`: one constructor, `returned (s : List Nat)`, the string the getter returns.
- `Trimmed s t` (clause 7, a relation, written from the clause): `s = a ++ t ++ b`, every code unit of `a` and `b` in
  `jsSpace`, and neither the first nor the last code unit of `t`, where it has one, in `jsSpace`.
- `Working proto xfp h` (clause 4): `xfp = some s` with `s ≠ []` and `h = s`, or `xfp` is `none` or `some []` and
  `h = proto`.
- `Protocol P enc addr xfp : Outcome → Prop`, an inductive with one constructor per exit, each carrying that exit's
  own test and the passing of every earlier test: `untrusted` (C1, C2, C3: the answer at `addr` and 0 is false, the
  outcome is proto), `beforeComma` (C1 to C5, C7: the answer is true, the working value is
  `pre ++ comma :: post` with `comma ∉ pre`, the outcome is `pre` trimmed), `whole` (C1 to C4, C6, C7: the answer is
  true, `comma ∉ h`, the outcome is `h` trimmed). It calls none of the program's functions.
- `protocol`: the program, from lines 285-301 in their order: proto from the flag; one match on `P.trust addr 0`;
  the working value `headerOr proto xfp`; the first-comma search `splitComma` (structural recursion on the list); the
  trim `trimUnits` (a `List.dropWhile` of the list, then of its reverse, reversed back).
- `protocolAsked`, `Agrees`, `Params.asks`, `ask`, `protocolRun`, `Covers`: as the interface for the conformance run
  requires; `protocolAsked` reads `Q.trust addr 0` once and first, before the header (clause 3), and is `none` where
  that answer is absent.
- `inDomain`: the domain, below.

The entry point `protocolRun` reaches eleven definitions (`def`) of this file: the four constants `httpsUnits`,
`httpUnits`, `comma` and `jsSpace`, and `isJsSpace`, `trimUnits`, `splitComma`, `headerOr`, `protocol`,
`protocolAsked` and `ask`. Two of them call themselves, each on the tail of its list: `splitComma` and `ask`. The
other nine, and `protocolRun` itself, do not call themselves; `headerOr` is a match with three arms. The file holds
no `partial`, no `termination_by` and no `decreasing_by`. The entry point also reaches definitions of Lean's core
library, among them `List.dropWhile`, `List.reverse`, `List.contains` and `Option.map`; how the core library defines
them is not shown here. The file needs no double quote anywhere: every text is its list of code units.

Helpers in the file, not among the names the acceptance is read by: `isJsSpace`, `isJsSpace_iff`,
`dropWhile_append_all`, `dropWhile_cons_false`, `dropWhile_head_false`, `mem_dropWhile`, `mem_takeWhile`,
`take_drop`, `mem_trimUnits`, `trimUnits_of_trimmed` (the program's trim gives exactly the trimmed text of the
relation), `trimmed_trimUnits`, `splitComma_some`, `splitComma_none`, `splitComma_of_split` (the program's comma
search finds exactly the first comma), `splitComma_of_free`, `working_headerOr`, `headerOr_of_working`,
`protocol_const` (the program on the parameters that answer `b` everywhere equals the program on any `P` whose answer
at `addr` and 0 is `b`), `ask_mem`.

## Outcomes as the caller of the real function observes them

- The getter's returned string, read by its UTF-16 code units, is `Outcome.returned` of those code units.
- A raise has no constructor: a case inside the domain that raises is no agreement.

From a case to the entry point's arguments: `encrypted` absent or false is `false`, and true is `true`;
`remoteAddress` absent is `none`, and a string is `some` of its code units; the member `x-forwarded-proto` absent is
`none`, and a string is `some` of its code units, the empty string being `some []`; the table `trust` is built from
the stand-in's log, or in the class of observed answers from the watcher's log, one row per logged call, keyed by the
pair of the first argument as recorded (`none` where it was undefined, else its code units) and the second argument,
answered by the answer given. The case's `other_headers` and `trusted_address` have no argument.

The entry point `protocolRun (enc : Bool) (addr xfp : Option (List Nat)) (trust : List ((Option (List Nat) × Nat) ×
Bool))` takes naturals, Booleans, options, pairs and lists of them and decodes nothing; its one table is keyed by a
pair (an option of a list of naturals, and a natural). It reads the table with `ask` (the first row whose key equals the question; no
row, `none`; no default).

## Theorems (each over every input it names; axioms at most propext and Quot.sound)

With `variable (P : Params) (Q : Asks) (enc : Bool) (addr xfp : Option (List Nat))`:

```lean
theorem protocol_iff (o : Outcome) :
    protocol P enc addr xfp = o ↔ Protocol P enc addr xfp o

theorem protocolAsked_sound (o : Outcome) (h : protocolAsked Q enc addr xfp = some o)
    (hA : Agrees Q P) : protocol P enc addr xfp = o

theorem protocolAsked_total :
    protocolAsked P.asks enc addr xfp = some (protocol P enc addr xfp)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem protocolRun_sound (trust : List ((Option (List Nat) × Nat) × Bool)) (o : Outcome)
    (h : protocolRun enc addr xfp trust = some o) (hC : Covers trust P) :
    protocol P enc addr xfp = o

theorem protocolRun_none : protocolRun enc addr xfp [] = none

theorem untrusted_ignores_header (h : P.trust addr 0 = false) :
    protocol P enc addr xfp = Outcome.returned (if enc then httpsUnits else httpUnits)

theorem empty_header (h : xfp = none ∨ xfp = some []) :
    protocol P enc addr xfp = Outcome.returned (if enc then httpsUnits else httpUnits)

theorem trusted_header_overrides_socket (h : P.trust addr 0 = true) (s : List Nat) (hs : s ≠ []) :
    protocol P true addr (some s) = protocol P false addr (some s)

theorem result_comma_free (r : List Nat) (h : protocol P enc addr xfp = Outcome.returned r) :
    comma ∉ r
```

All of them close, the stretch `result_comma_free` included; there is no open goal. The join carries no hypothesis
on the input. `protocolRun_none` carries clause 3's order on the entry point: with no row for the trust function
there is no outcome, whatever the header holds. Two proofs close steps by `simp` with closed constants handed to
it to unfold: `empty_header`, in its case of a true answer, where the fallback `httpsUnits` or `httpUnits` is
searched for `comma` by `splitComma` and trimmed by `trimUnits` against `jsSpace` (Lean lines 429-430); and
`result_comma_free`, in its side condition that `comma` is not a code unit of `httpsUnits` or of `httpUnits` (lines
441-442). No other `simp` or `unfold` of the file is handed one of those four constants; other proof lines name
them only inside a term or a hypothesis's type. How many steps of evaluation each of the two holds once elaborated
is not shown here. Each theorem's statement quantifies over every input it names; the file has no `example`.

## Parameters (each a Not established item below)

- `trust`: the caller's trust function, the setting `trust proxy fn`, called as `trust(this.socket.remoteAddress, 0)`
  (`lib/request.js` line 290); the model takes the truth value of its answer. The model of `compileTrust` stops at a
  function argument (`lib/utils.js` 194-195); `lib/utils.js` 196-213 (the constant function for `true`, the hop
  count for a number, the split of a string, and the hand-off to the `proxy-addr` package's `compile`) and the
  application's default `this.set('trust proxy', false)` (`lib/application.js` line 99) are named by the first item
  below, and no clause is written from them.

## The domain

`inDomain` (named as `theorems.domain` in CITATION.json) reads the input alone. No theorem takes it as a
hypothesis. The socket's flag is an argument the domain excludes nothing by. The trust table is an observation and
the domain does not read it.

| Conjunct | What it keeps | Its item |
| --- | --- | --- |
| `decide (s.length ≤ 256)` on `addr = some s` | the remote address is at most 256 code units | a `remoteAddress` above 256 code units |
| `s.all (fun c => decide (c ≤ 65535))` on `addr = some s` | every code unit of the address is below 65536 | a code unit above 65535 in a `remoteAddress` |
| `decide (s.length ≤ 8192)` on `xfp = some s` | the forwarded value is at most 8192 code units | an `X-Forwarded-Proto` value above 8192 code units |
| `s.all (fun c => decide (c ≤ 65535))` on `xfp = some s` | every code unit of the value is below 65536 | a code unit above 65535 in an `X-Forwarded-Proto` value |

Inputs the real getter accepts and the Lean types cannot hold have items with no conjunct: a trust answer that is not
a Boolean, an `encrypted` that is neither a Boolean nor absent, a `remoteAddress` that is neither a string nor
absent, and a header member that is not a string.

The surface's thresholds, which a case list straddles: the trust answer, false against true; the working value,
absent or empty against non-empty, with a value of one space on the non-empty side; the first comma, absent against
present, at index 0 and at the end; a code unit at either end, inside the set of clause 7 against outside it; and the
domain's bounds, each with a case sitting on it (a `remoteAddress` of 256 code units, a value of 8192 code units, and
the code unit U+FFFF in each: four cases on the bounds).

## Constants and the tool that produced them

`httpsUnits`, `httpUnits` and `comma` were recomputed with `ord` of CPython's standard library, and `jsSpace` with
`unicodedata` (the code points of category Zs at Unicode 16.0.0, together with U+0009, U+000B, U+000C, U+FEFF and
the line terminators U+000A, U+000D, U+2028, U+2029), under the interpreter whose version line is
`Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`. Each value equals the one the file holds. No table in
the file is transcribed by hand from a data file of the release.

## Conformance

Not run: the case list, the run and its record are later commits by another author. Every `conformance` field in
CITATION.json is empty and `validated_releases` is `[]`.

## Not established

- Not established: The trust function (the parameter `trust`): the statement holds for every function the caller gives to `app.set('trust proxy', f)` and says nothing of the two functions `compileTrust` writes itself, for `true` and for a number (`lib/utils.js` 197-205), nor of those it makes from any other value, a string, a list and the application's default `false` among them (`this.set('trust proxy', false)`, `lib/application.js` line 99), each of which is what the `proxy-addr` package's `compile` returns (`lib/utils.js` 207-213). Work that would establish it: A node for the remaining branches of `compileTrust`, and a node of `proxy-addr`'s `compile` at the release the run loads, each composed with this one by a theorem that puts its function in this parameter's place.
- Not established: That an answer the run sets is one a real trust function gives: in every case of classes 1 to 7 and of the domain's bounds the answer is set by the case through a stand-in; only in the class of observed answers is it observed, from a function of its two arguments that the case hands in as a caller would, under a watcher that only records; none is observed from a function the library made, and no case observes a caller's function whose answer is not determined by its two arguments. Beside the count of agreeing cases the record gives the count of cases in which a set answer was read. Work that would establish it: The two nodes of the item above, whose functions are of their arguments and can be recorded; for a caller's function that reads something beside its two arguments, a class of cases that hands one in under the watcher, with a ruling on how its rows are keyed.
- Not established: A trust answer that is neither `true` nor `false`: the getter reads only its truth value, and the model's answer type holds a Boolean. Work that would establish it: An input kind for the answer with the runtime's truth test stated, and cases.
- Not established: A trust function that throws, and a setting `trust proxy fn` that is not a function: the getter's call `trust(this.socket.remoteAddress, 0)` then raises, and the model has no outcome for a raise. Work that would establish it: An outcome for the raise and cases.
- Not established: A socket whose `encrypted` is neither `true`, `false` nor absent: the getter reads only its truth value, and the model's flag is a Boolean. Work that would establish it: An input kind for it with the runtime's truth test stated, and cases.
- Not established: A `remoteAddress` that is neither a string nor absent (null, a number, an object): the getter hands it to the trust function unread, and the model's key type holds a string or nothing. Work that would establish it: An input kind for it and cases.
- Not established: A header member `x-forwarded-proto` that is not a string (a list or another object a caller put in `headers`): `indexOf`, `substring` and `trim` are then that value's own or missing. Work that would establish it: An input kind for it and cases.
- Not established: What the runtime's HTTP parser puts in `headers`: how it joins a repeated `X-Forwarded-Proto` line, what it strips from a value and what it refuses; the statement starts from the `headers` object as given. Work that would establish it: A model of the runtime's header parse at the release the run names, or cases through a real server on a loopback socket.
- Not established: A request whose prototype `app.handle` set (`lib/application.js` 152-170) rather than `Object.create`, and a request with no own `socket` or `headers`, which then reads them through `http.IncomingMessage.prototype`. Work that would establish it: A node of `app.handle`, and a scope clause and cases for the inherited properties.
- Not established: A mounted application: the handler `onmount` of its `mount` event (`lib/application.js` 109-122) puts the parent's `request` under its `app.request` and the parent's `settings` under its `settings` (118 and 121), and it deletes the application's own settings `trust proxy` and `trust proxy fn` (113-114), so that the parent's are read, only where the member of `settings` that `trustProxyDefaultSymbol` names (the string `'@@symbol:trust_proxy_default'`, line 47) is still `true`, as `defaultConfiguration` defines it (101-105) and as it stays until the application calls `app.set('trust proxy', ...)` itself, which defines it `false` (373-377), and where `typeof parent.settings['trust proxy fn'] === 'function'` (111-112); and an application whose setting `trust proxy` or `trust proxy fn` was written again after the call clause 0 names, by `app.set`, by `app.enable` or `app.disable` (451-453 and 463-465) or by a write to `app.settings`. Work that would establish it: A node of the `mount` event and of the setting's inheritance, and a scope clause and cases for a later write.
- Not established: A process in which the getter, `req.get`, `app.get`, `app.set`, `compileTrust` or a string method was replaced. Work that would establish it: A scope clause and cases.
- Not established: The runtime's own rules, which clauses 0 to 7 lean on and no cited line carries: `Object.create` and the read of a property through a prototype, `typeof` of a function and `arguments.length`, that `METHODS` of `node:http` holds `GET`, from which `exports.methods` at `lib/utils.js` line 29 and `lib/application.js` 471-472 define `app.get`, the truth test of `encrypted`, of the answer and of the header value, `||`, `toLowerCase` on the constant name, `indexOf` with a comma, `substring` and `trim`, and the set of Space_Separator code points, which the model takes from the Unicode data of CPython 3.14.8 (Unicode 16.0.0) and which the runtime takes from its own Unicode tables; the library's metadata allows Node.js 18 and later (`"node": ">= 18"` under `engines`, `package.json` line 83). Work that would establish it: A cited reading of the engine's string methods and white-space table at the release the run names, or a model of them; for another release, the run repeated on it.
- Not established: Which exit ended the read where two exits return the same text (the untrusted fallback and a trusted value that trims to the same text): the model's outcome is the returned string alone, as the record gives it, and the exit is not part of the outcome. Work that would establish it: None for a caller, who sees only the string; the row of the trust table shows the answer the read turned on.
- Not established: `req.secure` (`lib/request.js` 313-315), which compares this getter's result with `'https'`; `req.host` and `req.hostname` (405-418 and 431-445), which read `X-Forwarded-Host` and call the same trust function with the same two arguments, though only where that header is not empty (407-409); and `req.ip` and `req.ips` (327-330 and 344-353), which hand the whole decision to the `proxy-addr` package. Work that would establish it: A node for each, the first composed with this one, the last two being nodes of `proxy-addr`.
- Not established: A `remoteAddress` above 256 code units: the theorems hold at every length, and the bound is where agreement with the library is claimed; the getter passes the address to the trust function unread. Work that would establish it: A run and a kernel replay with longer addresses.
- Not established: An `X-Forwarded-Proto` value above 8192 code units: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: A run and a kernel replay with longer values.
- Not established: A code unit above 65535 in a `remoteAddress`: no string of the runtime holds one, since a string is a list of 16-bit code units, so no case can hold it; the model's `Nat` can. Work that would establish it: None for a string of the runtime.
- Not established: A code unit above 65535 in an `X-Forwarded-Proto` value: no string of the runtime holds one there either, so no case can hold it; the model's `Nat` can. Work that would establish it: None for a string of the runtime.
- Not established: A request object with an own property beside `socket` and `headers` (an own `app`, `get` or `protocol` among them), an `app.request` with an own property beside `app` or with another prototype, and an `app.settings` that is another object than the one the application's lines made: clause 0 leaves each out; with an own `app` that holds another application the getter reads that application's trust function (`lib/request.js` 288). Work that would establish it: A statement over the objects the getter then reads, with cases.
- Not established: A trust function, or an accessor of `socket` or of `headers`, that changes `r`, `app.request` or the settings while the read runs: clause 0 leaves it out, whatever it changes; the fallback is read before the trust function is called and the header after it. Work that would establish it: A statement of the read over the state at each of its steps, with cases.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
