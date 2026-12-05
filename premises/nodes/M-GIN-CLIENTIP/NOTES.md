# M-GIN-CLIENTIP: a Lean model of gin's `(*gin.Context).ClientIP`

The node states which text `(*gin.Context).ClientIP` of the Go package `github.com/gin-gonic/gin` returns as the
client's address at release v1.10.0: the trusted platform's header, the AppEngine header, the headers named
in `RemoteIPHeaders` as `SetTrustedProxies` and `ForwardedByClientIP` let them through, or the request's own
`RemoteAddr`. IPv4 only.

- Lean: `grammar/GinClientIP.lean`, namespace `Assure.GinClientIP`, importing nothing.
- Release: v1.10.0, the module zip `https://proxy.golang.org/github.com/gin-gonic/gin/@v/v1.10.0.zip`, sha256
  `c983efe780ee7c250a287eb26f228e0f7b77667c5ff9f4448cd54f05d28f5e70`; the checksum database states
  `h1:nTuyha1TYqgedzytsKYqna+DfLos46nTv2ygFy86HFU=` for it.
- Cited files, below the zip's top directory `github.com/gin-gonic/gin@v1.10.0`: `context.go` (sha256
  `6b4d7e0478a20e6ab2757ea20026c3c2d0d111fa4febb3ad22e6d3fd9391e882`, 1267 lines), `gin.go` (sha256
  `b396db448f7ac685ae9384a0a6bc9712d1dc7b269928cef0ccec91c8c9e879cb`, 732 lines) and `test_helpers.go` (sha256
  `4716b2020687119f74e31d10bd470777b941d987621e202b20e5cda83a64a031`, 24 lines); clause 0 also cites
  `response_writer.go` (sha256 `4054a578f5bf414cb64703bf409ae101610b04fd1db2cb99272b08814b85da9c`, 131 lines).
- Parameters: none. There is no `Params`, no `Asks`, no `clientIPAsked` with its two theorems, no `Agrees` and no `Covers`; the entry point
  `clientIPRun` is `some` of the program, which returns the text itself. `asked`, `asked_sound` and `asked_total` are
  left out of `theorems` in CITATION.json, and the entry point reads no table.

## The statement

The clauses are in CITATION.json, with the cited ranges of each. In short, and in the order the call runs:

| clause | what it says | cited lines (v1.10.0) |
|---|---|---|
| C0 | scope, the call's objects, domain, outcome, the `log.Println` side effect, the terms of clauses 1, 2, 5, 6, 7 and 11, the order of the clauses | context.go 802, 97-112, 812-813, 822, 863-865; test_helpers.go 19-24; gin.go 188-218, 320-326, 237-241, 410, 416-418, 458-468, 494-504; response_writer.go 58-62 |
| C1 | a non-empty trusted platform name with a non-empty header value returns that value | context.go 804-809, 863-865 |
| C2 | else `AppEngine` with a non-empty `X-Appengine-Remote-Addr` returns that value | context.go 812-817, 863-865 |
| C3 | else the remote host is the host part of the trimmed `RemoteAddr`, or empty where the split fails | context.go 822, 840-846 |
| C4 | a remote host that does not parse returns the empty text | context.go 822-825 |
| C5 | trust: some stored network contains the address; with no call, `0.0.0.0/0` contains every IPv4 address | context.go 826; gin.go 33-42, 211, 458-468 |
| C6 | `SetTrustedProxies` stores one network per entry up to the first that fails; an address gets `/32` | gin.go 403-430, 440-443, 451-455, 494-504 |
| C7 | a trusted peer, `ForwardedByClientIP` and a non-nil list: the first valid listed header's address | context.go 828-835, 863-865 |
| C8 | `validateHeader` is not valid for the empty text | gin.go 471-474 |
| C9 | split at `,`, read last to first, trimmed; the first item that does not parse ends it as not valid | gin.go 475-481, 489 |
| C10 | a parsing item is valid as its trimmed text when it is the first item or not trusted, else read on | gin.go 476, 483-488 |
| C11 | otherwise the remote address as dotted decimal | context.go 826-836 |

### What was held against the cited lines

Each clause was held against the lines CITATION.json cites for it, at v1.10.0: C0 against context.go 802-802, test_helpers.go 19-24, gin.go 188-218, gin.go 320-326, context.go 97-112, context.go 812-813, context.go 822-822, context.go 863-865, gin.go 237-241, gin.go 410-410, gin.go 416-418, gin.go 458-468, gin.go 494-504, response_writer.go 58-62; C1 against context.go 804-809, context.go 863-865; C2 against context.go 812-817, context.go 863-865; C3 against context.go 822-822, context.go 840-846; C4 against context.go 822-825; C5 against context.go 826-826, gin.go 33-42, gin.go 211-211, gin.go 458-468; C6 against gin.go 403-430, gin.go 440-443, gin.go 451-455, gin.go 494-504; C7 against context.go 828-835, context.go 863-865; C8 against gin.go 471-474; C9 against gin.go 475-481, gin.go 489-489; C10 against gin.go 476-476, gin.go 483-488; C11 against context.go 826-836.

Reading notes on the source that the clauses rely on:

- `prepareTrustedCIDRs` (gin.go 403-430) returns the networks appended so far with the error (lines 413 and 425), and
  `parseTrustedProxies` (451-455) stores them whatever the error: so an entry that fails leaves the networks before it
  stored, and those after it unstored (clause 6). An empty non-nil argument stores an empty non-nil list, which trusts
  nothing (clause 5).
- `validateHeader` returns the first item (index 0) as soon as it parses, whether or not it is trusted (line 485,
  `i == 0`), so a value whose items are all trusted gives its first item (clause 10).
- `log.Println` at context.go 813 runs before the AppEngine header is read, so it is called whether or not that header
  holds a value (clause 0).
- `New` returns `engine.With(opts...)` (gin.go 217), and `With` (320-326) calls each option on the engine and returns
  the engine, so with no option the engine comes back as lines 190 to 216 made it (clause 0). `New`'s first statement,
  `debugPrintWARNINGNew()` (line 189; debug.go 89-95), takes no engine and is not cited.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from context.go 97-112, 802-802, 804-809, 812-817, 822-836, 840-846 and 863-865, gin.go 33-42, 188-218, 237-241, 320-326, 403-430, 440-443, 451-455, 458-468, 471-481, 483-489 and 494-504, test_helpers.go 19-24 and response_writer.go 58-62 of the pinned v1.10.0 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call c.ClientIP() of the method (*Context).ClientIP," | condition, explicit: what the call is handed, the receiver and its engine as those functions return them | context.go 802-802 is the method's head; test_helpers.go 19-24 and gin.go 188-218 make the receiver and its engine |
| 1, second part | "from the start of the call to its return each field of engine holds what the cited lines of New put there," | condition, the process: what the fields hold over that stretch; what New puts there is shown by gin.go 188-218, and what SetTrustedProxies stores by gin.go 440-443, 451-455 and 403-430 |  |
| 1, last part | "and, over the same stretch, each field of c holds what the cited lines of CreateTestContextOnly, allocateContext, reset and the reset of its responseWriter put there," | condition, the process: what the fields hold over that stretch; what those lines put there is shown by test_helpers.go 19-24, gin.go 237-241, context.go 97-112 and response_writer.go 58-62 |  |
| 2, first part | "The standard-library functions the cited lines call are taken as the model's definitions of them say," | treatment |  |
| 2, last part | "and those are exact only on the statement's domain:" | condition, explicit: the domain of the given values, what the call is handed |  |
| 3 | "The domain reads neither AppEngine nor ForwardedByClientIP and excludes no value of either." | condition, it leaves no call out |  |
| 4, first part | "The outcome is the returned string's bytes." | definition |  |
| 4, second part | "log.Println is called once in every call that clause 1 has not ended and in which AppEngine is true," | shown | context.go 804-809, 812-817 |
| 4, last part | "the line it writes is outside the outcome and does not bear on the return." | treatment, that the lines use nothing the call of log.Println gives is shown by context.go 812-817 |  |
| 5 | "The value the request's header holds under a name, in clauses 1, 2 and 7, is what c.requestHeader returns for that name," | definition, that requestHeader returns what the method Get returns is shown by context.go 863-865 |  |
| 6, first part | "A network contains an address, in clause 5, when the method Contains of that *net.IPNet returns true for it;" | definition |  |
| 6, last part | "isTrustedProxy calls that method on the networks in trustedCIDRs in their order, up to and with the first for which it returns true." | shown | gin.go 458-468 |
| 7, first part | "An entry holds a '/', in clause 6, when strings.Contains of the entry and '/' returns true," | definition, the two tests are at gin.go 410-410 and 416-418 |  |
| 7, last part | "parseIP returning what net.IP.To4 gives of what net.ParseIP returns where what To4 gives is not nil," | shown | gin.go 494-504 |
| 8 | "The remote address of clauses 7 and 11 is one value, remoteIP," | shown | context.go 822-825, 826-836 |
| 9, first part | "From the start of the process to the return of the call, the names the cited lines read from the package's own files are bound as the release's own lines bind them," | condition, the process; defaultTrustedCIDRs is made at gin.go 33-42 |  |
| 9, last part | "the standard-library functions those lines call are taken as said above." | treatment |  |
| 10 | "Clauses 1 to 4, 7 and 11 stand in the order the call runs," | treatment |  |
| 11 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

Text is its bytes, `List Nat`. An IPv4 address is a `Nat` below 2 to the 32, the first byte the highest; a network
is a pair of an address and a prefix length. `Engine` holds the four exported fields the call reads and the argument
of the one call of `SetTrustedProxies` (`none` where there is no call); `Request` holds `RemoteAddr` and `Header`.

### The standard-library definitions, each with its Not established item

No line of the Go standard library is cited for these definitions; each is exact on the domain only:

| Go function | Lean definition | Not established item |
|---|---|---|
| `http.Header.Get`, `textproto.CanonicalMIMEHeaderKey` | `headerGet` (through `ask`), `canonicalKey`, `canonStep` | the header lookup |
| `strings.TrimSpace` | `trimSpace`, `isSpace` | the trim |
| `strings.Split` | `splitOn` | the split at `,` |
| `net.SplitHostPort` | `splitHostPort` | the split of the remote address |
| `net.ParseIP` (and `net.IP.To4` under `parseIP`) | `parseIPv4`, `octet`, `isDigit`, `decValue` | the address parse |
| `net.IP.String` | `ipString`, `decimal` | the address as text |
| `strings.Contains`, `net.ParseCIDR` | `List.contains`, `parseCIDR`, `cutFirst` | the network parse |
| `(*net.IPNet).Contains` | `inNet` | the containment |

`ask` is the model's own reading of a list of pairs by the first key that matches; `headerGet` reads the request's
header map through it, which is exact because no key of a Go map stands twice (a conjunct of the domain). It is no
lookup of a recorded table: this node has none. `log.Println` (context.go 813) writes one line and returns nothing
the call reads; it has no Lean image.

### Clauses 5 and 6 as functions, and the lines each stands for

- `parseEntry` (one entry): gin.go 410 (`strings.Contains` of the entry and `/`), 411-414 and 494-504 (`parseIP`, whose nil is
  the error), 416-418 (the suffix `/32` for a 4-byte address, written by its bytes as `suffix32`) and 423-426
  (`net.ParseCIDR`, whose error ends the loop).
- `trustedNets` (the stored list): gin.go 408-429 (the loop, the early returns at 413 and 425 that keep
  the networks appended so far, the append at 427), 440-443 and 451-455 (the store whatever the error).
- `isTrusted` (the trust test): gin.go 33-42 and 211 (no call: `defaultTrustedCIDRs`, whose `0.0.0.0/0`
  contains every IPv4 address) and 458-468 (some stored network contains the address).

### The program

`clientIP` follows context.go 802-837 in order: `platformAddr` (804-809), `appEngineAddr` (812-817), `remoteIP`
(`RemoteIP`, 840-846), its parse (822-825), the trust test through `isTrusted` (826), the loop over the names
`firstValid` (828-835) with `validateHeader` (gin.go 471-490), whose loop over the items `readItems` runs from the last
item to the first, calling itself on the tail of the reversed list of items (the one item left is the value's first
item), and the remote address as text (836).
`remoteIP`, `readItems`, `validateHeader`, `firstValid`, `platformAddr`, `appEngineAddr` and `suffix32` are this
model's own helpers.

### The Prop

`ClientIPs e r s` is an inductive relation with eight constructors, each carrying its own test and the passing of every
earlier test (`Passed` for clauses 1 and 2, `RemoteHost` for clause 3), each with its clause number in its doc comment:
`platform` (C1), `appEngine` (C2), `refused` (C3, C4), `forwarded` (C7 to C10), and `untrusted`, `noForward`,
`nilHeaders` and `noValidHeader` (the four cases of C11). It states clauses 5 and 6 in two relations of its own,
`StoredNets` (the networks `SetTrustedProxies` stores: an entry that parses adds its network before the rest, the first
that does not ends the list) and `Trusted` (no call, any address; a call, a stored network that `inNet` holds); clauses
8 to 10 in `HeaderValue` and `Items` (over the items from the last to the first: one item that parses, one that does
not, a later item that does not, a later item that parses and is not trusted, a later item that parses and is trusted,
the reading going on); and clause 7 in `Names`, whose constructors are `valid` (a valid header gives its address),
`next` (a header that is not valid, the empty one among them through `HeaderValue.empty`, passes to the names after it)
and `nil` (no name left). The relations call these definitions of the file: `headerGet`, `appEngineHeader`,
`trimSpace`, `splitOn`, `splitHostPort`, `parseIPv4`, `ipString`, `parseCIDR` and `inNet`; and of the library,
`List.contains`, `List.reverse`, the list append `++` and list membership. They call none of `isTrusted`,
`trustedNets`, `parseEntry` or the program's helpers. These relations are this model's own. Of the seventeen lemmas of
the file beside them, nine state a relation against a function of the program and join the two: `storedNets_iff`,
`trusted_iff`, `items_of_read`, `read_of_items`, `headerValue_iff`, `names_iff`, `remoteHost_iff`, `clientIPs_clientIP`
and `clientIP_of_clientIPs`. Eight name no relation and state facts of the program's functions alone: `splitOn_ne_nil`,
`parseEntry_slash`, `parseEntry_noSlash`, `platformAddr_none`, `appEngineAddr_none`, `readItems_some`,
`validateHeader_some` and `firstValid_some`. All seventeen are this model's own.

### What the entry point reaches

From `clientIPRun`, through the definitions of the file, the entry point reaches these, in the file's order: the
structures `Engine` and `Request`, and `ask`, `isSpace`, `trimSpace`, `splitOn`, `isDigit`, `decValue`, `octet`,
`parseIPv4`, `decimal`, `ipString`, `canonStep`, `canonicalKey`, `headerGet`, `splitHostPort`, `cutFirst`, `parseCIDR`,
`inNet`, `suffix32`, `parseEntry`, `trustedNets`, `isTrusted`, `appEngineHeader`, `remoteIP`, `readItems`,
`validateHeader`, `firstValid`, `platformAddr`, `appEngineAddr` and `clientIP`. Of them `ask`, `splitOn`, `decValue`,
`canonStep`, `cutFirst`, `trustedNets`, `readItems` and `firstValid` call themselves, each on the tail of the list it
matches; the others do not call themselves. `keysDistinct`, `nameForm` and `asciiNoColon` are reached by `inDomain`
alone. The library functions they reach are the list functions `List.dropWhile`, `List.reverse`, `List.all`,
`List.any`, `List.contains`, `List.length`, `List.head?`, `List.map` and `++`, the number-to-digits function
`Nat.toDigits`, the function `Char.toNat`, the arithmetic, order and equality of `Nat`, the decided equality of lists
of `Nat` (lines 39, 69, 223, 224 and 230) and of an option of `Nat` (line 69), and the operations of `Bool`. The file
holds `partial`, `termination_by`, `decreasing_by` and `let rec` 0 times each.

Proof lines that close a fact between literals. The rule for the list that follows: a proof line is listed where
`decide`, `rfl`, `simp`, `omega` or `cases` closes a goal, a hypothesis, or one part of a term in angle brackets, in
which no variable stands. A line whose goal or hypothesis holds a variable is not listed, though `simp` may decide a
test between literals on the way to closing it. By the rule: line 437 (`rfl`: `trustedNets` of the empty list is the
empty list), in `storedNets_iff`; lines 496 and 560 (`rfl`, as a term: the empty list is the empty list, set against
the hypothesis that it is not), in `items_of_read` and `headerValue_iff`; lines 536 and 726 (`rfl`: `false` is `false`,
after the case split on `isTrusted`), in `read_of_items` and `clientIP_of_clientIPs`; and line 901 (the first two `rfl`
of the term in angle brackets: `true` is `true`, after the case splits on `isTrusted` and on `forwardedByClientIP`; the
third `rfl` there holds `ns`), in `forwarded_is_listed_item`. That is 6 lines in six theorems. None of the six is named
under `theorems` in CITATION.json, and each states its fact of every input it names. The join `clientIP_iff`, which is
named there, rests on five of them, by a program over the file: it names `clientIP_of_clientIPs`, and through that and
`clientIPs_clientIP` it rests on `storedNets_iff`, `items_of_read`, `read_of_items` and `headerValue_iff`. No other
theorem uses `forwarded_is_listed_item`, and `clientIPRun_sound`, the other theorem named there, rests on none of the
six. Lines 525 and 678 close a hypothesis that holds no variable (`true = false` at 525, `false = true` at 678) by the
term `Bool.noConfusion`, which is none of the rule's five; they stand in `items_of_read` and `clientIPs_clientIP`, on
both of which the join rests. Not listed, by the rule, since the goal or hypothesis each closes holds a variable: lines
479, 557 and 576, where `rfl` closes a definition applied to a literal beside a variable (`isTrusted none ip`,
`validateHeader p []`, `firstValid p h []`); lines 491, 665, 691, 783 and 796, where a term `rfl` stands between two
equal terms that name an input; line 545, where `simp` closes that `splitOn sep []` is not empty, and lines 517, 549,
550, 567 and 568, where `simp` or `simpa` closes that a list built by `::` is not the empty list; lines 642, 644, 656,
659, 774, 779, 786, 802 and 813, where `simp` closes a hypothesis that sets `none`, or a definition that gives it,
equal to `some` of a variable, and line 862, where it closes one that sets `parseIPv4` of the trimmed empty text equal
to `some a`; and the other `simp` lines that close a goal, each goal naming an input: 424 in `parseEntry_slash`; 430 in
`parseEntry_noSlash`; 438 to 442, 452, 456, 461, 467 and 471 in `storedNets_iff`; 502, 505, 510, 515 and 519 in
`items_of_read`; 530 to 532, 538 and 541 in `read_of_items`; 579, 582, 590 and 593 in `names_iff`; 600 to 601, 606 and
610 in `remoteHost_iff`; 619 and 621 to 622 in `platformAddr_none`; 628 and 631 to 632 in `appEngineAddr_none`; 638,
652, 668, 673, 683, 688, 694 and 698 in `clientIPs_clientIP`; 706, 709, 713, 719, 728, 732, 737 and 743 in
`clientIP_of_clientIPs`; 833 to 834 in `untrusted_remote_wins`; 844 to 845 in `noForward_never_forwarded`; 855 and 867
to 869 in `trustAll_header_wins`; 884, 888, 891, 894, 897 and 899 in `forwarded_is_listed_item`. The list was made by a
read of every proof line of the file, lines 423 to 903, by hand against the rule; no program of the tree makes it. Not
established: that the list is whole. Work that would establish it: a listing by the checker itself, or a second read of
the file against the rule.

## Outcomes of the real function and of the entry point

- The returned Go string maps to `some` of its bytes, whichever exit returned it; in the domain the bytes are ASCII.
  The program returns the text itself, so there is no map from exits to values.
- A panic has no image: it is a raise and no outcome of the model.
- The line `log.Println` writes and the error `SetTrustedProxies` returns are outside the outcome.

## The call and the entry point's arguments

- `trustedPlatform`: the field `TrustedPlatform`'s bytes.
- `appEngine`, `forwardedByClientIP`: the fields `AppEngine` and `ForwardedByClientIP`.
- `remoteIPHeaders`: `none` where the field `RemoteIPHeaders` is nil, else the names' bytes in order (the empty list
  is an empty slice that is not nil).
- `trustedProxies`: `none` where `SetTrustedProxies` was not called, else its argument's entries' bytes in order.
- `remoteAddr`: the field `RemoteAddr`'s bytes.
- `header`: the map `Header`'s keys, each with its values in order, in any order of keys; a key is put in the map as
  given and not canonicalized.

## Theorems (each over every input it names; axioms at most propext and Quot.sound)

The axioms each depends on: `clientIP_iff` on `propext` and
`Quot.sound`; `clientIPRun_sound`, `untrusted_remote_wins`, `noForward_never_forwarded`, `trustAll_header_wins` and
`forwarded_is_listed_item` on `propext` alone. No open goal: every name below closes.

In CITATION.json `theorems` names `prop` `Assure.GinClientIP.ClientIPs`, `function` `Assure.GinClientIP.clientIP`,
`join` `Assure.GinClientIP.clientIP_iff`, `domain` `Assure.GinClientIP.inDomain`, `entry`
`Assure.GinClientIP.clientIPRun` and `entry_sound` `Assure.GinClientIP.clientIPRun_sound`. The other theorem names,
each in the namespace `Assure.GinClientIP`, are `untrusted_remote_wins`, `noForward_never_forwarded`,
`trustAll_header_wins` and `forwarded_is_listed_item`. The variables `(e : Engine) (r : Request)` are bound by a
`variable` line before the last four.

### `clientIP_iff`

```lean
theorem clientIP_iff (e : Engine) (r : Request) (s : List Nat) :
    clientIP e r = s ↔ ClientIPs e r s
```

### `clientIPRun_sound`

```lean
theorem clientIPRun_sound (trustedPlatform : List Nat) (appEngine forwardedByClientIP : Bool)
    (remoteIPHeaders trustedProxies : Option (List (List Nat))) (remoteAddr : List Nat)
    (header : List (List Nat × List (List Nat))) (s : List Nat)
    (h : clientIPRun trustedPlatform appEngine forwardedByClientIP remoteIPHeaders trustedProxies remoteAddr header
      = some s) :
    clientIP { trustedPlatform := trustedPlatform, appEngine := appEngine,
               forwardedByClientIP := forwardedByClientIP, remoteIPHeaders := remoteIPHeaders,
               trustedProxies := trustedProxies }
             { remoteAddr := remoteAddr, header := header } = s
```

### `untrusted_remote_wins`

```lean
theorem untrusted_remote_wins (h p : List Nat) (ip : Nat) (hp : e.trustedPlatform = [])
    (ha : e.appEngine = false) (hs : splitHostPort (trimSpace r.remoteAddr) = some (h, p))
    (hr : parseIPv4 h = some ip) (ht : isTrusted e.trustedProxies ip = false) :
    clientIP e r = ipString ip
```

### `noForward_never_forwarded`

```lean
theorem noForward_never_forwarded (h p : List Nat) (ip : Nat) (hf : e.forwardedByClientIP = false)
    (hp : e.trustedPlatform = [] ∨ headerGet r.header e.trustedPlatform = [])
    (ha : e.appEngine = false ∨ headerGet r.header appEngineHeader = [])
    (hs : splitHostPort (trimSpace r.remoteAddr) = some (h, p)) (hr : parseIPv4 h = some ip) :
    clientIP e r = ipString ip
```

### `trustAll_header_wins`

```lean
theorem trustAll_header_wins (h p : List Nat) (ip a : Nat) (n x : List Nat) (ns : List (List Nat))
    (hp : e.trustedPlatform = []) (ha : e.appEngine = false) (hx : e.trustedProxies = none)
    (hf : e.forwardedByClientIP = true) (hn : e.remoteIPHeaders = some (n :: ns))
    (hs : splitHostPort (trimSpace r.remoteAddr) = some (h, p)) (hr : parseIPv4 h = some ip)
    (hv : splitOn 44 (headerGet r.header n) = [x]) (hxv : parseIPv4 (trimSpace x) = some a) :
    clientIP e r = trimSpace x
```

### `forwarded_is_listed_item`

```lean
theorem forwarded_is_listed_item (h p : List Nat) (ip : Nat)
    (hp : e.trustedPlatform = [] ∨ headerGet r.header e.trustedPlatform = [])
    (ha : e.appEngine = false ∨ headerGet r.header appEngineHeader = [])
    (hs : splitHostPort (trimSpace r.remoteAddr) = some (h, p)) (hr : parseIPv4 h = some ip)
    (hc : clientIP e r ≠ ipString ip) :
    isTrusted e.trustedProxies ip = true ∧ e.forwardedByClientIP = true ∧
      ∃ names, e.remoteIPHeaders = some names ∧
      ∃ n ∈ names, (∃ x ∈ splitOn 44 (headerGet r.header n), clientIP e r = trimSpace x) ∧
      ∃ a, parseIPv4 (clientIP e r) = some a
```

## Not established
- Not established: The header lookup: that http.Header.Get, through textproto.CanonicalMIMEHeaderKey, returns the first value under the name in which a letter at the start or after '-' is upper case and every other letter lower case, for a name of ASCII letters, digits and '-', as canonicalKey and headerGet state. No line of the Go standard library is cited for these definitions. Work that would establish it: A node for CanonicalMIMEHeaderKey and Header.Get with their source at a pinned Go toolchain cited, or a recorded cross-check of the Lean definitions against the real functions on drawn names.
- Not established: The trim: that strings.TrimSpace on ASCII text drops exactly tab, line feed, vertical tab, form feed, carriage return and space from both ends, as trimSpace (with isSpace) states. Work that would establish it: A node for strings.TrimSpace with its source cited.
- Not established: The split at ',': that strings.Split with a one-byte separator gives the parts between the separators in order, and one empty part for the empty text, as splitOn states. Work that would establish it: A node for strings.Split with its source cited.
- Not established: The split of the remote address: that net.SplitHostPort on text with no '[' and no ']' gives the host before the one ':' and fails where there is no ':' or more than one, as splitHostPort states. Work that would establish it: A node for net.SplitHostPort with its source cited, brackets included.
- Not established: The address parse: that net.ParseIP on text holding no ':' returns an address exactly for four fields split at '.', each one or more digits, with no leading zero unless the field is 0, and a value of at most 255, as parseIPv4 (with octet, isDigit and decValue) states, and that To4 of such an address is not nil. Work that would establish it: A node for net.ParseIP and netip.ParseAddr with their source cited, IPv6 included.
- Not established: The address as text: that net.IP.String of an IPv4 address is its four bytes in decimal joined by '.', as ipString (with decimal) states. Work that would establish it: A node for net.IP.String with its source cited.
- Not established: The network parse: that strings.Contains tells whether an entry holds a '/', and that net.ParseCIDR on text holding no ':' succeeds exactly for an IPv4 address as parseIPv4 reads it, a '/' and one or more digits of value at most 32, a leading zero allowed, as parseCIDR (with cutFirst) states. Work that would establish it: A node for net.ParseCIDR with its source cited.
- Not established: The containment: that (*net.IPNet).Contains, for a network net.ParseCIDR made from an IPv4 address and an IPv4 address that net.ParseIP made, holds exactly when the two agree in the first bits the prefix length counts, and that 0.0.0.0/0 of defaultTrustedCIDRs contains every IPv4 address, as inNet and isTrusted state. Work that would establish it: A node for Contains and networkNumberAndMask with their source cited.
- Not established: A trusted platform's name holding a byte other than an ASCII letter, a digit or '-' (the domain's first conjunct): the canonical form of such a name is not stated. Work that would establish it: canonicalKey over every byte a header name may hold, with the rule that a name holding another byte is left as it is.
- Not established: A name in RemoteIPHeaders holding a byte other than an ASCII letter, a digit or '-' (the domain's second conjunct): the canonical form of such a name is not stated. Work that would establish it: canonicalKey over every byte a header name may hold, with the rule that a name holding another byte is left as it is.
- Not established: An entry given to SetTrustedProxies holding a byte above 127 or a ':' (the domain's third conjunct), so every IPv6 entry, and the IPv4-mapped forms whose networks contain IPv4 addresses: the parse of such text is not stated. Work that would establish it: The IPv6 parse of netip.ParseAddr stated, and cases.
- Not established: A RemoteAddr holding a byte above 127, a '[' or a ']' (the domain's fourth conjunct), so every bracketed IPv6 remote address: the bracket rules of net.SplitHostPort and the Unicode path of strings.TrimSpace are not stated. Work that would establish it: Both stated, and the IPv6 parse.
- Not established: A header map in which a key stands twice, or a key holding a number above 255 (the domain's fifth and sixth conjuncts, one item since no Go map holds either). Work that would establish it: None: no Go map holds either.
- Not established: A header value holding a byte above 127 or a ':' (the domain's last conjunct), so every IPv6 item in a listed header: the Unicode path of strings.TrimSpace and the IPv6 parse are not stated. Work that would establish it: Both stated, and cases.
- Not established: The input's type: a SetTrustedProxies call with a nil slice (prepareTrustedCIDRs and isTrustedProxy give it the trust of an empty slice, but the input holds no nil slice), an engine not made by New, a build under the tag appengine, where context_appengine.go sets defaultPlatform to PlatformGoogleAppEngine, a request with other fields set, a method called on the engine or on the context other than the ones clause 0 names, and an engine, a context or a request that other code writes to between the start of the call and its return: the model's input holds none of them. A second call of SetTrustedProxies, or one made after the context is made, is inside clause 0, which speaks of what the two fields hold through the call; the input's trustedProxies is then the last call's argument. Work that would establish it: An input kind for each, and cases.
- Not established: A context made with a writer w other than the nil value of http.ResponseWriter: clause 0 leaves it out. Work that would establish it: A scope clause and cases.
- Not established: A process in which a name the cited lines read was rebound or the object it names was changed in place, defaultTrustedCIDRs among them: clause 0 leaves it out. Work that would establish it: A parameter for each, or a scope clause and cases.
- Not established: The calls the surface makes: this node has no parameter and its replay can show none missing, but a Go driver cannot record the calls made from ClientIP's frame, so that it calls nothing beyond the Go standard-library functions the model defines and the gin functions the statement cites rests on a reading of the source alone. Work that would establish it: A call recorder for Go, or a node for each listed function joined to this one.
- Not established: The line log.Println writes, with the time the standard logger stamps on it, and the error SetTrustedProxies returns: neither is in the outcome. Work that would establish it: An outcome that carries them, through a logger the case sets and the returned error.
- Not established: Any release of the package but v1.10.0: the statement is written from the lines of v1.10.0 alone. Work that would establish it: That release's own module zip pinned, its lines cited, and its own statement, in its own node.
- Not established: The Go language's own rules that the cited lines lean on: that a string is its bytes, that a nil slice and an empty one range alike, that a map lookup of an absent key gives a nil slice, at the Go toolchain the release is built with, which this node does not pin. Work that would establish it: A cited reading of the language specification, or the run repeated on another toolchain.
- Not established: Which exit returned the text, where a header's item and the remote address are the same text: the statement gives the returned text alone, and the model's outcome does not name the exit. Work that would establish it: An outcome that names the exit, and a way to observe the exit at the library's surface.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.

## The domain

`inDomain` (CITATION.json `theorems.domain`) stands, with its doc comment, after the other
definitions; its helpers are `nameForm`, `asciiNoColon` and `keysDistinct`. It reads the entry point's seven
arguments alone and never mentions `clientIP` or `ClientIPs`; the two flags are read by no conjunct. The join carries
no hypothesis on the input, so the domain needs no theorem of its own: it is where agreement with the library is
claimed, and the theorems stand wider.

Its conjuncts, in order, each with its Not established item above: the trusted platform's name is ASCII letters, digits
and `-`; so is each name in `RemoteIPHeaders`; each entry given to `SetTrustedProxies` is ASCII with no `:`;
`RemoteAddr` is ASCII with no `[` and no `]`; no header key stands twice; each header key's bytes are below 256; every
header value is ASCII with no `:`. The type restrictions, which no conjunct can express, have one item more.

No conjunct bounds a size. Four conjuncts bound a byte's value: below 128 in an entry given to `SetTrustedProxies`,
in `RemoteAddr` and in a header value, and below 256 in a header key. The values on those bounds are the byte 127
in an entry given to `SetTrustedProxies`, in `RemoteAddr` and in a header value, and the byte 255 in a header key.

## Thresholds

The surface's thresholds inside the domain: an IPv4 field of 255 and of 256; a
field `0` against a field `00` or `01`; a prefix length of 32 and of 33, and of 0; an address on the first and the
last address of a trusted network and one past each; the first item of a header's value against the second (clause
10 returns the first item even where it is trusted); a `RemoteAddr` with one `:` and with two.

## The numerals of the Lean file

Outside comments the Lean file holds 39 distinct numerals: 0, 1, 2, 9, 10, 13, 32, 44, 45, 46, 47, 48, 50, 51, 57,
58, 65, 82, 88, 90, 91, 93, 97, 100, 101, 103, 105, 109, 110, 111, 112, 114, 116, 122, 128, 255, 256, 65536 and
16777216. They are byte values (the bytes of `X-Appengine-Remote-Addr` in `appEngineHeader` and of `/32` in `suffix32`;
          the separators `,` 44, `-` 45, `.` 46, `/` 47 and `:` 58; the brackets 91 and 93; tab to carriage return 9 to
          13 and space 32; the digits 48 to 57 and the letters 65 to 90 and 97 to 122), the bounds 128, 255 and 256
          (256 standing also as the radix by which `parseIPv4` makes an address of four bytes and `ipString` cuts one
          into bytes), 32 as the width of an address's bits and the offset between a letter's two cases in `canonStep`,
          2 as the base of those bits, 10 as the base of decimal writing, 0 and 1, and 65536 and 16777216, 2 to the 16
          and 2 to the 24, in `ipString`. The Lean file holds no `example`.

## Conformance

Empty at this commit: every `conformance` field of CITATION.json is empty and
`validated_releases` is `[]`.
