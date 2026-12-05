# M-URLLIB3-PARSE-URL: a Lean model of urllib3 `parse_url`, the scheme, the userinfo, the host and the port

File: `grammar/Urllib3ParseUrl.lean` (module `grammar.Urllib3ParseUrl`, namespace `Assure.Urllib3ParseUrl`, no
imports: core only). Library and release: `CITATION.json` (PyPI `urllib3` 2.8.0, its sdist; the cited files are
`urllib3-2.8.0/src/urllib3/util/url.py`, `urllib3-2.8.0/src/urllib3/exceptions.py` and
`urllib3-2.8.0/src/urllib3/util/__init__.py`). Proposed row: `ROWS.json`.

Surface: when `urllib3.util.parse_url(url)` returns and what it raises otherwise, and, where it returns, the `scheme`,
`auth`, `host` and `port` fields of the `Url` it returns. The path, the query and the fragment are outside it.

## The statement

Each clause cites its lines of `src/urllib3/util/url.py` at 2.8.0 unless another file is named (paths below the
sdist's top directory `urllib3-2.8.0/`; in CITATION.json the full member name is written). The file sha256 values:
`src/urllib3/util/url.py` 6a2814d91987dd9728278d413a154ee5277b15cb262d9945425377f2a693311f (577 lines),
`src/urllib3/exceptions.py` 8503c7a2aa38cb0e3a7ac3525647225505d5520031580825b21e8c6f242d6be4 (335 lines),
`src/urllib3/util/__init__.py` faa792d1071e8af6b3bc110a0cd142008fba00271d0ce1384ccbe8ed22cd9404 (42 lines).

0. A text is a Python `str`, a sequence of code points; a letter is one of the ASCII letters `a` to `z` and `A` to `Z`, and a digit one of `0` to `9`; the lowering of a text maps each of `A` to `Z` to its lower case and leaves every other code point. The statement speaks of a call `parse_url(url)` of the function defined in the module `urllib3.util.url` as imported, the one `urllib3.util` exports, with `url` of class exactly `str`. It speaks of the exception that ends the call and, where the call returns, of the `scheme`, `auth`, `host` and `port` fields of the returned `Url`; the fields `path`, `query` and `fragment`, and the steps that compute them, are outside it, and those steps are taken to return and to change none of the four. What the full match of the host-and-port pattern gives for a text, what the userinfo encode `_encode_invalid_chars(auth, _USERINFO_CHARS)` returns for a userinfo, and what the host normalisation `_normalize_host(host, scheme)` does for a host and a scheme are taken as given. `LocationParseError` is the library's class, a subclass of `LocationValueError`, of `ValueError` and of `HTTPError`, whose constructor makes its message, `Failed to parse: ` followed by the location, from the one location it is given and keeps that location as its attribute `location`. Clauses 1 to 12 stand in the order the call runs them, and each of clauses 2 to 12 speaks only of a call that no earlier clause has ended. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (13-13; 86-99; 110-124; 471-471; `src/urllib3/exceptions.py` 18-18; `src/urllib3/exceptions.py` 192-203; `src/urllib3/util/__init__.py` 19-19)
1. When `url` is empty, the call returns `Url()`, whose four fields are None, and asks none of the three functions taken as given. (499-501; 86-99; 110-124)
2. Otherwise, unless `url` starts with `/`, or with a letter followed by a run, possibly empty, of letters, digits, `+` and `-` and then by `:`, the url is prefixed with `//`, and the url of the later clauses is the url after this step. (19-19; 503-504)
3. The scheme is the text before the url's first `:` where the url starts with a letter and every code point before that `:` is a letter, a digit, `+`, `-` or `.`, and is None otherwise; the rest is the text after that `:`, or the whole url where the scheme is None. (21-28; 516-516)
4. The authority is the longest run of code points none of which is `\`, `/`, `?` or `#` that follows the first two code points of the rest where those are `//`, and is None where the rest does not start with `//`. (21-28; 516-516)
5. The scheme counts for normalisation when it is None or its lowering is `http` or `https`; a scheme that is not None is lowered, and the lowered scheme is the one the later clauses pass and return. (13-13; 517-517; 519-520; 122-123)
6. When the authority is None or empty, the userinfo, the host and the port are None; otherwise the authority is split at its last `@` into the userinfo before it and the host-and-port text after it, the userinfo being empty and the text the whole authority where it holds no `@`, and an empty userinfo is None. (522-524; 539-540)
7. With a non-empty authority the full match of the host-and-port pattern is asked for the text, and where it matches, the host is its host group and the port its port group, which is None where the pattern's colon did not match. (525-525; 534-534)
8. When it does not match, `LocationParseError` is raised, whose location is `Host `, the interpreter's `repr` of the text, ` contains invalid character ` and the `repr` of the one-code-point text of the first of the text's code points that is at most 32 or is 127, where the text holds such a code point, and is the `repr` of the text followed by ` is not a valid host or port` otherwise. (20-20; 526-533; `src/urllib3/exceptions.py` 196-203)
9. When it matches, a userinfo that is not None is replaced by the userinfo encode's answer for it where the scheme counts for normalisation and is kept as it is otherwise. (535-536)
10. An empty port group is None, a port group that is not None is read as the decimal value of its digits, and when that value is above 65535, `LocationParseError` is raised with the url of clause 2 as its location, before the host normalisation is asked. (537-538; 542-547; `src/urllib3/exceptions.py` 196-203)
11. Then the host normalisation is asked once, for the host (None where clause 6 made it so) and the lowered scheme, and an exception it raises leaves `parse_url` unchanged. (549-549)
12. When the normalisation returns, the call returns a `Url` whose `scheme` is the lowered scheme, whose `auth` is the userinfo after clause 9, whose `host` is the normalisation's answer and whose `port` is the value of clause 10, or None. (569-577; 110-124)

### What was held against the cited lines

- Each clause was read against the lines its parenthesis names, of `src/urllib3/util/url.py` unless another file
  is named: clause 0 against 13, 86-99, 110-124, 471, `src/urllib3/exceptions.py` 18, `src/urllib3/exceptions.py` 192-203 and `src/urllib3/util/__init__.py` 19; clause 1 against 499-501, 86-99 and 110-124; clause 2 against 19 and 503-504; clause 3 against 21-28 and 516; clause 4 against 21-28 and 516; clause 5 against 13, 517, 519-520 and 122-123; clause 6 against 522-524 and 539-540; clause 7 against 525 and 534; clause 8 against 20, 526-533 and `src/urllib3/exceptions.py` 196-203; clause 9 against 535-536; clause 10 against 537-538, 542-547 and `src/urllib3/exceptions.py` 196-203; clause 11 against 549; clause 12 against 569-577 and 110-124.
- Clause 0 holds the definitions of a text, a letter, a digit and the lowering, which clauses 2 to 5 use; each
  clause's line ranges stand in `citations`, not in its text.
- Clause 5: the source lowers the scheme under `if scheme:` (line 519), a test of the text not being empty, where the
  clause says "a scheme that is not None". The two agree on every url: the scheme group of `_URI_RE` (line 22)
  starts with a letter, so a scheme that is not None is never empty. The constructor lowers again (lines 122-123),
  which changes nothing on a text already lowered.
- Clause 4: `_URI_RE` ends in `$` (line 26) under `re.DOTALL` (line 27); the authority group is greedy and every text
  after it is matched by the path, query and fragment groups, so the authority is the longest run whatever the url
  ends with, a line feed included.
- The parameters' own lines (30-75, 77-81, 277-320, 361-450) and the path steps at 551-567 are cited by no clause;
  they are named beside their Not established items. Lines 120-121, the constructor's step on the path, lie inside
  the range 110-124 that clauses 0, 1 and 12 cite; no clause states what those two lines do.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from src/urllib3/util/url.py 1-30, 86-99, 110-124, 471-471, src/urllib3/exceptions.py 18-18, 192-203 and src/urllib3/util/__init__.py 19-19 of the pinned 2.8.0 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "A text is a Python `str`, a sequence of code points;" | definition |  |
| 2 | "The statement speaks of a call `parse_url(url)` of the function defined in the module `urllib3.util.url` as imported," | condition, explicit | url.py 471-471 names the function; __init__.py 19-19 the export |
| 3, first part | "It speaks of the exception that ends the call and, where the call returns, of the `scheme`, `auth`, `host` and `port` fields of the returned `Url`;" | treatment, of what the statement speaks, and what it leaves outside |  |
| 3, second part | "and those steps are taken to return and to change none of the four." | condition, explicit, what the steps outside the statement do |  |
| 4 | "What the full match of the host-and-port pattern gives for a text," | treatment |  |
| 5 | "`LocationParseError` is the library's class, a subclass of `LocationValueError`, of `ValueError` and of `HTTPError`," | condition, the process: that the name the call raises is bound to that class, the module's import of it being a line the node does not cite; that the class is a subclass of those three and what its constructor does are shown by exceptions.py 18-18, 192-203 |  |
| 6 | "Clauses 1 to 12 stand in the order the call runs them," | treatment |  |
| 7 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- A text is `List Nat`, its code points in order; a port is a `Nat`. `HostPort` is the match's answer (`noMatch`, or
  `matched host port` with the port group `none` where the colon did not match), `Norm` the normalisation's (`ok h`
  or `raised`), `Outcome` the call's end: `invalidChar t c` and `invalidHostOrPort t` (clause 8),
  `portOutOfRange u` (clause 10), `hostRaised` (clause 11), `returned scheme auth host port` (clauses 1 and 12).
- `ParsesUrl P url : Outcome → Prop` is an inductive with one constructor per exit (six exits, five outcome
  constructors: `returned` stands for clause 1's and clause 12's): `empty`, `invalidChar`, `invalidHostOrPort`,
  `portOutOfRange`, `hostRaised`, `returned`. It states the clauses by decompositions of the list:
  `PassesPrefixTest` and `Prefixed` (clause 2: the url is `47 :: _` or `c :: run ++ 58 :: _` with `c` a letter and
  each of `run` a letter, a digit, 43 or 45), `SchemeAndRest` (clause 3: the same form with 46 also allowed),
  `AuthorityOf` (clause 4: the prefix free of 92, 47, 63 and 35 after `47 :: 47 :: _`, followed by the end or by a
  stop), `lowering` (clause 5: `List.map` of `fun c => if 65 ≤ c ∧ c ≤ 90 then c + 32 else c`), `Counts`
  (clause 5), `SplitAt` (clause 6: `a = u ++ 64 :: t` with `64 ∉ t`, or `64 ∉ a`), `UserinfoOf` (clause 6),
  `Encoded` (clause 9), `PortValue` (clause 10: `List.foldl (fun a d => a * 10 + (d - 48)) 0`, a group of
  `some []` being no port), `Invalid` with `t = pre ++ c :: post` (clause 8), and `Front`, `Split` and `Reaches`,
  which collect the passing of the earlier tests. It calls none of the program's helpers.
- `parseUrl P url : Outcome` follows lines 499-577 in their order, one definition per step. The definitions it
  reaches through other definitions of the file, in the file's order, are the types `HostPort`, `Norm`, `Params`
  and `Outcome` and the definitions `isLetter`, `schemeTestChar`, `schemeChar`, `consFst`, `runToColon`, `schemeTest`, `prefixed`, `splitScheme`,
  `authorityRun`, `authorityGroup`, `lowerChar`, `lowerText`, `lowerScheme`, `normalizable`, `splitLastAt`, `nonEmpty`,
  `userinfo`, `hostPortText`, `firstInvalid`, `decimal` (with an accumulator), `dropEmptyPort`,
  `encodeUserinfo`, `normalizeStep`, `portStep`, `matchStep` and `afterPrefix`.
- `parseUrlAsked Q url : Option Outcome` follows the same steps over `Asks`: it reads `Q.hostPort` only for a
  non-empty authority, `Q.encode` only after a match, for a non-empty userinfo under a scheme that counts, and before
  the range test, and `Q.norm` only where no earlier step ended the call; the empty url gives `some` of clause 1's
  outcome with no read. `parseUrlRun` is the entry point exactly as signed, with `ask` as given.
- The entry point `parseUrlRun` reaches, through other definitions of the file and in the file's order, the types
  `HostPort`, `Norm`, `Asks` and `Outcome` and the definitions `isLetter`, `schemeTestChar`, `schemeChar`, `consFst`, `runToColon`, `schemeTest`, `prefixed`, `splitScheme`,
  `authorityRun`, `authorityGroup`, `lowerChar`, `lowerText`, `lowerScheme`, `normalizable`, `splitLastAt`, `nonEmpty`,
  `userinfo`, `hostPortText`, `firstInvalid`, `decimal` (with an accumulator), `dropEmptyPort`,
  `normalizeAsked`, `portAsked`, `encodeAsked`, `matchAsked`, `afterPrefixAsked`, `parseUrlAsked` and `ask`. Of the
  definitions either reaches, `runToColon`, `authorityRun`, `lowerText`, `splitLastAt`, `firstInvalid` and `decimal`
  each call themselves on the tail of the list they match, and `ask` calls itself on the tail of the table it
  matches; none of the others calls itself. The file holds no `partial`, no `termination_by`, no `decreasing_by`
  and no `let rec`.
- The entry point's signature: the url as its code points, the match's table keyed by texts with
  `HostPort` answers, the encode's keyed by texts with text answers, the normalisation's keyed by pairs of optional
  texts with `Norm` answers. It decodes nothing. Its arguments are plain data (lists of naturals, options, pairs and lists of
  them) but for the model's two answer kinds `HostPort` and `Norm`, which the entry point takes as they are.

## The real function's outcomes, and the constructor each maps to

Read in this order.

1. By identity: an exception that is the very object the normalisation raised is
   `hostRaised`, whatever its class and its location. The order matters: the normalisation raises
   `LocationParseError` too, and its refusal at lines 365-368 writes a location of the very form of clause 8's
   first, so that for a host the pattern matched and the normalisation refused (a reg-name holding a space, with no
   port) the exception has the class and the location `invalidChar` would have for that text, and identity alone
   tells the two exits apart.
2. Then, for an exception the normalisation did not raise, by exact class and never by subclass, and where the class
   does not decide, by the exception's `location`: `invalidChar t c` is exactly `LocationParseError` whose location
   is clause 8's first form for the text t and the one-code-point text c; `invalidHostOrPort t` is exactly
   `LocationParseError` whose location is clause 8's second form for t; `portOutOfRange u` is exactly
   `LocationParseError` whose location is u, the url after clause 2. These three forms never share a location: the
   third starts with `/` or with a letter run and its colon, the first with `Host` and a space, and the second with a
   quotation mark.
3. `returned s a h p` is a returned `Url` whose four fields are s, a, h and p, a None being `none`, a text `some` of
   its code points and the port `some` of its int.

The map from a call to the entry point's arguments: the url is the list of its code points; a match's row is the
text and `HostPort.noMatch`, or `HostPort.matched` with the host group's code points and the port group as `none` or
`some` of its code points; an encode's row is the userinfo's code points and the answer's; a normalisation's row is
the pair of its two arguments, each `none` for None and `some` of its code points for a text, and `Norm.ok` of the
answer the same way, or `Norm.raised`.

## Theorems (each over every input it names; axioms at most propext, Quot.sound, Classical.choice)

With `variable (P : Params) (Q : Asks) (url : List Nat)`:

```lean
theorem parseUrl_iff (o : Outcome) : parseUrl P url = o ↔ ParsesUrl P url o

theorem parseUrlAsked_sound (o : Outcome) (h : parseUrlAsked Q url = some o) (hA : Agrees Q P) :
    parseUrl P url = o
theorem parseUrlAsked_total : parseUrlAsked P.asks url = some (parseUrl P url)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem parseUrlRun_sound (hostPort : List (List Nat × HostPort)) (encode : List (List Nat × List Nat))
    (norm : List ((Option (List Nat) × Option (List Nat)) × Norm)) (o : Outcome)
    (h : parseUrlRun url hostPort encode norm = some o) (hC : Covers hostPort encode norm P) :
    parseUrl P url = o

theorem parseUrl_empty : parseUrl P [] = Outcome.returned none none none none
theorem parseUrlRun_empty (hostPort : List (List Nat × HostPort)) (encode : List (List Nat × List Nat))
    (norm : List ((Option (List Nat) × Option (List Nat)) × Norm)) :
    parseUrlRun [] hostPort encode norm = some (Outcome.returned none none none none)

theorem port_le (s a h : Option (List Nat)) (p : Nat)
    (hr : parseUrl P url = Outcome.returned s a h (some p)) : p ≤ 65535

theorem host_from_norm (s a h : Option (List Nat)) (p : Option Nat) (hne : url ≠ [])
    (hr : parseUrl P url = Outcome.returned s a h p) : ∃ h0, P.norm h0 s = Norm.ok h

theorem scheme_lower (s : List Nat) (a h : Option (List Nat)) (p : Option Nat)
    (hr : parseUrl P url = Outcome.returned (some s) a h p) : ∀ c ∈ s, ¬ (65 ≤ c ∧ c ≤ 90)

theorem invalidChar_first (t : List Nat) (c : Nat) (hr : parseUrl P url = Outcome.invalidChar t c) :
    P.hostPort t = HostPort.noMatch ∧ c ∈ t ∧ (c ≤ 32 ∨ c = 127) ∧
    ∃ pre post, t = pre ++ c :: post ∧ ∀ d ∈ pre, ¬ (d ≤ 32 ∨ d = 127)

theorem portOutOfRange_before_host (t : List Nat) (n : Option (List Nat) → Option (List Nat) → Norm)
    (hr : parseUrl P url = Outcome.portOutOfRange t) :
    parseUrl { P with norm := n } url = Outcome.portOutOfRange t

theorem scheme_no_dot (s : List Nat) (a h : Option (List Nat)) (p : Option Nat)
    (hr : parseUrl P url = Outcome.returned (some s) a h p) : 46 ∉ s
```

All of them close; there is no open goal. `parseUrl_iff` is the conjunction of `parsesUrl_complete`
(`ParsesUrl P url (parseUrl P url)`) and `parsesUrl_det` (`ParsesUrl P url o → parseUrl P url = o`), over the lemmas
below, which tie each step of the Prop's decomposition to the program's helper; some state both directions, some
one direction or one half:
`runToColon_some` and `colon_iff` (the run up to the first 58, for a class given as a function that does not hold
58), `schemeTest_iff`, `prefixed_iff`, `splitScheme_iff`, `authorityRun_spec`, `authorityRun_unique` and
`authority_iff`, `lowerText_eq`, `lowerScheme_eq`, `normalizable_iff`, `front_iff`, `splitLastAt_none`,
`splitLastAt_some`, `splitLastAt_of`, `split_facts`, `split_exists`, `userinfo_iff`, `encoded_iff`, `decimal_eq`,
`portValue_iff`, `firstInvalid_some`, `firstInvalid_none`, `firstInvalid_of` and `firstInvalid_of_none`; then
`reaches_norm`, `norm_complete` and `afterPrefix_complete` for the steps from the authority on. `returned_facts`
(a returned outcome on a non-empty url carries the lowered scheme, an answer of the normalisation under it, and a
port of at most 65535) serves `port_le`, `host_from_norm` and `scheme_lower`. `scheme_no_dot` uses
`splitScheme_prefixed_dot` (the scheme split of a url after clause 2 gives the test's own run, which holds no 46) and
`lowerText_dot` (the lowering makes no 46). `decide` closes three side facts about literals in
the file. `schemeTestChar_colon` (line 852, `schemeTestChar 58 = false`, its `decide` at line 854) and
`schemeChar_colon` (line 856, `schemeChar 58 = false`, its `decide` at line 858) are theorems of their own with no
variable; the third, `isLetter 47 = false`, is a step closed by `decide` at line 1436 inside the proof of
`splitScheme_slash` (line 1435). `schemeTestChar_colon` is used by `schemeChar_colon` and `schemeTest_iff`,
`schemeChar_colon` by `splitScheme_iff`, and `splitScheme_slash` by `splitScheme_prefixed_dot`; through these,
`prefixed_iff`, `front_iff`, `reaches_norm`, `parsesUrl_det`, `parsesUrl_complete`, `parseUrl_iff` and
`scheme_no_dot` rest on them. Of all of these, `parseUrl_iff` is named in the theorems block of CITATION.json (as
`join`); none of the others is. `parseUrl_empty` (line 559) and `parseUrlRun_empty` (line 561) are each closed by
`rfl` on the url `[]`, over every `P` and every three tables; neither is named in the theorems block of
CITATION.json.

The named predicate of the environment, `portsInScope`, bounds the recorded table of the match: every port group a
recorded match gives is a run of ASCII digits. No theorem takes it as a hypothesis and none is stated about it;
CITATION.json gives it no key under `theorems`.

## Parameters (each a Not established item below)

- `hostPort`: the full match of the host-and-port pattern `_HOST_PORT_RE.fullmatch` (lines 30-75), asked at line 525.
- `encode`: the userinfo encode `_encode_invalid_chars(auth, _USERINFO_CHARS)` (lines 77-81 and 277-320), asked at
  line 536.
- `norm`: the host normalisation `_normalize_host(host, scheme)` and its helpers (lines 361-450, the IDNA encode `_idna_encode`
  at 432-450 among them), asked at line 549.

## The domain

```lean
def inDomain (url : List Nat) : Bool :=
  decide (url.length ≤ 2048) && url.all (fun c => decide (c ≤ 1114111))
```

It reads the url alone. The join carries no hypothesis on the input, so no theorem ties the domain to it. The
node holds no case yet. Its two conjuncts each have a Not established item below, as does the input type
(a url not of class exactly `str`) and `portsInScope`.

The thresholds of the statement and the domain's bounds: the port's value against 65535 (65535, and 65536); the empty url against a url of one
code point; a code point of the refused text against the bound of clause 8 (32 and 33; 126, 127 and 128); the
domain's bounds, a url of 2048 code points and a url holding the code point 1114111. The node holds no case yet.

## Constants

The numerals of the Lean file, its comments aside, are 0, 10, 32, 35, 43, 45, 46, 47, 48, 57, 58, 63, 64, 65, 90, 92,
97, 104, 112, 115, 116, 122, 127, 2048, 65535 and 1114111. 0 and 10 are the decimal fold's start and base, 2048 the
domain's length bound and 65535 the port bound. The others are code points: 47, 58, 64, 92, 63, 35, 43, 45, 46, 65,
90, 97, 122, 48, 57 and 32 are the `ord` of `/`, `:`, `@`, `\`, `?`, `#`, `+`, `-`, `.`, `A`, `Z`, `a`, `z`, `0`,
`9` and the space, 127 that of the delete control, and the texts `http` and `https` are 104, 116, 116, 112 and
104, 116, 116, 112, 115; 32 is also the lowering's offset, `ord` of `a` less `ord` of `A`; 1114111 is the largest
code point a text of the interpreter can hold, its `sys.maxunicode`. Each equals what the standard library of
`Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]` gives, by `ord` and integer arithmetic, and none is
taken from the package. The file carries no `example` and holds no table taken from a data file.

## Not established

- Not established: the host-and-port match (the parameter `hostPort`): which texts the pattern `_HOST_PORT_PAT` at lines 70-74 of `src/urllib3/util/url.py`, compiled as `_HOST_PORT_RE` at line 75 and built from the patterns at 30-59, matches in full, and which host and port groups it gives (a reg-name, an IPv4 form, a bracketed IPv6 form with an optional zone; the port's leading zeros taken by the lazy run before the group, and a group of at most five digits). Work that would establish it: a node for the pattern, a regular-language model with its groups, composed with this one by a theorem that puts its function in this parameter's place.
- Not established: the `.` that the scheme class of `_URI_RE` allows at line 22 and the class of `_SCHEME_RE` at line 19 does not: no url after clause 2 reaches it, since a url whose text before its first `:` holds a `.` fails clause 2's test unless it starts with `/`, and is then prefixed, so that its scheme is None either way; no returned scheme holds a `.`, and a model whose scheme class lacks it gives the same scheme for every url after clause 2. Work that would establish it: none by cases at this release; the theorem `scheme_no_dot` states on the program that no returned scheme holds the code point 46.
- Not established: the userinfo encode (the parameter `encode`): what `_encode_invalid_chars` at lines 277-320 computes under the userinfo set `_USERINFO_CHARS` at 77-81, the case of existing percent escapes, the UTF-8 encoding with lone surrogates passed, and the escape of every other code point; the model takes it to return a text, which it does for every text at those lines, and a case in which it raised has no answer in the table's type and is reported and not counted as agreement. Work that would establish it: a node for `_encode_invalid_chars` over M-UTF8.
- Not established: the host normalisation (the parameter `norm`): what `_normalize_host` at lines 361-399 and the helpers at 402-450 (`_decode_percent_encoding`, `_normalize_host_percent_encoding`, `_normalize_zone_id_percent_encoding` and `_idna_encode`) compute and when they raise: the invalid code points, the IPv6 zone, the IPv4 test, the percent escapes and the IDNA encode, which imports a distribution outside the package at line 435. Work that would establish it: a node for `_normalize_host`, with the IDNA encode as a parameter of its own.
- Not established: the path, the query and the fragment: the steps at lines 551-567 and the constructor's rule at 120-121, which the statement takes to return and to change none of the four fields; the model has no field for them and the run does not compare them. Work that would establish it: the later node of those steps, over the same call.
- Not established: the class and the message of the exception that leaves under clause 11: the model says only that it is the normalisation's own exception. Work that would establish it: the normalisation node's outcomes.
- Not established: the location texts of clause 8: the two locations write the text, and the code point, by the interpreter's `repr`; the model carries the text and the code point, and neither the location nor the message the constructor makes from it. Work that would establish it: a model of the interpreter's `repr` of a text, as data in this node.
- Not established: a `url` that is not of class exactly `str`: a bytes object, against which the str pattern `_SCHEME_RE` at line 503 raises `TypeError` unless it is empty, an object of another class, and a subclass of `str` whose own methods differ; the model's input type holds a list of code points. Work that would establish it: an input kind for each and cases.
- Not established: the interpreter's own rules, which clauses 1 to 12 state or lean on and no cited line carries: that the truth value of a text is that it is not empty; that the interpreter's `re` matches the patterns `_SCHEME_RE`, `_HOST_INVALID_CHAR_RE` and `_URI_RE` at lines 19, 20 and 21-28 as clauses 2, 3, 4 and 8 read them, the ranges in their classes holding ASCII code points only; that `rpartition` splits at the last occurrence; that `lower` on the code points of a scheme is the ASCII lowering; that `int` reads a run of ASCII digits as its decimal value; the library's own metadata allows Python 3.10 and later (`pyproject.toml` line 41). Work that would establish it: a cited reading of the interpreter's `re` and `str` for these operations, or a model of them; for another interpreter release, the run repeated on it.
- Not established: a process in which a name of the module that the call reads at each call (`_SCHEME_RE`, `_URI_RE`, `_NORMALIZABLE_SCHEMES`, `_HOST_PORT_RE`, `_HOST_INVALID_CHAR_RE`, `_encode_invalid_chars`, `_USERINFO_CHARS`, `_normalize_host`, `Url` or `LocationParseError`) was replaced after import, other than by the run's recorders, which have their own item below. Work that would establish it: a scope clause and cases.
- Not established: that the run observes the match, the encode and the normalisation by putting recording objects in the place of the module's names `_HOST_PORT_RE`, `_encode_invalid_chars` and `_normalize_host` after import, no argument of the call carrying any of them, which changes nothing only if the library reads them where the run replaced them. Work that would establish it: recording from the interpreter's own call events.
- Not established: the exit of clause 11 as the run reads it: the exception that leaves the call under clause 11 can have the class and the form of location of clause 8's first refusal (lines 365-368 beside lines 529-532), so the public outcome alone does not tell the two exits apart, and the run takes an exception to be the normalisation's own where it is the very object the recorder at `_normalize_host` saw the normalisation raise; agreement on that exit is agreement with this reading of the library's inside at this release. Work that would establish it: recording from the interpreter's own call events, or the normalisation node's outcomes, with the class and the location of each.
- Not established: the package's own callers of `parse_url` (the pool manager, the connection pool's constructor from a url, the proxy and the request methods among them): this statement says nothing of what they do with its answer. Work that would establish it: a node for each.
- Not established: a url above 2048 code points: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: a run and a kernel replay at larger sizes.
- Not established: a code point above 1114111: no text of the interpreter holds one, so no call can be given one. Work that would establish it: none; the conjunct keeps the list type to the texts the call can be given.
- Not established: a port group that is not a run of ASCII digits: the pattern `_HOST_PORT_PAT` at lines 70-74 gives none, the model reads any group by the fold of clause 10, where the interpreter's `int` raises for some such texts and gives another value for others (a sign, a space around the digits, a digit outside ASCII), a group with a minus sign being the one kind of text for which the lower half of the range test at line 544 could fail, so that clause 10 states the upper half alone; a case whose recorded table holds one fails `portsInScope` and is recorded as outside the environment in which agreement with the library is claimed. Work that would establish it: the node for the host-and-port pattern, which would show that every port group is such a run, or an outcome for the interpreter's `int` on other texts.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited source with a proof against it, or a drawn case set of a stated size.
