# M-MSAL-AUTH-CODE-FLOW: a Lean model of the callback checks of msal `acquire_token_by_auth_code_flow`

File: `grammar/MsalAuthCodeFlow.lean` (module `grammar.MsalAuthCodeFlow`, namespace `Assure.MsalAuthCodeFlow`, no
imports: core only). Library and releases: `CITATION.json` (PyPI `msal` 1.39.0 and 1.37.0, each its own sdist; the
cited files are `msal-<release>/msal/application.py`, `msal-<release>/msal/oauth2cli/oauth2.py`,
`msal-<release>/msal/oauth2cli/oidc.py` and `msal-<release>/msal/oauth2cli/__init__.py`). Proposed rows: `ROWS.json`,
one per release, both premised, with the same statement text.

Surface: ConfidentialClientApplication.acquire_token_by_auth_code_flow (inherited from ClientApplication; msal/application.py): the checks it makes on the callback of a sign-in, through the chain of methods of that name in _ClientWithCcsRoutingInfo, in Client of msal/oauth2cli/oidc.py and in Client of msal/oauth2cli/oauth2.py: the state test against the flow, the choice between the code and the error the callback carries, the error dict built without a redemption, and the test of the nonce claim of the returned id_token_claims against the hash of the flow nonce; the redemption of the code and the hash of the nonce are parameters.

The 1.39.0 files end their lines with a carriage return and a line feed and the 1.37.0 files with a line feed alone;
lines are counted on the line feed in both. Each of the 47 cited ranges of 1.39.0 holds the same text as the range
its 1.37.0 citations list in the same place, once the carriage returns are taken out.

## The statement

Each clause below is the text of CITATION.json; its lines follow it, 1.39.0 first and then 1.37.0.

- **C0.** The statement speaks of a call acquire_token_by_auth_code_flow(auth_code_flow, auth_response) on a ConfidentialClientApplication constructed with no client_capabilities, with scopes left at None and no keyword argument, so that the data check that opens the method reads an empty dict and passes, _merge_claims_challenge_and_capabilities returns the flow's popped claims_challenge unchanged, and the scope test refuses nothing. auth_code_flow is a dict whose member "state" is absent, None or a str, whose key "nonce" is absent or holds a str of code points below 128, whose key "code_verifier" is absent or holds a str, whose members "redirect_uri" and "claims_challenge" are each absent, None or a str, whose member "scope" is absent, None or a list of strs, and whose member "max_age" is absent or None, the empty dict among such flows; where its "state" is true and equal to the callback's, it holds both "nonce" and "code_verifier". auth_response is a dict whose members "state", "code", "error", "error_description" and "error_uri" are each absent, None or a str, and whose member "client_info" is absent, None or the empty str. A str is true when it is not empty, and an absent member reads as None, which is false. The redemption's answer under the key clause 4 gives and the hash's answer for the flow's nonce are taken as given, and this much is taken of them: the redemption raises or returns a dict; a dict it returns has a str for every key and holds no key "refresh_in"; its members "_msalruntime_telemetry" and "_msal_python_telemetry", where it holds them, are each a value a JSON parse gives, with every value inside it such a value too, which json.dumps writes; its member "id_token_claims", where it holds that key, is None, a bool, a number, a str, a list or a dict, the kinds a JSON parse gives, and so is the member "nonce" of such a dict; the hash returns a str. Here a dict, a list, a str, a bool and a number are of the interpreter's own classes dict, list, str, bool, int and float exactly, and of no subclass of them; and the application is an instance of the class ConfidentialClientApplication and of no subclass, on which acquire_token_by_auth_code_flow and each method the cited lines call resolve to the functions the release's own lines define under those names, on that class or on a class it inherits from, those functions being as those lines made them, and the same holds of self.client, which clause 1 names. The names the cited lines read from their own modules and from the interpreter's builtins are bound as the release's own lines and the interpreter bind them, and the objects so bound are as those lines and the interpreter made them. ValueError, RuntimeError and AttributeError are the interpreter's own classes. Clauses 1 to 10 stand in the order the call runs them, and each of clauses 2 to 10 speaks only of a call that no earlier one of them has ended. Each sentence of this clause that says something is so of the call, of the process the call is made in, or of an answer the call is given, and that the cited lines do not themselves show, is a condition: the statement speaks only of calls of which each is so, and says nothing of any other call.
  - 1.39.0: msal/application.py 68-76, 220-220, 232-232, 270-270, 306-306, 683-683, 1232-1233, 1282-1282, 1288-1288, 1290-1294, 2607-2607; msal/oauth2cli/oauth2.py 601-601, 603-611, 612-614, 616-629; msal/oauth2cli/oidc.py 304-304, 310-310.
  - 1.37.0: msal/application.py 56-64, 183-183, 195-195, 233-233, 269-269, 638-638, 1158-1159, 1208-1208, 1214-1214, 1216-1220, 2489-2489; msal/oauth2cli/oauth2.py 593-593, 595-603, 604-606, 608-621; msal/oauth2cli/oidc.py 262-262, 268-268.
- **C1.** acquire_token_by_auth_code_flow passes both dicts to self.client.obtain_token_by_auth_code_flow, self.client being the _ClientWithCcsRoutingInfo the constructor built, whose method sets no routing header, the callback holding no true "client_info", and hands them to the method of its parent class, Client of the module msal.oauth2cli.oidc, which hands them to the method of its own parent, Client of the module msal.oauth2cli.oauth2, before it does anything else.
  - 1.39.0: msal/application.py 13-13, 229-241, 770-771, 1002-1013, 1038-1038, 1285-1295; msal/oauth2cli/__init__.py 3-3; msal/oauth2cli/oidc.py 186-186, 300-301; msal/oauth2cli/oauth2.py 347-347.
  - 1.37.0: msal/application.py 12-12, 192-204, 717-718, 928-939, 964-964, 1211-1221; msal/oauth2cli/__init__.py 3-3; msal/oauth2cli/oidc.py 153-153, 258-259; msal/oauth2cli/oauth2.py 339-339.
- **C2.** When the flow's "state" is false, ValueError is raised with the message "state missing from auth_code_flow", whatever the callback holds and whatever else the flow lacks, the empty dict included, and nothing is asked of either parameter.
  - 1.39.0: msal/oauth2cli/oauth2.py 601-608.
  - 1.37.0: msal/oauth2cli/oauth2.py 593-600.
- **C3.** Otherwise, when the flow's "state" is not equal to the callback's, an absent callback state included, ValueError is raised with the message "state mismatch: " followed by the flow's state, " vs " and the callback's state, each as format writes it, and nothing is asked of either parameter.
  - 1.39.0: msal/oauth2cli/oauth2.py 609-611.
  - 1.37.0: msal/oauth2cli/oauth2.py 601-603.
- **C4.** Otherwise, when the callback's "code" is true, the redemption is asked once, under a key of that code and of each argument the call passes from the flow, as it passes it: the flow's "redirect_uri" and its "scope" (the call's own scope being None), each None where the flow lacks it, its "code_verifier", and, as the "claims" of data, its popped "claims_challenge", None where the flow lacks it; the headers the call also hands the redemption are not in the key, and an exception the redemption raises leaves the call unchanged.
  - 1.39.0: msal/oauth2cli/oauth2.py 615-629; msal/application.py 1285-1285, 1288-1294.
  - 1.37.0: msal/oauth2cli/oauth2.py 607-621; msal/application.py 1211-1211, 1214-1220.
- **C5.** Otherwise, when the callback's "error" is true, the call returns a new dict holding "error" and, each only where the callback's member is true, "error_description" and "error_uri", with the callback's values, and no other key; nothing is asked of either parameter, the dict holds no "id_token_claims", and _clean_up and the access_token test of acquire_token_by_auth_code_flow return its keys and values unchanged.
  - 1.39.0: msal/oauth2cli/oauth2.py 630-638; msal/oauth2cli/oidc.py 302-302, 329-329; msal/application.py 156-171, 1296-1299.
  - 1.37.0: msal/oauth2cli/oauth2.py 622-630; msal/oauth2cli/oidc.py 260-260, 287-287; msal/application.py 119-134, 1222-1225.
- **C6.** Otherwise ValueError is raised with the message 'auth_response must contain either "code" or "error"', and nothing is asked of either parameter.
  - 1.39.0: msal/oauth2cli/oauth2.py 639-639.
  - 1.37.0: msal/oauth2cli/oauth2.py 631-631.
- **C7.** When the redemption returns a dict with no key "id_token_claims", no nonce is tested, the hash is not asked, and the dict is returned as clause 10 says.
  - 1.39.0: msal/oauth2cli/oidc.py 302-302, 329-329.
  - 1.37.0: msal/oauth2cli/oidc.py 260-260, 287-287.
- **C8.** When the returned dict's "id_token_claims" is None, a bool, a number, a str or a list, none of which has a get, AttributeError is raised where its member "nonce" is read, before the hash is asked.
  - 1.39.0: msal/oauth2cli/oidc.py 302-303.
  - 1.37.0: msal/oauth2cli/oidc.py 260-261.
- **C9.** When it is a dict, its member "nonce" (None where absent) is compared with _nonce_hash(auth_code_flow["nonce"]), the hash asked once for the flow's nonce, and unless the claim is a str equal to that hash RuntimeError is raised with the message 'The nonce in id token ("%s") should match our nonce ("%s")', its two places filled with the claim and then the hash.
  - 1.39.0: msal/oauth2cli/oidc.py 302-308.
  - 1.37.0: msal/oauth2cli/oidc.py 260-266.
- **C10.** Otherwise the call returns the new dict _clean_up makes of the redemption's dict. It holds each key of that dict that does not begin with "_", with its value, but for the keys "msal_telemetry" and "token_source". Where that dict holds "_msalruntime_telemetry" or "_msal_python_telemetry", the new dict holds "msal_telemetry" with the text _clean_up writes from those two members; where it holds neither, the new dict holds "msal_telemetry" only if that dict does, with its value. Where that dict holds the key "access_token", the new dict holds "token_source" with the value "identity_provider"; where it does not, the new dict holds "token_source" only if that dict does, with its value.
  - 1.39.0: msal/oauth2cli/oidc.py 329-329; msal/application.py 156-171, 288-289, 1285-1285, 1296-1299.
  - 1.37.0: msal/oauth2cli/oidc.py 287-287; msal/application.py 119-134, 251-252, 1211-1211, 1222-1225.

### What was held against the cited lines

- Each clause, C0 to C10, was read against the lines listed under it above, at each release: the 1.39.0 lines in
  the files of msal-1.39.0 and the 1.37.0 lines in the files of msal-1.37.0. The line references are in
  `citations`, one entry per range, and not in a clause's text.
- C0 takes every key of a dict the redemption returns to be a str, as a JSON parse gives: `_clean_up`
  (msal/application.py 156-171 at 1.39.0, 119-134 at 1.37.0) calls `startswith` at line 166 (129) on every key
  that line 165 (128) finds to differ from `"refresh_in"`, so a key that has no `startswith`, such as an int,
  raises `AttributeError` there, after the nonce test, where the model returns. A Not established item names the
  raise.
- C1 has no exit of its own: it is the order of the chain, and its number stands beside the first test of the
  Prop (the doc comment of `stateMissing`) and of the program (the comment at its first `if`).
- C5 cites msal/oauth2cli/oidc.py 302 and 329 and msal/application.py 156-171 and 1296-1299 beside 630-638 of
  msal/oauth2cli/oauth2.py: the error dict passes the key test of oidc.py, `_clean_up` and the `access_token` test
  unchanged, since its keys are `error`, `error_description` and `error_uri`, none beginning with an underscore and
  none of them `refresh_in` or `access_token`.
- C7 and C10 are one exit in the model, `returned`, which carries whether the returned dict holds `access_token`.

## Clause 0, sentence by sentence

Each sentence of clause 0, by its opening words, with one of four kinds. A treatment says how the statement treats a thing ("is taken as given", "is not stated"). A definition says what a word of the statement means. A sentence that is shown says what the release does, and the cited lines that show it are given. A condition says something is so of the call, of the process the call is made in, or of an answer the call is given, which no cited line shows; by the clause's last sentence the statement speaks only of calls of which it is so. To place a sentence: if a line of the release could refute it, it is shown; if a caller's input, the caller's process or an answer the call is given could make it untrue, it is a condition; if neither, because it says how the statement speaks of a thing or what a word means, it is a treatment or a definition. A sentence of two kinds is given by its parts. The sentence on the clauses' order is a treatment; that the clauses stand in the order the call runs them is shown by the clauses' own cited lines together. The lines were read from msal/application.py 13-13, 68-76, 156-171, 220-220, 229-241, 270-270, 288-289, 306-306, 683-683, 770-771, 1002-1013, 1038-1038, 1232-1233, 1282-1282, 1285-1299 and 2607-2607, msal/oauth2cli/oauth2.py 347-347, 601-601 and 603-639, msal/oauth2cli/oidc.py 186-186, 300-308, 310-310 and 329-329 and msal/oauth2cli/__init__.py 3-3 of the pinned 1.39.0 archive, comment-only and blank lines apart; the lines given are that release's, and each range the node cites of it is cited at the like range of 1.37.0, where it is the same text with the line ends set aside, which differ between the two archives.

| | opening words | kind | cited lines |
|---|---|---|---|
| 1, first part | "The statement speaks of a call acquire_token_by_auth_code_flow(auth_code_flow, auth_response) on a ConfidentialClientApplication constructed with no client_capabilities," | condition, explicit: what the call is handed | application.py 1232-1233 is the method's head; 2607-2607 names the class |
| 1, second part | "so that the data check that opens the method reads an empty dict and passes," | shown, for the lines; that the three things follow uses this sentence's restriction (no client_capabilities, scopes at None, no keyword argument); that the data check passes on an empty dict is shown by no cited line and is a condition, what an answer is | application.py 68-76, 306-306, 683-683, 1282-1282, 1288-1288, 1290-1294, oauth2.py 612-614 |
| 1, third part | "auth_code_flow is a dict whose member "state" is absent, None or a str," | condition, what the call is handed |  |
| 1, last part | "auth_response is a dict whose members "state", "code", "error", "error_description" and "error_uri" are each absent, None or a str," | condition, what the call is handed |  |
| 2 | "A str is true when it is not empty, and an absent member reads as None, which is false." | definition, the truth test is the interpreter's own; the reads the lines make with `get` are at oauth2.py 603-611 and 616-629 |  |
| 3 | "The redemption's answer under the key clause 4 gives and the hash's answer for the flow's nonce are taken as given," | treatment, the kinds this sentence takes of the two answers are conditions on what an answer is; the redemption is called at oauth2.py 616-629 and the hash at oidc.py 304-304 |  |
| 4, first part | "Here a dict, a list, a str, a bool and a number are of the interpreter's own classes dict, list, str, bool, int and float exactly," | definition, by it the clause restricts what the call is handed and what an answer is |  |
| 4, last part | "and the application is an instance of the class ConfidentialClientApplication and of no subclass," | condition, what the call is handed, and the process; the classes and the making of the client are at application.py 2607-2607, 270-270, 220-220, 770-771, 1002-1013 and 1038-1038, oidc.py 186-186 and oauth2.py 347-347 |  |
| 5 | "The names the cited lines read from their own modules and from the interpreter's builtins are bound as the release's own lines and the interpreter bind them," | condition, the process |  |
| 6 | "ValueError, RuntimeError and AttributeError are the interpreter's own classes." | condition, the interpreter's own, by sentence 5 |  |
| 7 | "Clauses 1 to 10 stand in the order the call runs them," | treatment |  |
| 8 | "Each sentence of this clause that says something is so of the call," | treatment |  |

## The model

- `Str := List Nat`, a str by its code points. The structures `Flow`, `Callback`, `RedeemKey` and `Resp` and the
  kinds `NonceClaim`, `IdClaims`, `Redeem` and `Outcome` are as the Lean file declares them, each deriving `Repr`
  and `DecidableEq`; `Params` and `Asks` hold functions and derive nothing.
- A member that clause 0 lets be absent or None is `none` in either case: the call reads each by `get` (the flow's
  `claims_challenge` by `pop` with None for its default) and never tells the two apart. The flow's `nonce` and
  `code_verifier` are `none` only where the key is absent.
- `truthy` (clause 0) and `keep` (clause 5) are the program's truth test and filter. The Prop does not call them: it
  uses `Truthy o`, that `o` is `some s` with `s` not empty, and `Keeps o d`, that `d = some s` exactly when
  `o = some s` and `s` is not empty. `truthy_iff` (`truthy o = true` exactly when `Truthy o`), `truthy_false_iff` and
  `keeps_iff` (`Keeps o d` exactly when `d = keep o`) tie the two readings. Where the Prop needs the code's or the
  error's str itself, for the key or for the outcome, it states that member's truth as an equation with a str that
  is not empty (`c.code = some code` with `code ≠ []` in `redeemRaised`, `claimsNotDict`, `nonceMismatch` and
  `returned`; `c.error = some e` with `e ≠ []` in `errorReturned`) and not through `Truthy`, which does not name the
  str.
- The Prop, `AcquiresTokenByAuthCodeFlow`, is an inductive relation with one constructor per exit, eight in all,
  each carrying its own test and the passing of every earlier test, in the statement's order: `stateMissing`
  (clauses 1 and 2), `stateMismatch` (3), `redeemRaised` (4), `errorReturned` (5), `neither` (6), `claimsNotDict`
  (8), `nonceMismatch` (9) and `returned` (7, 9 and 10, the claims absent or a dict whose nonce claim is the str the
  hash gives). Each constructor's doc comment names its clauses.
- The program, `acquireTokenByAuthCodeFlow`, follows lines 601-639 of msal/oauth2cli/oauth2.py (593-631 at 1.37.0)
  and then 302-329 of msal/oauth2cli/oidc.py (260-287), in their order: the flow's state by `truthy`, the two states
  compared as options, the code by a match on `some (x :: xs)` (so `some []` takes the branch of a false code, as
  Python's truth test does), the redemption under the key of clause 4, the error by a match of the same form with its
  two members through `keep`, the last refusal, then the claims' kind, the hash and the comparison.
- The key of the redemption is built in the Prop, the program, the program over absent answers and the theorems
  alike: the code, the flow's `redirectUri`, `scope` and `claimsChallenge` as they are, and `f.codeVerifier.getD []`.
  The flow's nonce is read as `f.nonce.getD []`. The domain holds a nonce and a `code_verifier` on every path that
  reads either, so the empty str stands for an absent one only outside the domain.
- Clause 9's comparison: the claim, by its kind, is compared with `NonceClaim.str` of the hash; a claim that is
  absent or None, or of another kind than a str, is never equal to the str the hash returns, which is how Python's
  `!=` reads a JSON value against a str.

## The parameters

- `Params.redeem : RedeemKey → Redeem`: the redemption, `_obtain_token_by_authorization_code`, under the arguments
  clause 4 gives. Its lines (msal/oauth2cli/oauth2.py 793-803 at 1.39.0, 785-795 at 1.37.0, reaching _obtain_token of
  msal/oauth2cli/oidc.py 204-214 and 165-172, Client._obtain_token of msal/oauth2cli/oauth2.py 865-896 and 857-888,
  and BaseClient._obtain_token 230-304 and 230-296) are named in its Not established item; no clause cites them.
- `Params.nonceHash : Str → Str`: `_nonce_hash`, at msal/oauth2cli/oidc.py 168-170 (135-137), named by clause 9 only
  as the place of the call. No theorem assumes a property of either parameter's own answers. Two theorems take a
  hypothesis on what a parameter answers, and only that it gives the answers a record gives:
  `acquireTokenByAuthCodeFlowAsked_sound` (`hA : Agrees Q P`, line 456 of the Lean file: `P` gives each answer `Q`
  gives) and `acquireTokenByAuthCodeFlowRun_sound` (`hC : Covers redeem nonceHash P`, line 551: `P` gives each
  row's answer).

## The interface for the conformance run

- `acquireTokenByAuthCodeFlowAsked` is the program over `Asks`: it reads `Q.redeem` once, under the key of clause 4,
  only where the state passed and the code is true, and `Q.nonceHash` once, for `f.nonce.getD []`, only where the
  redemption returned a dict whose `id_token_claims` is a dict, after its kind is read; where an answer it reads is
  `none` it returns `none`. `acquireTokenByAuthCodeFlowAsked_sound`, `acquireTokenByAuthCodeFlowAsked_total` and
  `acquireTokenByAuthCodeFlowRun_sound` close; the last uses `ask_mem`, a helper.
- `ask` is the table lookup: the first row whose key equals the question; no row, `none`; no default. Of a table
  that holds two rows with one key, `ask` gives the first and never reads the second, and nothing in the file
  refuses such a table.
- The entry point `acquireTokenByAuthCodeFlowRun f c redeem nonceHash` takes the file's own structures and kinds
  over code points, `Option` and `Bool`, and decodes nothing. Take plain data to be bytes, strings, naturals,
  booleans, options and lists of them. Of those kinds, a string is `Str`, the list of the naturals of its code
  points; a boolean is `Bool`; an option is `Option`; a list is `List`. The entry point's arguments are built of
  them through kinds that list does not name: `Flow` and `Callback` are structures of `Option Str` and
  `Option (List Str)`
  members; the two tables are lists of pairs, `List (RedeemKey × Redeem)` and `List (Str × Str)`; `RedeemKey` is a
  structure of `Str`, `Option Str` and `Option (List Str)` members; `Redeem` is a kind of the file's own, `raised`
  or `returned` of a `Resp`, a structure of two `Bool` members and an `IdClaims`, itself a kind of the file's own
  over `NonceClaim`. No argument of the entry point is bytes, and that list names no structure, no pair and
  no kind of the file's own.
- `state_refused_asks_nothing`: a refused state (clauses 2 and 3) asks nothing, so the entry point on the empty
  tables gives the outcome of every `P` on such a call.
- The entry point `acquireTokenByAuthCodeFlowRun` reaches, through other declarations of the file and in the
  file's order: the types `Str`, `NonceClaim`, `IdClaims`,
  `Resp`, `Redeem`, `Flow`, `Callback`, `RedeemKey`, `Asks` and `Outcome`, and the definitions `truthy`, `keep`,
  `acquireTokenByAuthCodeFlowAsked` and `ask`. Of these, `ask` calls itself on the tail of the list it matches;
  `truthy`, `keep` and `acquireTokenByAuthCodeFlowAsked` do not call themselves. The file holds `partial` 0 times,
  `termination_by` 0 times, `decreasing_by` 0 times and `let rec` 0 times.

### The library's outcome, by constructor

By exact class and message, never by subclass; line numbers are 1.39.0's, with 1.37.0's beside them.

- `stateMissing`: exactly `ValueError` with the message `state missing from auth_code_flow`.
- `stateMismatch`: exactly `ValueError` whose message begins `state mismatch: `, as lines 610-611 of
  msal/oauth2cli/oauth2.py (602-603) build it.
- `neither`: exactly `ValueError` with the message `auth_response must contain either "code" or "error"`.
- `redeemRaised`: the very exception object the recorded redemption raised, by identity; that test is made first,
  whatever the class and the message of the object, since the redemption may raise an exception of a class another
  constructor is read by.
- `claimsNotDict`: exactly `AttributeError`, raised at line 303 of msal/oauth2cli/oidc.py (261), which the run
  records.
- `nonceMismatch h`: exactly `RuntimeError` built at lines 306-308 of msal/oauth2cli/oidc.py (264-266), whose
  message is `The nonce in id token ("%s") should match our nonce ("%s")` with the claim and then the hash, `h`
  being the hash, the text between the last `("` and the closing `")` of the message.
- A returned dict is `errorReturned` when the recorder of the redemption was not called in the call, and `returned`
  when it was. `errorReturned e d u` is a dict with the key `error` whose value is `e`, the key `error_description`
  exactly when `d` is `some`, with that value, the key `error_uri` exactly when `u` is `some`, with that value, and no
  other key. `returned a` is a dict that holds `access_token` exactly when `a` is true and, where it holds it, holds
  `token_source` with the value `identity_provider`.
- `redeemRaised`, `errorReturned` against `returned`, and `claimsNotDict` are read with the run's record of the
  redemption's recorder and of the line of the raise, since the public outcome alone does not tell them apart.

### A call, as the entry point's arguments

- A member that is absent or None is `none`, a str is `some` of its code points.
- The flow's `nonce` and `code_verifier` are each `some` of the code points of its str where the key is present and
  `none` where it is absent; its `redirect_uri` and `claims_challenge` are each `none` where the member is absent or
  None and `some` of the code points of its str otherwise; its `scope` is `none` where it is absent or None and
  `some` of the list of its strs, each by its code points, otherwise.
- The redemption's table holds, as each row's key, a `RedeemKey` of every keyed argument the recorder was given: its
  `code` and its `codeVerifier` are the code points of the recorded code and of the recorded `code_verifier` of
  `data`, each a str and neither an option; its `redirectUri` and its `claims` are `none` where the recorded
  `redirect_uri` or the recorded `claims` of `data` is None and `some` of the code points of its str otherwise; its
  `scope` is `none` where the recorded `scope` is None and `some` of the list of its strs, each by its code points,
  the empty list included, otherwise. The row's answer is the recorded answer: a raise as `Redeem.raised`, a
  returned dict as `Redeem.returned` with its three readings (whether it holds `access_token`, the kind of its
  `id_token_claims` and of that dict's `nonce`, whether it holds `refresh_in`).
- The hash's table holds the recorded nonce and the returned str.

## The domain and the environment

- `inDomain` (named under `theorems.domain`) stands after every other definition but `redemptionInScope`: every code
  point of a member, and of each str of the flow's scope, is at most 1114111 (ten conjuncts, one Not established
  item); every code point of the flow's nonce is below 128 (one item); a flow whose state is true and equal to the
  callback's holds a nonce (one item) and holds `code_verifier` (one item). No length is bounded. The join carries no
  hypothesis on the input, so the domain has no theorem of its own. The conjuncts that bound a code point have
  eleven bounds in all (1114111 for ten, 128 for the nonce).
- `redemptionInScope`, after `inDomain`, is the environment over a recorded redemption table: no recorded dict holds
  `refresh_in`, and a raise passes. It bounds the assumption of clause 0 that a returned dict holds no `refresh_in`,
  since `_clean_up` would read the clock there and could raise. No theorem names it, and the `theorems` block of
  CITATION.json has no key for it.
- The model's input type cannot hold an argument that is not a dict, a member of another kind than clause 0 gives,
  or a dict subclass with its own `get`: the Not established items on those kinds name the type restriction.

## Constants and examples

The file holds no `example` and no constant recomputed from the library. Outside its comments the only numeric
literals in it are 1114111 and 128, the code-point bounds of the domain (1114111, the largest code point; 128, the
end of ASCII); the digits 1 and 2 also stand there as field indices after a full stop (lines 272, 296, 304, 478, 495
and 553); its comments also hold release numbers, clause numbers and line numbers of the cited files.

## Other declarations in the file

`Truthy`, `Keeps`, `truthy_iff`, `truthy_false_iff`, `keeps_iff`, `keeps_keep`, `program_sat` (the program's answer
satisfies the Prop) and `prop_program` (the Prop's outcome is the program's) are helpers of the join;
`acquireTokenByAuthCodeFlow_iff` is the two of them together. `ask_mem` is the helper of the entry point's soundness.
Of all of these, `acquireTokenByAuthCodeFlow_iff` alone is named under `theorems` in CITATION.json, as `join`.

Side facts about literals closed by `simp` or `rfl`, by line of the Lean file
(no proof line uses `decide`: its four uses outside comments are in `strInRange`, line 249, and `inDomain`, lines
261, 265 and 266):
- that two constructors differ, by `simp`: lines 280, 283 and 284 (`truthy_iff`, on `none`, `some []` and `some (x :: xs)`), 287
  (`truthy_false_iff`), 296 and 306 (`keeps_iff`), 311, 314 and 315 (`keeps_iff`, on `none`, `some []` and `some (x :: xs)`), 335, 339,
  341, 346, 348 and 357 (`program_sat`, that `x :: xs` or `y :: ys` is not `[]`), 399, 409 and 416
  (`prop_program`, the same), 538 (`ask_mem`, that `none` is not `some a`) and 637 (`no_code_reads_nothing`);
- an equation between literals, by `rfl`: lines 295 and 301 (`keeps_iff`, `none = keep none` and
  `none = keep (some [])`, closed by evaluating `keep`), 353 and 363 (`program_sat`, `[] = []`), 384, 392, 405,
  408, 412, 415, 423, 429 and 435 (`prop_program`, `[] = []`, `none = none` and `some [] = some []`), 633 and 636
  (`no_code_reads_nothing`, `none = none` and `some [] = some []`);
- a goal closed by `rfl` once a test is evaluated on a literal: line 581 (`state_refused_asks_nothing`, the case
  where `truthy f.state` is `false`).
None of `truthy_iff`, `truthy_false_iff`, `keeps_iff`, `program_sat`, `prop_program`, `ask_mem`,
`state_refused_asks_nothing` and `no_code_reads_nothing` is named in the `theorems` block of CITATION.json; the join
`acquireTokenByAuthCodeFlow_iff`, which is named there, is proved from `program_sat` and `prop_program`, and
`acquireTokenByAuthCodeFlowRun_sound`, named there, uses `ask_mem`.

## The theorems, in full

Every theorem below closes in the Lean file; none is an open goal, and each is a declaration of the file. Four
stand before the file's first section (`truthy_iff`, `truthy_false_iff`, `keeps_iff` and `keeps_keep`); they and
`ask_mem` name no parameter, flow or callback. Each of the other thirteen is quantified over every `P` (and `P'`),
`Q`, table, flow `f` and callback `c` that its statement names. These carry a hypothesis on the input, on what a
parameter or a table answers, or on the Prop: `prop_program`
(`h`, line 371 of the Lean file), `acquireTokenByAuthCodeFlowAsked_sound` (`h` and `hA`, line 456), `ask_mem` (`h`,
line 535), `acquireTokenByAuthCodeFlowRun_sound` (`h`, line 550, and `hC`, line 551), `state_refused_asks_nothing`
(`h` on the flow's and the callback's state, line 574) and `no_code_reads_nothing` (`h` on the callback's code,
line 629). The join `acquireTokenByAuthCodeFlow_iff`, `acquireTokenByAuthCodeFlowAsked_total`, `stateMissing_iff`,
`stateMismatch_iff`, `errorReturned_iff`, `returns_iff`, `nonceMismatch_iff`, `truthy_iff`, `truthy_false_iff`,
`keeps_iff`, `keeps_keep` and `program_sat` carry none (in `nonceMismatch_iff`, `h` names a str, not a hypothesis).
The file gives `variable (P : Params) (Q : Asks) (f : Flow) (c : Callback)` at lines 322 and 453, once in each of
its two sections (lines 321 to 448 and 452 to 640), which hold the other fourteen. Each statement below is the Lean
file's own text.

```lean
theorem acquireTokenByAuthCodeFlow_iff (o : Outcome) :
    acquireTokenByAuthCodeFlow P f c = o ↔ AcquiresTokenByAuthCodeFlow P f c o

theorem acquireTokenByAuthCodeFlowAsked_sound (o : Outcome)
    (h : acquireTokenByAuthCodeFlowAsked Q f c = some o) (hA : Agrees Q P) :
    acquireTokenByAuthCodeFlow P f c = o

theorem acquireTokenByAuthCodeFlowAsked_total :
    acquireTokenByAuthCodeFlowAsked P.asks f c = some (acquireTokenByAuthCodeFlow P f c)

theorem ask_mem {K A : Type} [DecidableEq K] (t : List (K × A)) (k : K) (a : A) (h : ask t k = some a) :
    (k, a) ∈ t

theorem acquireTokenByAuthCodeFlowRun_sound (redeem : List (RedeemKey × Redeem)) (nonceHash : List (Str × Str))
    (o : Outcome) (h : acquireTokenByAuthCodeFlowRun f c redeem nonceHash = some o)
    (hC : Covers redeem nonceHash P) : acquireTokenByAuthCodeFlow P f c = o

theorem stateMissing_iff :
    acquireTokenByAuthCodeFlow P f c = Outcome.stateMissing ↔ truthy f.state = false

theorem stateMismatch_iff :
    acquireTokenByAuthCodeFlow P f c = Outcome.stateMismatch ↔ truthy f.state = true ∧ f.state ≠ c.state

theorem state_refused_asks_nothing (h : truthy f.state = false ∨ f.state ≠ c.state) :
    acquireTokenByAuthCodeFlowRun f c [] [] = some (acquireTokenByAuthCodeFlow P f c)

theorem errorReturned_iff (e : Str) (d u : Option Str) :
    acquireTokenByAuthCodeFlow P f c = Outcome.errorReturned e d u ↔
    truthy f.state = true ∧ f.state = c.state ∧ truthy c.code = false ∧ c.error = some e ∧ e ≠ [] ∧
      d = keep c.errorDescription ∧ u = keep c.errorUri

theorem returns_iff (a : Bool) :
    acquireTokenByAuthCodeFlow P f c = Outcome.returned a ↔
    ∃ code r, truthy f.state = true ∧ f.state = c.state ∧ c.code = some code ∧ code ≠ [] ∧
      P.redeem
          { code := code, redirectUri := f.redirectUri, scope := f.scope,
            codeVerifier := f.codeVerifier.getD [], claims := f.claimsChallenge } = Redeem.returned r ∧
      a = r.accessToken ∧
      (r.claims = IdClaims.absent ∨ r.claims = IdClaims.dict (NonceClaim.str (P.nonceHash (f.nonce.getD []))))

theorem nonceMismatch_iff (h : Str) :
    acquireTokenByAuthCodeFlow P f c = Outcome.nonceMismatch h ↔
    ∃ code r n, truthy f.state = true ∧ f.state = c.state ∧ c.code = some code ∧ code ≠ [] ∧
      P.redeem
          { code := code, redirectUri := f.redirectUri, scope := f.scope,
            codeVerifier := f.codeVerifier.getD [], claims := f.claimsChallenge } = Redeem.returned r ∧
      r.claims = IdClaims.dict n ∧
      n ≠ NonceClaim.str (P.nonceHash (f.nonce.getD [])) ∧ h = P.nonceHash (f.nonce.getD [])

theorem no_code_reads_nothing (P' : Params) (h : truthy c.code = false) :
    acquireTokenByAuthCodeFlow P f c = acquireTokenByAuthCodeFlow P' f c

theorem truthy_iff (o : Option Str) : truthy o = true ↔ Truthy o

theorem truthy_false_iff (o : Option Str) : truthy o = false ↔ ¬ Truthy o

theorem keeps_iff (o d : Option Str) : Keeps o d ↔ d = keep o

theorem keeps_keep (o : Option Str) : Keeps o (keep o)

theorem program_sat : AcquiresTokenByAuthCodeFlow P f c (acquireTokenByAuthCodeFlow P f c)

theorem prop_program (o : Outcome) (h : AcquiresTokenByAuthCodeFlow P f c o) :
    acquireTokenByAuthCodeFlow P f c = o
```

Open goals: none.

## Not established

- Not established: The redemption, a parameter: what _obtain_token_by_authorization_code (msal/oauth2cli/oauth2.py 793-803 at 1.39.0, 785-795 at 1.37.0) returns or raises for a key. It reaches _obtain_token of msal/oauth2cli/oidc.py (204-214; 165-172), Client._obtain_token of msal/oauth2cli/oauth2.py (865-896; 857-888) and BaseClient._obtain_token (230-304; 230-296): the request to the endpoint the client's configuration names under "token_endpoint", the status test and the JSON parse of the body, the cache's add, called with a copy of the response where the response holds no key "error", before the nonce test of clause 9, so that a refusal under clause 9 comes after that call, and the decode of the id_token. Work that would establish it: A model of the four methods at each release, with the HTTP client, the JSON parser, the base64url decode and the cache as parameters of their own.
- Not established: The redemption's question: beside the arguments its key carries, the call hands the redemption the headers of the telemetry context, and the key leaves them out: they carry an identifier drawn at random on every call (_get_new_correlation_id at 18-19 of msal/telemetry.py, called at 35 when the context is built and read into the headers at 39-56, the same lines in both releases) and what the application's telemetry buffer held, which no input of the case fixes, so a row stands for the answer under whatever headers its case had. Work that would establish it: A stand-in for the random source that the run sets and records.
- Not established: The hash, a parameter: that _nonce_hash (msal/oauth2cli/oidc.py 168-170 at 1.39.0, 135-137 at 1.37.0) returns the lowercase hexadecimal text of SHA-256 over the ASCII bytes of the nonce. Work that would establish it: The node M-SHA256, composed with a model of the ASCII encoding and of the hexadecimal text, put in this parameter's place by a theorem.
- Not established: The redemption's answer is classed by what it returned or raised, and the model reads three things of a returned dict: whether it holds access_token, whether its id_token_claims is absent, a dict or another value, and, of a dict, whether its nonce is absent or None, a str, or another value; the rest of the dict reaches the model only through clause 10. Work that would establish it: A field for each further member the call reads, and cases.
- Not established: The contents of the dict clause 10 returns beyond its access_token key and its token_source member: _clean_up drops keys and, from members named _msalruntime_telemetry and _msal_python_telemetry, writes msal_telemetry, and the model carries none of it: of clause 10's sentences the model reads only whether the dict holds access_token, and the others are read by no theorem. Work that would establish it: An outcome that carries the returned keys, and cases.
- Not established: A redemption that returns a value other than a dict: the model's answer type holds none. Work that would establish it: An answer kind for it and cases.
- Not established: A redemption whose returned dict has a key that is not a str: _clean_up calls startswith on every key that differs from "refresh_in" (msal/application.py 165-166 at 1.39.0, 128-129 at 1.37.0), and a key that has no startswith, such as an int, raises AttributeError there, after the nonce test; clause 0 takes every key to be a str, as a JSON parse gives, and the model has no outcome for that raise. Work that would establish it: None for the library's own redemption, whose keys come from a JSON parse; for a replaced one, an answer kind for a dict with a key of another class, an outcome for the raise, and cases.
- Not established: A redemption whose dict holds, under id_token_claims or under the nonce of that dict, a value no JSON parse gives, which may have a get of its own or compare equal to a str: the model's kinds are JSON's, and the library's own redemption takes both values from a JSON parse. Work that would establish it: None for the library's own redemption; a kind and cases for a replaced one.
- Not established: The text of the ValueError of clause 3 and of the claim in the message of clause 9: the outcome carries no field for the two states, nor for the claim. Work that would establish it: Fields for them, with the interpreter's text of None and of a str as data.
- Not established: An auth_code_flow whose max_age is not None: lines 310-328 of msal/oauth2cli/oidc.py (268-286 at 1.37.0) then read the auth_time claim and the clock, after the nonce test. Work that would establish it: A later node with the clock as a parameter.
- Not established: An auth_code_flow whose nonce is present and not a str, None included: the model's flow holds a str or nothing under that key, and _nonce_hash calls encode on it at line 170 of msal/oauth2cli/oidc.py (137 at 1.37.0) only where the redemption returned a dict whose id_token_claims is a dict. Work that would establish it: An input kind for it and cases.
- Not established: A state member, of the flow or of the callback, or a code, error, error_description or error_uri member, that is neither None nor a str: the model's input holds a str or nothing, and the interpreter's != and truth test on other classes are not stated. Work that would establish it: Input kinds for them, the interpreter's comparison stated, and cases.
- Not established: A flow whose redirect_uri or claims_challenge is neither None nor a str, whose scope is neither None nor a list of strs, or whose code_verifier is present and not a str: the call hands each to the redemption as it is, and the model's key holds only the kinds clause 0 gives. Work that would establish it: A kind in the key for each further value, and cases.
- Not established: An auth_response whose client_info is true: lines 234-239 of msal/application.py (197-202 at 1.37.0) decode it by decode_part and json.loads and set the header X-AnchorMailbox before the state test, and a value that does not decode raises there. Work that would establish it: A parameter for the decode and an outcome for its raise, and cases.
- Not established: An argument that is not a dict, a type restriction of the model's input: the flow's pop at line 1294 of msal/application.py (1220 at 1.37.0) comes first and raises on a flow that has no such method or whose pop takes no default (None, a str, a list); past it the assertion at line 232 of msal/application.py (195 at 1.37.0) raises AssertionError, before the assertion of the same text at line 601 of msal/oauth2cli/oauth2.py (593 at 1.37.0) is reached, and an interpreter started with assertions off runs neither. Work that would establish it: Input kinds and cases.
- Not established: scopes given, and keyword arguments: _decorate_scope and the scope test at 612-614 of msal/oauth2cli/oauth2.py (604-606 at 1.37.0), and the data check _validate_ssh_cert_input_data at line 1282 of msal/application.py (1208 at 1.37.0) and its two refusals. Work that would establish it: A later node for the scope test and one for the data check.
- Not established: An application constructed with client_capabilities, under which _merge_claims_challenge_and_capabilities parses the flow's claims_challenge before the state test. Work that would establish it: A parameter for that parse and cases.
- Not established: What the call does beside its outcome: on every path, a refusal included, it removes the key claims_challenge from the caller's auth_code_flow (line 1294 of msal/application.py, 1220 at 1.37.0) before the state test, and the model's outcome carries no such effect. Work that would establish it: An outcome that carries the flow as the call leaves it, and cases.
- Not established: That _build_telemetry_context, generate_headers and update_telemetry return and change no outcome: the call makes each and the model states none; the first draws a random identifier on every call, before the state test (uuid.uuid4, in msal/telemetry.py), which reaches a header of the redemption's request and no outcome, and the other two read and write a buffer the application keeps from one call to the next. Work that would establish it: A model of the telemetry context at each release, or the run's record of the calls made from the surface's frames.
- Not established: That the run observes the redemption by replacing the attribute _obtain_token_by_authorization_code on the application's client after construction, and the hash by replacing the name _nonce_hash in the module msal.oauth2cli.oidc, which changes nothing only if the library reads each where the run replaced it. Work that would establish it: Recording from the interpreter's own call events.
- Not established: The exits redeemRaised, errorReturned, returned and claimsNotDict are read with the run's record of the library's inside (whether the recorder on _obtain_token_by_authorization_code was called in the call, the exception object it saw raised, and the line an AttributeError was raised at), since the public return or raise alone does not tell them apart; agreement on one of these exits is agreement with that reading of the library's inside at that release. Work that would establish it: Recording from the interpreter's own call events, which rests on no replaced attribute.
- Not established: Every redemption in the run is answered by the case's own response, which the stub http_client of the case's own application gives to the request, and no real endpoint is asked. Work that would establish it: None that this node needs; the endpoint's behaviour is outside it.
- Not established: A value of a subclass of dict, list, str, bool, int or float in one of the places clause 0 names (a member of the flow, of the callback or of a dict the redemption returns): the model's types cannot hold it, and a cited test would run its class's own method; a type restriction. Work that would establish it: An input kind for it and cases.
- Not established: An instance of a subclass of ConfidentialClientApplication; or one on which acquire_token_by_auth_code_flow, or on which or on whose client a method the cited lines call, does not resolve to the release's own function as the release's lines made it (a method assigned on the instance, on its class or on a class that one inherits from, deleted from one of them, or changed in place); or a call made where a name the cited lines read from a module or from the builtins has been bound anew or its object changed: clause 0 leaves it out. Work that would establish it: A scope clause and a statement for each.
- Not established: A code point above 1114111 in the flow's state, code_verifier, redirect_uri or claims_challenge, in a str of its scope, or in the callback's state, code, error, error_description or error_uri (the ten conjuncts of inDomain that bound a code point at 1114111): a Python str cannot hold one, and clause 0 speaks of strs alone. Work that would establish it: None.
- Not established: A nonce that holds a code point of 128 or above (the conjunct of inDomain on the nonce's code points): _nonce_hash encodes the nonce as ASCII at line 170 of msal/oauth2cli/oidc.py (137 at 1.37.0) and raises UnicodeEncodeError before the comparison, which the model's hash, a total function to a str, cannot answer. Work that would establish it: An answer kind for a raised hash, an outcome for it, and cases.
- Not established: A flow whose state is true and equal to the callback's and that has no key nonce (the conjunct of inDomain that asks for a nonce): where the redemption returns a dict whose id_token_claims is a dict, auth_code_flow["nonce"] at line 304 of msal/oauth2cli/oidc.py (262 at 1.37.0) raises KeyError, before the hash is asked, and the model has no outcome for it; the conjunct puts the whole of such a flow outside the statement, its paths that end as clauses 4 to 8 and 10 say included. Work that would establish it: An outcome for the KeyError of that line, and cases.
- Not established: A flow whose state is true and equal to the callback's and that has no key code_verifier (the conjunct of inDomain that asks for code_verifier): where the callback's code is true, auth_code_flow["code_verifier"] at line 627 of msal/oauth2cli/oauth2.py (619 at 1.37.0) raises KeyError while the redemption's arguments are built, before the redemption is asked, and the model has no outcome for it; the conjunct puts the whole of such a flow outside the statement, its paths that end as clauses 5 and 6 say included. Work that would establish it: An outcome for the KeyError of that line, and cases.
- Not established: A redemption whose returned dict holds refresh_in (bounded by redemptionInScope, over the recorded table; no theorem names it): _clean_up then reads the clock, adds refresh_on and raises where the member is not a number (line 169 of msal/application.py, 132 at 1.37.0); the model's outcome does not depend on the key; redemptionInScope puts such a case outside the environment in which agreement is claimed. Work that would establish it: A clock parameter read at most once, an outcome for the raise of that line, and cases.
- Not established: Any release of the package but 1.39.0 and 1.37.0: the statement is written from the lines of 1.39.0 and 1.37.0 alone. Work that would establish it: That release's own sdist pinned, its lines cited, and its own statement, in its own node.
- Not established: A redemption whose returned dict holds "_msalruntime_telemetry" or "_msal_python_telemetry" with a value json.dumps does not write, such as a set: _clean_up calls json.dumps on the two members at lines 159-162 of msal/application.py (122-125 at 1.37.0), the call raises there and acquire_token_by_auth_code_flow returns nothing; clause 0 takes each such member as a value a JSON parse gives, and the model has no outcome for that raise. Work that would establish it: None for the library's own redemption, whose dict comes from a JSON parse; for a replaced one, an answer kind for such a member, an outcome for the raise, and cases.
- Not established: Agreement beyond the listed cases. Work that would establish it: A model of the library's cited source with a proof against it, or a drawn case set of a stated size.
