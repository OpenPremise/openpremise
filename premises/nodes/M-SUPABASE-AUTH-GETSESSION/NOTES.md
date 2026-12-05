# M-SUPABASE-AUTH-GETSESSION: a Lean model of auth-js `getSession` reading the session back from storage

File: `grammar/SupabaseAuthGetSession.lean` (module `grammar.SupabaseAuthGetSession`, namespace
`Assure.SupabaseAuthGetSession`, no imports: core only). Library and release: `CITATION.json` (npm
`@supabase/auth-js` 2.118.0, the registry tarball; the cited files are `package/dist/main/GoTrueClient.js`,
`package/dist/main/lib/constants.js` and `package/dist/main/lib/helpers.js` inside it). Proposed row: `ROWS.json`.

Surface: What `GoTrueClient.prototype.getSession()` (`dist/main/GoTrueClient.js`, the CommonJS build) hands back on the path with no custom lock, where it returns what the private method `__loadSession` returns: the first read of the stored entry, the shape test on what was read, the removal of an entry that fails it, the test of the stored expiry instant against the clock with a margin of 90 seconds, the one refresh call made inside that margin, and, after a refresh whose answer carries an error, the second read of the stored entry and its own test against the clock: whether the session handed back is the stored object itself, the answer of a refresh, or none.

## The statement

Each clause is followed by its cited ranges (file below `package/dist/main/`, lines 1-based and inclusive). In
CITATION.json the ranges are the citations and the text is the sentence alone.

- C0. The statement speaks of a call `client.getSession()` on a client the package's own `GoTrueClient` constructor returned, as required from the package's main entry, with `persistSession` true and a `storage` adapter of the caller's whose `isServer` member is absent or falsy, and with no `lock`, no `userStorage` and `debug` left false, so that `getSession` takes its path with no lock, `_debug` calls nothing, and `_hydrateSessionUser` returns the very object it is given. The call is made after the client's `initializePromise` has fulfilled, and `throwOnError` is true or false. A storage read is what the package's `getItemAsync` fulfils with when `__loadSession` calls it with the client's `storage` and `storageKey`, at its first call and, in clause 8, at its second; what the adapter's own `getItem` gives and what `JSON.parse` makes of it inside `getItemAsync` are not stated. A value one storage read returns is taken by its kind: null; a number, a string or a boolean; or an object or an array, of which only whether each of the three keys `access_token`, `refresh_token` and `expires_at` is in it, the member under `expires_at` and the member under `refresh_token` are read, the last only to be handed to the refresh call `_callRefreshToken` and never tested. The member under `expires_at` is taken as falsy (null, false or the empty string) or as a number with an integer value, zero, which is falsy, included; the member under `refresh_token` is taken as null or as a string, by its text. A storage read, the clock's reading and the refresh call's answer are taken as given; the refresh call fulfils with an object or rejects, and the removal by `_removeSession` fulfils. Here an object is a plain object, as an object literal or `JSON.parse` makes one, whose members are data members and whose prototype is the runtime's `Object.prototype` with no member added to it; an array is as an array literal makes one; a number, a string and a boolean are primitive values; and the client is an object the package's own `GoTrueClient` constructor made, of no subclass of it, on which `getSession` and each method the cited lines call resolve to the methods the release's own lines define, on the prototype it inherits from, those methods being as those lines made them, and each field they read holds what the constructor's own lines put there. Clause 1 comes first; clauses 2, 3 and 5 to 11 stand in the order of the exits of `__loadSession` as its lines stand, and each of them speaks only of a call that no earlier one of them has ended; where one test has two branches that exit at lines apart, as the test of the refresh answer's error member has, the test decides first and its false branch exits last, so clauses 8 to 10 speak of its true branch and clause 11 of its false branch, whose exit is the last of the six; clause 4 says what the shape test of clauses 3 and 8 holds of a value. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call. (GoTrueClient.js 2415-2428; GoTrueClient.js 2513-2580; GoTrueClient.js 2587-2601; GoTrueClient.js 323-328; GoTrueClient.js 25-25; GoTrueClient.js 27-27; GoTrueClient.js 98-98; GoTrueClient.js 157-157; GoTrueClient.js 165-165; GoTrueClient.js 169-169; GoTrueClient.js 195-195; GoTrueClient.js 205-211; GoTrueClient.js 249-269.)
- C1. The call hands back exactly what `__loadSession` fulfils with, or rejects with what it rejects with, since on the path with no lock `_useSession` passes that result to a callback that returns its argument. (GoTrueClient.js 2415-2428; GoTrueClient.js 2494-2507.)
- C2. The first action is the first storage read, under the client's `storageKey`, and when it gives null the call fulfils with `{ data: { session: null }, error: null }` and removes nothing, whatever the clock and the refresh call would answer. (GoTrueClient.js 2521-2523; GoTrueClient.js 2532-2533.)
- C3. Otherwise, when the value read fails the shape test of clause 4, the stored entry is removed by `_removeSession` and the call then fulfils with `{ data: { session: null }, error: null }`. (GoTrueClient.js 2523-2533.)
- C4. A value passes the shape test exactly when its type is object, it is not null, and each of the keys `access_token`, `refresh_token` and `expires_at` is in it by the `in` operator, whatever the members under them hold. (GoTrueClient.js 4059-4066.)
- C5. Otherwise, when the stored `expires_at` member is falsy, the call fulfils with the first read's own object as `data.session` and `error` null, with no clock reading and no refresh call. (GoTrueClient.js 2540-2546; GoTrueClient.js 2587-2601.)
- C6. Otherwise the clock is read once, and when `expires_at * 1000` less that reading is not below `EXPIRY_MARGIN_MS`, which is 90000, the call fulfils with the first read's own object as `data.session` and `error` null and makes no refresh call; a difference equal to 90000 is outside the margin. (GoTrueClient.js 2540-2546; GoTrueClient.js 2587-2601; lib/constants.js 6-13.)
- C7. Otherwise the refresh call `_callRefreshToken` is made once, with the first read's `refresh_token` member, and when it rejects the call rejects with what it rejected with. (GoTrueClient.js 2547-2547.)
- C8. Otherwise, when the error member of the refresh call's answer is truthy, the stored entry, which the refresh call can remove or save anew through the storage adapter between the two reads, is read a second time, and when that value is truthy, passes the shape test of clause 4, has a truthy `expires_at` member and, the clock read a second time, that member times 1000 is above the second reading, the call fulfils with the second read's own object as `data.session` and `error` null; a product equal to the reading does not pass. (GoTrueClient.js 2548-2548; GoTrueClient.js 2563-2571; GoTrueClient.js 2587-2601; GoTrueClient.js 313-318; GoTrueClient.js 4273-4276; GoTrueClient.js 4316-4316; GoTrueClient.js 4418-4418; GoTrueClient.js 4432-4432; lib/helpers.js 132-134; lib/helpers.js 154-156.)
- C9. Otherwise, when that error member is truthy and `throwOnError` is false, the call fulfils with `{ data: { session: null }, error }` whose error is the refresh call's answer's own error member. (GoTrueClient.js 2548-2548; GoTrueClient.js 2573-2573; GoTrueClient.js 313-318.)
- C10. Otherwise, when that error member is truthy and `throwOnError` is true, the call rejects with the refresh call's answer's own error member, which `_returnResult` throws. (GoTrueClient.js 2548-2548; GoTrueClient.js 2573-2573; GoTrueClient.js 313-318.)
- C11. Otherwise the error member of the refresh call's answer is falsy, and the call fulfils with `{ data: { session }, error: null }` whose session is the answer's own `data` member, and `_returnResult` throws nothing since the error is null. (GoTrueClient.js 2547-2548; GoTrueClient.js 2575-2575; GoTrueClient.js 313-318.)

### What was held against the cited lines

Each clause was read against the lines its citations name, in `package/dist/main/` of the 2.118.0 tarball:

- C0: GoTrueClient.js 2415-2428; GoTrueClient.js 2513-2580; GoTrueClient.js 2587-2601; GoTrueClient.js 323-328; GoTrueClient.js 25-25; GoTrueClient.js 27-27; GoTrueClient.js 98-98; GoTrueClient.js 157-157; GoTrueClient.js 165-165; GoTrueClient.js 169-169; GoTrueClient.js 195-195; GoTrueClient.js 205-211; GoTrueClient.js 249-269; GoTrueClient.js 180-180; lib/helpers.js 136-153.
- C1: GoTrueClient.js 2415-2428; GoTrueClient.js 2494-2507.
- C2: GoTrueClient.js 2521-2523; GoTrueClient.js 2532-2533.
- C3: GoTrueClient.js 2523-2533.
- C4: GoTrueClient.js 4059-4066.
- C5: GoTrueClient.js 2540-2546; GoTrueClient.js 2587-2601.
- C6: GoTrueClient.js 2540-2546; GoTrueClient.js 2587-2601; lib/constants.js 6-13.
- C7: GoTrueClient.js 2547-2547.
- C8: GoTrueClient.js 2548-2548; GoTrueClient.js 2563-2571; GoTrueClient.js 2587-2601; GoTrueClient.js 313-318; GoTrueClient.js 4273-4276; GoTrueClient.js 4316-4316; GoTrueClient.js 4418-4418; GoTrueClient.js 4432-4432; lib/helpers.js 132-134; lib/helpers.js 154-156.
- C9: GoTrueClient.js 2548-2548; GoTrueClient.js 2573-2573; GoTrueClient.js 313-318.
- C10: GoTrueClient.js 2548-2548; GoTrueClient.js 2573-2573; GoTrueClient.js 313-318.
- C11: GoTrueClient.js 2547-2548; GoTrueClient.js 2575-2575; GoTrueClient.js 313-318.

What those lines show:

- The null test at line 2523 uses `!==`, so only null (and no other falsy value) is clause 2's; `currentSession` is
  set only to an object, so the test at line 2532 is false exactly after a passed shape test (C3); the margin test at
  line 2541 is `<`, so a difference equal to 90000 is outside (C6); the second read's last test at line 2567 is `>`,
  so a product equal to the reading does not pass (C8); `_returnResult` throws only where `throwOnError` and the
  result's `error` are both truthy (lines 313-318), so the exits at 2568-2571 and 2575, whose error is null, never
  throw (C8, C11). `EXPIRY_MARGIN_MS` is line 13 of `lib/constants.js`, the product of
  `AUTO_REFRESH_TICK_THRESHOLD` (line 9, 3) and `AUTO_REFRESH_TICK_DURATION_MS` (line 6, 30 * 1000).
- Of clause 8's "when that value is truthy": a stored value read second that is a scalar fails either the
  truthiness test at line 2564 or the shape test at 2565; both end at the exit at 2573, so the model's `scalar` kind
  needs no truthiness of its own.

The statement holds twelve clauses, C0 to C11.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from dist/main/GoTrueClient.js 25-27, 98-98, 157-157, 165-165, 169-169, 180-180, 195-195, 205-211, 249-269, 313-328, 2415-2428, 2513-2601, 4057-4067 and dist/main/lib/helpers.js 132-156 of the pinned 2.118.0 archive.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1 | "The statement speaks of a call `client.getSession()` on a client the package's own `GoTrueClient` constructor returned," | condition, explicit, with what the constructor was handed | GoTrueClient.js 2415-2428 name the method |
| 1, last part | "so that `getSession` takes its path with no lock, `_debug` calls nothing," | shown | GoTrueClient.js 2415-2428, 323-328, 2587-2601, 98-98, 157-157, 169-169, 205-211, 249-269 |
| 2 | "The call is made after the client's `initializePromise` has fulfilled," | condition, the process, and what the constructor was handed |  |
| 3, first half | "A storage read is what the package's `getItemAsync` fulfils with when `__loadSession` calls it" | definition, the two calls stand in GoTrueClient.js 2513-2580; `getItemAsync` is helpers.js 136-153 |  |
| 3, second half | "what the adapter's own `getItem` gives and what `JSON.parse` makes of it inside `getItemAsync` are not stated." | treatment |  |
| 4, first part | "A value one storage read returns is taken by its kind:" | treatment, the kinds named are those `JSON.parse` can make, which is the runtime's own |  |
| 4, second part | "of which only whether each of the three keys `access_token`, `refresh_token` and `expires_at` is in it," | shown | GoTrueClient.js 2513-2580, 4059-4066 |
| 5 | "The member under `expires_at` is taken as falsy (null, false or the empty string)" | condition, what a storage read holds |  |
| 6, first half | "A storage read, the clock's reading and the refresh call's answer are taken as given;" | treatment |  |
| 6, second half | "the refresh call fulfils with an object or rejects, and the removal by `_removeSession` fulfils." | condition, what an answer is |  |
| 7, first part | "Here an object is a plain object, as an object literal or `JSON.parse` makes one," | definition, it says which values count as an object, and so is a condition on the answers and on the process: nothing added to `Object.prototype` |  |
| 7, second part | "and the client is an object the package's own `GoTrueClient` constructor made, of no subclass of it," | condition, the process |  |
| 8 | "Clause 1 comes first; clauses 2, 3 and 5 to 11 stand in the order of the exits of `__loadSession` as its lines stand," | treatment |  |
| 9 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- Types: `Exp` (`falsy`, `num n`), `Arg` (`null`, `str s`), `Stored` (`absent`, `scalar`,
  `obj hasAccess arg exp`), `Refresh` (`ok`, `err`, `raised`), `Outcome` (eight constructors), each deriving `Repr`
  and `DecidableEq`; `Params` and `Asks` hold functions and derive nothing.
- The Prop: `ValidShape` (clause 4), `InsideMargin` (clause 6) and `LoadsSession P throwOnError`, an inductive
  relation on `Outcome` with nine constructors, two of them for `fresh`, and its clause number in each constructor's
  doc comment: `empty` (C2), `removed` (C3), `freshUnset` (C5: the expiry member falsy or zero), `freshAhead` (C6: a
  nonzero member at least 90000 ahead), `refreshRaised` (C7), `kept` (C8), `failed` (C9), `thrown` (C10) and
  `refreshed` (C11). Clause 5 and clause 6 are two constructors of the one outcome `fresh`. Each constructor carries
  the earlier tests' results. The Prop calls no definition of the program.
- The program: `loadSession` follows lines 2521-2575 in their order: the first read and its null test, the
  shape test (`shapeOf`, from `_isValidSession`), the expiry member's truthiness, the margin test, the refresh call
  at the first read's `refresh_token` member (`refreshStep`), the second read and its four tests (`secondStep`), and
  the flag at the exit where the second read does not keep (`failOut`, from `_returnResult`). The two clock
  readings are `P.now 0` and `P.now 1`.
- `loadSessionAsked` follows the same control flow over `Asks`, through `refreshStepAsked` and `secondStepAsked`:
  `Q.read 0` first; `Q.now 0` only where the first read passes the shape test with a nonzero integer member;
  `Q.refresh` only inside the margin and only at the first read's `refresh_token` member; `Q.read 1` only where the
  refresh answer is `err`; `Q.now 1` only where the second read passes the shape test with a nonzero integer member.
  Where a read gives `none` it returns `none`.
- The entry point is `loadSessionRun`: three tables, the storage reads and the clock readings keyed by occurrence
  and the refresh call keyed by its argument, each read with `ask` (first row whose key equals the question; no row,
  `none`; no default). It takes this node's own kinds (`Stored`, `Arg`, `Refresh`), integers and, inside an `Arg`, a
  `String`, and decodes nothing: its arguments are these kinds, not lists of naturals.
- The definitions the entry point `loadSessionRun` reaches through other definitions of the file, in the file's
  order: `shapeOf`, `failOut`, `secondStepAsked`, `refreshStepAsked`, `loadSessionAsked` and `ask`. `ask` calls
  itself on the tail of the list it matches; the other five do not call themselves. The file holds no `partial`, no
  `termination_by`, no `decreasing_by` and no `let rec`.
- The file holds no double quote.

## The domain and the environment

- `inDomain (_throwOnError : Bool) : Bool := true`. The domain does not read the flag, and no value of the
  flag is excluded. The stored text, the `fetch` stub and the instant reach the model only as recorded answers, which
  are observations and not inputs, so the domain has no conjunct and no conjunct item. The join carries no
  hypothesis on the input.
- `recordedInRange read now`: a recorded integer expiry member between minus and plus 2 to the 40
  (1099511627776) and a recorded clock reading between minus and plus 2 to the 50 (1125899906842624). It bounds the
  recorded storage and clock rows, the environment in which agreement is claimed; no declaration of the file names
  it, and `CITATION.json` has no key for it under `theorems`. The largest value the cited lines form within the
  bounds is 2 to the 40 times 1000 plus 2 to the 50, 2225411534618624, below 2 to the 53, 9007199254740992.
- The clock's reading, four sentences. Its type and form: the reading is a number with an integer value, a count of
  milliseconds, the model's `Int`; a stand-in for the clock answers in that type and form, and a case on the real
  clock shows it. Its count: the call reads the clock at most twice, once at line 2541 and once at line 2567, and the
  model asks each read by its occurrence, so a case records each read as its own row. Its bound: `recordedInRange`
  holds a recorded reading between minus and plus 2 to the 50 and a recorded integer expiry member between minus and
  plus 2 to the 40, the kernel evaluates it on each case's recorded tables, and a case whose tables fail it is outside
  the environment in which agreement is claimed and is no agreement, while the join and every named theorem hold for
  every integer and carry no hypothesis on them. Set or observed: in every case but those on the real clock a run
  sets the reading, and the Not established item on the clock says that it is set and not observed.
- Constants: 90000 (3 * 30 * 1000), 2 to the 40, 2 to the 50, 2225411534618624 and 2 to the 53 are each the
  value that CPython gives for its expression, version line `Python 3.14.8 (main, Oct  1 2026, 15:42:08) [GCC 13.3.0]`.

## Parameters

- The storage read, `Params.read : Nat -> Stored`, by occurrence: 0 is the call at line 2521, 1 the call at line 2563
  (`getItemAsync`, `lib/helpers.js` lines 136-152, read by name on the module object `helpers_1` bound at line 8 of
  `GoTrueClient.js` and set at line 153 of `lib/helpers.js`). The model that would close it: a model of `JSON.parse`
  over the adapter's text and a pin of the adapter (first Not established item).
- The clock, `Params.now : Nat -> Int`, by occurrence: 0 at line 2541, 1 at line 2567 (`Date.now`). Closed by a
  recording of the runtime's own clock (third item).
- The refresh call, `Params.refresh : Arg -> Refresh`, asked by its one argument, the first read's `refresh_token`
  member: `_callRefreshToken`, defined at line 4191, which calls `_refreshAccessToken`, defined at line 4021.
  Closed by a model of those two methods and of the server (fourth and fifth items).
  Clause 8's half-sentence on the writes that
  can stand between the two reads cites the lines of `_callRefreshToken` that make them: the save at 4273 (made at
  line 4418 of `_saveSession` through `setItemAsync`, `lib/helpers.js` 132-134), the removal that undoes it at
  4274-4276, and the removal at 4316 (made at line 4432 of `_removeSession` through `removeItemAsync`, `lib/helpers.js`
  154-156).
- `_removeSession` (lines 4421-4439), called at line 2529, is no parameter: its answer is discarded and clause 0
  takes it to fulfil.
- The theorems that take a hypothesis naming the parameters are `loadSessionAsked_sound` (`Agrees Q P`),
  `loadSessionRun_sound` (`Covers read now refresh P`) and `fresh_ignores_refresh` (`loadSession P throwOnError =
  Outcome.fresh`), and, among the helpers, `secondStepAsked_sound` (`Agrees Q P`) and `loadSession_of_inside`
  (`ValidShape (P.read 0) a (some e)` and `InsideMargin e (P.now 0)`); each hypothesis is written in the theorem's
  signature.

## The outcome map (the library's observed outcome to a constructor, by identity and exact value)

- `empty`: fulfils with an object whose `data.session` is null and `error` is null, with no call of the recorder on
  `_removeSession` and no call of the refresh call's recorder.
- `removed`: the same value, after exactly one call of the recorder on `_removeSession` and with no refresh call (that
  recorder also counts the removal `_callRefreshToken` makes of its own at line 4316).
- `fresh`: fulfils with `error` null and a `data.session` that is the very object the first recorded read returned.
- `kept`: fulfils with `error` null and a `data.session` that is the very object the second recorded read returned
  (two reads parse anew, so the two objects are distinct).
- `refreshed`: fulfils with `error` null and a `data.session` that is the very `data` member of the refresh call's
  recorded answer.
- `failed`: fulfils with `data.session` null and an `error` that is the very error member of the refresh call's answer.
- `thrown`: rejects with that very error member.
- `refreshRaised`: rejects with the very value the refresh call rejected with.

A recorded storage read maps to its kind: null is `Stored.absent`; a value whose `typeof` is number, string or
boolean is `Stored.scalar`; an object or an array is `Stored.obj a r e`, where `a` says whether `access_token` is in
it by the `in` operator, `r` is `none` where `refresh_token` is not in it, `some Arg.null` for null and
`some (Arg.str s)` for a string of text s, and `e` is `none` where `expires_at` is not in it, `some Exp.falsy` for
null, false or the empty string, and `some (Exp.num n)` for a number with an integer value n, the negative zero as 0;
any other member under either key has no kind, and the reader program refuses the case. The refresh call's recorded
argument maps to an `Arg` by the same rule, and the refresh table's one row is that key with the kind of the
recorded answer: `ok` for an answer whose error member is falsy, `err` for one whose error member is truthy, `raised`
for a rejection.

## Theorems

All close; none is an open goal. Statements as in the file:

```lean
theorem loadSession_iff (P : Params) (throwOnError : Bool) (o : Outcome) :
    loadSession P throwOnError = o ↔ LoadsSession P throwOnError o

theorem loadSessionAsked_sound (P : Params) (Q : Asks) (throwOnError : Bool) (o : Outcome)
    (h : loadSessionAsked Q throwOnError = some o) (hA : Agrees Q P) : loadSession P throwOnError = o

theorem loadSessionAsked_total (P : Params) (throwOnError : Bool) :
    loadSessionAsked P.asks throwOnError = some (loadSession P throwOnError)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem loadSessionRun_sound (P : Params) (throwOnError : Bool) (read : List (Nat × Stored))
    (now : List (Nat × Int)) (refresh : List (Arg × Refresh))
    (o : Outcome) (h : loadSessionRun throwOnError read now refresh = some o) (hC : Covers read now refresh P) :
    loadSession P throwOnError = o

theorem loadSessionRun_none (throwOnError : Bool) (read : List (Nat × Stored)) (now : List (Nat × Int))
    (refresh : List (Arg × Refresh))
    (h : ask read 0 = none) : loadSessionRun throwOnError read now refresh = none

theorem fresh_iff (P : Params) (throwOnError : Bool) :
    loadSession P throwOnError = Outcome.fresh ↔
    ∃ a e, P.read 0 = Stored.obj true (some a) (some e) ∧
      (e = Exp.falsy ∨ ∃ n, e = Exp.num n ∧ (n = 0 ∨ 90000 ≤ n * 1000 - P.now 0))

theorem removed_iff (P : Params) (throwOnError : Bool) :
    loadSession P throwOnError = Outcome.removed ↔
    P.read 0 ≠ Stored.absent ∧ ∀ a e, P.read 0 ≠ Stored.obj true (some a) (some e)

theorem fresh_ignores_refresh (P : Params) (throwOnError : Bool) (r : Arg → Refresh)
    (h : loadSession P throwOnError = Outcome.fresh) :
    loadSession { P with refresh := r } throwOnError = Outcome.fresh

theorem thrown_iff (P : Params) (throwOnError : Bool) :
    loadSession P throwOnError = Outcome.thrown ↔
    throwOnError = true ∧ loadSession P false = Outcome.failed

theorem kept_iff (P : Params) (throwOnError : Bool) :
    loadSession P throwOnError = Outcome.kept ↔
    ∃ a, (∃ e, P.read 0 = Stored.obj true (some a) (some e) ∧ InsideMargin e (P.now 0)) ∧
      P.refresh a = Refresh.err ∧
      ∃ b m, P.read 1 = Stored.obj true (some b) (some (Exp.num m)) ∧ m ≠ 0 ∧ P.now 1 < m * 1000
```
The theorems write out on each signature the binders `(P : Params)`, `(Q : Asks)` and `(throwOnError : Bool)` that a
`variable` line would give, each where the theorem uses it.

The file's other theorems, helpers to those above: `shapeOf_some`, `shapeOf_eq_some`, `shapeOf_none`,
`validShape_some`, `insideMargin_iff`, `secondStep_kept`, `secondStep_cases`, `loadSession_sat`,
`loadSession_of_inside`, `secondStepAsked_sound`, `secondStepAsked_total`. `insideMargin_iff` is used by no other
declaration of the file.

Proof lines of the file that close a side fact about literals by `simp` or `rfl` (no proof line uses `decide`; the
file's `decide` stand only in the body of `recordedInRange`, at lines 237 and 239). Two of them stand in
`loadSession_iff`, which the `theorems` block of `CITATION.json` names as `join`: lines 420 and 426, each a `rfl`
after the two rewrites of its line, that `failOut false` is `Outcome.failed` and that `failOut true` is
`Outcome.thrown`. The other 21 stand each in a theorem that the block does not name:

- by `simp`, that two constructors differ: line 267 (`shapeOf_none`: `some` is not `none`); lines 297, 302, 310 and
  313 (`secondStep_kept`: `Outcome.failed` and `Outcome.thrown` are not `Outcome.kept`); line 366
  (`loadSession_sat`, the same); line 523 (`ask_mem`: `none` is not `some`);
- by `rfl`, that `shapeOf` of a stored value of a given kind is `none`: lines 270, 271 and 273 (`shapeOf_none`);
- by `rfl`, that a constructor or a literal equals itself: line 329 (`secondStep_cases`: `Outcome.kept`); lines 345
  and 348 (`loadSession_sat`: `Exp.falsy`, `Exp.num 0`); lines 369 and 371 (`loadSession_sat`: `false`, `true`);
  lines 564, 565, 572, 573 and 575 (`fresh_iff`: `Exp.falsy`, `Exp.num 0`, `0`); line 608 (`thrown_iff`: `false`).

Lines 368 and 370 (`loadSession_sat`) use the same two facts about `failOut` on the way, by `simp only [failOut]`,
and close no goal; they are not in the list.

## Open goals

None.

## Limits

- Not established: The storage read, a parameter: what `getItemAsync` (`package/dist/main/lib/helpers.js` lines 136-152) gives for the adapter's text, the adapter's `getItem` (line 137) and `JSON.parse` (line 142) being outside the model. `__loadSession` reads `getItemAsync` by name at each of its two calls, on the module object `helpers_1` that line 8 of `package/dist/main/GoTrueClient.js` binds and on which line 153 of `package/dist/main/lib/helpers.js` puts it; the writes that can stand between the two reads are made through `setItemAsync` (`package/dist/main/lib/helpers.js` lines 132-134) and `removeItemAsync` (lines 154-156). At the first read its answer is recorded and not set. At the second read, in the cases whose `fetch` stub wrote the entry, it is a value the case set to stand for another writer, set and not observed. In the cases that reach the second read (`package/dist/main/GoTrueClient.js` line 2563) on a set clock with a refresh answer carrying an error that `_callRefreshToken` does not retry, that read's answer follows from a reading the run set, since while the refresh call runs its reads of the clock are answered with the case's first set reading, and whether `_callRefreshToken` then keeps the entry or removes it (lines 4310-4317) turns on its read of the clock at line 4311. In the cases whose `fetch` stub writes the entry and answers with a session, the entry is left as the stub wrote it (lines 4247-4262) whatever the reading. Work that would establish it: A model of the ECMAScript `JSON.parse` over the text the adapter returns, and a pin of the storage adapter at its own release; for the second read, a model of `_callRefreshToken`'s own reads of the clock and of its keeping or removing of the entry.

- Not established: The store is the run's stand-in: a failing read, a slow one and another writer's timing are not observed of a real store. Work that would establish it: A run against a real store, or a model of the store's side.

- Not established: The clock, a parameter: that `Date.now` (read at `package/dist/main/GoTrueClient.js` lines 2541 and 2567) returns the host's time in whole milliseconds. The reading is set by the run in every case but those on the real clock, and so it is set and not observed. Work that would establish it: Recording from the runtime's own call events; the instant is the host's, and a run can only record it.

- Not established: The refresh call, a parameter: what `_callRefreshToken` (`package/dist/main/GoTrueClient.js` line 4191 on, calling `_refreshAccessToken` at line 4021 on) does, what a successful one writes to storage, and what the auth server answers. Its answer is recorded at its kind only, under its one argument as the key, and the outcome names the answer's own members by identity. In a run that answer follows from what the run's stand-in for the server was told to say, so it is set by the run and not observed, in every case that reaches the refresh, but for those whose argument is falsy, which `_callRefreshToken` rejects before any request (lines 4193-4195); the cases reach only the refresh results those set answers produce. Work that would establish it: A model of `_callRefreshToken` and `_refreshAccessToken` at this release and a pin of the server's refresh endpoint as a premise; for the set answer, a recorded exchange with a real server, or a model of the server's side.

- Not established: `_callRefreshToken` itself (the request it sends and how it reads the response) is not modelled here; it is this node's parameter. Work that would establish it: A node of its own for that method, whose parameter is the server reached through the caller's `fetch`, its rows keyed by the request the library made.

- Not established: The input type of the refresh call's argument: a `refresh_token` member of another kind, a number, a boolean, an object or an array, or a string holding a lone surrogate, which the model's `String` cannot hold. Line 2547 of `package/dist/main/GoTrueClient.js` hands any of them to `_callRefreshToken`, whose answer turns on its argument (a falsy one is refused at lines 4193-4195, and line 4212 compares it with a cached failure's); the model's key kind, `Arg`, holds none of them, and the reader program refuses such a case. Work that would establish it: A key kind for each, with the identity by which line 4212 compares two objects stated, and cases.

- Not established: The exits read through a recorder: the public return alone does not tell `empty` from `removed`, which leave by one exit with one value (`package/dist/main/GoTrueClient.js` lines 2532-2533), nor either of them from a call that leaves at line 2575 with a refresh answer whose `data` member is null. The outcome map reads them from the count kept by the recorder on `_removeSession`, a function clause 3 states, and from the call record of the refresh's recorder, so agreement on these exits is agreement with that reading of the library's inside at this release. Work that would establish it: An observation of the removal through the adapter's own `removeItem`, with a model of `_removeSession` (lines 4421-4439) that ties the two, and the run repeated at each later release.

- Not established: The input type of the expiry member: an `expires_at` member of another kind, a number with a part below one, a non-empty string, true, an object or an array, which the multiplication at `package/dist/main/GoTrueClient.js` lines 2541 and 2567 converts by the language's own rules; the model's answer kind `Exp` holds none of them. Work that would establish it: An answer kind for each, with ECMAScript's conversion to a number stated, and cases.

- Not established: The input type of the flag: a `throwOnError` setting that is not a boolean. Line 195 of `package/dist/main/GoTrueClient.js` copies the setting and line 314 reads its truthiness; the model's input is a `Bool`. Work that would establish it: An input kind for any value, with truthiness stated.

- Not established: A client with a custom `lock` (`package/dist/main/GoTrueClient.js` lines 205-211), whose call runs through `_acquireLock` at lines 2417-2424; a `userStorage` (lines 262-264) or a storage whose `isServer` is truthy, under which `_hydrateSessionUser` replaces the object's `user` member (lines 2588-2599); `debug` set, under which `_debug` calls the client's `logger` (lines 323-328). Work that would establish it: A model of each path, and cases.

- Not established: A call made before `initializePromise` has fulfilled, or one whose `initializePromise` rejected: `initialize` (`package/dist/main/GoTrueClient.js` line 347 on) and `_recoverAndRefresh` (line 4084 on) may read, refresh or remove the stored entry first. Work that would establish it: A model of those methods at this release.

- Not established: A rejection of `_removeSession` (`package/dist/main/GoTrueClient.js` lines 4421-4439), of the adapter's `getItem` (outside the `try` of `getItemAsync`), or a refresh that fulfils with null or undefined, which the destructuring at line 2547 refuses: each would end the call with a rejection the model has no outcome for. A refresh that fulfils with a number, a string or a boolean is outside clause 0 too, and line 2547 reads both members of such an answer as undefined. Work that would establish it: An outcome for each, a model of `_removeSession` and of `_notifyAllSubscribers`, and cases.

- Not established: A process in which the module's `getItemAsync`, the global `Date.now`, `EXPIRY_MARGIN_MS`, `Object.prototype` or a method of the instance was replaced or changed other than as the run's own recorders do, or in which another call on the same client ran between the two reads: each is read by name at every call. Work that would establish it: A scope clause and cases.

- Not established: The ESM build `package/dist/module/GoTrueClient.js`, whose bytes differ from the CJS build's. Work that would establish it: A normalised comparison of the cited functions, and the run repeated on it.

- Not established: Any release of the package but 2.118.0: the statement is written from the lines of 2.118.0 alone. Work that would establish it: That release's own registry tarball pinned, its lines cited, and its own statement, in its own node.

- Not established: The language's own rules, which clauses 0 to 11 state or lean on and no cited line carries: `typeof`, the `in` operator on an object or an array whose prototype is unchanged, truthiness, `!==` against null, the multiplication, subtraction and comparison of doubles, exact for the integers `recordedInRange` admits, the awaiting of a promise and the destructuring of an object. Work that would establish it: A cited reading of the runtime's ECMAScript edition for these, or a model of them; for another runtime release, the run repeated on it.

- Not established: A stored value or a refresh answer that is an object with an accessor member, a proxy, an object whose prototype is not the runtime's `Object.prototype` as it stands, or a wrapper object in the place of a primitive: the model's kinds cannot hold it, and a cited test or read would run code that is not the release's; a type restriction. Work that would establish it: An input kind for it and cases.

- Not established: A client of a subclass of `GoTrueClient`, or one on which `getSession` or a method the cited lines call does not resolve to the release's own method as the release's lines made it (a member assigned on the client, on its prototype or on a prototype that one inherits from, deleted from one of them, or changed in place, before or after construction), or one of whose fields was assigned after construction: clause 0 leaves it out. Work that would establish it: A scope clause and a statement for each.

- Not established: A recorded integer `expires_at` member below minus 2 to the 40 or above 2 to the 40: the theorems hold for every integer, and the bound is where agreement with the library is claimed; it takes in every count of seconds up to some thirty thousand years from 1970 and keeps the product with 1000 that lines 2541 and 2567 of `package/dist/main/GoTrueClient.js` form, and its difference with a reading inside the bound, exact in double arithmetic. Work that would establish it: A model of double arithmetic on these lines, and a run and a kernel replay with larger members.

- Not established: A recorded clock reading below minus 2 to the 50 or above 2 to the 50: the theorems hold for every integer reading, and the bound is where agreement with the library is claimed; it takes in every count of milliseconds the real clock gives for many thousand years from 1970 and keeps the difference at line 2541 and the comparison at line 2567 of `package/dist/main/GoTrueClient.js` exact; a case whose tables fail `recordedInRange` is recorded as outside the environment in which agreement with the library is claimed and not as agreement. Work that would establish it: A model of double arithmetic on these lines, and a run and a kernel replay with larger readings.

- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
