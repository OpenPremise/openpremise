# M-FASTAPI-OAUTH2-BEARER: a Lean model of fastapi's OAuth2PasswordBearer call

The node states one behaviour of one function: what an awaited call of a `fastapi.security.OAuth2PasswordBearer` instance, the class's own `__call__`, returns or raises in fastapi 0.162.0, for the value its one read of the request's `Authorization` header gives and for the `auto_error` its constructor was given. The statement is of this release's text and of a direct, awaited call of the instance, not of a route.

- Lean: `grammar/FastapiOAuth2Bearer.lean`, module `grammar.FastapiOAuth2Bearer`, namespace `Assure.FastapiOAuth2Bearer`, importing nothing. Its sha256 at the commit that carries this folder is in `CITATION.json` (`lean.sha256`).
- Release: fastapi 0.162.0, the registry's sdist, sha256 `6a22c1e2e6e32e0633ee7e170f00009a29b8228b16feb219ee42f32fd8d88a8f`, from `https://files.pythonhosted.org/packages/e9/eb/2cf8c80abf09b2800aef0a83b41066fbfda8ee5495b7a08b9d1af40f7046/fastapi-0.162.0.tar.gz`; the registry's record states the same digest.
- Cited files, inside the sdist: `fastapi-0.162.0/fastapi/security/oauth2.py` (693 lines, sha256 `4398f05b909baa6519c67cf03c17d7db3930f314432ba96ffd76634dd20a0171`), `fastapi-0.162.0/fastapi/security/utils.py` (7 lines, sha256 `13d608a1ecfe1f6935a012c4771a89122f2c575ba6ba72582a3407bd91b71516`) and `fastapi-0.162.0/fastapi/exceptions.py` (256 lines, sha256 `7d434e051748b142d4d139cef1a3418371e825ec89c57a7d515e83f3062ef652`).

## The statement

A text is a Python `str`, taken as its sequence of code points. Each clause is followed by its cited ranges (1-based, inclusive).

- **C0.** The statement speaks of the result of awaiting bearer(request), where bearer is an OAuth2PasswordBearer as its constructor returns it, OAuth2PasswordBearer(tokenUrl=t, auto_error=a) with t a str and a a bool or left out (then True), and request is a starlette HTTPConnection, of which only the header read is used. The constructor's tokenUrl, scheme_name, scopes, description and refreshUrl are read by no line of __call__. The header read, request.headers.get("Authorization"), is taken as given: it returns None or a str. str.partition, str.strip, str.lower and the comparison of two str are the interpreter's, CPython 3.14.8, whose tables are those of Unicode 16.0.0. HTTPException is the library's class of that name, a subclass of starlette's HTTPException, and its constructor hands its three arguments on unchanged; HTTP_401_UNAUTHORIZED is starlette's constant. The class defines only __init__ and __call__, so the make_not_authenticated_error an instance reaches is OAuth2's. Clause 1 comes first; clause 2 says what get_authorization_scheme_param gives for the value read and clause 3 when its scheme passes; clauses 4 to 6 are the three exits, in the order the source writes them, and each speaks only of a call that no earlier one of them has ended. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (`fastapi/security/oauth2.py` 4-4; `fastapi/security/oauth2.py` 11-11; `fastapi/security/oauth2.py` 330-330; `fastapi/security/oauth2.py` 343-399; `fastapi/security/oauth2.py` 433-544; `fastapi/exceptions.py` 6-6; `fastapi/exceptions.py` 17-17; `fastapi/exceptions.py` 45-83)
- **C1.** The first action of the call is one read of the header, request.headers.get("Authorization"), with that one constant key and no default, before auto_error is looked at, and its value is used unchanged by the split and by the test. (`fastapi/security/oauth2.py` 537-539)
- **C2.** get_authorization_scheme_param gives the pair of empty texts for a value that is None or the empty str, and otherwise the part of the value before its first U+0020 space as the scheme and the part after that space, with every leading and trailing code point for which str.isspace is true removed, as the param, so that a value holding no U+0020 space is all scheme with an empty param. (`fastapi/security/oauth2.py` 9-9; `fastapi/security/oauth2.py` 538-538; `fastapi/security/utils.py` 1-7)
- **C3.** scheme.lower() != "bearer" is false exactly when the scheme is six code points that are, in order, "b" or "B", "e" or "E", "a" or "A", "r" or "R", "e" or "E", and "r" or "R", since no other code point lowers to one of those letters or to a longer text holding one. (`fastapi/security/oauth2.py` 539-539)
- **C4.** When the value read is None or the empty str, or its scheme fails clause 3's test, and auto_error is true, the call raises the object make_not_authenticated_error() returns, an HTTPException made with status_code=HTTP_401_UNAUTHORIZED, detail="Not authenticated" and headers={"WWW-Authenticate": "Bearer"}. (`fastapi/security/oauth2.py` 539-541; `fastapi/security/oauth2.py` 401-421; `fastapi/exceptions.py` 83-83)
- **C5.** When the value read is None or the empty str, or its scheme fails clause 3's test, and auto_error is false, the call returns None. (`fastapi/security/oauth2.py` 539-543)
- **C6.** Otherwise the call returns the param of clause 2 as it is, which is the empty str where the value is the scheme alone or the scheme, a space and only white space, and of which the call asks nothing else. (`fastapi/security/oauth2.py` 544-544)

The three texts of clause 4, exactly as the make of the exception gives them (`fastapi/security/oauth2.py` 418-420): `status_code=HTTP_401_UNAUTHORIZED`, `detail="Not authenticated"` and `headers={"WWW-Authenticate": "Bearer"}`. The release gives the constant's name and no line of it gives its value; the run records the value starlette's constant has.

### Where the statement differs from the draft it started from

The source was read at every range the clauses cite: `OAuth2PasswordBearer`'s body (433-544) defines `__init__` and `__call__` and nothing else; `auto_error` defaults to `True` (507), is handed on (529-534) and stored unchanged (399); the call reads the header once (537), splits it (538), tests it (539) and has three exits (540-541, 542-543, 544); `get_authorization_scheme_param` tests its argument's truth value (`fastapi/security/utils.py` 4-5), partitions at the first space (6) and strips the rest (7). The differences found:

- every clause's text now holds no line number and no file name: the parentheses with ranges moved to the citations;
- every backtick of the draft's clause texts is dropped from the clause texts; in clauses 0, 2 and 3 that is the only difference;
- clause 1 says "the first action of the call" in place of "the first action";
- clause 4 writes the make's three arguments in the source's own form (`status_code=HTTP_401_UNAUTHORIZED`, `detail=...`, `headers=...`) and says the exception is made with them;
- clause 5 restates the test of clause 4 in full in place of "that same test", so that the sentence reads alone;
- clause 6 says "of which the call asks nothing else" in place of "of which no line asks anything else";
- the draft placed the three texts of clause 4 at lines 419-420 of `fastapi/security/oauth2.py`; the release's lines 418-420 hold them, `status_code=HTTP_401_UNAUTHORIZED` at 418, and this file quotes them from 418-420.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from fastapi/security/oauth2.py 4-4, 9-9, 11-11, 330-330, 343-399, 401-421 and 433-544, fastapi/exceptions.py 6-6, 17-17 and 45-83 and fastapi/security/utils.py 1-7 of the pinned 0.162.0 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of the result of awaiting bearer(request), where bearer is an OAuth2PasswordBearer as its constructor returns it," | condition, explicit, and what the call is handed; that auto_error left out is True is shown by oauth2.py 488-507 | oauth2.py 433-433 names the class; 442-534 is its constructor; 536-544 the call |
| 1, last part | "of which only the header read is used." | shown | oauth2.py 536-544 |
| 2 | "The constructor's tokenUrl, scheme_name, scopes, description and refreshUrl are read by no line of __call__." | shown | oauth2.py 536-544 |
| 3, first part | "The header read, request.headers.get("Authorization"), is taken as given:" | treatment |  |
| 3, second part | "it returns None or a str." | condition, what an answer is |  |
| 3, last part | "str.partition, str.strip, str.lower and the comparison of two str are the interpreter's," | condition, the interpreter's own, and the process's interpreter and its release; the calls the lines make of them are at utils.py 6-7 and oauth2.py 539-539 |  |
| 4, first part | "HTTPException is the library's class of that name," | shown, the import and the class; that the name is still so bound at the call is a condition of the process | oauth2.py 4-4, exceptions.py 17-17 |
| 4, second part | "a subclass of starlette's HTTPException, and its constructor hands its three arguments on unchanged;" | shown | exceptions.py 6-6, 17-17, 45-83 |
| 4, last part | "HTTP_401_UNAUTHORIZED is starlette's constant." | shown, the import; that the name is still so bound at the call is a condition of the process | oauth2.py 11-11 |
| 5 | "The class defines only __init__ and __call__, so the make_not_authenticated_error an instance reaches is OAuth2's." | shown, for an instance as sentence 1 has it, to which the constructors give no member of that name | oauth2.py 330-330, 343-399, 401-421, 433-544 |
| 6 | "Clause 1 comes first; clause 2 says what get_authorization_scheme_param gives for the value read" | treatment |  |
| 7 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- The parameter is the answer of the item lookup that the headers object's `get` calls with the key of line 537's read, where that `get` is inherited: `Lookup.found v`, the text it returned by its code points, or `Lookup.keyError`, its raise of `KeyError` where no header of that name is there. `Params` holds it as `lookup : Lookup`; `Asks` holds it as `lookup : Option Lookup`, `none` where it was not recorded. Why: where `get` is inherited from the interpreter's library, the run can record only the item lookup beneath it, where a header that is not there is a raise of `KeyError` and never a returned None, and a raise recorded below is not read as a value returned above by lines nobody recorded. So the parameter's type holds the raise as a raise, and this file states the one step the inherited `get` (`collections.abc.Mapping.get`, a function of the interpreter's library and not of the release) makes from the lookup's answer: the text the lookup returned, and None where the lookup raised `KeyError`, with no default given. Only the cases test that step.
- `ValueRead P v`, the Prop's side of that step: `v` is `some s` where `P.lookup = Lookup.found s`, and `Option.none` where `P.lookup = Lookup.keyError`. `mappingGet`, the program's side, written apart from it: `Lookup.found v` gives `some v`, `Lookup.keyError` gives `Option.none`. `valueRead_iff` joins the two.
- `Outcome`: `raised401` (clause 4), `returnedNone` (clause 5), `returnedParam t` (clause 6).
- The Prop, written from the clauses: `IsSpace`, `IsPartition`, `IsStripped` (clause 2), `IsBearerWord` (clause 3), `Refused` (the test clauses 4 and 5 share), `ValueRead` (the step above) and `CallsBearer`, an inductive relation with one constructor per exit, each over the value read through `ValueRead`: `raised` (clause 4: `ValueRead P v`, `Refused v` and `autoError = true`), `none` (clause 5: `ValueRead P v`, `Refused v` and `autoError = false`), and `param` (clause 6 with 2 and 3: `ValueRead P (some s)`, `s ≠ []`, `IsPartition s sc rest`, `IsBearerWord sc`, `IsStripped rest t`, giving `returnedParam t`).
- The program, written from the source's control flow and calling none of the Prop's relations: `mappingGet` (the step of the inherited `get`), `splitAtSpace` (the partition at the first 32), `dropLeadingSpaces` and `stripSpaces` (drop from the front, then from the front of the reverse, against `spaceCodes`), `truthy` (the truth value of None and of a text), `schemeParam` (`get_authorization_scheme_param`), `wordLower` and `wordUpper` (the six letters as data, lower and upper case), `matchesWord` and `isBearerScheme` (`scheme.lower() == "bearer"`, place by place), and `bearerCall`, which reads the value through `mappingGet P.lookup`, splits it, tests `not authorization or scheme.lower() != "bearer"`, and then chooses by `autoError` or returns the param. Three of them call themselves, each on the tail of its list or lists: `splitAtSpace`, `dropLeadingSpaces` and `matchesWord`; the others do not call themselves. None is `partial` and none uses `termination_by` or `decreasing_by`.
- Clause 1 is carried by `bearerCallAsked`, whose one match on `Q.lookup` is the read, first and once, and by `bearerCallRun_none`.
- `spaceCodes` is the one table the Prop and the program share.

## The interface for the conformance run

- `bearerCallAsked` is one match on `Q.lookup`: `none` gives `none` whatever `autoError` is, and `some l` gives `some (bearerCall { lookup := l } autoError)`. The one parameter is read before anything else, so the program on the answer is the same control flow.
- This node has no table: its one parameter is asked one question with the one constant key, so the entry point `bearerCallRun (autoError : Bool) (lookup : Option Lookup)` takes the answer as an option in place of a table, `some a` being the one recorded row and `none` that row removed. `ask` is defined, as the tree's lookup, and nothing in this node calls it; `bearerCallRun_sound` follows from `bearerCallAsked_sound` with no lemma about a lookup.
- Where the entry point differs from the shared list of plain data: it takes a `Bool` and the option of the recorded answer, an option of the unit's own kind `Lookup`, and decodes nothing; it takes no table (a list of pairs) for the parameter, for the reason above.

### From the library's observed outcome to a constructor (by exact class, never by subclass)

- `raised401`: a raise of exactly `fastapi.exceptions.HTTPException` with `status_code` 401 (the value the run records for starlette's `HTTP_401_UNAUTHORIZED`), `detail` "Not authenticated" and `headers` `{"WWW-Authenticate": "Bearer"}`, with no cause.
- `returnedNone`: the call returned None.
- `returnedParam t`: the call returned a value of type exactly `str` whose code points are `t`.
- Any other record reads to no constructor and is a disagreement.

### From a case to the entry point's arguments

- `autoError` is the case's `auto_error`, and `true` where the case leaves it out (the default at 507).
- The recorded function is the item lookup that the headers object's `get` calls, and its answer is recorded as a return or as a raise. The last argument is `some (Lookup.found s)` for a recorded return of a str of code points `s`, `some Lookup.keyError` for a recorded raise of exactly `KeyError` by that lookup, and `none` with no recorded row. A recorded raise is never read as a returned None: the None the call works on is the step this file states (`mappingGet`), not a recorded value. Any other recorded answer at the lookup gives no argument, and the case is a disagreement. Whether starlette's `Headers` writes `get` itself or inherits it is not read here; a row taken at `get` itself has no argument of this entry point.

## Theorems (each over every input it names; axioms at most propext, Quot.sound, Classical.choice)

All closed; none is an open goal. Names in the namespace `Assure.FastapiOAuth2Bearer`.

The section variables are `(P : Params) (Q : Asks) (autoError : Bool)`; each statement below binds those it names.

```lean
theorem valueRead_iff (v : Option (List Nat)) : ValueRead P v ↔ mappingGet P.lookup = v
```

```lean
theorem bearerCall_iff (o : Outcome) :
    bearerCall P autoError = o ↔ CallsBearer P autoError o
```

```lean
theorem bearerCallAsked_sound (o : Outcome) (h : bearerCallAsked Q autoError = some o)
    (hA : Agrees Q P) : bearerCall P autoError = o
```

```lean
theorem bearerCallAsked_total :
    bearerCallAsked P.asks autoError = some (bearerCall P autoError)
```

```lean
theorem bearerCallRun_sound (lookup : Option Lookup) (o : Outcome)
    (h : bearerCallRun autoError lookup = some o) (hC : Covers lookup P) :
    bearerCall P autoError = o
```

```lean
theorem bearerCallRun_none : bearerCallRun autoError none = none
```

```lean
theorem refused_iff :
    (bearerCall P autoError = Outcome.raised401 ∨ bearerCall P autoError = Outcome.returnedNone) ↔
    Refused (mappingGet P.lookup)
```

```lean
theorem autoError_decides_refusal :
    bearerCall P true ≠ Outcome.returnedNone ∧ bearerCall P false ≠ Outcome.raised401
```

```lean
theorem param_same_either_way (t : List Nat) :
    bearerCall P true = Outcome.returnedParam t ↔ bearerCall P false = Outcome.returnedParam t
```

```lean
theorem empty_param (sc ws : List Nat) (hb : IsBearerWord sc) (hw : ∀ c ∈ ws, IsSpace c) :
    bearerCall { lookup := Lookup.found sc } autoError = Outcome.returnedParam [] ∧
    bearerCall { lookup := Lookup.found (sc ++ 32 :: ws) } autoError = Outcome.returnedParam []
```

```lean
theorem param_unchecked (sc t : List Nat) (hb : IsBearerWord sc)
    (hh : ∀ c, t.head? = some c → ¬ IsSpace c) (hl : ∀ c, t.getLast? = some c → ¬ IsSpace c) :
    bearerCall { lookup := Lookup.found (sc ++ 32 :: t) } autoError = Outcome.returnedParam t
```

```lean
theorem absent_refused : bearerCall { lookup := Lookup.keyError } autoError = (if autoError then
    Outcome.raised401 else Outcome.returnedNone)
```

Lemmas of the join, also in the file: `splitAtSpace_isPartition`, `isPartition_unique`, `isPartition_iff` (the split is the partition, both ways), `contains_iff`, `dropLeading_prefix`, `dropLeading_head`, `dropLeading_unique`, `stripSpaces_isStripped`, `isStripped_unique`, `isStripped_iff` (the strip, both ways), `isBearerScheme_iff` (the scheme test), `refused_iff_test`, `test_false` and `bearerWord_no_space`. `valueRead_iff` joins the step of the inherited `get` on both sides, and `absent_refused` says that a lookup's raise of `KeyError` gives the refusal of clauses 4 and 5.

`CITATION.json` lists under `theorems` the prop, the function, the join, the domain and the five names of the interface; the other named theorems are the ones above.

## Parameters (each a Not established item below)

- The header read, `request.headers.get("Authorization")` (537): None or a str, read once on every call, first, with the constant key. It is the value the call computes with starlette's `Headers` and the request's raw header list inside it, defined outside the release. The model's parameter is the answer beneath it, of the item lookup that an inherited `get` calls (a text, or a raise of `KeyError`), for the reason given under "The model"; the file states the step `get` makes from that answer.

## The domain

`inDomain (_autoError : Bool) : Bool := true`. The one input a case chooses that the model reads is `auto_error`, and no value of it is excluded; the header's value is a recorded answer and no input, and the domain does not read it. The join carries no hypothesis on the input, so the domain has no theorem of its own. No conjunct bounds a size or a value; the item on a non-bool `auto_error` stands for the input type's restriction.

## Values recomputed, and the tool that made them

`spaceCodes` (29 code points) and clause 3's fact were recomputed with the host's CPython, version line `3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`, `unicodedata.unidata_version` 16.0.0, never from the package: `str.isspace` over every code point 0 to 1114111 gives exactly the 29 of `spaceCodes`; `str.strip()` removes exactly those (each alone, and each at either end of a one-letter text); and over every code point the only ones whose `str.lower()` is a non-empty part of "bearer" are 65, 97 (a), 66, 98 (b), 69, 101 (e) and 82, 114 (r), and no other code point's lowering holds one of those letters. `spaceCodes` is a table transcribed by program, not read against the interpreter's source. The Lean file holds no example.

## Not established

- Not established: The header read: what request.headers.get("Authorization") returns for a request's raw header list (which of several headers of one name, how the name is matched, how the bytes become a str), which class defines the get that answers (starlette's Headers, or a class it inherits from), and that what it returns is the value a client sent; neither starlette's source nor the request's construction is modelled, and the run records the answer. The model's parameter is the answer of the item lookup that an inherited get calls, a text or a raise of KeyError, and the model's own file states the step get makes from that answer (the item on a function outside the release). Work that would establish it: A model of the get of starlette's Headers over a raw header list at the starlette release the run pins, a further node, composed with this one by a theorem that puts its function in this parameter's place.
- Not established: An auto_error that is not a bool: the constructor stores it unchanged (399) and the test of self.auto_error at line 540 reads only its truth value; the model's input is a Bool. Work that would establish it: An input kind for an object's truth value, a truth test that raises included, and cases.
- Not established: An instance made with any other argument of the constructor, scheme_name, scopes, description or refreshUrl, or with a tokenUrl that is not a str: clause 0 speaks of an instance made with a str tokenUrl and auto_error alone, the model's input has no place for the others, and no case passes one, though no line of __call__ reads them. Work that would establish it: A scope clause on the constructor's other arguments and cases that pass each.
- Not established: A request that is not a starlette Request of an HTTP scope: a WebSocket, another HTTPConnection, or any other object whose headers.get answers; line 537 asks only for request.headers.get, the cases build the one kind, and the model's input has no place for the request's class. Work that would establish it: An input kind for the request's class, and cases of each.
- Not established: A header read that returns neither None nor a str: the model's answer type, the item lookup's, holds a text or a raise of KeyError and nothing else, and the file's own statement of the step of get makes None of the raise, and what lines 538-544 and get_authorization_scheme_param do with an answer of another type is not stated. Work that would establish it: An answer kind for another type, a clause for what the partition and strip of get_authorization_scheme_param then do, and cases whose request is an object of the case's own making.
- Not established: An instance whose auto_error or make_not_authenticated_error was replaced after construction, or a subclass that overrides __call__ or make_not_authenticated_error: the call reads each by name at every call. Work that would establish it: A scope clause and cases.
- Not established: The interpreter's own rules, which clauses 1 to 6 state or lean on and no cited line carries: the truth value of None and of a str, str.partition at the first U+0020, the set of code points str.strip() removes (the 29 for which str.isspace is true, listed in spaceCodes), and which texts str.lower() makes "bearer" (clause 3); the 29 code points and clause 3's fact were computed by program over every code point with CPython 3.14.8's own str, at Unicode 16.0.0, and are a table transcribed by program, not read against the interpreter's source; the library's own metadata allows Python 3.10 and later (requires-python = ">=3.10", pyproject.toml line 16). Work that would establish it: A cited reading of that interpreter's str methods and Unicode tables, or a model of them; for another interpreter release, the run repeated on it.
- Not established: Code points the run cannot reach: starlette makes a header value from bytes (as latin-1, by its own source, which is not read here), so every recorded value is of code points below 256, and the white-space code points above 255 in spaceCodes (5760 and above) and a scheme or param holding a code point above 255 are reached by no case. Work that would establish it: A node of get_authorization_scheme_param alone, called with any str, whose cases reach them.
- Not established: The raised object beyond what its record shows: HTTP_401_UNAUTHORIZED is starlette's constant, and the attributes status_code, detail and headers are set by starlette's constructor; neither is in the release, and the outcome is read from the recorded attributes. Work that would establish it: A model of starlette's HTTPException constructor and of its status constant at the pinned starlette release.
- Not established: What a route receives: FastAPI's dependency resolution, which awaits this call for a route that names the instance in Depends or Security, the SecurityScopes beside it, the scheme it writes into OpenAPI, and how the raised HTTPException becomes a response with its status and its WWW-Authenticate header, for an HTTP request and for a websocket. The statement is of this release's text and of a direct, awaited call of the instance, not of a route. Work that would establish it: A node for the resolution of a security dependency at this release.
- Not established: The other security classes of fastapi/security/: OAuth2.__call__, OAuth2AuthorizationCodeBearer.__call__, HTTPBase, HTTPBearer, HTTPDigest and HTTPBasic (with its b64decode and its handler), APIKeyHeader, APIKeyQuery, APIKeyCookie and OpenIdConnect, at these lines: OAuth2.__call__ at 423-430 and OAuth2AuthorizationCodeBearer.__call__ at 642-650 of fastapi/security/oauth2.py; HTTPBase.__call__ at 94-104, HTTPBasic.__call__ at 204-221, HTTPBearer.__call__ at 305-320 and HTTPDigest.__call__ at 408-423 of fastapi/security/http.py; APIKeyQuery.__call__ at 142-144, APIKeyHeader.__call__ at 230-232 and APIKeyCookie.__call__ at 318-320 of fastapi/security/api_key.py; OpenIdConnect.__call__ at 87-94 of fastapi/security/open_id_connect_url.py; no clause is written from them. Work that would establish it: One node for each, the next being HTTPBearer.__call__, whose test not (authorization and scheme and credentials) (fastapi/security/http.py 310) also asks for a non-empty credentials, its name for the part this node calls the param, which this one does not.
- Not established: The await: the coroutine is awaited once, to its end, with no cancellation, and nothing about its scheduling is stated. Work that would establish it: None planned; a ruling on an awaited call shape for CPython.
- Not established: A call in which the library read the header twice, or with another key or a default: the model takes one read with the one constant key, and such a case is void by the driver's count; the row is taken at the item lookup that get calls, and a default handed to get is not seen at that lookup, so a call that handed get a default would be recorded as a call that handed none (the next item). Work that would establish it: None while the cited lines read once; a keyed table if a release reads more; a second row recorded at get itself beside the lookup's row for the default.
- Not established: That the run observes the header read at the item lookup that the get of the headers object the handed-in request gives calls, where that get is inherited from a class of the interpreter's own library, which changes nothing only if the library reads the header there; whether starlette's Headers writes get itself or inherits it is not read here (starlette's source is not among the cited files); the recorded function is that item lookup, the recorder stands on an attribute of the object's class and not of the object, and the lookup's answer is recorded as a return of a text or as a raise of KeyError: a header that is not there is a recorded raise of KeyError, never a recorded None; the model's parameter is that answer, a raise held as a raise, and the None the call then works on is made by the lines of the inherited get (collections.abc.Mapping.get on CPython 3.14.8, which no cited line carries), whose step the model's own file states; a default handed to get is not seen; where the headers class writes get itself, no item lookup beneath it is recorded, and the entry point has no argument for a row taken at get. Work that would establish it: Recording from the interpreter's own call events, or a second row recorded at get itself beside the lookup's row.
- Not established: A function outside the release that the model's own file states: collections.abc.Mapping.get of the interpreter's library, CPython 3.14.8, the get that line 537's read reaches where the headers class inherits it; the file states its step from the item lookup's answer, the text the lookup returns and None where the lookup raises KeyError (ValueRead for the relation, mappingGet for the program), and only the cases test it. The model's parameter is the item lookup's answer and not get's because the run records the lookup beneath an inherited get, where a header that is not there is a raise of KeyError, and a recorded raise is not read as a value returned by lines that were not recorded. Work that would establish it: A model of that function from the interpreter's pinned source, or a row recorded at get itself beside the lookup's row.
- Not established: Values of the text type that are no code point: a text is a List Nat, which also holds naturals above 1114111 and the surrogate code points 55296 to 57343; what such a value means is not said, and no case holds one. Work that would establish it: A domain conjunct that bounds each value, or a type of code points.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.

## Conformance

None at this commit: no case list and no run. Every conformance field in `CITATION.json` is empty and `validated_releases` is empty.
