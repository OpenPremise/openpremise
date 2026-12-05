# M-UVICORN-PROXY-HEADERS: uvicorn's proxy headers middleware, the scope it hands on

A Lean model of what `ProxyHeadersMiddleware.__call__` in `uvicorn/middleware/proxy_headers.py` writes into the
scope's "scheme" and "client" before it hands the scope to the application, at uvicorn 0.54.0. The Lean file is
`grammar/UvicornProxyHeaders.lean`, namespace `Assure.UvicornProxyHeaders`; it imports nothing.

The class `ProxyHeadersMiddleware` is public; the class `_TrustedHosts` and the two functions `_parse_raw_hosts` and
`_parse_host_port` at lines 66-102 of the same file are private to their module. The statement is of the public
class's call at this release, and the two private answers it needs are its parameters.

## The release and the cited file

- Release 0.54.0, the registry's sdist `uvicorn-0.54.0.tar.gz`, sha256
  `a2e33cbfaa0306f8e6b0c13e0cb89d7d7a2da3e62b90c66e18c33d9807b28620` (the registry states the same digest).
- Cited file `uvicorn-0.54.0/uvicorn/middleware/proxy_headers.py`, sha256
  `a4d664f3434db1c2c4c22f291a7e9c21b685d1b49f26108a9f7a478eaa9f5bdd`, 187 lines: the constructor at 24-26 and
  `__call__` at 28-63. Every clause cites this file alone; `CITATION.json` gives each clause's ranges.

## The statement

Clause 0 sets the scope and the order of the clauses; clauses 1 to 11 are one sentence each. The text of each
clause is in `CITATION.json` under `statement`, and `ROWS.json` holds the same text joined in order.

### The clauses against the cited lines

- C0 (9, 24-26, 28, 30, 33, 35, 54, 55, 63, 105, 108-147, 149, 169): the two class lines, neither naming a base; the
  constructor sets `self.app` and `self.trusted_hosts`; both exits read `return await self.app(scope, receive, send)`;
  lines 33 and 54 bind `client_host` and `x_forwarded_for`; lines 35 and 55 each read `self.trusted_hosts` anew; lines
  108-147 are the constructor of `_TrustedHosts`, and lines 149 and 169 bind `__contains__` and
  `get_trusted_client_address`.
- C1 (29-30): `if scope["type"] == "lifespan": return await self.app(scope, receive, send)`.
- C2 (32-35): `client_addr = scope.get("client")`, `client_host = client_addr[0] if client_addr else None`, then
  `client_host in self.trusted_hosts`.
- C3 (35, 63): a false trust test falls through to the exit at line 63, past the whole block.
- C4 (36-42): the loop over `scope["headers"]`, the `if`/`elif` on the two exact names, the overwrite of
  `x_forwarded_proto_value` and the append to `x_forwarded_for_values`.
- C5 (44): `if x_forwarded_proto_value is not None:`.
- C6 (44-49): `.decode("latin1").strip()`, the set test, the websocket test and `.replace("http", "ws")`.
- C7 (47-48, 50-51): the `else` branch, `scope["scheme"] = x_forwarded_proto`.
- C8 (47): the set test failing; nothing is written.
- C9 (53): `if x_forwarded_for_values:`.
- C10 (53-57): `b", ".join(...).decode("latin1")`, the call of `get_trusted_client_address`, and `if host:`.
- C11 (57-61): `scope["client"] = (host, port)`.

### What was held against the cited lines

- Clause 0 was read against the ranges its citations give, and its sentences on the classes of the call's object and of
  the object its `trusted_hosts` holds against the class bodies at lines 9-63 and 105-187: the class
  `ProxyHeadersMiddleware` binds `__init__` and `__call__` and its constructor puts `app` and `trusted_hosts` on the
  instance; the class `_TrustedHosts` binds `__init__`, `__contains__`, `_compute_trust` and
  `get_trusted_client_address` and its constructor puts `always_trust`, `trusted_literals`, `trusted_hosts`,
  `trusted_networks` and `_trusts` on the instance; neither class names a base, and no name its class binds is one its
  constructor puts on the instance. The constructor of `_TrustedHosts` reads its one argument by a comparison with
  `"*"` and `["*"]`, a class test, an iteration and, on each member, a test for `"/"` and a parse by the interpreter's
  `ipaddress` module (lines 109, 125, 128, 133, 136 and 142); for an argument of class exactly `str`, or of class
  exactly `list` with members of class exactly `str`, no one of these runs code of the argument's own.
- Clauses 1 to 11 were read against the ranges `CITATION.json` gives each. The `elif` of line 41 makes a header named
  b"x-forwarded-proto" never also collected (C4); `client_addr[0] if client_addr else None` tests the truth value of
  the tuple, which for a pair of class exactly `tuple`, the only tuple clause 0 takes, is true, so a pair whose host is
  the empty text gives that empty text as the host (C2); `str.replace` replaces every occurrence, and of the four
  values only "http" and "https" hold "http", once each (C6). The range of C10 ends on line 57, the last line the
  clause speaks of.
- The clause texts hold no line number; each clause's ranges stand in its citations.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from uvicorn/middleware/proxy_headers.py 9-9, 24-63, 105-105, 108-147, 149-152, 169-171 of the pinned 0.54.0 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call `await middleware(scope, receive, send)` on a `ProxyHeadersMiddleware` whose attribute `app` is an application," | condition, explicit, with what the application does: it does not change the scope and gives back an awaitable | proxy_headers.py 28-28 names the method; 9-9 the class |
| 1, second part | "the call reads that attribute anew at each of the two uses," | shown | proxy_headers.py 35-35, 55-55 |
| 1, third part | "and the constructor sets `app` to its first argument and `trusted_hosts` to a `_TrustedHosts` made from its `trusted_hosts` argument." | shown | proxy_headers.py 24-26 |
| 2 | "The scope is a dict whose "type" is a text;" | condition, what the call is handed |  |
| 3 | "The `scope`, `receive` and `send` are handed to the application as they are, on both exits," | shown, the two exits; that the call binds none of the three names anew and calls neither `receive` nor `send` is by a read of every line of the method | proxy_headers.py 30-30, 63-63 |
| 4 | "Whether `client_host in self.trusted_hosts` holds for the client's host," | treatment, taken as given; that the address is a pair of a text and an int is a condition, what an answer is |  |
| 5, first part | "On every exit the application is called once with the scope, `receive` and `send`," | shown | proxy_headers.py 30-30, 63-63 |
| 5, second part | "which is outside the statement; the outcome is whether the scope's "type" is "lifespan"," | definition, what the statement calls the outcome, and what it leaves out of it |  |
| 6, first part | "The method the call runs is `ProxyHeadersMiddleware.__call__`, and `middleware` is an instance of the class `ProxyHeadersMiddleware` and of no subclass," | condition, the process, and what the call is made on |  |
| 6, second part | "the object its attribute `trusted_hosts` holds at the call is the one that constructor put there," | condition, the process |  |
| 7, first part | "Bytes are a value of class exactly `bytes`, by its bytes," | definition |  |
| 7, second part | "the scope is of class exactly `dict` and each of its keys of class exactly `str`;" | condition, what the call is handed |  |
| 7, third part | "what `__contains__` gives back to the trust test is of class exactly `bool`;" | condition, what an answer is, as is the class of the address's answer |  |
| 8 | "The trust test is the membership test `client_host in self.trusted_hosts` that `__call__` makes," | definition, the test is proxy_headers.py 35-35 and the binding of the client's host 33-33; the address's call is 55-55 and the joined text 54-54 |  |
| 9 | "The address is asked when that call is made;" | definition |  |
| 10 | "The names the cited lines read from their own modules and from the language's built-in names are bound as the release's own lines and the language bind them," | condition, the process |  |
| 11 | "Clauses 1 to 4 and 9 to 11 stand in the order the call runs;" | treatment |  |
| 12 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- Types: bytes are `List UInt8`; a text is `List Nat`, its code points; a port is `Int`. `Client` is the scope's
  "client" by its kind (`absent`, `null`, `addr host port`). `Outcome` has two constructors, `lifespan` and
  `passed`, each with "scheme" as `Option (List Nat)`, "client" as a `Client`, and three Booleans.
- Constants and helpers: `lifespanName`, `websocketName`, `protoName`, `forName`,
  `schemeHttp`, `schemeHttps`, `schemeWs`, `schemeWss`, `isStripSpace`, `strip`, `latin1`, `clientHost`,
  `protoValue`, `forwardedFor`, `joinComma`.
- The program `proxyHeaders`, which follows lines 29-63 in their order: the lifespan test; the client's host by
  `clientHost`; the trust test `P.trusts`, read once and only past the lifespan test; one pass `scan` over the headers
  that keeps the last b"x-forwarded-proto" value and appends each b"x-forwarded-for" value, as the loop of line 38
  does; the scheme by `schemeAfter` (the decode, `strip`, the membership test in the list of the four, the websocket
  test and `replaceHttp`, a left-to-right replacement of every "http" by "ws"); then, only when values were collected,
  `P.address` of `latin1 (joinComma vs)`, read once, and `clientAfter`, which keeps the client when the returned host
  is empty. Every outcome carries `true` for the three Booleans.
- The Prop `ProxyHeaders`, an inductive relation with one constructor for each way the clauses end: `lifespan` (C0,
  C1), `refused` (C0, C2, C3), `noFor` (C0, C2, C4 to C8 and C9), `emptyHost` (C0, C2, C4 to C8 and C10), `setClient`
  (C0, C2, C4 to C8 and C11), each carrying its own test and the passing of every earlier one, over `protoValue
  headers` and `forwardedFor headers`. The scheme of the last three is given by the helper relation `SchemeOut`, with
  one constructor for C5 (`noProto`), one for each of the four values of C6 (`wsHttp`, `wsHttps`, `wsWs`, `wsWss`), one
  for C7 (`plain`) and one for C8 (`other`). The clause numbers stand in each constructor's doc comment.
- Further declarations of the file: `scan`, `replaceHttp`, `schemeAfter`, `clientAfter`,
  `SchemeOut`, and the lemmas `protoName_ne_forName`, `scan_fst`, `scan_snd`, `scan_eq`, `schemeAfter_out`,
  `schemeOut_eq`, `proxyHeaders_prop`, `proxyHeaders_of_prop`, `protoValue_none`, `forwardedFor_nil`,
  `schemeAfter_cases`, `ask_mem`.
- The program makes a single pass with two accumulators; the Prop is stated over the two helpers `protoValue`
  and `forwardedFor`; `scan_eq` proves that the pass computes exactly those two.

## Parameters (each a Not established item below)

- `trusts : Option (List Nat) → Bool`: `client_host in self.trusted_hosts` (line 35), keyed by the client's host,
  None or a text. Asked at most once, and only when the type is not "lifespan".
- `address : List Nat → List Nat × Int`: `self.trusted_hosts.get_trusted_client_address(x_forwarded_for)`
  (line 55), keyed by the joined text. Asked at most once, and only when the trust test held and some header is
  named b"x-forwarded-for".

Three theorems take a hypothesis on a parameter's answers: `untrusted_unchanged` (that the trust test of the client's
host is false), `proxyHeadersAsked_sound` (`Agrees Q P`) and `proxyHeadersRun_sound` (`Covers trusts address P`). No
other theorem does.

## Outcomes as the library's call is observed

The outcome is the `scope`, `receive` and `send` the application is handed at its call: the `scope` argument's
entries as they are at that call, by exact type, and whether each of the three is the call's own.

- "type" equal to "lifespan" is `Outcome.lifespan s c g r w`; any other "type" is `Outcome.passed s c g r w`.
- In both, `s` is `none` when the scope has no "scheme" key and `some` of its code points otherwise; `c` is
  `Client.absent` when it has no "client" key, `Client.null` when the entry is None, and `Client.addr h p` when it
  is a tuple of a text `h` and an int `p`.
- `g` is `true` exactly when the `scope` the application is handed is the call's own `scope`, `r` likewise for
  `receive`, and `w` for `send`.
- The call's return value, what the await of the application's call gives, maps to nothing. A raise of the middleware's
  own has no constructor (Not established below), and a raise of either parameter's call has none either (Not
  established below, with the answers of other classes).

## The entry point and its arguments

`proxyHeadersRun ty scheme client headers trusts address` is `proxyHeadersAsked` on the two keyed tables read by
`ask` (the first row whose key equals the question; no row, `none`; no default). From a call:

- "type" by its code points; "scheme" as `none` when absent, else `some` of its code points; "client" as above;
  each header as the pair of its two byte strings, in order.
- The `trusts` table: one row, keyed by the client's host the trust test is made on (`none` for None, `some` of
  its code points for a text) and answered by the bool the test gives.
- The `address` table: one row where `get_trusted_client_address` is called, keyed by its argument's code points
  and answered by the returned host's code points and port.

The entry point takes the file's own `Client` beside bytes as `List UInt8`, texts as `List Nat` and integers.

Read from the file with its comments removed, the entry point `proxyHeadersRun` reaches 22 other declarations
of the file, in the file's order: the types `Client`, `Outcome` and `Asks`, and the definitions `lifespanName`,
`websocketName`, `protoName`, `forName`, `schemeHttp`, `schemeHttps`, `schemeWs`, `schemeWss`, `isStripSpace`,
`strip`, `latin1`, `clientHost`, `joinComma`, `scan`, `replaceHttp`, `schemeAfter`, `clientAfter`,
`proxyHeadersAsked` and `ask`. It does not reach `protoValue` or `forwardedFor`, which the Prop and the
theorems use. Of the 22, `joinComma`, `scan`, `replaceHttp` and `ask` each call themselves on the tail of the
list they match (`replaceHttp`, in its first case, on the tail after the four elements it matches); the other
18 do not call themselves. The file holds `partial` 0 times, `termination_by` 0 times, `decreasing_by` 0 times
and `let rec` 0 times.

## Theorems (each over every input it names; axioms at most propext, Quot.sound, Classical.choice)

The section variables are `(P : Params) (Q : Asks) (ty : List Nat) (scheme : Option (List Nat)) (client : Client)
(headers : List (List UInt8 × List UInt8))`.

```lean
theorem proxyHeaders_iff (o : Outcome) :
    proxyHeaders P ty scheme client headers = o ↔ ProxyHeaders P ty scheme client headers o

theorem proxyHeadersAsked_sound (o : Outcome) (h : proxyHeadersAsked Q ty scheme client headers = some o)
    (hA : Agrees Q P) : proxyHeaders P ty scheme client headers = o

theorem proxyHeadersAsked_total :
    proxyHeadersAsked P.asks ty scheme client headers = some (proxyHeaders P ty scheme client headers)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem proxyHeadersRun_sound (trusts : List (Option (List Nat) × Bool))
    (address : List (List Nat × (List Nat × Int))) (o : Outcome)
    (h : proxyHeadersRun ty scheme client headers trusts address = some o) (hC : Covers trusts address P) :
    proxyHeaders P ty scheme client headers = o

theorem proxyHeadersRun_lifespan (trusts : List (Option (List Nat) × Bool))
    (address : List (List Nat × (List Nat × Int))) :
    proxyHeadersRun lifespanName scheme client headers trusts address =
      some (Outcome.lifespan scheme client true true true)

theorem lifespan_iff :
    proxyHeaders P ty scheme client headers = Outcome.lifespan scheme client true true true ↔ ty = lifespanName

theorem untrusted_unchanged (hl : ty ≠ lifespanName) (ht : P.trusts (clientHost client) = false) :
    proxyHeaders P ty scheme client headers = Outcome.passed scheme client true true true

theorem no_forwarded_unchanged (hl : ty ≠ lifespanName)
    (hn : ∀ n v, (n, v) ∈ headers → n ≠ protoName ∧ n ≠ forName) :
    proxyHeaders P ty scheme client headers = Outcome.passed scheme client true true true

theorem scheme_cases (s : Option (List Nat)) (c : Client) (g r w : Bool)
    (h : proxyHeaders P ty scheme client headers = Outcome.passed s c g r w) :
    s = scheme ∨ s = some schemeHttp ∨ s = some schemeHttps ∨ s = some schemeWs ∨ s = some schemeWss

theorem handsOn_same (s : Option (List Nat)) (c : Client) (g r w : Bool) :
    (proxyHeaders P ty scheme client headers = Outcome.lifespan s c g r w →
      g = true ∧ r = true ∧ w = true) ∧
    (proxyHeaders P ty scheme client headers = Outcome.passed s c g r w →
      g = true ∧ r = true ∧ w = true)

theorem client_cases (s : Option (List Nat)) (c : Client) (g r w : Bool)
    (h : proxyHeaders P ty scheme client headers = Outcome.passed s c g r w) :
    c = client ∨ (P.trusts (clientHost client) = true ∧ forwardedFor headers ≠ [] ∧
      ∃ hst prt, hst ≠ [] ∧ c = Client.addr hst prt ∧
        P.address (latin1 (joinComma (forwardedFor headers))) = (hst, prt))
```

`CITATION.json` names nine declarations under `theorems`: the prop, the function, the join, the domain and the five
interface names; the other theorem names are `ask_mem`, `proxyHeadersRun_lifespan`, `lifespan_iff`,
`untrusted_unchanged`, `no_forwarded_unchanged`, `scheme_cases`, `handsOn_same` and the stretch name `client_cases`,
all in the namespace above. All are closed; there is no open goal. The join carries no hypothesis on the input.

## A helper lemma between two closed constants

`protoName_ne_forName` (lines 197-200 of the Lean file) states `protoName ≠ forName`, two closed constants; it is
closed by `simp` over the lengths of the two lists, after `congrArg List.length`. `scan_snd` uses it (line 224).
The theorems that rest on it are `scan_snd`, `scan_eq`, `proxyHeaders_prop`, `proxyHeaders_of_prop`,
`proxyHeaders_iff`, `no_forwarded_unchanged` and `client_cases`; of these, `proxyHeaders_iff` is named under
`theorems` in `CITATION.json` (as `join`) and the other six are not.

## Proof lines that close a fact between literals

The rule for the list that follows: a proof line is listed where `decide`, `rfl`, `simp`, `omega` or `cases` closes a
goal, a hypothesis, or one part of a term in angle brackets, in which no variable stands. A line whose goal or
hypothesis holds a variable is not listed, though `simp` may decide a test between literals on the way to closing it.
By the rule: line 200 (`simp` at a hypothesis: the lengths of `protoName` and `forName` are not equal), in
`protoName_ne_forName`, the helper lemma above; line 238 (`cases` then `rfl`, two goals: the first, of `none`, holds no
variable), in `scan_eq`; lines 255 to 258 (`rfl`: `websocketName` is `websocketName`), in `schemeAfter_out`; line 292
(`rfl`: `lifespanName` is `lifespanName`), in `proxyHeaders_prop`; line 497 (`rfl`: `protoValue` of the empty list is
`none`), in `protoValue_none`; line 507 (`rfl`: `forwardedFor` of the empty list is the empty list), in
`forwardedFor_nil`; lines 532 to 535 (`rfl`: `some schemeWs` is `some schemeWs`, and the like for `schemeWss`), in
`schemeAfter_cases`; line 614 (the first `rfl`: `true` is `true`), in `client_cases`. That is 14 lines in eight
theorems. None of the eight is named under `theorems` in `CITATION.json`, and each but the helper lemma states its fact
of every input. The join `proxyHeaders_iff` names `proxyHeaders_prop` and rests, through it and other lemmas, on
`protoName_ne_forName`, `scan_eq` and `schemeAfter_out`; no other theorem named under `theorems` rests on any of the
eight. Not listed, by the rule, since the goal or hypothesis each closes holds a variable: lines 321, 387, 492 and 597,
where a `simp only` is handed `Bool.false_eq_true`; lines 383, 395, 422, 485, 486, 545, 569, 570, 574 and 593, where
`simp` closes a hypothesis that equates two different constructors of `Option` or of `Outcome`; and line 522, a `simp`
after `cases`. Of these, lines 383, 387 and 395 stand in `proxyHeadersAsked_sound`, which is named under `theorems` (as
`asked_sound`), and line 422 in `ask_mem`, which `proxyHeadersRun_sound` (`entry_sound`) uses. The list was made by a
read of every proof line of the file, lines 197 to 614, by hand against the rule; no program of the tree makes it. Not
established: that the list is whole. Work that would establish it: a listing by the checker itself, or a second read of
the file against the rule.

## The domain

`inDomain ty scheme client headers` holds when the type, the scheme and the client's host are texts whose code
points are at most 1114111, the scope holds at most 64 headers, and each header's name and value is at most 8192
bytes; the client's port is not bounded. It reads the input alone. The trust list given to the constructor,
`receive` and `send` are no arguments of the domain and no value of them is excluded: the trust list reaches the
model only through the two tables, which are observations, and the other two are handed on. The domain has five
conjuncts, each with its Not established item below; the theorems hold at every input, and the domain is only
where agreement with the library is claimed. Two conjuncts bound a size (the count of headers, the length of a
name or value) and three bound a value (the code points).
The surface has no numeric threshold.

## Constants and the tool that produced them

Each constant equals what the standard library of CPython 3.14.8 gives (`python3.14 -VV`:
`Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`): `ord` over "lifespan",
"websocket", "http", "https", "ws" and "wss"; `list(bytes)` over b"x-forwarded-proto", b"x-forwarded-for" and
b", "; `str.strip` and `str.isspace` over every code point below 256, both giving the twelve of `isStripSpace`;
`str.replace("http", "ws")` over each of the four schemes, giving "ws", "wss", "ws" and "wss";
`bytes(range(256)).decode("latin1")` equal to the text of the same 256 code points. The file holds no table
taken from a data file, and no `example`.

## Not established

Each item is also in `CITATION.json` under `not_established`; line numbers are of
`uvicorn/middleware/proxy_headers.py` unless another file is named.

- Not established: the trust test, the parameter `trusts`: that `_TrustedHosts.__contains__` holds for a host exactly
  as the trust list given to the constructor says, a trust list that is exactly the text `"*"` or exactly the list
  `["*"]` trusting every host and None among them (`self.always_trust`, set at line 109), and a `"*"` that stands
  beside other members being kept as a literal like any other text that is no address; neither its body, nor
  `_compute_trust`, nor the constructor's sorting of the list into the sets `self.trusted_literals`,
  `self.trusted_hosts` and `self.trusted_networks` of the `_TrustedHosts` object (lines 111-113) is modelled, nor the
  interpreter's `ipaddress` parse below them. The class `_TrustedHosts` is at lines 105-187 of
  `uvicorn/middleware/proxy_headers.py`, its `__contains__` at 149-160, `_compute_trust` at 162-167 and its
  constructor at 108-147. Work that would establish it: a node M-UVICORN-TRUSTED-HOSTS, whose surface is the
  constructor of `_TrustedHosts` and its `__contains__`, with the interpreter's address parse as its parameter,
  composed with this one by a theorem that puts its function in this parameter's place.
- Not established: the address, the parameter `address`: which member of the comma-separated `x-forwarded-for` list
  `get_trusted_client_address` picks: the first member under a trust list that is exactly `"*"` or `["*"]` (`if
  self.always_trust:`, lines 176-177); otherwise the rightmost member whose host, as `_parse_host_port` splits it from
  its port, the trust test refuses (lines 180-183), and the first member when it refuses none (line 187); and how
  `_parse_host_port` splits a host from a port. `get_trusted_client_address` is at lines 169-187 of
  `uvicorn/middleware/proxy_headers.py`, inside the class `_TrustedHosts` at 105-187, with `_parse_raw_hosts` at 66-67
  and `_parse_host_port` at 70-102. Work that would establish it: a node M-UVICORN-FORWARDED-CLIENT, whose surface is
  `get_trusted_client_address` with `_parse_raw_hosts` and `_parse_host_port`, and whose parameter is the trust test
  of the node above, composed with this one by a theorem that puts its function in this parameter's place, the two
  parameters then answering from one trust list.
- Not established: that the two parameters answer from one object: the model takes them as two independent functions,
  and the library's `get_trusted_client_address` asks the same `_TrustedHosts` the trust test asks. Work that would
  establish it: the composition named in the item above.
- Not established: a scope of another form: a mapping that is not a dict; a "type" or "scheme" that is not a text; a
  "client" that is a list, or a sequence of another length, or whose host is not a text or whose port is not an int;
  headers that are not a list of pairs of bytes (a bytearray, or a pair given as a list); each of these the call may
  take, and the model's type cannot hold it; a type restriction. For a mapping, a "type", a "client", its host, the
  headers, their members and each name and value, a cited line would also run the value's own code; no cited line reads
  the "scheme" or runs code of the port. Work that would establish it: an input kind for it and cases.
- Not established: a value of a subclass of `dict`, `str`, `tuple`, `int`, `list` or `bytes` where clause 0 names that
  class, a key of the scope that is not of class exactly `str`, an instance of a subclass of `ProxyHeadersMiddleware`
  or of `_TrustedHosts`, an instance of either whose own dictionary is not what its constructor's own lines left (a
  name added, removed or assigned anew, or one of the five values changed by other than the release's own lines), and a
  `trusted_hosts` argument of the constructor that is not of class exactly `str` or of class exactly `list` with
  members of class exactly `str`: clause 0 leaves it out. Work that would establish it: a scope clause and a statement
  for each.
- Not established: the application under `app`: clause 0 takes an object of any class and says only what it does when
  it is called; lines 30 and 63 call it and await what the call gives back, which runs the application's own code, and
  what that code does beyond clause 0's words (an application that changes the scope at its call, whose call raises, or
  whose call gives back what cannot be awaited) is not stated. Work that would establish it: a scope clause and a
  statement for each.
- Not established: an answer of `get_trusted_client_address` that is not of class exactly `tuple` with a host of class
  exactly `str` and a port of class exactly `int`, an answer of `__contains__` that is not of class exactly `bool`, and
  a call of either of the two that raises: clause 0 leaves it out. Work that would establish it: a scope clause and a
  statement for each.
- Not established: a process in which a name the cited lines read from their own module or from the language's
  built-in names was rebound, or in which the object bound to such a name was changed in place. Work that would
  establish it: a parameter for each, or a scope clause and cases.
- Not established: a scope with no "type" or, for a trusted peer, no "headers", for which the call raises `KeyError`,
  and, for a trusted peer, a value of the last `x-forwarded-proto` header that has no `decode` method (a text raises
  `AttributeError` at line 45, `x_forwarded_proto_value.decode("latin1")`) or a value of an `x-forwarded-for` header
  that `bytes.join` refuses (a text raises `TypeError` at line 54, `b", ".join(x_forwarded_for_values)`): the model
  has no outcome for a raise of the middleware's own. Work that would establish it: outcomes for those raises and
  cases.
- Not established: the names of the headers as a server builds them: the middleware compares each name with the exact
  lower-case bytes, and one server protocol of the release is cited here as lower-casing the names it reads
  (`uvicorn/protocols/http/h11_impl.py` line 203, `self.headers = [(key.lower(), value) for key, value in
  event.headers]`); this statement is of the middleware alone, so it says nothing of a request whose name a server did
  not lower-case. Work that would establish it: a model of each protocol's scope building at this release.
- Not established: when the middleware is called and with which trust list: `uvicorn/config.py` (sha256
  `cf91c6ffae283a2b2020da954b4cc4ed47d3246cb062afd09fb77d98e4c5ca87`) lines 362-365 (the trust list is the caller's
  `forwarded_allow_ips`, or else the environment's `FORWARDED_ALLOW_IPS`, or else `"127.0.0.1,::1"`) and 543-544 (the
  middleware wraps the application only when `self.proxy_headers` counts as true), and the default of the constructor
  itself, `"127.0.0.1"` (line 24 of `uvicorn/middleware/proxy_headers.py`), which differs from the configuration's.
  Work that would establish it: a model of the configuration's loading at this release.
- Not established: the trust test's answer where no header changes the scope: the outcome of a trusted peer with no
  `x-forwarded-proto` and no `x-forwarded-for` header is that of a refused one, so the outcome carries the trust
  test's answer only where such a header is present. Work that would establish it: none in this model.
- Not established: the interpreter's own rules, which clauses 1 to 11 state or lean on and no cited line carries: that
  `==` between two texts and between two bytes is equality of their code points and bytes, that `in` on a set of texts
  is that equality, that `bytes.decode("latin1")` takes each byte to the code point of the same value, that
  `str.strip` with no argument removes the code points the statement lists from the ends of a text all of whose code
  points are below 256, that `str.replace` replaces every occurrence, that `bytes.join` puts its separator between
  members, that the truth value of a list, a tuple and a text is false exactly when it is empty and that of None is
  false, that `dict.get` with one argument gives None for a key that is absent, and that `is not None` holds of every
  bytes value; the cited lines carry the operators and the calls, and the library's own metadata allows Python 3.10
  and later (`requires-python = ">=3.10"`, `pyproject.toml` line 12). Work that would establish it: a cited reading of
  that interpreter's source for these types, or a model of them; for another interpreter release, the run repeated on
  it.
- Not established: that the recorder changes nothing: the run observes the two parameters by putting a recorder in the
  place of the made middleware's `trusted_hosts` attribute after construction; lines 35 and 55 read
  `self.trusted_hosts` at each use, so both questions pass through it, but that it hands each on to the real
  `_TrustedHosts` and returns its answer unchanged is shown only by the second run with no recorder placed, in which
  the stand-in application's recorded call must equal the recorded run's (the two records, each a return of None, are
  equal whatever the recorder did), and the recorder is an object of a class from outside the release. Work that would
  establish it: the two nodes named above, which make the two parameters statements of the library's own, or recording
  from the interpreter's own call events.
- Not established: the entries of the scope that the outcome does not carry: the text of a "type" that is not
  "lifespan", the "headers" and every other key, which the cited lines never write and the application receives as
  they were; the outcome carries "scheme" and "client" and the three Booleans for the `scope`, `receive` and `send` on
  both exits, and of "type" only whether it is "lifespan", so the outcome does not show that the others are unchanged.
  Work that would establish it: an outcome that carries the whole scope, by a value encoding of the scope.
- Not established: the application: what the await of its call gives or raises, which the call passes on (`return await
  self.app(scope, receive, send)`, lines 30 and 63), and an application that changes the scope it is handed; clause 0
  speaks of an application that, when called, does not change the scope and gives back an awaitable, and the outcome
  does not carry the call's own return or raise. Work that would establish it: cases whose stand-in application returns
  another value and cases in which it raises, with an outcome for the call's own return and raise.
- Not established: where the outcome is read: the public return is what the await of the application's call gives, on
  every exit, and tells no two exits apart, so the outcome is read from the stand-in application's recorded call, the
  stand-in going in as the `app` argument of the constructor `ProxyHeadersMiddleware`; agreement on an outcome is
  agreement with what that stand-in was handed at its call at this release, and the outcome is not read from the
  caller's own dict after the call returns. Work that would establish it: a ruling on an outcome read from where the
  record of the return cannot carry it.
- Not established: the other value of the three Booleans: lines 30 and 63 hand on the call's own `scope`, `receive`
  and `send`, so the model gives `true` for all three on every exit and no outcome of the model holds `false`; that a
  reading gives `false` for a `scope`, a `receive` or a `send` that is not the call's own is not shown here. Work that
  would establish it: a planted disagreement made on one of the three fields, a record in which the identity label of
  the application's `receive` is changed, reported as a disagreement and kept outside the counts.
- Not established: a scope with no "headers" entry that the call takes without a raise: the entry is read only for a
  trusted peer whose type is not "lifespan", so a lifespan scope and a refused peer's scope may lack it, and the
  model's input always holds a list of headers. Work that would establish it: an input kind for an absent "headers"
  entry and cases.
- Not established: that the tree's program can count a case of this node: a case's log holds the stand-in
  application's recorded call, whose arguments `receive` and `send` are function values outside the closed set of
  values the log holds, so such a case is counted unencodable, which is no agreement; the three Booleans are read from
  the identity labels by a driver outside the tree. Work that would establish it: a ruling that takes an identity
  label as a value of the log for an object outside that closed set.
- Not established: a type holding a code point above 1114111 (the domain's first conjunct): a Python text holds none,
  so no input of the call holds one. Work that would establish it: none.
- Not established: a scheme holding a code point above 1114111 (the domain's second conjunct): a Python text holds
  none, so no input of the call holds one. Work that would establish it: none.
- Not established: a client whose host holds a code point above 1114111 (the domain's third conjunct): a Python text
  holds none, so no input of the call holds one. Work that would establish it: none.
- Not established: a scope of more than 64 headers (the domain's fourth conjunct): the theorems hold at every length,
  and the bound is where agreement with the library is claimed: at most 64 headers. Work that would establish it: a
  run and a kernel replay with more headers.
- Not established: a header whose name or whose value is more than 8192 bytes (the domain's fifth conjunct, which
  bounds both): the theorems hold at every length, and the bound is where agreement with the library is claimed: at
  most 8192 bytes for each name and for each value. Work that would establish it: a run and a kernel replay with
  longer headers.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited
  source with a proof against it, or a drawn case set of a stated size.

## Conformance

Every `conformance` field in `CITATION.json` is empty and `validated_releases` is empty.
