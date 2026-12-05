# M-AIOHTTP-POST-URLENCODED

aiohttp's form parsing of a request body that is not multipart: what `aiohttp.web.Request.post` (defined as
`BaseRequest.post` in `aiohttp/web_request.py`, inherited unchanged) returns or raises on its first call for a request
whose content type is not `multipart/form-data`, at aiohttp 3.14.5 (the registry's sdist, sha256
`5558a7f5a05af9ecf744af91e5baefc436f93c9333e656c27ec253f9a6bbe178`).

The Lean file is `grammar/AiohttpPostUrlencoded.lean`, namespace `Assure.AiohttpPostUrlencoded`. It imports nothing.

## The statement

The clauses, their text and their citations are in `CITATION.json`; the row text in `ROWS.json` is the same clauses
in order. The clauses are written from these files of the sdist, each under its top directory `aiohttp-3.14.5/`:

- `aiohttp/web_request.py`, sha256 `00f9eddf058f708617a0bc3456b548124f8d57b99c6ab7c5aa162267f942713d`, 1029 lines;
- `aiohttp/helpers.py`, sha256 `587ef64942a5e4de725dc6ab95c91e39093312935bf7c0d619dc4517ba8c0448`, 1046 lines;
- `aiohttp/web_exceptions.py`, sha256 `0ac106f3c75020d612169925084ffb6d980bd485631e8cb97654d25501873d14`, 450 lines;
- `aiohttp/hdrs.py`, sha256 `e841e8cf3985671a53b28fe892ffb62c2ff5bf832ad3fa4f1fbadeaa8ad022e1`, 179 lines.

Each file's sha256 and line count above was recomputed on the unpacked sdist.

### How the statement was held against the cited lines

Each of the twelve clauses was read against the cited lines. No clause's text names its lines: its ranges are the
clause's entries under `citations` (a single line N written `N-N`). Read against the bytes, these points were
checked:

- clause 2's single call of `parse_content_type`: `content_type` (795) and `charset` (898) each read the first
  `Content-Type` value and parse again only when it differs from `_stored_content_type` (`aiohttp/helpers.py`
  806-822), and both read the same value in one call;
- clause 5's order: the limit is tested after each chunk is joined and before the test for an empty chunk (755-761),
  so a negative limit refuses at the first chunk, an empty one included;
- clause 9: `except ValueError` (909) catches a subclass too, and `raise ... from None` (910) sets no cause and
  suppresses the context; `_too_many_fields` (137-140) passes the text, so the default text of
  `HTTPRequestEntityTooLarge` (`aiohttp/web_exceptions.py` 319) is not used;
- clause 8: the decode (899) is outside the `try` (901-910), so its exception is not turned into the refusal.

Clause 4 stays in the statement with `multipartNotStated`, although no case in the environment reaches it: the
program answers for the branch, and the Not established item on the multipart branch says why no case reaches it.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from web_request.py 137-150, 179-201, 229-233, 740-764, 785-812 and hdrs.py 14-19, 60 of the pinned 3.14.5 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of the first call `await request.post()` on a `Request`" | condition, explicit | web_request.py 787-788 name the method; 179-194, 199-201 and 231-232 the constructor |
| 1, a phrase | "which `read` calls once with `client_max_size` where that is not zero" | shown | web_request.py 742-763 |
| 2, first part | "What `parse_content_type` answers for the header's value, the chunks the payload gives," | treatment |  |
| 2, second part | "`query_to_pairs`, where it returns, is taken to return a list of pairs of texts," | condition, what an answer is, and that `MultiDict` is built from it with no raise |  |
| 2, third part | "a call in which `parse_content_type` raises is outside the statement," | condition, explicit |  |
| 2, a phrase | "its exception leaving `post` from the read of `content_type` with no clause here," | shown | web_request.py 795-795 |
| 2, fourth part | "and a call in which `parse_content_type` gives `multipart/form-data` is outside the statement," | condition, explicit |  |
| 3 | "Clauses 1 to 11 stand in the order the call runs them," | treatment |  |
| 4 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- `Parsed`, `Decoded`, `Pairs`: the answers of the parameters. `Params`: three total functions (`parse`, `decode`, `pairs`)
  and the list of chunks `body`.
  `Asks`: the same, each answer an `Option`. `Outcome`: six constructors for the nine exits of `Posts`; `returned`
  stands for the four exits of clauses 1, 3, 6 and 11.
- `postMethods`, `urlencoded`, `multipart`, `octetStream`, `utf8`: the constant texts by their code points.
- `parsedOf`: clause 2 (an absent header gives `application/octet-stream` with no charset).
- `joined`: clause 5, the chunks before the first empty one, joined.
- The Prop: `Posts`, an inductive relation with one constructor per exit (the method outside `POST_METHODS`; the
  content type outside the three texts; `multipart/form-data`; the size refusal; the empty body; the decode's raise;
  the `ValueError`; another raise; the return), each carrying its own test and the passing of every earlier test.
  It is written from the clauses with three relations of its own: `Reads` (clause 5), `Strips` (clause 7, over the
  six bytes `strippedBytes`) and `CharsetUsed` (clause 7). `Reads` has the signature
  `Int → List (List UInt8) → Option (List UInt8) → Prop`; its first chunk stands for the bytes joined so far, so a
  chunk that is not empty and passes the limit is joined with the next chunk that is not empty (`goOn`), and an empty
  chunk or the end of the list ends the read. The Prop calls no helper of the program but `parsedOf`.
- The program: `post`, written from lines 791-913 in their order, through `afterParse` (796-913), `afterRead`
  (895-913) and `afterPairs` (902-910). The read is `readLoop`, by structural recursion on the chunks with the bytes
  joined so far as an argument, testing the limit after each chunk and before the test for an empty chunk, the end
  of the list counting as an empty chunk. The strip is `rstrip`, which drops stripped bytes from the front of the
  reversed bytes (`dropRev`, testing each byte with `isStripped`). The charset is `charsetOf`
  (`self.charset or "utf-8"`) and the `max_fields` argument is `maxArg` (`some client_max_fields` where it is above
  zero, `none` otherwise). The method is tested by `postMethods.contains` and the texts by `List` equality.
- The interface for the conformance run: `postAsked` (the program over `Asks`, through `parsedAsked`,
  `afterParseAsked` and `afterReadAsked`), `ask` (the first row whose key equals the question; no row, `none`),
  `postRun` (the entry point, `postAsked` on the tables), `Agrees`, `Params.asks` and `Covers`.
  `postAsked` reads `Q.parse h` only where the method passes and the header is `some h`, `Q.body` only after the
  content type passes and is not `multipart/form-data`, `Q.decode` only where the body read is not empty, and
  `Q.pairs` only where the decode gave a text; where a read gives `none` it returns `none`.
- Every definition the entry point reaches is by structural recursion or by no recursion: `readLoop` and `dropRev`
  on a list, `ask` on its table. No definition is `partial`, and none uses `termination_by` or `decreasing_by`.
- The Lean text holds no `set_option`, no attribute and no instance declaration, and no string or character
  literal: its six double quotes all stand inside comments.

### The entry point's arguments, where they differ from plain data

`postRun` takes the method and the header's value as code points (`List Nat`), the two limits as `Int`, and each
table's answers in this model's `Parsed`, `Decoded` and `Pairs`; the chunks are an option in place of a table,
`some` of the recorded answers in order being the one recorded row and `none` that row removed. It decodes nothing.
It differs from an entry point over plain data alone (lists of naturals, naturals, booleans, options, pairs and lists
of them) in those three answer types and in the option for the chunks.

### From a call to the entry point's arguments

- `method`: the method's code points as the request holds it;
- `header`: the code points of the header's first value, or `none` where there is no `Content-Type` header;
- `maxSize`, `maxFields`: the two integers passed to the request's constructor as `client_max_size` and
  `client_max_fields`;
- `parse`: the recorded rows of `parse_content_type`, keyed by the header's value, each answer the content type and
  the member "charset" of the mapping (or `none` where the mapping has none);
- `body`: `some` of the stand-in's recorded answers of `readany`, in order, each as its bytes;
- `decode`: the decode rows keyed by the stripped bytes and the charset clause 7 gives, the answer `text` of the
  returned text's code points or `raised`;
- `pairs`: the `query_to_pairs` rows keyed by the query's code points, the `max_fields` argument (`none` for None)
  and the encoding's code points; the answer `pairs` of the returned pairs, `valueError` for a raise of any instance
  of `ValueError` (a subclass included), `other` for any other raise. The recorded answers are classed as the
  library's own handler classes them; only the outcome of `post` is read by exact class.

### From the library's observed outcome to a constructor (by exact class, never by subclass)

- `returned l`: a returned `MultiDictProxy` whose `items()`, in order, are the pairs of `l`, each a pair of texts;
- `tooLarge m`: a raise of exactly `HTTPRequestEntityTooLarge` whose `text` is
  "Maximum request body size {m} exceeded.";
- `tooManyFields m`: a raise of exactly `HTTPRequestEntityTooLarge` whose `text` is
  "Maximum number of form fields {m} exceeded.", with `__cause__` None;
- `decodeRaised`: a raise of any other class whose record gives no place in the log (no recorded call raised that
  object), as the decode's raise does, `bytes.decode` being no recorded call;
- `pairsRaised`: a raise of any other class whose record gives, as that place, a recorded call of `query_to_pairs`
  (the very exception object that call raised, no instance of `ValueError`);
- both of the last two are read from the record alone, which carries that place, and never from the log;
- `multipartNotStated`: read from no record; no case in the environment reaches it.

## The theorems

Every theorem below is closed in the Lean file. The join is `post_iff`. The
interface theorems are `postAsked_sound`, `postAsked_total` and `postRun_sound` (with its helper `ask_mem`). The
named theorems are `tooLarge_iff`, `nonPost_empty`, `unlimited`, `chunking_irrelevant`, `fields_message` and
`negative_limit`. The last three are helpers that carry them: `readLoop_eq` (the read against `joined`),
`reads_iff` (`Reads` against the program's read) and `strips_iff` (`Strips` against the program's strip). Of
the fourteen theorems below, seven take no hypothesis: `post_iff`, `postAsked_total`, `tooLarge_iff`, `unlimited`,
`reads_iff`, `strips_iff` and `readLoop_eq`. `nonPost_empty` takes one on `method`; `negative_limit` takes them on
`method`, on the content type `Params.parse` gives for the header and on `maxSize`; `chunking_irrelevant` takes one on
`Params.body`; `fields_message` takes one on the outcome of `post`; `postAsked_sound`, `postRun_sound` and `ask_mem`
each take one on what `postAsked`, `postRun` or `ask` returned, the first two with `Agrees` or `Covers` beside it.
`decide` occurs in no proof: only in the bodies of `inDomain` and `envInScope`. Two helper lemmas are statements
about closed constants alone, closed by `simp` over the constants' unfolded values: `multipart_ne_nil` and
`multipart_ne_urlencoded`. `post_pass` uses both, and through it `post_posts`, `posts_post`, the join `post_iff`,
`tooLarge_iff`, `unlimited`, `fields_message` and `negative_limit` rest on them. `rfl` closes a step in fifteen
proofs, none of them a statement about closed constants alone. The file holds no `example`.

```lean
theorem post_iff (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int)
    (o : Outcome) : post P method header maxSize maxFields = o ↔ Posts P method header maxSize maxFields o

theorem postAsked_sound (P : Params) (Q : Asks) (method : List Nat) (header : Option (List Nat))
    (maxSize maxFields : Int) (o : Outcome) (h : postAsked Q method header maxSize maxFields = some o)
    (hA : Agrees Q P) : post P method header maxSize maxFields = o

theorem postAsked_total (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int) :
    postAsked P.asks method header maxSize maxFields = some (post P method header maxSize maxFields)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem postRun_sound (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int)
    (parse : List (List Nat × Parsed)) (body : Option (List (List UInt8)))
    (decode : List ((List UInt8 × List Nat) × Decoded))
    (pairs : List ((List Nat × Option Int × List Nat) × Pairs)) (o : Outcome)
    (h : postRun method header maxSize maxFields parse body decode pairs = some o)
    (hC : Covers parse body decode pairs P) : post P method header maxSize maxFields = o

theorem tooLarge_iff (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int)
    (m : Int) :
    post P method header maxSize maxFields = Outcome.tooLarge m ↔
    m = maxSize ∧ postMethods.contains method = true ∧
    ((parsedOf P.parse header).ctype = [] ∨ (parsedOf P.parse header).ctype = urlencoded) ∧
    maxSize ≠ 0 ∧ maxSize < ((joined P.body).length : Int)

theorem nonPost_empty (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int)
    (h : postMethods.contains method = false) :
    post P method header maxSize maxFields = Outcome.returned []

theorem unlimited (P : Params) (method : List Nat) (header : Option (List Nat)) (maxFields : Int) (m : Int) :
    post P method header 0 maxFields ≠ Outcome.tooLarge m

theorem chunking_irrelevant (P : Params) (method : List Nat) (header : Option (List Nat))
    (maxSize maxFields : Int) (h : ∀ c ∈ P.body, c ≠ []) :
    post P method header maxSize maxFields =
      post { P with body := [P.body.flatten] } method header maxSize maxFields

theorem fields_message (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int)
    (m : Int) (h : post P method header maxSize maxFields = Outcome.tooManyFields m) : m = maxFields

theorem negative_limit (P : Params) (method : List Nat) (header : Option (List Nat)) (maxSize maxFields : Int)
    (hm : postMethods.contains method = true)
    (hc : (parsedOf P.parse header).ctype = [] ∨ (parsedOf P.parse header).ctype = urlencoded)
    (hneg : maxSize < 0) : post P method header maxSize maxFields = Outcome.tooLarge maxSize

theorem reads_iff (m : Int) (cs : List (List UInt8)) (r : Option (List UInt8)) :
    Reads m cs r ↔ readLoop m cs [] = r

theorem strips_iff (body q : List UInt8) : Strips body q ↔ q = rstrip body

theorem readLoop_eq (m : Int) (cs : List (List UInt8)) (acc : List UInt8) :
    readLoop m cs acc =
      if m ≠ 0 ∧ m < ((acc ++ joined cs).length : Int) then none else some (acc ++ joined cs)
```

Open goals: none.

## The domain and the environment

`inDomain` is named under `theorems.domain` in `CITATION.json`. It reads the input alone: the method at most 64
code points, each at most 127 and none from 97 to 122; the header's value at most 1024 code points, each at most
1114111 and none from 55296 to 57343 (an absent header is not bounded); `client_max_size` and `client_max_fields`
each from minus 2 to the 63 to 2 to the 63. The join carries no hypothesis on the input, so the domain has no
theorem of its own. Each conjunct has its Not established item below.

`envInScope`, the second named predicate, is written after `inDomain`. It reads the
recorded parse rows and the recorded chunks alone, and bounds two things: no recorded parse gives
`multipart/form-data`, since that branch is not stated here; and the chunks, where recorded, are at most 64 and hold
at most 65536 bytes in all, the bound of the kernel's replay. No theorem takes it as a hypothesis: the theorems hold
of the model at every answer. A case whose rows fail it is outside the environment in which agreement is claimed,
and is not agreement.

## Thresholds

Inside the bounds, the surface has these thresholds, which the cases are to straddle: the joined length against
`client_max_size` (equal to it, and one above it, with the size refusal in a later chunk and in the first);
`client_max_size` at zero, at one and at minus one; `client_max_fields` at zero and at one (None passed, and 1
passed); and the body at zero bytes and at one. A case on each bound of `inDomain` and of `envInScope`
belongs with them. The tree holds no case list at this commit.

## Parameters

The parameters are `Params.parse` (`parse_content_type` on the header's first value), `Params.body` (the payload's
chunks, the answers of `readany` in order, taken as one answer), `Params.decode` (`bytes.decode` on the stripped body
and the charset) and `Params.pairs` (yarl's `query_to_pairs` on the query, the `max_fields` argument and the
encoding). Five theorems take a hypothesis that names a field of `Params`, each written in the theorem:
`chunking_irrelevant` on `Params.body` (no chunk is empty); `negative_limit` and `post_pass` on the content type of
`parsedOf P.parse header`, which is what `Params.parse` gives for the header's value and `octetStream` where the
header is absent; `afterRead_raised` and `afterRead_text` on what `Params.decode` gives. `postAsked_sound`,
`postRun_sound`, `parsedAsked_sound`, `afterReadAsked_sound` and `afterParseAsked_sound` take a hypothesis that the
parameters agree with the recorded answers (`Agrees`, `Covers`). Two more take a hypothesis on an outcome and name no
field: `posts_post` (that `Posts` holds of the outcome) and `fields_message` (that `post` gives
`Outcome.tooManyFields m`). No theorem's hypothesis names `Params.pairs`. Each parameter has its Not established
item below, with the lines
of the release where it lives: `parse_content_type` at `aiohttp/helpers.py` 411-423 with `EnsureOctetStream` at
386-408; `query_to_pairs` imported from yarl at `aiohttp/web_request.py` 22; the chunks at `aiohttp/streams.py`
(sha256 `14c7f018cea18a4b83bc0336a07c16e5d3e4b07479a6192893c9b3bddf43ecb7`, 771 lines) 71-106, 179-183 and
463-473; the decode a method of the interpreter's built-in `bytes`.

## Constants and the tools that produced them

The constant texts (`postMethods`, `urlencoded`, `multipart`, `octetStream`, `utf8`), the six bytes of
`strippedBytes` (the bytes that `bytes.rstrip()` with no argument removes after a letter, tried over all 256) and
2 to the 63 were recomputed with the standard library of the interpreter whose version line is
`Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`, never with aiohttp. No table here is transcribed by hand
from a data file.

## Not established

- Not established: the content-type parse: what `parse_content_type` (`aiohttp/helpers.py` 411-423) returns for a header value, through the standard library's `HeaderParser` under its `HTTP` policy and the release's own `EnsureOctetStream.get_content_type` (386-408), lower-casing and defaults included, that its `functools.lru_cache` answers a value asked before as it answered then, whether it can return the empty text, which clause 3 lets through and no case is known to reach, and whether it can raise, which would leave `post` from the read of `content_type` (795): `Parsed` holds no raise, so a case in which it raised has no row for the model to read, its equation does not close, and it is reported as a disagreement and never as agreement. Read in the release, the body of `parse_content_type` (`aiohttp/helpers.py` sha256 `587ef64942a5e4de725dc6ab95c91e39093312935bf7c0d619dc4517ba8c0448`, 411-423) holds no `raise` statement, and neither do the two functions of the release that run in its call, `EnsureOctetStream.__init__` (387-390) and `EnsureOctetStream.get_content_type` (392-408), so no `raise` statement of the release can be reached from it for any argument that is a str; whether a function of the standard library or a built-in that runs in that call (`HeaderParser.parsestr`, `get_params`, `set_default_type`, `get_default_type`, `dict` and `MappingProxyType` among them) can raise for some str is not read here. Work that would establish it: a constructor for a raise in `Parsed` and in `Outcome` with its clause, and the node M-AIOHTTP-PARSE-CONTENT-TYPE (not in the tree at this base), whose surface is that function, composed with this one by a theorem that puts its function in this parameter's place.
- Not established: yarl's `query_to_pairs` (imported at `aiohttp/web_request.py` 22; its body is not in this release): how it splits and decodes the query, how it counts fields against `max_fields`, and every cause for which it raises `ValueError`; clause 9 turns every such raise, whatever its cause, into the field-count refusal, so a `ValueError` raised for another cause reaches the caller as "Maximum number of form fields ... exceeded.". Work that would establish it: a node of yarl's `query_to_pairs` at the release the run records, composed with this one.
- Not established: the build of the `MultiDict`: the call of `query_to_pairs` and the call of `MultiDict` on its answer are one expression inside the `try` (902-908), so an instance of `ValueError` raised while the `MultiDict` is built (from an answer that is not a finished list of pairs of texts, or from an iterator that raises as it is read) is turned by the same handler into the refusal of clause 9, and any other raise there leaves `post`; clause 0 takes the answer as a list of pairs of texts from which the build raises nothing, and no case sets an answer of another form, the function being recorded and never set. Work that would establish it: a node of yarl's `query_to_pairs` that states the type it returns, and a model of multidict's `MultiDict` constructor on a list of pairs.
- Not established: the decode: which charsets the interpreter knows and which byte runs each refuses, and the class of the exception (`LookupError` for an unknown name, `UnicodeDecodeError` for a refused run); the run cannot record a method of a built-in type, so the row is the driver's own call with the same arguments. Work that would establish it: a model of the interpreter's codecs for the charsets the cases use, or a cited reading of the interpreter's source.
- Not established: the chunks: the payload's answers are set by the run, through a stand-in in the place of `readany` (`aiohttp/streams.py` sha256 14c7f018cea18a4b83bc0336a07c16e5d3e4b07479a6192893c9b3bddf43ecb7, 463-473, in the class whose statement is at 71 and whose `__slots__` are at 85-106; `set_read_chunk_size` at 179-183 changes no outcome), and are not a real peer's; the model takes the list of answers as one answer where the library made one read per chunk; a payload whose `readany` raises (a stream given an exception), waits, or gives a value that is not of class exactly `bytes` (a `bytearray`, a `memoryview`, or an instance of a subclass of `bytes`, whose own truth test line 760 of `aiohttp/web_request.py` would call), is outside the statement; so is a payload that is no instance of the release's `StreamReader`, whose `set_read_chunk_size` line 751 of that file calls before the first chunk where `client_max_size` is not zero. Work that would establish it: a model of `StreamReader` fed by the release's own HTTP parser, and cases with an exception set on the stream.
- Not established: a method or a first `Content-Type` value that is an instance of a subclass of `str`: line 791 of `aiohttp/web_request.py` tests the method for membership in `POST_METHODS`, which calls the value's own hash and comparison, and lines 810 and 819 of `aiohttp/helpers.py` compare the header's value with the stored one by the value's own `!=`, so such a value is outside the statement, and the model's text cannot hold it (a type restriction). Work that would establish it: an input kind for the class of each, and cases.
- Not established: the multipart branch, 806-894, with its own size and field tests, its file spooling and its refusal of a nested multipart: `envInScope` puts a case whose recorded parse gives `multipart/form-data` outside the environment, so no case can reach clause 4. Work that would establish it: the node M-AIOHTTP-POST-MULTIPART (not in the tree at this base).
- Not established: a second call, which returns the stored proxy (789-790), and a call after `read`, `text` or `json`, in which `read` returns the stored bytes with no size test (747). Work that would establish it: a scope clause for a request's history, with cases of call sequences.
- Not established: a `Request` made by `clone` with a new `client_max_size` or `client_max_fields`, a subclass that changes `POST_METHODS` or `post`, and a request whose `_headers` or `_payload` was replaced after construction. Work that would establish it: a scope clause and cases.
- Not established: several `Content-Type` values: the properties read the first, and the model's input holds one value. Work that would establish it: an input kind for the header list and cases.
- Not established: a method or a header value that is not a text, and a `client_max_size` or `client_max_fields` whose class is not exactly `int` (a bool, a float): the model's input types hold texts and integers. Work that would establish it: an input kind for each and cases.
- Not established: the state the call leaves: `_post` and `_read_bytes` are stored, and the payload's `set_read_chunk_size` is called with `client_max_size` where it is not zero; the model's outcome carries neither. Work that would establish it: an outcome field for the stored state and cases that call again.
- Not established: the returned object itself: the model carries the pairs a caller reads from the proxy in order, and not its class or its identity; the empty proxies of clauses 1, 3 and 6 and an empty list of pairs under clause 11 are one outcome. Work that would establish it: an outcome field for the object's class, read from the record.
- Not established: the interpreter's own rules, which clauses 1, 5, 7 and 9 lean on and no cited line carries: set membership of a text by equality, the length of a bytearray, `bytes.rstrip()` with no argument removing the six bytes of clause 7 (recomputed with the standard library of python3.14), the truth value of an int, and an int written in decimal in the two messages. Work that would establish it: a cited reading of that interpreter's source for these types.
- Not established: that `HTTPRequestEntityTooLarge`'s text is read through `text`, a property that the release's `Response` defines (`aiohttp/web_response.py` sha256 `78aa643c57d0c94b7f41b5e8b4d2e68f63aaae80d02fb2dd01278384eaf92e74`, 912 lines, 755-762: it decodes the stored `_body` with the response's charset, or with "utf-8" where there is none), read once on the raised object after the call ends, and that the two refusals of clauses 5 and 9 are told apart by that text alone, being of one class with one status; the text is the answer of that property's lines, which no clause here states, and is no instance attribute of the raised object. Work that would establish it: a statement of that property's lines, or a reading of the text from the stored `_body` among the raised object's own instance attributes.
- Not established: that a raise read as `decodeRaised` came from the decode: the record of a raise gives the place in the log of the recorded call that raised that object, or none, and never a line, and `bytes.decode` is no recorded call, so a raise from any other step that no recorded call raised (the build of the `MultiDict` among them) reads the same; and the exits of clauses 8 and 10 are told apart by the call record of `query_to_pairs` and not by the public raise, so agreement on either exit is agreement with that reading of the library's inside at this release. Work that would establish it: none in the record's form; a recorded row for the decode when a place for a method of a built-in type is ruled.
- Not established: a method above 64 code points, or a header value above 1024: the theorems hold at every length, and the bound is where agreement with the library is claimed. Work that would establish it: a run and a kernel replay with longer texts.
- Not established: a code point above 1114111 in the header's value: no Python text holds one, so no case can. Work that would establish it: none.
- Not established: a method holding a code point above 127 or one from 97 to 122 (a lower-case ASCII letter): `make_mocked_request` hands the message the method upper-cased by `str.upper` (`aiohttp/test_utils.py` sha256 2d44fcf9eb425841cc9c8aba4200e69573e09280bfcd34d9e32669d8e6cf3d98, 742), so the request built from such a case could hold another text than the case gives, and that it holds the same text for a code point above 127 would rest on the interpreter's upper-casing of every code point, which no cited line carries; the theorems hold for every text, and under clause 1 the method `post` in lower case gives the empty mapping. Work that would establish it: a build step that makes the `RawRequestMessage` and the `Request` by their own constructors, so that the request holds the case's method as given, and cases with such methods.
- Not established: a header value holding a code point from 55296 to 57343 (a surrogate): `make_mocked_request` encodes each header value to UTF-8 (`aiohttp/test_utils.py` 729-731), which raises for such a value, so the build makes no request for it; the release's own parser gives such values, decoding a header's bytes with `surrogateescape` (`aiohttp/http_parser.py` sha256 0f8ff5637605c4ec879330a9785744fc1d50e621e8c36d38d2539d3c0bf97da6, 249); the theorems hold for every text. Work that would establish it: the build step of the item before, which hands the `Request` a header value as the release's own parser gives it, a text decoded with `surrogateescape`, and cases with such values.
- Not established: a `client_max_size` below minus 2 to the 63 or above 2 to the 63: the theorems hold for every integer, and the bound is where agreement is claimed; it keeps the integer the message of clause 5 writes far inside the interpreter's limit for writing an int as text. Work that would establish it: a run and a kernel replay with larger integers.
- Not established: a `client_max_fields` below minus 2 to the 63 or above 2 to the 63: as the item before, for the message of clause 9. Work that would establish it: a run and a kernel replay with larger integers.
- Not established: a recorded parse that gives `multipart/form-data`: the branch is the node M-AIOHTTP-POST-MULTIPART's (not in the tree at this base), and such a case is outside the environment. Work that would establish it: that node.
- Not established: more than 64 chunks, or more than 65536 bytes in all: the theorems hold at every size, and the bound is the kernel replay's. Work that would establish it: a run and a kernel replay with larger bodies.
- Not established: agreement beyond the listed cases. Work that would establish it: a model of the library's cited source with a proof against it, or a drawn case set of a stated size.
