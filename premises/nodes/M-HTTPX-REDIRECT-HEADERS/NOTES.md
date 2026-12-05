# M-HTTPX-REDIRECT-HEADERS: a Lean model of httpx `BaseClient._redirect_headers`

File: `grammar/HttpxRedirectHeaders.lean` (module `grammar.HttpxRedirectHeaders`, namespace
`Assure.HttpxRedirectHeaders`, no imports: core only). Library and release: `CITATION.json` (PyPI `httpx` 0.28.1,
its sdist; the cited files are `httpx-0.28.1/httpx/_client.py`, `_models.py`, `_urls.py` and `_urlparse.py`).
Proposed row: `ROWS.json`.

Surface: the header rebuild of a followed redirect in `httpx.Client.send` with `follow_redirects` true: what the
method `_redirect_headers` of the class `BaseClient` (`httpx/_client.py`), which `_build_redirect_request` calls for
each redirect response, returns for a request, the redirect's URL and the redirect's method. The method is private
to its module's class: the statement is of this release's text and of a direct call.

The node has no parameter. Every function the method calls is defined in the release and stated by the clauses
(`_same_origin`, `_is_https_redirect`, `_port_or_default`, the `Headers` methods and the `URL` properties it reads),
or is the interpreter's own (`MutableMapping.pop`, which `Headers` does not override, and the `bytes` and `str`
methods the cited lines call), which a Not established item names.

## The statement

A header entry is a pair of bytes, its name and its value; an entry is named `n` when its name, lower-cased by
`bytes.lower` (which changes the ASCII capitals A to Z alone), is `n`. Lines are of `httpx-0.28.1/httpx/_client.py`
unless another file is named; every range is 1-based and inclusive.

0. The statement speaks of a call `_redirect_headers(request, url, method)` on a `BaseClient` made with no argument, in the module as imported: the function called is the one `httpx/_client.py` defines at line 546, and the instance's dictionary holds no name `_redirect_headers`. `request` is an instance of class exactly `Request`, as its constructor left it, made with a method that is of class exactly `str`, non-empty and of ASCII capitals, a URL object that is as the next sentence says, as its headers an object of class exactly `list` whose elements are each of class exactly `tuple` and of length two, both members of class exactly `bytes`, and a `ByteStream` as its `stream`, and with no other argument, so that its `method` is that str, its `url` is a new `URL` that holds the same parse as that object and so gives the same `scheme`, `host` and `port`, and its `headers` holds exactly those pairs in their order. The URL object that `request` was made with and `url` are each an instance of class exactly `URL`, as its constructor left it, made with no positional argument and with no keyword but `scheme`, `host` and `port`, from a `scheme` that is of class exactly `str` and is "http" or "https", a `host` that is of class exactly `str`, non-empty and of at most 63 characters, each a lowercase ASCII letter, a digit, a hyphen or a dot, holds a letter and does not begin "xn--", and a `port` that is absent or an int of class exactly `int` from 0 to 65535 that is not the scheme's default, so that the URL's `scheme`, `host` and `port` are those values, its `port` being None where none was given. `urlparse` raises `InvalidURL` for a `host` of more than `MAX_URL_LENGTH` characters, which is 65536, and the bound of 63 stands inside that. `method` is of class exactly `str`, non-empty and of ASCII capitals. `Headers.encoding` gives "ascii", "utf-8" or "iso-8859-1", the first of the three under which every name and value the object holds at its first read decodes, and keeps that choice. Each name the call looks up or sets is ASCII text, which the three encode to the same bytes, and each value `Headers.__getitem__` decodes is the value of an entry of the request, which the object held when the choice was made, so no choice changes an entry and no decode raises. Where no entry has the name asked for, `Headers.__getitem__` raises `KeyError` and `MutableMapping.pop` returns its default, so the call goes on. From the import of the package to the return of the call, `BaseClient._redirect_headers`, `_same_origin`, `_is_https_redirect`, `_port_or_default`, `_normalize_header_key`, `_normalize_header_value`, `urlparse` and the classes `Request`, `Headers` and `URL` with the methods and properties the cited lines call on them are the ones the release's lines define, and `MutableMapping.pop` and the `str`, `bytes`, `list` and `tuple` methods those lines call are the interpreter's, each replaced by nobody. From the making of `request` and of `url` to the return of the call nothing but the call's own lines changes `request`, its `headers`, its `url` or `url`; code that runs in that time and changes one of them, another thread's included, is left out, whatever it changes. Clauses 1 to 11 stand in the order the call runs its lines, and the call raises nothing on such an input. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (`_client.py` 189-221, 546-546; `_models.py` 67-82, 144-164, 166-200, 284-302, 383-439; `_urls.py` 77-132, 168-193, 217-231; `_urlparse.py` 29-29, 140-149, 186-188, 213-345, 348-392, 395-419, 422-444, 447-457, 482-527.)
1. The result starts as a copy of the request's header entries, in their order, each name with its letter case as given and each value unchanged, and no entry is added. (`_client.py` 550-550; `_models.py` 144-164.)
2. The redirect's URL and the request's URL have the same origin exactly when their schemes are equal, their hosts are equal and their ports-or-default are equal, a URL's port-or-default being its port where it holds one and otherwise 80 for "http" and 443 for "https". (`_client.py` 552-552, 77-80, 83-91.)
3. When the origins differ and the redirect is not the HTTPS form of the request's address, that is unless the two hosts are equal, the request's scheme is "http" with port-or-default 80 and the redirect's scheme is "https" with port-or-default 443, every entry named `authorization` is removed and the other entries keep their order. (`_client.py` 553-556, 62-74; `_models.py` 166-189, 284-302, 328-344.)
4. When the origins differ and the redirect is the HTTPS form of the request's address, every entry named `authorization` is kept. (`_client.py` 553-553, 62-74.)
5. When the origins differ, the first entry named `host` is replaced in its place by an entry whose name is `Host` and whose value is the redirect URL's netloc, every later entry named `host` is removed, and where there is no such entry the new one is appended last. (`_client.py` 559-559; `_models.py` 304-326.)
6. That netloc is the redirect URL's host, followed, where the URL holds a port, by a colon and the port in decimal. (`_client.py` 559-559; `_urls.py` 233-242; `_urlparse.py` 177-184.)
7. When the origins are the same, neither the removal of clause 3 nor the set of clause 5 runs, so every entry named `authorization` or `host` stands as clause 1 left it. (`_client.py` 552-552.)
8. When `method` differs from the request's method and is "GET", every entry named `content-length` and every entry named `transfer-encoding` is removed. (`_client.py` 561-565; `_models.py` 166-189, 284-302, 328-344.)
9. Otherwise, when `method` equals the request's method or is not "GET", those entries are kept. (`_client.py` 561-561.)
10. Every entry named `cookie` is removed, whatever the URLs and the methods. (`_client.py` 569-569; `_models.py` 166-189, 284-302, 328-344.)
11. The call returns the resulting `Headers` object, whose `raw` is the list of the remaining entries as (name, value) pairs of bytes in their order. (`_client.py` 571-571; `_models.py` 195-200.)

The cited files and their sha256 in the sdist:

- `httpx-0.28.1/httpx/_client.py`: `c43f941baefe58c91e96d00039e1868fe719d91453026d7db1647194563bff8d`
- `httpx-0.28.1/httpx/_models.py`: `e3ffc6bb2bf580bc6e6428708a6f247d036220e709f5a72b785392babbd97e6b`
- `httpx-0.28.1/httpx/_urls.py`: `757f7d551d4348e1e9828f40abb3f360ee0529dc6a2a3c32369f20adff1d1cdd`
- `httpx-0.28.1/httpx/_urlparse.py`: `640987e3b38d7e4c6bae3f8f3d88467a21e36fa0232824be00d58837838bfca6`

### Where the statement differs from the draft, and what the bytes showed

- The clause texts are the draft's sentences, with the parenthesised line references moved into the citations;
  no clause was found to disagree with the cited lines, so no behaviour was changed.
- Clause 1: the copy at line 550 is `Headers(request.headers)`, and `request.headers` is already a `Headers`, so the
  copy runs the constructor's branch for another `Headers` (`httpx/_models.py` 151-152: a list copy of the stored
  triples, the lower-cased name kept beside each name). The branch for a list of pairs (158-162) runs earlier, when
  `Request.__init__` builds `request.headers` at line 400. Both sit inside the cited range 144-164, so the
  citation is unchanged.
- Clause 5: `Headers.__setitem__` encodes the name and the value with `self._encoding or "utf-8"`
  (`httpx/_models.py` 309-310); where the removal of clause 3 did not run (the HTTPS form), no encoding has been
  chosen yet and "utf-8" is used. Both texts are ASCII in the domain, so the bytes are the same; clause 0 already
  says so ("Each name the call looks up or sets is ASCII text").
- The lookups of `__getitem__` (`httpx/_models.py` 291-297) compare the stored lower-cased name with the key's
  lower-cased encoding; `__setitem__` compares the same stored name with the `bytes.lower` of the key's encoding
  (309-316); `__delitem__` lower-cases the stored lower-cased name once more by `bytes.lower` before it compares it
  with the key's lower-cased encoding (332-337), which gives the same name, since `bytes.lower` changes nothing in a
  name it has already lower-cased. So every removal and the set read the name by `bytes.lower`, as the model's
  `named` does.
- The cited lines of `httpx/_urlparse.py` read module constants that stand outside every cited range: `urlparse`
  (213-345) reads `URL_REGEX` (106-120), `AUTHORITY_REGEX` (125-134), `USERNAME_SAFE` (66-75), `PASSWORD_SAFE`
  (76-85), `USERINFO_SAFE` (89-98), `PATH_SAFE` (55-61), `QUERY_SAFE` (49-51) and `FRAG_SAFE` (43-45);
  `encode_host` (348-392) reads `IPv4_STYLE_HOSTNAME` (154), `IPv6_STYLE_HOSTNAME` (155) and `SUB_DELIMS` (35);
  `percent_encoded` (482-494) reads `UNRESERVED_CHARACTERS` (32-34); `quote` (497-527) reads
  `PERCENT_ENCODED_REGEX` (37). The cited lines also read two names defined outside every cited range that are no
  constants: the class `ParseResult` (158, named at 186, 213 and 337) and the function `PERCENT` (478, called at
  493). No clause is written from these constants or these two names, and the citations do not name them.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from httpx/_client.py 62-74, 77-80, 83-91, 189-221, 546-546, 550-550, 552-553, 556-556, 559-559, 561-561, 564-565, 569-569 and 571-571, httpx/_models.py 67-82, 144-164, 166-200, 284-302, 304-326, 328-344 and 383-439, httpx/_urls.py 77-132, 168-193, 217-231 and 233-242 and httpx/_urlparse.py 29-29, 140-149, 177-184, 186-188, 213-345, 348-392, 395-419, 422-444, 447-457 and 482-527 of the pinned 0.28.1 archive, comment-only, docstring and blank lines apart.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call `_redirect_headers(request, url, method)` on a `BaseClient` made with no argument, in the module as imported:" | condition, explicit: what the call is handed, and the process (the module as imported) | _client.py 189-221 is the constructor; 546-546 the method's head |
| 1, last part | "the function called is the one `httpx/_client.py` defines at line 546," | shown, for an instance as the constructor's lines leave it; that it is still so at the call, and that the class still binds the name to that function, is sentence 9's condition | _client.py 189-221, 546-546 |
| 2, first part | "`request` is an instance of class exactly `Request`, as its constructor left it, made with a method that is of class exactly `str`, non-empty and of ASCII capitals," | condition, what the call is handed |  |
| 2, last part | "so that its `method` is that str, its `url` is a new `URL` that holds the same parse as that object" | shown, for the lines; that the request so made has those values follows from those lines together with this sentence's restriction of what it was made with and, for the method, the interpreter's own upper-casing of ASCII capitals | _models.py 383-439, 144-164, 67-82, _urls.py 77-132, 168-193, 217-231, _urlparse.py 186-188 |
| 3, first part | "The URL object that `request` was made with and `url` are each an instance of class exactly `URL`, as its constructor left it, made with no positional argument and with no keyword but `scheme`, `host` and `port`, from a `scheme` that is of class exactly `str` and is "http" or "https"," | condition, what the call is handed and what `request` was made with |  |
| 3, last part | "so that the URL's `scheme`, `host` and `port` are those values, its `port` being None where none was given." | shown, for the lines; that the three are those values follows from those lines together with this sentence's restriction; the patterns and character sets those lines name and the node does not cite are the release's own, by sentence 9 | _urls.py 77-132, 168-193, 217-231, _urlparse.py 140-149, 213-345, 348-392, 395-419, 482-527 |
| 4 | "`urlparse` raises `InvalidURL` for a `host` of more than `MAX_URL_LENGTH` characters, which is 65536," | shown | _urlparse.py 29-29, 213-345 |
| 5 | "`method` is of class exactly `str`, non-empty and of ASCII capitals." | condition, what the call is handed |  |
| 6 | "`Headers.encoding` gives "ascii", "utf-8" or "iso-8859-1", the first of the three under which every name and value the object holds at its first read decodes," | shown, that every bytes value decodes under the third is the interpreter's own | _models.py 166-200 |
| 7 | "Each name the call looks up or sets is ASCII text, which the three encode to the same bytes," | shown, for the names the lines hand on and for what `Headers.__getitem__` decodes; that the three encodings give ASCII text the same bytes, and that a value decodes under the encoding chosen over it, are the interpreter's own | _client.py 553-556, 559-559, 561-565, 569-569, _models.py 166-189, 284-302 |
| 8, first part | "Where no entry has the name asked for, `Headers.__getitem__` raises `KeyError`" | shown | _models.py 284-302 |
| 8, last part | "and `MutableMapping.pop` returns its default, so the call goes on." | condition, the interpreter's own, by sentence 9; the calls of it are at _client.py 553-556, 561-565 and 569-569 |  |
| 9 | "From the import of the package to the return of the call, `BaseClient._redirect_headers`, `_same_origin`, `_is_https_redirect`," | condition, the process |  |
| 10 | "From the making of `request` and of `url` to the return of the call nothing but the call's own lines changes `request`," | condition, the process, explicit in what it leaves out |  |
| 11, first part | "Clauses 1 to 11 stand in the order the call runs its lines," | treatment |  |
| 11, last part | "and the call raises nothing on such an input." | shown, for the lines of the call and of what they call; that none raises follows from those lines together with sentences 2 to 10 | _client.py 550-550, 552-552, 553-556, 559-559, 561-565, 569-569, 571-571, 62-74, 77-80, 83-91, _models.py 144-164, 166-189, 284-302, 304-326, 328-344, _urls.py 233-242, _urlparse.py 177-184 |
| 12 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- `Scheme`, `Url`, `Outcome` (with `Outcome.raw`), the six name constants and the method constant `methodGet`,
  `lowerByte`, `lowerName`, `named`,
  `portOrDefault`, `decimalAux`, `decimal`, `netloc` and `otherEntry`: the statement's vocabulary.
- The program `redirectHeaders` follows lines 550-571 in their order: the copy, the origin test
  `sameOrigin target req` (from `_same_origin`, 83-91), inside it `isHttpsRedirect req target` (from
  `_is_https_redirect`, 62-74, with its early `False` for unequal hosts) and the removal of entries named
  `authorization`, then the Host set `setHost`, the method test with its two removals (first `content-length`, then
  `transfer-encoding`), the removal of entries named `cookie`, and the return. `removeNamed` is a `List.filter`;
  `setHost` is one structural recursion. Every definition the entry point reaches is by structural recursion or has
  no recursion; `decimalAux` is structural on its fuel.
- The Prop `RedirectHeaders` is written from the clauses through its own relations: `WithoutNamed` (clauses 3, 8
  and 10), `HostReplaced` (clause 5), `PortOrDefaultIs` (clause 2), `NetlocIs` (clause 6), and the two predicates
  `SameOriginRel` and `HttpsFormRel` built from them. It calls neither `portOrDefault`, `netloc` nor any helper of
  the program. Each relation is joined to its function by one lemma: `withoutNamed_iff`, `hostReplaced_iff`,
  `portOrDefaultIs_iff`, `netlocIs_iff`, `sameOriginRel_iff` and `httpsFormRel_iff`.
- The entry point `redirectHeadersRun` is `some` of the program. It takes the unit's own kind `Scheme` for the two
  schemes beside its lists and options, and decodes nothing; this is where it differs from the shared list of plain
  data (lists of naturals, naturals, booleans, options, pairs and lists of them).
- The domain `inDomain` is written as given, with its helpers `byteOk`, `hostOk`, `portOk` and `methodOk`. No
  theorem carries it as a hypothesis.

### The outcome map

A return of an object of class exactly `httpx._models.Headers` is `Outcome.returned` with its `raw`, read once after
the call returns, each pair's two byte strings as their lists of byte values in order. A raise of any class, and a
return of any other form, is `Outcome.raised`, which the program never gives (`redirectHeaders_never_raised`), so
it is a disagreement.

### The argument map

By exact type: `reqScheme` and `scheme` are the two URLs' `scheme` keyword, "http" as `Scheme.http` and "https" as
`Scheme.https`; `reqHost` and `host` are their `host` keyword's code points; `reqPort` and `port` are `some` of
their `port` keyword, an int of class exactly `int`, or `none` where the keyword is absent; `headers` is the
request's header list, each pair of bytes as two lists of byte values; `reqMethod` is the request's method's code
points and `method` the call's third argument's. The request's `stream` is a `ByteStream` of the empty bytes and is
no argument of the entry point.

### Thresholds

- The three equalities of the origin test (clause 2): schemes, hosts, ports-or-default.
- The five conditions of the HTTPS form (clauses 3 and 4): the hosts equal, the request's scheme "http", its
  port-or-default 80, the redirect's scheme "https" and its port-or-default 443.
- The two conditions of the method test (clauses 8 and 9): the method unequal to the request's and equal to "GET".
- The domain's bounds: a port of 65535 on each URL; a header byte of 255; ports one away from each default (79, 81,
  442 and 444); a host of one letter and a host of 63 characters on each URL; a method of one letter. The case list
  is a later commit and does not yet exist, so no count of cases on a bound is given here.

### Constants and their tool

The code points of the six header names "authorization", "host", "Host", "content-length", "transfer-encoding" and
"cookie" and of the method "GET" were recomputed with the standard library's `str.encode` with "ascii", under the interpreter whose version line
is `Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`; each equals the constant in the Lean file. No table
was transcribed by hand from a data file. The Lean file holds no example.

## The theorems

All in namespace `Assure.HttpxRedirectHeaders`. The file's line
`variable (req target : Url) (headers : List (List Nat × List Nat)) (reqMethod method : List Nat)` gives each its
inputs; `redirectHeadersRun_some` and `redirectHeadersRun_sound` bind the two schemes, hosts and ports by binders of
their own and take `headers`, `reqMethod` and `method` from that line. Two carry a hypothesis:
`redirectHeadersRun_sound` (`h`, that the entry point's answer is `some o`) and `body_filter` (`hk`, that its
argument `k` is `nameContentLength` or `nameTransferEncoding`). Neither narrows the model's inputs. Each depends on
no axiom or on `propext` alone.

```lean
theorem redirectHeaders_iff (o : Outcome) :
    redirectHeaders req target headers reqMethod method = o ↔ RedirectHeaders req target headers reqMethod method o

theorem redirectHeadersRun_some (reqScheme : Scheme) (reqHost : List Nat) (reqPort : Option Nat)
    (scheme : Scheme) (host : List Nat) (port : Option Nat) :
    redirectHeadersRun reqScheme reqHost reqPort headers reqMethod scheme host port method =
      some (redirectHeaders { scheme := reqScheme, host := reqHost, port := reqPort }
        { scheme := scheme, host := host, port := port } headers reqMethod method)

theorem redirectHeadersRun_sound (reqScheme : Scheme) (reqHost : List Nat) (reqPort : Option Nat)
    (scheme : Scheme) (host : List Nat) (port : Option Nat) (o : Outcome)
    (h : redirectHeadersRun reqScheme reqHost reqPort headers reqMethod scheme host port method = some o) :
    redirectHeaders { scheme := reqScheme, host := reqHost, port := reqPort }
      { scheme := scheme, host := host, port := port } headers reqMethod method = o

theorem redirectHeaders_never_raised :
    redirectHeaders req target headers reqMethod method ≠ Outcome.raised

theorem authorization_filter :
    (redirectHeaders req target headers reqMethod method).raw.filter (named nameAuthorization) =
      if (target.scheme = req.scheme ∧ target.host = req.host ∧ portOrDefault target = portOrDefault req) ∨
         (req.host = target.host ∧ req.scheme = Scheme.http ∧ portOrDefault req = 80 ∧
          target.scheme = Scheme.https ∧ portOrDefault target = 443)
      then headers.filter (named nameAuthorization) else []

theorem host_filter :
    (redirectHeaders req target headers reqMethod method).raw.filter (named nameHost) =
      if target.scheme = req.scheme ∧ target.host = req.host ∧ portOrDefault target = portOrDefault req
      then headers.filter (named nameHost) else [(nameHostSet, netloc target)]

theorem body_filter (k : List Nat) (hk : k = nameContentLength ∨ k = nameTransferEncoding) :
    (redirectHeaders req target headers reqMethod method).raw.filter (named k) =
      if method ≠ reqMethod ∧ method = methodGet then [] else headers.filter (named k)

theorem cookie_filter :
    (redirectHeaders req target headers reqMethod method).raw.filter (named nameCookie) = []

theorem others_kept :
    (redirectHeaders req target headers reqMethod method).raw.filter otherEntry = headers.filter otherEntry
```

Each filter theorem reads the program's result through `Outcome.raw`, which gives the empty list for `raised`, so it
says what it means together with `redirectHeaders_never_raised`. The node has no parameter, so it has no asked
program and none of its two theorems: `theorems` in `CITATION.json` lists `prop`, `function`, `join`, `domain`,
`entry` and `entry_sound` and leaves `asked`, `asked_sound` and `asked_total` out. The other names above
(`redirectHeadersRun_some`, `redirectHeaders_never_raised`, `authorization_filter`, `host_filter`, `body_filter`,
`cookie_filter`, `others_kept`) are listed here. The lemmas the proofs use (the relation lemmas above,
`filter_removeNamed_of`, `filter_removeNamed_self`, `filter_setHost_of`, `filter_setHost_host` and the small
rewriting lemmas) are helpers.

Steps closed by `decide` over closed constants. `decide` closes a goal that holds no input at twelve lines of the
Lean file, seventeen uses in all: in `redirectHeaders_iff`, twice, that the Bool values `true` and `false` differ
(lines 448 and 454); in the helper lemma `named_hostSet`, that `lowerName nameHostSet = nameHost` (line 564); in
`authorization_filter`, the side conditions that `nameAuthorization` differs from `nameCookie`,
`nameContentLength`, `nameTransferEncoding` and `nameHost` (lines 620 and 626), and its last step, over the two Bool
values its case split fixed (line 633); in `host_filter`, the side conditions that `nameHost` differs from
`nameCookie`, `nameContentLength` and `nameTransferEncoding` (line 639), and its last step, over the Bool value its
case split fixed (line 646); in `body_filter`, that each of `nameContentLength` and `nameTransferEncoding` differs
from `nameCookie`, `nameAuthorization` and `nameHost` (lines 651-653), and that the two differ from each other
(line 672). `named_hostSet` is used by `filter_setHost_host` (and so by `host_filter`), by `named_hostSet_other`
(and so by `authorization_filter` and `body_filter`) and by `others_kept`. So five of the nine theorems above use
such a step: `redirectHeaders_iff`, `authorization_filter`, `host_filter`, `body_filter` and `others_kept`; the other
four, `redirectHeadersRun_some`, `redirectHeadersRun_sound`, `redirectHeaders_never_raised` and `cookie_filter`, use
none. Each such step decides a fact about the vocabulary's constants or about Bool values, and each theorem is still
stated over every input.

Open goals: none.

## Not established

- Not established: The interpreter's own rules, which clauses 0 to 11 lean on and no cited line of the release carries: that `MutableMapping.pop` with a default reads the key by the subscript and, where that finds it, deletes it, and returns the default where the subscript raises `KeyError`; that `bytes.lower` changes the ASCII capitals alone; that `str.upper` and `str.lower` leave a str of ASCII capitals, and of lowercase letters, digits, hyphens and dots, unchanged; that `encode` and `decode` with "ascii", "utf-8" or "iso-8859-1" are the identity on ASCII text; that `bytes.decode` answers the same bytes alike each time under one encoding, and raises nothing under "iso-8859-1"; that an f-string writes an int in decimal; and the list operations the cited lines use. The library's metadata allows Python 3.8 and later (`requires-python = ">=3.8"`, `pyproject.toml` line 9). Work that would establish it: A cited reading of that interpreter's source for these types, or a model of them; for another interpreter release, the run repeated on it.
- Not established: The choice `Headers.encoding` makes among its three encodings (`httpx/_models.py` 166-189): clause 0 states why no choice changes an entry and why no decode raises, the model holds no encoding, and no outcome tells the three apart; the cases hold header bytes for each of the three, and a raise that does not happen is shown by no case beyond them. Work that would establish it: The three encodings as a case split in the model with each decode stated, against a model of the interpreter's three codecs.
- Not established: A call on a `Client` or an `AsyncClient`, or on a client made with arguments: both classes take the method from `BaseClient` and neither defines its own (`httpx/_client.py` 594 and 1307 open the two classes), and the method reads nothing of the client, but every case calls it on a `BaseClient` made with no argument. Work that would establish it: Cases on a `Client` and on an `AsyncClient`, each made with and without arguments.
- Not established: A scheme other than "http" and "https": the model's `Scheme` holds two (a type restriction of the entry point's `reqScheme` and `scheme`); for "ws", "wss" and "ftp" `normalize_port` knows a default port that `_port_or_default` does not, so the origin test reads None for a URL that held its default port. Work that would establish it: An input kind for every scheme `urlparse` accepts, with both tables of default ports stated, and cases.
- Not established: A host given with capitals, in IDNA form, with characters outside ASCII, as an IPv4 or IPv6 address, of more than 63 characters, or holding characters `quote` escapes: `urlparse` and the `host` property change it, `netloc` writes an IPv6 host in brackets, and `urlparse`, which `URL.__init__` calls in the build step that makes the URL, raises `InvalidURL` for a host longer than the release's own threshold `MAX_URL_LENGTH`, 65536 characters (`httpx/_urlparse.py` 29 and 266-269; `httpx/_urls.py` 116-117), before `_redirect_headers` is called, and the model's program has no outcome for that raise: it gives `Outcome.returned` for every input and never `Outcome.raised`. Work that would establish it: A model of `encode_host`, of `quote`, of the `host` property and of the length test with its `InvalidURL`, and cases; for the length, a replay that closes an equation over a literal host of 65536 characters, a case on that threshold and one past it, and an outcome the program gives for the raise.
- Not established: A port equal to its scheme's default, which `normalize_port` turns into None, a negative port and a port above 65535. Work that would establish it: `normalize_port` stated in the model, and cases.
- Not established: A port given as a `bool` or as another subclass of `int`: `URL.__init__` accepts it by its `isinstance` test (`httpx/_urls.py` 94-105) and `urlparse` writes it with `str` (`httpx/_urlparse.py` 235-237), and the entry point's `Option Nat` cannot hold it (a type restriction). Work that would establish it: An input kind for the port keyword's class, with `normalize_port` stated, and cases.
- Not established: A scheme, a host, the request's method or `method` given as an instance of a subclass of `str`: `URL.__init__` accepts a keyword by its `isinstance` test (`httpx/_urls.py` 94-105), and the release then calls the value's own methods (`host.isascii()` and `host.lower()` at `httpx/_urlparse.py` 379 and 386, `method.upper()` at `httpx/_models.py` 398) and compares `method` as it was given (`httpx/_client.py` 561), so such a value is outside the statement, and the entry point's types cannot hold it (a type restriction). Work that would establish it: An input kind for the class of each of those values, and cases.
- Not established: A URL made from a str in place of keyword arguments, or carrying a user, a password, a path, a query or a fragment: the method reads none of them, and their parse is not stated. Work that would establish it: A model of `urlparse` for those parts, and cases.
- Not established: A header list given as str pairs, as a dict or as a `Headers` object (a type restriction of the entry point's `headers`), and a request made with no `stream` argument, whose headers `_prepare` completes with `Host` and `Content-Length` entries (`httpx/_models.py` 441-460). Work that would establish it: A model of the `Headers` constructor's other branches and of `Request.__init__` with `_prepare`, and cases.
- Not established: A method or a request method of other characters: `Request` upper-cases the request's method and the method's own argument may be any str. Work that would establish it: An input kind for a method as any str, with `str.upper` stated, and cases.
- Not established: The headers the redirect request is sent with: `_build_redirect_request` (`httpx/_client.py` 475-492, which calls the method at line 482) makes a `Request` from the result, with the client's cookies, which can add a `Cookie` entry through `Cookies.set_cookie_header` (`httpx/_models.py` 403-404), and, where `_redirect_stream` returns None, through `_prepare` (`httpx/_models.py` 441-460), which can add `Host` and `Content-Length` entries; the method `_redirect_method` chooses (`httpx/_client.py` 494-515), the URL `_redirect_url` builds (517-544) and the body `_redirect_stream` keeps are not stated; nor are the loop of `Client._send_handling_redirects` (964-999, which calls `_build_redirect_request` at line 988 for a response whose `has_redirect_location` is true, whether or not `follow_redirects` is true), its count against `max_redirects`, its event hooks, and the flow of the `Auth` object that `_send_handling_auth` runs on the response after the redirects (`httpx/_client.py` 930-962). Work that would establish it: One further node for each of `_redirect_method`, `_redirect_url` and `_redirect_stream`, then one for `_build_redirect_request` joined to this one, then one for `Client.send` with `follow_redirects` true.
- Not established: The method is private to its module's class: the statement is of this release's text and of a direct call, and a later release may change it without notice. Work that would establish it: The run repeated at each release named.
- Not established: The calls the method makes from its own frame: nothing but a reading of the cited lines shows that the method calls nothing outside them; no run has listed the calls made from its frame. Work that would establish it: A trace, in a run of the release, of the calls made from the method's frame, with the files the interpreter opened and the lines run.
- Not established: The reading of a record that is not a return of a `Headers` whose `raw` is a list of pairs of byte strings, which reads to `Outcome.raised`: no listed case reaches that arm, since no case of the domain raises, so no case shows it right. Work that would establish it: The run's report of which arms of the reading were reached, and a case the library answers with a raise once the domain holds one.
- Not established: A request URL's host outside the domain's form (`hostOk reqHost`): empty, holding a capital or a character other than a lowercase ASCII letter, a digit, a hyphen or a dot, holding no letter, beginning "xn--", or longer than 63 characters: the theorems hold for every list, and the form is where agreement is claimed, because only for such a host are the `host` property and the keyword given equal and the netloc free of brackets; the bound of 63 is a size bound, set so that a case on it stays a literal the kernel evaluates, and it stands inside the release's own threshold `MAX_URL_LENGTH`, 65536 characters (`httpx/_urlparse.py` 29 and 266-269), past which `urlparse` raises `InvalidURL` while `URL.__init__` makes the URL, before `_redirect_headers` is called, and the model's program has no outcome for that raise: it gives `Outcome.returned` for every input and never `Outcome.raised`. Work that would establish it: The item on hosts; for the length, a replay that closes an equation over a literal host of 65536 characters, a case on that threshold and one past it, and an outcome the program gives for the raise.
- Not established: A request URL's port above 65535 or equal to its scheme's default (`portOk reqScheme reqPort`): the theorems hold for every natural; a default port is held by the URL as None, which the model's input cannot tell from an absent one, and no TCP port is above 65535. Work that would establish it: The item on ports.
- Not established: The redirect URL's host outside the domain's form (`hostOk host`), for the same reason as the request's. Work that would establish it: The item on hosts.
- Not established: The redirect URL's port above 65535 or equal to its scheme's default (`portOk scheme port`), for the same reason as the request's; a port on the bound 65535 is written by clause 6 in five digits. Work that would establish it: The item on ports.
- Not established: A header byte of 256 or more (the conjunct over `headers`): the model's list of naturals can hold one and a byte string cannot. Work that would establish it: None beyond this conjunct; a case holds the byte 255, on the bound.
- Not established: A request method outside the form (`methodOk reqMethod`): empty or holding a character other than an ASCII capital, where `Request` upper-cases it and the method's test compares the upper-cased text. Work that would establish it: The item on methods.
- Not established: A method outside the form (`methodOk method`): empty or holding a character other than an ASCII capital, which the method compares as given. Work that would establish it: The item on methods.
- Not established: A header list that is an instance of a subclass of `list`, a pair that is not of class exactly `tuple`, and a name or a value that is an instance of a subclass of `bytes`: clause 0 leaves each out; `_normalize_header_key` keeps such a name as given (`httpx/_models.py` 67-71) and the release then calls the name's own `lower` (162), which the clauses do not state. Work that would establish it: A statement over the value's own methods, with cases.
- Not established: Code that changes the request, its headers, its URL or the redirect's URL while the call runs, and a name of the cited lines bound again after import: clause 0 leaves each out, whatever it changes. Work that would establish it: A statement of the call over the state at each of its steps, with cases.
- Not established: A `request` that is an instance of a subclass of `Request`, a URL object or a `url` that is an instance of a subclass of `URL`, an instance of either class changed after its constructor returned, and an instance its constructor did not make, which `Request.__setstate__` can fill for a `Request` (`httpx/_models.py` 508-512): clause 0 leaves each out; the cited lines read `headers`, `url` and `method` on the request and `scheme`, `host`, `port` and `netloc` on a URL (`httpx/_client.py` 550-561 and 62-91), the release reads on the URL object `request` was made with its class and its `_uri_reference`, on which it calls `copy_with` (`httpx/_urls.py` 116-119, `httpx/_urlparse.py` 186-188), and what a subclass, a changed instance or an instance its constructor did not make gives for those reads the clauses do not state. Work that would establish it: An input kind for such an instance, with what each read gives, and cases.
- Not established: A request made with a further argument (`params`, `cookies`, `content`, `data`, `files`, `json` or `extensions`), and a URL made with a positional argument or with a keyword other than `scheme`, `host` and `port`: clause 0 leaves each out; a `params` that is not None has the constructor make the request's `url` by `URL(url, params=params)` in place of `URL(url)` (`httpx/_models.py` 399), whose lines set the `query` keyword the URL is made with from it (`httpx/_urls.py` 107-114), a truthy `cookies` has the constructor evaluate `Cookies(cookies).set_cookie_header(self)` (`httpx/_models.py` 403-404), and a positional text or a `netloc` keyword can give a URL a host or a port that the `host` and `port` keywords did not give (`httpx/_urlparse.py` 240-242, 298-321). Work that would establish it: An input kind for each, with what the constructor makes of it, and cases.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
